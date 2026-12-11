
MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)

OPTIONAL MATCH (e)-[:ÉRZÉKELHETI]->(a:Anyag)
WHERE toLower(a.`név`) = "pvc"

RETURN
    k.`típuskód` AS Kapcsoló,
    e.`név` AS ÉrzékelésiElv,
    CASE
        WHEN a IS NOT NULL THEN "Alkalmas"
        ELSE "Nem alkalmas"
    END AS Minősítés

ORDER BY Minősítés, Kapcsoló
