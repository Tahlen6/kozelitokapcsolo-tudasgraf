
WITH "vízsugaras mosás" AS tisztitasiMod

MATCH (k:Közelítéskapcsoló)

OPTIONAL MATCH (k)-[:VÉDETTSÉGE]->(v:VédettségiFokozat)
              <-[:ELFOGADJA]-(t:TisztításiMód)
WHERE t.`megnevezés` = tisztitasiMod

WITH k, count(v) AS egyezoFokozatok

RETURN
    k.`típuskód` AS Kapcsoló,
    CASE
        WHEN egyezoFokozatok > 0
            THEN "Alkalmas"
        ELSE "Bizonytalan"
    END AS Minősítés

ORDER BY Minősítés, Kapcsoló
