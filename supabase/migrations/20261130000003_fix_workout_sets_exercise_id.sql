-- =============================================================================
-- Migration: Fix workout_sets.exercise_id type mismatch
--
-- Problem: The Flutter app stores exercise IDs as slug strings like
--   'ex-barbell-bench-press', but workout_sets.exercise_id was defined as
--   UUID FK → exercises.id. Supabase rejects the slug → sync RETRY loop.
--
-- Fix: Change exercise_id to TEXT (keep slug), add slug column to exercises.
-- =============================================================================

-- 1. Add a slug column to exercises (derived from wger_id or name) so we can
--    look exercises up by either UUID or slug.
ALTER TABLE public.exercises
  ADD COLUMN IF NOT EXISTS slug TEXT;

-- Backfill slugs for existing seeded exercises using their name.
-- Format: lowercase, spaces → hyphens, stripped non-alphanum, prefixed 'ex-'
UPDATE public.exercises
SET slug = 'ex-' || lower(regexp_replace(name, '[^a-zA-Z0-9]+', '-', 'g'))
WHERE slug IS NULL;

-- Make slug unique so lookups are reliable.
CREATE UNIQUE INDEX IF NOT EXISTS idx_exercises_slug ON public.exercises (slug)
  WHERE slug IS NOT NULL;

-- 2. Drop the FK constraint + change exercise_id to TEXT on workout_sets.
--    We do this via a new column swap because Postgres can't directly ALTER
--    a column involved in a FK to a different type.

-- 2a. Add temporary text column.
ALTER TABLE public.workout_sets
  ADD COLUMN IF NOT EXISTS exercise_slug TEXT;

-- 2b. Backfill exercise_slug from exercises.slug where UUID matched.
UPDATE public.workout_sets ws
SET exercise_slug = e.slug
FROM public.exercises e
WHERE ws.exercise_id::text = e.id::text
  AND e.slug IS NOT NULL;

-- 2c. Drop old FK column.
ALTER TABLE public.workout_sets DROP COLUMN IF EXISTS exercise_id;

-- 2d. Rename exercise_slug → exercise_id.
ALTER TABLE public.workout_sets RENAME COLUMN exercise_slug TO exercise_id;

-- 2e. Add NOT NULL (allow existing NULLs only during migration window, then
--     tighten with a default for safety).
ALTER TABLE public.workout_sets
  ALTER COLUMN exercise_id SET DEFAULT 'ex-unknown';

-- 3. Recreate the index we lost when dropping the column.
DROP INDEX IF EXISTS idx_workout_sets_user_exercise;
CREATE INDEX IF NOT EXISTS idx_workout_sets_user_exercise
  ON public.workout_sets (user_id, exercise_id, completed_at DESC);

DROP INDEX IF EXISTS idx_workout_sets_user_prs;
CREATE INDEX IF NOT EXISTS idx_workout_sets_user_prs
  ON public.workout_sets (user_id, exercise_id, e1rm_kg DESC)
  WHERE is_pr = TRUE;

-- 4. RLS policies already reference user_id only — no changes needed.
