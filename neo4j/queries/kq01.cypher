// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 1. kompetenciakérdés (Fk + Fs): Mely közelítéskapcsolók alkalmasak az adott érzékelési feladat megoldására?
// 2026-11-29 óta a feladatokat a gráfból olvassa (Érzékelési feladat, Céltárgy, Körülmény; betöltő: neo4j/load_esettanulmany.cypher),
// nem a lekérdezésbe írt adatból. Előzmény: a konzulensi átnézés 1.5 tétele (dolgozat/konzulensi-atnezes.md).
// Egyszerre alkalmazza a 2–5., 7., 9., 10., 13–15. kérdés szabályait (Marcell döntései, NAPLO). Összesítés (Marcell, 2026-11-22):
// bármelyik „nem alkalmas” → nem alkalmas, különben bármelyik „bizonytalan” → bizonytalan, különben alkalmas.
// A nemTeljesül oszlop a 12. kérdésre is felel (miért nem alkalmas).
// A céltárgy mérete (9. kérdés, 2026-11-22): az 1. és a 3. feladatnál nincs megadva (Marcell döntése), mert nem acél
// céltárgynál a 9. kérdés bármilyen méretre bizonytalan. A 2. feladatnál 39,5 mm (a GARANT LC 125 mozgó pofája).
//
// A szabályok a 2026-11-22-i változattal azonosak. Ami a gráfból olvasás miatt új (Claude javaslata; a frekvenciaszabályt Marcell
// megerősítette 2026-12-05-én, a hiányzó körülmény ágai az R11, R12 és R16 2026-11-01-i elvét követik):
//   – frekvencia: f_sz = 1000 · v / d a Céltárgy sebességéből és a feladat osztástávolságából (02-szabalyok.md); ha egyik
//     sincs megadva, nincs dinamikai követelmény (a 2. és a 3. feladatnál nincs mozgó céltárgysor);
//   – hiányzó körülmény vagy adat: „bizonytalan” (elhelyezés: R11; megközelítési irány: R12; a többi az általános szabály
//     szerint). Az esettanulmány három feladatánál ezek az ágak nem lépnek működésbe.
// Feltevés: egy feladathoz körülményfajtánként legfeljebb egy csomópont tartozik (az esettanulmányban így van).
// Független referencia: neo4j/eszkozok/esettanulmany_referencia.py (a feladatokat a szkript maga tartalmazza).
// A lekérdezésbe írt feladatokkal dolgozó korábbi változat: git, 98d824b.
MATCH (f:ÉrzékelésiFeladat)-[:ÉRZÉKELI]->(c:Céltárgy)-[:ANYAGA]->(a:Anyag)
OPTIONAL MATCH (f)-[:RENDELKEZIK]->(h:BeépítésiHely)
OPTIONAL MATCH (h)-[:ELHELYEZÉS]->(el:Elhelyezés)
OPTIONAL MATCH (f)-[:RENDELKEZIK]->(:BeépítésiGeometria)-[:MEGKÖZELÍTÉSI_IRÁNYA]->(ir:MegközelítésiIrány)
OPTIONAL MATCH (f)-[:RENDELKEZIK]->(v:VillamosCsatlakozásiKörnyezet)
OPTIONAL MATCH (f)-[:RENDELKEZIK]->(kf:KörnyezetiFeltétel)
MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)
OPTIONAL MATCH (k)-[t:KORREKCIÓS_TÉNYEZŐJE]->(a)
WITH f, c, a, h, el, ir, v, kf, k, t.érték AS kt,
  EXISTS { (e)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:ÉRZÉKELHETI]->(a) } AS érzékeli,
  EXISTS { (e)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:ÉRZÉKELHETI]->(:Anyag)<-[:KÖRNYEZŐ_ANYAGA]-(h) } AS csillapít,
  EXISTS { (k)-[:ELHELYEZHETŐ]->(:Elhelyezés {név: "süllyesztett"}) } AS beépíthető,
  EXISTS { (e)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:MŰKÖDTETHETŐ]->(ir) } AS működtethető,
  EXISTS { (e)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:SZABVÁNYOS_CÉLTÁRGYA]->(:SzabványosCéltárgy) } AS vanSzabványos
