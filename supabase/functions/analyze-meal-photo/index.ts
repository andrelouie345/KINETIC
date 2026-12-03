// Supabase Edge Function: analyze-meal-photo
// Downloads an authenticated user's uploaded meal photo from Supabase Storage,
// calls our open-weight Vision LLM, and returns structured JSON ingredients +
// gram estimates ready for the 2-second Quick-Tweak UI.
// Phase 6 Hardening: graceful blurry/low-confidence fallback, HTTP 429 rate-limit
// classification, and upstream timeout handling.

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";
import { encodeBase64 } from "https://deno.land/std@0.224.0/encoding/base64.ts";

import { corsHeaders, errorResponse, jsonResponse } from "../_shared/cors.ts";
import {
  buildMealAnalysisResponse,
  extractJsonObject,
  MIN_PHOTO_BYTES,
  type RawIngredient,
} from "./helpers.ts";

interface AnalyzeRequest {
  storagePath?: unknown;
  bucket?: unknown;
  mealType?: unknown;
}

const VISION_TIMEOUT_MS = 18000;
const MAX_PHOTO_BYTES = 10 * 1024 * 1024;
const ALLOWED_BUCKETS = new Set(["meal-photos"]);
const ALLOWED_MEAL_TYPES = new Set([
  "breakfast",
  "lunch",
  "dinner",
  "pre_workout",
  "post_workout",
  "snack",
]);

