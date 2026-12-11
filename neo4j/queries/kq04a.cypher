// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 4. kompetenciakérdés (F), a) rész: beépíthetőség a környező anyag és az elhelyezés szerint.
// Logika (Marcell, 2026-11-15, megerősítve 2026-11-20): kiálló elhelyezésnél nincs megkötés. Süllyesztett elhelyezésnél
// ha a kapcsoló elve érzékeli a környező anyagot (az tehát csillapít, R6), a kapcsolónak beépíthetőnek kell lennie
// (Közelítéskapcsoló → elhelyezhető → süllyesztett) [SZ, 3.2.9. pont, 19. o.], ha nem érzékeli, nincs megkötés.
// Hiányzó elhelyezés (R11, 2026-11-01): az elhelyezésen múló eredmény bizonytalan. Ha az elv nem érzékeli a környező anyagot,
// vagy a kapcsoló beépíthető, az eredmény elhelyezés nélkül is alkalmas; így a szabály egyezik a kq01.cypher beépítési ágával
// (Claude javaslata, Marcell jóváhagyta 2026-12-05-én; korábban hiányzó elhelyezésnél minden kapcsoló „bizonytalan” volt).
// Megadott elhelyezésnél az eredmény és az indoklás változatlan. A hiányzó elhelyezés próbája: az első sorban null AS elhelyezés.
// A b) rész (elfér-e a szabad zónával) még hiányzó adat miatt nincs benne.
// A környező anyagot és az elhelyezést az első sorban kell megadni.
WITH "PVC" AS környezőAnyag, "süllyesztett" AS elhelyezés
MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv), (a:Anyag {név: környezőAnyag})
WITH k, e, a, elhelyezés,
     EXISTS { (e)-[:ÉRZÉKELHETI]->(a) } AS csillapít,
     EXISTS { (k)-[:ELHELYEZHETŐ]->(:Elhelyezés {név: "süllyesztett"}) } AS beépíthető
RETURN
  CASE
    WHEN elhelyezés = "kiálló" THEN "alkalmas"
    WHEN NOT csillapít THEN "alkalmas"
    WHEN beépíthető THEN "alkalmas"
    WHEN elhelyezés IS NULL THEN "bizonytalan"
    ELSE "nem alkalmas"
  END AS eredmény,
  k.típuskód AS kapcsoló, e.név AS elv, beépíthető,
  CASE
    WHEN elhelyezés = "kiálló" THEN "kiálló elhelyezés, nincs megkötés"
    WHEN NOT csillapít THEN "az elv (" + e.név + ") nem érzékeli a környező anyagot (" + a.név + "), nem csillapít"
    WHEN beépíthető THEN "a környező anyag (" + a.név + ") csillapít, de a kapcsoló beépíthető"
    WHEN elhelyezés IS NULL THEN "nincs megadva az elhelyezés, és az eredmény ezen múlik: a környező anyag (" + a.név + ") csillapít, a kapcsoló nem beépíthető"
    ELSE "süllyesztett beépítés csillapító anyagba (" + a.név + "), de a kapcsoló nem beépíthető"
  END AS indoklás
ORDER BY eredmény, elv, kapcsoló;
