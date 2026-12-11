// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// 5. kompetenciakérdés (F): Mely közelítéskapcsolók alkalmazhatók az adott tápfeszültség és a PLC-bemenet adott kikapcsolt állapotú áramhatára mellett?
// Logika (Marcell, 2026-11-20): (1) alkalmas, ha a tápfeszültség a kapcsoló üzemi feszültségtartományán belül van
// (és az áramnem egyezik), (2) kétvezetékes kapcsolónál a kikapcsolt állapotú áram nem nagyobb a PLC-bemenet határánál,
// háromvezetékesnél ez nem számít [SZ, 3.4.5.1. pont, 23. o.]. Hiányzó adat: bizonytalan. A 13. kérdés F-párja.
// A tápfeszültséget, az áramnemet és a PLC-határt az első sorban kell megadni.
WITH 24.0 AS tápV, "DC" AS áramnem, 1.5 AS plcHatárMa
MATCH (k:Közelítéskapcsoló)
WITH k, tápV, áramnem, plcHatárMa,
     (k.üzemiFeszültségMinV IS NULL OR k.üzemiFeszültségMaxV IS NULL OR k.áramnem IS NULL OR k.vezetékszám IS NULL) AS hiányzik,
     (k.vezetékszám = 2 AND k.kikapcsoltÁramMa IS NULL) AS hiányzikÁram
RETURN
  CASE
    WHEN hiányzik THEN "bizonytalan"
    WHEN tápV < k.üzemiFeszültségMinV OR tápV > k.üzemiFeszültségMaxV OR NOT k.áramnem CONTAINS áramnem THEN "nem alkalmas"
    WHEN hiányzikÁram THEN "bizonytalan"
    WHEN k.vezetékszám = 2 AND k.kikapcsoltÁramMa > plcHatárMa THEN "nem alkalmas"
    ELSE "alkalmas"
  END AS eredmény,
  k.típuskód AS kapcsoló, k.üzemiFeszültségMinV AS minV, k.üzemiFeszültségMaxV AS maxV,
  k.vezetékszám AS vezeték, k.kikapcsoltÁramMa AS kikapcsoltMa,
  CASE
    WHEN hiányzik THEN "hiányzó villamos adat"
    WHEN tápV < k.üzemiFeszültségMinV OR tápV > k.üzemiFeszültségMaxV THEN "a tápfeszültség a tartományon kívül esik"
    WHEN NOT k.áramnem CONTAINS áramnem THEN "más áramnem"
    WHEN hiányzikÁram THEN "kétvezetékes, de nincs adat a kikapcsolt állapotú áramról"
    WHEN k.vezetékszám = 2 AND k.kikapcsoltÁramMa > plcHatárMa THEN "kétvezetékes: " + toString(k.kikapcsoltÁramMa) + " mA > " + toString(plcHatárMa) + " mA"
    WHEN k.vezetékszám = 2 THEN "kétvezetékes: " + toString(k.kikapcsoltÁramMa) + " mA ≤ " + toString(plcHatárMa) + " mA"
    ELSE "a tápfeszültség megfelel, nem kétvezetékes"
  END AS indoklás
ORDER BY eredmény, kapcsoló;
