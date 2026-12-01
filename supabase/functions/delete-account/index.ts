// Supabase Edge Function: delete-account
// Authenticated 1-tap account deletion flow for App Store / Google Play
// privacy compliance. Deletes private meal photos in Storage and deletes the
// user from auth.users (cascading to profiles, workouts, sets, meals, etc.).

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

import { corsHeaders, jsonResponse } from "../_shared/cors.ts";

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST" && req.method !== "DELETE") {
    return jsonResponse({ error: "Method not allowed." }, 405);
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return jsonResponse({ error: "Missing Authorization header." }, 401);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

    if (!supabaseUrl || !supabaseAnonKey || !serviceRoleKey) {
      return jsonResponse(
        { error: "Supabase service environment is not configured." },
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
      return jsonResponse({ error: "Unauthorized user session." }, 401);
    }

    // Admin client to remove storage objects and delete the auth user record
    const adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    // Clean up any private meal photos under `<user.id>/`
    const { data: photoObjects } = await adminClient.storage
      .from("meal-photos")
      .list(user.id, { limit: 1000 });

    if (photoObjects && photoObjects.length > 0) {
      const paths = photoObjects.map((obj) => `${user.id}/${obj.name}`);
      await adminClient.storage.from("meal-photos").remove(paths);
    }

    const { error: deleteError } = await adminClient.auth.admin.deleteUser(
      user.id,
    );
    if (deleteError) {
      return jsonResponse(
        { error: `Account deletion failed: ${deleteError.message}` },
        500,
      );
    }

    return jsonResponse({
      deleted: true,
      userId: user.id,
      deletedAt: new Date().toISOString(),
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Unknown error";
    return jsonResponse({ error: message }, 500);
  }
});
