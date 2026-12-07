-- Drop redundant index that duplicates the leading column of
-- regatta_race_results_regatta_result_id_race_number_key.
DROP INDEX IF EXISTS regatta_race_results_result_id_idx;
