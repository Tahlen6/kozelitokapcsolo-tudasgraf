
MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)

OPTIONAL MATCH (k)-[kt:KORREKCIÓS_TÉNYEZŐJE]->(a:Anyag)
WHERE toLower(a.`név`) = "alumínium"

OPTIONAL MATCH (e)-[:ÉRZÉKELHETI]->(anyag:Anyag)
WHERE toLower(anyag.`név`) = "alumínium"

WITH k, e, kt, anyag,
     kt.`érték` AS tenyezo,
     k.saMaxMm AS sa

RETURN
    k.`típuskód` AS Kapcsoló,
    CASE
        WHEN anyag IS NULL THEN "Nem alkalmas"
        WHEN sa IS NULL THEN "Bizonytalan"
        WHEN tenyezo IS NOT NULL AND sa * tenyezo >= 8
            THEN "Alkalmas"
        WHEN tenyezo IS NOT NULL AND sa * tenyezo < 8
            THEN "Nem alkalmas"
        WHEN tenyezo IS NULL AND sa < 8
            THEN "Nem alkalmas"
        ELSE "Bizonytalan"
    END AS Minősítés

ORDER BY Minősítés, Kapcsoló
