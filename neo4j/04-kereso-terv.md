> [AI3] Az asszisztens (Claude) által írt munkadokumentum; részletek: README.md

# A saját paraméteralapú kereső terve

A kiértékelés viszonyítási alapja (NAPLO, 6. nyitott döntés; 4. fejezet, kiértékelési bekezdés): egy kereső, amely **ugyanazokból az adatokból** dolgozik, mint a tudásgráf, de **úgy szűr, mint egy valódi gyártói termékkereső**. Különben a bíráló joggal mondhatná, hogy szándékosan gyenge ellenfelet építettünk.

## Kiindulás: a valódi gyártói keresők (2026-11-20)

Forrás: `forrasok/gyartoi-adatok.md`, 1. tábla (ifm induktív és kapacitív, SICK induktív, Omron).

- Minden szűrő **a termék egy mezőjére** vonatkozik, és egy küszöbhöz vagy értéklistához hasonlít.
- **Céltárgyanyag- és korrekcióstényező-szűrő egyik gyártónál sincs.** A SICK-nél van egy „Reduction factor 1” különleges tulajdonság. **Helyesbítés (2026-12-05, Claude az élő oldalakon):** az ifm induktív termékválasztójában is van ilyen igen/nem tulajdonság („Korrekciós faktor K=1”, 96 termék); a lenti táblázat „csak SICK” megjegyzése ezért nem áll (`forrasok/gyartoi-adatok.md`, 2026-12-05).
- A szerkezeti ok (Marcell, 2026-11-20): a korrekciós tényező a kapcsoló és az anyag közös tulajdonsága, és az alkalmassághoz két érték szorzatát kell számolni (NAPLO).

## A szűrők és az oszlopaink (Marcell párosítása, 2026-11-20; Claude javításaival)

| Gyártói szűrő (ifm / SICK) | A mi oszlopunk | Megjegyzés |
|---|---|---|
| kapcsolási távolság / Sensing range Sn | `snMm` | a katalógus az sₙ-re szűr, nem az sₐ-ra |
| beépítés módja / Installation type | `elhelyezhető` | süllyesztve / nem süllyesztve beépíthető |
| méret, menet / Thread size, Diameter | `menet`, `átmérőMm` | |
| házhossz / Housing length | `hosszMm` | |
| feszültség típusa (DC, AC/DC) | `áramnem` | javítva: Marcell első javaslata a kimenet típusa volt |
| villamos kivitel / Switching output (PNP, NPN) | `kimenetTípusa` | |
| bekötés (2- vagy 3-vezetékes) / Electrical wiring | `vezetékszám` | javítva: nem az érintkezők száma (vö. NAPLO 2026-11-17: a 4 érintkezős, egykimenetű kapcsoló 3-vezetékes) |
| csatlakozó menet | `csatlakozóMéret` | javítva: nem a kódolás; a kódolásra (például A) nincs gyártói szűrő |
| csatlakozás módja (csatlakozó, kábel) | – | külön oszlop nincs, csak közvetve (van-e csatlakozóméret) |
| védettség / Enclosure rating | `védettség` | |
| üzemi hőmérséklet (min/max) | `hőmérsékletMinC`, `hőmérsékletMaxC` | Marcell kihagyta, Claude pótolta |
| ház anyaga / Housing material | – | nincs adatunk; egyik kompetenciakérdés sem kéri |
| „Reduction factor 1” (csak SICK) | a korrekciós tényezőkből levezethető | igen/nem: minden fémre k = 1 |
| *(nincs gyártói szűrő, csak a találatlistában látszik)* kapcsolási frekvencia | `kapcsolásiFrekvenciaHz` | Marcell döntése (2026-11-20): a mi keresőnk szűrőként kapja meg |

**Oszlopaink, amelyekre egyik gyártói kereső sem szűr:** `saMaxMm` (sₐ), `kapcsolásiFrekvenciaHz` (az ifm csak a találatlistában mutatja), `üzemiFeszültségMinV/MaxV`, `kikapcsoltÁramMa`, `csatlakozóKódolás`, `érintkezőkSzáma`, a korrekciós tényezők (a „Reduction factor 1” kivételével).

