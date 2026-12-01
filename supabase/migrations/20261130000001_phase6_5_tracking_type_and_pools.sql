-- =============================================================================
-- Athletic Performance — Tracking Modes & Authentic Discipline Pools Migration
-- =============================================================================
-- Adds `tracking_type` ('weighted_reps' | 'bodyweight_reps' | 'timed_rounds')
-- and `default_round_seconds` to `public.exercises` so the Active Workout
-- Player adapts cleanly across Bodybuilding/Lean, Calisthenics, and MMA drills.

ALTER TABLE public.exercises
  ADD COLUMN IF NOT EXISTS tracking_type TEXT NOT NULL DEFAULT 'weighted_reps'
    CHECK (tracking_type IN ('weighted_reps', 'bodyweight_reps', 'timed_rounds')),
  ADD COLUMN IF NOT EXISTS default_round_seconds INTEGER NOT NULL DEFAULT 180
    CHECK (default_round_seconds BETWEEN 30 AND 600);

CREATE INDEX IF NOT EXISTS idx_exercises_tracking_type
  ON public.exercises (tracking_type);
