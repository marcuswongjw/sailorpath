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
  v_payload jsonb := '[{"slug":"hkoda-open-and-national-championships-2024-optimist-main","name":"HKODA Open and National Championships 2024 — Optimist Main","division":"Main","fleet_size":58,"race_count":9,"score_count":522,"url":"https://theclubspot.com/regatta/Epe68sdo3W/results","rows":[[1,"HKG","HKG 253","Zihan Liu","","RHKYC",16.0,33.0,[2,3,-10,1,3,5,-7,1,1]],[2,"THA","THA 1253","Pailin Jaroenpon","","THODA",18.0,38.0,[5,-9,1,2,-11,2,4,2,2]],[3,"THA","THA 1289","Karit Phrammanee","","THODA",31.0,58.0,[-12,11,4,3,1,6,1,-15,5]],[4,"HKG","HKG 226","Tara Maliah","","RHKYC",33.0,54.0,[6,1,3,6,-12,8,2,-9,7]],[5,"SGP","SGP 121","Ethan Chia","","SAFYC",33.0,62.0,[4,-17,-12,5,5,4,5,6,4]],[6,"HKG","HKG 535","Margaux Nguyen-Minh","","ABC",38.0,61.0,[3,6,-11,11,7,1,6,4,-12]],[7,"HKG","HKG 304","Chantal Henriksson","","HHYC",42.0,74.0,[11,5,2,7,-16,-16,8,3,6]],[8,"SGP","SGP 142","Sean Kum","","Safyc",56.0,130.0,[1,2,14,9,8,-15,11,11,[9,59.0,"UFD",1,"(UFD)"]]],[9,"HKG","HKG 343","Kian Anderson","","HHYC",58.0,140.0,[-23,15,5,[4,59.0,"RET",1,"(RET)"],2,3,13,10,10]],[10,"SGP","SGP 3146","Teck Woon Pee","","SAFYC",61.0,138.0,[7,-18,6,8,10,14,3,13,[9,59.0,"UFD",1,"(UFD)"]]],[11,"SGP","SGP 122","Zeph Wan","","SAFYC",66.0,101.0,[-16,12,-19,4,6,11,9,8,16]],[12,"HKG","HKG 537","Alix Nguyen-Minh","","ABC",72.0,122.0,[13,4,7,17,14,9,-21,-29,8]],[13,"HKG","HKG 238","Jessica Liu","","RHKYC",79.0,128.0,[17,-25,15,10,13,-24,10,5,9]],[14,"SGP","SGP 149","Lucas Cao","","SAFYC",83.0,151.0,[-39,-29,26,14,4,10,14,12,3]],[15,"IND","IND 1632","Shreya Krishna Lakshminarayanan","","Tamilnadu Sailing Association",105.0,157.0,[14,-23,8,16,9,-29,22,17,19]],[16,"HKG","HKG 563","Lucien Cohen-Addad","","ABC",113.0,192.0,[22,13,23,22,15,-48,-31,7,11]],[17,"THA","THA 88","Pattarakorn Poonpat","","THODA",121.0,182.0,[-25,7,25,13,17,23,16,20,-36]],[18,"HKG","HKG 313","Katie Lai","","HHYC",128.0,195.0,[28,16,9,-32,18,25,18,-35,14]],[19,"HKG","HKG 299","Jolin Zheng","","RHKYC",130.0,208.0,[-43,-35,35,12,20,12,12,26,13]],[20,"HKG","HKG 275","Rohan Maliah","","RHKYC",133.0,210.0,[18,10,17,20,23,22,23,-44,-33]],[21,"HKG","HKG 331","Cheuk Hymn Decimus Chan","","HHYC",139.0,206.0,[20,-27,20,25,27,7,17,-40,23]],[22,"HKG","HKG 260","Xinran Liu","","RHKYC",143.0,212.0,[30,8,13,-37,30,-32,15,32,15]],[23,"HKG","HKG 526","Keira Hwang","","ABC",145.0,206.0,[21,21,21,19,-29,18,-32,27,18]],[24,"HKG","HKG 259","Scarlett Tao","","RHKYC",149.0,225.0,[9,14,36,21,-39,-37,30,22,17]],[25,"AUS","AUS 1852","Ashlea Tan","","Sandringham Yacht Club",154.0,220.0,[10,26,-33,26,25,17,-33,23,27]],[26,"HKG","HKG 539","Alex Hon","","ABC",159.0,213.0,[15,-32,18,[4,59.0,"DNE",0,"DNE"],19,13,19,16,-22]],[27,"HKG","HKG 316","Leanna Lee","","HHYC",168.0,259.0,[31,20,31,-49,26,26,20,14,-42]],[28,"HKG","HKG 225","Penelope Wilde","","RHKYC",171.0,243.0,[24,-34,34,15,21,28,25,24,-38]],[29,"SGP","SGP 4729","Gemma Huan Heng CHEN","","PA",177.0,251.0,[-41,22,16,23,31,27,26,-33,32]],[30,"HKG","HKG 322","Jaime Rouget","","HHYC",179.0,252.0,[26,-37,28,18,-36,19,29,28,31]],[31,"SGP","SGP 716","Charles Kong","","CSC",186.0,281.0,[33,19,24,[4,59.0,"RET",1,"(RET)"],32,21,-36,31,26]],[32,"HKG","HKG 305","Loan Ethan Schuhmann","","HHYC",199.0,302.0,[19,40,27,36,-44,[6,59.0,"BFD",1,"(BFD)"],38,19,20]],[33,"TPE","TPE 323","YONG RAY CHUANG","","RVYC",203.0,284.0,[-42,31,32,28,24,36,28,-39,24]],[34,"HKG","HKG 302","Manchak Cheung","","Hhyc",212.0,320.0,[-49,28,[3,59.0,"UFD",1,"(UFD)"],24,22,[6,59.0,"DNE",0,"DNE"],24,21,34]],[35,"HKG","HKG 314","Zhuowen Sophie Shao","","HHYC",217.0,314.0,[35,36,22,35,34,20,-42,[8,55.0,"SCP",1,"(SCP)"],35]],[36,"HKG","HKG 236","Qiheng Liu","","RHKYC",219.0,311.0,[29,30,43,33,-46,-46,27,36,21]],[37,"HKG","HKG 303","Markus Doh Vinna","","HHYC",225.0,316.0,[36,-43,-48,31,38,30,35,25,30]],[38,"HKG","HKG 501","Karisse Hah","","ABC",226.0,306.0,[38,33,29,34,-40,33,-40,34,25]],[39,"HKG","HKG 204","Ching Jaymee Ip","","RHKYC",247.0,339.0,[27,39,38,30,37,35,41,-45,-47]],[40,"HKG","HKG 262","Valentina Trevino","","RHKYC",250.0,339.0,[32,38,37,39,33,34,-47,-42,37]],[41,"MAC","MAC 9999","Muyu Lu","","AVM",257.0,353.0,[44,-51,39,38,42,31,-45,18,45]],[42,"AUS","AUS 1012","Louis Coates","","Mornington Yacht Club",267.0,368.0,[46,-50,-51,27,28,40,34,49,43]],[43,"HKG","HKG 218","Erik Rydin","","RHKYC",269.0,363.0,[40,-46,45,29,-48,41,37,38,39]],[44,"HKG","HKG 300","Annabel Hazel Lam","","HHYC",294.0,408.0,[51,45,44,[4,59.0,"DSQ",1,"(DSQ)"],43,38,44,-55,29]],[45,"AUS","AUS 1870","Stirling Marshall","","Albury Wodonga Sailing Club",297.0,407.0,[-57,-53,52,41,35,44,39,46,40]],[46,"HKG","HKG 506","Ethan Kiu","","ABC",298.0,416.0,[8,24,30,[4,59.0,"DNC",1,"(DNC)"],[5,59.0,"DNC",1,"(DNC)"],[6,59.0,"DNC",0,"DNC"],[7,59.0,"DNC",0,"DNC"],[8,59.0,"DNC",0,"DNC"],[9,59.0,"DNC",0,"DNC"]]],[47,"TPE","TPE 331","Charlton Chen","","TPE Sailing Team",300.0,398.0,[47,-48,-50,44,47,45,46,43,28]],[48,"HKG","HKG 224","Timothee FRANSES","","RHKYC",308.0,421.0,[34,-54,40,45,50,47,[7,59.0,"RET",1,"(RET)"],51,41]],[49,"HKG","HKG 525","Keana Hah","","ABC",309.0,408.0,[37,44,-49,-50,49,42,43,48,46]],[50,"TPE","TPE 306","Chi-Fang Huang","","Tapei Sailing Team",309.0,410.0,[45,41,47,40,45,43,-51,-50,48]],[51,"HKG","HKG 254","Jarvis Wong","","RHKYC",319.0,424.0,[48,42,41,-53,41,49,48,-52,50]],[52,"SGP","SGP 715","Cecilia Kong","","CSC",321.0,439.0,[[1,59.0,"DNC",1,"(DNC)"],[2,59.0,"DNC",1,"(DNC)"],[3,59.0,"DNC",0,"DNC"],47,53,39,49,30,44]],[53,"MAC","MAC 7768","Yunxi Jin","","AVM",345.0,458.0,[55,-57,-56,42,51,51,53,41,52]],[54,"HKG","HKG 315","Xavier Lam","","HHYC",345.0,463.0,[50,52,46,43,[5,59.0,"DNF",1,"(DNF)"],[6,59.0,"RET",1,"(RET)"],52,53,49]],[55,"HKG","HKG 227","Dorian Olivares","","RHKYC",346.0,456.0,[52,-55,42,52,-55,50,50,47,53]],[56,"MAC","MAC 88","Pak Man Chan","","AVM",362.0,471.0,[53,49,-54,51,52,52,-55,54,51]],[57,"MAC","MAC 102","Chi In Jasper Tang","","AVM",363.0,473.0,[-54,47,53,48,54,53,54,-56,54]],[58,"MAC","MAC 13","Alexandre Gomes da Costa Couto","","AVM",382.0,500.0,[56,56,55,46,56,54,[7,59.0,"RET",1,"(RET)"],[8,59.0,"DNS",1,"(DNS)"],[9,59.0,"RET",0,"RET"]]]]},{"slug":"hkoda-open-and-national-championships-2024-optimist-intermediate","name":"HKODA Open and National Championships 2024 — Optimist Intermediate","division":"Intermediate","fleet_size":41,"race_count":9,"score_count":328,"url":"https://theclubspot.com/regatta/Epe68sdo3W/results","rows":[[1,"HKG","HKG 308","Nathan, Nande Li","","HHYC",16.0,35.0,[4,1,-8,2,1,-11,1,7]],[2,"HKG","HKG 911","Ka Wai Chloe Wan","","HKSF",17.0,54.0,[-19,-18,1,1,4,2,6,3]],[3,"HKG","HKG 100","Xinyi Evelyn Lyu","","RHKYC",18.0,53.0,[-22,2,4,6,-13,3,2,1]],[4,"HKG","HKG 301","Olivia Ellis","","HHYC",23.0,56.0,[5,5,-19,-14,3,4,4,2]],[5,"HKG","HKG 921","Cheuk Yee Shen","","HKSF",32.0,70.0,[-12,9,-26,3,10,[6,3.0,"SCP",0,"SCP"],3,4]],[6,"HKG","HKG 509","Aurelia Wilson","","ABC",37.0,75.0,[3,11,-14,9,2,7,-24,5]],[7,"HKG","HKG 514","Charles Ciemniak","","ABC",42.0,83.0,[10,-13,3,4,8,-28,8,9]],[8,"HKG","HKG 319","Miu Sze Gianna Ho","","HHYC",46.0,90.0,[8,3,5,7,15,8,-22,-22]],[9,"HKG","HKG 310","Roman Choi","","Hebe",52.0,113.0,[[1,42.0,"UFD",1,"(UFD)"],10,2,5,-19,5,17,13]],[10,"HKG","HKG 915","Alexis LANDY","","HKSF",52.0,113.0,[-26,4,-35,10,12,13,5,8]],[11,"HKG","HKG 309","Elgin Chan","","HHYC",54.0,121.0,[2,6,17,[4,42.0,"RET",1,"(RET)"],16,-25,7,6]],[12,"HKG","HKG 311","Wenbo Yan","","Hhyc",57.0,111.0,[1,7,18,11,7,-23,13,-31]],[13,"HKG","HKG 923","James Chaisit","","HKSF",58.0,142.0,[6,23,7,[4,42.0,"RET",1,"(RET)"],5,6,[7,42.0,"UFD",1,"(UFD)"],11]],[14,"HKG","HKG 593","Meghan Cohen-Addad","","ABC",66.0,104.0,[7,-21,11,-17,6,14,12,16]],[15,"USA","USA 61377","Eva Murat","","RHKYC",68.0,100.0,[-14,14,6,13,14,10,11,-18]],[16,"HKG","HKG 516","Sophie Mitchell","","ABC",76.0,121.0,[15,17,-23,15,-22,9,10,10]],[17,"HKG","HKG 240","Owen Ou","","RHKYC",80.0,143.0,[18,8,[3,42.0,"DNS",1,"(DNS)"],8,11,17,18,-21]],[18,"CHN","CHN 6019","Lo Sze Shuen","","Blue water Racing",83.0,135.0,[-21,20,10,12,9,-31,15,17]],[19,"HKG","HKG 924","Hantao Zhou","","HKSF",88.0,130.0,[-20,-22,13,16,18,12,9,20]],[20,"SGP","SGP 3606","Matthew Qin Hao Chiam","","SAFYC",88.0,158.0,[11,12,12,[4,42.0,"DSQ",1,"(DSQ)"],20,21,-28,12]],[21,"HKG","HKG 920","Enoch Chau","","HKSF",90.0,130.0,[9,16,-20,18,17,15,-20,15]],[22,"SGP","SGP 3137","Hanyue Ouyang","","One''15 Marina Club",106.0,159.0,[-27,15,16,19,23,-26,19,14]],[23,"HKG","HKG 919","Michael, Ho Jie Sun","","HKSF",118.0,176.0,[16,19,-28,20,21,16,-30,26]],[24,"HKG","HKG 922","Tsz Fung Wong","","HKSF",124.0,198.0,[17,26,9,[4,42.0,"DSQ",1,"(DSQ)"],24,-32,21,27]],[25,"HKG","HKG 529","Isaac Wang","","ABC",134.0,209.0,[13,25,22,[4,42.0,"RET",1,"(RET)"],27,-33,14,33]],[26,"HKG","HKG 905","Cheuk Ting Liu","","HKSSA",140.0,224.0,[[1,42.0,"DNC",1,"(DNC)"],27,21,[4,42.0,"DNF",1,"(DNF)"],30,22,16,24]],[27,"HKG","HKG 917","Alterf Kwong Ching Tse","","HKSF",143.0,206.0,[23,24,-27,[4,36.0,"SCP",1,"(SCP)"],26,19,26,25]],[28,"CHN","CHN 6001","Wang MingHan","","Blue water racing team",149.0,211.0,[28,-31,15,22,25,29,-31,30]],[29,"HKG","HKG 902","Ka Yau Mi","","HKSSA",156.0,220.0,[29,-30,25,26,28,-34,25,23]],[30,"HKG","HKG 906","Leung Wing Hei","","HKSSA",161.0,230.0,[24,29,24,24,31,-37,29,-32]],[31,"HKG","HKG 502","Alice Cheung","","ABC",164.0,235.0,[25,28,-36,21,29,-35,27,34]],[32,"HKG","HKG 500","Lilly Charlotte Grimm","","ABC",186.0,270.0,[[1,42.0,"DNC",1,"(DNC)"],[2,42.0,"DNC",1,"(DNC)"],30,25,[5,42.0,"DNC",0,"DNC"],27,33,29]],[33,"HKG","HKG 102","Nie Clark","","Non",187.0,271.0,[[1,42.0,"DNC",1,"(DNC)"],[2,42.0,"DNC",1,"(DNC)"],34,[4,42.0,"DNS",0,"DNS"],[5,42.0,"DNC",0,"DNC"],18,23,28]],[34,"HKG","HKG 518","Alexandra Lau","","ABC",196.0,280.0,[[1,42.0,"DNC",1,"(DNC)"],[2,42.0,"DNC",1,"(DNC)"],29,27,[5,42.0,"DSQ",0,"DSQ"],24,32,[8,42.0,"DNC",0,"DNC"]]],[35,"HKG","HKG 101","Alice Nie","","Non",207.0,291.0,[[1,42.0,"DNC",1,"(DNC)"],[2,42.0,"DNC",1,"(DNC)"],32,[4,42.0,"RET",0,"RET"],[5,42.0,"DNC",0,"DNC"],30,[7,42.0,"DSQ",0,"DSQ"],19]],[36,"HKG","HKG 513","Sofie Marlene Grimm","","ABC",211.0,295.0,[[1,42.0,"DNC",1,"(DNC)"],[2,42.0,"DNC",1,"(DNC)"],31,[4,42.0,"DNC",0,"DNC"],[5,42.0,"DNC",0,"DNC"],20,34,[8,42.0,"DNC",0,"DNC"]]],[37,"HKG","HKG 519","Olive Pat","","ABC",230.0,314.0,[[1,42.0,"DNC",1,"(DNC)"],[2,42.0,"DNC",1,"(DNC)"],33,[4,42.0,"DNC",0,"DNC"],[5,42.0,"DNC",0,"DNC"],36,35,[8,42.0,"DNC",0,"DNC"]]],[38,"HKG","HKG 903","Yan chi Choi","","HKSSA",240.0,324.0,[30,[2,42.0,"RET",1,"(RET)"],[3,42.0,"DNC",1,"(DNC)"],[4,42.0,"DNC",0,"DNC"],[5,42.0,"DNC",0,"DNC"],[6,42.0,"DNC",0,"DNC"],[7,42.0,"DNC",0,"DNC"],[8,42.0,"DNC",0,"DNC"]]],[39,"HKG","HKG 904","Wong Chi Lok","","HKSSA",252.0,336.0,[[1,42.0,"DNC",1,"(DNC)"],[2,42.0,"DNC",1,"(DNC)"],[3,42.0,"DNC",0,"DNC"],[4,42.0,"DNC",0,"DNC"],[5,42.0,"DNC",0,"DNC"],[6,42.0,"DNC",0,"DNC"],[7,42.0,"DNC",0,"DNC"],[8,42.0,"DNC",0,"DNC"]]],[40,"AUS","AUS 1111","Aubrey Tan","","Sandringham Yacht Club",252.0,336.0,[[1,42.0,"DNC",1,"(DNC)"],[2,42.0,"DNC",1,"(DNC)"],[3,42.0,"DNC",0,"DNC"],[4,42.0,"DNC",0,"DNC"],[5,42.0,"DNC",0,"DNC"],[6,42.0,"DNC",0,"DNC"],[7,42.0,"DNC",0,"DNC"],[8,42.0,"DNC",0,"DNC"]]],[41,"HKG","HKG 907","Lok Tin Law","","HKSSA",252.0,336.0,[[1,42.0,"RET",1,"(RET)"],[2,42.0,"DNC",1,"(DNC)"],[3,42.0,"DNC",0,"DNC"],[4,42.0,"DNC",0,"DNC"],[5,42.0,"DNC",0,"DNC"],[6,42.0,"DNC",0,"DNC"],[7,42.0,"DNC",0,"DNC"],[8,42.0,"DNC",0,"DNC"]]]]},{"slug":"hkoda-open-and-national-championships-2024-optimist-green","name":"HKODA Open and National Championships 2024 — Optimist Green","division":"Green","fleet_size":26,"race_count":9,"score_count":208,"url":"https://theclubspot.com/regatta/Epe68sdo3W/results","rows":[[1,"HKG","HKG 8","Jake Wang","","HHYC",12.0,46.0,[-7,1,3,2,[5,27.0,"DNS",1,"(DNS)"],4,1,1]],[2,"HKG","HKG 910","Coen Woo","","HKSF",15.0,30.0,[1,-6,2,1,4,3,-9,4]],[3,"AUS","AUS 1111C","Aubrey Tan","","Sandringham Yacht Club",16.0,31.0,[-6,2,1,6,1,1,5,-9]],[4,"CHN","CHN 6004","Lu ChunTin","","Blue water racing team",20.0,38.0,[5,3,-10,-8,5,2,2,3]],[5,"HKG","HKG 8888","Dao Zhou","","AVM",23.0,37.0,[4,5,5,3,2,-6,4,-8]],[6,"HKG","HKG 912","Law Hoi Kiu","","HKSF",34.0,62.0,[2,4,9,4,-17,9,6,-11]],[7,"HKG","HKG 916","Tsing Fai Hui","","HKSF",35.0,58.0,[3,-13,4,-10,3,8,10,7]],[8,"HKG","HKG 918","Chenhao Li","","HKSF",37.0,73.0,[8,-9,7,5,[5,27.0,"DNF",1,"(DNF)"],7,8,2]],[9,"CHN","CHN 6005","Choi Ho Yeung","","Blue water racing team",45.0,71.0,[9,8,-14,-12,8,5,3,12]],[10,"HKG","HKG 903C","Yan chi Choi","","HKSSA",59.0,86.0,[-13,12,12,13,6,11,-14,5]],[11,"HKG","HKG 511","Augustine Mitchell","","ABC",59.0,102.0,[[1,27.0,"DNF",1,"(DNF)"],-16,8,7,7,10,12,15]],[12,"HKG","HKG 52","Sam Iao Wa","","AVM",60.0,97.0,[-19,-18,6,9,9,16,7,13]],[13,"HKG","HKG 909","Jaythan Lee","","HKSF",63.0,106.0,[10,7,[3,27.0,"DNF",1,"(DNF)"],-16,11,13,16,6]],[14,"HKG","HKG 60","Sam Hoi Wa","","AVM",68.0,101.0,[11,11,11,-19,-14,12,13,10]],[15,"CHN","CHN 6020","Lu Chun Yui","","",79.0,124.0,[12,10,-18,14,[5,27.0,"DNF",1,"(DNF)"],14,11,18]],[16,"HKG","HKG 913","Hei Kiu Sophie Ng","","HKSF",89.0,130.0,[14,19,13,-20,13,15,15,-21]],[17,"CHN","CHN 6010","Chu YaoJia","","Blue water racing team",93.0,135.0,[18,14,17,11,15,18,-23,-19]],[18,"CHN","CHN 6011","Zhang BiRu","","Blue water racing team",93.0,137.0,[15,15,16,15,12,-22,-22,20]],[19,"HKG","HKG 907C","Lok Tin Law","","HKSSA",94.0,131.0,[16,17,-19,-18,10,17,18,16]],[20,"CHN","CHN 6018","Liu Rui Xi","","Blue water racing team",119.0,173.0,[[1,27.0,"DNF",1,"(DNF)"],[2,27.0,"DNF",1,"(DNF)"],20,17,[5,27.0,"DNF",0,"DNF"],21,17,17]],[21,"HKG","HKG 904C","Wong Chi Lok","","HKSSA",121.0,175.0,[[1,27.0,"DNF",1,"(DNF)"],[2,27.0,"DNF",1,"(DNF)"],15,[4,27.0,"DNF",0,"DNF"],[5,27.0,"DNF",0,"DNF"],19,19,14]],[22,"HKG","HKG 3","Thea Rydin","","HHYC",122.0,172.0,[17,20,21,21,[5,27.0,"DNF",1,"(DNF)"],-23,21,22]],[23,"HKG","HKG 1","Emelie Backe","","HHYC",133.0,187.0,[[1,27.0,"DNS",1,"(DNS)"],[2,27.0,"DNS",1,"(DNS)"],[3,27.0,"DNS",0,"DNS"],[4,27.0,"DNS",0,"DNS"],16,20,20,23]],[24,"HKG","HKG 138","Jeffrey Ng","","HKSSA",162.0,216.0,[[1,27.0,"RET",1,"(RET)"],[2,27.0,"DNS",1,"(DNS)"],[3,27.0,"DNS",0,"DNS"],[4,27.0,"DNS",0,"DNS"],[5,27.0,"DNF",0,"DNF"],[6,27.0,"DNS",0,"DNS"],[7,27.0,"DNS",0,"DNS"],[8,27.0,"DNS",0,"DNS"]]],[25,"HKG","HKG 914","Kar Lai Kelly Lam","","HKSF",162.0,216.0,[[1,27.0,"DNC",1,"(DNC)"],[2,27.0,"DNC",1,"(DNC)"],[3,27.0,"DNC",0,"DNC"],[4,27.0,"DNC",0,"DNC"],[5,27.0,"DNC",0,"DNC"],[6,27.0,"DNC",0,"DNC"],[7,27.0,"DNC",0,"DNC"],[8,27.0,"DNC",0,"DNC"]]],[26,"HKG","HKG 323","Andrea Ferrante","","HHYC",162.0,216.0,[[1,27.0,"DNC",1,"(DNC)"],[2,27.0,"DNC",1,"(DNC)"],[3,27.0,"DNC",0,"DNC"],[4,27.0,"DNC",0,"DNC"],[5,27.0,"DNC",0,"DNC"],[6,27.0,"DNC",0,"DNC"],[7,27.0,"DNC",0,"DNC"],[8,27.0,"DNC",0,"DNC"]]]]}]'::jsonb;