## Nyitott (Marcell dönt)

- ~~Kapjon-e a kereső „Reduction factor 1” szűrőt?~~ **Igen (Marcell, 2026-11-20):** erősebb ellenfél, tisztességesebb összehasonlítás, mert egy valódi gyártói keresőben is van ilyen. A szűrő igen/nem: a kapcsolónak minden fémre k = 1.
- ~~Az ifm-nél a kapcsolási frekvencia a találatlistában látszik: szűrőként vegyük-e fel?~~ **Igen (Marcell, 2026-11-20)**, ugyanazzal az elvvel: inkább erősebb legyen az ellenfél. A szükséges frekvenciát (f = 1000 · v / d) a kereső felhasználója maga számolja ki; a tudásgráf a sebességből és az osztástávolságból vezeti le.
- Melyik kompetenciakérdésnél melyik szűrőket használja a kereső: **elv (Marcell, 2026-11-20): kérdésenként több, előre rögzített felhasználói stratégia**, nem az eredmények után válogatva. Kész: a 3. kérdés (lent).

## Felhasználói stratégiák kérdésenként

**Számítási szabály (Marcell, 2026-11-20):** a találatok között minden hiba, ami a referencia szerint nem alkalmas vagy bizonytalan; a találatokon kívül minden alkalmas kapcsoló hiba, **az okával együtt** rögzítve (például: a felhasználónak elvet kellett választania, mert a gyártói katalógusok elv szerint vannak szétválasztva).

### 3. kérdés: alumínium céltárgy, 8 mm (`neo4j/eszkozok/kiertekeles_kq03.py`)

Referencia: alkalmas a CM18-12NNP-EC1, az IIW204 és az IME30-38NPOZC0S; bizonytalan a KG5065 és a KI5083 (nincs sₐ és tényező); az E2EC-C1R5D1 (sₐ = 1,05 mm) és a KG5043 (sₐ = 6,5 mm) nem alkalmas, mert tényező nélkül sem érik el a 8 mm-t. **Kézzel ellenőrizve (Marcell, 2026-11-20)** hat kapcsolón; a kézi ellenőrzés hozta ki a szabály finomítását (NAPLO).

| Stratégia | Találat | Helyes | Hibás a találatok között | Kimaradt alkalmas (ok) |
|---|---|---|---|---|
| V1 induktív, sₙ ≥ 8 mm (Marcell javaslata) | 4 | 2 | IG5954, IGS204 | CM18-12NNP-EC1 (elvválasztás) |
| V2 induktív + kapacitív, sₙ ≥ 8 mm | 9 | 3 | IG5954, IGS204, CM18-08BPP-EC1, KG5043, KG5065, KI5083 | – |
| V3 sₙ ≥ 8 mm + tényező = 1 | 3 | 2 | CM18-08BPP-EC1 (a szűrő az sₙ-re megy, az sₐ csak 6,12 mm) | IME30-38NPOZC0S (tényező 0,44) |
| V4 induktív, kerülőút: sₙ ≥ 24,7 mm | 1 | 1 | – | IIW204, CM18-12NNP-EC1 (elvválasztás) |

**Eredmény:** egyik stratégia sem adja vissza pontosan a 3 alkalmas kapcsolót; amelyik kevesebb alkalmatlant enged át, az több alkalmasat hagy ki (vö. a 2026-10-25-i négykapcsolós próba, most valódi adatokon).

### 15. kérdés (K, kontroll): környezeti hőmérséklet −10 … +60 °C

Referencia (a szabály Marcelltől, 2026-11-20: a kapcsoló minimuma nem magasabb a cella minimumánál, a maximuma nem alacsonyabb a cella maximumánál): 14 alkalmas, 1 nem alkalmas (IFT240, minimum 0 °C). A tudásgráf lekérdezése (`neo4j/queries/kq15.cypher`) az Aurában ugyanezt adta (Marcell, 2026-11-20).

