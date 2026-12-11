// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// A relációtábla számosságának ellenőrzése (munkaváltozat, 2026-11-15; a 3. táblázatból generálva).
// Minden lekérdezésnek ÜRES eredményt kell adnia. A Neo4j a számosságot korláttal nem tudja kikötni (01-sema.md, 1. pont).
// Az Érzékelési elv relációinál a levélcsomópontokat vizsgáljuk, és az EGY_FAJTÁJA élen át örökölt kapcsolatot is beszámítjuk.

// R1, jobb oldal (1..1): egy Közelítéskapcsoló hány Érzékelési elv felé mutat
MATCH (x:Közelítéskapcsoló)
OPTIONAL MATCH (x)-[:ÉRZÉKELÉSI_ELVE]->(t:ÉrzékelésiElv)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 1
RETURN 'R1 jobb' AS ellenőrzés, elementId(x) AS csomópont, n;

// R3, jobb oldal (1..2): egy Közelítéskapcsoló hány Elhelyezés felé mutat
MATCH (x:Közelítéskapcsoló)
OPTIONAL MATCH (x)-[:ELHELYEZHETŐ]->(t:Elhelyezés)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 2
RETURN 'R3 jobb' AS ellenőrzés, elementId(x) AS csomópont, n;

// R4, jobb oldal (1..*): egy Közelítéskapcsoló hány Védettségi fokozat felé mutat
MATCH (x:Közelítéskapcsoló)
OPTIONAL MATCH (x)-[:VÉDETTSÉGE]->(t:VédettségiFokozat)
WITH x, count(DISTINCT t) AS n WHERE n < 1
RETURN 'R4 jobb' AS ellenőrzés, elementId(x) AS csomópont, n;

// R6, jobb oldal (1..*): egy Érzékelési elv hány Anyag felé mutat
MATCH (x:ÉrzékelésiElv) WHERE NOT ()-[:EGY_FAJTÁJA]->(x)
OPTIONAL MATCH (x)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:ÉRZÉKELHETI]->(t:Anyag)
WITH x, count(DISTINCT t) AS n WHERE n < 1
RETURN 'R6 jobb' AS ellenőrzés, x.név AS csomópont, n;

// R6, bal oldal (1..*): egy Anyag felé hány Érzékelési elv mutat
MATCH (t:Anyag)
OPTIONAL MATCH (x:ÉrzékelésiElv)-[:ÉRZÉKELHETI]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R6 bal' AS ellenőrzés, elementId(t) AS csomópont, n;

// R7, jobb oldal (1..2): egy Érzékelési elv hány Megközelítési irány felé mutat
MATCH (x:ÉrzékelésiElv) WHERE NOT ()-[:EGY_FAJTÁJA]->(x)
OPTIONAL MATCH (x)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:MŰKÖDTETHETŐ]->(t:MegközelítésiIrány)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 2
RETURN 'R7 jobb' AS ellenőrzés, x.név AS csomópont, n;

// R7, bal oldal (1..*): egy Megközelítési irány felé hány Érzékelési elv mutat
MATCH (t:MegközelítésiIrány)
OPTIONAL MATCH (x:ÉrzékelésiElv)-[:MŰKÖDTETHETŐ]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R7 bal' AS ellenőrzés, elementId(t) AS csomópont, n;

// R8, jobb oldal (0..1): egy Érzékelési elv hány Szabványos céltárgy felé mutat
MATCH (x:ÉrzékelésiElv) WHERE NOT ()-[:EGY_FAJTÁJA]->(x)
OPTIONAL MATCH (x)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:SZABVÁNYOS_CÉLTÁRGYA]->(t:SzabványosCéltárgy)
WITH x, count(DISTINCT t) AS n WHERE n > 1
RETURN 'R8 jobb' AS ellenőrzés, x.név AS csomópont, n;

// R8, bal oldal (1..*): egy Szabványos céltárgy felé hány Érzékelési elv mutat
MATCH (t:SzabványosCéltárgy)
OPTIONAL MATCH (x:ÉrzékelésiElv)-[:SZABVÁNYOS_CÉLTÁRGYA]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R8 bal' AS ellenőrzés, elementId(t) AS csomópont, n;

