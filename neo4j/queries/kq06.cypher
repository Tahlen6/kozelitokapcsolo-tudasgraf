// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 6. kompetenciakérdés (Fk): Mely közelítéskapcsolók alkalmazhatók az adott gyártócella tisztítási módja szerint?
// Logika (Marcell, 2026-11-22, NAPLO):
//   alkalmas:    a kapcsoló legalább egy védettségi fokozatát elfogadja a tisztítási mód (R14),
//   bizonytalan: egyiket sem fogadja el, mert a forrás ezekről nem mond semmit (nyílt világ), vagy nincs védettségi adat.
// Nem alkalmas választ ez a kérdés nem ad: ehhez tagadó reláció kellene (nem fogadja el), ilyen a modellben nincs (kimondott korlát).
// Az elfogadott kódok (load.cypher 7b. szakasz): vízsugaras mosás IP65, IP67, nagynyomású, forró vizes mosás IP69K
// [BA: Baumer, Protection classes, forrasok/gyartoi-adatok.md]. Hiányzó tisztítási mód = nincs mosás, nincs követelmény.
// Mindkét tisztítási módot egyszerre futtatja (2 × 15 sor).
UNWIND ["vízsugaras mosás", "nagynyomású, forró vizes mosás"] AS mód
MATCH (t:TisztításiMód {megnevezés: mód})
MATCH (k:Közelítéskapcsoló)
WITH t, k,
     [(k)-[:VÉDETTSÉGE]->(v:VédettségiFokozat) | v.kód] AS kódok,
     [(k)-[:VÉDETTSÉGE]->(v:VédettségiFokozat)<-[:ELFOGADJA]-(t) | v.kód] AS elfogadott
WITH t, k, kódok, elfogadott,
     reduce(s = "", x IN kódok | s + CASE WHEN s = "" THEN x ELSE ", " + x END) AS kódSzöveg,
     reduce(s = "", x IN elfogadott | s + CASE WHEN s = "" THEN x ELSE ", " + x END) AS elfogadottSzöveg
RETURN t.megnevezés AS tisztításiMód,
  CASE WHEN size(elfogadott) > 0 THEN "alkalmas" ELSE "bizonytalan" END AS eredmény,
  k.típuskód AS kapcsoló, kódSzöveg AS védettség,
  CASE
    WHEN size(kódok) = 0 THEN "nincs védettségi adat"
    WHEN size(elfogadott) > 0 THEN "a tisztítási mód elfogadja: " + elfogadottSzöveg
    ELSE "a forrás a kapcsoló kódjairól (" + kódSzöveg + ") ehhez a tisztítási módhoz nem mond semmit"
  END AS indoklás
ORDER BY tisztításiMód DESC, eredmény, kapcsoló;