| Stratégia | Találat | Helyes | Hibás a találatok között | Kimaradt alkalmas |
|---|---|---|---|---|
| V1 hőmérsékletszűrő: min ≤ −10 °C és max ≥ +60 °C (mint a SICK keresőjében) | 14 | 14 | – | – |

**Eredmény:** a paraméteralapú kereső itt hibátlan, mert a szűrő pontosan ugyanazt a két összehasonlítást végzi. Ez a kontroll: a tudásgráf előnye az F-kérdésekhez kötődik, nem általános.

### 13. kérdés (K): PNP-bemenetű PLC

Referencia (a szabály Marcelltől, 2026-11-20: alkalmas, ha a kimenet PNP vagy PNP/NPN; hiányzó adat: bizonytalan): 12 alkalmas, 2 nem alkalmas (IF5997, CM18-12NNP-EC1), 1 bizonytalan (E2EC-C1R5D1). A tudásgráf lekérdezése (`neo4j/queries/kq13.cypher`) az Aurában ugyanezt adta (Marcell, 2026-11-20).

| Stratégia | Találat | Hibás a találatok között | Kimaradt alkalmas |
|---|---|---|---|
| V1 csak „PNP” | 10 | – | IG5954, KG5065 (a felhasználó nem tudta, hogy a PNP/NPN is jó) |
| V2 „PNP” és „PNP/NPN” (az ifm-nél külön érték) | 12 | – | – |

**A mintázat megfogalmazása (Marcell elfogadta, 2026-11-20; az 5. kérdésnél pontosítva):** a K-kérdésnél a pontos szűrőbeállítás (V2) a feladatból és a szakmai tudásból előre meghatározható; az F-kérdésnél (3., 5.) nem.

### 5. kérdés (F): 24 V DC, a PLC-bemenet kikapcsolt állapotú áramhatára

Referencia (Marcell szabálya, 2026-11-20): minden kapcsoló üzemi feszültségtartománya (10–30 V, illetve 10–36 V) tartalmazza a 24 V-ot; a két kétvezetékes kapcsoló kikapcsolt állapotú árama: IG5954 1 mA, E2EC-C1R5D1 0,8 mA.

| PLC-határ | V1 „DC” | V2 „DC” + csak 3-vezetékes | Van pontos beállítás? |
|---|---|---|---|
| 1,5 mA | pontos (15) | kihagyja: IG5954, E2EC | igen (V1) |
| 0,9 mA | hibás: IG5954 | kihagyja: E2EC | **nincs** |
| 0,5 mA | hibás: IG5954, E2EC | pontos (13) | igen (V2) |

**A K–F megfogalmazás pontosítása (Marcell elfogadta, 2026-11-20):** K-kérdés = a helyes szűrőbeállítás a feladat adataiból előre meghatározható; F-kérdés = nem határozható meg előre (a kikapcsolt állapotú áramra nincs szűrő), és ha egy beállítás mégis pontos, az csak az adatok szerencsés eloszlásán múlik. A tesztesetek tényleges PLC-határait az esettanulmány adja; a valós PLC-bemenetek határértékei ellenőrizendők [SAJÁT TUDÁS – ellenőrizendő].

### 7. kérdés (Fs): 2 m/s, 5 mm osztástávolság → 400 Hz

Referencia (Marcell szabálya, 2026-11-20): alkalmas, ha a kapcsolási frekvencia ≥ 1000 · v / d = 400 Hz: 7 alkalmas (IF5997, IGS204 – pontosan 400 Hz –, E2EC-C1R5D1, IME12-04BPSZW2S, IES204, IIW204, IME08-02BPSZT0S), 8 nem alkalmas. Az Aurában egyezik.

