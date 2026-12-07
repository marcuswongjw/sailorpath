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
  v_payload jsonb := '[{"slug":"2024-musto-australian-optimist-championship-gold","name":"2024 Musto Australian Optimist Championship (Optimist Gold)","division":"Gold","fleet_size":50,"race_count":12,"score_count":600,"url":"https://sailingresults.net/sa/results/overall.aspx?ID=81738.1","rows":[[1,"AUS","AUS 1516","Murray Duthie","","SoPYC / FSC",19.0,32.0,[1,-6,1,1,2,6,1,2,-7,2,1,2]],[2,"AUS","AUS 1877","Augustas Buividas","","SYC / SSCBC",38.0,93.0,[3,1,2,2,-4,3,2,1,1,1,22,[12,51.0,"RET",1,"(51)RET"]]],[3,"AUS","AUS 1882","Zac Howell","","HHSC",47.0,86.0,[3,-7,1,4,1,1,2,3,20,-32,5,7]],[4,"AUS","AUS 1782","Goro Tomishima","","WSC",69.0,136.0,[5,5,4,5,-16,4,5,[8,51.0,"UFD",1,"(51)UFD"],23,3,14,1]],[5,"AUS","AUS 1858","Lottie Griffith","F","SYC / SSCBC",76.0,133.0,[4,2,3,1,5,5,-6,9,[9,51.0,"RET",1,"(51)RET"],7,11,[12,29.0,"SCP",0,"29SCP"]]],[6,"AUS","AUS 1906","Toby Phillips","","BSYC",77.0,115.0,[2,3,-6,3,2,1,4,27,14,9,12,-32]],[7,"AUS","AUS 1575","Walter Heeley","","WSC",79.0,133.0,[1,1,2,2,1,2,-3,16,22,26,6,[12,51.0,"RET",1,"(51)RET"]]],[8,"AUS","AUS 4750","Zofia Wells","F","GBC",82.0,118.0,[-15,14,7,13,6,3,3,-21,13,15,3,5]],[9,"AUS","AUS 1847","William Rogers","","MHYC",87.0,139.0,[6,4,4,6,-14,12,7,10,4,25,-38,9]],[10,"AUS","AUS 1715","Joshua Dale","","RQYS",89.0,132.0,[4,9,7,7,10,6,-13,13,18,-30,9,6]],[11,"AUS","AUS 1866","Angus Griffin","","MHYC",97.0,142.0,[16,13,5,16,-22,10,8,5,9,12,-23,3]],[12,"AUS","AUS 1851","Darcy Miles","","RPAYC",98.0,142.0,[8,2,3,8,12,-16,9,4,8,-28,18,26]],[13,"AUS","AUS 1600","Titouan Christodoulou-Le Gac","","MHYC / WSC",114.0,179.0,[12,12,9,5,7,2,-22,22,10,-43,27,8]],[14,"AUS","AUS 1870","Callum Simmons","","SSCBC / IHYC",119.0,221.0,[2,3,[3,51.0,"UFD",1,"(51)UFD"],3,13,[6,51.0,"RET",0,"51RET"],1,[8,51.0,"RET",1,"(51)RET"],2,6,8,30]],[15,"AUS","AUS 1570","Wil Sayers","","BSYC",127.0,189.0,[9,20,12,-21,11,8,12,11,3,37,4,-41]],[16,"AUS","AUS 1772","Raphael McLachlan","","RSYS / MHYC",130.0,174.0,[26,-27,6,9,5,15,20,7,-17,10,17,15]],[17,"AUS","AUS 1820","Harper Spacey","F","HHSC",139.0,188.0,[13,10,-17,17,7,8,14,-32,12,24,15,19]],[18,"AUS","AUS 1852","Ashlea Tan","F","SYC / SSCBC",141.0,199.0,[-22,4,15,9,14,14,[7,16.0,"SCP",0,"16SCP"],23,-36,5,21,20]],[19,"AUS","AUS 1905","Nicholas Cooper","","RFBYC",144.0,246.0,[14,11,[3,51.0,"UFD",1,"(51)UFD"],12,3,9,16,[8,51.0,"UFD",1,"(51)UFD"],24,18,16,21]],[20,"AUS","AUS 1920","Luca De Giosa","","HHSC",156.0,213.0,[-23,18,21,10,8,11,18,17,21,22,-34,10]],[21,"AUS","AUS 1921","Victoria Lin","F","HHSC",157.0,225.0,[14,-28,19,10,17,5,10,28,37,-40,13,4]],[22,"AUS","AUS 1918","Sebastian de Vos","","SBSC",157.0,227.0,[5,5,18,22,[5,51.0,"RET",1,"(51)RET"],[6,51.0,"RET",0,"51RET"],7,-19,5,14,19,11]],[23,"AUS","AUS 1599","George Pilkington","","RYCT WSC",158.0,235.0,[8,7,8,6,8,-32,4,-45,30,39,20,28]],[24,"AUS","AUS 1357","Patrick McLachlan","","RSYS / MHYC",164.0,228.0,[7,-19,16,7,18,11,19,6,-45,23,40,17]],[25,"AUS","AUS 1850","Maya Cantwell","F","SSCBC / RGYC",168.0,226.0,[22,11,22,12,-28,9,20,-30,6,13,29,24]],[26,"AUS","AUS 1740","Orlando Ligovich","","RPYC SOPYC",169.0,231.0,[9,15,8,-29,3,19,5,31,28,-33,33,18]],[27,"AUS","AUS 1766","Megan Bates","F","MHYC",173.0,237.0,[21,8,10,27,-28,17,11,33,25,8,-37,12]],[28,"AUS","AUS 1491","Seb Cheng","","WSC",179.0,251.0,[6,24,-27,4,18,16,9,20,-46,35,2,44]],[29,"AUS","AUS 1557","Seth Till","","FSC / SoPYC",180.0,257.0,[20,12,5,-32,16,18,10,8,27,-45,41,23]],[30,"AUS","AUS 1902","Monte Morse","","RQYS",186.0,255.0,[13,10,15,11,10,-27,24,37,16,-42,25,25]],[31,"AUS","AUS 1907","Acklin Stent","","SSCBC / MMYC",190.0,255.0,[16,15,11,-23,4,21,11,18,32,31,31,-42]],[32,"AUS","AUS 1720","Sijia Deng","F","HHSC",198.0,292.0,[37,[2,51.0,"DNF",1,"(51)DNF"],18,15,11,7,17,34,-43,19,24,16]],[33,"AUS","AUS 1728","Reid Martin","","PDSC",200.0,283.0,[24,9,13,14,19,-41,28,-41,26,27,7,34]],[34,"AUS","AUS 2807","Martin Hauet","","SRC NOUMEA",202.0,269.0,[30,26,29,8,21,7,-31,14,35,-36,10,22]],[35,"AUS","AUS 1001","Cameron Underwood","","RYCT",202.0,276.0,[19,14,14,24,-27,14,26,26,11,41,-47,13]],[36,"AUS","AUS 673","Leigh Harvie","","MYC / SSCBC",203.0,274.0,[10,24,14,13,-26,23,13,15,42,11,-45,38]],[37,"AUS","AUS 1832","Angus Baker Wood","","GRSC",219.0,288.0,[23,-29,26,20,17,15,29,12,34,17,26,-40]],[38,"AUS","AUS 1825","Ruby Pilkington","F","RYCT WSC",224.0,299.0,[20,6,10,26,-34,18,27,-42,29,21,35,31]],[39,"AUS","AUS 1779","Thibaut Hauet","","SRC NOUMEA",229.0,302.0,[18,16,9,14,20,20,-27,36,33,20,43,-46]],[40,"AUS","AUS 1879","Ruben Steel","","WYC/RPAYC",235.0,323.0,[17,23,21,17,6,13,-37,44,15,34,[11,51.0,"RET",1,"(51)RET"],45]],[41,"AUS","AUS 1666","Aaveer Patil-Chaudhari","","WSC",238.0,318.0,[18,34,24,21,-35,20,25,24,38,4,-46,29]],[42,"AUS","AUS 1773","Henry Walker","","RQYS",239.0,309.0,[15,21,16,-31,24,26,25,25,19,29,-39,39]],[43,"AUS","AUS 1685","Morgan Grieve","","RQYS",248.0,341.0,[10,8,-43,25,15,19,12,[8,51.0,"UFD",1,"(51)UFD"],41,48,32,37]],[44,"AUS","AUS 1522","Henry Zub","","BSYC",251.0,341.0,[[1,51.0,"DSQ",1,"(51)DSQ"],19,31,16,20,12,21,-39,39,38,28,27]],[45,"AUS","AUS 1873","Calin Went","","ASC",257.0,338.0,[-38,25,12,11,36,28,33,29,31,16,-44,35]],[46,"AUS","AUS 1860","Tate Cantwell","","SSCBC",272.0,353.0,[24,20,20,19,15,-34,17,38,44,-47,42,33]],[47,"AUS","AUS 1771","Seb Tucker","","WSC",275.0,359.0,[11,13,20,15,-33,4,8,[8,51.0,"RET",1,"(51)RET"],[9,51.0,"RET",0,"51RET"],[10,51.0,"RET",0,"51RET"],[11,51.0,"DNC",0,"51DNC"],[12,51.0,"DNC",0,"51DNC"]]],[48,"AUS","AUS 1620","Samuel Darbyshire","","RQYS",293.0,386.0,[25,21,-44,30,30,10,23,35,47,-49,36,36]],[49,"AUS","AUS 1203","Charlie Purt","","SoPYC / FSC",302.0,387.0,[35,-39,36,20,13,28,14,43,40,-46,30,43]],[50,"AUS","AUS 697","Nathaniel McCarthy","","SYC",323.0,425.0,[11,41,[3,51.0,"DNF",1,"(51)DNF"],18,23,29,15,40,[9,51.0,"RET",1,"(51)RET"],44,[11,51.0,"RET",0,"51RET"],[12,51.0,"RET",0,"51RET"]]]]},{"slug":"2024-musto-australian-optimist-championship-silver","name":"2024 Musto Australian Optimist Championship (Optimist Silver)","division":"Silver","fleet_size":50,"race_count":12,"score_count":550,"url":"https://sailingresults.net/sa/results/overall.aspx?ID=81738.1","rows":[[1,"AUS","AUS 1792","Cleo Paterson","","BSYC",169.0,234.0,[33,17,-37,30,9,37,36,3,2,-28,2]],[2,"AUS","AUS 1748","Jayden Wang","","WSC",171.0,248.0,[-45,18,28,19,37,30,16,8,9,-32,6]],[3,"AUS","AUS 1871","Harrison Woodforth","","RQYS",172.0,241.0,[17,26,-32,22,31,31,30,1,3,-37,11]],[4,"AUS","AUS 1914","William Harris","","WSC",174.0,229.0,[27,30,24,24,19,22,-33,5,-22,22,1]],[5,"AUS","AUS 1899","Sophia Homes","F","BSYC",190.0,262.0,[21,31,11,37,32,22,-39,18,13,4,-34]],[6,"AUS","AUS 1043","Rachael Benoy","F","SYC",195.0,273.0,[37,22,30,25,-48,26,19,4,-31,15,16]],[7,"AUS","AUS 1786","Astrid Nixey","","MHYC",199.0,270.0,[-34,33,30,33,25,21,26,10,12,8,-38]],[8,"AUS","AUS 1250","Sophie Prior","F","BSYC",199.0,265.0,[35,22,23,-39,25,13,38,11,19,-27,13]],[9,"AUS","AUS 1885","Jessica Higgins","","BSYC",203.0,289.0,[[1,51.0,"DSQ",1,"(51)DSQ"],17,17,33,46,23,15,16,11,24,-36]],[10,"AUS","AUS 1855","Abbey Lodge","","SBSC / RYCT",223.0,305.0,[29,16,13,34,31,-44,35,26,28,12,-37]],[11,"AUS","AUS 1896","Mila Gan","F","SYC",227.0,304.0,[12,27,31,40,-44,34,31,29,14,-34,8]],[12,"AUS","AUS 498","Kai Nakayama","","FSC",233.0,300.0,[39,30,32,-42,39,37,34,6,5,10,-26]],[13,"AUS","AUS 1594","Tucker McKeon","","MHYC",235.0,306.0,[29,37,29,-42,32,36,28,13,-29,3,28]],[14,"AUS","AUS 1490","Isla Ren Cohen","","WSC",236.0,310.0,[48,45,[3,51.0,"UFD",1,"(51)UFD"],34,9,45,24,7,-23,20,4]],[15,"AUS","AUS 1909","Addison Greenwood","F","SYC",238.0,330.0,[27,38,19,-41,34,24,35,[8,51.0,"BFD",1,"(51)BFD"],8,7,46]],[16,"AUS","AUS 1901","Marcus Retboell","","MHYC/WSC",239.0,340.0,[26,31,26,32,[5,51.0,"RET",1,"(51)RET"],25,[7,51.0,"DNE",0,"51DNE"],[8,51.0,"RET",1,"(51)RET"],20,18,9]],[17,"AUS","AUS 1012","Louis Coates","","MYC",240.0,337.0,[40,43,41,43,45,-46,21,2,4,1,[11,51.0,"SCP",1,"(51)SCP"]]],[18,"AUS","AUS 1523","Myles Phillips","","BSYC",241.0,301.0,[28,42,33,-43,29,38,41,-17,7,16,7]],[19,"AUS","AUS 1665","Frances Gibson","F","SSYC, SYC",242.0,327.0,[25,36,[3,51.0,"UFD",1,"(51)UFD"],29,27,27,49,28,15,5,-35]],[20,"AUS","AUS 1747","Thomas Maguire","","HHSC",248.0,326.0,[36,32,38,-47,12,31,38,20,-32,19,21]],[21,"AUS","AUS 1910","Evie McGuire","F","SYC",249.0,336.0,[32,-48,36,36,21,35,29,32,-40,2,25]],[22,"AUS","AUS 1559","Benjamin Phillips","","HHSC",249.0,324.0,[33,34,27,28,26,39,-48,25,-27,17,20]],[23,"AUS","AUS 1082","Connor Inglis","","AWYC",249.0,336.0,[31,28,25,26,29,-36,22,30,41,[10,51.0,"DNC",1,"(51)DNC"],17]],[24,"AUS","AUS 1421","Ethan Wilkinson","","MHYC",253.0,328.0,[44,39,34,31,[5,51.0,"RET",1,"(51)RET"],39,18,19,18,11,-24]],[25,"AUS","AUS 1639","Victoria Chernoff","F","SOPYC",258.0,347.0,[39,23,38,37,43,35,-45,-44,17,21,5]],[26,"AUS","AUS 501","Sebastian Buckley","","SOPYC",260.0,362.0,[28,42,37,[4,51.0,"DSQ",1,"(51)DSQ"],22,17,40,22,10,[10,51.0,"RET",1,"(51)RET"],42]],[27,"AUS","AUS 1916","Rory Miller","","RSYS / WSC",269.0,358.0,[19,33,-45,45,39,43,44,9,-44,14,23]],[28,"AUS","AUS 588","Isaac Archer","","SBSC",269.0,360.0,[7,-40,22,23,38,25,37,15,[9,51.0,"RET",1,"(51)RET"],[10,51.0,"RET",0,"51RET"],[11,51.0,"BFD",0,"51BFD"]]],[29,"AUS","AUS 1868","Lily Cantwell","","SSCBC / RGYC",274.0,354.0,[[1,51.0,"DSQ",1,"(51)DSQ"],47,42,18,35,48,42,21,6,-29,15]],[30,"AUS","AUS 1811","Sebastian Behrens","","RQYS BSS",276.0,359.0,[42,35,39,38,36,40,-48,33,1,-35,12]],[31,"AUS","AUS 1237","Henry McQuillen","","RYCT",277.0,374.0,[30,29,23,44,-47,33,43,[8,51.0,"RET",1,"(51)RET"],[9,51.0,"RET",0,"51RET"],9,14]],[32,"AUS","AUS 1826","Lucas Dickson","","SYC",279.0,357.0,[48,25,42,-49,38,32,30,27,-30,26,10]],[33,"AUS","AUS 1303","Miranda Korth","F","BSYC",282.0,361.0,[34,-49,49,28,40,38,23,23,21,25,-31]],[34,"AUS","AUS 1638","Toby Yuen","","WSC",289.0,375.0,[38,-44,28,35,23,29,42,38,25,-43,30]],[35,"AUS","AUS 1633","Scarlett White","F","HHSC",301.0,387.0,[41,38,40,40,-42,24,41,43,-45,30,3]],[36,"AUS","AUS 1750","Amelia Underwood","F","RYCT",309.0,398.0,[31,32,33,-46,43,30,36,36,26,41,-44]],[37,"AUS","AUS 1753","Marin Christodoulou-Le Gac","","MHYC / WSC",311.0,407.0,[[1,51.0,"DSQ",1,"(51)DSQ"],36,25,27,40,44,[7,51.0,"RET",0,"51RET"],-45,33,23,32]],[38,"AUS","AUS 704","Bear Whitelaw","","RSYS",315.0,404.0,[43,44,44,-47,24,42,47,14,39,-42,18]],[39,"AUS","AUS 1201","Charlotte Harris","F","WSC",325.0,407.0,[-46,46,40,38,42,41,46,12,-36,31,29]],[40,"AUS","AUS 1735","Alana Harrison","F","MHYC / NLSC",325.0,415.0,[32,43,35,41,30,-46,46,39,-43,38,22]],[41,"AUS","AUS 1911","Jack McGuire","","SYC",328.0,422.0,[44,-48,48,48,41,42,32,24,-46,6,43]],[42,"AUS","AUS 1386","Stirling Marshall","","AWYC /SYC",330.0,419.0,[40,40,-50,35,33,[6,51.0,"DNE",0,"51DNE"],32,34,-38,33,33]],[43,"AUS","AUS 1903","Alexander Eyles","","RFBYC",333.0,423.0,[36,-46,46,36,44,33,34,41,24,-44,39]],[44,"AUS","AUS 1504","Cordelia Davey","F","SBSC",346.0,445.0,[47,41,34,49,45,[6,51.0,"RET",1,"(51)RET"],45,35,37,13,-48]],[45,"AUS","AUS 1422","Max Higley","","BSYC",346.0,432.0,[45,-50,43,50,41,43,40,31,34,-36,19]],[46,"AUS","AUS 1695","Harriet Behrens","","RQYS BSS",353.0,442.0,[47,-49,45,44,37,40,44,-40,16,40,40]],[47,"AUS","AUS 1446","Adele Prior","","BSYC",368.0,462.0,[43,35,39,48,46,-49,39,42,35,-45,41]],[48,"AUS","AUS 1199","Sofia Ceban-Geysman","F","DBYC",369.0,458.0,[46,45,41,46,-47,45,43,37,-42,39,27]],[49,"AUS","AUS 1469","Teo Edwards","","SoPYC / FSC",401.0,503.0,[41,37,35,39,[5,51.0,"DNC",1,"(51)DNC"],[6,51.0,"DNC",0,"51DNC"],[7,51.0,"DNC",0,"51DNC"],[8,51.0,"DNC",1,"(51)DNC"],[9,51.0,"DNC",0,"51DNC"],[10,51.0,"DNC",0,"51DNC"],45]],[50,"AUS","AUS 1908","Lyla Greenwood","","SYC",428.0,527.0,[42,47,47,45,-48,47,47,[8,51.0,"RET",1,"(51)RET"],[9,51.0,"RET",0,"51RET"],[10,51.0,"DNC",0,"51DNC"],[11,51.0,"BFD",0,"51BFD"]]]]},{"slug":"2024-musto-australian-optimist-championship-intermediate","name":"2024 Musto Australian Optimist Championship (Optimist Intermediate)","division":"Intermediate","fleet_size":52,"race_count":9,"score_count":468,"url":"https://sailingresults.net/sa/results/overall.aspx?ID=81738.2","rows":[[1,"AUS","AUS 1853","Balthazar Roche","","WSC",15.0,88.0,[-20,1,1,3,[5,53.0,"RET",1,"(53)RET"],1,3,3,3]],[2,"AUS","AUS 1394","Sam Watters","","GAC",23.0,46.0,[1,2,8,6,1,-9,1,4,-14]],[3,"AUS","AUS 1435","Kirra Howell","F","HHSC",30.0,50.0,[4,-6,4,5,2,6,-14,5,4]],[4,"AUS","AUS 1743","Zachary Tait","","TASC",38.0,97.0,[2,9,-23,7,6,2,2,-36,10]],[5,"AUS","AUS 1892","Hamilton Zhao","","GRSC",38.0,71.0,[11,7,2,4,3,-14,9,-19,2]],[6,"AUS","AUS 1845","Hiro Jacobsen","","WSC",45.0,117.0,[13,12,10,1,[5,53.0,"RET",1,"(53)RET"],3,5,1,-19]],[7,"AUS","AUS 1878","Dmitrii Zolotnitsyn","","HHSC",49.0,87.0,[17,5,-18,-20,4,7,6,9,1]],[8,"AUS","AUS 1744","Tom Griffiths","","HHSC",49.0,91.0,[3,-14,9,12,7,4,8,6,-28]],[9,"AUS","AUS 1751","Harry Cooper","","RFBYC",51.0,98.0,[5,8,7,9,[5,32.0,"SCP",1,"(32)SCP"],5,-15,11,6]],[10,"AUS","AUS 1922","Romilly Brown","F","HHSC",57.0,94.0,[8,13,5,2,-19,15,7,-18,7]],[11,"AUS","AUS 946","Emma Tomkins","F","WSC",69.0,128.0,[10,-29,11,15,8,8,4,13,-30]],[12,"AUS","AUS 1450","Freddie Fletcher-Rees","","BSYC",78.0,123.0,[7,3,14,-21,17,10,12,[8,24.0,"SCP",1,"(24)SCP"],15]],[13,"AUS","AUS 1668","Emerald Jacobsen","F","WSC",84.0,160.0,[-32,16,13,8,9,-44,11,22,5]],[14,"AUS","AUS 3821","Dexter Swinsburg","","CYC",92.0,172.0,[14,4,24,-27,[5,53.0,"DNF",1,"(53)DNF"],11,10,2,27]],[15,"AUS","AUS 1532","Norah Bonjean","F","WSC",97.0,155.0,[12,19,3,10,12,-31,-27,25,16]],[16,"AUS","AUS 1003","Liam Dixon","","GRSC",97.0,140.0,[16,-22,-21,18,5,16,13,12,17]],[17,"AUS","AUS 433","Josephine Lott","F","MYC",108.0,192.0,[15,11,6,16,[5,53.0,"UFD",1,"(53)UFD"],18,21,21,-31]],[18,"AUS","AUS 1859","Fred Cantwell","","SSCBC",119.0,188.0,[6,21,25,24,13,-26,16,14,-43]],[19,"AUS","AUS 798","Kalle Gravare","","WSC",122.0,193.0,[-40,-31,17,13,29,13,22,16,12]],[20,"AUS","AUS 921","Finn Walker","","HYC",127.0,233.0,[9,10,16,14,15,22,[7,53.0,"RET",1,"(53)RET"],[8,53.0,"DNC",1,"(53)DNC"],41]],[21,"AUS","AUS 382","Tom Bonnett","","SSCBC",132.0,213.0,[19,15,12,-44,14,28,24,20,-37]],[22,"AUS","AUS 1592","Lincoln Davey","","SBSC",138.0,226.0,[23,20,29,[4,53.0,"DNF",1,"(53)DNF"],10,32,17,7,-35]],[23,"AUS","AUS 1919","Lucas de Vos","","SBSC",145.0,208.0,[27,17,20,-34,25,21,18,17,-29]],[24,"AUS","AUS 799","Logan Mitchell","","RFYBC",153.0,222.0,[-35,-34,28,26,22,25,29,10,13]],[25,"AUS","AUS 1445","Lauren Watters","F","GAC",165.0,239.0,[22,18,34,-39,-35,17,33,15,26]],[26,"AUS","AUS 1610","Henry McElroy","","BSYC",169.0,251.0,[26,-41,27,11,23,-41,36,35,11]],[27,"AUS","AUS 1831","Harrison Lucas-Martinez","","",174.0,244.0,[-42,24,[3,53.0,"DNE",0,"53DNE"],19,11,24,25,-28,18]],[28,"AUS","AUS 1749","Huxley Heritage","","ASC",182.0,266.0,[38,28,15,29,24,-42,-42,40,8]],[29,"AUS","AUS 1779","Victoria Cuthbert","F","BSYC",184.0,259.0,[21,33,31,17,27,-40,-35,33,22]],[30,"AUS","AUS 1555","Zahli Smith","F","BSYC",191.0,297.0,[30,[2,53.0,"DSQ",1,"(53)DSQ"],22,30,[5,53.0,"DNF",1,"(53)DNF"],27,38,24,20]],[31,"AUS","AUS 1670","Angus Johnston","","RYCT",197.0,291.0,[25,27,19,28,34,30,34,-41,[9,53.0,"UFD",1,"(53)UFD"]]],[32,"AUS","AUS 1569","Lila Donnellan","F","MYC",201.0,285.0,[29,32,35,23,20,39,-41,-43,23]],[33,"AUS","AUS 1872","Emilie Nolan","F","ASC",207.0,299.0,[36,23,-50,35,26,33,31,23,-42]],[34,"AUS","AUS 560","William Whitehead","","RFBYC",209.0,293.0,[28,30,-42,-42,32,29,28,26,36]],[35,"AUS","AUS 1404","Lavinia Liu","F","HHSC",211.0,289.0,[37,-40,30,33,18,37,32,-38,24]],[36,"AUS","AUS 1745","Orlando Watts","","RSYS",213.0,307.0,[43,35,-49,-45,37,23,20,34,21]],[37,"AUS","AUS 1204","Jenna Turich","F","BSYC",216.0,306.0,[31,-49,32,-41,36,36,19,29,33]],[38,"AUS","AUS 777","Edward Brown","","DBYC",218.0,324.0,[18,37,33,36,21,20,[7,53.0,"RET",1,"(53)RET"],[8,53.0,"DNC",1,"(53)DNC"],[9,53.0,"DNF",0,"53DNF"]]],[39,"AUS","AUS 583","Summer Newman","F","GAC",221.0,303.0,[34,39,-40,40,31,12,40,-42,25]],[40,"AUS","AUS 1471","Archie McQuillen","","RYCT",230.0,329.0,[24,26,-46,[4,53.0,"DNF",1,"(53)DNF"],33,46,30,27,44]],[41,"AUS","AUS 785","Samantha Archer","F","SBSC",231.0,324.0,[-45,25,26,31,28,-48,44,32,45]],[42,"AUS","AUS 1356","Vivienne Matthews","F","RSYS",234.0,328.0,[-48,-46,39,22,41,38,23,31,40]],[43,"AUS","AUS 1403","Jeremy Jorand","","CYC",237.0,322.0,[39,38,-45,32,-40,34,26,30,38]],[44,"AUS","AUS 1248","Cooper Kramer","","RSYS",250.0,341.0,[-46,-45,41,43,38,43,37,39,9]],[45,"AUS","AUS 1767","Alex Baxter","","RSYS",251.0,357.0,[33,42,36,25,[5,53.0,"UFD",1,"(53)UFD"],19,43,[8,53.0,"DNF",1,"(53)DNF"],[9,53.0,"UFD",0,"53UFD"]]],[46,"AUS","AUS 1607","Patrick Maguire","","HHSC",290.0,392.0,[-49,[2,53.0,"DNF",1,"(53)DNF"],43,48,42,35,39,44,39]],[47,"AUS","AUS 1854","Stephanie Johnson","F","BYSC",292.0,391.0,[-50,44,44,-49,45,45,45,37,32]],[48,"AUS","AUS 1572","Leonardo Henderson","","RSYS",295.0,401.0,[41,36,37,[4,53.0,"DSQ",1,"(53)DSQ"],30,[6,53.0,"RET",1,"(53)RET"],[7,53.0,"RET",0,"53RET"],45,[9,53.0,"DNF",0,"53DNF"]]],[49,"AUS","AUS 1286","Cameron Richards","","BSYC",309.0,415.0,[47,43,48,37,39,47,[7,53.0,"RET",1,"(53)RET"],[8,53.0,"DNC",1,"(53)DNC"],48]],[50,"AUS","AUS 1546","Isabel Yu","F","RSYS",310.0,414.0,[-51,48,38,38,43,50,[7,53.0,"RET",1,"(53)RET"],47,46]],[51,"AUS","AUS 1385","Jasper Fifield","","RSYS",313.0,416.0,[[1,53.0,"DNC",1,"(53)DNC"],-50,47,47,44,49,46,46,34]],[52,"AUS","AUS 1875","Abigail Cooper","F","HSC",334.0,440.0,[44,47,51,46,46,[6,53.0,"DNC",1,"(53)DNC"],[7,53.0,"DNC",1,"(53)DNC"],[8,53.0,"DNC",0,"53DNC"],47]]]},{"slug":"2024-musto-australian-optimist-championship-green","name":"2024 Musto Australian Optimist Championship (Optimist Green)","division":"Green","fleet_size":34,"race_count":17,"score_count":578,"url":"https://sailingresults.net/sa/results/overall.aspx?ID=81738.3","rows":[[1,"AUS","AUS 761","Ted Norris","","BSYC",28.0,55.0,[1,2,2,1,5,-8,2,5,-10,1,-9,1,2,3,1,1,1]],[2,"AUS","AUS 1428","Lachlan Whitton","","LBSC",41.0,75.0,[5,4,6,4,1,-12,1,-13,3,2,5,-9,1,1,2,3,3]],[3,"AUS","AUS 1249","Jake Whitton","","LBSC",55.0,115.0,[6,3,3,-32,2,5,4,-10,6,3,7,6,4,2,-18,2,2]],[4,"AUS","AUS 1562","Alexander Brown","","BSYC",61.0,91.0,[2,1,5,2,4,7,-8,-9,4,6,6,2,-13,6,5,6,5]],[5,"AUS","AUS 1442","Harley Paterson","","BSYC",99.0,157.0,[4,6,8,-27,-16,9,3,1,14,5,1,4,-15,15,10,13,6]],[6,"AUS","AUS 346","Ellia Jones","","LBSC",105.0,162.0,[-16,11,4,6,-20,-21,7,4,12,9,4,8,6,10,9,11,4]],[7,"AUS","AUS 1794","Oscar Gaylard","","LBSC",108.0,168.0,[9,7,1,-21,3,14,11,-22,7,13,13,7,5,4,3,-17,11]],[8,"AUS","AUS 1410","Lewis Taylor","","BSYC",119.0,175.0,[7,14,7,5,-17,3,10,-17,16,11,-22,5,8,11,4,5,13]],[9,"AUS","AUS 1210","Elise Edwards","","BSYC",125.0,182.0,[3,8,9,3,8,13,14,11,-20,-21,14,15,3,-16,8,7,9]],[10,"AUS","AUS 517","Alex Walker","","HYC",129.0,184.0,[-17,12,10,16,-18,10,12,7,1,10,2,3,9,14,16,-20,7]],[11,"AUS","AUS 1923","Oliver Morris","","GAC",136.0,206.0,[13,9,11,8,-30,11,-20,8,13,14,-20,12,12,5,6,4,10]],[12,"AUS","AUS 1083","James Crawford","","BSYC",154.0,230.0,[15,16,-30,-22,11,2,9,-24,5,20,3,14,16,9,12,10,12]],[13,"AUS","AUS 1789","Maxwell Boulton","","HYC",162.0,242.0,[12,5,13,10,25,1,15,-27,11,12,12,13,7,12,14,-27,-26]],[14,"AUS","AUS 1543","Tessa Bonjean","","WSC",162.0,227.0,[11,10,14,12,10,6,5,-19,15,19,10,11,-20,-26,19,12,8]],[15,"AUS","AUS 534","Spencer Swinsburg","","CYC",179.0,256.0,[18,18,15,9,13,19,6,2,8,-23,-27,-27,11,13,21,8,18]],[16,"AUS","AUS 1048","Emily Ward","","LBSC",182.0,268.0,[8,13,21,11,9,4,21,-29,9,4,21,10,-31,18,-26,14,19]],[17,"AUS","AUS 1925","Bay Roche","","WSC",183.0,270.0,[-26,15,16,7,19,15,-31,3,17,15,-30,17,14,7,7,16,15]],[18,"AUS","AUS 809","Zac Hubl","","BSYC",200.0,286.0,[10,17,12,14,6,-26,18,12,-31,-29,23,25,10,8,13,15,17]],[19,"AUS","AUS 1275","Aubrey Tan","","SYC / SSCBC",261.0,350.0,[14,25,-29,-29,22,16,13,14,2,7,18,20,28,-31,29,28,25]],[20,"AUS","AUS 50","Isla Hubl","","BSYC",261.0,352.5,[23,-30,19,[4,31.5,"",1,"(31.50)"],7,24,17,-30,18,8,19,24,17,23,17,25,20]],[21,"AUS","AUS 442","Layla Frears","","BSYC",264.0,348.0,[22,-28,22,19,-29,17,24,6,-27,17,25,19,18,19,11,22,23]],[22,"AUS","AUS 1912","Alexandra Young","","ASC",281.0,368.0,[19,19,20,20,21,18,22,-33,23,16,16,16,23,-27,-27,26,22]],[23,"AUS","AUS 1358","Riley Carasso","","RPAYC",289.0,371.0,[20,22,17,-28,24,25,16,18,-26,-28,8,26,24,25,24,19,21]],[24,"AUS","AUS 1507","Courtney Harrison","","NLSC",295.0,400.0,[[1,35.0,"DNS",1,"(35)DNS"],[2,35.0,"DNC",1,"(35)DNC"],[3,35.0,"DNC",1,"(35)DNC"],[4,35.0,"DNC",0,"35DNC"],12,20,23,25,21,18,15,22,19,28,25,18,14]],[25,"AUS","AUS 575","Ivy Furneaux Williams","F","IHYC",299.0,390.0,[28,21,18,13,23,23,19,20,-30,22,28,21,25,22,-32,-29,16]],[26,"AUS","AUS 1382","Harvey Gill","","BYSC",301.0,397.0,[21,23,23,17,-31,22,-34,16,19,26,11,18,21,30,-31,23,31]],[27,"AUS","AUS 912","Oliver Korn","","GRSC",304.0,397.0,[27,24,24,18,15,28,28,-32,24,24,24,23,-29,21,15,9,-32]],[28,"AUS","AUS 1376","Ollie Whitelaw","","RSYS",352.0,457.0,[25,20,25,15,27,30,30,15,25,25,29,29,22,[14,35.0,"DNC",1,"(35)DNC"],[15,35.0,"DNF",1,"(35)DNF"],[16,35.0,"DNC",1,"(35)DNC"],[17,35.0,"DNC",0,"35DNC"]]],[29,"AUS","AUS 1619","Cameron Sampson","","RPAYC",361.0,449.0,[24,-29,28,25,28,27,25,26,28,-30,17,28,27,-29,28,21,29]],[30,"AUS","AUS 885","Bobby Furneaux Williams","","IHYC",367.0,467.0,[32,27,26,26,14,-33,26,-34,-33,27,33,33,32,20,23,24,24]],[31,"AUS","AUS 1315","Annabelle Rankin","","BSYC",368.0,469.0,[29,26,27,24,-33,31,29,21,-34,-34,26,30,26,17,22,32,28]],[32,"AUS","AUS 1351","Lyla Richards","","BSYC",398.0,498.0,[30,31,31,23,-34,29,27,31,29,-32,-34,32,30,24,20,31,30]],[33,"AUS","AUS 1841","Annabel Nolan","","ASC",417.0,516.0,[-33,[2,32.5,"",0,"32.50"],-33,[4,32.5,"",0,"32.50"],26,32,32,28,22,31,31,31,-33,32,30,30,27]],[34,"AUS","AUS 397","Lucy Norris","","GAC",443.5,546.5,[31,[2,32.5,"",0,"32.50"],32,30,32,-34,33,23,32,33,32,-34,34,33,[15,35.0,"DNC",1,"(35)DNC"],33,33]]]}]'::jsonb;
