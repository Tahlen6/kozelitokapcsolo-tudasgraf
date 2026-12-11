> [AI3] Az asszisztens (Claude) által írt munkadokumentum; részletek: README.md

# Neo4j-séma – munkaváltozat

Készült: 2026-11-15, a dolgozat vázának táblázataiból (`dolgozat/eszkozok/dolgozat.js`: 18 fogalom, 20 reláció, 41 attribútum, 2 relációtulajdonság) és a `NAPLO.md` 2026-11-15-i leképezési döntéseiből. A fájlt Claude állította össze; a leképezési döntések Marcellé, a **javaslatként** jelölt részekről (tulajdonságnevek, technikai azonosítók) Marcell dönt.

Kapcsolódó fájlok: `schema.cypher` (korlátok), `tests/szamossag.cypher` (a számosság ellenőrzése).

## 1. Leképezési szabályok

| Az ontológiában | A Neo4j-ben |
|---|---|
| fogalom (osztály) | címke |
| példány | csomópont |
| attribútum | csomóponttulajdonság |
| reláció | él; a típusa a reláció neve, az iránya a relációtábla szerinti |
| relációtulajdonság | éltulajdonság |
| számosság | nem séma: a betöltő szkript tartja be, és a `tests/szamossag.cypher` lekérdezései ellenőrzik (a Neo4j 5 korlátai: egyediség, létezés, kulcs, tulajdonságtípus) |
| alosztály, amelynek sok példánya lesz (a Körülmény és az Alkalmazási követelmény fajtái) | több címke, például `:Körülmény:BeépítésiHely` |
| alosztály, amely maga egyetlen dolog (az Érzékelési elv fajtái) | csomópont, a hierarchia `EGY_FAJTÁJA` él |

## 2. Elnevezés

Ékezetes magyar azonosítók (NAPLO, 2026-11-15): címke PascalCase (`BeépítésiHely`), éltípus csupa nagybetű aláhúzással (`ÉRZÉKELÉSI_ELVE`), tulajdonság camelCase, a mértékegységgel a név végén (`snMm`, `sebességMps`). **A próba sikerült** (2026-11-15, Neo4j Aura, Cypher 25): az ékezetes címke (`Próba`), éltípus (`ÉRZÉKELÉSI_ELVE`) és tulajdonságnév (`név`) hiba nélkül létrejött, és törölhető volt.

## 3. Címkék

| Fogalom | Címke | Leképezés | Megjegyzés |
|---|---|---|---|
| Közelítéskapcsoló | `:Közelítéskapcsoló` | címke |  |
| Céltárgy | `:Céltárgy` | címke |  |
| Anyag | `:Anyag` | címke |  |
| Alkalmazási követelmény | `:AlkalmazásiKövetelmény` | több címke | fajtái: `:AlkalmazásiKövetelmény:TávolságiKövetelmény`, `:AlkalmazásiKövetelmény:VillamosKövetelmény`, `:AlkalmazásiKövetelmény:BeépítésiKövetelmény`, `:AlkalmazásiKövetelmény:KörnyezetiKövetelmény`, `:AlkalmazásiKövetelmény:DinamikaiKövetelmény`; a példányokat feladatonként a levezető lépés hozza létre csomópontként (R17), mert az R5 (*nem teljesíti*) éle rájuk mutat |
| Érzékelési feladat | `:ÉrzékelésiFeladat` | címke |  |
| Beépítési hely | `:Körülmény:BeépítésiHely` | több címke | a Körülmény fajtája |
| Villamos csatlakozási környezet | `:Körülmény:VillamosCsatlakozásiKörnyezet` | több címke | a Körülmény fajtája |
| Környezeti feltétel | `:Körülmény:KörnyezetiFeltétel` | több címke | a Körülmény fajtája |
| Kiválasztási szempont | `:KiválasztásiSzempont` | címke |  |
| Beépítési geometria | `:Körülmény:BeépítésiGeometria` | több címke | a Körülmény fajtája |
| Konfiguráció | `:Konfiguráció` | címke |  |
| Érzékelési elv | `:ÉrzékelésiElv` | csomópontok + `EGY_FAJTÁJA` | lásd 4. pont |
| Szabványos céltárgy | `:SzabványosCéltárgy` | címke |  |
| Megközelítési irány | `:MegközelítésiIrány` | címke |  |
| Elhelyezés | `:Elhelyezés` | címke |  |
| Védettségi fokozat | `:VédettségiFokozat` | címke |  |
| Tisztítási mód | `:TisztításiMód` | címke |  |
| Körülmény | `:Körülmény` | címke | önálló példánya nincs, mindig valamelyik fajtájával együtt áll |