| Stratégia | Találat | Hibás a találatok között | Kimaradt alkalmas |
|---|---|---|---|
| V1 a mi keresőnk frekvenciaszűrővel, helyes számítással: ≥ 400 Hz | 7 | – | – |
| V2 valódi gyártói kereső (ifm, SICK): nincs frekvenciaszűrő | 15 | 8 | – |

**Megfigyelés (Marcell elfogadta, 2026-11-20; a 8. fejezetben kimondandó):** az erősített kereső itt pontos, mert a küszöb a feladat adataiból kiszámolható; a tudásgráf előnye itt a levezetés (a felhasználónak nem kell számolnia, nem tévedhet ezerszeresen), nem a pontosság. A valódi gyártói keresőkben nincs frekvenciaszűrő.

**Besorolás (Marcell, 2026-11-29): K**, „mert a feladat adataiból kiszámolható”. A valódi gyártói keresővel F volna (nincs frekvenciaszűrő).

### 14. kérdés (K): M12, A-kódolás, 4 érintkező

Referencia (Marcell szigorú szabálya, 2026-11-20): 3 alkalmas (IFT240, KI5083, KG5065), 3 bizonytalan (IME30-38NPOZC0S, CM18-08BPP-EC1, CM18-12NNP-EC1: a SICK sem a termékoldalon, sem a PDF-adatlapon nem adja meg a kódolást), 9 nem alkalmas. Az Aurában egyezik.

| Stratégia | Találat | Hibás a találatok között | Kimaradt alkalmas |
|---|---|---|---|
| V1 „M12, 4-pin” (mint a SICK „Connection type” szűrője) | 6 | IME30, CM18-08, CM18-12 (bizonytalan, adathiány) | – |
| V2 csak „M12” (mint az ifm csatlakozómenet-szűrője) | 10 | a fenti 3, és IF5997, IGS204, IIW204 (3 érintkező), IG5954 (2 érintkező) | – |

**Megfigyelés:** a V1 hibái **adathiányból** erednek (a kódolás ismeretlen), nem a katalógus szerkezetéből; teljes adatokkal (ha a három kapcsoló A-kódolású) a V1 pontos lenne, ahogy egy K-kérdésnél várjuk. A 8. fejezetben külön kimondandó.

### 4. kérdés (F), a) rész: süllyesztett beépítés, környező anyag

Referencia (Marcell szabálya): PVC-tartó: 11 alkalmas, 4 nem alkalmas (CM18-12NNP-EC1, KG5043, KI5083, KG5065); acéltartó: 9 alkalmas, 6 nem alkalmas (a fenti 4, és IME30-38NPOZC0S, IG5954). Az Aurában egyezik.

| Környező anyag | V1 nincs szűrés | V2 „süllyesztve beépíthető” |
|---|---|---|
| acél | 6 hibás a találatok között | **pontos** (9) |
| PVC | 4 hibás (a nem beépíthető kapacitívok) | 2 alkalmas kimarad (IME30, IG5954) |

**Megfigyelés:** PVC-nél pontos eredményt csak két külön keresés ad (induktív szűrés nélkül + kapacitív „süllyesztve beépíthető”), és ehhez a felhasználónak tudnia kell, melyik elv érzékeli a PVC-t – ez éppen az *érzékelheti* élek tudása. Ebből jött a K–F definíció kiegészítése: **Kiegészítve a 4. kérdés alapján (Claude javaslata, Marcell elfogadta, 2026-11-20):** K-kérdés = a helyes eredmény egyetlen keresésben, egy előre meghatározható szűrőbeállítással megkapható; F-kérdés = egyetlen keresés nem elég – vagy nincs jó beállítás (3. kérdés), vagy több keresés és a katalógusban nem szereplő tudás kell (4. kérdés, PVC-tartó).

### 10. kérdés (Fk): megközelítési irány

Referencia: mind a 15 alkalmas mindkét irányra (induktív és kapacitív elv: tengely- és oldalirányú). Az Aurában egyezik. A kereső (megközelítésiirány-szűrő nincs) szűrés nélkül is pontos. **A tesztkészlet nem mutat különbséget**; fotoelektromos R vagy T típusú kapcsolóval (csak oldalirányú) tengelyirányú megközelítésnél jönne elő. Korlátként kimondandó.

