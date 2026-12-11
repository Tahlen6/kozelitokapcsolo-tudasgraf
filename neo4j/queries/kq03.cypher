// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 3. kompetenciakérdés: Mely közelítéskapcsolók alkalmasak a céltárgy meghatározott távolságból történő megbízható érzékelésére?
// Logika (Marcell, 2026-11-19, NAPLO):
//   alkalmas:     az elve érzékeli a céltárgy anyagát, van korrekciós tényezője erre az anyagra, és sₐ · k ≥ a szükséges távolság,
//   nem alkalmas: az elve nem érzékeli az anyagot, vagy van tényező, de sₐ · k kisebb,
//   bizonytalan:  az elve érzékeli, de hiányzik a tényező (vagy az sₐ), és az sₐ önmagában eléri a szükséges távolságot.
// Finomítás (Marcell, 2026-11-20, a kézi ellenőrzésből): ha nincs tényező, de már az sₐ is kisebb a szükséges távolságnál,
// akkor nem alkalmas, mert a tényező legfeljebb 1 (az adatkészletben mind a 63 tényező 0,2 és 1,0 közé esik).
// Az sₐ azért, mert a kérdés megbízható érzékelést kér [SZ, 3.3.1.7. pont, 21. o.]. A k = 1 adat, nem adathiány.
// Munkaváltozat: a bemenetet (anyag, távolság) most az első sorban kell megadni, az esettanulmányban az
// Érzékelési feladatból és a levezetett Távolsági követelményből jön majd (02-szabalyok.md, kétlépéses megvalósítás).
// Nyitott, mint a kq02-nél: az EGY_FAJTÁJA-öröklés (fotoelektromos típusok).
WITH "alumínium" AS anyag, 8.0 AS szükségesMm
MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv), (a:Anyag {név: anyag})
OPTIONAL MATCH (k)-[t:KORREKCIÓS_TÉNYEZŐJE]->(a)
WITH k, e, a, szükségesMm, t.érték AS kt, EXISTS { (e)-[:ÉRZÉKELHETI]->(a) } AS érzékeli
WITH k, e, a, szükségesMm, kt, érzékeli,
     CASE WHEN kt IS NULL OR k.saMaxMm IS NULL THEN null ELSE round(k.saMaxMm * kt, 2) END AS tényMm
RETURN
  CASE
    WHEN NOT érzékeli THEN "nem alkalmas"
    WHEN kt IS NULL AND k.saMaxMm IS NOT NULL AND k.saMaxMm < szükségesMm THEN "nem alkalmas"
    WHEN tényMm IS NULL THEN "bizonytalan"
    WHEN tényMm >= szükségesMm THEN "alkalmas"
    ELSE "nem alkalmas"
  END AS eredmény,
  k.típuskód AS kapcsoló, e.név AS elv, k.saMaxMm AS saMm, kt AS tényező, tényMm AS saSzorKMm,
  CASE
    WHEN NOT érzékeli THEN "az elv (" + e.név + ") nem érzékeli: " + a.név
    WHEN kt IS NULL AND k.saMaxMm IS NOT NULL AND k.saMaxMm < szükségesMm THEN "sₐ = " + toString(k.saMaxMm) + " mm < " + toString(szükségesMm) + " mm, tényező nélkül sem éri el (k ≤ 1)"
    WHEN kt IS NULL THEN "nincs korrekciós tényező erre az anyagra: " + a.név
    WHEN k.saMaxMm IS NULL THEN "nincs sₐ-adat"
    WHEN tényMm >= szükségesMm THEN "sₐ · k = " + toString(tényMm) + " mm ≥ " + toString(szükségesMm) + " mm"
    ELSE "sₐ · k = " + toString(tényMm) + " mm < " + toString(szükségesMm) + " mm"
  END AS indoklás
ORDER BY eredmény, kapcsoló;
