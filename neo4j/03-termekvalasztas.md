> [AI3] Az asszisztens (Claude) által írt munkadokumentum; részletek: README.md

# A termékek kiválasztása – terv

Készült: 2026-11-15. A döntések Marcellé (`NAPLO.md`), a leírást Claude vezeti.

## Cél

A 12–15 termék **tesztkészlet**: a 8. fejezetben a kompetenciakérdéseken mérjük, hogy a tudásgráf pontosabb-e a paraméteralapú keresőnél ugyanazokon az adatokon. Ezért minden kérdésre legyen megfelelő és nem megfelelő kapcsoló, és ahol lehet, „bizonytalan” eredményt adó is.

## Arány és gyártók

- **Arány:** kb. 9 induktív + 5 kapacitív (Marcell, 2026-11-15; ha az adatok indokolják, módosítható). Ok: a szabályok többsége (korrekciós tényező, beépíthetőség) az induktív kapcsolókon tesztelhető; a kapacitív főleg a nem fém céltárgyhoz és a permittivitáshoz kell.
- **Gyártók (Marcell, 2026-11-15):** **ifm** és **SICK** (fő gyártók), kiegészítésként **Omron**; összesen három gyártó; mindkettő számokkal adja meg a korrekciós tényezőt, a SICK az sₐ-t is („Safe sensing range Sa”). Az **Omron** kiegészítés a C) esethez: a kétvezetékes E2EC modellek szivárgóárama „0.8 mA max.”; anyagtényezőt csak grafikonon ad, ezért náluk az alumíniumos kérdés „bizonytalan” lesz, és így a „bizonytalan” ág valódi adaton fut. Részletek: `forrasok/gyartoi-adatok.md`.

## Kulcsesetek (Marcell, 2026-11-15)

Ahol a feltevés szerint a paraméteralapú kereső téved, a tudásgráf nem:

| Eset | Kérdés, csoport | A paraméteralapú kereső | A tudásgráf |
|---|---|---|---|
| A) alumínium céltárgy | 3., Fs | sₙ-re szűr, és alumíniumra túl kis távolságú kapcsolót is visszaad | sₐ · k(alumínium) ≥ szükséges távolság |
| B) süllyesztés acélba | 4., Fk | nincs „környező anyag” mezője, nem beépíthető kapcsolót is visszaad | levezeti, hogy beépíthető kapcsoló kell |
| C) kétvezetékes kapcsoló a PLC-n | 5., Fk | nem tudja, hogy a kikapcsolt állapotú áram csak kétvezetékesnél számít | csak kétvezetékesnél veti össze a PLC-bemenet határával |

**Kontroll:** a K-kérdések (13., 14., 15.), ahol a két rendszernek egyformán kell teljesítenie.

## Miben különbözzenek a kapcsolók

| Kérdés | A kapcsolók között legyen… |
|---|---|
| 2., 3. | kis és nagy sₙ; korrekciós tényező alumíniumra; olyan anyag, amelyre egy adatlap nem ad tényezőt (→ bizonytalan); kapacitív a nem fém céltárgyhoz |
| 4. | beépíthető és nem beépíthető; többféle méret (például M8, M12, M18) |
| 5. | kétvezetékes és háromvezetékes; kétvezetékesnél a kikapcsolt állapotú áram adata |
| 6. | eltérő IP-kódok (például IP67, IP69K) |
| 7. | kicsi és nagy kapcsolási frekvencia |
| 13., 14., 15. | PNP és NPN; M8-as és M12-es csatlakozó; eltérő hőmérséklet-tartomány |

**Külső tudás:** a 6. kérdéshez kell, hogy melyik tisztítási mód melyik IP-kódot fogadja el (R14). Ez nem az adatlapon van; az esettanulmányban a felhasználó (Marcell) adja meg, és a dolgozatban ki kell mondani.

## Adatok

A termékadatok CSV-ben kerülnek a `neo4j/data/` mappába, minden sorhoz forrással (az adatlap URL-je vagy fájlja és a dátum), a `01-sema.md` tulajdonságnevei szerint.

## A kiválasztott 15 termék (2026-11-16)

Az adatokat Claude vette át a hivatalos gyártói oldalakról és adatlapokról (`CLAUDE.md`, 7. szabály, 2026-11-16); a CSV-k: `neo4j/data/kapcsolok.csv`, `neo4j/data/korrekcios_tenyezok.csv`. **Mintaellenőrzés (Marcell, 2026-11-17):** az IME30-38NPOZC0S, az IG5954 és a KG5043 adatai a gyártói oldalakkal egyeznek.