## 4. Az Érzékelési elv csomópontjai

Nyolc csomópont, `:ÉrzékelésiElv` címkével és `név` tulajdonsággal. A fotoelektromos fajtái `EGY_FAJTÁJA` éllel kapcsolódnak hozzá; a lekérdezés ezen át „örökli” a fotoelektromos elvről tárolt tényeket (például `(e)-[:EGY_FAJTÁJA*0..]->()-[:ÉRZÉKELHETI]->(a)`).

| név | egy fajtája |
|---|---|
| induktív | – |
| kapacitív | – |
| ultrahangos | – |
| fotoelektromos | – |
| D típus (diffúz reflektív) | fotoelektromos |
| R típus (retroreflektív) | fotoelektromos |
| T típus (átmenő sugaras) | fotoelektromos |
| nem mechanikus mágneses | – |

## 5. Éltípusok

| Az. | Kiinduló | Éltípus | Cél | Számosság | Éltulajdonság |
|---|---|---|---|---|---|
| R1 | `:Közelítéskapcsoló` | `ÉRZÉKELÉSI_ELVE` | `:ÉrzékelésiElv` | 0..* : 1..1 | – |
| R2 | `:Közelítéskapcsoló` | `KORREKCIÓS_TÉNYEZŐJE` | `:Anyag` | 0..* : 0..* | `érték` (FLOAT, dimenzió nélküli) |
| R3 | `:Közelítéskapcsoló` | `ELHELYEZHETŐ` | `:Elhelyezés` | 0..* : 1..2 | – |
| R4 | `:Közelítéskapcsoló` | `VÉDETTSÉGE` | `:VédettségiFokozat` | 0..* : 1..* | – |
| R5 | `:Közelítéskapcsoló` | `NEM_TELJESÍTI` | `:AlkalmazásiKövetelmény` | 0..* : 0..* | `indoklás` (STRING) |
| R6 | `:ÉrzékelésiElv` | `ÉRZÉKELHETI` | `:Anyag` | 1..* : 1..* | – |
| R7 | `:ÉrzékelésiElv` | `MŰKÖDTETHETŐ` | `:MegközelítésiIrány` | 1..* : 1..2 | – |
| R8 | `:ÉrzékelésiElv` | `SZABVÁNYOS_CÉLTÁRGYA` | `:SzabványosCéltárgy` | 1..* : 0..1 | – |
| R9 | `:Céltárgy` | `ANYAGA` | `:Anyag` | 0..* : 1..1 | – |
| R10 | `:BeépítésiHely` | `KÖRNYEZŐ_ANYAGA` | `:Anyag` | 0..* : 0..* | – |
| R11 | `:BeépítésiHely` | `ELHELYEZÉS` | `:Elhelyezés` | 0..* : 0..1 | – |
| R12 | `:BeépítésiGeometria` | `MEGKÖZELÍTÉSI_IRÁNYA` | `:MegközelítésiIrány` | 0..* : 0..1 | – |
| R13 | `:KörnyezetiFeltétel` | `TISZTÍTÁSI_MÓDJA` | `:TisztításiMód` | 0..* : 0..* | – |
| R14 | `:TisztításiMód` | `ELFOGADJA` | `:VédettségiFokozat` | 0..* : 1..* | – |
| R15 | `:ÉrzékelésiFeladat` | `ÉRZÉKELI` | `:Céltárgy` | 1..* : 1..1 | – |
| R16 | `:ÉrzékelésiFeladat` | `RENDELKEZIK` | `:Körülmény` | 1..* : 0..* | – |
| R17 | `:ÉrzékelésiFeladat` | `RENDELKEZIK` | `:AlkalmazásiKövetelmény` | 1..1 : 0..* | – |
| R18 | `:ÉrzékelésiFeladat` | `RENDELKEZIK` | `:KiválasztásiSzempont` | 1..* : 0..* | – |
| R19 | `:Konfiguráció` | `TARTALMAZZA` | `:Közelítéskapcsoló` | 0..* : 1..1 | – |
| R20 | `:Konfiguráció` | `MEGVALÓSÍTJA` | `:ÉrzékelésiFeladat` | 0..* : 1..1 | – |
| – | `:ÉrzékelésiElv` | `EGY_FAJTÁJA` | `:ÉrzékelésiElv` | 0..* : 0..1 | – |

A `RENDELKEZIK` három relációt jelöl (R16, R17, R18); a cél címkéje különbözteti meg őket.

## 6. Tulajdonságok (Marcell elfogadta, 2026-11-15)

