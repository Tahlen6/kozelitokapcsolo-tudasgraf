
WITH 2.0 AS sebesseg, 5.0 AS osztastavolsag

WITH sebesseg,
     osztastavolsag,
     1000.0 * sebesseg / osztastavolsag AS szuksegesFrekvencia

MATCH (k:Közelítéskapcsoló)

RETURN
    k.`típuskód` AS Kapcsoló,
    k.kapcsolásiFrekvenciaHz AS KapcsolásiFrekvencia,
    szuksegesFrekvencia AS SzükségesFrekvencia,
    CASE
        WHEN k.kapcsolásiFrekvenciaHz IS NULL
            THEN "Bizonytalan"
        WHEN k.kapcsolásiFrekvenciaHz >= szuksegesFrekvencia
            THEN "Alkalmas"
        ELSE "Nem alkalmas"
    END AS Minősítés

ORDER BY Minősítés, Kapcsoló
