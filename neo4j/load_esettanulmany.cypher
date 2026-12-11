// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// Az esettanulmány (7. fejezet) három érzékelési feladata csomópontként: Érzékelési feladat, Céltárgy és a körülmények.
// Előzmény: a konzulensi átnézés 1.5 tétele (dolgozat/konzulensi-atnezes.md, 2026-11-29). Marcell döntése: „betölteném a
// feladatokat, mert a konzulens kérte”. Az adatok a dolgozat 7. és 8. táblázatából valók (dolgozat/terv-7-fejezet.md);
// a csomópontokat és az éleket Claude állította össze a relációtábla (R9–R12, R15, R16) alapján, Marcell ellenőrzi.
// Újrafuttatható (MERGE). Előfeltétel: a load.cypher már lefutott (Anyag, Elhelyezés, Megközelítési irány csomópontok).
// Várt eredmény: 14 új csomópont és 27 új él (összesen 62 csomópont és 216 él).
//
// Az 1. feladat osztástávolsága: 2 percenként egy darab, 0,2 m/s → d = 0,2 m/s · 120 s = 24 m = 24 000 mm.
// A 2. és a 3. feladatnál nincs mozgó céltárgysor, ezért sebesség és osztástávolság nincs megadva.
// A „név” tulajdonság csak megjelenítésre való (az Aura gráfnézetéhez és a lekérdezés kimenetéhez), a modell attribútumai között nem szerepel.

// 1. A cella közös körülményei (7. táblázat): mindhárom feladathoz ugyanaz a két csomópont tartozik (R16)
MERGE (v:Körülmény:VillamosCsatlakozásiKörnyezet {név: "a gyártócella villamos környezete"})
SET v.tápfeszültségV = 24.0, v.áramnem = "DC", v.plcBemenetTípusa = "PNP", v.plcMegengedettKikapcsoltÁramMa = 1.5,
    v.csatlakozóMéret = "M12", v.csatlakozóKódolás = "A", v.érintkezőkSzáma = 3;

MERGE (kf:Körülmény:KörnyezetiFeltétel {név: "a gyártócella környezete"})
SET kf.hőmérsékletMinC = 5.0, kf.hőmérsékletMaxC = 40.0;

// 2. A három feladat a céltárgyával, a beépítési helyével és a beépítési geometriájával (8. táblázat)
UNWIND [
  {azonosító: "ET-1", név: "1. alumínium munkadarab", távMm: 8.0, osztásMm: 24000.0,
   céltárgy: "alumínium munkadarab", anyag: "alumínium", méretMm: null, sebességMps: 0.2,
   hely: "alumínium keretprofil", környező: "alumínium", elhelyezés: "süllyesztett", irány: "oldalirányú"},
  {azonosító: "ET-2", név: "2. befogó helyzete", távMm: 5.0, osztásMm: null,
   céltárgy: "a befogó mozgó pofája", anyag: "acél", méretMm: 39.5, sebességMps: null,
   hely: "acél gépváz", környező: "acél", elhelyezés: "süllyesztett", irány: "tengelyirányú"},
  {azonosító: "ET-3", név: "3. hűtőfolyadék-szint", távMm: 5.0, osztásMm: null,
   céltárgy: "hűtő-kenő folyadék", anyag: "víz", méretMm: null, sebességMps: null,
   hely: "acél tartókonzol", környező: "acél", elhelyezés: "kiálló", irány: "tengelyirányú"}
] AS s
MATCH (a:Anyag {név: s.anyag}), (ka:Anyag {név: s.környező}), (el:Elhelyezés {név: s.elhelyezés}),
      (ir:MegközelítésiIrány {név: s.irány}),
      (v:VillamosCsatlakozásiKörnyezet {név: "a gyártócella villamos környezete"}),
      (kf:KörnyezetiFeltétel {név: "a gyártócella környezete"})
MERGE (f:ÉrzékelésiFeladat {azonosító: s.azonosító})
SET f.név = s.név, f.szükségesTávolságMm = s.távMm, f.osztástávolságMm = s.osztásMm
MERGE (f)-[:ÉRZÉKELI]->(c:Céltárgy)
SET c.név = s.céltárgy, c.méretMm = s.méretMm, c.sebességMps = s.sebességMps
MERGE (c)-[:ANYAGA]->(a)
MERGE (f)-[:RENDELKEZIK]->(h:Körülmény:BeépítésiHely)
SET h.név = s.hely
MERGE (h)-[:KÖRNYEZŐ_ANYAGA]->(ka)
MERGE (h)-[:ELHELYEZÉS]->(el)
MERGE (f)-[:RENDELKEZIK]->(g:Körülmény:BeépítésiGeometria)
SET g.név = s.irány + " megközelítés"
MERGE (g)-[:MEGKÖZELÍTÉSI_IRÁNYA]->(ir)
MERGE (f)-[:RENDELKEZIK]->(v)
MERGE (f)-[:RENDELKEZIK]->(kf);

// 3. Ellenőrzés: feladatonként egy sor; mindhárom feladatnál 4 körülménynek kell lennie
MATCH (f:ÉrzékelésiFeladat)-[:ÉRZÉKELI]->(c:Céltárgy)-[:ANYAGA]->(a:Anyag)
OPTIONAL MATCH (f)-[:RENDELKEZIK]->(h:BeépítésiHely)
OPTIONAL MATCH (h)-[:KÖRNYEZŐ_ANYAGA]->(ka:Anyag)
OPTIONAL MATCH (h)-[:ELHELYEZÉS]->(el:Elhelyezés)
OPTIONAL MATCH (f)-[:RENDELKEZIK]->(:BeépítésiGeometria)-[:MEGKÖZELÍTÉSI_IRÁNYA]->(ir:MegközelítésiIrány)
RETURN f.azonosító AS azonosító, f.név AS feladat, c.név AS céltárgy, a.név AS anyag, c.méretMm AS méretMm,
       f.szükségesTávolságMm AS távolságMm, el.név AS elhelyezés, ka.név AS környezőAnyag, ir.név AS irány,
       size([(f)-[:RENDELKEZIK]->(x:Körülmény) | x]) AS körülmények
ORDER BY azonosító;
