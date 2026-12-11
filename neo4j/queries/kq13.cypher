// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 13. kompetenciakérdés (K, katalógus): Mely közelítéskapcsolók alkalmazhatók adott típusú PLC-bemenet csatlakoztatásához?
// Logika (Marcell, 2026-11-20): alkalmas, ha a kapcsoló kimenete PNP vagy PNP/NPN típusú (PNP-bemenetnél),
// mert a PNP/NPN kimenet mindkét bemenettípusnak megfelel (3. értelmezési döntés, 2026-11-17).
// Hiányzó adat: bizonytalan (a 2026-11-17-i általános szabály). Az 5. kérdés K-párja.
// A PLC-bemenet típusát az első sorban kell megadni ("PNP" vagy "NPN").
WITH "PNP" AS bemenet
MATCH (k:Közelítéskapcsoló)
RETURN
  CASE
    WHEN k.kimenetTípusa IS NULL THEN "bizonytalan"
    WHEN k.kimenetTípusa = bemenet OR k.kimenetTípusa = "PNP/NPN" THEN "alkalmas"
    ELSE "nem alkalmas"
  END AS eredmény,
  k.típuskód AS kapcsoló, k.kimenetTípusa AS kimenet,
  CASE
    WHEN k.kimenetTípusa IS NULL THEN "nincs adat a kimenet típusáról"
    WHEN k.kimenetTípusa = "PNP/NPN" THEN "a PNP/NPN kimenet mindkét bemenettípusnak megfelel"
    WHEN k.kimenetTípusa = bemenet THEN "a kimenet típusa egyezik a bemenetével"
    ELSE "a kimenet (" + k.kimenetTípusa + ") nem illik a " + bemenet + "-bemenethez"
  END AS indoklás
ORDER BY eredmény, kapcsoló;