| Fogalom | Attribútum | Tulajdonság | Típus | Megjegyzés |
|---|---|---|---|---|
| Közelítéskapcsoló | sₙ (névleges kapcsolási távolság) | `snMm` | FLOAT |  |
| Közelítéskapcsoló | sₐ (biztos kapcsolási távolság) felső határa | `saMaxMm` | FLOAT | az adatlap „Működési távolság” felső értéke; a szabvány szerinti felső határhoz (0,81 · sₙ, illetve 0,72 · sₙ) ellenőrző lekérdezés veti össze |
| Közelítéskapcsoló | az érzékelőfelületbe írt kör átmérője | `érzékelőfelületÁtmérőMm` | FLOAT | sok adatlap nem adja meg közvetlenül |
| Közelítéskapcsoló | méretek (menet, hossz) | `menet` | STRING | például „M12 × 1” |
|  |  | `hosszMm` | FLOAT |  |
| Közelítéskapcsoló | oldalirányú szabad zóna | `szabadZónaOldalMm` | FLOAT | beépíthetőnél 0; nem beépíthetőnél a mélyedés (3 · d₁ széles, 2 · sₙ mély) az A melléklet szerint; hogy a két méret egy vagy két tulajdonság, a 4. kérdés lekérdezése dönti el |
| Közelítéskapcsoló | homlokirányú szabad zóna | `szabadZónaElölMm` | FLOAT | legalább 3 · sₙ; ha az adatlap nem adja meg, az A melléklet szerint számolva, a forrásban jelölve |
| Közelítéskapcsoló | üzemi feszültség | `üzemiFeszültségMinV` | FLOAT |  |
|  |  | `üzemiFeszültségMaxV` | FLOAT |  |
|  |  | `áramnem` | STRING | DC, AC vagy AC/DC |
| Közelítéskapcsoló | vezetékszám | `vezetékszám` | INTEGER | a szabványban: number of terminals [SZ, 4.6. pont, 26. o.]; a név a szakmai szóhasználatot követi (NAPLO, 2026-11-15) |
| Közelítéskapcsoló | kikapcsolt állapotú áram | `kikapcsoltÁramMa` | FLOAT |  |
| Közelítéskapcsoló | kimenet típusa | `kimenetTípusa` | STRING | PNP vagy NPN |
| Közelítéskapcsoló | csatlakozó | `csatlakozóMéret` | STRING |  |
|  |  | `csatlakozóKódolás` | STRING |  |
|  |  | `érintkezőkSzáma` | INTEGER |  |
| Közelítéskapcsoló | megengedett környezeti hőmérséklet | `hőmérsékletMinC` | FLOAT |  |
|  |  | `hőmérsékletMaxC` | FLOAT |  |
| Közelítéskapcsoló | kapcsolási frekvencia | `kapcsolásiFrekvenciaHz` | FLOAT |  |
| Anyag | elektromos vezetőképesség | `vezető` | BOOLEAN |  |
| Anyag | relatív permittivitás | `relatívPermittivitás` | FLOAT | dimenzió nélküli |
| Anyag | optikai jellemző | `optikaiJellemző` | STRING | fényvisszaverő vagy fényt megszakító |
| Anyag | akusztikai jellemző | `akusztikaiJellemző` | STRING | hangvisszaverő vagy hangelnyelő |
| Anyag | saját mágneses tér | `sajátMágnesesTér` | BOOLEAN |  |
| Céltárgy | méret (oldalhossz vagy átmérő) | `méretMm` | FLOAT |  |
| Céltárgy | sebesség | `sebességMps` | FLOAT | m/s; a szükséges kapcsolási frekvencia f_sz = 1000 · v / d (NAPLO, 2026-11-15) |
| Érzékelési feladat | szükséges érzékelési távolság | `szükségesTávolságMm` | FLOAT |  |
| Érzékelési feladat | a céltárgyak osztástávolsága (d): két egymást követő célt… | `osztástávolságMm` | FLOAT | d: a céltárgy hossza és a hézag összege |
| Beépítési hely | rendelkezésre álló szélesség (a furat átmérője vagy a hel… | `rendelkezésreÁllóSzélességMm` | FLOAT | ≥ kapcsolóátmérő + 2 · oldalirányú szabad zóna |
| Beépítési hely | rendelkezésre álló mélység | `rendelkezésreÁllóMélységMm` | FLOAT | ≥ a kapcsoló hossza |
| Beépítési hely | a szemközti csillapító anyag távolsága | `szemköztiCsillapítóTávolságMm` | FLOAT | nem kötelező; ≥ homlokirányú szabad zóna; hiányában „bizonytalan” |
| Villamos csatlakozási környezet | tápfeszültség | `tápfeszültségV` | FLOAT |  |
|  |  | `áramnem` | STRING | DC vagy AC |
| Villamos csatlakozási környezet | a PLC-bemenet típusa | `plcBemenetTípusa` | STRING | PNP vagy NPN |
| Villamos csatlakozási környezet | a PLC-bemenet megengedett kikapcsolt állapotú árama | `plcMegengedettKikapcsoltÁramMa` | FLOAT |  |
| Villamos csatlakozási környezet | a meglévő kábel csatlakozója | `csatlakozóMéret` | STRING | ugyanazok a nevek, mint a kapcsolónál, hogy közvetlenül összevethetők legyenek |
|  |  | `csatlakozóKódolás` | STRING |  |
|  |  | `érintkezőkSzáma` | INTEGER |  |
| Környezeti feltétel | a gyártócella hőmérséklet-tartománya | `hőmérsékletMinC` | FLOAT |  |
|  |  | `hőmérsékletMaxC` | FLOAT |  |
| Kiválasztási szempont | vizsgált jellemző | `vizsgáltJellemző` | STRING | a Közelítéskapcsoló egy tulajdonságának neve, például „kapcsolásiFrekvenciaHz” |
| Kiválasztási szempont | preferencia iránya | `preferenciaIránya` | STRING | minél nagyobb vagy minél kisebb |
| Kiválasztási szempont | súly | `súly` | FLOAT |  |
| Kiválasztási szempont | értékelési módszer | `értékelésiMódszer` | STRING |  |
| Konfiguráció | eredmény | `eredmény` | STRING | megfelel, nem felel meg vagy bizonytalan |
| Védettségi fokozat | kód | `kód` | STRING | például „IP67” |
| Tisztítási mód | megnevezés | `megnevezés` | STRING |  |
| Szabványos céltárgy | anyag | `anyag` | STRING |  |
| Szabványos céltárgy | vastagság | `vastagságMm` | FLOAT |  |
| Szabványos céltárgy | alak | `alak` | STRING |  |
| Szabványos céltárgy | oldalhossz | – | – | nem tárolt: kapcsolónként számított érték, az érzékelőfelület átmérője és 3 · sₙ közül a nagyobb |

## 7. Technikai azonosítók (nem ontológiai attribútumok; Marcell elfogadta, 2026-11-15)

A betöltéshez és a forrás nyomon követéséhez kellenek (a `neo4j/README.md` szerint minden adat mellé forrás jár); az ontológia attribútumtáblájában nem szerepelnek.

| Fogalom | Tulajdonság | Típus | Megjegyzés |
|---|---|---|---|
| Közelítéskapcsoló | `típuskód` | STRING | egyedi; például „IF5997” |
|  | `átmérőMm` | FLOAT | származtatott: a betöltő szkript a menetből számolja (M12 → 12); a beépítési szabályhoz kell |
|  | `gyártó` | STRING |  |
|  | `forrás` | STRING | az adatlap URL-je vagy helyi fájlja |
|  | `forrásDátuma` | DATE | a lekérdezés napja |
| Anyag | `név` | STRING | egyedi; például „acél”, „alumínium” |
| Érzékelési elv | `név` | STRING | egyedi; lásd 4. pont |
| Megközelítési irány | `név` | STRING | egyedi; tengelyirányú, oldalirányú |
| Elhelyezés | `név` | STRING | egyedi; süllyesztett, kiálló |
| Szabványos céltárgy | `név` | STRING | egyedi; például „1 mm-es szénacéllemez” |
| Érzékelési feladat | `azonosító` | STRING | egyedi; például „F1” |
| Konfiguráció | `azonosító` | STRING | egyedi |

## 8. Korlátok és ellenőrzések

- `schema.cypher`: egyediségi korlátok az azonosítókra, tulajdonságtípus-korlátok a szám- és logikai tulajdonságokra. **Lefuttatva 2026-11-15 este a Neo4j Aura Free-ben (Cypher 25): mind a 43 korlát létrejött** (10 `NODE_PROPERTY_UNIQUENESS`, 31 `NODE_PROPERTY_TYPE`, 2 `RELATIONSHIP_PROPERTY_TYPE`).
- `tests/szamossag.cypher`: a relációtábla minden olyan számosságára egy lekérdezés, amelynek alsó határa legalább 1, vagy felső határa véges. Mindegyiknek **üres eredményt** kell adnia.

## 9. Nyitott kérdések

- **Az sₐ:** tárolt adatlapi érték vagy számított (0,81 · sₙ); most tárolt, és ellenőrző lekérdezés veti össze a szabvány határával.
- **A követelmények attribútumai az ontológiában:** a követelménycsomópontok a határértékeiket tárolják (eldőlt 2026-11-15, `02-szabalyok.md`); kérdés, hogy ezek fajtánként bekerüljenek-e az ontológia attribútumtáblájába is.
