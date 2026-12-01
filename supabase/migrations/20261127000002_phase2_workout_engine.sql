-- =============================================================================
-- Athletic Performance — Phase 2 Additive Migration
-- =============================================================================
-- Extends:
--   - public.exercises: contraindicated injury flags & discipline suitability
--   - public.workouts: discipline, readiness check scores, recovery mode flag
--   - public.athlete_programs: discipline tag, rest_multipliers, fueling_split
-- =============================================================================

ALTER TABLE public.exercises
  ADD COLUMN IF NOT EXISTS disciplines TEXT[] NOT NULL DEFAULT ARRAY['Athletic'],
  ADD COLUMN IF NOT EXISTS contraindicated_injuries TEXT[] NOT NULL DEFAULT '{}';

CREATE INDEX IF NOT EXISTS idx_exercises_disciplines
  ON public.exercises USING GIN (disciplines);

CREATE INDEX IF NOT EXISTS idx_exercises_contraindicated_injuries
  ON public.exercises USING GIN (contraindicated_injuries);

ALTER TABLE public.workouts
  ADD COLUMN IF NOT EXISTS discipline TEXT NOT NULL DEFAULT 'Athletic'
    CHECK (discipline IN ('Athletic', 'Lean', 'Calisthenics', 'MMA')),
  ADD COLUMN IF NOT EXISTS readiness_sleep INTEGER
    CHECK (readiness_sleep IS NULL OR readiness_sleep BETWEEN 1 AND 5),
  ADD COLUMN IF NOT EXISTS readiness_soreness INTEGER
    CHECK (readiness_soreness IS NULL OR readiness_soreness BETWEEN 1 AND 5),
  ADD COLUMN IF NOT EXISTS recovery_mode BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE public.athlete_programs
  ADD COLUMN IF NOT EXISTS discipline TEXT NOT NULL DEFAULT 'Athletic'
    CHECK (discipline IN ('Athletic', 'Lean', 'Calisthenics', 'MMA')),
  ADD COLUMN IF NOT EXISTS rest_multipliers JSONB NOT NULL
    DEFAULT '{"rookie": 1.25, "amateur": 1.10, "pro": 1.00}'::jsonb
    CHECK (
      jsonb_typeof(rest_multipliers) = 'object'
      AND (rest_multipliers ? 'rookie')
      AND (rest_multipliers ? 'amateur')
      AND (rest_multipliers ? 'pro')
    ),
  ADD COLUMN IF NOT EXISTS fueling_split JSONB NOT NULL DEFAULT '{}'::jsonb;
