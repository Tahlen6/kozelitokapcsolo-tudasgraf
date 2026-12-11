// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 9. kompetenciakérdés (Fs): Mely közelítéskapcsolók alkalmasak a céltárgy mérete és geometriai jellemzői mellett történő megbízható érzékelésre?
// Logika (Marcell, 2026-11-22, NAPLO):
//   a szabványos céltárgy oldalhossza = az érzékelőfelületbe írt kör átmérője vagy 3 sₙ, a nagyobb [SZ, 9.3.2.1.2. pont, 56–57. o.],
//   az írt kör helyett a házátmérő (óvatos közelítés: legfeljebb feleslegesen ad bizonytalant, tévesen soha nem ad alkalmast),
//   alkalmas:    a céltárgy acél, és legalább akkora, mint a szabványos céltárgy (a gyártó ezen méri a távolságot),
//   bizonytalan: a céltárgy kisebb a szabványosnál (a távolság csökken, a mértéke nem ismert),
//                vagy nagyobb, de nem acél (az Omron E2EC adatlap 4. o. grafikonja szerint a nem vas fémeknél
//                a nagyobb céltárgynál is csökkenhet a távolság), vagy hiányzik az adat.
// Nem alkalmas választ ez a kérdés nem ad. Vasnak csak az acél számít (a rozsdamentes acélhoz más görbe tartozik).
// A vastagságot és az alakot a modell nem kezeli (kimondott korlát).
// A céltárgy anyagát és kisebbik oldalhosszát az első sorban kell megadni.
WITH "acél" AS anyag, 20.0 AS oldalMm, ["acél"] AS vasAnyagok
MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv)
WITH k, e, anyag, oldalMm, vasAnyagok,
     EXISTS { (e)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:SZABVÁNYOS_CÉLTÁRGYA]->(:SzabványosCéltárgy) } AS vanSzabványos
WITH k, e, anyag, oldalMm, vasAnyagok, vanSzabványos,
     CASE
       WHEN NOT vanSzabványos OR k.snMm IS NULL OR k.átmérőMm IS NULL THEN null
       WHEN k.átmérőMm > 3 * k.snMm THEN k.átmérőMm
       ELSE 3 * k.snMm
     END AS szabványosMm
RETURN
  CASE
    WHEN szabványosMm IS NULL THEN "bizonytalan"
    WHEN oldalMm < szabványosMm THEN "bizonytalan"
    WHEN NOT anyag IN vasAnyagok THEN "bizonytalan"
    ELSE "alkalmas"
  END AS eredmény,
  k.típuskód AS kapcsoló, e.név AS elv, k.snMm AS snMm, k.átmérőMm AS házMm, szabványosMm,
  CASE
    WHEN NOT vanSzabványos THEN "az elvhez nincs szabványos céltárgy a modellben"
    WHEN szabványosMm IS NULL THEN "hiányzik az sₙ vagy a házátmérő"
    WHEN oldalMm < szabványosMm THEN "a céltárgy (" + toString(oldalMm) + " mm) kisebb a szabványosnál (" + toString(szabványosMm) + " mm), a távolság csökken, a mértéke nem ismert"
    WHEN NOT anyag IN vasAnyagok THEN "a céltárgy nem acél (" + anyag + "), a nagyobb céltárgynál is csökkenhet a távolság"
    ELSE "acél céltárgy, legalább akkora (" + toString(oldalMm) + " mm), mint a szabványos (" + toString(szabványosMm) + " mm)"
  END AS indoklás
ORDER BY eredmény, kapcsoló;
