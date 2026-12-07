-- Daily audit 2026-12-07 (Items 1-3):
--   1. Mark result_import_monitors reviewed for 2026 QIODA & 58th All Japan Optimist 2026
--   2. Fix Taiwanese (TPE) nationality on Kaohsiung Lotus Pond Optimist Regatta 2026 sailors mislabeled as JPN
--   3. Merge 19 verified cross-script duplicate sailor pairs (1 All Japan ILCA 4 + 18 Kaohsiung/Taiwanese)

BEGIN;

-- ============================================================================
-- 1. Result Import Monitor Reviews
-- ============================================================================

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Verified all 5 PDFs on pdscbowen.org.au/events are NOR/SI/NTC (including Sail Bowen SI); all 3 QIODA sheets (Open 10, Intermediate 9, Green 10) already imported.'
    )
WHERE event_id = 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid;

UPDATE public.result_import_monitors
SET event_url = 'https://www.racingrulesofsailing.org/documents/13749/event',
    report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Final results PDF (documents/217030, 90 entries, 4 races) already imported and verified; no newer documents on RRS 13749/event.'
    )
WHERE event_id = 'b64dc3db-0caa-4555-8ec2-1f216344cb88'::uuid;

-- ============================================================================
-- 2. Verified Nationality Corrections (Kaohsiung / TPE mislabeled JPN)
-- ============================================================================

UPDATE public.sailors
SET nationality = 'TPE',
    updated_at = now()
WHERE id IN (
  '0f06d2ea-ec04-5a9b-9866-1041a90d98b6'::uuid, -- 莊浚禾 (merged below)
  '112f4dc1-5ace-5548-9d2b-f78427d4f11a'::uuid, -- 莊昀昊 (merged below)
  'd7176cef-2d33-5031-b533-c8d4f96536e3'::uuid, -- 葉雨橋 (merged below)
  '45021574-c745-5702-8cc0-45d7fea434d0'::uuid, -- 邱皓騏 (高雄市鹽埕國中)
  '837a4747-c6d9-5336-bdfd-fa399d31d018'::uuid, -- 黃士宸 (高雄市鹽埕國中)
  '85eee6c7-4216-5122-824d-3e430dae11e3'::uuid, -- 陳沛欣 (高雄市鹽埕國中)
  'adbfc06f-b06e-5c12-96a8-a75b03056a79'::uuid, -- 武珈而 (高雄市鹽埕國中)
  'cdd14486-ea7b-5feb-8288-59135b29eff5'::uuid, -- 李竑胤 (光榮國小)
  '4850f440-5c31-5427-afba-e967b046ecc5'::uuid, -- 林芙恩 (光榮國小)
  '55db9c1d-9f1a-58c1-b39b-396f5143ce09'::uuid  -- 潘奕成 (光榮國小)
)
AND nationality IS DISTINCT FROM 'TPE';

-- ============================================================================
-- 3. Verified Cross-Script Sailor Merges (19 pairs, 0 keep_separate conflicts)
-- ============================================================================

DO $$
DECLARE
  v_pair record;
  v_now timestamptz := clock_timestamp();
