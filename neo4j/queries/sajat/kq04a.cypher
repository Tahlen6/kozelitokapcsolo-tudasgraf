
WITH "acél" AS kornyezetiAnyag,
     "süllyesztett" AS elhelyezes

MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)

OPTIONAL MATCH (e)-[:ÉRZÉKELHETI]->(a:Anyag)
WHERE toLower(a.`név`) = toLower(kornyezetiAnyag)

OPTIONAL MATCH (k)-[:ELHELYEZHETŐ]->(s:Elhelyezés)
WHERE s.`név` = "süllyesztett"

WITH k, e, a, s, kornyezetiAnyag, elhelyezes,
     a IS NOT NULL AS erzekeliAnyagot,
     s IS NOT NULL AS beepitheto

RETURN
    k.`típuskód` AS Kapcsoló,
    e.`név` AS ÉrzékelésiElv,
    kornyezetiAnyag AS KörnyezetiAnyag,
    elhelyezes AS Elhelyezés,
    CASE
        WHEN elhelyezes = "kiálló"
            THEN "Alkalmas"

        WHEN NOT erzekeliAnyagot
            THEN "Alkalmas"

        WHEN beepitheto
            THEN "Alkalmas"

        WHEN elhelyezes = "süllyesztett"
            THEN "Nem alkalmas"

        WHEN elhelyezes IS NULL
            THEN "Bizonytalan"

        ELSE "Bizonytalan"
    END AS Minősítés

ORDER BY Minősítés, Kapcsoló
