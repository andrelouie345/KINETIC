-- =============================================================================
-- Athletic Performance — Phase 1 Initial Schema & Row Level Security (RLS)
-- =============================================================================
-- Tables:
--   1. public.profiles          (user goals, equipment, injury flags, theme)
--   2. public.exercises         (wger-aligned catalog + primary/secondary muscles)
--   3. public.athlete_programs  (famous athlete templates + Rookie/Amateur/Pro tiers)
--   4. public.workouts          (training sessions)
--   5. public.workout_sets      (reps, weight, stored e1RM, PR tracking)
--   6. public.saved_meals       (reusable templates & favorite foods)
--   7. public.meal_logs         (daily nutrition logs from OFF/USDA/Vision/custom)
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- -----------------------------------------------------------------------------
-- Shared trigger helpers
-- -----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

-- =============================================================================
-- 1. PROFILES
-- =============================================================================

CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name TEXT,
  avatar_url TEXT,
  unit_system TEXT NOT NULL DEFAULT 'metric'
    CHECK (unit_system IN ('metric', 'imperial')),
  primary_goal TEXT NOT NULL DEFAULT 'athletic_performance'
    CHECK (primary_goal IN (
      'hypertrophy',
      'strength',
      'fat_loss',
      'endurance',
      'athletic_performance',
      'recomposition'
    )),
  secondary_goals TEXT[] NOT NULL DEFAULT '{}',
  available_equipment TEXT[] NOT NULL DEFAULT '{}',
  injury_flags TEXT[] NOT NULL DEFAULT '{}',
  daily_calorie_target INTEGER
    CHECK (daily_calorie_target IS NULL OR daily_calorie_target > 0),
  daily_protein_g INTEGER
    CHECK (daily_protein_g IS NULL OR daily_protein_g >= 0),
  daily_carbs_g INTEGER
    CHECK (daily_carbs_g IS NULL OR daily_carbs_g >= 0),
  daily_fat_g INTEGER
    CHECK (daily_fat_g IS NULL OR daily_fat_g >= 0),
  theme_preference TEXT NOT NULL DEFAULT 'dark'
    CHECK (theme_preference IN ('dark', 'light', 'system')),
  accent_color_hex TEXT
    CHECK (accent_color_hex IS NULL OR accent_color_hex ~ '^#[0-9A-Fa-f]{6}$'),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER set_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

-- Automatically provision a profile row on Supabase Auth signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, display_name)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data ->> 'display_name', split_part(NEW.email, '@', 1))
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "profiles_select_own"
  ON public.profiles
  FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

CREATE POLICY "profiles_insert_own"
  ON public.profiles
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

CREATE POLICY "profiles_update_own"
  ON public.profiles
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

CREATE POLICY "profiles_delete_own"
  ON public.profiles
  FOR DELETE
  TO authenticated
  USING (auth.uid() = id);

-- =============================================================================
-- 2. EXERCISES (wger REST API v2 compatible + custom user exercises)
-- =============================================================================

CREATE TABLE public.exercises (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  wger_id INTEGER UNIQUE,
  wger_uuid UUID UNIQUE,
  name TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  category TEXT NOT NULL,
  primary_muscles TEXT[] NOT NULL DEFAULT '{}',
  secondary_muscles TEXT[] NOT NULL DEFAULT '{}',
  equipment TEXT[] NOT NULL DEFAULT '{}',
  image_url TEXT,
  is_custom BOOLEAN NOT NULL DEFAULT FALSE,
  created_by UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT exercises_ownership_check CHECK (
    (is_custom = FALSE AND created_by IS NULL)
    OR (is_custom = TRUE AND created_by IS NOT NULL)
  )
);

CREATE INDEX idx_exercises_category ON public.exercises (category);
CREATE INDEX idx_exercises_created_by ON public.exercises (created_by)
  WHERE created_by IS NOT NULL;
CREATE INDEX idx_exercises_primary_muscles ON public.exercises USING GIN (primary_muscles);
CREATE INDEX idx_exercises_secondary_muscles ON public.exercises USING GIN (secondary_muscles);
CREATE INDEX idx_exercises_equipment ON public.exercises USING GIN (equipment);

