
WITH 2.0 AS szuksegesTavolsag

MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)

OPTIONAL MATCH (k)-[kt:KORREKCIÓS_TÉNYEZŐJE]->(a:Anyag)
WHERE toLower(a.`név`) = "alumínium"

OPTIONAL MATCH (e)-[:ÉRZÉKELHETI]->(anyag:Anyag)
WHERE toLower(anyag.`név`) = "alumínium"

WITH k, anyag,
     kt.`érték` AS tenyezo,
     k.saMaxMm AS sa,
     szuksegesTavolsag

WITH k, sa, tenyezo, szuksegesTavolsag,
     CASE
        WHEN anyag IS NULL THEN "Nem alkalmas"
        WHEN sa IS NULL THEN "Bizonytalan"
        WHEN tenyezo IS NOT NULL AND sa * tenyezo >= szuksegesTavolsag
            THEN "Alkalmas"
        WHEN tenyezo IS NOT NULL AND sa * tenyezo < szuksegesTavolsag
            THEN "Nem alkalmas"
        WHEN tenyezo IS NULL AND sa < szuksegesTavolsag
            THEN "Nem alkalmas"
        ELSE "Bizonytalan"
     END AS minosites

WITH k, minosites,
     sa * tenyezo - szuksegesTavolsag AS tartalek

WHERE minosites = "Alkalmas"

RETURN
    k.`típuskód` AS Kapcsoló,
    round(tartalek, 2) AS Tartalék_mm

ORDER BY tartalek DESC
