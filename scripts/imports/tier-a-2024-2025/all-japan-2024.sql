BEGIN;
DO $$
DECLARE
  v_event_id uuid;
  v_reg jsonb;
  v_regatta_id uuid;
  v_row jsonb;
  v_sailor_id uuid;
  v_cnt int;
  v_rr_id uuid;
  v_idx int;
  v_rc jsonb;
  v_rnum int;
  v_rpts real;
  v_rcode text;
  v_rdisc boolean;
  v_rraw text;
  v_res_cnt int;
  v_race_cnt int;
  v_bad_rows int;
  v_payload jsonb := '[{"slug":"56th-all-japan-optimist-sailing-championship-2024","name":"56th All Japan Optimist Sailing Championship 2024","division":"Open","fleet_size":84,"race_count":8,"score_count":672,"url":"https://85f28d0c-8baf-42dd-8b7c-14412554f8ed.filesusr.com/ugd/53eb4e_4453208345c542338f6b5939faa88146.pdf","rows":[[1,"JPN","JPN 3400","後藤 晴人","M","中央区ヨット連盟ジュニアヨットクラブ",30.0,56.0,[4,1,-26,8,4,3,1,9]],[2,"JPN","JPN 3407","藤田 翔伊","M","B&G兵庫ジュニア海洋クラブ",35.0,47.4,[5,[2,12.4,"SCP",1,"(SCP 12.4)"],6,4,2,7,3,8]],[3,"JPN","JPN 3378","加原 賢人","M","江の島ヨットクラブジュニア",38.0,56.0,[1,2,8,-18,10,8,4,5]],[4,"JPN","JPN 3153","長堀 滉","M","中央区ヨット連盟ジュニアヨットクラブ",41.0,71.0,[3,3,4,-30,5,12,7,7]],[5,"JPN","JPN 3381","岩波 将吾","M","江の島ヨットクラブジュニア",47.0,88.0,[2,6,3,6,15,4,11,-41]],[6,"JPN","JPN 3355","角森 未岬","M","海陽海洋クラブ",61.0,146.0,[16,5,11,1,9,6,[7,85.0,"UFD",1,"(UFD 85)"],13]],[7,"JPN","JPN 3432","堀野 葵","M","B&G兵庫ジュニア海洋クラブ",65.0,150.0,[8,18,17,5,[5,85.0,"DNF",1,"(DNF 85)"],2,5,10]],[8,"JPN","JPN 3351","松永 虎汰郎","M","中央区ヨット連盟ジュニアヨットクラブ",72.0,134.0,[10,-62,1,2,14,5,2,38]],[9,"JPN","JPN 3452","山本 汐穏","M","B&G高松海洋クラブ",97.0,160.0,[6,-63,2,23,29,10,25,2]],[10,"JPN","JPN 3335","岡田 晴","M","海陽海洋クラブ",110.0,195.0,[48,16,5,7,[5,85.0,"DNF",1,"(DNF 85)"],1,6,27]],[11,"JPN","JPN 3435","氏家 琉星","M","KMC横浜ジュニアヨットクラブ",120.0,164.0,[19,-44,9,33,3,19,14,23]],[12,"JPN","JPN 3443","樋口 颯希","M","湘南ジュニアヨットクラブ",124.0,159.0,[11,11,14,10,26,28,24,-35]],[13,"JPN","JPN 3286","須永 言葉","F","中央区ヨット連盟ジュニアヨットクラブ",128.0,213.0,[12,34,25,13,[5,85.0,"DNF",1,"(DNF 85)"],14,15,15]],[14,"JPN","JPN 3171","角森 帆朱","M","海陽海洋クラブ",150.0,235.0,[9,20,7,37,6,45,[7,85.0,"RET",1,"(RET 85)"],26]],[15,"JPN","JPN 3444","源関 新","M","湘南ジュニアヨットクラブ",151.0,212.0,[28,-61,19,34,8,22,8,32]],[16,"JPN","JPN 3337","平野 陽也","M","B&G兵庫ジュニア海洋クラブ",157.0,224.0,[17,14,66,-67,13,13,13,21]],[17,"JPN","JPN 3389","中村 海翔","M","夢の島ヨットクラブ",158.0,213.0,[43,9,33,15,25,9,-55,24]],[18,"JPN","JPN 3456","池田 晟","M","江の島ヨットクラブジュニア",162.0,214.0,[21,35,-52,22,16,20,30,18]],[19,"JPN","JPN 3462","川上 渚","F","B&G兵庫ジュニア海洋クラブ",163.0,248.0,[23,13,36,3,[5,85.0,"DNF",1,"(DNF 85)"],53,31,4]],[20,"JPN","JPN 3281","兼久 宗之","M","B&G松山海洋クラブ",172.0,240.0,[7,-68,37,26,23,39,29,11]],[21,"JPN","JPN 3375","久保田 夏実","F","B&G兵庫ジュニア海洋クラブ",174.0,259.0,[41,31,13,27,[5,85.0,"DNF",1,"(DNF 85)"],33,28,1]],[22,"JPN","JPN 3441","山本 健瑚","M","B&G福岡ジュニアヨット海洋クラブ",183.0,261.0,[22,37,16,17,11,49,-78,31]],[23,"JPN","JPN 3447","三浦 太輝","M","夢の島ヨットクラブ",185.0,241.0,[18,29,27,51,24,26,10,-56]],[24,"JPN","JPN 3356","村中 莉子","F","B&G兵庫ジュニア海洋クラブ",199.0,284.0,[44,12,22,14,[5,85.0,"DNF",1,"(DNF 85)"],46,27,34]],[25,"JPN","JPN 3386","高梨 匠海","M","熱海ジュニア海洋クラブ",200.0,285.0,[13,10,18,24,[5,85.0,"DNF",1,"(DNF 85)"],24,49,62]],[26,"JPN","JPN 3411","平澤 海翔","M","江東区立小中学校セーリング部",203.0,266.0,[15,43,44,-63,20,15,22,44]],[27,"JPN","JPN 3431","松岡 忠尚","M","B&G松山海洋クラブ",209.0,284.0,[20,60,29,31,17,16,36,-75]],[28,"JPN","JPN 3178","村中 菜々","F","B&G兵庫ジュニア海洋クラブ",212.0,285.0,[34,38,56,11,7,-73,63,3]],[29,"JPN","JPN 3282","守屋 智徳","M","湘南ジュニアヨットクラブ",220.0,305.0,[47,7,20,54,[5,85.0,"DNF",1,"(DNF 85)"],30,43,19]],[30,"JPN","JPN 3336","木﨑 翔嶋","M","B&G福岡ジュニアヨット海洋クラブ",225.0,310.0,[31,59,[3,85.0,"UFD",1,"(UFD 85)"],25,30,44,20,16]],[31,"JPN","JPN 3414","檜垣 俊忠","M","B&G兵庫ジュニア海洋クラブ",232.0,317.0,[59,55,32,45,[5,85.0,"DNF",1,"(DNF 85)"],11,16,14]],[32,"JPN","JPN 3420","宮前 咲也","M","一社)福岡セーリングクラブ",239.0,292.0,[38,45,31,-53,12,47,21,45]],[33,"JPN","JPN 3446","中田 琴海","F","江の島ヨットクラブジュニア",241.0,326.0,[14,21,53,9,[5,85.0,"DNF",1,"(DNF 85)"],57,50,37]],[34,"JPN","JPN 3440","上條 正弘","M","江東区立小中学校セーリング 部",242.0,327.0,[42,48,21,16,[5,85.0,"DNF",1,"(DNF 85)"],18,12,[8,85.0,"DNE",0,"DNE 85"]]],[35,"JPN","JPN 3429","和田 悠生","M","B&G高松海洋クラブ",243.0,328.0,[27,25,[3,85.0,"UFD",1,"(UFD 85)"],61,1,29,42,58]],[36,"JPN","JPN 3189","寄高 浬空","M","横浜市民ヨットハーバージュニアヨットクラブ",247.0,332.0,[55,28,74,12,[5,85.0,"DNF",1,"(DNF 85)"],40,26,12]],[37,"JPN","JPN 3439","井上 はる","F","広島セーリングスクール",253.0,322.0,[26,15,28,42,19,59,-69,64]],[38,"JPN","JPN 3347","斉脇 侑祐","M","B&G別府海洋クラブ",257.0,320.0,[46,33,39,38,28,21,52,-63]],[39,"JPN","JPN 3210","今井 堅朱朗","M","B&G福岡ジュニアヨット海洋クラブ",262.0,347.0,[25,66,30,76,[5,85.0,"DNF",1,"(DNF 85)"],41,18,6]],[40,"JPN","JPN 3415","坂口 美結","F","一社)福岡セーリングクラブ",266.0,351.0,[36,27,42,69,[5,85.0,"DNF",1,"(DNF 85)"],35,40,17]],[41,"JPN","JPN 3448","芹沢 碧月","M","江の島ヨットクラブジュニア",279.0,364.0,[40,36,23,64,[5,85.0,"DNF",1,"(DNF 85)"],23,23,70]],[42,"JPN","JPN 3232","岩崎 楓太","M","B&G 高松海洋クラブ",284.0,369.0,[30,50,34,32,[5,85.0,"DNF",1,"(DNF 85)"],51,59,28]],[43,"JPN","JPN 3460","穴井 翔","M","横浜市民ヨットハーバージュニアヨットクラブ",285.0,370.0,[54,54,24,49,[5,85.0,"DNF",1,"(DNF 85)"],25,19,60]],[44,"JPN","JPN 3315","吉岡 祐月","M","真野浜セーリングクラブ",287.0,372.0,[58,8,10,58,[5,85.0,"DNF",1,"(DNF 85)"],[6,85.0,"NSC",0,"NSC 85"],38,30]],[45,"JPN","JPN 3253","直井 舷太","M","B&G高松海洋クラブ",287.0,372.0,[[1,85.0,"RET",1,"(RET 85)"],22,12,71,[5,85.0,"DNF",0,"DNF 85"],27,37,33]],[46,"JPN","JPN 3469","長岡 美都","F","葉山町セーリング協会",293.0,369.0,[71,17,35,43,22,34,71,-76]],[47,"JPN","JPN 3041","水谷 光一","M","夢の島ヨットクラブ",300.0,385.0,[49,42,[3,85.0,"UFD",1,"(UFD 85)"],28,[5,85.0,"DNF",0,"DNF 85"],17,39,40]],[48,"JPN","JPN 3404","今村 颯人","M","一社)福岡セーリングクラブ",310.0,395.0,[24,64,46,46,21,[6,85.0,"NSC",1,"(NSC 85)"],60,49]],[49,"JPN","JPN 3467","今井 晴也","M","葉山町セーリング協会",313.0,398.0,[61,19,47,62,[5,85.0,"DNF",1,"(DNF 85)"],43,9,72]],[50,"JPN","JPN 3430","荒井 風花","F","B&G兵庫ジュニア海洋クラブ",314.0,399.0,[29,39,64,36,[5,85.0,"DNF",1,"(DNF 85)"],56,48,42]],[51,"JPN","JPN 3423","登田 直","F","広島セーリングスクール",332.0,417.0,[63,26,43,77,[5,85.0,"DNF",1,"(DNF 85)"],37,61,25]],[52,"JPN","JPN 3112","清水 優太","M","湘南ジュニアヨットクラブ",342.0,427.0,[50,47,15,55,[5,85.0,"DNF",1,"(DNF 85)"],48,54,73]],[53,"JPN","JPN 3209","田淵 勇帆","M","千葉ヨットビルダーズクラブジュニア",347.0,432.0,[69,40,[3,85.0,"DSQ",1,"(DSQ 85)"],19,[5,85.0,"DNF",0,"DNF 85"],31,34,69]],[54,"JPN","JPN 3388","星野 武蔵","M","宜野湾はごろも海洋少年団",347.0,432.0,[73,67,41,29,[5,85.0,"DNF",1,"(DNF 85)"],38,56,43]],[55,"JPN","JPN 3110","佐々木 椋平","M","B&G高松海洋クラブ",347.0,432.0,[39,57,49,35,[5,85.0,"DNF",1,"(DNF 85)"],64,64,39]],[56,"JPN","JPN 3434","檜垣 菜々子","F","B&G兵庫ジュニア海洋クラブ",360.0,445.0,[52,24,40,40,[5,85.0,"DNF",1,"(DNF 85)"],[6,85.0,"NSC",0,"NSC 85"],45,74]],[57,"JPN","JPN 3250","城石 朋春","M","B&G高松海洋クラブ",361.0,446.0,[37,56,76,60,[5,85.0,"DNF",1,"(DNF 85)"],68,35,29]],[58,"JPN","JPN 3344","竹内 海聖","M","広島セーリングスクール",367.0,447.0,[45,-80,48,78,18,74,53,51]],[59,"JPN","JPN 3417","永見 波奈","F","一社)福岡セーリングクラブ",367.0,452.0,[62,82,65,41,[5,85.0,"DNF",1,"(DNF 85)"],63,32,22]],[60,"JPN","JPN 3231","上敷領 美海","F","KMC横浜ジュニアヨットクラブ",373.0,458.0,[32,52,68,44,[5,85.0,"DNF",1,"(DNF 85)"],55,70,52]],[61,"JPN","JPN 3461","久松 航","M","藤沢市青少年セーリングクラブ",373.0,458.0,[74,49,60,48,[5,85.0,"DNF",1,"(DNF 85)"],36,41,65]],[62,"JPN","JPN 3240","宮崎 心桜","F","B&G福岡ジュニアヨット海洋クラブ",381.0,466.0,[57,30,50,47,[5,85.0,"DNF",1,"(DNF 85)"],[6,85.0,"NSC",0,"NSC 85"],51,61]],[63,"JPN","JPN 3272","正本 葵","F","広島セーリングスクール",381.0,466.0,[64,51,54,57,[5,85.0,"DNF",1,"(DNF 85)"],42,46,67]],[64,"JPN","JPN 3345","仲山 結夏","F","サウスセーリングクラブ",385.0,470.0,[67,32,38,59,[5,85.0,"DNF",1,"(DNF 85)"],52,57,80]],[65,"JPN","JPN 3365","西村 泰洋","M","江の島ヨットクラブジュニア",390.0,475.0,[53,71,[3,85.0,"RET",1,"(RET 85)"],21,27,60,81,77]],[66,"JPN","JPN 3412","丹波 翔叡","M","江ノ島ヨットクラブジュニア",394.0,479.0,[51,23,[3,85.0,"DSQ",1,"(DSQ 85)"],65,[5,85.0,"DNF",0,"DNF 85"],54,33,83]],[67,"JPN","JPN 2767","枝 大耀","M","宮津ジュニアヨットクラブ",411.0,496.0,[79,74,55,73,[5,85.0,"DNF",1,"(DNF 85)"],65,17,48]],[68,"JPN","JPN 3395","廣田 穣","M","琵琶湖ジュニアヨットクラブ",418.0,503.0,[75,76,78,39,[5,85.0,"DNF",1,"(DNF 85)"],72,58,20]],[69,"JPN","JPN 3425","辰野 志奈乃","F","江の島ヨットクラブジュニア",420.0,505.0,[66,58,58,56,[5,85.0,"DNF",1,"(DNF 85)"],71,65,46]],[70,"JPN","JPN 3211","富岡 英恵","F","江の島ヨットクラブジュニア",423.0,508.0,[60,46,62,52,[5,85.0,"DNF",1,"(DNF 85)"],[6,85.0,"NSC",0,"NSC 85"],68,50]],[71,"JPN","JPN 3320","石川 凛乃","F","横浜ジュニアヨットクラブ",432.0,517.0,[68,53,69,74,[5,85.0,"DNF",1,"(DNF 85)"],[6,85.0,"NSC",0,"NSC 85"],47,36]],[72,"JPN","JPN 3442","樋口 耀紀","M","湘南ジュニアヨットクラブ",446.0,531.0,[33,77,61,75,[5,85.0,"DNF",1,"(DNF 85)"],69,74,57]],[73,"JPN","JPN 3373","森田 晴翔","M","葉山町セーリング協会",455.0,540.0,[76,72,51,50,[5,85.0,"DNF",1,"(DNF 85)"],66,62,78]],[74,"JPN","JPN 3449","大森 康太","M","宮津ジュニアヨットクラブ",461.0,546.0,[35,65,45,83,[5,85.0,"DNF",1,"(DNF 85)"],[6,85.0,"NSC",0,"NSC 85"],67,81]],[75,"JPN","JPN 3410","安彦 昇哉","M","江東区立小中学校セーリング部",462.0,547.0,[70,78,71,20,[5,85.0,"DNF",1,"(DNF 85)"],75,66,82]],[76,"JPN","JPN 3470","井上 豊海","M","広島セーリングスクール",467.0,552.0,[56,41,67,80,[5,85.0,"DNF",1,"(DNF 85)"],[6,85.0,"RET",0,"RET 85"],[7,85.0,"DNS",0,"DNS 85"],53]],[77,"JPN","JPN 3177","宮田 伊織","M","一般社団法人石垣海洋少年団&石垣ジュニアヨットクラブ",470.0,555.0,[81,70,57,82,[5,85.0,"DNF",1,"(DNF 85)"],32,77,71]],[78,"JPN","JPN 3260","中村 太晴","M","三重県セーリング連盟ジュニア・ユースヨットクラブ",476.0,561.0,[77,79,59,79,[5,85.0,"DNF",1,"(DNF 85)"],62,73,47]],[79,"JPN","JPN 3361","三浦 波珠","F","葉山町セーリング協会",478.0,563.0,[65,81,72,68,[5,85.0,"DNF",1,"(DNF 85)"],61,76,55]],[80,"JPN","JPN 3125","窪田 柚希","F","江ノ島ヨットクラブジュニア",481.0,566.0,[72,75,63,72,[5,85.0,"DNF",1,"(DNF 85)"],70,75,54]],[81,"JPN","JPN 3468","石井 奏里","F","葉山町セーリング協会",484.0,569.0,[80,73,75,66,[5,85.0,"DNF",1,"(DNF 85)"],50,72,68]],[82,"JPN","JPN 3107","笠木 蓮斗","M","B&G別府海洋クラブ",490.0,575.0,[83,[2,85.0,"DSQ",1,"(DSQ 85)"],77,84,[5,85.0,"DNF",0,"DNF 85"],58,44,59]],[83,"JPN","JPN 3111","堀 冬馬","M","和歌山ジュニアヨットクラブ",529.0,614.0,[78,69,70,81,[5,85.0,"DNF",1,"(DNF 85)"],[6,85.0,"NSC",0,"NSC 85"],80,66]],[84,"JPN","JPN 2988","宮地 雄大","M","瀬戸内ジュニアセーリングクラブ",533.0,618.0,[82,83,73,70,[5,85.0,"DNF",1,"(DNF 85)"],67,79,79]]]}]'::jsonb;