CREATE TRIGGER set_exercises_updated_at
  BEFORE UPDATE ON public.exercises
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.exercises ENABLE ROW LEVEL SECURITY;

-- Global catalog exercises are readable by everyone; custom exercises are private to their creator
CREATE POLICY "exercises_select_catalog_or_own"
  ON public.exercises
  FOR SELECT
  TO authenticated, anon
  USING (
    is_custom = FALSE
    OR (auth.uid() IS NOT NULL AND created_by = auth.uid())
  );

CREATE POLICY "exercises_insert_custom_own"
  ON public.exercises
  FOR INSERT
  TO authenticated
  WITH CHECK (is_custom = TRUE AND created_by = auth.uid());

CREATE POLICY "exercises_update_custom_own"
  ON public.exercises
  FOR UPDATE
  TO authenticated
  USING (is_custom = TRUE AND created_by = auth.uid())
  WITH CHECK (is_custom = TRUE AND created_by = auth.uid());

CREATE POLICY "exercises_delete_custom_own"
  ON public.exercises
  FOR DELETE
  TO authenticated
  USING (is_custom = TRUE AND created_by = auth.uid());

-- =============================================================================
-- 3. ATHLETE PROGRAMS (Famous Athlete Templates + Difficulty Tier Multipliers)
-- =============================================================================

CREATE TABLE public.athlete_programs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT NOT NULL UNIQUE,
  athlete_name TEXT NOT NULL,
  title TEXT NOT NULL,
  sport TEXT NOT NULL,
  summary TEXT NOT NULL,
  hero_image_url TEXT,
  duration_weeks INTEGER NOT NULL CHECK (duration_weeks > 0),
  days_per_week INTEGER NOT NULL CHECK (days_per_week BETWEEN 1 AND 7),
  difficulty_tier TEXT NOT NULL DEFAULT 'amateur'
    CHECK (difficulty_tier IN ('rookie', 'amateur', 'pro')),
  difficulty_multiplier NUMERIC(4,2) NOT NULL DEFAULT 0.85
    CHECK (difficulty_multiplier > 0 AND difficulty_multiplier <= 2.00),
  tier_multipliers JSONB NOT NULL DEFAULT '{"rookie": 0.65, "amateur": 0.85, "pro": 1.00}'::jsonb
    CHECK (
      jsonb_typeof(tier_multipliers) = 'object'
      AND (tier_multipliers ? 'rookie')
      AND (tier_multipliers ? 'amateur')
      AND (tier_multipliers ? 'pro')
    ),
  focus_tags TEXT[] NOT NULL DEFAULT '{}',
  required_equipment TEXT[] NOT NULL DEFAULT '{}',
  schedule_template JSONB NOT NULL DEFAULT '[]'::jsonb,
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_athlete_programs_sport ON public.athlete_programs (sport);
CREATE INDEX idx_athlete_programs_difficulty_tier ON public.athlete_programs (difficulty_tier);
CREATE INDEX idx_athlete_programs_focus_tags ON public.athlete_programs USING GIN (focus_tags);

CREATE TRIGGER set_athlete_programs_updated_at
  BEFORE UPDATE ON public.athlete_programs
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.athlete_programs ENABLE ROW LEVEL SECURITY;

-- Published athlete programs are publicly readable; writes are restricted to service_role
CREATE POLICY "athlete_programs_select_published"
  ON public.athlete_programs
  FOR SELECT
  TO authenticated, anon
  USING (is_published = TRUE);

-- =============================================================================
-- 4. WORKOUTS
-- =============================================================================

