-- =============================================================================
-- Athletic Performance — Phase 5.5 UX, Media, Auth & Content Polish Migration
-- =============================================================================
-- 1. `public.profiles`: biometrics, training preferences, onboarding flag
-- 2. `public.exercises`: `complexity_tier` ('foundation' | 'advanced'),
--    `demo_frames` JSONB (2-frame visual cues), `form_cues` JSONB (3-line cues)
-- 3. `public.athlete_programs`: `image_url` for cached grayscale athlete photos
-- =============================================================================

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS height_cm NUMERIC(5,1)
    CHECK (height_cm IS NULL OR (height_cm >= 80 AND height_cm <= 260)),
  ADD COLUMN IF NOT EXISTS weight_kg NUMERIC(5,1)
    CHECK (weight_kg IS NULL OR (weight_kg >= 25 AND weight_kg <= 300)),
  ADD COLUMN IF NOT EXISTS default_rest_seconds INTEGER NOT NULL DEFAULT 90
    CHECK (default_rest_seconds BETWEEN 15 AND 300),
  ADD COLUMN IF NOT EXISTS audio_cues_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  ADD COLUMN IF NOT EXISTS haptic_cues_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  ADD COLUMN IF NOT EXISTS onboarding_completed BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE public.exercises
  ADD COLUMN IF NOT EXISTS complexity_tier TEXT NOT NULL DEFAULT 'foundation'
    CHECK (complexity_tier IN ('foundation', 'advanced')),
  ADD COLUMN IF NOT EXISTS demo_frames JSONB NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS form_cues JSONB NOT NULL DEFAULT '{}'::jsonb;

CREATE INDEX IF NOT EXISTS idx_exercises_complexity_tier
  ON public.exercises (complexity_tier);

ALTER TABLE public.athlete_programs
  ADD COLUMN IF NOT EXISTS image_url TEXT;

UPDATE public.athlete_programs
SET image_url = hero_image_url
WHERE image_url IS NULL AND hero_image_url IS NOT NULL;
