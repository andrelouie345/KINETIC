-- =============================================================================
-- MMA Technique Tutorials Module
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.mma_tutorials (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL CHECK (
    category IN ('Punches', 'Kicks', 'Elbows & Knees', 'Footwork & Defense', 'Grappling')
  ),
  difficulty TEXT NOT NULL DEFAULT 'Beginner' CHECK (
    difficulty IN ('Beginner', 'Intermediate', 'Pro')
  ),
  stance_notes TEXT NOT NULL DEFAULT '',
  demo_frames JSONB NOT NULL DEFAULT '[]'::jsonb,
  step_by_step JSONB NOT NULL DEFAULT '[]'::jsonb,
  common_mistakes JSONB NOT NULL DEFAULT '[]'::jsonb,
  recommended_drill TEXT NOT NULL DEFAULT '3 × 3:00 Shadowboxing',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.mma_tutorials ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "mma_tutorials_select_all" ON public.mma_tutorials;
CREATE POLICY "mma_tutorials_select_all"
  ON public.mma_tutorials
  FOR SELECT
  USING (true);