### 8. kérdés: rangsor az alkalmas kapcsolók között (alumínium, 2 mm)

Referencia (`neo4j/queries/kq08.cypher`, a tartalék = sₐ · k − szükséges távolság szerint; az Aurában egyezik, 2026-11-22): IME30-38NPOZC0S 11,54; IIW204 10,15; CM18-12NNP-EC1 7,18; CM18-08BPP-EC1 4,12; IG5954 2,85; IGS204 0,59; IES204 0,43 mm.

**Stratégia (Marcell, 2026-11-22):** tartalék-mező a katalógusban nincs; a hozzá legközelebbi mező a kapcsolási távolság, ezért a felhasználó sₙ szerint csökkenő sorrendbe rendez. A kereső javára feltesszük, hogy ugyanazt a 7 alkalmas kapcsolót kapta meg, így csak a sorrendet vetjük össze. **Mérce (Marcell):** egyezik-e az első 3 hely, mert a felhasználó „általában a legfelső 3-at vizsgálja meg részletesebben” (Marcell gyakorlati feltevése, nem forrásból). A mércét a táblázat ismeretében választottuk, de a tudásgráf ellen torzít, mert az eltérés a 4–6. helyen van. **Holtverseny (Marcell):** mindkét esetet közöljük.

| Helyezés | Tudásgráf (tartalék) | Kereső (sₙ) |
|---|---|---|
| 1. | IME30-38NPOZC0S | IME30-38NPOZC0S (38 mm) |
| 2. | IIW204 | IIW204 (15 mm) |
| 3.–4. | CM18-12NNP-EC1, CM18-08BPP-EC1 | CM18-12NNP-EC1 és IG5954, holtverseny (12 mm) |
| 5.–6. | IG5954, IGS204 | CM18-08BPP-EC1 és IGS204, holtverseny (8 mm) |
| 7. | IES204 | IES204 (3 mm) |

**Eredmény:** ha a holtversenyt a katalógus a CM18-12NNP-EC1 javára dönti el, a top 3 egyezik; ha az IG5954 javára, a 3. helyre egy kisebb tartalékú kapcsoló kerül (2,85 mm a 7,18 mm helyett), és a CM18-12NNP-EC1 kiesik a top 3-ból. Az IG5954 a sorrendben mindenképp a CM18-08BPP-EC1 elé kerül, a tudásgráf szerint mögé. Acélnál (minden tényező 1) az sₙ szerinti sorrend egyezik a tartalék szerintivel; a különbség a tényezőből jön.

**Besorolás (Marcell, 2026-11-22): F**, „mert kell számolni is”: a helyes sorrendhez az sₐ · k kell, a tényező pedig a katalógusban nem szerepel (a „Reduction factor 1” csak igen/nem). A definíció szerint is F: nincs előre meghatározható beállítás, amely biztosan a helyes top 3-at adja; ha egyezik, az a holtverseny szerencsés eldőlésén múlik. Acél céltárgynál ugyanez a kérdés K volna, mert ott minden tényező 1.

### 9. kérdés: a céltárgy mérete (acél, 20 mm)

Referencia (`neo4j/queries/kq09.cypher`; az Aurában egyezik, 2026-11-22): 6 alkalmas (E2EC-C1R5D1, IES204, IF5997, IFT240, IME08-02BPSZT0S, IME12-04BPSZW2S), 9 bizonytalan (a szabványos céltárgyuk nagyobb 20 mm-nél). „Nem alkalmas” választ ez a kérdés nem ad.

| Stratégia | Találat | Hibás a találatok között | Kimaradt alkalmas |
|---|---|---|---|
| V1 nincs szűrés (céltárgyméret-mező nincs; Marcell) | 15 | 9 (bizonytalan) | – |
| V2 a szabványt ismerő felhasználó: sₙ ≤ 20 / 3 ≈ 6,67 mm (és ház ≤ 20 mm) | 6 | – | – |