// R9, jobb oldal (1..1): egy Céltárgy hány Anyag felé mutat
MATCH (x:Céltárgy)
OPTIONAL MATCH (x)-[:ANYAGA]->(t:Anyag)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 1
RETURN 'R9 jobb' AS ellenőrzés, elementId(x) AS csomópont, n;

// R11, jobb oldal (0..1): egy Beépítési hely hány Elhelyezés felé mutat
MATCH (x:BeépítésiHely)
OPTIONAL MATCH (x)-[:ELHELYEZÉS]->(t:Elhelyezés)
WITH x, count(DISTINCT t) AS n WHERE n > 1
RETURN 'R11 jobb' AS ellenőrzés, elementId(x) AS csomópont, n;

// R12, jobb oldal (0..1): egy Beépítési geometria hány Megközelítési irány felé mutat
MATCH (x:BeépítésiGeometria)
OPTIONAL MATCH (x)-[:MEGKÖZELÍTÉSI_IRÁNYA]->(t:MegközelítésiIrány)
WITH x, count(DISTINCT t) AS n WHERE n > 1
RETURN 'R12 jobb' AS ellenőrzés, elementId(x) AS csomópont, n;

// R14, jobb oldal (1..*): egy Tisztítási mód hány Védettségi fokozat felé mutat
MATCH (x:TisztításiMód)
OPTIONAL MATCH (x)-[:ELFOGADJA]->(t:VédettségiFokozat)
WITH x, count(DISTINCT t) AS n WHERE n < 1
RETURN 'R14 jobb' AS ellenőrzés, elementId(x) AS csomópont, n;

// R15, jobb oldal (1..1): egy Érzékelési feladat hány Céltárgy felé mutat
MATCH (x:ÉrzékelésiFeladat)
OPTIONAL MATCH (x)-[:ÉRZÉKELI]->(t:Céltárgy)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 1
RETURN 'R15 jobb' AS ellenőrzés, elementId(x) AS csomópont, n;

// R15, bal oldal (1..*): egy Céltárgy felé hány Érzékelési feladat mutat
MATCH (t:Céltárgy)
OPTIONAL MATCH (x:ÉrzékelésiFeladat)-[:ÉRZÉKELI]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R15 bal' AS ellenőrzés, elementId(t) AS csomópont, n;

// R16, bal oldal (1..*): egy Körülmény felé hány Érzékelési feladat mutat
MATCH (t:Körülmény)
OPTIONAL MATCH (x:ÉrzékelésiFeladat)-[:RENDELKEZIK]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R16 bal' AS ellenőrzés, elementId(t) AS csomópont, n;

// R17, bal oldal (1..1): egy Alkalmazási követelmény felé hány Érzékelési feladat mutat
MATCH (t:AlkalmazásiKövetelmény)
OPTIONAL MATCH (x:ÉrzékelésiFeladat)-[:RENDELKEZIK]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1 OR n > 1
RETURN 'R17 bal' AS ellenőrzés, elementId(t) AS csomópont, n;

// R18, bal oldal (1..*): egy Kiválasztási szempont felé hány Érzékelési feladat mutat
MATCH (t:KiválasztásiSzempont)
OPTIONAL MATCH (x:ÉrzékelésiFeladat)-[:RENDELKEZIK]->(t)
WITH t, count(DISTINCT x) AS n WHERE n < 1
RETURN 'R18 bal' AS ellenőrzés, elementId(t) AS csomópont, n;

// R19, jobb oldal (1..1): egy Konfiguráció hány Közelítéskapcsoló felé mutat
MATCH (x:Konfiguráció)
OPTIONAL MATCH (x)-[:TARTALMAZZA]->(t:Közelítéskapcsoló)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 1
RETURN 'R19 jobb' AS ellenőrzés, elementId(x) AS csomópont, n;

// R20, jobb oldal (1..1): egy Konfiguráció hány Érzékelési feladat felé mutat
MATCH (x:Konfiguráció)
OPTIONAL MATCH (x)-[:MEGVALÓSÍTJA]->(t:ÉrzékelésiFeladat)
WITH x, count(DISTINCT t) AS n WHERE n < 1 OR n > 1
RETURN 'R20 jobb' AS ellenőrzés, elementId(x) AS csomópont, n;
