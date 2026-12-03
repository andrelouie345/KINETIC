// Supabase Edge Function: delete-account
// Authenticated 1-tap account deletion flow for App Store / Google Play
// privacy compliance. Deletes private meal photos in Storage and deletes the
// user from auth.users (cascading to profiles, workouts, sets, meals, etc.).

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

import { corsHeaders, errorResponse, jsonResponse } from "../_shared/cors.ts";

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST" && req.method !== "DELETE") {
    return errorResponse("Method not allowed.", "method_not_allowed", 405);
  }

  try {
    const authHeader = req.headers.get("Authorization")?.trim() ?? "";
    if (!authHeader.startsWith("Bearer ") || authHeader.length <= 7) {
      return errorResponse("Missing or invalid Bearer token.", "unauthorized", 401);
    }

    if (req.method === "POST") {
      const contentLength = Number(req.headers.get("content-length") ?? "0");
      if (contentLength > 0) {
        let body: unknown;
        try {
          body = await req.json();
        } catch {
          return errorResponse("Malformed JSON request body.", "invalid_json", 400);
        }
        if (body !== null && (typeof body !== "object" || Array.isArray(body))) {
          return errorResponse("Request body must be a JSON object.", "invalid_json", 400);
        }
      }
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

    if (!supabaseUrl || !supabaseAnonKey || !serviceRoleKey) {
      return errorResponse(
        "Account deletion service environment is not configured.",
        "server_unconfigured",
        500,
      );
    }

    // Verify caller identity using their JWT
    const userClient = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const {
      data: { user },
      error: authError,
    } = await userClient.auth.getUser();

    if (authError || !user) {
      return errorResponse("Unauthorized user session.", "unauthorized", 401);
    }

    // Admin client to remove storage objects and delete the auth user record
    const adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    // Clean up any private meal photos under `<user.id>/`
    const { data: photoObjects, error: listError } = await adminClient.storage
      .from("meal-photos")
      .list(user.id, { limit: 1000 });

    if (listError) {
      return errorResponse(
        `Failed to inspect user media storage: ${listError.message}`,
        "storage_cleanup_failed",
        500,
      );
    }

    var removedPhotosCount = 0;
    if (photoObjects && photoObjects.length > 0) {
      const paths = photoObjects.map((obj) => `${user.id}/${obj.name}`);
      const { error: removeError } = await adminClient.storage
        .from("meal-photos")
        .remove(paths);
      if (removeError) {
        return errorResponse(
          `Failed to delete user media objects: ${removeError.message}`,
          "storage_cleanup_failed",
          500,
        );
      }
      removedPhotosCount = paths.length;
    }

    const { error: deleteError } = await adminClient.auth.admin.deleteUser(
      user.id,
    );
    if (deleteError) {
      return errorResponse(
        `Account deletion failed: ${deleteError.message}`,
        "account_deletion_failed",
        500,
      );
    }

    return jsonResponse({
      deleted: true,
      userId: user.id,
      removedPhotosCount,
      deletedAt: new Date().toISOString(),
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unknown error";
    return errorResponse(message, "internal_error", 500);
  }
});