**Besorolás (Marcell, 2026-11-22): F.** Marcell mondata (Claude nyelvi javításaival; „a termékről szóló” Claude javaslata, Marcell elfogadta): „Azért, mert olyan, a termékről szóló tudást kell alkalmazni, amely a katalógusból hiányzik, így a felhasználó hibás listát is kaphat.” A V2 pontos, de csak a szabvány szabályával (a szabványos céltárgy oldalhossza a házátmérő vagy 3 sₙ, a nagyobb [SZ, 9.3.2.1.2. pont, 56–57. o.]), amely a katalógusban nincs. Nem acél céltárgynál semmilyen sₙ-szűrő nem segít, mert ott a helyes válasz az, hogy egyik kapcsoló sem biztosan alkalmas. **A különbség a 7. kérdéstől:** ott a felhasználó a feladat adataiból számolja ki a küszöböt, és arra van mező; itt a termékről kell tudás (hogyan mérték az sₙ-t, hogyan hat az anyag).

### 6. kérdés: tisztítási mód (vízsugaras, illetve nagynyomású, forró vizes mosás)

Referencia (`neo4j/queries/kq06.cypher`; az Aurában egyezik, 2026-11-22): vízsugaras mosás (elfogadja: IP65, IP67) 12 alkalmas, 3 bizonytalan (CM18-12NNP-EC1, IFT240, IG5954); nagynyomású mosás (elfogadja: IP69K) 5 alkalmas (CM18-08BPP-EC1, CM18-12NNP-EC1, IES204, IFT240, IIW204), 10 bizonytalan. „Nem alkalmas” választ ez a kérdés nem ad.

| Tisztítási mód | Stratégia | Találat | Hibás a találatok között | Kimaradt alkalmas |
|---|---|---|---|---|
| nagynyomású | V1 IP69K, „a legmagasabb” (Marcell) | 5 | – | – |
| nagynyomású | V2 IP69K, a jelentés ismeretében | 5 | – | – |
| vízsugaras | V1 IP69K (Marcell) | 5 | 2 (IFT240, CM18-12NNP-EC1: bizonytalan) | 9 (CM18-08BPP-EC1, IES204 és IIW204 kivételével mind) |
| vízsugaras | V2 IP65 + IP66 + IP67, a jelentés ismeretében | 12 | – | – |

**Besorolás (Marcell, 2026-11-22): F**, „mert olyan tudás is kell, ami nincs rajta az adatlapon”. Pontosítva, a 9. kérdés mércéjével: az adatlapon ott a kód (például IP69K), de az nem, hogy milyen mosást bír; ez a termékről szóló tudás (melyik vizsgálatot állta ki), amely a katalógusból hiányzik. A V1 éppen azt a tévhitet mutatja, hogy az IP-kódok skálát alkotnak. A V2 egyetlen kereséssel pontos, de csak ezzel a tudással.

### 2. kérdés: anyag (PVC)

Referencia (`neo4j/queries/kq02.cypher`, az *érzékelheti* élek szerint): a PVC-t az 5 kapacitív kapcsoló érzékeli, a 10 induktív nem. A gyártói keresőkben nincs céltárgyanyag-mező, és az ifm-nél és a SICK-nél az induktív és a kapacitív kapcsolóknak külön keresője van.

| Stratégia (Marcell, 2026-11-29) | Találat | Hibás a találatok között | Kimaradt alkalmas |
|---|---|---|---|
| V1 tudja, melyik elv érzékeli a PVC-t: a kapacitív keresőben keres | 5 | – | – |
| V2 nem tudja: az induktív keresőben keres | 10 | 10 | 5 |

**Besorolás (Marcell, 2026-11-29): F**, „mert a katalógusból hiányzik, melyik elv érzékeli”: a termékről szóló tudás kell (a 9. kérdés mércéje).