CREATE TABLE public.workouts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  program_id UUID REFERENCES public.athlete_programs(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  notes TEXT,
  difficulty_tier TEXT
    CHECK (difficulty_tier IS NULL OR difficulty_tier IN ('rookie', 'amateur', 'pro')),
  started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at TIMESTAMPTZ,
  duration_seconds INTEGER CHECK (duration_seconds IS NULL OR duration_seconds >= 0),
  total_volume_kg NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (total_volume_kg >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT workouts_completed_after_started CHECK (
    completed_at IS NULL OR completed_at >= started_at
  )
);

CREATE INDEX idx_workouts_user_started ON public.workouts (user_id, started_at DESC);
CREATE INDEX idx_workouts_program_id ON public.workouts (program_id)
  WHERE program_id IS NOT NULL;

CREATE TRIGGER set_workouts_updated_at
  BEFORE UPDATE ON public.workouts
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.workouts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "workouts_select_own"
  ON public.workouts
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "workouts_insert_own"
  ON public.workouts
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "workouts_update_own"
  ON public.workouts
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "workouts_delete_own"
  ON public.workouts
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- =============================================================================
-- 5. WORKOUT SETS (Reps, Weight, Stored Epley e1RM, PR Flags)
-- =============================================================================

CREATE TABLE public.workout_sets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workout_id UUID NOT NULL REFERENCES public.workouts(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  exercise_id UUID NOT NULL REFERENCES public.exercises(id) ON DELETE RESTRICT,
  set_number INTEGER NOT NULL CHECK (set_number > 0),
  set_type TEXT NOT NULL DEFAULT 'working'
    CHECK (set_type IN ('warmup', 'working', 'dropset', 'failure', 'amrap')),
  reps INTEGER NOT NULL CHECK (reps >= 0),
  weight_kg NUMERIC(7,2) NOT NULL DEFAULT 0 CHECK (weight_kg >= 0),
  rpe NUMERIC(3,1) CHECK (rpe IS NULL OR (rpe >= 1.0 AND rpe <= 10.0)),
  rest_seconds INTEGER CHECK (rest_seconds IS NULL OR rest_seconds >= 0),
  e1rm_kg NUMERIC(7,2) GENERATED ALWAYS AS (
    CASE
      WHEN reps <= 0 OR weight_kg <= 0 THEN 0::NUMERIC(7,2)
      WHEN reps = 1 THEN weight_kg
      ELSE ROUND((weight_kg * (1 + reps / 30.0))::NUMERIC, 2)
    END
  ) STORED,
  is_pr BOOLEAN NOT NULL DEFAULT FALSE,
  pr_type TEXT
    CHECK (pr_type IS NULL OR pr_type IN ('weight', 'e1rm', 'volume', 'reps')),
  completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_workout_sets_workout_order ON public.workout_sets (workout_id, set_number);
CREATE INDEX idx_workout_sets_user_exercise ON public.workout_sets (user_id, exercise_id, completed_at DESC);
CREATE INDEX idx_workout_sets_user_prs ON public.workout_sets (user_id, exercise_id, e1rm_kg DESC)
  WHERE is_pr = TRUE;

CREATE TRIGGER set_workout_sets_updated_at
  BEFORE UPDATE ON public.workout_sets
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.workout_sets ENABLE ROW LEVEL SECURITY;

CREATE POLICY "workout_sets_select_own"
  ON public.workout_sets
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "workout_sets_insert_own"
  ON public.workout_sets
  FOR INSERT
  TO authenticated
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
      SELECT 1
      FROM public.workouts w
      WHERE w.id = workout_id AND w.user_id = auth.uid()
    )
  );

CREATE POLICY "workout_sets_update_own"
  ON public.workout_sets
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
      SELECT 1
      FROM public.workouts w
      WHERE w.id = workout_id AND w.user_id = auth.uid()
    )
  );

CREATE POLICY "workout_sets_delete_own"
  ON public.workout_sets
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- =============================================================================
-- 6. SAVED MEALS (Reusable Templates & Favorites)
-- =============================================================================

