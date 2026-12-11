
WITH "acél" AS celTargyAnyaga,
     20.0 AS celTargyOldalhossza

MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)
OPTIONAL MATCH (e)-[:SZABVÁNYOS_CÉLTÁRGYA]->(c:SzabványosCéltárgy)

WITH k, e, c, celTargyAnyaga, celTargyOldalhossza,
     CASE
        WHEN k.snMm IS NULL OR k.átmérőMm IS NULL OR c IS NULL
            THEN null
        WHEN k.átmérőMm >= 3 * k.snMm
            THEN k.átmérőMm
        ELSE 3 * k.snMm
     END AS szabvanyosOldalhossz

RETURN
    k.`típuskód` AS Kapcsoló,
    celTargyAnyaga AS CéltárgyAnyaga,
    celTargyOldalhossza AS CéltárgyOldalhossza,
    szabvanyosOldalhossz AS SzabványosOldalhossz,
    CASE
        WHEN celTargyAnyaga <> "acél"
            THEN "Bizonytalan"
        WHEN szabvanyosOldalhossz IS NULL
            THEN "Bizonytalan"
        WHEN celTargyOldalhossza >= szabvanyosOldalhossz
            THEN "Alkalmas"
        ELSE "Bizonytalan"
    END AS Minősítés

ORDER BY Minősítés, Kapcsoló