WITH f, k, [
  {követelmény: "távolság", eredmény: CASE
     WHEN NOT érzékeli THEN "nem alkalmas"
     WHEN f.szükségesTávolságMm IS NULL THEN "bizonytalan"
     WHEN kt IS NULL AND k.saMaxMm IS NOT NULL AND k.saMaxMm < f.szükségesTávolságMm THEN "nem alkalmas"
     WHEN kt IS NULL OR k.saMaxMm IS NULL THEN "bizonytalan"
     WHEN k.saMaxMm * kt >= f.szükségesTávolságMm THEN "alkalmas" ELSE "nem alkalmas" END},
  {követelmény: "beépítés", eredmény: CASE
     WHEN h IS NULL THEN "bizonytalan"
     WHEN NOT csillapít OR beépíthető THEN "alkalmas"
     WHEN el IS NULL THEN "bizonytalan"
     WHEN el.név = "kiálló" THEN "alkalmas" ELSE "nem alkalmas" END},
  {követelmény: "villamos", eredmény: CASE
     WHEN v.tápfeszültségV IS NULL OR v.áramnem IS NULL THEN "bizonytalan"
     WHEN k.üzemiFeszültségMinV IS NULL OR k.üzemiFeszültségMaxV IS NULL OR k.áramnem IS NULL OR k.vezetékszám IS NULL THEN "bizonytalan"
     WHEN v.tápfeszültségV < k.üzemiFeszültségMinV OR v.tápfeszültségV > k.üzemiFeszültségMaxV OR NOT k.áramnem CONTAINS v.áramnem THEN "nem alkalmas"
     WHEN k.vezetékszám = 2 AND (k.kikapcsoltÁramMa IS NULL OR v.plcMegengedettKikapcsoltÁramMa IS NULL) THEN "bizonytalan"
     WHEN k.vezetékszám = 2 AND k.kikapcsoltÁramMa > v.plcMegengedettKikapcsoltÁramMa THEN "nem alkalmas" ELSE "alkalmas" END},
  {követelmény: "frekvencia", eredmény: CASE
     WHEN c.sebességMps IS NULL AND f.osztástávolságMm IS NULL THEN "alkalmas"
     WHEN c.sebességMps IS NULL OR f.osztástávolságMm IS NULL OR k.kapcsolásiFrekvenciaHz IS NULL THEN "bizonytalan"
     WHEN k.kapcsolásiFrekvenciaHz >= 1000.0 * c.sebességMps / f.osztástávolságMm THEN "alkalmas" ELSE "nem alkalmas" END},
  {követelmény: "céltárgyméret", eredmény: CASE
     WHEN NOT vanSzabványos OR k.snMm IS NULL OR k.átmérőMm IS NULL THEN "bizonytalan"
     WHEN a.név <> "acél" OR c.méretMm IS NULL THEN "bizonytalan"
     WHEN c.méretMm >= CASE WHEN k.átmérőMm > 3 * k.snMm THEN k.átmérőMm ELSE 3 * k.snMm END THEN "alkalmas"
     ELSE "bizonytalan" END},
  {követelmény: "irány", eredmény: CASE
     WHEN ir IS NULL THEN "bizonytalan"
     WHEN működtethető THEN "alkalmas" ELSE "nem alkalmas" END},
  {követelmény: "PLC-bemenet", eredmény: CASE
     WHEN k.kimenetTípusa IS NULL OR v.plcBemenetTípusa IS NULL THEN "bizonytalan"
     WHEN k.kimenetTípusa = v.plcBemenetTípusa OR k.kimenetTípusa = "PNP/NPN" THEN "alkalmas" ELSE "nem alkalmas" END},
  {követelmény: "csatlakozó", eredmény: CASE
     WHEN v.csatlakozóMéret IS NULL OR v.érintkezőkSzáma IS NULL OR v.csatlakozóKódolás IS NULL THEN "bizonytalan"
     WHEN k.csatlakozóMéret = "kábel"
       OR (k.csatlakozóMéret IS NOT NULL AND k.csatlakozóMéret <> v.csatlakozóMéret)
       OR (k.érintkezőkSzáma IS NOT NULL AND k.érintkezőkSzáma <> v.érintkezőkSzáma)
       OR (k.csatlakozóKódolás IS NOT NULL AND k.csatlakozóKódolás <> v.csatlakozóKódolás) THEN "nem alkalmas"
     WHEN k.csatlakozóMéret IS NULL OR k.érintkezőkSzáma IS NULL OR k.csatlakozóKódolás IS NULL THEN "bizonytalan"
     ELSE "alkalmas" END},
  {követelmény: "hőmérséklet", eredmény: CASE
     WHEN kf.hőmérsékletMinC IS NULL OR kf.hőmérsékletMaxC IS NULL THEN "bizonytalan"
     WHEN k.hőmérsékletMinC IS NULL OR k.hőmérsékletMaxC IS NULL THEN "bizonytalan"
     WHEN k.hőmérsékletMinC <= kf.hőmérsékletMinC AND k.hőmérsékletMaxC >= kf.hőmérsékletMaxC THEN "alkalmas" ELSE "nem alkalmas" END}
] AS kr
RETURN f.név AS feladat, k.típuskód AS kapcsoló,
  CASE WHEN any(x IN kr WHERE x.eredmény = "nem alkalmas") THEN "nem alkalmas"
       WHEN any(x IN kr WHERE x.eredmény = "bizonytalan") THEN "bizonytalan" ELSE "alkalmas" END AS eredmény,
  [x IN kr WHERE x.eredmény = "nem alkalmas" | x.követelmény] AS nemTeljesül,
  [x IN kr WHERE x.eredmény = "bizonytalan" | x.követelmény] AS bizonytalan
ORDER BY feladat, eredmény, kapcsoló;
