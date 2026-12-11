// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 8. kompetenciakérdés: A követelményeknek megfelelő közelítéskapcsolók közül melyek részesíthetők előnyben meghatározott kiválasztási szempontok alapján?
// Szempont (Marcell, 2026-11-22, NAPLO): a tartalék = sₐ · k − szükséges távolság (mm), a nagyobb a jobb.
// Egy feladaton belül a különbség és az arány (sₐ · k / szükséges) ugyanazt a sorrendet adja, a mm könnyebben olvasható.
// Csak az alkalmas kapcsolókat rangsorolja, a 3. kérdés szabálya szerint (az elv érzékeli az anyagot, van tényező,
// és sₐ · k legalább a szükséges távolság). A bizonytalan és a nem alkalmas kapcsoló nem kap helyezést.
// Próbabemenet (Marcell, 2026-11-22): alumínium, 2 mm, mert itt az sₙ szerinti sorrend eltér a tartalék szerintitől.
// Az esettanulmányban feladatonként legfeljebb egy kapcsoló alkalmas, ott a rangsor nem mutat különbséget.
WITH "alumínium" AS anyag, 2.0 AS szükségesMm
MATCH (k:Közelítéskapcsoló)-[:ÉRZÉKELÉSI_ELVE]->(e:ÉrzékelésiElv), (a:Anyag {név: anyag})
MATCH (k)-[t:KORREKCIÓS_TÉNYEZŐJE]->(a)
WHERE k.saMaxMm IS NOT NULL
  AND EXISTS { (e)-[:EGY_FAJTÁJA*0..]->(:ÉrzékelésiElv)-[:ÉRZÉKELHETI]->(a) }
  AND k.saMaxMm * t.érték >= szükségesMm
WITH k, e, t.érték AS kt, szükségesMm, round(k.saMaxMm * t.érték, 2) AS saSzorKMm
WITH k, e, kt, saSzorKMm, round(saSzorKMm - szükségesMm, 2) AS tartalékMm
ORDER BY tartalékMm DESC, k.típuskód
WITH collect({kapcsoló: k.típuskód, elv: e.név, snMm: k.snMm, saMm: k.saMaxMm, tényező: kt, saSzorKMm: saSzorKMm, tartalékMm: tartalékMm}) AS sorok
UNWIND range(0, size(sorok) - 1) AS i
RETURN i + 1 AS helyezés, sorok[i].kapcsoló AS kapcsoló, sorok[i].elv AS elv, sorok[i].snMm AS snMm, sorok[i].saMm AS saMm,
       sorok[i].tényező AS tényező, sorok[i].saSzorKMm AS saSzorKMm, sorok[i].tartalékMm AS tartalékMm
ORDER BY helyezés;
