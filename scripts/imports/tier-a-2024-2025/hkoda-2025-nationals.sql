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
  v_payload jsonb := '[{"slug":"hkoda-open-and-national-championships-2025-optimist-main","name":"HKODA Open and National Championships 2025 — Optimist Main","division":"Main","fleet_size":55,"race_count":9,"score_count":495,"url":"https://theclubspot.com/regatta/TePywDasHk/results","rows":[[1,"PUR","PUR 103","Ines Mendez-Larminaux","","Club Nautico de San Juan",10.0,15.0,[-2,1,1,2,-3,2,1,1,2]],[2,"HKG","HKG 183","Margaux Nguyen-Minh","","ABC",17.0,32.0,[1,-8,4,3,1,-7,3,2,3]],[3,"HKG","HKG 190","Tara Maliah","","Rhkyc",29.0,42.0,[4,5,-7,1,5,3,5,-6,6]],[4,"HKG","HKG 185","Alix Nguyen-Minh","","ABC",30.0,54.0,[6,4,3,4,2,6,-14,5,-10]],[5,"HKG","HKG 173","Rohan Maliah","","Rhkyc",32.0,64.0,[3,7,-12,9,9,1,2,-20,1]],[6,"CHN","CHN 7031","Jeffrey ZHANG","","CHENJINHAO RACE TEAM",40.0,79.0,[5,3,6,-17,8,4,10,4,-22]],[7,"HKG","HKG 163","Chantal Henriksson","","Hhyc",47.0,78.0,[10,9,8,-11,4,8,-20,3,5]],[8,"HKG","HKG 186","Qiheng Liu","","RHkYC",49.0,93.0,[9,2,5,10,6,-16,6,11,-28]],[9,"HKG","HKG 162","Kian Anderson","","HHYC",52.0,133.0,[7,6,2,5,[5,56.0,"BFD",1,"(BFD)"],-25,4,13,15]],[10,"HKG","HKG 174","Lucien Cohen-Addad","","Abc",70.0,105.0,[11,10,10,-19,14,9,-16,7,9]],[11,"HKG","HKG 182","Meghan Cohen-Addad","","Abc",75.0,122.0,[-29,13,11,6,11,10,-18,12,12]],[12,"HKG","HKG 196","Sirui HUANG","","HHYC/CHENJINHAO RACE TEAM",78.0,127.0,[8,18,14,-26,15,5,8,10,-23]],[13,"HKG","HKG 259","Scarlett Tao","","RHKYC",83.0,131.0,[13,-28,15,15,13,-20,12,8,7]],[14,"HKG","HKG 180","Keira Hwang","","Abc",90.0,142.0,[-28,11,-24,12,10,22,13,14,8]],[15,"HKG","HKG 192","Cheuk Hymn Decimus Chan","","RHKYC",99.0,160.0,[19,-38,9,8,-23,13,11,18,21]],[16,"HKG","HKG 139","Nathan, Nande LI","","HHYC",105.0,179.0,[-41,19,13,13,7,18,-33,17,18]],[17,"HKG","HKG 195","SIYU HUANG","","HHYC/CHENJINHAO RACE TEAM",116.0,174.0,[15,16,-32,16,17,19,9,24,-26]],[18,"HKG","HKG 179","Karisse Hah","","ABC",129.0,182.0,[22,15,23,-29,12,12,-24,21,24]],[19,"HKG","HKG 157","Aidon Xiong","","HHYC",137.0,204.0,[17,12,28,-34,20,-33,22,9,29]],[20,"HKG","HKG 172","Cleo Badenach","","RHKYC",148.0,220.0,[-32,29,21,20,21,-40,21,25,11]],[21,"HKG","HKG 140","Loan Ethan Schuhmann","","HHYC",152.0,218.0,[-35,27,22,25,-31,26,19,19,14]],[22,"HKG","HKG 147","Valorie Bezy","","HHYC",153.0,223.0,[21,21,-36,22,19,28,25,-34,17]],[23,"HKG","HKG 96","Sophie Mitchell","","ABC",154.0,222.0,[-38,-30,25,28,22,11,26,29,13]],[24,"HKG","HKG 171","Markus Doh Vinna","","HHYC",156.0,240.0,[25,22,18,21,16,24,-46,30,-38]],[25,"CHN","CHN 7029","YUJIA YANG","","CHENJINHAO RACE TEAM",160.0,234.0,[14,14,[3,56.0,"DNE",0,"DNE"],-39,-35,14,27,16,19]],[26,"HKG","HKG 187","XINRAN LIU","","RHKYC",162.0,259.0,[43,-51,29,-46,27,37,7,15,4]],[27,"CHN","CHN 7012","JIAHE LIU","","CHENJINHAO RACE TEAM",162.0,238.0,[-39,17,26,-37,26,34,15,28,16]],[28,"THA","THA 996","Levy Wiedmann","","RVYC",166.0,233.5,[24,24,16,[4,32.5,"TIE",1,"(TIE)"],18,-35,30,27,27]],[29,"HKG","HKG 343","Amy Luo","","HHYC",168.0,269.0,[12,20,31,18,[5,56.0,"BFD",1,"(BFD)"],41,23,23,-45]],[30,"HKG","HKG 166","Annabel Hazel Lam","","HHYC",179.0,259.0,[33,23,27,7,24,32,-40,-40,33]],[31,"HKG","HKG 921","Cheuk Yee Shen","","HKSF",181.5,251.5,[16,26,20,[4,32.5,"TIE",0,"TIE"],-34,31,-36,26,30]],[32,"HKG","HKG 262","Valentina Trevino","","Royal Hong Kong Yacht Club",191.0,270.0,[26,36,-37,31,25,36,17,-42,20]],[33,"HKG","HKG 146","Wenbo Yan","","HHYC",205.0,291.0,[20,33,38,14,30,-42,31,-44,39]],[34,"HKG","HKG 158","Jaime Rouget","","HHYC",218.0,324.0,[27,35,19,23,[5,56.0,"BFD",1,"(BFD)"],-50,32,33,49]],[35,"CHN","CHN 7010","Joshua Alan WONG","","CHENJINHAO RACE TEAM",220.0,318.0,[34,25,34,42,29,-45,-53,31,25]],[36,"CHN","CHN 858","Yiyang Qiu","","Chengdu Rainbow Sailing Club",223.0,316.0,[31,-44,33,24,28,39,37,-49,31]],[37,"HKG","HKG 310","Roman Choi","","Hhyc",224.0,315.0,[30,40,-47,36,37,17,29,35,-44]],[38,"HKG","HKG 152","Xavier Lam","","HHYC",226.0,329.0,[-47,31,43,38,[5,56.0,"BFD",1,"(BFD)"],21,34,22,37]],[39,"MAC","MAC 23","Yunxi Jin","","AVM / CHENJINHAO RACE TEAM",227.0,328.0,[18,32,41,-45,[5,56.0,"DSQ",1,"(DSQ)"],30,28,43,35]],[40,"HKG","HKG 193","Elgin Chan","","HHYC",231.0,332.0,[23,-45,35,40,[5,56.0,"BFD",1,"(BFD)"],15,42,36,40]],[41,"HKG","HKG 230","Daniel Shan","","Rhkyc",239.0,331.0,[-49,42,30,35,32,29,-43,39,32]],[42,"HKG","HKG 225","Penelope Wilde","","RHKYC",264.0,376.0,[45,34,42,27,33,27,[7,56.0,"DNC",1,"(DNC)"],[8,56.0,"DNC",1,"(DNC)"],[9,56.0,"DNC",0,"DNC"]]],[43,"AUS","AUS 1844","Stirling Marshall","","AWSC- VIODA",266.0,368.0,[36,37,17,41,[5,56.0,"BFD",1,"(BFD)"],-46,44,45,46]],[44,"HKG","HKG 61377","Eva Murat","","RHKYC",271.0,377.0,[-52,49,39,43,36,23,47,-54,34]],[45,"HKG","HKG 911","Chloe Wan","","HKSF",284.0,386.0,[37,39,-50,30,39,44,48,-52,47]],[46,"HKG","HKG 154","Olivia Ellis","","HHYC",297.0,402.0,[40,46,45,-49,[5,56.0,"BFD",1,"(BFD)"],48,35,47,36]],[47,"HKG","HKG 319","Gianna Ho","","HHYC",301.0,405.0,[46,48,40,51,41,38,-52,37,-52]],[48,"HKG","HKG 924","Hantao Zhou","","HKSF",301.0,406.0,[44,41,44,-52,44,51,39,38,-53]],[49,"HKG","HKG 228","XI JIE GAO","","RHKYC",308.0,412.0,[-48,47,46,[4,56.0,"BFD",1,"(BFD)"],43,47,45,32,48]],[50,"HKG","HKG 98","Charles Ciemniak","","ABC",316.0,419.0,[-50,43,48,47,38,49,41,-53,50]],[51,"HKG","HKG 113","Isaac Wang","","ABC",325.0,429.0,[-51,-53,49,48,45,43,49,48,43]],[52,"CHN","CHN 818","Yanbo Huang","","Chengdu Rainbow Sailing Club",333.0,443.0,[-54,50,52,44,40,52,54,41,[9,56.0,"DSQ",1,"(DSQ)"]]],[53,"HKG","HKG 922","Tsz Fung Wong","","HKSF",334.0,446.0,[42,[2,56.0,"SCP30%",1,"(SCP30%)"],[3,56.0,"DNF",1,"(DNF)"],50,46,53,51,50,42]],[54,"CHN","CHN 869","Jingyi Heng","","Chengdu Rainbow Sailing Club",339.0,450.0,[-55,55,[3,56.0,"DNF",1,"(DNF)"],53,47,54,38,51,41]],[55,"HKG","HKG 920","Enoch Chau","","HKSF",347.0,456.0,[53,-54,51,54,42,-55,50,46,51]]]},{"slug":"hkoda-open-and-national-championships-2025-optimist-intermediate","name":"HKODA Open and National Championships 2025 — Optimist Intermediate","division":"Intermediate","fleet_size":28,"race_count":9,"score_count":252,"url":"https://theclubspot.com/regatta/TePywDasHk/results","rows":[[1,"CHN","CHN 5705","Jayden Zhang","","Schonst Sailing Club",7.0,13.0,[-5,-1,1,1,1,1,1,1,1]],[2,"HKG","HKG 125","Darryl Fok","","RHKYC",21.0,43.0,[3,-13,4,2,2,3,3,4,-9]],[3,"CHN","CHN 800","Zhouhang Li","","Chengdu Rainbow Sailing Club",23.0,61.0,[-9,5,3,6,3,2,2,2,[9,29.0,"DSQ",1,"(DSQ)"]]],[4,"HKG","HKG 105","Alexandra Lau","","ABC",35.0,63.0,[6,3,-13,3,5,-15,4,7,7]],[5,"HKG","HKG 923","Kar Lai Kelly LAM","","HKSF",39.0,71.0,[2,8,2,-11,7,7,-21,5,8]],[6,"HKG","HKG 97","Kyle Chan","","ABC",43.0,84.0,[1,2,9,-17,-24,16,5,6,4]],[7,"CHN","CHN 7247","Xuyangzi Sun","","Chengdu Rainbow Sailing Club",63.0,121.0,[7,12,5,[4,29.0,"DSQ",1,"(DSQ)"],[5,29.0,"UFD",1,"(UFD)"],5,6,8,20]],[8,"CHN","CHN 9129","Zibo Yan","","Chengdu Rainbow Sailing Club",64.0,98.0,[13,7,11,12,4,-17,14,-17,3]],[9,"HKG","HKG 333","Eugene Chan","","HHYC",64.0,106.0,[10,9,12,-26,6,8,13,-16,6]],[10,"CHN","CHN 889","Le Chen","","Chengdu Rainbow Sailing Club",67.0,118.0,[20,[2,29.0,"UFD",1,"(UFD)"],-22,7,8,6,12,9,5]],[11,"HKG","HKG 312","Jake Wang","","HHYC",70.0,114.0,[11,[2,29.0,"UFD",1,"(UFD)"],-15,13,9,14,11,10,2]],[12,"CHN","CHN 5721","Changqi Tao","","Schonst Sailing Club",71.0,113.0,[-18,10,7,5,13,11,10,-24,15]],[13,"HKG","HKG 525","Augustine Mitchell","","ABC",76.0,125.0,[4,6,6,-24,22,21,-25,3,14]],[14,"HKG","HKG 3105","Alessia Talpo","","Hebe Haven",80.0,127.0,[16,17,8,9,10,9,[7,29.0,"RET",1,"(RET)"],11,-18]],[15,"CHN","CHN 7047","YUEYUAN LIU","","CHENJINHAO RACE TEAM",88.0,135.0,[-22,4,10,19,15,-25,17,12,11]],[16,"CHN","CHN 866","Yi Hu","","Chengdu Rainbow Sailing Club",91.0,143.0,[[1,29.0,"DNF",1,"(DNF)"],14,19,10,14,4,8,-23,22]],[17,"HKG","HKG 913","Hei Kiu Sophie Ng","","HKSF",96.0,144.0,[15,[2,29.0,"UFD",1,"(UFD)"],14,15,11,10,-19,18,13]],[18,"HKG","HKG 234","Alexandre Petton","","RHKYC",105.0,163.0,[8,[2,29.0,"UFD",1,"(UFD)"],23,4,[5,29.0,"BFD",1,"(BFD)"],23,20,15,12]],[19,"HKG","HKG 910","Coen Woo","","HKSF",105.0,151.0,[14,11,17,14,18,18,-22,13,-24]],[20,"HKG","HKG 151","Anya Lim","","ABC",110.0,160.0,[12,[2,29.0,"UFD",1,"(UFD)"],16,20,19,19,7,-21,17]],[21,"HKG","HKG 520","Owen Ma","","Abc",118.0,165.0,[19,16,-25,16,20,13,15,-22,19]],[22,"HKG","HKG 339","Emelie Backe","","Hebe Haven Yacht Club",129.0,187.0,[25,[2,29.0,"RET",1,"(RET)"],[3,29.0,"RET",1,"(RET)"],23,17,26,9,19,10]],[23,"CHN","CHN 811","Jiayou Qiu","","Chengdu Rainbow Sailing Club",132.0,190.0,[26,[2,29.0,"UFD",1,"(UFD)"],[3,29.0,"DNF",1,"(DNF)"],8,12,12,24,27,23]],[24,"HKG","HKG 916","Tsing Fai Hui","","HKSF",133.0,186.0,[-24,[2,29.0,"UFD",1,"(UFD)"],20,18,16,20,23,20,16]],[25,"HKG","HKG 513","Hugh Yu","","Aberdeen Boat Club",143.0,201.0,[17,[2,29.0,"UFD",1,"(UFD)"],24,27,21,24,16,14,[9,29.0,"DSQ",1,"(DSQ)"]]],[26,"CHN","CHN 5766","Yiyi Wu","","Schonst Sailing Club",149.0,203.0,[23,[2,29.0,"UFD",1,"(UFD)"],21,21,23,22,18,-25,21]],[27,"HKG","HKG 519","Sheldon Ling","","Aberdeen Boat Club",155.0,208.0,[21,15,18,25,25,-27,-26,26,25]],[28,"HKG","HKG 135","Olive Pat","","ABC",196.0,254.0,[[1,29.0,"RET",1,"(RET)"],[2,29.0,"RET",1,"(RET)"],[3,29.0,"RET",0,"RET"],22,[5,29.0,"DNC",0,"DNC"],[6,29.0,"DNC",0,"DNC"],[7,29.0,"DNC",0,"DNC"],[8,29.0,"DNC",0,"DNC"],[9,29.0,"DNC",0,"DNC"]]]]},{"slug":"hkoda-open-and-national-championships-2025-optimist-green","name":"HKODA Open and National Championships 2025 — Optimist Green","division":"Green","fleet_size":36,"race_count":9,"score_count":324,"url":"https://theclubspot.com/regatta/TePywDasHk/results","rows":[[1,"HKG","HKG 31","Hoi Kiu Matthias Leung","","HHYC",14.0,28.0,[1,-4,-10,2,1,3,1,2,4]],[2,"HKG","HKG 7","Jacob Travers","","Hebe Haven",23.0,44.0,[-7,2,1,1,-14,2,3,7,7]],[3,"HKG","HKG 919","HAU YU SHEK","","HKSF",30.0,46.0,[2,5,4,5,-7,7,2,-9,5]],[4,"HKG","HKG 230","Arvhela Cabusay","","Sailability",32.0,60.0,[-15,3,-13,9,5,1,8,5,1]],[5,"HKG","HKG 928","HO YEUNG CHIU","","PCSC & HKSSA",36.0,64.0,[4,6,8,3,-17,8,-11,1,6]],[6,"HKG","HKG 4","Hay Son So","","HHYC",38.0,61.0,[5,-10,6,8,4,4,5,6,-13]],[7,"HKG","HKG 918","Chun Yuk Cheng","","HKSF",42.0,69.0,[8,1,5,4,8,-13,4,12,-14]],[8,"HKG","HKG 902","MING CHUN JAKE KWONG","","PCSC & HKSSA",51.0,75.0,[6,8,2,-13,9,-11,6,10,10]],[9,"HKG","HKG 914","Tsz Tung Hung","","HKSF",60.0,88.0,[9,11,-15,7,-13,9,7,8,9]],[10,"HKG","HKG 51","Kavi Vaid","","HHYC",65.0,117.0,[12,7,12,-15,10,[6,37.0,"DNF",1,"(DNF)"],12,4,8]],[11,"HKG","HKG 915","Frederick Lang","","PCSC & HKSSA",70.0,107.0,[-22,9,3,11,12,-15,9,14,12]],[12,"FRA","FRA 251","Evaristo Trevino","","HHYC",71.0,145.0,[3,14,9,6,3,22,14,[8,37.0,"DNS",1,"(DNS)"],[9,37.0,"DNS",1,"(DNS)"]]],[13,"HKG","HKG 912","HAOXUAN ZHANG","","PCSC & HKSSA",72.0,133.0,[[1,37.0,"DNF",1,"(DNF)"],-24,16,10,15,12,13,3,3]],[14,"HKG","HKG 237","Callum Finnie","","RHKYC",82.0,115.0,[13,15,-17,-16,2,5,15,16,16]],[15,"HKG","HKG 16","Gavin Tang","","Clearwater Bay Golf & Country Club",87.0,146.0,[14,12,7,12,16,[6,37.0,"DNF",1,"(DNF)"],-22,11,15]],[16,"HKG","HKG 917","Chiu Wing Tsang","","HKSF",89.0,129.0,[11,16,11,-22,6,10,-18,18,17]],[17,"HKG","HKG 288","Luke Prestoza","","Sailability",95.0,138.0,[19,-21,14,18,-22,17,10,15,2]],[18,"CHN","CHN 7","Hengyu Ji","","Schonst sailing club",104.0,144.0,[16,-19,-21,14,11,16,19,17,11]],[19,"CHN","CHN 4","Zhongyou Ni","","Schonst sailing club",112.0,155.0,[17,-22,20,17,18,6,-21,13,21]],[20,"HKG","HKG 242","Ayesha Delizo","","Sailability",122.0,166.0,[10,18,-23,-21,19,19,17,20,19]],[21,"HKG","HKG 84","Amber Brieger","","Sailability",140.0,202.0,[[1,37.0,"DNF",1,"(DNF)"],23,18,20,21,18,16,24,-25]],[22,"HKG","HKG 28","Nyzel Robin","","Sailability",141.0,215.0,[20,[2,37.0,"DNF",1,"(DNF)"],26,[4,37.0,"DNS",1,"(DNS)"],20,14,20,19,22]],[23,"HKG","HKG 15","Logan Tse","","Clearwater Bay Golf & Country Club",154.0,217.0,[[1,37.0,"DNF",1,"(DNF)"],20,25,23,-26,20,25,21,20]],[24,"HKG","HKG 225","Jared Fok","","RHKYC",172.0,246.0,[18,13,24,19,24,[6,37.0,"DNS",1,"(DNS)"],[7,37.0,"DNF",1,"(DNF)"],[8,37.0,"DNF",0,"DNF"],[9,37.0,"DNF",0,"DNF"]]],[25,"HKG","HKG 905","PIN YI LIU","","PCSC & HKSSA",174.0,248.0,[[1,37.0,"DNF",1,"(DNF)"],17,[3,37.0,"DNF",1,"(DNF)"],[4,37.0,"DNF",0,"DNF"],23,23,24,23,27]],[26,"HKG","HKG 14","Sze Lok Chin","","Clearwater Bay Marina",181.0,255.0,[[1,37.0,"DNF",1,"(DNF)"],26,19,24,27,[6,37.0,"DNF",1,"(DNF)"],[7,37.0,"DNF",0,"DNF"],25,23]],[27,"HKG","HKG 13","Nicholas Yeung","","Clearwater Bay Golf & Country Club",183.0,257.0,[[1,37.0,"DNF",1,"(DNF)"],[2,37.0,"DNF",1,"(DNF)"],[3,37.0,"DNF",0,"DNF"],25,[5,37.0,"DNF",0,"DNF"],21,23,22,18]],[28,"HKG","HKG 903","CHIN YAU HO","","PCSC&HKSSA",194.0,268.0,[[1,37.0,"DNF",1,"(DNF)"],28,27,27,25,24,[7,37.0,"DNF",1,"(DNF)"],[8,37.0,"DNF",0,"DNF"],26]],[29,"HKG","HKG 1165","Nathan Leullier","","Sailability",207.0,281.0,[21,25,22,28,[5,37.0,"DNS",1,"(DNS)"],[6,37.0,"DNS",1,"(DNS)"],[7,37.0,"DNS",0,"DNS"],[8,37.0,"DNS",0,"DNS"],[9,37.0,"DNS",0,"DNS"]]],[30,"HKG","HKG 11","Ian Wong","","Clear water bay",225.0,299.0,[[1,37.0,"DNF",1,"(DNF)"],27,[3,37.0,"DNF",1,"(DNF)"],26,[5,37.0,"DNF",0,"DNF"],[6,37.0,"DNF",0,"DNF"],[7,37.0,"DNF",0,"DNF"],[8,37.0,"DNF",0,"DNF"],24]],[31,"HKG","HKG 23","Luca Chan","","Sailability",259.0,333.0,[[1,37.0,"DNF",1,"(DNF)"],[2,37.0,"DNF",1,"(DNF)"],[3,37.0,"DNF",0,"DNF"],[4,37.0,"DNF",0,"DNF"],[5,37.0,"DNF",0,"DNF"],[6,37.0,"DNF",0,"DNF"],[7,37.0,"DNF",0,"DNF"],[8,37.0,"DNF",0,"DNF"],[9,37.0,"DNF",0,"DNF"]]],[32,"HKG","HKG 904","DOUXUAN ZHANG","","PCSC & HKSSA",259.0,333.0,[[1,37.0,"DNF",1,"(DNF)"],[2,37.0,"DNF",1,"(DNF)"],[3,37.0,"RET",0,"RET"],[4,37.0,"DNF",0,"DNF"],[5,37.0,"DNF",0,"DNF"],[6,37.0,"DNF",0,"DNF"],[7,37.0,"DNF",0,"DNF"],[8,37.0,"DNF",0,"DNF"],[9,37.0,"DNF",0,"DNF"]]],[33,"HKG","HKG 5","Lauren Tse","","Clearwater Bay Golf & Country Club",259.0,333.0,[[1,37.0,"DNF",1,"(DNF)"],[2,37.0,"DNF",1,"(DNF)"],[3,37.0,"RET",0,"RET"],[4,37.0,"RET",0,"RET"],[5,37.0,"DNF",0,"DNF"],[6,37.0,"DNS",0,"DNS"],[7,37.0,"DNS",0,"DNS"],[8,37.0,"DNS",0,"DNS"],[9,37.0,"DNS",0,"DNS"]]],[34,"HKG","HKG 2","Lara Lee","","Clearwater Bay Golf & Country Club",259.0,333.0,[[1,37.0,"DNF",1,"(DNF)"],[2,37.0,"DNF",1,"(DNF)"],[3,37.0,"RET",0,"RET"],[4,37.0,"RET",0,"RET"],[5,37.0,"DNF",0,"DNF"],[6,37.0,"DNS",0,"DNS"],[7,37.0,"DNS",0,"DNS"],[8,37.0,"DNS",0,"DNS"],[9,37.0,"DNS",0,"DNS"]]],[35,"HKG","HKG 12","Kasper Lee","","Clearwater Bay Golf & Country Club",259.0,333.0,[[1,37.0,"DNF",1,"(DNF)"],[2,37.0,"DNF",1,"(DNF)"],[3,37.0,"RET",0,"RET"],[4,37.0,"RET",0,"RET"],[5,37.0,"DNF",0,"DNF"],[6,37.0,"DNS",0,"DNS"],[7,37.0,"DNS",0,"DNS"],[8,37.0,"DNS",0,"DNS"],[9,37.0,"DNS",0,"DNS"]]],[36,"HKG","HKG 6","Austin Miao","","Hebe Haven Yacht Club",259.0,333.0,[[1,37.0,"DNS",1,"(DNS)"],[2,37.0,"DNS",1,"(DNS)"],[3,37.0,"DNS",0,"DNS"],[4,37.0,"DNS",0,"DNS"],[5,37.0,"DNS",0,"DNS"],[6,37.0,"DNS",0,"DNS"],[7,37.0,"DNS",0,"DNS"],[8,37.0,"DNS",0,"DNS"],[9,37.0,"DNS",0,"DNS"]]]]}]'::jsonb;
BEGIN
  INSERT INTO regatta_events (name, slug, start_date, end_date, venue, organizer, classes, counts_for_ranking, is_selection_trial)
  VALUES (
    'HKODA Open and National Championships 2025',
    'hkoda-open-and-national-championships-2025',
    '2025-10-17',
    '2025-10-19',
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
      v_reg->>'name', v_reg->>'slug', v_event_id, '2025-10-17', '2025-10-19',
      (v_reg->>'fleet_size')::int, v_reg->>'division', (v_reg->>'race_count')::int,
      'HKG', 'Optimist', false, 'Middle Island, Hong Kong',
      'Hong Kong Optimist Dinghy Association (HKODA)', v_reg->>'url',
      'HKODA Open and National Championships 2025 (Clubspot)', 'published'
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
        format('Imported from HKODA Open and National Championships 2025 (Clubspot TePywDasHk, SailNo: %s, Club: %s).', v_row->>2, v_row->>5),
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
