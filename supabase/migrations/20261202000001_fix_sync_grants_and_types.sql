-- =============================================================================
-- Migration: Fix Online Sync Privileges (GRANTs), Slug/UUID Types & Auth Profile Backfill
-- Resolves:
--   1. SQLSTATE 42501 ("permission denied for table ...") for anon & authenticated roles
--   2. SQLSTATE 22P02 ("invalid input syntax for type uuid") on workouts.program_id,
--      user_skill_progress.skill_node_id, and user_skill_progress.source_workout_id
--   3. Allows 'ai_estimate' alongside 'vision_ai' in saved_meals & meal_logs source CHECK
--   4. Backfills missing public.profiles rows for any existing auth.users accounts
--   5. Reloads PostgREST schema cache
-- =============================================================================

-- 1. Schema & Table Grants (RLS policies filter rows AFTER table privileges pass)
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;

GRANT SELECT ON public.exercises TO anon, authenticated;
GRANT SELECT ON public.athlete_programs TO anon, authenticated;
GRANT SELECT ON public.skill_nodes TO anon, authenticated;
GRANT SELECT ON public.mma_tutorials TO anon, authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO service_role;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO authenticated;

-- 2. Allow slug IDs ('ath-kobe-666', 'skill-cal-pushup') in synced FK columns
ALTER TABLE public.workouts
  DROP CONSTRAINT IF EXISTS workouts_program_id_fkey;

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'workouts'
      AND column_name = 'program_id'
      AND data_type = 'uuid'
  ) THEN
    ALTER TABLE public.workouts
      ALTER COLUMN program_id TYPE TEXT USING program_id::text;
  END IF;
END;
$$;

ALTER TABLE public.user_skill_progress
  DROP CONSTRAINT IF EXISTS user_skill_progress_skill_node_id_fkey,
  DROP CONSTRAINT IF EXISTS user_skill_progress_source_workout_id_fkey;

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'user_skill_progress'
      AND column_name = 'skill_node_id'
      AND data_type = 'uuid'
  ) THEN
    ALTER TABLE public.user_skill_progress
      ALTER COLUMN skill_node_id TYPE TEXT USING skill_node_id::text;
  END IF;

  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'user_skill_progress'
      AND column_name = 'source_workout_id'
      AND data_type = 'uuid'
  ) THEN
    ALTER TABLE public.user_skill_progress
      ALTER COLUMN source_workout_id TYPE TEXT USING source_workout_id::text;
  END IF;
END;
$$;

-- 3. Ensure saved_meals & meal_logs accept 'ai_estimate' alongside 'vision_ai'
DO $$
DECLARE
  c_name TEXT;
BEGIN
  FOR c_name IN
    SELECT conname FROM pg_constraint
    WHERE conrelid = 'public.saved_meals'::regclass
      AND contype = 'c'
      AND pg_get_constraintdef(oid) LIKE '%source%'
  LOOP
    EXECUTE format('ALTER TABLE public.saved_meals DROP CONSTRAINT IF EXISTS %I', c_name);
  END LOOP;

  ALTER TABLE public.saved_meals
    ADD CONSTRAINT saved_meals_source_check
    CHECK (source IN ('open_food_facts', 'usda', 'vision_ai', 'ai_estimate', 'custom'));

  FOR c_name IN
    SELECT conname FROM pg_constraint
    WHERE conrelid = 'public.meal_logs'::regclass
      AND contype = 'c'
      AND pg_get_constraintdef(oid) LIKE '%source%'
  LOOP
    EXECUTE format('ALTER TABLE public.meal_logs DROP CONSTRAINT IF EXISTS %I', c_name);
  END LOOP;

  ALTER TABLE public.meal_logs
    ADD CONSTRAINT meal_logs_source_check
    CHECK (source IN ('open_food_facts', 'usda', 'vision_ai', 'ai_estimate', 'custom', 'saved_meal'));
END;
$$;

-- 4. Backfill profiles for any existing auth.users without a profile row
INSERT INTO public.profiles (id, display_name)
SELECT
  id,
  COALESCE(raw_user_meta_data ->> 'display_name', split_part(email, '@', 1))
FROM auth.users
ON CONFLICT (id) DO NOTHING;

-- 5. Ask PostgREST to reload schema & privilege cache immediately
NOTIFY pgrst, 'reload schema';
