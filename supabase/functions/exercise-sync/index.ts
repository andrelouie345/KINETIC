// Supabase Edge Function: exercise-sync
// Proxies the open wger REST API v2 and normalizes exercises into our schema.

import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

interface WgerMuscle {
  id: number;
  name: string;
  name_en?: string;
}

interface WgerEquipment {
  id: number;
  name: string;
}

interface WgerTranslation {
  language: number;
  name: string;
  description: string;
}

interface WgerExerciseInfo {
  id: number;
  uuid: string;
  category?: { name?: string };
  muscles?: WgerMuscle[];
  muscles_secondary?: WgerMuscle[];
  equipment?: WgerEquipment[];
  translations?: WgerTranslation[];
}

interface NormalizedExercise {
  wger_id: number;
  wger_uuid: string;
  name: string;
  description: string;
  category: string;
  primary_muscles: string[];
  secondary_muscles: string[];
  equipment: string[];
}

function stripHtml(input: string): string {
  return input.replace(/<[^>]*>/g, " ").replace(/\s+/g, " ").trim();
}

function normalizeExercise(item: WgerExerciseInfo): NormalizedExercise | null {
  const english =
    item.translations?.find((t) => t.language === 2) ?? item.translations?.[0];
  if (!english?.name) return null;

  return {
    wger_id: item.id,
    wger_uuid: item.uuid,
    name: english.name.trim(),
    description: stripHtml(english.description ?? ""),
    category: item.category?.name?.trim() || "General",
    primary_muscles: (item.muscles ?? [])
      .map((m) => (m.name_en || m.name).trim())
      .filter(Boolean),
    secondary_muscles: (item.muscles_secondary ?? [])
      .map((m) => (m.name_en || m.name).trim())
      .filter(Boolean),
    equipment: (item.equipment ?? [])
      .map((e) => e.name.trim())
      .filter(Boolean),
  };
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const url = new URL(req.url);
    const limit = Math.min(Number(url.searchParams.get("limit") ?? "40"), 100);
    const offset = Math.max(Number(url.searchParams.get("offset") ?? "0"), 0);

    const wgerUrl =
      `https://wger.de/api/v2/exerciseinfo/?language=2&limit=${limit}&offset=${offset}`;
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 8000);
    let response: Response;
    try {
      response = await fetch(wgerUrl, {
        headers: { Accept: "application/json" },
        signal: controller.signal,
      });
    } finally {
      clearTimeout(timer);
    }

    if (response.status === 429) {
      return jsonResponse(
        {
          error: "wger API rate limit reached. Cached exercises remain available offline.",
          fallbackReason: "rate_limited",
        },
        429,
      );
    }

    if (!response.ok) {
      return jsonResponse(
        {
          error: `wger upstream error: ${response.status}`,
          fallbackReason: "upstream_unavailable",
        },
        502,
      );
    }

    const payload = (await response.json()) as {
      count?: number;
      results?: WgerExerciseInfo[];
    };

    const exercises = (payload.results ?? [])
      .map(normalizeExercise)
      .filter((item): item is NormalizedExercise => item !== null);

    return jsonResponse({
      source: "wger",
      count: exercises.length,
      total: payload.count ?? exercises.length,
      exercises,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unknown error";
    return jsonResponse({ error: message }, 500);
  }
});
