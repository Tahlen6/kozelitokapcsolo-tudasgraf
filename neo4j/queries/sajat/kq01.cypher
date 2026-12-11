MATCH (f:ÉrzékelésiFeladat)

OPTIONAL MATCH (f)-[:ÉRZÉKELI]->(c:Céltárgy)-[:ANYAGA]->(a:Anyag)

OPTIONAL MATCH (f)-[:RENDELKEZIK]->(b:BeépítésiHely)
OPTIONAL MATCH (b)-[:KÖRNYEZŐ_ANYAGA]->(ka:Anyag)
OPTIONAL MATCH (b)-[:ELHELYEZÉS]->(el:Elhelyezés)

OPTIONAL MATCH (f)-[:RENDELKEZIK]->(g:BeépítésiGeometria)
OPTIONAL MATCH (g)-[:MEGKÖZELÍTÉSI_IRÁNYA]->(i:MegközelítésiIrány)

OPTIONAL MATCH (f)-[:RENDELKEZIK]->(v:VillamosCsatlakozásiKörnyezet)
OPTIONAL MATCH (f)-[:RENDELKEZIK]->(h:KörnyezetiFeltétel)

WITH f, c, a, ka, el, i, v, h

MATCH (k:Közelítéskapcsoló)
MATCH (k)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)

OPTIONAL MATCH (e)-[er:ÉRZÉKELHETI]->(a)
OPTIONAL MATCH (k)-[kt:KORREKCIÓS_TÉNYEZŐJE]->(a)

OPTIONAL MATCH (e)-[ker:ÉRZÉKELHETI]->(ka)
OPTIONAL MATCH (k)-[be:ELHELYEZHETŐ]->(:Elhelyezés {név: "süllyesztett"})

OPTIONAL MATCH (e)-[ir:MŰKÖDTETHETŐ]->(i)

OPTIONAL MATCH (e)-[:SZABVÁNYOS_CÉLTÁRGYA]->(sz:SzabványosCéltárgy)