CREATE TABLE public.saved_meals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  barcode TEXT,
  source TEXT NOT NULL DEFAULT 'custom'
    CHECK (source IN ('open_food_facts', 'usda', 'vision_ai', 'custom')),
  external_food_id TEXT,
  serving_size_g NUMERIC(8,2) CHECK (serving_size_g IS NULL OR serving_size_g > 0),
  serving_label TEXT,
  calories NUMERIC(8,2) NOT NULL DEFAULT 0 CHECK (calories >= 0),
  protein_g NUMERIC(7,2) NOT NULL DEFAULT 0 CHECK (protein_g >= 0),
  carbs_g NUMERIC(7,2) NOT NULL DEFAULT 0 CHECK (carbs_g >= 0),
  fat_g NUMERIC(7,2) NOT NULL DEFAULT 0 CHECK (fat_g >= 0),
  fiber_g NUMERIC(7,2) NOT NULL DEFAULT 0 CHECK (fiber_g >= 0),
  ingredients JSONB NOT NULL DEFAULT '[]'::jsonb,
  image_url TEXT,
  is_favorite BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_saved_meals_user_fav ON public.saved_meals (user_id, is_favorite DESC, name);
CREATE INDEX idx_saved_meals_barcode ON public.saved_meals (barcode)
  WHERE barcode IS NOT NULL;

CREATE TRIGGER set_saved_meals_updated_at
  BEFORE UPDATE ON public.saved_meals
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.saved_meals ENABLE ROW LEVEL SECURITY;

CREATE POLICY "saved_meals_select_own"
  ON public.saved_meals
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "saved_meals_insert_own"
  ON public.saved_meals
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "saved_meals_update_own"
  ON public.saved_meals
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "saved_meals_delete_own"
  ON public.saved_meals
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- =============================================================================
-- 7. MEAL LOGS
-- =============================================================================

CREATE TABLE public.meal_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  saved_meal_id UUID REFERENCES public.saved_meals(id) ON DELETE SET NULL,
  meal_type TEXT NOT NULL DEFAULT 'snack'
    CHECK (meal_type IN (
      'breakfast',
      'lunch',
      'dinner',
      'snack',
      'pre_workout',
      'post_workout'
    )),
  name TEXT NOT NULL,
  source TEXT NOT NULL DEFAULT 'custom'
    CHECK (source IN ('open_food_facts', 'usda', 'vision_ai', 'custom', 'saved_meal')),
  external_food_id TEXT,
  barcode TEXT,
  servings NUMERIC(6,2) NOT NULL DEFAULT 1.00 CHECK (servings > 0),
  calories NUMERIC(8,2) NOT NULL DEFAULT 0 CHECK (calories >= 0),
  protein_g NUMERIC(7,2) NOT NULL DEFAULT 0 CHECK (protein_g >= 0),
  carbs_g NUMERIC(7,2) NOT NULL DEFAULT 0 CHECK (carbs_g >= 0),
  fat_g NUMERIC(7,2) NOT NULL DEFAULT 0 CHECK (fat_g >= 0),
  fiber_g NUMERIC(7,2) NOT NULL DEFAULT 0 CHECK (fiber_g >= 0),
  photo_url TEXT,
  ai_confidence NUMERIC(4,3)
    CHECK (ai_confidence IS NULL OR (ai_confidence >= 0 AND ai_confidence <= 1)),
  logged_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_meal_logs_user_logged_at ON public.meal_logs (user_id, logged_at DESC);
CREATE INDEX idx_meal_logs_user_type_logged_at ON public.meal_logs (user_id, meal_type, logged_at DESC);

CREATE TRIGGER set_meal_logs_updated_at
  BEFORE UPDATE ON public.meal_logs
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.meal_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "meal_logs_select_own"
  ON public.meal_logs
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "meal_logs_insert_own"
  ON public.meal_logs
  FOR INSERT
  TO authenticated
  WITH CHECK (
    auth.uid() = user_id
    AND (
      saved_meal_id IS NULL
      OR EXISTS (
        SELECT 1
        FROM public.saved_meals sm
        WHERE sm.id = saved_meal_id AND sm.user_id = auth.uid()
      )
    )
  );

CREATE POLICY "meal_logs_update_own"
  ON public.meal_logs
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (
    auth.uid() = user_id
    AND (
      saved_meal_id IS NULL
      OR EXISTS (
        SELECT 1
        FROM public.saved_meals sm
        WHERE sm.id = saved_meal_id AND sm.user_id = auth.uid()
      )
    )
  );

CREATE POLICY "meal_logs_delete_own"
  ON public.meal_logs
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);
