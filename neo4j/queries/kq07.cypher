// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 7. kompetenciakérdés (Fs): Mely közelítéskapcsolók képesek a céltárgyat az adott sebesség és a céltárgyak egymás közti távolsága mellett megbízhatóan érzékelni?
// Logika (Marcell, 2026-11-20): a szükséges kapcsolási frekvencia f = 1000 · v / d (v m/s-ban, d mm-ben, az 1000 az átváltás,
// hibalista Á9, NAPLO 2026-11-15), és alkalmas, ha a kapcsoló kapcsolási frekvenciája magasabb vagy egyenlő ennél.
// Hiányzó adat: bizonytalan. A sebességet és az osztástávolságot az első sorban kell megadni.
WITH 2.0 AS sebességMps, 5.0 AS osztástávolságMm
WITH 1000.0 * sebességMps / osztástávolságMm AS szükségesHz
MATCH (k:Közelítéskapcsoló)
RETURN
  CASE
    WHEN k.kapcsolásiFrekvenciaHz IS NULL THEN "bizonytalan"
    WHEN k.kapcsolásiFrekvenciaHz >= szükségesHz THEN "alkalmas"
    ELSE "nem alkalmas"
  END AS eredmény,
  k.típuskód AS kapcsoló, k.kapcsolásiFrekvenciaHz AS frekvenciaHz, szükségesHz,
  CASE
    WHEN k.kapcsolásiFrekvenciaHz IS NULL THEN "nincs adat a kapcsolási frekvenciáról"
    WHEN k.kapcsolásiFrekvenciaHz >= szükségesHz THEN toString(k.kapcsolásiFrekvenciaHz) + " Hz ≥ " + toString(szükségesHz) + " Hz"
    ELSE toString(k.kapcsolásiFrekvenciaHz) + " Hz < " + toString(szükségesHz) + " Hz"
  END AS indoklás
ORDER BY eredmény, kapcsoló;
