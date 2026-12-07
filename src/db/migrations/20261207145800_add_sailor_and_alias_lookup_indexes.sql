-- Lookup and sort indexes for sailor directory, import candidate matching, and alias joins.
CREATE INDEX IF NOT EXISTS sailors_name_idx ON public.sailors (name);
CREATE INDEX IF NOT EXISTS sailors_lower_name_idx ON public.sailors (lower(name));
CREATE INDEX IF NOT EXISTS sailors_sail_number_idx ON public.sailors (sail_number);
CREATE INDEX IF NOT EXISTS sailor_aliases_sailor_id_idx ON public.sailor_aliases (sailor_id);
CREATE INDEX IF NOT EXISTS sailor_aliases_lower_alias_name_idx ON public.sailor_aliases (lower(alias_name));
