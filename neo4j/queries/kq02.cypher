// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 2. kompetenciakérdés: Mely közelítéskapcsolók alkalmasak egy meghatározott anyagú céltárgy érzékelésére?
// Útvonal (Marcell, 2026-11-19): Közelítéskapcsoló → érzékelési elve → Érzékelési elv → érzékelheti → Anyag.
// A kapcsoló alkalmassága a kapcsoló elvének tudásából jön (R1, R6), nem a gyártói korrekciós tényezőből:
// tényező nélkül is érzékelheti az anyagot, csak a távolságot nem tudjuk (az a 3. kérdés).
// Az anyagot az első sorban kell megadni.
// Nyitott: az EGY_FAJTÁJA-öröklés (a fotoelektromos típusoknál), lásd tests/szamossag.cypher, R6.
WITH "alumínium" AS anyag
MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)-[:ÉRZÉKELHETI]->(a:Anyag {név: anyag})
RETURN k.típuskód AS kapcsoló, k.gyártó AS gyártó, e.név AS elv
ORDER BY elv, kapcsoló;