BEGIN
  INSERT INTO regatta_events (name, slug, start_date, end_date, venue, organizer, classes, counts_for_ranking, is_selection_trial)
  VALUES (
    'HKODA Open and National Championships 2024',
    'hkoda-open-and-national-championships-2024',
    '2024-10-10',
    '2024-10-13',
    'Middle Island, Hong Kong',
    'Hong Kong Optimist Dinghy Association (HKODA)',
    '["Optimist"]'::jsonb,
    false,
    false
  )
  ON CONFLICT (slug) DO UPDATE
  SET name = EXCLUDED.name, start_date = EXCLUDED.start_date, end_date = EXCLUDED.end_date,
      venue = EXCLUDED.venue, organizer = EXCLUDED.organizer, updated_at = now()
  RETURNING id INTO v_event_id;

  FOR v_reg IN SELECT * FROM jsonb_array_elements(v_payload)
  LOOP
    INSERT INTO regattas (
      name, slug, event_id, date, end_date, total_fleet_size, division, race_count,
      geography, boat_class, counts_for_ranking, venue, organizer,
      official_results_url, official_results_source_name, status
    )
    VALUES (
      v_reg->>'name', v_reg->>'slug', v_event_id, '2024-10-10', '2024-10-13',
      (v_reg->>'fleet_size')::int, v_reg->>'division', (v_reg->>'race_count')::int,
      'HKG', 'Optimist', false, 'Middle Island, Hong Kong',
      'Hong Kong Optimist Dinghy Association (HKODA)', v_reg->>'url',
      'HKODA Open and National Championships 2024 (Clubspot)', 'published'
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
          trim(both '-' from regexp_replace(lower(COALESCE(NULLIF(regexp_replace(v_row->>3, '[^a-zA-Z0-9]+', '-', 'g'), '-'), 'sailor')), '^-+|-+$', '', 'g')) || '-' || substr(gen_random_uuid()::text, 1, 8),
          v_row->>1, NULLIF(v_row->>4, ''), NULLIF(v_row->>2, ''), COALESCE(NULLIF(v_row->>5, ''), 'Unknown')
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
        format('Imported from HKODA Open and National Championships 2024 (Clubspot Epe68sdo3W, SailNo: %s, Club: %s).', v_row->>2, v_row->>5),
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