WITH
    f,
    k,

    CASE
        WHEN er IS NULL THEN "Nem alkalmas"
        WHEN k.saMaxMm IS NULL THEN "Bizonytalan"
        WHEN kt.érték IS NOT NULL
             AND k.saMaxMm * kt.érték >= f.szükségesTávolságMm
            THEN "Alkalmas"
        WHEN kt.érték IS NOT NULL
             AND k.saMaxMm * kt.érték < f.szükségesTávolságMm
            THEN "Nem alkalmas"
        WHEN kt.érték IS NULL
             AND k.saMaxMm < f.szükségesTávolságMm
            THEN "Nem alkalmas"
        ELSE "Bizonytalan"
    END AS Távolság,

    CASE
        WHEN el.név = "kiálló" THEN "Alkalmas"
        WHEN ker IS NULL THEN "Alkalmas"
        WHEN be IS NOT NULL THEN "Alkalmas"
        WHEN el IS NULL THEN "Bizonytalan"
        ELSE "Nem alkalmas"
    END AS Beépítés,

    CASE
        WHEN i IS NULL THEN "Bizonytalan"
        WHEN ir IS NOT NULL THEN "Alkalmas"
        ELSE "Nem alkalmas"
    END AS Irány,

    CASE
        WHEN k.üzemiFeszültségMinV IS NOT NULL
             AND v.tápfeszültségV < k.üzemiFeszültségMinV
            THEN "Nem alkalmas"
        WHEN k.üzemiFeszültségMaxV IS NOT NULL
             AND v.tápfeszültségV > k.üzemiFeszültségMaxV
            THEN "Nem alkalmas"
        WHEN k.áramnem IS NOT NULL
             AND k.áramnem <> v.áramnem
            THEN "Nem alkalmas"
        WHEN k.vezetékszám = 2
             AND k.kikapcsoltÁramMa IS NOT NULL
             AND k.kikapcsoltÁramMa > v.plcMegengedettKikapcsoltÁramMa
            THEN "Nem alkalmas"
        WHEN k.üzemiFeszültségMinV IS NULL
             OR k.üzemiFeszültségMaxV IS NULL
             OR k.áramnem IS NULL
             OR k.vezetékszám IS NULL
             OR (
                 k.vezetékszám = 2
                 AND k.kikapcsoltÁramMa IS NULL
             )
            THEN "Bizonytalan"
        ELSE "Alkalmas"
    END AS Villamos,

    CASE
        WHEN c.sebességMps IS NULL
             AND f.osztástávolságMm IS NULL
            THEN "Alkalmas"
        WHEN c.sebességMps IS NULL
             OR f.osztástávolságMm IS NULL
            THEN "Bizonytalan"
        WHEN k.kapcsolásiFrekvenciaHz IS NULL
            THEN "Bizonytalan"
        WHEN k.kapcsolásiFrekvenciaHz >=
             1000.0 * c.sebességMps / f.osztástávolságMm
            THEN "Alkalmas"
        ELSE "Nem alkalmas"
    END AS Frekvencia,

    CASE
        WHEN a.név <> "acél" THEN "Bizonytalan"
        WHEN c.méretMm IS NULL
             OR k.snMm IS NULL
             OR k.átmérőMm IS NULL
             OR sz IS NULL
            THEN "Bizonytalan"
        WHEN c.méretMm >=
             CASE
                 WHEN k.átmérőMm >= 3 * k.snMm
                     THEN k.átmérőMm
                 ELSE 3 * k.snMm
             END
            THEN "Alkalmas"
        ELSE "Bizonytalan"
    END AS Céltárgyméret,

    CASE
        WHEN k.kimenetTípusa IS NULL THEN "Bizonytalan"
        WHEN k.kimenetTípusa = v.plcBemenetTípusa
             OR k.kimenetTípusa = "PNP/NPN"
            THEN "Alkalmas"
        ELSE "Nem alkalmas"
    END AS PLCBemenet,

    CASE
        WHEN k.csatlakozóMéret = "kábel"
            THEN "Nem alkalmas"
        WHEN k.csatlakozóMéret IS NOT NULL
             AND k.csatlakozóMéret <> v.csatlakozóMéret
            THEN "Nem alkalmas"
        WHEN k.csatlakozóKódolás IS NOT NULL
             AND k.csatlakozóKódolás <> v.csatlakozóKódolás
            THEN "Nem alkalmas"
        WHEN k.érintkezőkSzáma IS NOT NULL
             AND k.érintkezőkSzáma <> v.érintkezőkSzáma
            THEN "Nem alkalmas"
        WHEN k.csatlakozóMéret IS NULL
             OR k.csatlakozóKódolás IS NULL
             OR k.érintkezőkSzáma IS NULL
            THEN "Bizonytalan"
        ELSE "Alkalmas"
    END AS Csatlakozó,

    CASE
        WHEN k.hőmérsékletMinC IS NULL
             OR k.hőmérsékletMaxC IS NULL
             OR h.hőmérsékletMinC IS NULL
             OR h.hőmérsékletMaxC IS NULL
            THEN "Bizonytalan"
        WHEN k.hőmérsékletMinC <= h.hőmérsékletMinC
             AND k.hőmérsékletMaxC >= h.hőmérsékletMaxC
            THEN "Alkalmas"
        ELSE "Nem alkalmas"
    END AS Hőmérséklet

WITH
    f,
    k,
    [
        {nev: "távolság", itelet: Távolság},
        {nev: "beépítés", itelet: Beépítés},
        {nev: "irány", itelet: Irány},
        {nev: "villamos", itelet: Villamos},
        {nev: "frekvencia", itelet: Frekvencia},
        {nev: "céltárgyméret", itelet: Céltárgyméret},
        {nev: "PLC-bemenet", itelet: PLCBemenet},
        {nev: "csatlakozó", itelet: Csatlakozó},
        {nev: "hőmérséklet", itelet: Hőmérséklet}
    ] AS feltetelek

RETURN
    f.név AS Feladat,
    k.típuskód AS Kapcsoló,

    CASE
        WHEN "Nem alkalmas" IN [x IN feltetelek | x.itelet]
            THEN "Nem alkalmas"
        WHEN "Bizonytalan" IN [x IN feltetelek | x.itelet]
            THEN "Bizonytalan"
        ELSE "Alkalmas"
    END AS Minősítés,

    [
        x IN feltetelek
        WHERE x.itelet = "Nem alkalmas"
        | x.nev
    ] AS nemTeljesül,

    [
        x IN feltetelek
        WHERE x.itelet = "Bizonytalan"
        | x.nev
    ] AS Bizonytalan

ORDER BY Feladat, Minősítés, Kapcsoló