| Szerep | Termék | Gyártó | Lényeg | Adatlap |
|---|---|---|---|---|
| I1 | IF5997 | ifm | M12, süllyeszthető, NPN, sₐ 3,24 mm, Al 0,4 | [link](https://www.ifm.com/hu/en/product/IF5997) |
| I2 | IME12-04BPSZW2S | SICK | az IF5997 ikerpárja, PNP, Al kb. 0,45 | [link](https://www.sick.com/de/en/catalog/products/detection-sensors/inductive-proximity-sensors/ime/ime12-04bpszw2s/p/p228476) |
| I3, I8 | IME30-38NPOZC0S | SICK | M30, nem süllyeszthető, sₐ 30,78 mm, Al kb. 0,44 (A: megfelel), 100 Hz | [link](https://www.sick.com/de/en/catalog/products/detection-sensors/inductive-proximity-sensors/ime/ime30-38npozc0s/p/p375992) |
| I4 | IGS204 | ifm | M18, süllyeszthető, PNP, M12-es csatlakozó | [link](https://www.ifm.com/hu/en/product/IGS204) |
| I5 | IME08-02BPSZT0S | SICK | M8, M8-as csatlakozó, 4000 Hz | [link](https://www.sick.com/de/en/catalog/products/detection-sensors/inductive-proximity-sensors/ime/ime08-02bpszt0s/p/p228386) |
| I6 | IG5954 | ifm | kétvezetékes, szivárgóáram ≤ 1 mA, PNP/NPN | [link](https://www.ifm.com/hu/en/product/IG5954) |
| I7 | IFT240 | ifm | rozsdamentes, IP68/IP69K, 0–100 °C | [link](https://www.ifm.com/hu/en/product/IFT240) |
| (I8 helyett) | IES204 | ifm | minden fémre 1-es tényező, öt IP-kód, −40 – +85 °C | [link](https://www.ifm.com/hu/en/product/IES204) |
| I9 | E2EC-C1R5D1 | Omron | kétvezetékes, szivárgóáram ≤ 0,8 mA, anyagtényező csak grafikonon | [link](../forrasok/adatlapok/Omron_E2EC_DS_E_9_3.pdf) |
| I10 | IIW204 | ifm | M30, süllyeszthető, minden fémre 1-es tényező: A) második megfelelő eset, más mechanizmussal (12,15 · 1 ≥ 8) | [link](https://www.ifm.com/hu/en/product/IIW204) |
| C1 | CM18-08BPP-EC1 | SICK | kapacitív, süllyeszthető, IP67/68/69K, anyagtényezők (víz, PVC, olaj, üveg, kerámia, alkohol, fa) | [link](https://www.sick.com/de/en/catalog/products/detection-sensors/capacitive-proximity-sensors/cm/cm18-08bpp-ec1/p/p411246) |
| C2 | CM18-12NNP-EC1 | SICK | kapacitív, nem süllyeszthető, NPN | [link](https://www.sick.com/de/en/catalog/products/detection-sensors/capacitive-proximity-sensors/cm/cm18-12nnp-ec1/p/p411252) |
| C3 | KG5043 | ifm | kapacitív, más PVC-tényező (0,2), mint a SICK-é (0,4) | [link](https://www.ifm.com/hu/en/product/KG5043) |
| C4 | KI5083 | ifm | kapacitív M30, nincs működési távolság és anyagtényező, 10 Hz | [link](https://www.ifm.com/hu/en/product/KI5083) |
| C5 | KG5065 | ifm | kapacitív, automatikus PNP/NPN, nincs működési távolság | [link](https://www.ifm.com/hu/en/product/KG5065) |

**Lefedettség:** A) két megfelelő, két gyártótól és két mechanizmussal (SICK IME30-38NPOZC0S: nagy sₐ; ifm IIW204: 1-es tényező) és több nem megfelelő, köztük az 1-es tényezős, de kis sₐ-jú IES204; B) kilenc süllyeszthető és hat nem süllyeszthető; C) két kétvezetékes eltérő szivárgóárammal; 13. NPN, PNP és PNP/NPN; 14. M8, M12 és kábel; 15. öt különböző hőmérséklet-tartomány; 6. négy IP69K-s; 7. 10 Hz-től 4000 Hz-ig.

**Értelmezési döntések (Marcell, 2026-11-17):** (1) az Omron „Set distance” sₐ, konzervatívan; (2) a fa tartománya „bizonytalan”; (3) a „PNP/NPN” kimenet mindkét bemenettípusnak megfelel; (4) a 4 érintkezős, egykimenetű kapcsolók vezetékszáma 3; (5) a kapacitív „Metal: 1” mind az öt fémre vonatkozik (65 sorból 71 korrekciós él). ~~Értelmezési kérdések, Marcell dönt~~ (részletek: `forrasok/gyartoi-adatok.md`): (1) az Omron „Set distance” sₐ-e (most üresen hagyva); (2) a fára megadott tartomány (0,2–0,7) „bizonytalan” legyen-e; (3) a „PNP/NPN” kimenet (IG5954, KG5065) mindkét PLC-bemenettípusnak megfelel-e; (4) a 4 érintkezős csatlakozójú IFT240, KI5083 és KG5065 vezetékszáma.