BEGIN
  INSERT INTO regatta_events (name, slug, start_date, end_date, venue, organizer, classes, counts_for_ranking, is_selection_trial)
  VALUES (
    '2024 Musto Australian Optimist Championship',
    '2024-musto-australian-optimist-championship',
    '2024-01-10',
    '2024-01-17',
    'Brighton and Seacliff Yacht Club, Adelaide, SA, Australia',
    'Brighton and Seacliff Yacht Club / AIODA',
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
      v_reg->>'name', v_reg->>'slug', v_event_id, '2024-01-10', '2024-01-17',
      (v_reg->>'fleet_size')::int, v_reg->>'division', (v_reg->>'race_count')::int,
      'AUS', 'Optimist', false, 'Brighton and Seacliff Yacht Club, Adelaide, SA, Australia',
      'Brighton and Seacliff Yacht Club / AIODA', v_reg->>'url',
      '2024 Musto Australian Optimist Dinghy Championship (sailingresults.net)', 'published'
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
          v_row->>1, NULLIF(v_row->>4, ''), v_row->>2, v_row->>5
        )
        RETURNING id INTO v_sailor_id;
      END IF;

      INSERT INTO regatta_results (
        sailor_id, regatta_id, entry_sail_number, rank, nett_score, total_score,
        gender, nationality, official_url, evidence_notes, verification_status, verified_at
      )
      VALUES (
        v_sailor_id, v_regatta_id, v_row->>2, (v_row->>0)::int, (v_row->>6)::real, (v_row->>7)::real,
        NULLIF(v_row->>4, ''), v_row->>1, v_reg->>'url',
        format('Imported from 2024 Musto Australian Optimist Championship (sailingresults.net, SailNo: %s, Club: %s).', v_row->>2, v_row->>5),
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
    WHERE abs(calc_tot - total_score) > 0.05 OR abs(calc_nett - nett_score) > 1.05;
    IF v_bad_rows > 0 THEN
      RAISE EXCEPTION 'Reconciliation failed for % rows in %', v_bad_rows, v_reg->>'slug';
    END IF;
  END LOOP;
END $$;
COMMIT;
