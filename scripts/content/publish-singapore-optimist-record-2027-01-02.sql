-- Singapore's Optimist record feature, published 2 January 2027.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-singapore-optimist-record')) LIMIT 1;
DO $publication$
DECLARE inserted_count integer;
BEGIN
 IF EXISTS (SELECT 1 FROM public.news_articles WHERE slug='singapore-optimist-record' LIMIT 1) THEN
  RAISE EXCEPTION 'Article already exists: singapore-optimist-record';
 END IF;
 INSERT INTO public.news_articles (
  slug, status, kind, title, summary, body, author_display_name,
  published_at, updated_at, reviewed_at,
  related_class, related_region, source_url, source_label, tags
 ) VALUES (
  'singapore-optimist-record',
  'published',
  'class_announcement',
  'Singapore''s Optimist record: world titles and a run of Asian championships',
  $sum$Singapore won the individual Optimist world title three years running (2011 to 2013) and the Asian title eight times since 2007. A look at the record from 2001 to 2026.$sum$,
  $body$Singapore has won three individual Optimist world titles and five team racing world titles. It has also won the Asian championship eight times. Here is the record, from the first top-five Worlds finish in 2001 to the 2026 Asian & Oceanian Championship in Colombo.

## World champions

Singapore's best World Championship result before 2006 was Teo Wee Chin's fifth place in Qingdao in 2001.

At Montevideo in Uruguay in 2006, Griselda Khng finished second overall and won the girls' world title. The team beat Peru in the team racing final and won the Nations Cup for the best combined result of its top four sailors. All five Singapore sailors finished in the top 15.

## Three titles in three years

In 2011 Kimberly Lim won the World Championship in Napier, New Zealand, and was first girl. Elisa Yukie Yokoyama won in 2012 in the Dominican Republic, with Samuel Neo second and Jessica Goh third for a Singapore 1-2-3.

Loh Jia Yi won in 2013 at Riva del Garda in Italy. He finished with 13 points nett and six race wins in a fleet of 259. Edward Tan was third, Bertha Han fourth and Koh Yi Kun sixth.

Singapore won team racing at the Worlds in 2006, 2011, 2012, 2013 and 2015, and the Nations Cup in the same five years.

## Singapore's girls

Four Singapore girls have won the girls' world title: Griselda Khng (2006), Kimberly Lim (2011), Elisa Yokoyama (2012) and Jodie Lai (2015). In 2015 at Dziwnów in Poland, Jodie Lai was also second overall, 23 points behind Rok Verderber of Slovenia.

## The recent Worlds

Singapore won team racing bronze in 2016 and silver in 2024 and 2025. Spain beat Singapore 2-0 in both finals.

The best individual results since 2015 are Ethan Chia's 23rd of 225 in Mar del Plata in 2024, Lucas Cao's 24th of 281 in Portorož in 2025 and 29th of 284 in Tangier in 2026. Ashlyn Tham was the top Singapore girl in 2026, in 83rd.

## The Asian championship started in Singapore

The first IODA Asian Championship was sailed in Singapore in 1990. Singapore hosted it again in 2000, 2007 and 2011.

At the 2007 championship at the National Sailing Centre, the top three were all Singapore sailors. Luke Tan won, Rachel Lee was second and girls' champion, and Russell Kan was third. Daniella Ng and Amanda Tang were the next two girls, so Singapore also took the girls' top three.

At the 2011 championship, Kimberly Lim, Matthew Scott Lau and Elisa Yokoyama finished 1-2-3.

## Eight Asian titles

Singapore sailors have won the Asian title eight times since 2007: Luke Tan in 2007, Kimberly Lim in 2011, Loh Jia Yi in 2012, Ryan Teo in 2013, Daniel Hung in 2015, Muhammad Daniel Kei Yazid in 2016 and 2017, and Ethan Chia in 2024. Ethan Chia was also second in 2022 and 2025.

Anya Zahedi won the Asian girls' title in 2025, and Ashlyn Tham won it in 2026.

![ /news/singapore-optimist-record-nigel-tan.webp | Portrait of Singapore Optimist sailor Nigel Tan Xu Yuan. | Nigel Tan was fourth at the 2024 Asian & Oceanian Championship in Hong Kong. Photo: Team Singapore / Sport Singapore. ]

## The current squad

At the 2026 Asian & Oceanian Championship in Colombo, the top three girls were all from Singapore. Ashlyn Tham was second overall, Anya Zahedi fourth and Alyssa Wong eighth. Singapore won team racing for the third year in a row.

![ /news/singapore-optimist-record-ashlea-tham.webp | Portrait of Singapore Optimist sailor Ashlea Tham Yan Shuang. | Ashlea Tham was fifth at the 2024 Asian & Oceanian Championship and the top Singapore girl at the 2025 World Championship. Photo: Team Singapore / Sport Singapore. ]

Every Singapore result from 2021 onwards is on SailorPath, linked to its official results. The Asian & Oceanian Optimist Index ranks sailors across the region using the same verified results.$body$,
  'SailorPath',
  '2027-01-02T12:00:00+08:00'::timestamptz,
  CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP,
  'Optimist',
  'Asia',
  'https://sailorpath.com/optimist/asian-index',
  'SailorPath Asian & Oceanian Optimist Index',
  '["optimist", "singapore", "optimist-worlds", "asian-oceanian-championship", "singapore-sailing", "history"]'::jsonb
 );
 GET DIAGNOSTICS inserted_count = ROW_COUNT;
 IF inserted_count <> 1 THEN RAISE EXCEPTION 'Expected exactly one inserted article; got %', inserted_count; END IF;
 IF (SELECT encode(sha256(convert_to(body,'UTF8')),'hex') FROM public.news_articles WHERE slug='singapore-optimist-record') <> '840698fa6a941027b7706559a85a906d600e20bad94bd75f5ab774aef0a46943' THEN
  RAISE EXCEPTION 'Published body hash mismatch';
 END IF;
END $publication$;
SELECT slug,status,published_at,char_length(body) chars,encode(sha256(convert_to(body,'UTF8')),'hex') body_sha256 FROM public.news_articles WHERE slug='singapore-optimist-record';
COMMIT;