const SYSTEM_PROMPT = `You are a sports nutrition vision analyst.
Inspect the meal photo and return ONLY valid JSON matching this exact schema:
{
  "mealName": "Concise 2-5 word meal title",
  "confidence": 0.0 to 1.0,
  "ingredients": [
    {
      "name": "Ingredient name",
      "estimatedGrams": number,
      "caloriesPer100g": number,
      "proteinPer100g": number,
      "carbsPer100g": number,
      "fatPer100g": number,
      "fiberPer100g": number
    }
  ]
}
If the image is blurry, dark, or does not clearly show food, return confidence below 0.35.
Be conservative and realistic with portion gram estimates. Do not include markdown fences or commentary.`;

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed. Use POST." }, 405);
  }

  try {
    const authHeader = req.headers.get("Authorization")?.trim() ?? "";
    if (!authHeader.startsWith("Bearer ") || authHeader.length <= 7) {
      return errorResponse("Missing or invalid Bearer token.", "unauthorized", 401);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const visionUrl = Deno.env.get("VISION_LLM_API_URL");
    const visionApiKey = Deno.env.get("VISION_LLM_API_KEY");
    const visionModel =
      Deno.env.get("VISION_LLM_MODEL") ?? "Qwen/Qwen2.5-VL-72B-Instruct";

    if (!supabaseUrl || !supabaseAnonKey) {
      return errorResponse("Server environment is not configured.", "server_unconfigured", 500);
    }
    if (!visionUrl || !visionApiKey) {
      return errorResponse(
        "Meal photo AI service is not configured.",
        "vision_unconfigured",
        503,
        { fallbackReason: "vision_unconfigured" },
      );
    }

    const supabase = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const {
      data: { user },
      error: authError,
    } = await supabase.auth.getUser();

    if (authError || !user) {
      return errorResponse("Unauthorized user session.", "unauthorized", 401);
    }

    let body: AnalyzeRequest;
    try {
      const raw = await req.json();
      if (!raw || typeof raw !== "object" || Array.isArray(raw)) {
        return errorResponse("Request body must be a JSON object.", "invalid_json", 400);
      }
      body = raw as AnalyzeRequest;
    } catch {
      return errorResponse("Malformed JSON request body.", "invalid_json", 400);
    }

    const storagePath =
      typeof body.storagePath === "string" ? body.storagePath.trim() : "";
    const bucket =
      typeof body.bucket === "string" && body.bucket.trim().length > 0
        ? body.bucket.trim()
        : "meal-photos";
    const mealType =
      typeof body.mealType === "string" && body.mealType.trim().length > 0
        ? body.mealType.trim().toLowerCase()
        : "snack";

    if (!ALLOWED_BUCKETS.has(bucket)) {
      return errorResponse("Unsupported storage bucket.", "invalid_bucket", 400);
    }
    if (!ALLOWED_MEAL_TYPES.has(mealType)) {
      return errorResponse("Invalid mealType value.", "invalid_meal_type", 400);
    }
    if (!storagePath || storagePath.includes("..")) {
      return errorResponse("Valid storagePath is required.", "invalid_storage_path", 400);
    }
    const safeObjectPrefix = `${user.id}/`;
    if (
      !storagePath.startsWith(safeObjectPrefix) ||
      !/^[A-Za-z0-9._-]+$/.test(storagePath.slice(safeObjectPrefix.length))
    ) {
      return errorResponse(
        "Access denied for requested storage object.",
        "forbidden_storage_path",
        403,
      );
    }

    const { data: fileBlob, error: downloadError } = await supabase.storage
      .from(bucket)
      .download(storagePath);

    if (downloadError || !fileBlob) {
      return errorResponse(
        `Photo not found in storage: ${downloadError?.message ?? "not found"}`,
        "photo_not_found",
        404,
        { fallbackReason: "photo_not_found" },
      );
    }

    const mimeType = fileBlob.type || "image/jpeg";
    if (!mimeType.startsWith("image/")) {
      return errorResponse("Uploaded file must be a valid image.", "invalid_media_type", 415);
    }
    const bytes = new Uint8Array(await fileBlob.arrayBuffer());
    if (bytes.length > MAX_PHOTO_BYTES) {
      return errorResponse(
        "Photo exceeds 10 MB limit. Upload a smaller image.",
        "photo_too_large",
        413,
      );
    }

    // Early guard: corrupted or ultra-tiny blurry thumbnail (no fabricated fallback foods)
    if (bytes.length < MIN_PHOTO_BYTES) {
      return jsonResponse(
        buildMealAnalysisResponse({
          storagePath,
          mealName: "Unclear Meal Photo",
          confidence: 0.2,
          rawIngredients: [],
          photoBytesLength: bytes.length,
        }),
        422,
      );
    }

    const base64Data = encodeBase64(bytes);

    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), VISION_TIMEOUT_MS);
    let visionResponse: Response;
    try {
      visionResponse = await fetch(visionUrl, {
        method: "POST",
        signal: controller.signal,
        headers: {
          Authorization: `Bearer ${visionApiKey}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          model: visionModel,
          temperature: 0.1,
          response_format: { type: "json_object" },
          messages: [
            { role: "system", content: SYSTEM_PROMPT },
            {
              role: "user",
              content: [
                {
                  type: "text",
                  text: `Identify each food item and estimate portion grams for this ${mealType} meal.`,
                },
                {
                  type: "image_url",
                  image_url: { url: `data:${mimeType};base64,${base64Data}` },
                },
              ],
            },
          ],
        }),
      });
    } catch (fetchErr) {
      return jsonResponse(
        {
          error:
            fetchErr instanceof Error && fetchErr.name === "AbortError"
              ? "Vision LLM timed out analyzing the photo."
              : "Vision LLM upstream network error.",
          fallbackReason: "vision_timeout",
        },
        504,
      );
    } finally {
      clearTimeout(timer);
    }

    if (visionResponse.status === 429) {
      const retryAfter = Number.parseInt(
        visionResponse.headers.get("retry-after") ?? "30",
        10,
      );
      return jsonResponse(
        {
          error: "Vision LLM rate limit reached. Please retry shortly.",
          fallbackReason: "rate_limited",
          retryAfterSeconds: Number.isFinite(retryAfter) ? retryAfter : 30,
        },
        429,
      );
    }

    if (!visionResponse.ok) {
      return jsonResponse(
        {
          error: `Vision LLM upstream error (${visionResponse.status}).`,
          fallbackReason: "vision_upstream_error",
        },
        502,
      );
    }

    const completion = (await visionResponse.json()) as {
      choices?: Array<{ message?: { content?: string } }>;
    };
    const rawContent = completion.choices?.[0]?.message?.content;
    if (!rawContent) {
      return jsonResponse(
        buildMealAnalysisResponse({
          storagePath,
          confidence: 0.25,
          rawIngredients: [],
          photoBytesLength: bytes.length,
        }),
      );
    }

    let parsed: Record<string, unknown>;
    try {
      parsed = extractJsonObject(rawContent);
    } catch {
      return jsonResponse(
        buildMealAnalysisResponse({
          storagePath,
          confidence: 0.3,
          rawIngredients: [],
          photoBytesLength: bytes.length,
        }),
      );
    }

    const rawIngredients = Array.isArray(parsed.ingredients)
      ? (parsed.ingredients as RawIngredient[])
      : [];

    return jsonResponse(
      buildMealAnalysisResponse({
        storagePath,
        mealName: parsed.mealName,
        confidence: parsed.confidence,
        rawIngredients,
        photoBytesLength: bytes.length,
      }),
    );
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unknown error";
    return jsonResponse({ error: message, fallbackReason: "internal_error" }, 500);
  }
});
