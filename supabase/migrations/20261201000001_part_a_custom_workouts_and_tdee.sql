-- =============================================================================
-- Athletic Performance — Final Phase (Part A):
--   1. `public.custom_workouts` & `public.custom_workout_exercises` + RLS
--   2. TDEE biometric & goal fields on `public.profiles`
-- =============================================================================

-- 1. Extend profiles with Mifflin-St Jeor TDEE calculator columns
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS age INTEGER NOT NULL DEFAULT 26
    CHECK (age BETWEEN 13 AND 100),
  ADD COLUMN IF NOT EXISTS sex TEXT NOT NULL DEFAULT 'male'
    CHECK (sex IN ('male', 'female')),
  ADD COLUMN IF NOT EXISTS activity_level TEXT NOT NULL DEFAULT 'moderate'
    CHECK (activity_level IN ('sedentary', 'light', 'moderate', 'active', 'very_active')),
  ADD COLUMN IF NOT EXISTS goal_mode TEXT NOT NULL DEFAULT 'maintain'
    CHECK (goal_mode IN ('cut', 'maintain', 'bulk'));

-- 2. Custom Workouts header table
CREATE TABLE IF NOT EXISTS public.custom_workouts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  discipline TEXT NOT NULL DEFAULT 'Athletic',
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_custom_workouts_user_updated
  ON public.custom_workouts (user_id, updated_at DESC);

DROP TRIGGER IF EXISTS set_custom_workouts_updated_at ON public.custom_workouts;
CREATE TRIGGER set_custom_workouts_updated_at
  BEFORE UPDATE ON public.custom_workouts
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.custom_workouts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "custom_workouts_select_own" ON public.custom_workouts;
CREATE POLICY "custom_workouts_select_own"
  ON public.custom_workouts
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "custom_workouts_insert_own" ON public.custom_workouts;
CREATE POLICY "custom_workouts_insert_own"
  ON public.custom_workouts
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "custom_workouts_update_own" ON public.custom_workouts;
CREATE POLICY "custom_workouts_update_own"
  ON public.custom_workouts
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "custom_workouts_delete_own" ON public.custom_workouts;
CREATE POLICY "custom_workouts_delete_own"
  ON public.custom_workouts
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- 3. Custom Workout Exercises line-items table
CREATE TABLE IF NOT EXISTS public.custom_workout_exercises (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  custom_workout_id UUID NOT NULL REFERENCES public.custom_workouts(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  exercise_id TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0 CHECK (sort_order >= 0),
  target_sets INTEGER NOT NULL DEFAULT 3 CHECK (target_sets BETWEEN 1 AND 20),
  target_reps INTEGER NOT NULL DEFAULT 10 CHECK (target_reps BETWEEN 1 AND 999),
  round_seconds INTEGER NOT NULL DEFAULT 180 CHECK (round_seconds BETWEEN 30 AND 600),
  rest_seconds INTEGER NOT NULL DEFAULT 90 CHECK (rest_seconds BETWEEN 15 AND 600),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_custom_workout_exercises_parent_order
  ON public.custom_workout_exercises (custom_workout_id, sort_order);

DROP TRIGGER IF EXISTS set_custom_workout_exercises_updated_at ON public.custom_workout_exercises;
CREATE TRIGGER set_custom_workout_exercises_updated_at
  BEFORE UPDATE ON public.custom_workout_exercises
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.custom_workout_exercises ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "custom_workout_exercises_select_own" ON public.custom_workout_exercises;
CREATE POLICY "custom_workout_exercises_select_own"
  ON public.custom_workout_exercises
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "custom_workout_exercises_insert_own" ON public.custom_workout_exercises;
CREATE POLICY "custom_workout_exercises_insert_own"
  ON public.custom_workout_exercises
  FOR INSERT
  TO authenticated
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
      SELECT 1
      FROM public.custom_workouts cw
      WHERE cw.id = custom_workout_id AND cw.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "custom_workout_exercises_update_own" ON public.custom_workout_exercises;
CREATE POLICY "custom_workout_exercises_update_own"
  ON public.custom_workout_exercises
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
      SELECT 1
      FROM public.custom_workouts cw
      WHERE cw.id = custom_workout_id AND cw.user_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "custom_workout_exercises_delete_own" ON public.custom_workout_exercises;
CREATE POLICY "custom_workout_exercises_delete_own"
  ON public.custom_workout_exercises
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);
