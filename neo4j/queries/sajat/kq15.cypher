
MATCH (k:Közelítéskapcsoló)

RETURN
    k.`típuskód` AS Kapcsoló,
    k.hőmérsékletMinC AS Minimum,
    k.hőmérsékletMaxC AS Maximum,
    CASE
        WHEN k.hőmérsékletMinC IS NULL
          OR k.hőmérsékletMaxC IS NULL
            THEN "Bizonytalan"
        WHEN k.hőmérsékletMinC <= -10
          AND k.hőmérsékletMaxC >= 60
            THEN "Alkalmas"
        ELSE "Nem alkalmas"
    END AS Minősítés

ORDER BY Minősítés, Kapcsoló
