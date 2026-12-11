WITH "PNP" AS bemenetTipusa
MATCH (k:Közelítéskapcsoló)
RETURN
    k.`típuskód` AS Kapcsoló,
    k.kimenetTípusa AS KimenetTípusa,
    CASE
        WHEN k.kimenetTípusa IS NULL
            THEN "Bizonytalan"
        WHEN k.kimenetTípusa = bemenetTipusa
          OR k.kimenetTípusa = "PNP/NPN"
            THEN "Alkalmas"
        WHEN k.kimenetTípusa <> bemenetTipusa
            THEN "Nem alkalmas"
        ELSE "Bizonytalan"
    END AS Minősítés
ORDER BY Minősítés, Kapcsoló