BEGIN
  INSERT INTO regatta_events (name, slug, start_date, end_date, venue, organizer, classes, counts_for_ranking, is_selection_trial)
  VALUES (
    '56th All Japan Optimist Sailing Championship 2024',
    '56th-all-japan-optimist-sailing-championship-2024',
    '2024-10-17',
    '2024-10-20',
    'Kaiyo Yacht Harbor, Gamagori, Aichi, Japan',
    'Japan Optimist Dinghy Association (JODA) / Kaiyo Marine Club',
    '["Optimist"]'::jsonb,
    false,
    true
  )
  ON CONFLICT (slug) DO UPDATE
  SET name = EXCLUDED.name, start_date = EXCLUDED.start_date, end_date = EXCLUDED.end_date,
      venue = EXCLUDED.venue, organizer = EXCLUDED.organizer, is_selection_trial = true, updated_at = now()
  RETURNING id INTO v_event_id;

  FOR v_reg IN SELECT * FROM jsonb_array_elements(v_payload)
  LOOP
    INSERT INTO regattas (
      name, slug, event_id, date, end_date, total_fleet_size, division, race_count,
      geography, boat_class, counts_for_ranking, venue, organizer,
      official_results_url, official_results_source_name, status
    )
    VALUES (
      v_reg->>'name', v_reg->>'slug', v_event_id, '2024-10-17', '2024-10-20',
      (v_reg->>'fleet_size')::int, v_reg->>'division', (v_reg->>'race_count')::int,
      'JPN', 'Optimist', false, 'Kaiyo Yacht Harbor, Gamagori, Aichi, Japan',
      'Japan Optimist Dinghy Association (JODA) / Kaiyo Marine Club', v_reg->>'url',
      '56th All Japan Optimist Sailing Championship 2024 Official Final Results PDF (確定)', 'published'
    )
    ON CONFLICT (slug) DO UPDATE
    SET name = EXCLUDED.name, event_id = EXCLUDED.event_id, date = EXCLUDED.date, end_date = EXCLUDED.end_date,
        total_fleet_size = EXCLUDED.total_fleet_size, division = EXCLUDED.division, race_count = EXCLUDED.race_count,
        boat_class = EXCLUDED.boat_class, counts_for_ranking = false,
        official_results_url = EXCLUDED.official_results_url, official_results_source_name = EXCLUDED.official_results_source_name,
        status = 'published', updated_at = now()
    RETURNING id INTO v_regatta_id;

    FOR v_row IN SELECT * FROM jsonb_array_elements(v_reg->'rows')
    LOOP
      v_sailor_id := NULL;
      SELECT id INTO v_sailor_id FROM sailors
      WHERE lower(trim(name)) = lower(trim(v_row->>3)) AND nationality = (v_row->>1)
      LIMIT 1;
      IF v_sailor_id IS NULL THEN
        SELECT s.id INTO v_sailor_id FROM sailor_aliases sa
        JOIN sailors s ON s.id = sa.sailor_id
        WHERE lower(trim(sa.alias_name)) = lower(trim(v_row->>3)) AND s.nationality = (v_row->>1)
        LIMIT 1;
      END IF;
      IF v_sailor_id IS NULL THEN
        SELECT count(*), min(id::text)::uuid INTO v_cnt, v_sailor_id
        FROM sailors WHERE lower(trim(name)) = lower(trim(v_row->>3));
        IF v_cnt <> 1 THEN v_sailor_id := NULL; END IF;
      END IF;
      IF v_sailor_id IS NULL THEN
        INSERT INTO sailors (name, handle, nationality, gender, sail_number, club)
        VALUES (
          v_row->>3,
          'jpn-opti-' || lower(replace(v_row->>2, ' ', '-')) || '-' || substr(gen_random_uuid()::text, 1, 8),
          v_row->>1, NULLIF(v_row->>4, ''), NULLIF(v_row->>2, ''), NULLIF(v_row->>5, '')
        )
        RETURNING id INTO v_sailor_id;
      END IF;

      INSERT INTO regatta_results (
        sailor_id, regatta_id, entry_sail_number, rank, nett_score, total_score,
        gender, nationality, official_url, evidence_notes, verification_status, verified_at
      )
      VALUES (
        v_sailor_id, v_regatta_id, NULLIF(v_row->>2, ''), (v_row->>0)::int, (v_row->>6)::real, (v_row->>7)::real,
        NULLIF(v_row->>4, ''), v_row->>1, v_reg->>'url',
        format('Imported from 56th All Japan Optimist Sailing Championship 2024 Official Final Results PDF (確定, visually verified, SailNo: %s, Club: %s).', v_row->>2, v_row->>5),
        'verified', now()
      )
      ON CONFLICT (sailor_id, regatta_id) DO UPDATE
      SET entry_sail_number = EXCLUDED.entry_sail_number, rank = EXCLUDED.rank, nett_score = EXCLUDED.nett_score,
          total_score = EXCLUDED.total_score, gender = EXCLUDED.gender, nationality = EXCLUDED.nationality,
          official_url = EXCLUDED.official_url, evidence_notes = EXCLUDED.evidence_notes,
          verification_status = 'verified', verified_at = now(), updated_at = now()
      RETURNING id INTO v_rr_id;

      INSERT INTO regatta_result_participants (
        regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
      )
      VALUES (v_rr_id, v_sailor_id, v_row->>3, 1, 'solo', 'matched', true)
      ON CONFLICT (regatta_result_id, display_order) DO UPDATE
      SET sailor_id = EXCLUDED.sailor_id, source_name = EXCLUDED.source_name, updated_at = now();

      v_idx := 0;
      FOR v_rc IN SELECT * FROM jsonb_array_elements(v_row->8)
      LOOP
        v_idx := v_idx + 1;
        IF jsonb_typeof(v_rc) = 'number' THEN
          v_rnum := v_idx;
          v_rdisc := (v_rc::int < 0);
          v_rpts := abs(v_rc::int)::real;
          v_rcode := NULL;
          v_rraw := CASE WHEN v_rdisc THEN format('(%s)', abs(v_rc::int)) ELSE abs(v_rc::int)::text END;
        ELSE
          v_rnum := (v_rc->>0)::int;
          v_rpts := (v_rc->>1)::real;
          v_rcode := NULLIF(v_rc->>2, '');
          v_rdisc := ((v_rc->>3)::int = 1);
          v_rraw := v_rc->>4;
        END IF;
        INSERT INTO regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value)
        VALUES (v_rr_id, v_rnum, v_rpts, v_rcode, v_rdisc, v_rraw)
        ON CONFLICT (regatta_result_id, race_number) DO UPDATE
        SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value, updated_at = now();
      END LOOP;
    END LOOP;

    SELECT count(*) INTO v_res_cnt FROM regatta_results WHERE regatta_id = v_regatta_id;
    IF v_res_cnt <> (v_reg->>'fleet_size')::int THEN
      RAISE EXCEPTION 'Expected % results for %, got %', v_reg->>'fleet_size', v_reg->>'slug', v_res_cnt;
    END IF;
    SELECT count(*) INTO v_race_cnt
    FROM regatta_race_results rrr JOIN regatta_results rr ON rr.id = rrr.regatta_result_id
    WHERE rr.regatta_id = v_regatta_id;
    IF v_race_cnt <> (v_reg->>'score_count')::int THEN
      RAISE EXCEPTION 'Expected % race scores for %, got %', v_reg->>'score_count', v_reg->>'slug', v_race_cnt;
    END IF;
    SELECT count(*) INTO v_bad_rows
    FROM (
      SELECT rr.id, rr.total_score, rr.nett_score,
             sum(rrr.score) AS calc_tot, sum(rrr.score) FILTER (WHERE NOT rrr.discarded) AS calc_nett
      FROM regatta_results rr JOIN regatta_race_results rrr ON rrr.regatta_result_id = rr.id
      WHERE rr.regatta_id = v_regatta_id
      GROUP BY rr.id, rr.total_score, rr.nett_score
    ) t
    WHERE abs(calc_tot - total_score) > 0.05 OR abs(calc_nett - nett_score) > 0.05;
    IF v_bad_rows > 0 THEN
      RAISE EXCEPTION 'Reconciliation failed for % rows in %', v_bad_rows, v_reg->>'slug';
    END IF;
  END LOOP;
END $$;
COMMIT;
