CREATE TABLE IF NOT EXISTS public.admin_pathway_plans (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
  owner_user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  sailor_id uuid REFERENCES public.sailors(id) ON DELETE SET NULL,
  title text NOT NULL DEFAULT 'Sailing Pathway Plan',
  near_term_goal text NOT NULL DEFAULT 'Represent Singapore in Optimist',
  long_term_goal text NOT NULL DEFAULT 'Olympic Sailing Campaign',
  current_stage text NOT NULL DEFAULT 'optimist_sgp'
    CHECK (current_stage IN ('optimist_sgp', 'ilca4_transition', 'ilca6_youth', 'ilca6_senior_olympic', 'other')),
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.admin_pathway_plans ENABLE ROW LEVEL SECURITY;

CREATE UNIQUE INDEX IF NOT EXISTS admin_pathway_plans_owner_unq
  ON public.admin_pathway_plans (owner_user_id);

CREATE TABLE IF NOT EXISTS public.admin_pathway_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
  plan_id uuid NOT NULL REFERENCES public.admin_pathway_plans(id) ON DELETE CASCADE,
  stage text NOT NULL
    CHECK (stage IN ('optimist_sgp', 'ilca4_transition', 'ilca6_youth', 'ilca6_senior_olympic', 'other')),
  kind text NOT NULL
    CHECK (kind IN ('milestone', 'regatta', 'training_block', 'checkpoint')),
  title text NOT NULL,
  target_date date,
  status text NOT NULL DEFAULT 'planned'
    CHECK (status IN ('planned', 'in_progress', 'completed', 'paused')),
  priority text NOT NULL DEFAULT 'primary'
    CHECK (priority IN ('primary', 'secondary', 'stretch')),
  regatta_event_id uuid REFERENCES public.regatta_events(id) ON DELETE SET NULL,
  metric_target text,
  notes text,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.admin_pathway_items ENABLE ROW LEVEL SECURITY;

CREATE INDEX IF NOT EXISTS admin_pathway_items_plan_stage_idx
  ON public.admin_pathway_items (plan_id, stage, sort_order, target_date);
