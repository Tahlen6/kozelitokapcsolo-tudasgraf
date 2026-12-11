
WITH "M12" AS elvartMeret,
     "A" AS elvartKodolas,
     4 AS elvartErintkezok

MATCH (k:Közelítéskapcsoló)

WITH k, elvartMeret, elvartKodolas, elvartErintkezok,
     CASE
        WHEN k.csatlakozóMéret = "kábel"
            THEN "Nem alkalmas"

        WHEN k.csatlakozóMéret IS NOT NULL
          AND k.csatlakozóMéret <> elvartMeret
            THEN "Nem alkalmas"

        WHEN k.csatlakozóKódolás IS NOT NULL
          AND k.csatlakozóKódolás <> elvartKodolas
            THEN "Nem alkalmas"

        WHEN k.érintkezőkSzáma IS NOT NULL
          AND k.érintkezőkSzáma <> elvartErintkezok
            THEN "Nem alkalmas"

        WHEN k.csatlakozóMéret IS NULL
          OR k.csatlakozóKódolás IS NULL
          OR k.érintkezőkSzáma IS NULL
            THEN "Bizonytalan"

        ELSE "Alkalmas"
     END AS Minősítés

RETURN
    k.`típuskód` AS Kapcsoló,
    k.csatlakozóMéret AS CsatlakozóMéret,
    k.csatlakozóKódolás AS Kódolás,
    k.érintkezőkSzáma AS ÉrintkezőkSzáma,
    Minősítés

ORDER BY Minősítés, Kapcsoló
