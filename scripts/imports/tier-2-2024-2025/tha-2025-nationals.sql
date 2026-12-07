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
  v_payload jsonb := '[{"slug":"thailand-national-championships-2025-optimist-gold","name":"Thailand National Championships 2025 — Optimist Gold","division":"Gold","fleet_size":63,"race_count":12,"score_count":756,"url":"https://www.racingrulesofsailing.org/documents/137724","rows":[[1,"THA","THA 1253","PAILIN JAROENPON","F","YRAT",27.0,105.0,[5,2,2,2,-14,1,7,2,[9,64.0,"BFD",1,"(BFD,64)"],1,1,4]],[2,"THA","THA 1493","SORAWIT NAKSUK","M","YRAT",32.0,83.0,[1,5,2,1,2,4,3,-13,3,2,9,-38]],[3,"THA","THA 1295","PANUDAT POLPOOL","M","YRAT",44.0,78.0,[2,1,3,4,14,5,8,4,1,-18,2,-16]],[4,"THA","THA 1963","RACHATA SADTRAKULWATTANA","M","YRAT",46.0,73.0,[3,4,1,5,1,2,-16,9,-11,3,7,11]],[5,"THA","THA 1945","ADISON EIN","M","YRAT",55.0,78.0,[4,6,6,8,2,6,-12,-11,9,8,4,2]],[6,"THA","THA 1223","PARIYAPORN CHANTARAWONG","F","YRAT",58.0,105.0,[2,1,5,5,5,-20,1,8,4,7,-27,20]],[7,"THA","THA 1987","SUTHINAN NAKPASOM","M","YRAT",60.0,159.0,[4,3,[3,63.0,"UFD",1,"(UFD,63)"],3,3,-36,2,16,8,4,10,7]],[8,"THA","THA 1774","NATTAPON CHAILOB","M","YRAT",61.0,95.0,[6,2,1,4,3,8,-14,10,-20,12,3,12]],[9,"THA","THA 1289","KARIT PHRAMMANEE","M","YRAT",73.0,111.0,[-16,4,4,1,4,7,13,6,5,16,-22,13]],[10,"MAS","MAS 31","MUHAMMAD HILFI NAFAEL BIN HASRIZAN","M","MSA/KSA",100.0,157.0,[5,13,-24,19,8,12,4,-33,7,11,13,8]],[11,"THA","THA 1985","JIRATHIP MUTIPHAN","M","YRAT",104.0,166.0,[13,10,14,7,13,10,10,7,15,5,-18,-44]],[12,"MAS","MAS 89","MUHAMMAD BIN SYAHRIZAN","M","MSA/MSN",112.0,188.0,[3,-22,15,9,11,22,15,-54,16,15,5,1]],[13,"THA","THA 1772","SURAPHA MUANGNGAM","F","YRAT",116.0,183.0,[1,5,3,3,6,18,29,23,-32,10,-35,18]],[14,"THA","THA 1888","PUNTHITA WEROTJANAKUL","F","UWC",128.0,228.0,[22,3,28,13,7,9,5,-59,14,6,21,-41]],[15,"MAS","MAS 28","MUAZ MUJAHID BIN KHAMARUL AZWAN","M","MSA/MSN",128.0,203.0,[14,12,14,8,4,14,22,-47,19,-28,16,5]],[16,"THA","THA 395","NATTHAPONG NEELASAVEE","M","YRAT",142.0,251.0,[9,6,12,10,1,17,19,[8,64.0,"DSQ",1,"(DSQ,64)"],-45,29,20,19]],[17,"MYA","MYA 117","AUNG SITT MAUNG","M","MYF",143.0,238.0,[6,7,[3,63.0,"UFD",1,"(UFD,63)"],2,15,3,9,22,27,-32,28,24]],[18,"MAS","MAS 20","SARA AMANDA BINTI MOHD NOOR AZMAN","F","MSA/KSA",153.0,224.0,[7,7,15,12,22,-34,23,-37,10,24,19,14]],[19,"THA","THA 2865","ITTHICHAI TIATHONGCHAI","M","YRAT",155.0,224.0,[10,11,-31,21,9,31,24,20,-38,9,11,9]],[20,"THA","THA 1887","CHANYACHART ITTIVORAKUL","M","ACDC.SC",159.0,223.0,[7,16,8,6,15,15,-31,18,-33,22,25,27]],[21,"MAS","MAS 25","NUR AINA BINTI NORHAZRAM","F","MSA/MSN",160.0,232.0,[24,18,9,16,10,26,-34,24,12,-38,15,6]],[22,"THA","THA 1643","PAKORNKIAT CHAIYA-O-CHA","M","YRAT",167.0,270.0,[12,12,7,28,12,24,20,3,-48,23,26,-55]],[23,"MAS","MAS 1850","KHAIRULILZANI MOHD AFENDY","M","KSA",167.0,277.0,[11,8,[3,63.0,"UFD",1,"(UFD,63)"],9,7,37,43,17,-47,14,6,15]],[24,"THA","THA 88","PATARAKORN POONPAT","M","ACDC.SC",171.0,271.0,[16,8,23,7,5,-51,17,14,35,-49,36,10]],[25,"HKG","HKG 163","CHANTAL HENRIKSSON","F","HHYC",172.0,261.0,[18,23,7,12,-31,11,26,1,-58,21,31,22]],[26,"MAS","MAS 267","LYDIA HANNAH JASMIN BINTI LUKMAN","F","MSNPS",176.0,251.0,[21,15,13,20,22,21,-45,12,26,-30,23,3]],[27,"MAS","MAS 29","MUHAMMAD ZAHIR NAIMAN BIN ISMAIL","M","MSA/MSN",194.0,281.0,[8,19,17,18,25,38,11,-43,24,-44,17,17]],[28,"TPE","TPE 316","JUDY WANG","F","RVYC",196.0,259.0,[-31,26,16,18,26,16,-32,5,21,13,24,31]],[29,"HKG","HKG 165","CHEUK HYMN DECIMUS CHAN","M","HHYC",199.0,320.0,[9,9,11,16,9,-57,27,21,[9,64.0,"BFD",1,"(BFD,64)"],17,52,28]],[30,"MAS","MAS 32","DANYAL MARCZQUI RAHMAT BIN HARON MUZAFFAR","M","MSA/MSN",200.0,288.0,[11,21,32,15,16,29,6,-45,-43,33,14,23]],[31,"HKG","HKG 162","KIAN ANDERSON","M","HHYC",226.0,296.0,[17,15,21,28,18,27,21,-41,23,27,-29,29]],[32,"THA","THA 722","SUCHANYA KAMINTHONG","F","NAC3SC",227.0,333.0,[29,10,4,20,13,25,28,19,34,45,-47,-59]],[33,"THA","THA 1932","THEERAKAN KLAYSOMBOON","F","ACDC.SC",233.0,316.0,[20,24,-39,17,21,23,18,26,13,39,-44,32]],[34,"CHN","CHN 7709","JIN YUEYAN","F","SLSC",247.0,367.0,[34,33,[3,63.0,"UFD",1,"(UFD,63)"],6,34,49,-57,32,2,19,8,30]],[35,"HKG","HKG 259","SCARLETTTAO","F","RHKYC",258.0,352.0,[34,32,9,29,20,-45,41,31,6,20,-49,36]],[36,"MYA","MYA 113","SITT MAY CHIT PO","F","MYF",271.0,382.0,[8,14,22,26,35,19,44,36,30,-55,37,-56]],[37,"THA","THA 1464","Levy Wiedmann Apichai","M","RVYC",277.0,396.0,[25,28,16,25,11,48,25,25,37,-57,-62,37]],[38,"MAS","MAS 901","MUHAMMAD IZZ IZDIHAR BIN MOHD HUSNEY","M","KSA",279.0,392.0,[33,31,11,17,20,-58,50,29,-55,37,30,21]],[39,"MYA","MYA 342","NAING LINN AUNG","M","MYF",280.0,395.0,[15,25,20,34,24,13,-54,30,25,46,-61,48]],[40,"MYA","MYA 346","AUNG KAUNG MYAT","M","MYF",282.0,381.0,[14,29,20,27,27,-50,33,40,17,36,39,-49]],[41,"MAS","MAS 281","AQIL HAFIZ BIN MOHD KHAIRUL ZAWAWI","M","MSNPS",286.0,382.0,[28,17,10,32,32,30,35,39,29,-53,-43,34]],[42,"THA","THA 1487","CHANANCHAI TIATHONGCHAI","M","ACDC.SC",290.0,411.0,[10,11,5,33,6,40,36,49,46,54,-60,-61]],[43,"MAS","MAS 246","NUFAEL HAKIMI BIN IZHAR","M","TSA",296.0,411.0,[19,14,13,13,29,32,-51,51,[9,64.0,"BFD",1,"(BFD,64)"],47,38,40]],[44,"THA","THA 1549","ANANTACHAI TIATHONGCHAI","M","ACDC.SC",303.0,411.0,[21,39,25,23,19,35,47,-52,18,-56,34,42]],[45,"THA","THA 1905","NATTHANAN CHAIYA-O-CHA","F","YRAT",308.0,428.0,[31,30,12,10,8,28,42,34,-59,-61,55,58]],[46,"THA","THA 1881","DHAMMAPORN ARUNO","F","ACDC.SC",310.0,424.0,[19,16,8,37,10,47,-56,28,51,41,-58,53]],[47,"HKG","HKG 97","HON MUK SEN","M","SLSC",320.0,444.0,[18,20,24,23,27,-61,30,35,40,60,-63,43]],[48,"THA","THA 1925","NIRADA SASIWATTANAPORN","F","YRAT",322.0,436.0,[24,18,29,30,19,44,48,38,-52,31,41,-62]],[49,"THA","THA 1484","THANAPHA PHONGKAMNERD","F","YRAT",324.0,431.0,[15,24,27,25,29,43,-52,-55,41,25,45,50]],[50,"THA","THA 2888","ANDRIES KOSUGE","M","UWC",324.0,437.0,[17,23,19,35,41,-63,49,-50,28,34,32,46]],[51,"MAS","MAS 282","MUHAMMAD ANAS ARYAN BIN MOHD NOOR RIDZUAN","M","MSNPS",325.0,439.0,[29,9,19,37,42,-55,-59,48,39,26,51,25]],[52,"MYA","MYA 315","SHIN MAY KHA KYAW","F","MYF",329.0,447.0,[12,27,33,34,34,33,46,-56,44,-62,33,33]],[53,"THA","THA 1759","TATIGUN HOMCHONG","M","YRAT",331.0,445.0,[35,34,28,11,17,-60,37,42,42,40,-54,45]],[54,"CHN","THA 1582","CHUHAN ZHANG","F","ACDC.SC",331.0,453.0,[36,22,30,14,32,46,39,-62,22,48,42,-60]],[55,"MYA","MYA 114","KAUNG KHANT KHANT THU","M","MYF",346.0,466.0,[23,20,22,24,17,42,55,-57,36,50,57,-63]],[56,"THA","THA 1565","THIRAWAT HANKHAM","M","YRAT",349.0,469.0,[13,32,6,19,23,-62,-58,44,49,58,48,57]],[57,"MAS","MAS 245","IMANINA RAISYA BINTI IZHAR","F","TSA",351.0,475.0,[39,40,17,14,41,54,-60,60,[9,64.0,"BFD",1,"(BFD,64)"],35,12,39]],[58,"MAS","MAS 268","NUR AMNI IRDINA BINTI NORHISAM","F","MSNPS",352.0,472.0,[45,36,18,15,30,-59,38,-61,53,51,40,26]],[59,"THA","THA 1901","WICHAYAPORN SAKSRIKLOM","F","YRAT",352.0,466.0,[20,25,18,31,24,41,-61,-53,50,42,50,51]],[60,"THA","THA 1555","THYRACHA HOMCHONG","F","YRAT",354.0,461.0,[38,21,25,32,16,-53,40,46,31,52,53,-54]],[61,"MAS","MAS 943","MIA AZRANIA BINTI MOHD ARZALD","F","KSA",357.0,470.0,[41,36,34,11,25,52,53,27,-57,43,-56,35]],[62,"THA","THA 1696","SURATSAYAPRON KAEWRAKUM","F","ACDC.SC",388.0,510.0,[36,28,10,31,37,39,-63,58,56,-59,46,47]],[63,"THA","THA 199","NATIDEJ TERMWATTANAPAKDEE","M","YRAT",396.0,522.0,[48,17,31,36,28,56,-62,15,54,[10,64.0,"DNF",1,"(DNF,64)"],59,52]]]},{"slug":"thailand-national-championships-2025-optimist-silver","name":"Thailand National Championships 2025 — Optimist Silver","division":"Silver","fleet_size":62,"race_count":12,"score_count":744,"url":"https://www.racingrulesofsailing.org/documents/137724","rows":[[1,"MYA","MYA 112","THUN PYAE ZAN","M","MYF",110.0,188.0,[22,30,26,-39,-39,3,3,2,11,1,5,7]],[2,"MYA","MYA 278","EAINT CHUE ZAY YAR","F","MYF",132.0,205.0,[26,-37,35,-36,21,5,1,19,1,10,13,1]],[3,"MYA","MYA 3","KHANT ZIN THAW","M","MYF",142.0,228.0,[27,33,-40,40,-46,6,13,5,4,8,2,4]],[4,"THA","THA 198","THAWAREE RAKSAPAN","F","YRAT",156.0,242.0,[-43,-43,30,30,12,11,2,22,8,9,15,17]],[5,"THA","THA 1788","ASHIRA PHANGRAK","M","ACDC.SC",156.0,239.0,[-44,-39,36,33,33,13,8,6,12,5,4,6]],[6,"THA","THA 7111","NATTAYUT JANGKITTIYARAT","M","ACDC.SC",160.0,244.0,[32,35,26,22,-38,1,5,-46,6,6,14,13]],[7,"THA","THA 5555","ROBERT NAZAROV","M","RVYC",161.0,254.0,[-50,40,39,-43,23,4,9,3,13,11,7,12]],[8,"MYA","MYA 383","GON YEE ZAW","F","MYF",178.0,261.0,[35,-47,29,26,-36,17,20,17,3,7,21,3]],[9,"HKG","HKG 171","MARKUS DOH VINNA","M","HHYC",189.0,280.0,[25,29,-45,-46,28,12,12,10,18,18,26,11]],[10,"MAS","MAS 911","KHAIRULIMAN MOHD AFENDY","M","KSA",193.0,289.0,[28,-49,23,44,-47,35,10,4,2,15,23,9]],[11,"MAS","MAS 227","MUHAMMAD AMSHA DANISH BIN RUZAKI","M","TSA",202.0,328.0,[40,48,40,21,45,2,[7,63.0,"BFD",1,"(BFD,63)"],1,[9,63.0,"BFD",1,"(BFD,63)"],2,1,2]],[12,"MAS","MAS 232","NUR DAMIA BINTI KHAIRUL QAHHAR","F","MSN PERAK",206.0,301.0,[40,-45,36,-50,40,9,16,14,21,22,3,5]],[13,"THA","THA 1593","PEERAPAT YAPONHA","M","ACDC.SC",209.0,299.0,[23,41,-43,42,-47,10,25,11,14,24,9,10]],[14,"THA","THA 1775","ARANYA KLANGMUEANG","F","YRAT",215.0,316.0,[-38,38,38,38,18,7,[7,63.0,"BFD",1,"(BFD,63)"],33,16,3,6,18]],[15,"THA","THA 1695","PORNYAMOL SAWAENGKHUN","F","YRAT",229.0,314.0,[-41,38,27,40,-44,8,4,20,37,12,19,24]],[16,"THA","THA 1953","ANUSARA POLCHAI","F","YRAT",240.0,343.0,[33,31,37,29,35,15,[7,63.0,"BFD",1,"(BFD,63)"],18,7,14,-40,21]],[17,"CHN","CHN 0769","CHEN YOUCHENG","M","SLSC",247.0,354.0,[-44,27,38,39,39,29,[7,63.0,"BFD",1,"(BFD,63)"],23,5,21,12,14]],[18,"THA","THA 7211","NAIMAKRON JANGKITTIYARAT","M","ACDC.SC",260.0,366.0,[-56,35,48,49,-50,38,19,25,15,4,8,19]],[19,"THA","THA 1936","AMARIN JUNTAJON","M","YRAT",264.0,354.0,[37,-44,41,22,-46,40,11,28,24,13,32,16]],[20,"THA","THA 1859","CHITIPAT SAINUMKHEAW","M","RTFYC",278.0,391.0,[42,-50,44,44,38,21,[7,63.0,"BFD",1,"(BFD,63)"],9,19,26,20,15]],[21,"MAS","MAS 912","SOFIYYAH BINTI HUSSEIN","F","KSA",284.0,376.0,[-46,45,37,-46,36,26,23,8,29,31,27,22]],[22,"THA","THA 1981","BARAMEE SONNUAL","M","ACDC.SC",291.0,390.0,[26,44,-50,38,37,-49,18,45,9,41,10,23]],[23,"THA","THA 1246","KAOCHANOK CHATAWATTANASOPAKUN","F","ACDC.SC",295.0,386.0,[37,26,-46,-45,45,24,14,13,36,36,38,26]],[24,"THA","THA 1457","NAPICHAYA RATTANADECHAKORN","F","YRAT",310.0,399.0,[-45,41,43,42,30,16,7,31,-44,37,31,32]],[25,"THA","THA 1396","ARUNEE RAKSAPAN","F","ACDC.SC",314.0,410.0,[-46,43,32,41,-50,41,17,12,32,32,33,31]],[26,"THA","THA 1446","ROONG CHANTARAWINIJ","F","RVYC",315.0,429.0,[47,-51,42,49,43,18,[7,63.0,"BFD",1,"(BFD,63)"],30,23,30,25,8]],[27,"THA","THA 987","PANUWAT SRIROY","M","YRAT",315.0,429.0,[27,-51,47,45,48,23,[7,63.0,"DNF",1,"(DNF,63)"],27,17,17,36,28]],[28,"THA","THA 1553","MINA OISHI SIAMCHAI","F","RVYC",316.0,432.0,[42,34,33,43,-53,20,[7,63.0,"BFD",1,"(BFD,63)"],7,26,40,37,34]],[29,"CHN","CHN 2322","ZHAI JINGQI","F","SLSC",316.0,425.0,[-57,42,35,24,-52,42,21,34,25,29,39,25]],[30,"THA","THA 1562","NETCHANOK CHATAWATTANASOPAKUN","F","ACDC.SC",319.0,421.0,[-48,-54,46,48,33,25,6,21,33,35,34,38]],[31,"THA","THA 436","SARUTIYA RATTANADECHAKORN","F","YRAT",323.0,430.0,[-55,46,49,-52,31,30,24,38,10,25,41,29]],[32,"IND","IND 1671","JAGRAV KUMAR","M","NSSBI",328.0,424.0,[30,37,-49,-47,44,22,29,32,22,34,45,33]],[33,"THA","THA 1589","SUWAPHAK PLUMJIT","F","ACDC.SC",335.0,437.0,[-51,42,41,-51,43,36,22,41,39,16,18,37]],[34,"MAS","MAS 9022","MUHAMMAD ISKANDAR ZULQARNAIN BIN DANIEL TAY A","M","KSA",338.0,434.0,[39,-47,34,47,-49,39,28,44,28,28,24,27]],[35,"THA","THA 932","HIRUNSIRA MUNKHONGPORNPAIBOON","M","RTFYC",347.0,462.0,[47,-52,44,35,51,32,[7,63.0,"BFD",1,"(BFD,63)"],43,20,20,35,20]],[36,"THA","THA 1255","PATTHARAKORN PHADUNGYOTEE","M","ACDC.SC",367.0,471.0,[49,-53,-51,41,40,44,32,35,30,27,30,39]],[37,"THA","THA 11","Punyisa Kaewlek","F","NAC3SC",371.0,474.0,[-54,-49,47,48,49,27,27,42,31,46,11,43]],[38,"THA","THA 8","Y Duangduean Wichai","F","NAC3SC",374.0,481.0,[32,48,-53,-54,53,28,26,36,38,19,46,48]],[39,"IND","IND 1678","RANVEER SINGH RAJPUT","M","NSSBI",384.0,505.0,[-58,58,48,54,42,46,[7,63.0,"BFD",1,"(BFD,63)"],24,27,33,22,30]],[40,"THA","THA 45","NAPHITCHAYA TREERATANAKUN","F","RTFYC",386.0,497.0,[49,50,-55,53,-56,33,30,26,34,47,28,36]],[41,"THA","THA 15","Kulpichet Panchang","M","NAC3SC",390.0,497.0,[-53,-54,52,50,52,45,15,29,40,44,16,47]],[42,"CHN","CHN 7040","WANG XINGXUN","F","SLSC",397.0,523.0,[43,19,[3,63.0,"UFD",1,"(UFD,63)"],27,26,14,[7,63.0,"BFD",1,"(BFD,63)"],16,[9,63.0,"DNF",0,"DNF,63"],[10,63.0,"DNF",0,"DNF,63"],[11,63.0,"DNF",0,"DNF,63"],[12,63.0,"DNF",0,"DNF,63"]]],[43,"THA","THA 599","PIMPISA DEVAHASTIN NA AYUDHAYA","F","ACDC.SC",400.0,518.0,[-55,55,50,53,54,19,[7,63.0,"BFD",1,"(BFD,63)"],15,42,23,44,45]],[44,"THA","THA 9","Nopadol Tohpho","M","NAC3SC",410.0,524.0,[52,56,52,-57,-57,37,33,39,41,39,17,44]],[45,"THA","THA 1434","NATTHAPHATR POOLKLANG","M","ACDC.SC",414.0,524.0,[51,-55,45,51,-55,31,31,40,45,42,43,35]],[46,"MAS","MAS 9024","NUR IMAN SOFIA BINTI MOHD SHAZWAN","F","KSA",457.0,572.0,[50,46,42,-52,48,43,[7,63.0,"BFD",1,"(BFD,63)"],48,47,43,48,42]],[47,"THA","THA 1879","TASANATHAM SUTHAMGOSAL","M","ACDC.SC",464.0,584.0,[54,[2,64.0,"DNF",1,"(DNF,64)"],51,-56,51,34,34,51,46,50,42,51]],[48,"THA","THA 318","Kusalin Rordboonruang","M","NAC3SC",486.0,607.0,[56,52,-58,56,54,53,[7,63.0,"BFD",1,"(BFD,63)"],50,43,52,29,41]],[49,"THA","THA 544","SANTHAT SUTHAMGOSAL","M","ACDC.SC",490.0,616.0,[52,[2,63.0,"DNF",1,"(DNF,63)"],54,57,57,47,[7,63.0,"BFD",1,"(BFD,63)"],[8,63.0,"DNF",0,"DNF,63"],35,38,47,40]],[50,"THA","THA 181","KASSAWEE HOMCHONG","M","YRAT",490.0,610.0,[-57,[2,63.0,"DNF",1,"(DNF,63)"],56,55,55,48,35,47,51,48,49,46]],[51,"THA","THA 17","Natthakit Jongrak","M","NAC3SC",491.0,602.0,[53,53,53,-55,-56,52,38,49,48,45,51,49]],[52,"THA","THA 1599","THITAREE NAKPASOM","F","ACDC.SC",500.0,627.0,[58,[2,63.0,"DNF",1,"(DNF,63)"],[3,64.0,"DNF",1,"(DNF,64)"],58,59,50,36,37,49,51,50,52]],[53,"THA","THA 13","Chayakorn Watnakhon","M","NAC3SC",513.0,631.0,[-59,57,57,-59,58,51,37,52,50,49,52,50]],[54,"HKG","HKG 260","Xinran Liu","F","RHKYC",547.0,673.0,[30,13,[3,63.0,"UFD",1,"(UFD,63)"],[4,63.0,"DNF",1,"(DNF,63)"],[5,63.0,"DNF",0,"DNF,63"],[6,63.0,"DNF",0,"DNF,63"],[7,63.0,"DNF",0,"DNF,63"],[8,63.0,"DNF",0,"DNF,63"],[9,63.0,"DNF",0,"DNF,63"],[10,63.0,"DNF",0,"DNF,63"],[11,63.0,"DNF",0,"DNF,63"],[12,63.0,"DNF",0,"DNF,63"]]],[55,"THA","THA 1899","CHEERAWIT SAIYALUXANA","M","ACDC.SC",588.0,714.0,[[1,63.0,"DNF",1,"(DNF,63)"],[2,63.0,"DNF",1,"(DNF,63)"],21,[4,63.0,"DNF",0,"DNF,63"],[5,63.0,"DNF",0,"DNF,63"],[6,63.0,"DNF",0,"DNF,63"],[7,63.0,"BFD",0,"BFD,63"],[8,63.0,"DNF",0,"DNF,63"],[9,63.0,"DNF",0,"DNF,63"],[10,63.0,"DNF",0,"DNF,63"],[11,63.0,"DNF",0,"DNF,63"],[12,63.0,"DNF",0,"DNF,63"]]],[56,"THA","THA 8 B","PAKWAN NIRACHATSUWAN","F","YRAT",618.0,744.0,[59,[2,63.0,"DNF",1,"(DNF,63)"],[3,63.0,"DNF",1,"(DNF,63)"],[4,63.0,"DNF",0,"DNF,63"],[5,63.0,"DNF",0,"DNF,63"],55,[7,63.0,"DNF",0,"DNF,63"],[8,63.0,"DNF",0,"DNF,63"],[9,63.0,"DNF",0,"DNF,63"],[10,63.0,"DNF",0,"DNF,63"],[11,63.0,"DNF",0,"DNF,63"],[12,63.0,"DNF",0,"DNF,63"]]],[57,"THA","THA 38","PAKAPAT LERTTRAKARNDEE","F","YRAT",620.0,747.0,[60,[2,64.0,"DNF",1,"(DNF,64)"],[3,63.0,"DNF",1,"(DNF,63)"],[4,63.0,"DNF",0,"DNF,63"],[5,63.0,"DNF",0,"DNF,63"],56,[7,63.0,"DNF",0,"DNF,63"],[8,63.0,"DNF",0,"DNF,63"],[9,63.0,"DNF",0,"DNF,63"],[10,63.0,"DNF",0,"DNF,63"],[11,63.0,"DNF",0,"DNF,63"],[12,63.0,"DNF",0,"DNF,63"]]],[58,"THA","THA 10","CHANYAPHAS SASIROJTHANAKUL","F","YRAT",621.0,749.0,[61,[2,64.0,"DNF",1,"(DNF,64)"],[3,64.0,"DNF",1,"(DNF,64)"],[4,64.0,"DNF",0,"DNF,64"],[5,64.0,"DNF",0,"DNF,64"],54,[7,63.0,"DNF",0,"DNF,63"],[8,63.0,"DNF",0,"DNF,63"],[9,63.0,"DNF",0,"DNF,63"],[10,63.0,"DNF",0,"DNF,63"],[11,63.0,"DNF",0,"DNF,63"],[12,63.0,"DNF",0,"DNF,63"]]],[59,"HKG","HKG 225","PENELOPE WILDE","F","RHKYC",630.0,756.0,[[1,63.0,"DNF",1,"(DNF,63)"],[2,63.0,"DNF",1,"(DNF,63)"],[3,63.0,"DNF",0,"DNF,63"],[4,63.0,"DNF",0,"DNF,63"],[5,63.0,"DNF",0,"DNF,63"],[6,63.0,"DNF",0,"DNF,63"],[7,63.0,"DNF",0,"DNF,63"],[8,63.0,"DNF",0,"DNF,63"],[9,63.0,"DNF",0,"DNF,63"],[10,63.0,"DNF",0,"DNF,63"],[11,63.0,"DNF",0,"DNF,63"],[12,63.0,"DNF",0,"DNF,63"]]],[60,"THA","THA 1638","SASAWAT PUENGPRADIT","M","RVYC",631.0,759.0,[[1,63.0,"DNF",0,"DNF,63"],[2,63.0,"DNF",0,"DNF,63"],[3,64.0,"DNF",1,"(DNF,64)"],[4,64.0,"DNF",1,"(DNF,64)"],[5,64.0,"DNF",0,"DNF,64"],[6,63.0,"DNF",0,"DNF,63"],[7,63.0,"DNF",0,"DNF,63"],[8,63.0,"DNF",0,"DNF,63"],[9,63.0,"DNF",0,"DNF,63"],[10,63.0,"DNF",0,"DNF,63"],[11,63.0,"DNF",0,"DNF,63"],[12,63.0,"DNF",0,"DNF,63"]]],[61,"TPE","TPE 323","YONG RAY CHUANG","M","RVYC",633.0,761.0,[[1,64.0,"DNF",1,"(DNF,64)"],[2,64.0,"DNF",1,"(DNF,64)"],[3,64.0,"DNF",0,"DNF,64"],[4,64.0,"DNF",0,"DNF,64"],[5,64.0,"DNF",0,"DNF,64"],[6,63.0,"DNF",0,"DNF,63"],[7,63.0,"DNF",0,"DNF,63"],[8,63.0,"DNF",0,"DNF,63"],[9,63.0,"DNF",0,"DNF,63"],[10,63.0,"DNF",0,"DNF,63"],[11,63.0,"DNF",0,"DNF,63"],[12,63.0,"DNF",0,"DNF,63"]]],[62,"THA","THA 1954","PAKIN WONGRATANACHOT","M","RTFYC",633.0,761.0,[[1,64.0,"DNF",1,"(DNF,64)"],[2,64.0,"DNF",1,"(DNF,64)"],[3,64.0,"DNF",0,"DNF,64"],[4,64.0,"DNF",0,"DNF,64"],[5,64.0,"DNF",0,"DNF,64"],[6,63.0,"DNF",0,"DNF,63"],[7,63.0,"DNF",0,"DNF,63"],[8,63.0,"DNF",0,"DNF,63"],[9,63.0,"DNF",0,"DNF,63"],[10,63.0,"DNF",0,"DNF,63"],[11,63.0,"DNF",0,"DNF,63"],[12,63.0,"DNF",0,"DNF,63"]]]]}]'::jsonb;
BEGIN
  INSERT INTO regatta_events (name, slug, start_date, end_date, venue, organizer, classes, counts_for_ranking, is_selection_trial)
  VALUES (
    'Thailand National Championships 2025',
    'thailand-national-championships-2025',
    '2025-04-14',
    '2025-04-19',
    'Samudara Kila Yachting Center, Sattahip, Chonburi, Thailand',
    'Yacht Racing Association of Thailand (YRAT)',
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
      v_reg->>'name', v_reg->>'slug', v_event_id, '2025-04-14', '2025-04-19',
      (v_reg->>'fleet_size')::int, v_reg->>'division', (v_reg->>'race_count')::int,
      'THA', 'Optimist', false, 'Samudara Kila Yachting Center, Sattahip, Chonburi, Thailand',
      'Yacht Racing Association of Thailand (YRAT)', v_reg->>'url',
      'Thailand National Championships 2025 — Optimist Gold & Silver Day 4 Result (Opti#1-12.pdf)', 'published'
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
        format('Imported from Thailand National Championships 2025 (RRS doc 137724 Opti#1-12.pdf, visually verified, SailNo: %s, Club: %s).', v_row->>2, v_row->>5),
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
