// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 15. kompetenciakérdés (K, katalógus): Mely közelítéskapcsolók alkalmazhatók adott környezeti hőmérséklet-tartományban?
// Logika (Marcell, 2026-11-20): alkalmas, ha a kapcsoló minimuma nem magasabb a cella minimumánál, és a maximuma
// nem alacsonyabb a cella maximumánál. Hiányzó hőmérsékleti adat: bizonytalan (a 2026-11-17-i általános szabály).
// Kontrollkérdés: a paraméteralapú kereső hőmérsékletszűrője (SICK: Ambient operation temp. min/max) ugyanezt tudja.
// A cella tartományát az első sorban kell megadni.
WITH -10.0 AS cellaMinC, 60.0 AS cellaMaxC
MATCH (k:Közelítéskapcsoló)
RETURN
  CASE
    WHEN k.hőmérsékletMinC IS NULL OR k.hőmérsékletMaxC IS NULL THEN "bizonytalan"
    WHEN k.hőmérsékletMinC <= cellaMinC AND k.hőmérsékletMaxC >= cellaMaxC THEN "alkalmas"
    ELSE "nem alkalmas"
  END AS eredmény,
  k.típuskód AS kapcsoló, k.hőmérsékletMinC AS minC, k.hőmérsékletMaxC AS maxC,
  CASE
    WHEN k.hőmérsékletMinC IS NULL OR k.hőmérsékletMaxC IS NULL THEN "nincs hőmérsékleti adat"
    WHEN k.hőmérsékletMinC > cellaMinC THEN "a kapcsoló minimuma (" + toString(k.hőmérsékletMinC) + " °C) magasabb a cella minimumánál"
    WHEN k.hőmérsékletMaxC < cellaMaxC THEN "a kapcsoló maximuma (" + toString(k.hőmérsékletMaxC) + " °C) alacsonyabb a cella maximumánál"
    ELSE "a cella tartománya a kapcsolóén belül van"
  END AS indoklás
ORDER BY eredmény, kapcsoló;
