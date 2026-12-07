-- Migration: 20261206071500_add_hist_ranking_dec_26.sql
-- Description: Add hist_ranking_dec_26 column to public.sailors and log final Jul–Dec 2026 Gold Fleet standings.

BEGIN;

ALTER TABLE public.sailors ADD COLUMN IF NOT EXISTS hist_ranking_dec_26 integer;

UPDATE public.sailors AS s
SET hist_ranking_dec_26 = v.rank, updated_at = clock_timestamp()
FROM (VALUES
  ('bd4018cd-2bd7-4a5d-bf15-5ea37f71ef21'::uuid, 1), -- Alyssa Wong Li Lin
  ('3310f5f2-8b8e-4f71-9ad7-2e03f1202cd9'::uuid, 2), -- Kevin Ho Jun Yi
  ('1acfd3b9-1a1e-4312-8037-0b02e57622f5'::uuid, 3), -- Anya Alessia Zahedi
  ('f6fdc628-334e-4b4c-80d0-137741381922'::uuid, 4), -- Ashlyn Tham Yan Lin
  ('85b13b47-1e45-462b-b214-870e38a706c9'::uuid, 5), -- Nathaniel Kaiden Ng
  ('20a011f0-320f-4c70-86e4-660de7a7438e'::uuid, 6), -- Elijah Ong
  ('bd38a1f4-5a06-4b4d-a92c-c73d51266b6c'::uuid, 7), -- Darian Huang
  ('2e6a637e-e182-41c3-b6b9-33a89fb0090e'::uuid, 8), -- Kyle Jeremy Soh Zhi Jun
  ('8970d5bb-30d1-48ab-88f2-3003bc0efbfd'::uuid, 9), -- Ng Kai Zhe Timothy
  ('5439be9a-9c0f-455f-80e5-9ea30658aa2e'::uuid, 10), -- Ethan Low Zhi Ren
  ('c5cabcd3-8962-4c14-aa93-f8b754908fc0'::uuid, 11), -- Jedd Lam Zhi Hao
  ('f5cb0571-0e18-425d-a967-fc09df6bf42d'::uuid, 12), -- Elliot Goh
  ('97ef7d2f-9b92-4750-94d4-af96e3d7b3a8'::uuid, 13), -- Jairus Teo Xin Jie
  ('bcfa511b-8ab9-427f-94b6-cad270e006a3'::uuid, 14), -- Rahul Rajakanth
  ('644b1498-1f04-4e1e-b7a0-f2bd29f874d7'::uuid, 15), -- Damien Huang
  ('0210e990-5406-42dc-b0de-e9a9ac7ca272'::uuid, 16), -- Teo Rui Ling
  ('122fd80b-c96b-43ea-b6b1-8860bc60e3a1'::uuid, 17), -- Nicole Wong Jing Chen
  ('0d971067-83db-4e61-b1d4-c4122e74d33b'::uuid, 18), -- Jaye Low Xi En
  ('e0d61d81-9b7f-45d3-a6fb-b78ff25b39dc'::uuid, 19), -- Chen Wang Sun
  ('59729500-d864-4394-888d-30e4adda5557'::uuid, 20), -- Lim Rui Xuan Lavene
  ('243d158e-38d3-4b9c-8a92-edf468d0719b'::uuid, 21), -- Kaelyn Dayna Soh Zhi Yi
  ('ca9d6a05-61c6-4fd1-ba51-2482ce21e2a6'::uuid, 22), -- Padmaeja Rajakanth
  ('8c1ef4d7-ccc9-422e-b921-8f5b30125329'::uuid, 23), -- Tan En Ting, Kirsten
  ('cc440855-238a-49c6-972b-c5dee8cc586f'::uuid, 24), -- Edrei Ong En Xu
  ('7da044cf-8d59-4547-84a7-05d5a737f8e2'::uuid, 25), -- Jeremiah Ong Rui Feng
  ('7bead077-410f-4f39-9d90-16664ae8e81c'::uuid, 26), -- Mikaela Hui Ting Wong
  ('122e6875-e9e7-4ea3-9989-8049f67f373e'::uuid, 27), -- Rachel Lim Qian Hui
  ('35ca0452-cc45-4115-846c-f47377335437'::uuid, 28), -- Joshua Zhi Kai Tan
  ('87729379-5818-422b-a299-6e934d910c63'::uuid, 29), -- Cheong Ting Jia Olivia
  ('1b1b2689-e69d-4f29-84f2-71ce2b5dd7d2'::uuid, 30), -- Siti Raidah Binte Mohd Airudin
  ('6adf9146-b88d-41f9-aa69-43ee63af736b'::uuid, 31), -- Tan Qi
  ('4119a66c-a149-446c-ac98-719ce8fe1b1b'::uuid, 32), -- Dylan Yue Teng Goh
  ('8f5ac318-d957-404f-b6e4-fc6802dd7943'::uuid, 33), -- Joseph Kia Guan Tan
  ('165560d0-d029-4580-bc7e-5b7e46cd2b20'::uuid, 34), -- Chiang Zhiyi Aaron
  ('8d3ee6ba-8696-4fca-a6a3-b79c3993194e'::uuid, 35), -- Katelynn Kai En Lee
  ('434b1159-f466-49dc-b20c-aef801b6350a'::uuid, 36), -- Dan Toh Guan You
  ('49951b17-f523-4f27-b5a1-b215d311ff3e'::uuid, 37), -- Lyric Li Yuxuan
  ('c4e262cc-1d16-4e95-90a0-c168b25c2de1'::uuid, 38), -- Ethan Lee
  ('7d04fd25-e8e7-453b-bb27-d5936262b9fd'::uuid, 39), -- Meera Srihari
  ('8f3409cf-5476-4d8a-89ef-4e0b8b86cfd9'::uuid, 40), -- Chow Yi Min, Yvette
  ('589e593d-f826-458a-91fb-7e2b8519b990'::uuid, 41), -- Aidan Armand Anuar
  ('615b7b93-cbf3-4f4f-8fe4-e5ce701ba424'::uuid, 42), -- Abby Yan Ying Chen
  ('2bef1064-0ac4-4ff0-80e0-c3d6e96979e7'::uuid, 43), -- Tan Herng Yee
  ('590ce5d7-150a-4a35-8c4b-4516e2284ebc'::uuid, 44), -- Loh Yi Jie Luke
  ('38149986-904c-41fb-93df-173eda92ebb1'::uuid, 45), -- Christopher Soh
  ('82a0aead-a048-428d-b8f2-bfb2e9eb64f8'::uuid, 46), -- Quintan Rupert Low
  ('f1847f7f-73ff-44eb-8b43-c3d42eac459a'::uuid, 47), -- Lim Yuk Pin
  ('6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61'::uuid, 48), -- Ashleigh Li Ying Teh
  ('8a79c70f-bee0-4ced-bee4-dac24819d0ed'::uuid, 49), -- Hayley Kai En Tan
  ('1a887b11-45b2-4ec6-a8a9-91f81663ba57'::uuid, 50), -- Chen-Yi Kai
  ('466962ea-ea09-494b-8d5b-5e5fa706c7f6'::uuid, 51), -- Hanyue Ouyang
  ('f7ba11d8-a9b5-46f4-9631-0ee14da57c90'::uuid, 52), -- Poh Hao Xuan Euan
  ('d276aadd-5494-4fed-aa03-d08e0ced5383'::uuid, 53), -- Lucas Jun Sheng Seow
  ('aaa54b70-9643-44b7-bf62-4828b8db3e1e'::uuid, 54), -- Kai Yen-Yu
  ('f275f520-5422-45ca-a384-bb7fb39de32c'::uuid, 55), -- Xavier Puah Yang Zheng
  ('8f32febd-325c-40b7-9096-064bea31cb7f'::uuid, 56), -- Matthias Kai Lun Lee
  ('394bdb84-8078-4bb9-bf18-17cd87039838'::uuid, 57), -- Isabelle Xinyi Zhang
  ('60ea1195-0d40-470a-b7c9-4cfa16ac3517'::uuid, 58), -- Kyan Tan Chun Hong
  ('87948886-ac1c-4949-8a97-721bed1a3150'::uuid, 59), -- Yan Cheng Loh
  ('ea3e97da-b156-48f8-95dd-8dd29101a707'::uuid, 60), -- Estelle Yeo Rui En
  ('632dc3e7-4e51-4855-b14d-0454d5a09701'::uuid, 61), -- Joel Khoo Zhuo Le
  ('6254db50-1037-4f87-a9c1-b9fba7f01b6b'::uuid, 62), -- Nigel Jiang Long Ng
  ('9f0ca3ef-4a85-4120-9427-2f89c858b5a1'::uuid, 63), -- George Whittington Kai
  ('16821c71-02f1-4601-bb69-bce1f705ffe6'::uuid, 64), -- Iver Zhe Xi Lee
  ('b6e87d8f-b4da-48f0-8ff5-6ed46ff7e32d'::uuid, 65), -- Ivor Zhuo Xi Lee
  ('6b78b731-1692-4de4-ad52-849b606429dd'::uuid, 66), -- Tyler Koo
  ('cf534369-41dc-4130-9092-64e6e0117f65'::uuid, 67), -- Hagen Goh Yong Chang
  ('d8402122-ddf2-400a-95ee-04d48c32d462'::uuid, 68), -- Boren Wang
  ('a15ffd27-312c-4d13-8602-d64c589a201f'::uuid, 69), -- Charlene Yong Heng Ning
  ('747fa344-5126-4ba1-a876-470a982620c7'::uuid, 70), -- Shin Lin Chen Rui
  ('b941a8a0-a116-44c9-b339-aec45b5c831a'::uuid, 71), -- Ethan Tan Jing Zhou
  ('c3a8a655-b076-4d42-bcac-442d764e9fa7'::uuid, 72), -- Arun John Behl
  ('57625be2-0d7c-4f30-b828-18af37065ba2'::uuid, 73), -- Tan Huan Zhe, Kenji
  ('39b056e7-10a8-450d-945f-a1109bbb61b0'::uuid, 74), -- Kai Jie Teo
  ('ff1b3505-26b9-4245-8207-2a84a26ef1e1'::uuid, 75), -- Su Yuan
  ('0ce20c93-5ef1-4f61-a6ee-a3a7eacc5d9a'::uuid, 76), -- Jude Nathan Wong
  ('0695d37b-9f50-47b7-841e-13394e5daa49'::uuid, 77), -- Mao Weihan
  ('28b31f24-95ed-4604-8daf-100ca4ffc318'::uuid, 78), -- Auwin Zhao Hong Leow
  ('14c85992-6caa-4fbc-8ec9-2c357b339663'::uuid, 79), -- Cyra Cama
  ('1bbc2828-04a0-43b5-87eb-ef4f1e92514b'::uuid, 80), -- Yasin Yusuf Yusfianshah
  ('26bb4c63-4c3b-4bdf-ae5d-3cac2fe95c53'::uuid, 81), -- Yeh Fang Yu Sage
  ('65dc5f65-cb76-4bd7-bd86-38f940a3261b'::uuid, 82), -- Evan En Kai Ong
  ('80935e23-2023-46f7-91a8-deabb84e5aae'::uuid, 83), -- Joash Kok Jit Yin
  ('4a731554-00dc-4ff3-8a80-86ea66378be8'::uuid, 84), -- Zachary Low Zhi En
  ('525ccfef-e9d8-4738-8fd7-8b65631efe97'::uuid, 85), -- Chloe Ariane Pitsilis
  ('6adfaf38-843b-4af4-b10c-333fa7ed897a'::uuid, 86), -- Breyven Zhi Long Chan
  ('6fcfad59-8290-463d-9575-5c28256a5f28'::uuid, 87), -- Fong Luke Tin
  ('3fc96893-9b7d-4c97-9c64-3c7086f077ea'::uuid, 88), -- Seah Yong Zhen Denzel
  ('a28a76f5-cb3a-4a26-a9fd-e39ca4c4194e'::uuid, 89), -- Ryan Choo Yong Jie
  ('8d59e815-bbdc-43e4-be36-392915c78c50'::uuid, 90), -- Zachary Hoo
  ('501d176d-0dfd-41fd-834e-cb7ee6e925d3'::uuid, 91), -- Matthew Chiam Qin Hao
  ('f019c6f2-2e77-42c8-b05d-e907c1779471'::uuid, 92), -- Gloria Kwok Yen Rui
  ('d5df2afe-9af3-4217-8968-b9ed17f5e92f'::uuid, 93), -- Clara Ng Siew Ning
  ('4c9f1855-72aa-4ff1-9740-362841b88ff7'::uuid, 94), -- Teo Shen Jie
  ('700f7337-4ff6-424a-97f7-bd551d2d152c'::uuid, 95), -- Aidan See Hett Yeo
  ('aada8925-cb09-4adb-8bdc-c6b8c2d0a20d'::uuid, 96), -- Charles Kong Shing Chak
  ('bcd018f4-ae60-4aa5-a6e5-8bee9e468def'::uuid, 96), -- Joel Ong Han Sheng
  ('15b343a6-5f67-407e-bdda-b75d7d64533a'::uuid, 96), -- Lee Gentaro Noah
  ('25404662-9da1-43a2-8608-9a7e82e40235'::uuid, 96), -- Lim Rui Kai, Lucas
  ('537e3303-85f9-4b8f-81f3-90999f53cc95'::uuid, 96) -- Lucas Cao Zhihong
) AS v(id, rank)
WHERE s.id = v.id;

COMMIT;
