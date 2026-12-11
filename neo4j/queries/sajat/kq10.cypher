
WITH "tengelyirányú" AS bemenetiIrany

MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)

OPTIONAL MATCH (e)-[:MŰKÖDTETHETŐ]->(i:MegközelítésiIrány)
WHERE i.`név` = bemenetiIrany

RETURN
    k.`típuskód` AS Kapcsoló,
    e.`név` AS ÉrzékelésiElv,
    bemenetiIrany AS BemenetiIrány,
    CASE
        WHEN bemenetiIrany IS NULL
            THEN "Bizonytalan"
        WHEN i IS NOT NULL
            THEN "Alkalmas"
        ELSE "Nem alkalmas"
    END AS Minősítés

ORDER BY Minősítés, Kapcsoló
