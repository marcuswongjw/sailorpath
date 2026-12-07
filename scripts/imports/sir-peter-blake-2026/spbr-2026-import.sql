BEGIN;
DO $$
DECLARE
  v_event_id uuid;
  v_reg jsonb;
  v_regatta_id uuid;
  v_row jsonb;
  v_helm_id uuid;
  v_crew_id uuid;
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
  v_note text;
  v_payload jsonb := '[{"slug":"sir-peter-blake-regatta-2026-optimist-green","name":"24th Sir Peter Blake Torbay Regatta 2026 (Optimist Green)","boat_class":"Optimist","division":"Green","fleet_size":53,"race_count":3,"score_count":159,"url":"https://www.sailwave.com/results/TorbaySC/spbr26courseA.htm","source":"24th Sir Peter Blake Torbay Regatta 2026 - Optimist Green Class (sailwave.com)","rows":[[1,"NZL","NZL 4459","Finn Murphy","M","","","Murrays Bay SC",10.0,10.0,[4,1,5]],[2,"NZL","NZL 4345","Leo Thompson","M","","","Murrays Bay SC",15.0,15.0,[9,4,2]],[3,"NZL","NZL 4713","Matilda Loehr","F","","","Wakatere BC",19.0,19.0,[3,3,13]],[4,"NZL","NZL 474","Tom Howett","M","","","Murrays Bay SC",20.0,20.0,[5,7,8]],[5,"NZL","NZL 4366","Tomi Saint Germes","M","","","Murrays Bay SC",25.0,25.0,[10,11,4]],[6,"NZL","NZL 4831","Ollie Rainbird","M","","","Whangarei CC",25.0,25.0,[13,6,6]],[7,"NZL","NZL 3742","Charlie Bayliss-Lane","M","","","Point Chevalier SC",28.0,28.0,[14,5,9]],[8,"NZL","NZL 4587","Callum Antrobus","M","","","Clarks Beach YC",33.0,33.0,[20,12,1]],[9,"NZL","NZL 4693","Philipp Neumann","M","","","Murrays Bay SC",37.0,37.0,[7,14,16]],[10,"NZL","NZL 3761","Victoria Copeland","F","","","Glendowie BC",39.0,39.0,[[1,30.0,"TLE",0,"30.0 TLE"],2,7]],[11,"NZL","NZL 4734","Charlie Beavis","M","","","Wakatere BC",39.0,39.0,[11,25,3]],[12,"NZL","NZL 4816","James Wilkinson","M","","","Royal Akarana YC",41.0,41.0,[2,24,15]],[13,"NZL","NZL 4727","Blake Harris","M","","","Murrays Bay SC",43.0,43.0,[18,8,17]],[14,"NZL","NZL 4428","Cian Lowery","M","","","Murrays Bay SC",47.0,47.0,[23,10,14]],[15,"NZL","NZL 4736","George Scarfe","M","","","Wakatere BC",51.0,51.0,[6,18,27]],[16,"NZL","NZL 4479","Daniel Park","M","","","Murrays Bay SC",51.0,51.0,[12,17,22]],[17,"NZL","NZL 4129","Richard Gallagher","M","","","Bucklands Beach YC",52.0,52.0,[15,16,21]],[18,"NZL","NZL 4224","Torben Smeal","M","","","Whangarei CC",54.0,54.0,[17,9,28]],[19,"NZL","NZL 4132","Zachary Jolliffe","M","","","Torbay SC",58.0,58.0,[1,27,30]],[20,"NZL","NZL 3868","Eddie Corcoran","M","","","Royal Akarana YC",60.0,60.0,[19,[2,30.0,"TLE",0,"30.0 TLE"],11]],[21,"NZL","NZL 4128","Freya Bai","F","","","Bucklands Beach YC",62.0,62.0,[16,20,26]],[22,"NZL","NZL 4334","Katherine Paterson","F","","","Torbay SC",62.0,62.0,[24,19,19]],[23,"NZL","NZL 4776","Sebastian Tane Magro-Manganiel","M","","","Kohimarama YC",71.0,71.0,[22,29,20]],[24,"NZL","NZL 4449","Jack Edwards","M","","","Royal Akarana YC",72.0,72.0,[21,26,25]],[25,"NZL","NZL 4585","Maks Korzh","M","","","Glendowie BC",80.0,80.0,[[1,30.0,"TLE",0,"30.0 TLE"],15,35]],[26,"NZL","NZL 4733","Liam Brown","M","","","Wakatere BC",83.0,83.0,[[1,30.0,"TLE",0,"30.0 TLE"],[2,30.0,"TLE",0,"30.0 TLE"],23]],[27,"NZL","NZL 4542","Wren Lornie","F","","","Glendowie BC",87.0,87.0,[[1,54.0,"DNC",0,"54.0 DNC"],21,12]],[28,"NZL","NZL 4789","Gabriella Bainbridge","F","","","Royal Akarana YC",90.0,90.0,[28,28,34]],[29,"NZL","NZL 4681","Ainsley Craddock","F","","","Kohimarama YC",91.0,91.0,[27,[2,54.0,"DNC",0,"54.0 DNC"],10]],[30,"NZL","NZL 3792","Kerem Dogan","M","","","Bucklands Beach YC",91.0,91.0,[[1,30.0,"TLE",0,"30.0 TLE"],[2,30.0,"TLE",0,"30.0 TLE"],31]],[31,"NZL","NZL 4269","Emily James","F","","","Torbay SC",92.0,92.0,[[1,30.0,"TLE",0,"30.0 TLE"],[2,30.0,"TLE",0,"30.0 TLE"],32]],[32,"NZL","NZL 4732","Hattie Nikkel","F","","","Wakatere BC",97.0,97.0,[[1,30.0,"TLE",0,"30.0 TLE"],13,[3,54.0,"DNC",0,"54.0 DNC"]]],[33,"NZL","NZL 4273","Charlie Crampsie","M","","","Murrays Bay SC",102.0,102.0,[[1,30.0,"TLE",0,"30.0 TLE"],[2,54.0,"DNC",0,"54.0 DNC"],18]],[34,"NZL","NZL 4484","Raphael Jin","M","","","Murrays Bay SC",103.0,103.0,[26,23,[3,54.0,"DNC",0,"54.0 DNC"]]],[35,"NZL","NZL 4002","Donnie Young","M","","","Bucklands Beach YC",112.0,112.0,[[1,54.0,"DNC",0,"54.0 DNC"],22,36]],[36,"NZL","NZL 4316","Thomas Greening","M","","","Howick SC",114.0,114.0,[[1,30.0,"TLE",0,"30.0 TLE"],[2,30.0,"TLE",0,"30.0 TLE"],[3,54.0,"DNC",0,"54.0 DNC"]]],[37,"NZL","NZL 3995","Jack Peyman","M","","","Sandspit YC",116.0,116.0,[8,[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[38,"NZL","NZL 4754","Ruth Shaeffer","F","","","Kohimarama YC",132.0,132.0,[[1,54.0,"DNC",0,"54.0 DNC"],[2,54.0,"DNC",0,"54.0 DNC"],24]],[39,"NZL","NZL 3633","Harry Peterson","M","","","Point Chevalier SC",133.0,133.0,[25,[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[40,"NZL","NZL 4523","Louise Craddock","F","","","Kohimarama YC",137.0,137.0,[[1,54.0,"DNC",0,"54.0 DNC"],[2,54.0,"DNC",0,"54.0 DNC"],29]],[41,"NZL","NZL 4127","Cyril Harvey","M","","","Bucklands Beach YC",137.0,137.0,[29,[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[42,"NZL","NZL 4529","Hugh Molloy","M","","","Sandspit YC",138.0,138.0,[[1,30.0,"TLE",0,"30.0 TLE"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[42,"NZL","NZL 3743","Becca Spalding","F","","","Point Chevalier SC",138.0,138.0,[[1,30.0,"TLE",0,"30.0 TLE"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[42,"NZL","NZL 455","Gus Richardson","M","","","Bay of Islands YC",138.0,138.0,[[1,30.0,"TLE",0,"30.0 TLE"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[42,"NZL","NZL 3988","Jackson Waters","M","","","Point Chevalier SC",138.0,138.0,[[1,30.0,"TLE",0,"30.0 TLE"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[46,"NZL","NZL 3969","Emilie Pruvost","F","","","Howick SC / Bucklands Beach YC",141.0,141.0,[[1,54.0,"DNC",0,"54.0 DNC"],[2,54.0,"DNC",0,"54.0 DNC"],33]],[47,"NZL","NZL 438","Rose Thorpe","F","","","Point Chevalier SC",162.0,162.0,[[1,54.0,"DNC",0,"54.0 DNC"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[47,"NZL","NZL 3091","Hugh Berrington","M","","","Bucklands Beach YC",162.0,162.0,[[1,54.0,"DNC",0,"54.0 DNC"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[47,"NZL","NZL 4566","Aleksander Seretny-Myszewski","M","","","Royal Akarana YC",162.0,162.0,[[1,54.0,"DNC",0,"54.0 DNC"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[47,"NZL","NZL 4735","Peter Rankin","M","","","Wakatere BC",162.0,162.0,[[1,54.0,"DNC",0,"54.0 DNC"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[47,"NZL","NZL 4749","Alexander Kyle","M","","","Royal Akarana YC",162.0,162.0,[[1,54.0,"DNC",0,"54.0 DNC"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[47,"NZL","NZL 6","Samuel Elvy","M","","","Point Chevalier SC",162.0,162.0,[[1,54.0,"DNC",0,"54.0 DNC"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]],[47,"NZL","NZL 4521","Finnick Chapman-Ow","M","","","Point Chevalier SC / Glendowie BC",162.0,162.0,[[1,54.0,"DNC",0,"54.0 DNC"],[2,54.0,"DNC",0,"54.0 DNC"],[3,54.0,"DNC",0,"54.0 DNC"]]]]},{"slug":"sir-peter-blake-regatta-2026-optimist-white","name":"24th Sir Peter Blake Torbay Regatta 2026 (Optimist White)","boat_class":"Optimist","division":"White","fleet_size":41,"race_count":5,"score_count":205,"url":"https://www.sailwave.com/results/TorbaySC/spbr26courseA.htm","source":"24th Sir Peter Blake Torbay Regatta 2026 - Optimist White Class (sailwave.com)","rows":[[1,"NZL","NZL 4425","Harrison Treadwell","M","","","Kohimarama YC",6.0,9.0,[1,-3,2,1,2]],[2,"NZL","NZL 4811","Oliver Alexander Smyth","M","","","Murrays Bay SC",19.0,36.0,[3,9,6,-17,1]],[3,"NZL","NZL 4655","Amelia McAuley","F","","","Sandspit YC / Royal Akarana YC",19.0,33.0,[10,-14,4,2,3]],[4,"NZL","NZL 4774","Felicity Lovegrove","F","","","Royal Akarana YC",23.0,50.0,[4,6,-27,7,6]],[5,"NZL","NZL 4664","Cosima Young","F","","","Royal Akarana YC",25.0,38.0,[11,5,-13,4,5]],[6,"NZL","NZL 4669","Jaxson McCowatt","M","","","Murrays Bay SC",28.0,41.0,[-13,8,3,9,8]],[7,"NZL","NZL 4779","Isaac Gillies","M","","","Wakatere BC",29.0,71.0,[2,7,10,10,[5,42.0,"DNC",1,"(42.0 DNC)"]]],[8,"NZL","NZL 4769","Amelia Vercoe","F","","","Murrays Bay SC",31.0,44.0,[7,-13,12,8,4]],[9,"NZL","NZL 4217","Dylan Moreton","M","","","Tauranga YPBC",34.0,48.0,[-14,12,5,3,[5,14.0,"TLE",0,"14.0 TLE"]]],[10,"NZL","NZL 4592","Ardie Petersen","M","","","Murrays Bay SC",39.0,81.0,[17,2,1,19,[5,42.0,"DNC",1,"(42.0 DNC)"]]],[11,"NZL","NZL 4690","Willow Goodes","F","","","Murrays Bay SC",40.0,58.0,[-18,16,9,6,9]],[12,"NZL","NZL 4680","Seoyoung Lee","F","","","Murrays Bay SC",40.0,56.0,[6,10,-16,13,11]],[13,"NZL","NZL 4472","Jackson Smith","M","","","Torbay SC",49.0,74.0,[9,15,11,-25,[5,14.0,"TLE",0,"14.0 TLE"]]],[14,"NZL","NZL 4805","Ava Milne","F","","","Kohimarama YC",51.0,77.0,[22,-26,8,14,7]],[15,"NZL","NZL 4556","Arlo Treadwell","M","","","Kohimarama YC",54.0,76.0,[8,18,14,-22,[5,14.0,"TLE",0,"14.0 TLE"]]],[16,"NZL","NZL 4810","Harriet Rankin","F","","","Wakatere BC",60.0,77.0,[15,-17,17,16,12]],[17,"NZL","NZL 4049","Laura Milner","F","","","Murrays Bay SC",65.0,96.0,[23,27,-31,5,10]],[18,"NZL","NZL 4570","Quinn Keating","M","","","Kohimarama YC",68.0,110.0,[16,22,15,15,[5,42.0,"RET",1,"(42.0 RET)"]]],[19,"NZL","NZL 4695","Miller Jackson","M","","","Wakatere BC",70.0,112.0,[5,4,19,[4,42.0,"DNC",1,"(42.0 DNC)"],[5,42.0,"RET",0,"42.0 RET"]]],[20,"NZL","NZL 4561","Estelle Lovegrove","F","","","Royal Akarana YC",72.0,114.0,[12,20,26,[4,42.0,"DNC",1,"(42.0 DNC)"],[5,14.0,"TLE",0,"14.0 TLE"]]],[21,"NZL","NZL 4544","Nils Johnson","M","","","Kohimarama YC",77.0,119.0,[35,1,23,18,[5,42.0,"DNC",1,"(42.0 DNC)"]]],[22,"NZL","NZL 4683","Zara Muir","F","","","Royal Akarana YC",85.0,127.0,[21,23,21,20,[5,42.0,"DNC",1,"(42.0 DNC)"]]],[23,"NZL","NZL 4597","Bien Yeoh","M","","","Royal Akarana YC",87.0,120.0,[31,-33,32,11,13]],[24,"NZL","NZL 471","Kaia Kelis","F","","","Wakatere BC",87.0,129.0,[20,24,22,21,[5,42.0,"RET",1,"(42.0 RET)"]]],[25,"NZL","NZL 4093","Oscar Freedman","M","","","Waiheke BC",94.0,136.0,[26,19,7,[4,42.0,"DNC",1,"(42.0 DNC)"],[5,42.0,"RET",0,"42.0 RET"]]],[26,"NZL","NZL 4477","Lachlan Ward","M","","","Point Chevalier SC",99.0,141.0,[32,25,18,24,[5,42.0,"RET",1,"(42.0 RET)"]]],[27,"NZL","NZL 4151","Hugo Callanan","M","","","Murrays Bay SC",100.0,142.0,[19,11,28,[4,42.0,"DNC",1,"(42.0 DNC)"],[5,42.0,"DNC",0,"42.0 DNC"]]],[28,"NZL","NZL 4296","Theresa Hart","F","","","Kohimarama YC",112.0,154.0,[25,28,36,23,[5,42.0,"DNC",1,"(42.0 DNC)"]]],[29,"NZL","NZL 4429","Ruby-Kate Lynch","F","","","Kohimarama YC",113.0,155.0,[30,21,20,[4,42.0,"RET",1,"(42.0 RET)"],[5,42.0,"DNC",0,"42.0 DNC"]]],[30,"NZL","NZL 4142","Lucas Nguyen","M","","","Kohimarama YC",125.0,167.0,[29,29,25,[4,42.0,"DNC",1,"(42.0 DNC)"],[5,42.0,"DNC",0,"42.0 DNC"]]],[31,"NZL","NZL 4230","James McLaughlin","M","","","Royal Akarana YC",131.0,173.0,[24,32,33,[4,42.0,"DNC",1,"(42.0 DNC)"],[5,42.0,"DNC",0,"42.0 DNC"]]],[32,"NZL","NZL 4095","Yibai Gao","M","","","Kohimarama YC",133.0,175.0,[28,34,29,[4,42.0,"DNC",1,"(42.0 DNC)"],[5,42.0,"DNC",0,"42.0 DNC"]]],[33,"NZL","NZL 4361","Emily Wood","M","","","Murrays Bay SC",138.0,180.0,[[1,42.0,"DNC",1,"(42.0 DNC)"],[2,42.0,"DNC",0,"42.0 DNC"],[3,42.0,"DNC",0,"42.0 DNC"],12,[5,42.0,"DNC",0,"42.0 DNC"]]],[34,"NZL","NZL 3996","Ethan France","M","","","Royal Akarana YC",140.0,182.0,[33,31,34,[4,42.0,"DNC",1,"(42.0 DNC)"],[5,42.0,"DNC",0,"42.0 DNC"]]],[35,"NZL","NZL 472","Jeremy Campbell","M","","","Point Chevalier SC",141.0,183.0,[27,30,[3,42.0,"DNC",1,"(42.0 DNC)"],[4,42.0,"RET",0,"42.0 RET"],[5,42.0,"DNC",0,"42.0 DNC"]]],[36,"NZL","NZL 4398","Thomas Earles","M","","","Royal Akarana YC",142.0,184.0,[34,[2,42.0,"DNC",1,"(42.0 DNC)"],24,[4,42.0,"DNC",0,"42.0 DNC"],[5,42.0,"DNC",0,"42.0 DNC"]]],[37,"NZL","NZL 4654","Nolan Jiao","M","","","Kohimarama YC",156.0,198.0,[[1,42.0,"DNC",1,"(42.0 DNC)"],[2,42.0,"DNC",0,"42.0 DNC"],30,[4,42.0,"DNC",0,"42.0 DNC"],[5,42.0,"DNC",0,"42.0 DNC"]]],[38,"NZL","NZL 3677","Maika Murray","M","","","Torbay SC",161.0,203.0,[[1,42.0,"DNC",1,"(42.0 DNC)"],[2,42.0,"DNC",0,"42.0 DNC"],35,[4,42.0,"DNC",0,"42.0 DNC"],[5,42.0,"DNC",0,"42.0 DNC"]]],[39,"NZL","NZL 3504","Harry Fenwick","M","","","Royal Akarana YC",168.0,210.0,[[1,42.0,"DNC",1,"(42.0 DNC)"],[2,42.0,"DNC",0,"42.0 DNC"],[3,42.0,"DNC",0,"42.0 DNC"],[4,42.0,"DNC",0,"42.0 DNC"],[5,42.0,"RET",0,"42.0 RET"]]],[39,"NZL","NZL 4309","Chloe Chen","F","","","Kohimarama YC",168.0,210.0,[[1,42.0,"DNC",1,"(42.0 DNC)"],[2,42.0,"DNC",0,"42.0 DNC"],[3,42.0,"DNC",0,"42.0 DNC"],[4,42.0,"DNC",0,"42.0 DNC"],[5,42.0,"DNC",0,"42.0 DNC"]]],[39,"NZL","NZL 3770","Mac Aitchison-Studd","M","","","Wakatere BC",168.0,210.0,[[1,42.0,"DNC",1,"(42.0 DNC)"],[2,42.0,"DNC",0,"42.0 DNC"],[3,42.0,"DNC",0,"42.0 DNC"],[4,42.0,"DNC",0,"42.0 DNC"],[5,42.0,"DNC",0,"42.0 DNC"]]]]},{"slug":"sir-peter-blake-regatta-2026-optimist-open","name":"24th Sir Peter Blake Torbay Regatta 2026 (Optimist Open)","boat_class":"Optimist","division":"Open","fleet_size":37,"race_count":5,"score_count":185,"url":"https://www.sailwave.com/results/TorbaySC/spbr26courseB.htm","source":"24th Sir Peter Blake Torbay Regatta 2026 - Optimist Open Class (sailwave.com)","rows":[[1,"NZL","NZL 4800","Zachary Loader","M","","","Napier SC",6.0,10.0,[2,1,2,-4,1]],[2,"NZL","NZL 4658","Alvin Zhang","M","","","Murrays Bay SC",7.0,13.0,[1,2,-6,1,3]],[3,"NZL","NZL 4716","James Garnham","M","","","Murrays Bay SC / Wakatere BC",14.0,22.0,[5,-8,1,3,5]],[4,"NZL","NZL 4763","Charlie Thirkettle","M","","","Murrays Bay SC",24.0,46.0,[6,-22,12,2,4]],[5,"NZL","NZL 4818","Michael Schierhout","M","","","Royal Akarana YC",25.0,49.0,[8,3,5,-24,9]],[6,"NZL","NZL 4476","Ethan Withers","M","","","New Plymouth YC",28.0,66.0,[3,18,[3,38.0,"UFD",1,"(38.0 UFD)"],5,2]],[7,"NZL","NZL 4814","Marcus Daum","M","","","Tauranga YPBC",28.0,39.0,[-11,7,7,8,6]],[8,"NZL","NZL 4808","Theo Dacre","M","","","Napier SC",34.0,72.0,[12,13,3,6,[5,38.0,"RET",1,"(38.0 RET)"]]],[9,"NZL","NZL 4761","Theo Davies","M","","","Royal Akarana YC",38.0,55.0,[13,4,-17,10,11]],[10,"NZL","NZL 4710","Jungwon Park","M","","","Kohimarama YC",39.0,64.0,[7,9,-25,11,12]],[11,"NZL","NZL 4689","Pippa Atkinson","F","","","Murrays Bay SC",41.0,57.0,[14,5,-16,15,7]],[12,"NZL","NZL 4812","Lucy Fenwick","F","","","Royal Akarana YC",44.0,67.0,[-23,17,10,7,10]],[13,"NZL","NZL 4671","Missy Renall","F","","","Murrays Bay SC",47.0,66.0,[-19,6,8,18,15]],[14,"NZL","NZL 4804","Lara Ridley","F","","","Murrays Bay SC",49.0,68.0,[10,-19,4,19,16]],[15,"NZL","NZL 4631","Thea Ng","F","","","Royal Akarana YC",51.0,72.0,[-21,10,11,13,17]],[16,"NZL","NZL 4231","Astrid Thirkettle","F","","","Murrays Bay SC",55.0,80.0,[9,23,9,14,-25]],[17,"NZL","NZL 4799","Carter Smith","M","","","Murrays Bay SC",62.0,100.0,[4,26,23,9,[5,38.0,"DNC",1,"(38.0 DNC)"]]],[18,"NZL","NZL 4594","Ellie McDowell","F","","","Tauranga YPBC",62.0,87.0,[20,21,13,-25,8]],[19,"NZL","NZL 4709","Ben Radich","M","","","Royal Akarana YC",65.0,87.0,[16,11,20,-22,18]],[20,"NZL","NZL 4621","Frankie Barker","F","","","Napier SC",66.0,98.0,[-32,15,22,16,13]],[21,"NZL","NZL 4633","Elizabeth Brunton","F","","","Napier SC",68.0,96.0,[15,20,-28,12,21]],[22,"NZL","NZL 4355","Freddie Fyfe","M","","","Murrays Bay SC",74.0,104.0,[17,12,19,-30,26]],[23,"NZL","NZL 4595","Lucas Lee","M","","","Royal Akarana YC",76.0,104.0,[26,16,15,-28,19]],[24,"NZL","NZL 4755","Sammy Corcoran","M","","","Royal Akarana YC",79.0,112.0,[-33,24,14,21,20]],[25,"NZL","NZL 4558","Ivy Gillies","F","","","Wakatere BC",85.0,114.0,[-29,27,18,26,14]],[26,"NZL","NZL 4688","Karlia Dunne","F","","","Wakatere BC",87.0,119.0,[24,14,27,-32,22]],[27,"NZL","NZL 4474","Charlie Livernois Bui","F","","","Tauranga YPBC",99.0,130.0,[-31,25,24,27,23]],[28,"NZL","NZL 4442","Alexander Clarke","M","","","Torbay SC",103.0,141.0,[18,[2,38.0,"DNC",1,"(38.0 DNC)"],21,33,31]],[29,"NZL","NZL 4543","Maddie Coyte","F","","","Glendowie BC",103.0,133.0,[27,-30,26,20,30]],[30,"NZL","NZL 4730","Tom O''Connor","M","","","Royal Akarana YC",104.0,142.0,[30,[2,38.0,"RET",1,"(38.0 RET)"],29,17,28]],[31,"NZL","NZL 4715","Rory Lornie","F","","","Glendowie BC",109.0,147.0,[22,28,30,29,[5,38.0,"RET",1,"(38.0 RET)"]]],[32,"NZL","NZL 4764","Phoebe Cunningham","F","","","Kohimarama YC",115.0,153.0,[28,[2,38.0,"DNF",1,"(38.0 DNF)"],35,23,29]],[33,"NZL","NZL 4380","Chloe Pryce","F","","","Napier SC",124.0,160.0,[-36,32,34,34,24]],[34,"NZL","NZL 4772","Emily Fraser","F","","","Glendowie BC",125.0,163.0,[25,31,31,[4,38.0,"DNC",1,"(38.0 DNC)"],[5,38.0,"DNC",0,"38.0 DNC"]]],[35,"NZL","NZL 4533","Antony Pollett","M","","","Torbay SC",127.0,165.0,[34,33,33,[4,38.0,"DNC",1,"(38.0 DNC)"],27]],[36,"NZL","NZL 4702","Tommy Liu","M","","","Murrays Bay SC",127.0,165.0,[35,29,32,31,[5,38.0,"DNC",1,"(38.0 DNC)"]]],[37,"NZL","NZL 4627","Hans Evans","M","","","Murrays Bay SC",145.0,183.0,[37,[2,38.0,"RET",1,"(38.0 RET)"],[3,38.0,"RET",0,"38.0 RET"],[4,38.0,"DNC",0,"38.0 DNC"],32]]]},{"slug":"sir-peter-blake-regatta-2026-420","name":"24th Sir Peter Blake Torbay Regatta 2026 (420)","boat_class":"420","division":"Open","fleet_size":3,"race_count":6,"score_count":18,"url":"https://www.sailwave.com/results/TorbaySC/spbr26courseC.htm","source":"24th Sir Peter Blake Torbay Regatta 2026 - 420 Class (sailwave.com)","rows":[[1,"NZL","NZL 56972","Amelia Higson","F","Phoebe Willis","F","Kohimarama YC / Murrays Bay SC",5.0,6.0,[-1,1,1,1,1,1]],[2,"NZL","NZL 56673","Philippa Wiltshire","F","Siella Felton","F","Glendowie BC / Tauranga YPBC",10.0,12.0,[-2,2,2,2,2,2]],[3,"NZL","NZL 52580","Sam Stead","M","Tehya Harris","F","Murrays Bay SC",15.0,18.0,[-3,3,3,3,3,3]]]},{"slug":"sir-peter-blake-regatta-2026-ilca-4","name":"24th Sir Peter Blake Torbay Regatta 2026 (ILCA 4)","boat_class":"ILCA 4","division":"Open","fleet_size":4,"race_count":7,"score_count":28,"url":"https://www.sailwave.com/results/TorbaySC/spbr26courseC.htm","source":"24th Sir Peter Blake Torbay Regatta 2026 - ILCA 4 Class (sailwave.com)","rows":[[1,"NZL","NZL 223091","Sofia Turner","F","","","Murrays Bay SC",6.0,7.0,[-1,1,1,1,1,1,1]],[2,"NZL","NZL 215592","Nash Nicholson","M","","","Napier SC",12.0,17.0,[2,2,2,2,2,2,[7,5.0,"DNF",1,"(5.0 DNF)"]]],[3,"NZL","NZL 215599","Nico Cheng","M","","","Royal Akarana YC",22.0,27.0,[3,3,3,3,[5,5.0,"RET",1,"(5.0 RET)"],[6,5.0,"DNC",0,"5.0 DNC"],[7,5.0,"DNC",0,"5.0 DNC"]]],[4,"NZL","NZL 9999","Pippa McPherson","F","","","Taipa SC",30.0,35.0,[[1,5.0,"DNS",1,"(5.0 DNS)"],[2,5.0,"DNC",0,"5.0 DNC"],[3,5.0,"DNC",0,"5.0 DNC"],[4,5.0,"DNC",0,"5.0 DNC"],[5,5.0,"DNF",0,"5.0 DNF"],[6,5.0,"DNC",0,"5.0 DNC"],[7,5.0,"DNC",0,"5.0 DNC"]]]]},{"slug":"sir-peter-blake-regatta-2026-ilca-6","name":"24th Sir Peter Blake Torbay Regatta 2026 (ILCA 6)","boat_class":"ILCA 6","division":"Open","fleet_size":24,"race_count":7,"score_count":168,"url":"https://www.sailwave.com/results/TorbaySC/spbr26courseC.htm","source":"24th Sir Peter Blake Torbay Regatta 2026 - ILCA 6 Class (sailwave.com)","rows":[[1,"NZL","NZL 221092","Tom Pilkington","M","","","RNZYS",6.0,8.0,[1,-2,1,1,1,1,1]],[2,"NZL","NZL 226526","Arran Begic","M","","","Murrays Bay SC",15.0,21.0,[2,1,2,5,-6,2,3]],[3,"NZL","NZL 227524","Chloe Turner","F","","","Murrays Bay SC",18.0,24.0,[-6,4,4,3,2,3,2]],[4,"NZL","NZL 220056","Thomas Linklater","M","","","Tauranga YPBC",26.0,32.0,[3,5,-6,4,4,6,4]],[5,"NZL","NZL 228154","George Turner","M","","","Murrays Bay SC",28.0,35.0,[5,6,5,-7,3,4,5]],[6,"NZL","NZL 219306","Vincent Scott","M","","","Tauranga YPBC",38.0,47.0,[-9,7,7,8,5,5,6]],[7,"NZL","NZL 226538","Kiera Dimock","F","","","Murrays Bay SC",57.0,70.0,[7,9,9,-13,13,10,9]],[8,"NZL","NZL 208523","Ryan O''Neill","M","","","New Plymouth YC",58.0,73.0,[11,-15,8,6,12,11,10]],[9,"NZL","NZL 208519","Emily Turner","F","","","Wakatere BC",58.0,70.0,[10,-12,12,11,9,8,8]],[10,"NZL","NZL 208359","Finn Murray","M","","","Royal Akarana YC",60.0,76.0,[-16,10,15,14,7,7,7]],[11,"NZL","NZL 11","Louis Quere","M","","","Royal Akarana YC",62.0,87.0,[4,3,3,2,[5,25.0,"DNC",1,"(25.0 DNC)"],[6,25.0,"DNC",0,"25.0 DNC"],[7,25.0,"DNC",0,"25.0 DNC"]]],[12,"NZL","NZL 187885","Ben Williams","M","","","Cambridge YC",62.0,77.0,[8,11,11,9,-15,12,11]],[13,"NZL","NZL 215582","Jack Harker","M","","","Royal Akarana YC",71.0,85.0,[-14,13,14,12,11,9,12]],[14,"NZL","NZL 217311","Mia Peters","F","","","Manly SC / Murrays Bay SC",77.0,102.0,[13,8,13,10,8,[6,25.0,"DNF",1,"(25.0 DNF)"],[7,25.0,"DNS",0,"25.0 DNS"]]],[15,"NZL","NZL 217317","Martina Beavis","F","","","Wakatere BC",78.0,95.0,[12,14,10,-17,14,15,13]],[16,"NZL","NZL 195548","Olly Grindell","M","","","Worser Bay BC",101.0,126.0,[15,16,[3,25.0,"DNF",1,"(25.0 DNF)"],22,10,13,[7,25.0,"DNC",0,"25.0 DNC"]]],[17,"NZL","NZL 206418","Luke Clarke","M","","","Worser Bay BC",104.0,129.0,[17,17,16,15,[5,25.0,"DNF",1,"(25.0 DNF)"],14,[7,25.0,"DNC",0,"25.0 DNC"]]],[18,"NZL","NZL 184218","Oliver Plant","M","","","Cambridge YC",108.0,133.0,[19,22,17,16,18,16,[7,25.0,"DNC",1,"(25.0 DNC)"]]],[19,"NZL","NZL 161266","Henry Langworthy","M","","","Worser Bay BC",115.0,140.0,[18,18,18,19,17,[6,25.0,"DNF",1,"(25.0 DNF)"],[7,25.0,"DNC",0,"25.0 DNC"]]],[20,"NZL","NZL 6","Arlo Nicholson","M","","","Napier SC",122.0,147.0,[[1,25.0,"DNS",1,"(25.0 DNS)"],21,[3,25.0,"RET",0,"25.0 RET"],18,16,17,[7,25.0,"DNC",0,"25.0 DNC"]]],[21,"NZL","NZL 209278","Jackson Leigh","M","","","Bay of Islands YC",134.0,159.0,[22,19,20,23,[5,25.0,"DNF",1,"(25.0 DNF)"],[6,25.0,"DNC",0,"25.0 DNC"],[7,25.0,"DNC",0,"25.0 DNC"]]],[22,"NZL","NZL 209259","Logan Adams","M","","","Sandspit YC",134.0,159.0,[20,23,21,20,[5,25.0,"DNC",1,"(25.0 DNC)"],[6,25.0,"DNC",0,"25.0 DNC"],[7,25.0,"DNC",0,"25.0 DNC"]]],[23,"NZL","NZL 216173","Luke Martin","M","","","Royal Akarana YC",135.0,160.0,[21,20,19,[4,25.0,"SCP",1,"(25.0 SCP)"],[5,25.0,"DNC",0,"25.0 DNC"],[6,25.0,"DNF",0,"25.0 DNF"],[7,25.0,"DNC",0,"25.0 DNC"]]],[24,"NZL","NZL 226516","Louis Yang","M","","","Manly SC",150.0,175.0,[[1,25.0,"DNS",1,"(25.0 DNS)"],[2,25.0,"DNC",0,"25.0 DNC"],[3,25.0,"DNC",0,"25.0 DNC"],[4,25.0,"DNC",0,"25.0 DNC"],[5,25.0,"DNC",0,"25.0 DNC"],[6,25.0,"DNC",0,"25.0 DNC"],[7,25.0,"DNC",0,"25.0 DNC"]]]]},{"slug":"sir-peter-blake-regatta-2026-29er","name":"24th Sir Peter Blake Torbay Regatta 2026 (29er)","boat_class":"29er","division":"Open","fleet_size":11,"race_count":7,"score_count":77,"url":"https://www.sailwave.com/results/TorbaySC/spbr26courseC.htm","source":"24th Sir Peter Blake Torbay Regatta 2026 - 29er Class (sailwave.com)","rows":[[1,"NZL","NZL 10","Blake Batten","M","Hugo Smith","M","Royal Akarana YC",6.0,8.0,[1,-2,1,1,1,1,1]],[2,"NZL","NZL 3025","Harry Drapper","M","Nate Soper","M","Murrays Bay SC",12.0,16.0,[2,-4,2,2,2,2,2]],[3,"NZL","NZL 3438","Will Fyfe","M","Callum Hyde","M","Royal Akarana YC",16.0,21.0,[3,1,3,3,3,3,-5]],[4,"NZL","NZL 2394","James Currell","M","Robert Abel Pattinson","M","Royal Akarana YC",24.0,30.0,[-6,3,4,4,6,4,3]],[5,"NZL","NZL 3022","Blake Duncan","M","Lewis Snape","M","Napier SC / Kohimarama YC",30.0,37.0,[5,6,-7,6,4,5,4]],[6,"NZL","NZL 3024","Hugh Kensington","M","Keaton Lay","M","Kohimarama YC / Royal Akarana YC",30.0,36.0,[4,5,5,5,5,-6,[7,6.0,"TLE",0,"6.0 TLE"]]],[7,"NZL","NZL 3154","Taran Bates","M","Tim Stuart","M","Murrays Bay SC",42.0,53.0,[7,7,8,-11,7,[6,7.0,"TLE",0,"7.0 TLE"],[7,6.0,"TLE",0,"6.0 TLE"]]],[8,"NZL","NZL 2269","Jake Dickey","M","Ekhi De Jager","M","Napier SC",53.0,65.0,[10,[2,11.0,"TLE",0,"11.0 TLE"],9,8,8,[6,7.0,"TLE",0,"7.0 TLE"],[7,12.0,"DNC",1,"(12.0 DNC)"]]],[9,"NZL","NZL 21","Tom Hall","M","Roberto Beavis","M","Murrays Bay SC / Wakatere BC",54.0,66.0,[9,8,6,7,[5,12.0,"DNC",1,"(12.0 DNC)"],[6,12.0,"DNC",0,"12.0 DNC"],[7,12.0,"DNC",0,"12.0 DNC"]]],[10,"NZL","NZL 2547","Alex Garcia-Curtis","M","Levi Bunn","M","Torbay SC",61.0,73.0,[8,9,11,9,[5,12.0,"RET",1,"(12.0 RET)"],[6,12.0,"DNC",0,"12.0 DNC"],[7,12.0,"DNC",0,"12.0 DNC"]]],[11,"NZL","NZL 388","Maks Gvardijancic","M","Austin Kell","M","Bay of Islands YC",65.0,77.0,[11,10,10,10,[5,12.0,"DNF",1,"(12.0 DNF)"],[6,12.0,"DNC",0,"12.0 DNC"],[7,12.0,"DNC",0,"12.0 DNC"]]]]},{"slug":"sir-peter-blake-regatta-2026-iqfoil","name":"24th Sir Peter Blake Torbay Regatta 2026 (iQFOiL)","boat_class":"iQFOiL","division":"Open","fleet_size":8,"race_count":9,"score_count":72,"url":"https://www.sailwave.com/results/TorbaySC/spbr26courseD.htm","source":"24th Sir Peter Blake Torbay Regatta 2026 - iQFOiL Class (sailwave.com)","rows":[[1,"NZL","NZL 9","Vlad Misescu","M","","","Bay of Islands YC",8.0,9.0,[-1,1,1,1,1,1,1,1,1]],[2,"NZL","NZL 306","Nicolas Segers","M","","","Royal Akarana YC",18.0,21.0,[2,2,2,-3,2,2,3,2,3]],[3,"NZL","NZL 222","Elbe White","F","","","Kohimarama YC",22.0,27.0,[3,3,4,2,-5,3,2,3,2]],[4,"NZL","NZL 43","Margarita Konstantinova","F","","","Manly SC",30.0,34.0,[-4,4,3,4,3,4,4,4,4]],[5,"NZL","NZL 5","Gabrielle Dalton-Wilson","F","","","Manly SC",39.0,44.0,[-5,5,5,5,4,5,5,5,[9,5.0,"TLE",0,"5.0 TLE"]]],[6,"NZL","NZL 4","Victoria Konstantinova","F","","","Manly SC",55.0,64.0,[[1,8.0,"TLE",0,"8.0 TLE"],6,6,6,[5,6.0,"TLE",0,"6.0 TLE"],8,[7,9.0,"NSC",1,"(9.0 NSC)"],[8,6.0,"TLE",0,"6.0 TLE"],[9,9.0,"DNC",0,"9.0 DNC"]]],[7,"NZL","NZL 20","Ewan Wilson","M","","","Wakatere BC",55.0,64.0,[7,7,[3,7.0,"TLE",0,"7.0 TLE"],7,[5,6.0,"TLE",0,"6.0 TLE"],6,[7,6.0,"TLE",0,"6.0 TLE"],[8,9.0,"DNC",1,"(9.0 DNC)"],[9,9.0,"DNC",0,"9.0 DNC"]]],[8,"NZL","NZL 42","Charlie Sorrell","M","","","Wakatere BC",57.0,66.0,[6,8,[3,7.0,"TLE",0,"7.0 TLE"],[4,8.0,"TLE",0,"8.0 TLE"],[5,6.0,"TLE",0,"6.0 TLE"],7,[7,6.0,"TLE",0,"6.0 TLE"],[8,9.0,"DNC",1,"(9.0 DNC)"],[9,9.0,"DNC",0,"9.0 DNC"]]]]}]'::jsonb;
