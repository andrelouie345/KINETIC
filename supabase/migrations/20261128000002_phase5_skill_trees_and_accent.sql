-- =============================================================================
-- Athletic Performance — Phase 5 Migration
-- =============================================================================
-- 1. Dynamic Accent Preset persistence on `public.profiles`
-- 2. `public.skill_nodes` (Calisthenics & MMA progression trees)
-- 3. `public.user_skill_progress` (per-user unlocked / mastered milestones + RLS)
-- =============================================================================

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS accent_preset_key TEXT NOT NULL DEFAULT 'signal_green'
    CHECK (accent_preset_key IN (
      'signal_green',
      'kinetic_orange',
      'electric_blue',
      'crimson'
    ));

-- =============================================================================
-- SKILL NODES (Calisthenics & MMA Discipline Progression Catalog)
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.skill_nodes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT NOT NULL UNIQUE,
  discipline TEXT NOT NULL
    CHECK (discipline IN ('Calisthenics', 'MMA')),
  branch TEXT NOT NULL,
  tier_order INTEGER NOT NULL CHECK (tier_order >= 1),
  parent_node_id UUID REFERENCES public.skill_nodes(id) ON DELETE SET NULL,
  exercise_id UUID REFERENCES public.exercises(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  metric_type TEXT NOT NULL DEFAULT 'reps'
    CHECK (metric_type IN ('reps', 'hold_seconds')),
  target_value INTEGER NOT NULL CHECK (target_value > 0),
  match_keywords TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_skill_nodes_discipline_branch
  ON public.skill_nodes (discipline, branch, tier_order);

CREATE INDEX IF NOT EXISTS idx_skill_nodes_parent
  ON public.skill_nodes (parent_node_id)
  WHERE parent_node_id IS NOT NULL;

CREATE TRIGGER set_skill_nodes_updated_at
  BEFORE UPDATE ON public.skill_nodes
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.skill_nodes ENABLE ROW LEVEL SECURITY;

CREATE POLICY "skill_nodes_select_public"
  ON public.skill_nodes
  FOR SELECT
  TO authenticated, anon
  USING (TRUE);

-- =============================================================================
-- USER SKILL PROGRESS (Unlocked & Mastered Milestones with Owner-Only RLS)
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.user_skill_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  skill_node_id UUID NOT NULL REFERENCES public.skill_nodes(id) ON DELETE CASCADE,
  status TEXT NOT NULL DEFAULT 'unlocked'
    CHECK (status IN ('locked', 'unlocked', 'mastered')),
  best_value INTEGER NOT NULL DEFAULT 0 CHECK (best_value >= 0),
  unlocked_at TIMESTAMPTZ,
  mastered_at TIMESTAMPTZ,
  source_workout_id UUID REFERENCES public.workouts(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT user_skill_progress_unique UNIQUE (user_id, skill_node_id)
);

CREATE INDEX IF NOT EXISTS idx_user_skill_progress_user
  ON public.user_skill_progress (user_id, status);

CREATE TRIGGER set_user_skill_progress_updated_at
  BEFORE UPDATE ON public.user_skill_progress
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

ALTER TABLE public.user_skill_progress ENABLE ROW LEVEL SECURITY;

CREATE POLICY "user_skill_progress_select_own"
  ON public.user_skill_progress
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "user_skill_progress_insert_own"
  ON public.user_skill_progress
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "user_skill_progress_update_own"
  ON public.user_skill_progress
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "user_skill_progress_delete_own"
  ON public.user_skill_progress
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);
