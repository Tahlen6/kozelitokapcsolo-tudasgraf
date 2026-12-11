// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 10. kompetenciakérdés (Fk): Mely közelítéskapcsolók alkalmazhatók az adott beépítési geometria és a céltárgy megközelítési iránya mellett?
// Logika (Marcell, 2026-11-15, 02-szabalyok.md, c pont): alkalmas, ha a kapcsoló elve (vagy amelynek egy fajtája)
// működtethető a megadott irányból (R7, a szabványból feltöltve, NAPLO 2026-11-17). Hiányzó irány: bizonytalan.
// A megközelítési irányt az első sorban kell megadni ("tengelyirányú" vagy "oldalirányú").
WITH "oldalirányú" AS irány
MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)
WITH k, e, irány,
     EXISTS { (e)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:MŰKÖDTETHETŐ]->(:MegközelítésiIrány {név: irány}) } AS működtethető
RETURN
  CASE
    WHEN irány IS NULL THEN "bizonytalan"
    WHEN működtethető THEN "alkalmas"
    ELSE "nem alkalmas"
  END AS eredmény,
  k.típuskód AS kapcsoló, e.név AS elv,
  CASE
    WHEN irány IS NULL THEN "nincs megadva a megközelítési irány"
    WHEN működtethető THEN "az elv (" + e.név + ") " + irány + " megközelítéssel működtethető"
    ELSE "az elv (" + e.név + ") " + irány + " megközelítéssel nem működtethető"
  END AS indoklás
ORDER BY eredmény, elv, kapcsoló;