BEGIN
  INSERT INTO regatta_events (name, slug, start_date, end_date, venue, organizer, classes, counts_for_ranking, is_selection_trial)
  VALUES (
    '24th Sir Peter Blake Torbay Regatta 2026',
    'sir-peter-blake-regatta-2026',
    '2026-12-05',
    '2026-12-06',
    'Torbay Sailing Club, Waiake Beach, Auckland, New Zealand',
    'Torbay Sailing Club',
    '["Optimist","ILCA 4","ILCA 6","29er","420","iQFOiL"]'::jsonb,
    false,
    false
  )
  ON CONFLICT (slug) DO UPDATE
  SET name = EXCLUDED.name,
      start_date = EXCLUDED.start_date,
      end_date = EXCLUDED.end_date,
      venue = EXCLUDED.venue,
      organizer = EXCLUDED.organizer,
      classes = EXCLUDED.classes,
      updated_at = now()
  RETURNING id INTO v_event_id;

  FOR v_reg IN SELECT * FROM jsonb_array_elements(v_payload)
  LOOP
    INSERT INTO regattas (
      name, slug, event_id, date, end_date, total_fleet_size, division, race_count,
      geography, boat_class, counts_for_ranking, venue, organizer,
      official_results_url, official_results_source_name, status
    )
    VALUES (
      v_reg->>'name',
      v_reg->>'slug',
      v_event_id,
      '2026-12-05',
      '2026-12-06',
      (v_reg->>'fleet_size')::int,
      v_reg->>'division',
      (v_reg->>'race_count')::int,
      'NZL',
      v_reg->>'boat_class',
      false,
      'Torbay Sailing Club, Waiake Beach, Auckland, New Zealand',
      'Torbay Sailing Club',
      v_reg->>'url',
      v_reg->>'source',
      'published'
    )
    ON CONFLICT (slug) DO UPDATE
    SET name = EXCLUDED.name,
        event_id = EXCLUDED.event_id,
        date = EXCLUDED.date,
        end_date = EXCLUDED.end_date,
        total_fleet_size = EXCLUDED.total_fleet_size,
        division = EXCLUDED.division,
        race_count = EXCLUDED.race_count,
        boat_class = EXCLUDED.boat_class,
        counts_for_ranking = false,
        official_results_url = EXCLUDED.official_results_url,
        official_results_source_name = EXCLUDED.official_results_source_name,
        status = 'published',
        updated_at = now()
    RETURNING id INTO v_regatta_id;

    FOR v_row IN SELECT * FROM jsonb_array_elements(v_reg->'rows')
    LOOP
      -- Match or create helm
      v_helm_id := NULL;
      SELECT id INTO v_helm_id FROM sailors
      WHERE lower(trim(name)) = lower(trim(v_row->>3)) AND nationality = (v_row->>1)
      LIMIT 1;
      IF v_helm_id IS NULL THEN
        SELECT s.id INTO v_helm_id FROM sailor_aliases sa
        JOIN sailors s ON s.id = sa.sailor_id
        WHERE lower(trim(sa.alias_name)) = lower(trim(v_row->>3)) AND s.nationality = (v_row->>1)
        LIMIT 1;
      END IF;
      IF v_helm_id IS NULL THEN
        SELECT count(*), min(id::text)::uuid INTO v_cnt, v_helm_id
        FROM sailors WHERE lower(trim(name)) = lower(trim(v_row->>3));
        IF v_cnt <> 1 THEN v_helm_id := NULL; END IF;
      END IF;
      IF v_helm_id IS NULL THEN
        INSERT INTO sailors (name, handle, nationality, gender, sail_number, club)
        VALUES (
          v_row->>3,
          trim(both '-' from regexp_replace(lower(COALESCE(NULLIF(regexp_replace(v_row->>3, '[^a-zA-Z0-9]+', '-', 'g'), '-'), 'sailor')), '^-+|-+$', '', 'g')) || '-' || substr(gen_random_uuid()::text, 1, 8),
          v_row->>1,
          NULLIF(v_row->>4, ''),
          v_row->>2,
          v_row->>7
        )
        RETURNING id INTO v_helm_id;
      END IF;

      -- Match or create crew if double-handed
      v_crew_id := NULL;
      IF COALESCE(v_row->>5, '') <> '' THEN
        SELECT id INTO v_crew_id FROM sailors
        WHERE lower(trim(name)) = lower(trim(v_row->>5)) AND nationality = (v_row->>1)
        LIMIT 1;
        IF v_crew_id IS NULL THEN
          SELECT s.id INTO v_crew_id FROM sailor_aliases sa
          JOIN sailors s ON s.id = sa.sailor_id
          WHERE lower(trim(sa.alias_name)) = lower(trim(v_row->>5)) AND s.nationality = (v_row->>1)
          LIMIT 1;
        END IF;
        IF v_crew_id IS NULL THEN
          SELECT count(*), min(id::text)::uuid INTO v_cnt, v_crew_id
          FROM sailors WHERE lower(trim(name)) = lower(trim(v_row->>5));
          IF v_cnt <> 1 THEN v_crew_id := NULL; END IF;
        END IF;
        IF v_crew_id IS NULL THEN
          INSERT INTO sailors (name, handle, nationality, gender, sail_number, club)
          VALUES (
            v_row->>5,
            trim(both '-' from regexp_replace(lower(COALESCE(NULLIF(regexp_replace(v_row->>5, '[^a-zA-Z0-9]+', '-', 'g'), '-'), 'sailor')), '^-+|-+$', '', 'g')) || '-' || substr(gen_random_uuid()::text, 1, 8),
            v_row->>1,
            NULLIF(v_row->>6, ''),
            v_row->>2,
            v_row->>7
          )
          RETURNING id INTO v_crew_id;
        END IF;
      END IF;

      v_note := format('Imported from %s (SailNo: %s, Club: %s). Confirmed finalised via Yachting NZ (https://www.yachtingnz.org.nz/news/2026-sir-peter-blake-regatta-results).', v_reg->>'source', v_row->>2, v_row->>7);
      IF (v_reg->>'slug') = 'sir-peter-blake-regatta-2026-optimist-open' THEN
        v_note := v_note || ' Note: Sailwave spbr26courseB.htm (13:02 Dec 6, 5 races) lists Zachary Loader 1st / Alvin Zhang 2nd, whereas YNZ recap lists Alvin Zhang 1st / Zachary Loader 2nd.';
      END IF;

      INSERT INTO regatta_results (
        sailor_id, regatta_id, entry_sail_number, rank, nett_score, total_score,
        gender, nationality, official_url, evidence_notes, verification_status, verified_at
      )
      VALUES (
        v_helm_id, v_regatta_id, v_row->>2, (v_row->>0)::int, (v_row->>8)::real, (v_row->>9)::real,
        NULLIF(v_row->>4, ''), v_row->>1, v_reg->>'url', v_note, 'verified', now()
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
      VALUES (
        v_rr_id, v_helm_id, v_row->>3, 1,
        CASE WHEN v_crew_id IS NOT NULL THEN 'helm' ELSE 'solo' END,
        'matched', true
      )
      ON CONFLICT (regatta_result_id, display_order) DO UPDATE
      SET sailor_id = EXCLUDED.sailor_id, source_name = EXCLUDED.source_name, role = EXCLUDED.role, updated_at = now();

      IF v_crew_id IS NOT NULL THEN
        INSERT INTO regatta_result_participants (
          regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
        )
        VALUES (v_rr_id, v_crew_id, v_row->>5, 2, 'crew', 'matched', true)
        ON CONFLICT (regatta_result_id, display_order) DO UPDATE
        SET sailor_id = EXCLUDED.sailor_id, source_name = EXCLUDED.source_name, role = EXCLUDED.role, updated_at = now();
      END IF;

      v_idx := 0;
      FOR v_rc IN SELECT * FROM jsonb_array_elements(v_row->10)
      LOOP
        v_idx := v_idx + 1;
        IF jsonb_typeof(v_rc) = 'number' THEN
          v_rnum := v_idx;
          v_rdisc := (v_rc::int < 0);
          v_rpts := abs(v_rc::int)::real;
          v_rcode := NULL;
          v_rraw := CASE WHEN v_rdisc THEN format('(%s.0)', abs(v_rc::int)) ELSE format('%s.0', abs(v_rc::int)) END;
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
    FROM regatta_race_results rrr
    JOIN regatta_results rr ON rr.id = rrr.regatta_result_id
    WHERE rr.regatta_id = v_regatta_id;
    IF v_race_cnt <> (v_reg->>'score_count')::int THEN
      RAISE EXCEPTION 'Expected % race scores for %, got %', v_reg->>'score_count', v_reg->>'slug', v_race_cnt;
    END IF;

    SELECT count(*) INTO v_bad_rows
    FROM (
      SELECT rr.id, rr.total_score, rr.nett_score,
             sum(rrr.score) AS calc_tot,
             sum(rrr.score) FILTER (WHERE NOT rrr.discarded) AS calc_nett
      FROM regatta_results rr
      JOIN regatta_race_results rrr ON rrr.regatta_result_id = rr.id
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
