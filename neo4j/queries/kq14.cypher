// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 14. kompetenciakérdés (K, katalógus): Mely közelítéskapcsolók alkalmazhatók az adott kábelcsatlakozó felhasználásakor?
// Logika (Marcell, 2026-11-20): alkalmas, ha a csatlakozó mérete, kódolása és érintkezőszáma is egyezik a meglévő kábelével
// (szigorú szabály, az óvatossági elv szerint). Fix kábeles kapcsoló (csatlakozó nélkül): nem alkalmas.
// Ismert mismatch: nem alkalmas. Hiányzó adat: bizonytalan. Ellenőrizendő: 3 érintkezős dugó 4 érintkezős aljzatban (NAPLO).
// A meglévő kábel csatlakozóját az első sorban kell megadni.
WITH "M12" AS méret, "A" AS kódolás, 4 AS érintkezők
MATCH (k:Közelítéskapcsoló)
RETURN
  CASE
    WHEN k.csatlakozóMéret = "kábel" THEN "nem alkalmas"
    WHEN k.csatlakozóMéret IS NOT NULL AND k.csatlakozóMéret <> méret THEN "nem alkalmas"
    WHEN k.érintkezőkSzáma IS NOT NULL AND k.érintkezőkSzáma <> érintkezők THEN "nem alkalmas"
    WHEN k.csatlakozóKódolás IS NOT NULL AND k.csatlakozóKódolás <> kódolás THEN "nem alkalmas"
    WHEN k.csatlakozóMéret IS NULL OR k.érintkezőkSzáma IS NULL OR k.csatlakozóKódolás IS NULL THEN "bizonytalan"
    ELSE "alkalmas"
  END AS eredmény,
  k.típuskód AS kapcsoló, k.csatlakozóMéret AS csatlakozó, k.csatlakozóKódolás AS kód, k.érintkezőkSzáma AS érintkező,
  CASE
    WHEN k.csatlakozóMéret = "kábel" THEN "fix kábeles, nincs csatlakozója"
    WHEN k.csatlakozóMéret IS NOT NULL AND k.csatlakozóMéret <> méret THEN "más csatlakozóméret: " + k.csatlakozóMéret
    WHEN k.érintkezőkSzáma IS NOT NULL AND k.érintkezőkSzáma <> érintkezők THEN "más érintkezőszám: " + toString(k.érintkezőkSzáma)
    WHEN k.csatlakozóKódolás IS NOT NULL AND k.csatlakozóKódolás <> kódolás THEN "más kódolás: " + k.csatlakozóKódolás
    WHEN k.csatlakozóKódolás IS NULL THEN "nincs adat a kódolásról"
    WHEN k.csatlakozóMéret IS NULL OR k.érintkezőkSzáma IS NULL THEN "hiányzó csatlakozóadat"
    ELSE "méret, kódolás és érintkezőszám egyezik"
  END AS indoklás
ORDER BY eredmény, kapcsoló;
