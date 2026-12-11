
WITH 24 AS tapfeszultseg,
     "DC" AS elvartAramnem,
     1.5 AS plcHatar

MATCH (k:Közelítéskapcsoló)

WITH k, tapfeszultseg, elvartAramnem, plcHatar,
     CASE
        // 1. Ismert eltérések vizsgálata
        WHEN k.üzemiFeszültségMinV IS NOT NULL
          AND tapfeszultseg < k.üzemiFeszültségMinV
            THEN "Nem alkalmas"

        WHEN k.üzemiFeszültségMaxV IS NOT NULL
          AND tapfeszultseg > k.üzemiFeszültségMaxV
            THEN "Nem alkalmas"

        WHEN k.áramnem IS NOT NULL
          AND k.áramnem <> elvartAramnem
            THEN "Nem alkalmas"

        WHEN k.vezetékszám = 2
          AND k.kikapcsoltÁramMa IS NOT NULL
          AND k.kikapcsoltÁramMa > plcHatar
            THEN "Nem alkalmas"

        // 2. Hiányzó, szükséges adatok vizsgálata
        WHEN k.üzemiFeszültségMinV IS NULL
          OR k.üzemiFeszültségMaxV IS NULL
          OR k.áramnem IS NULL
          OR k.vezetékszám IS NULL
            THEN "Bizonytalan"

        WHEN k.vezetékszám = 2
          AND k.kikapcsoltÁramMa IS NULL
            THEN "Bizonytalan"

        // 3. Minden feltétel teljesül
        ELSE "Alkalmas"
     END AS Minősítés

RETURN
    k.`típuskód` AS Kapcsoló,
    k.üzemiFeszültségMinV AS FeszültségMin,
    k.üzemiFeszültségMaxV AS FeszültségMax,
    k.áramnem AS Áramnem,
    k.vezetékszám AS Vezetékszám,
    k.kikapcsoltÁramMa AS KikapcsoltÁram,
    plcHatar AS PLCHatár,
    Minősítés

ORDER BY Minősítés, Kapcsoló