BEGIN
  FOR v_pair IN
    SELECT * FROM (VALUES
      ('3b10db54-7fe7-54d1-909f-e1447259a7d9'::uuid, '6b018765-b6a9-5682-ada3-f3002829594e'::uuid, '莊 永睿', 'Yong Ray Chuang', 'Same TPE ILCA 4 athlete (sail 221094 across 2025-2026 regattas & 2026 All Japan ILCA 4).'),
      ('05ef05ed-de03-5ef3-99ff-ea5a5a2c400c'::uuid, 'bbe13c8b-4ee2-57fd-af74-84ba978b0bf3'::uuid, '劉展睿', 'Chan-Jui Liu', 'Same TPE athlete (TPE 771, 舊城蓮潭帆船隊).'),
      ('a8618d22-2b63-54e5-8e4e-7e23988e21d4'::uuid, '7b5e9e3f-885d-5e04-9f8b-044cd97414e3'::uuid, '李鄞秱', 'Yin-Tung Lee', 'Same TPE athlete (TPE 525, 澎湖帆船協會).'),
      ('f88432d8-b989-5739-96da-f97c08264576'::uuid, 'c9629945-7f1b-51a9-a04a-b189e950e511'::uuid, '林晉立', 'Chin-Li Lin', 'Same TPE athlete (TPE 355, 台北市體育總會帆船協會).'),
      ('3f9a1820-0782-5cff-85ca-76b6e3f15b41'::uuid, '08350803-1171-57de-a0b6-4c9f6f8a4771'::uuid, '莊昀澐', 'Yun-Yun Chuang', 'Same TPE athlete (TPE 772, 舊城蓮潭帆船隊).'),
      ('bbb68309-cdee-5f16-a30d-f4abb363b2bb'::uuid, '5ffedc80-dc4c-5c6c-832a-dfb8118c82c2'::uuid, '莊濬綸', 'Chun-Lun Chuang', 'Same TPE athlete (TPE 353, 台北市體育總會帆船協會).'),
      ('8071ecc3-e9f1-5d49-a060-1ad493757457'::uuid, '2c9932ca-baf4-50d8-81d9-db4b948667db'::uuid, '葉罡均', 'Kang-Chun Yeh', 'Same TPE athlete (TPE 928, 高雄/港都帆船隊).'),
      ('bfa0219a-67e5-5946-9961-2d4ca239fb12'::uuid, '7f05991f-650b-5825-89e3-27d05b8aba9a'::uuid, '覃道胤', 'Tao-Yin Tan', 'Same TPE athlete (TPE 360, 台北市體育總會帆船協會).'),
      ('860d4273-515d-5f09-9cec-809b3bce8f05'::uuid, '0e7373c9-08a9-5ed7-9193-a49820138f4b'::uuid, '趙泰程', 'Tai-Cheng Chao', 'Same TPE athlete (TPE 017, 高雄市鹽埕國中).'),
      ('1863a8e3-e5f0-550e-8699-0851567d3dba'::uuid, 'a1036258-40db-56bc-91e4-219d20c32d19'::uuid, '郭侑軒', 'Yu-Hsuan Kuo', 'Same TPE athlete (TPE 356, 台北市體育總會帆船協會).'),
      ('24b5a6da-af4a-5013-8370-8a6979339211'::uuid, '5af9588b-6ef2-5b2f-8726-7288ca98dd37'::uuid, '陳振豐', 'Chen-Feng Chen', 'Same TPE athlete (TPE 555, 澎湖帆船協會).'),
      ('3d3bd969-eb52-540b-9e7d-90749216f05e'::uuid, '4236390e-1f4d-5242-b2eb-e676bd551f60'::uuid, '陳映宇', 'Ying-Yu Chen', 'Same TPE athlete (TPE 775, 舊城蓮潭帆船隊).'),
      ('5ed0c271-87f9-57c1-9005-bd5875abf12b'::uuid, 'd76e6581-d1b0-5211-a72d-88ac7a602f51'::uuid, '陳詠詠', 'Yung-Yung Chen', 'Same TPE athlete (TPE 361, 台北市體育總會帆船協會).'),
      ('fcb2c685-1ce3-553e-810c-57c49ef33f59'::uuid, '27fd04c9-03a2-5dbc-9c25-075401cb66d1'::uuid, '魯恩琦', 'En-Chi Lu', 'Same TPE athlete (TPE 517, 澎湖帆船協會).'),
      ('e849c925-7f09-5f76-ac43-fa9fc38c6cbc'::uuid, '42ef2ae2-4817-54ae-b791-c8b9aaea9d53'::uuid, '黃佶康', 'Chi-Kang Huang', 'Same TPE athlete (TPE 535, 澎湖帆船協會).'),
      ('18f812e6-5fdf-54fb-87cd-060a377a21e6'::uuid, '86b36815-73c2-5333-8a7c-bbb82e3688be'::uuid, '黃建宇', 'Chien-Yu Huang', 'Same TPE athlete (TPE 351, 台北市體育總會帆船協會).'),
      ('d7176cef-2d33-5031-b533-c8d4f96536e3'::uuid, '91856758-95b0-51ad-92d4-145092644ee4'::uuid, '葉雨橋', 'Yu-Chiao Yeh', 'Same TPE athlete (TPE P9, 舊城蓮潭帆船隊).'),
      ('112f4dc1-5ace-5548-9d2b-f78427d4f11a'::uuid, '5a624207-08d4-53e9-8381-42cf361b8e70'::uuid, '莊昀昊', 'Yun-Hao Chuang', 'Same TPE athlete (舊城蓮潭帆船隊, distinct from Yun-Yun Chuang).'),
      ('0f06d2ea-ec04-5a9b-9866-1041a90d98b6'::uuid, '9853539d-7c57-521b-bc4a-b2a6993f19a7'::uuid, '莊浚禾', 'Chun-Ho Chuang', 'Same TPE athlete (舊城蓮潭帆船隊).')
    ) AS t(old_id, new_id, old_name, new_name, reason)
  LOOP
    IF EXISTS (SELECT 1 FROM public.sailors WHERE id = v_pair.old_id)
       AND EXISTS (SELECT 1 FROM public.sailors WHERE id = v_pair.new_id) THEN

      UPDATE public.regatta_results
      SET sailor_id = v_pair.new_id,
          updated_at = v_now
      WHERE sailor_id = v_pair.old_id;

      UPDATE public.regatta_result_participants
      SET sailor_id = v_pair.new_id,
          updated_at = v_now
      WHERE sailor_id = v_pair.old_id;

      DELETE FROM public.sailor_aliases WHERE sailor_id = v_pair.old_id;

      INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
      SELECT gen_random_uuid(), v_pair.new_id, v_pair.old_name, v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.sailor_aliases
        WHERE sailor_id = v_pair.new_id AND lower(alias_name) = lower(v_pair.old_name)
      );

      DELETE FROM public.sailors WHERE id = v_pair.old_id;

      INSERT INTO public.admin_change_log (
        action, entity_type, entity_id, entity_label, summary, details, source, created_at
      )
      SELECT
        'sailors.merge', 'sailor', v_pair.new_id, v_pair.new_name,
        format('Merged %s (%s) into %s (%s) per user confirmation. %s',
               v_pair.old_name, v_pair.old_id, v_pair.new_name, v_pair.new_id, v_pair.reason),
        jsonb_build_object('merged_from', v_pair.old_id, 'merged_into', v_pair.new_id, 'alias_added', v_pair.old_name),
        'daily_audit_20261207', v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.admin_change_log
        WHERE action = 'sailors.merge' AND entity_id = v_pair.new_id AND source = 'daily_audit_20261207'
      );
    END IF;
  END LOOP;
END $$;

INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'daily_audit.remediation',
  'regatta_event',
  'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid,
  'Daily Audit Remediation — 2026-12-07',
  'Marked QIODA 2026 & 58th All Japan Optimist 2026 monitors reviewed, corrected 10 Kaohsiung JPN->TPE nationalities, and merged 19 verified cross-script Taiwanese sailor pairs.',
  jsonb_build_object(
    'monitors_reviewed', jsonb_build_array('d6ca9788-e07e-4c68-8884-399c19a8e117', 'b64dc3db-0caa-4555-8ec2-1f216344cb88'),
    'merges_count', 19
  ),
  'daily_audit_20261207',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'daily_audit.remediation' AND source = 'daily_audit_20261207'
);

COMMIT;
