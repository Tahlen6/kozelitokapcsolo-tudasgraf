// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// A számosság-ellenőrzés egy lekérdezésben (generálva: neo4j/eszkozok/teszt_egyben.py a tests/szamossag.cypher-ből).
// 20 ellenőrzés. Minden sor egy szabálysértés. A teszt átment, ha nincs HIBA állapotú sor.
// Kimondott hiányok (a dolgozatban korlátként szerepelnek):
//   R6 jobb – D típus (diffúz reflektív): NAPLO 2026-11-17: a fotoelektromos elvnél az optikai jellemző dönt, nem az anyag
//   R6 jobb – R típus (retroreflektív): NAPLO 2026-11-17: a fotoelektromos elvnél az optikai jellemző dönt, nem az anyag
//   R6 jobb – T típus (átmenő sugaras): NAPLO 2026-11-17: a fotoelektromos elvnél az optikai jellemző dönt, nem az anyag
CALL () {
MATCH (x:Közelítéskapcsoló)
OPTIONAL MATCH (x)-[:ÉRZÉKELÉSI_ELVE]->(t:ÉrzékelésiElv)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 1
RETURN 'R1 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (x:Közelítéskapcsoló)
OPTIONAL MATCH (x)-[:ELHELYEZHETŐ]->(t:Elhelyezés)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 2
RETURN 'R3 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (x:Közelítéskapcsoló)
OPTIONAL MATCH (x)-[:VÉDETTSÉGE]->(t:VédettségiFokozat)
WITH x, count(DISTINCT t) AS n WHERE n < 1
RETURN 'R4 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (x:ÉrzékelésiElv) WHERE NOT ()-[:EGY_FAJTÁJA]->(x)
OPTIONAL MATCH (x)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:ÉRZÉKELHETI]->(t:Anyag)
WITH x, count(DISTINCT t) AS n WHERE n < 1
RETURN 'R6 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (t:Anyag)
OPTIONAL MATCH (x:ÉrzékelésiElv)-[:ÉRZÉKELHETI]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R6 bal' AS ellenőrzés, coalesce(t.név, t.típuskód, t.kód, t.azonosító, t.megnevezés, elementId(t)) AS csomópont, n
UNION ALL
MATCH (x:ÉrzékelésiElv) WHERE NOT ()-[:EGY_FAJTÁJA]->(x)
OPTIONAL MATCH (x)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:MŰKÖDTETHETŐ]->(t:MegközelítésiIrány)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 2
RETURN 'R7 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (t:MegközelítésiIrány)
OPTIONAL MATCH (x:ÉrzékelésiElv)-[:MŰKÖDTETHETŐ]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R7 bal' AS ellenőrzés, coalesce(t.név, t.típuskód, t.kód, t.azonosító, t.megnevezés, elementId(t)) AS csomópont, n
UNION ALL
MATCH (x:ÉrzékelésiElv) WHERE NOT ()-[:EGY_FAJTÁJA]->(x)
OPTIONAL MATCH (x)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:SZABVÁNYOS_CÉLTÁRGYA]->(t:SzabványosCéltárgy)
WITH x, count(DISTINCT t) AS n WHERE n > 1
RETURN 'R8 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (t:SzabványosCéltárgy)
OPTIONAL MATCH (x:ÉrzékelésiElv)-[:SZABVÁNYOS_CÉLTÁRGYA]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R8 bal' AS ellenőrzés, coalesce(t.név, t.típuskód, t.kód, t.azonosító, t.megnevezés, elementId(t)) AS csomópont, n
UNION ALL
MATCH (x:Céltárgy)
OPTIONAL MATCH (x)-[:ANYAGA]->(t:Anyag)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 1
RETURN 'R9 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (x:BeépítésiHely)
OPTIONAL MATCH (x)-[:ELHELYEZÉS]->(t:Elhelyezés)
WITH x, count(DISTINCT t) AS n WHERE n > 1
RETURN 'R11 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (x:BeépítésiGeometria)
OPTIONAL MATCH (x)-[:MEGKÖZELÍTÉSI_IRÁNYA]->(t:MegközelítésiIrány)
WITH x, count(DISTINCT t) AS n WHERE n > 1
RETURN 'R12 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (x:TisztításiMód)
OPTIONAL MATCH (x)-[:ELFOGADJA]->(t:VédettségiFokozat)
WITH x, count(DISTINCT t) AS n WHERE n < 1
RETURN 'R14 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (x:ÉrzékelésiFeladat)
OPTIONAL MATCH (x)-[:ÉRZÉKELI]->(t:Céltárgy)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 1
RETURN 'R15 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (t:Céltárgy)
OPTIONAL MATCH (x:ÉrzékelésiFeladat)-[:ÉRZÉKELI]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R15 bal' AS ellenőrzés, coalesce(t.név, t.típuskód, t.kód, t.azonosító, t.megnevezés, elementId(t)) AS csomópont, n
UNION ALL
MATCH (t:Körülmény)
OPTIONAL MATCH (x:ÉrzékelésiFeladat)-[:RENDELKEZIK]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R16 bal' AS ellenőrzés, coalesce(t.név, t.típuskód, t.kód, t.azonosító, t.megnevezés, elementId(t)) AS csomópont, n
UNION ALL
MATCH (t:AlkalmazásiKövetelmény)
OPTIONAL MATCH (x:ÉrzékelésiFeladat)-[:RENDELKEZIK]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1 OR n > 1
RETURN 'R17 bal' AS ellenőrzés, coalesce(t.név, t.típuskód, t.kód, t.azonosító, t.megnevezés, elementId(t)) AS csomópont, n
UNION ALL
MATCH (t:KiválasztásiSzempont)
OPTIONAL MATCH (x:ÉrzékelésiFeladat)-[:RENDELKEZIK]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R18 bal' AS ellenőrzés, coalesce(t.név, t.típuskód, t.kód, t.azonosító, t.megnevezés, elementId(t)) AS csomópont, n
UNION ALL
MATCH (x:Konfiguráció)
OPTIONAL MATCH (x)-[:TARTALMAZZA]->(t:Közelítéskapcsoló)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 1
RETURN 'R19 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
UNION ALL
MATCH (x:Konfiguráció)
OPTIONAL MATCH (x)-[:MEGVALÓSÍTJA]->(t:ÉrzékelésiFeladat)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 1
RETURN 'R20 jobb' AS ellenőrzés, coalesce(x.név, x.típuskód, x.kód, x.azonosító, x.megnevezés, elementId(x)) AS csomópont, n
}
RETURN CASE WHEN [ellenőrzés, csomópont] IN [["R6 jobb", "D típus (diffúz reflektív)"], ["R6 jobb", "R típus (retroreflektív)"], ["R6 jobb", "T típus (átmenő sugaras)"]] THEN "kimondott hiány" ELSE "HIBA" END AS állapot,
       ellenőrzés, csomópont, n
ORDER BY állapot, ellenőrzés, csomópont;
