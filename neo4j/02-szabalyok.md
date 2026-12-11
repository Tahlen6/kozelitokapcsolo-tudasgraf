> [AI3] Az asszisztens (Claude) által írt munkadokumentum; részletek: README.md

# Levezető szabályok – munkaváltozat

Készült: 2026-11-15. A megvalósítás két lépése (`NAPLO.md`, 2026-11-15): **(1) levezetés:** a feladat körülményeiből a szabályok követelménycsomópontokat hoznak létre (Érzékelési feladat → *rendelkezik* → Alkalmazási követelmény, R17); **(2) ellenőrzés:** minden kapcsolót összevetünk a követelményekkel; ha nem felel meg, Közelítéskapcsoló → *nem teljesíti* {indoklás} → Alkalmazási követelmény él jön létre (R5), ha egy szükséges adat hiányzik, az eredmény „bizonytalan”, a hiányzó adat megnevezésével.

A szabályok tartalma Marcell döntése; a leírást Claude vezeti. A tulajdonságnevek a `01-sema.md` szerint.


**Általános szabály a követelménycsomópontokra** (Marcell, 2026-11-15): a követelménycsomópont tárolja azokat a határértékeket, amelyekhez a kapcsolót mérjük, akár a felhasználó adta meg őket, akár a szabály számolta ki. Így minden követelmény önmagában érthető, és a 12. kérdés válasza egyetlen csomópontból kiolvasható. Az adat egy része kétszer szerepel (a körülménynél és a követelménynél), de mivel a követelményt a szabály a körülményből hozza létre, a kettő nem térhet el.

## Összefoglaló

| Követelményfajta | Kérdés | Bemenet | Ellenőrzés | Állapot |
|---|---|---|---|---|
| Dinamikai | 7 | Céltárgy: `sebességMps`; Érzékelési feladat: `osztástávolságMm` | `kapcsolásiFrekvenciaHz` ≥ f_sz | kész (2026-11-15) |
| Távolsági | 2, 3 | Érzékelési feladat: `szükségesTávolságMm`; Céltárgy → *anyaga* → Anyag | az elv érzékeli az anyagot; sₐ · k ≥ szükséges távolság | kész (2026-11-15) |
| Beépítési | 4, 10 | Beépítési hely: környező anyag, elhelyezés, szélesség, mélység, szemközti csillapító anyag; Beépítési geometria: megközelítési irány | beépíthető kapcsoló kell, ha az elv érzékeli a környező anyagot és az elhelyezés süllyesztett; elfér a szabad zónákkal; az elv működtethető az irányból | kész (2026-11-15) |
| Villamos | 5, 13, 14 | Villamos csatlakozási környezet: tápfeszültség és áramnem, PLC-bemenet típusa, megengedett kikapcsolt állapotú áram, a meglévő kábel csatlakozója | feszültség a tartományban, azonos áramnem; azonos kimenet- és bemenettípus; kétvezetékesnél kikapcsolt áram ≤ megengedett; azonos csatlakozó | kész (2026-11-15) |
| Környezeti | 6, 15 | Környezeti feltétel: tisztítási mód, a gyártócella hőmérséklet-tartománya | a kapcsoló valamelyik IP-kódját elfogadja a tisztítási mód; a cella tartománya a kapcsolóén belül van | kész (2026-11-15) |

## Dinamikai követelmény (7. kérdés)

1. **Bemenet:** Céltárgy `sebességMps` (v); Érzékelési feladat `osztástávolságMm` (d), a céltárgy hossza és a hézag összege.
2. **Levezetés:** f_sz = 1000 · v / d [Hz]; új csomópont `:AlkalmazásiKövetelmény:DinamikaiKövetelmény {szükségesFrekvenciaHz: f_sz}`.
3. **Ellenőrzés:** a kapcsoló `kapcsolásiFrekvenciaHz` ≥ `szükségesFrekvenciaHz`. Hiányzó adat (a kapcsoló frekvenciája, a sebesség vagy az osztástávolság): „bizonytalan”. **Kivétel (Marcell, 2026-12-05):** ha a feladatnál sem sebesség, sem osztástávolság nincs megadva, nincs dinamikai követelmény (a `queries/kq01.cypher`-ben a frekvencia ilyenkor „alkalmas”). Ismert korlát: a modell így nem különbözteti meg az álló céltárgyat attól a feladattól, amelynél a sebességet nem adták meg.
4. **Indoklás (példa):** „A kapcsolási frekvencia 8 Hz, a feladathoz legalább 10 Hz kell.”

**Példa:** 20 mm-es munkadarab, 30 mm hézag, 0,5 m/s → d = 50 mm, f_sz = 10 Hz; az IF5997 (500 Hz [IF]) megfelel.

## Távolsági követelmény (2. és 3. kérdés)

A 2. kérdés (érzékeli-e az elv az anyagot) a távolsági követelmény része (Marcell, 2026-11-15).

1. **Bemenet:** Érzékelési feladat `szükségesTávolságMm`; az anyag a feladat céltárgyán át: Érzékelési feladat → *érzékeli* → Céltárgy → *anyaga* → Anyag (R15, R9).
2. **Levezetés:** új csomópont `:AlkalmazásiKövetelmény:TávolságiKövetelmény {szükségesTávolságMm}`; az anyagot nem másoljuk rá, a céltárgyon át érhető el.
3. **Ellenőrzés, két feltétel:**
   - az elv érzékeli az anyagot: Közelítéskapcsoló → *érzékelési elve* → elv, és az elv (vagy amelynek *egy fajtája*) → *érzékelheti* → az anyag (R1, R6); ha nem, „nem teljesíti”;
   - sₐ · k ≥ szükséges távolság, ahol k a Közelítéskapcsoló → *korrekciós tényezője* {érték} → Anyag él értéke (R2). Ha az adatlap az adott anyagra nem ad korrekciós tényezőt: „bizonytalan”, a hiányzó adat megnevezésével (Marcell, 2026-11-15).
4. **Indoklás (példák):** „Az induktív elv nem érzékeli a műanyagot.” – „Alumíniumra a biztos kapcsolási távolság 3,24 · 0,4 = 1,3 mm, a feladathoz legalább 8 mm kell.” – „Bizonytalan: az adatlap rézre nem ad korrekciós tényezőt.”

**Példa (Marcell, 2026-10-25):** alumínium céltárgy, 8 mm; az IF5997 sₐ-ja 3,24 mm, k(alumínium) = 0,4 [IF] → 1,3 mm < 8 mm, nem felel meg; megfelelő kapcsolóhoz sₐ ≥ 8 / 0,4 = 20 mm kell.

## Beépítési követelmény (4. és 10. kérdés)

1. **Bemenet:** Beépítési hely → *környező anyaga* → Anyag; Beépítési hely → *elhelyezés* → Elhelyezés; a Beépítési hely `rendelkezésreÁllóSzélességMm`, `rendelkezésreÁllóMélységMm` és (nem kötelező) `szemköztiCsillapítóTávolságMm` tulajdonsága; Beépítési geometria → *megközelítési iránya* → Megközelítési irány.
2. **Levezetés:** új csomópont `:AlkalmazásiKövetelmény:BeépítésiKövetelmény`; a határértékeket a fenti bemenetek adják.
3. **Ellenőrzés:**
   - **a) beépíthetőség (4. kérdés):** ha a kapcsoló elve (vagy amelynek *egy fajtája*) *érzékelheti* a környező anyagot, akkor az az anyag csillapít (R6 jelentése); ha ráadásul az elhelyezés süllyesztett, a kapcsolónak Közelítéskapcsoló → *elhelyezhető* → süllyesztett kell, vagyis beépíthetőnek kell lennie [SZ, 3.2.9. pont, 19. o.]. Hiányzó elhelyezés: az elhelyezésen múló eredmény „bizonytalan” (2026-11-01, R11). **Pontosítás (Claude javaslata, Marcell jóváhagyta, 2026-12-05):** ha az elv nem érzékeli a környező anyagot, vagy a kapcsoló beépíthető, az eredmény elhelyezés nélkül is „alkalmas”, mert nem múlik az elhelyezésen; a `kq04a.cypher` korábban ilyenkor is „bizonytalan”-t adott, most a `kq01.cypher` beépítési ágával egyezik.
   - **b) elfér-e (4. kérdés):** `átmérőMm` + 2 · `szabadZónaOldalMm` ≤ `rendelkezésreÁllóSzélességMm`; `hosszMm` ≤ `rendelkezésreÁllóMélységMm`; `szemköztiCsillapítóTávolságMm` ≥ `szabadZónaElölMm`. Hiányzó szemközti távolság: „bizonytalan”.
   - **c) megközelítési irány (10. kérdés):** a kapcsoló elve (vagy amelynek *egy fajtája*) → *működtethető* → a megadott irány. Hiányzó irány: „bizonytalan” (R12).
4. **Indoklás (példák):** „Süllyesztett beépítés acélba, de a kapcsoló nem beépíthető.” – „A kapcsoló a szabad zónával 36 mm széles, a hely 30 mm.” – „Az elv oldalirányú megközelítésre nem működtethető.”

**A rendelkezésre álló méretek** (Marcell, 2026-11-15): három adat a beépítési helyről (szélesség, mélység, a szemközti csillapító anyag távolsága); a kapcsoló átmérőjét a betöltő szkript a menetből számolja.

## Villamos követelmény (5., 13. és 14. kérdés)

1. **Bemenet:** a Villamos csatlakozási környezet `tápfeszültségV`, `áramnem`, `plcBemenetTípusa`, `plcMegengedettKikapcsoltÁramMa`, `csatlakozóMéret`, `csatlakozóKódolás`, `érintkezőkSzáma` tulajdonsága.
2. **Levezetés:** új csomópont `:AlkalmazásiKövetelmény:VillamosKövetelmény`, a fenti értékekkel (az általános szabály szerint).
3. **Ellenőrzés:**
   - **a) tápfeszültség (5.):** `üzemiFeszültségMinV` ≤ `tápfeszültségV` ≤ `üzemiFeszültségMaxV`, és az áramnem egyezik (az AC/DC kapcsoló mindkettőnek megfelel).
   - **b) kimenet (13.):** `kimenetTípusa` = `plcBemenetTípusa`, vagy a kapcsoló kimenete „PNP/NPN” (mindkettőnek megfelel; Marcell, 2026-11-17); a kétvezetékes kapcsolóknál a szabvány nem PNP- vagy NPN-kimenetet ad meg, hanem kétkivezetésest [SZ, 4.6. pont, 26. o.], ezért náluk a c) pont számít [SAJÁT TUDÁS – ellenőrizendő, hogy a kétvezetékes kapcsoló bármelyik bemenettípushoz köthető-e].
   - **c) kikapcsolt állapotú áram (5.):** csak kétvezetékesnél (`vezetékszám` = 2): `kikapcsoltÁramMa` ≤ `plcMegengedettKikapcsoltÁramMa`; hiányzó adat: „bizonytalan”. A szabvány felső határa kétkivezetéses DC kapcsolóra 1,5 mA [SZ, 8.2.1.11. pont, 46. o.].
   - **d) csatlakozó (14.):** a méret, a kódolás és az érintkezők száma egyezik.
4. **Indoklás (példák):** „A kapcsoló NPN kimenetű, a PLC-bemenet PNP.” – „Kétvezetékes kapcsoló: a kikapcsolt állapotú áram 2 mA, a bemenet legfeljebb 1,5 mA-t enged.” – „A kapcsoló 10–30 V DC-s, a tápfeszültség 24 V AC.”

## Környezeti követelmény (6. és 15. kérdés)

1. **Bemenet:** Környezeti feltétel → *tisztítási módja* → Tisztítási mód (R13); a Környezeti feltétel `hőmérsékletMinC` és `hőmérsékletMaxC` tulajdonsága.
2. **Levezetés:** új csomópont `:AlkalmazásiKövetelmény:KörnyezetiKövetelmény`, a cella hőmérséklet-tartományával és a tisztítási mód által elfogadott IP-kódokkal (az általános szabály szerint).
3. **Ellenőrzés:**
   - **a) védettség (6.):** a kapcsoló legalább egy IP-kódját elfogadja a tisztítási mód: Közelítéskapcsoló → *védettsége* → kód ← *elfogadja* ← Tisztítási mód (R4, R14). A modell a kódokat nem rendezi sorba (2026-11-15). Ha nincs megadva tisztítási mód, nincs ilyen követelmény (az R13 számossága 0..*, vagyis tisztítás nélküli cella is lehet).
   - **b) hőmérséklet (15.):** a cella tartománya a kapcsolóén belül van: kapcsoló `hőmérsékletMinC` ≤ cella `hőmérsékletMinC`, és cella `hőmérsékletMaxC` ≤ kapcsoló `hőmérsékletMaxC`. Ha a cella hőmérséklete nincs megadva: „bizonytalan”.
4. **Indoklás (példák):** „A kapcsoló védettsége IP67; a nagynyomású, forró vizes mosás ezt nem fogadja el.” – „A cella legfeljebb 80 °C, a kapcsoló legfeljebb 70 °C-ig használható.”

**Példa:** a cella 5–40 °C, a kapcsoló −25 – +70 °C [IF]: megfelel.

**A hiányzó adat** (Claude javaslata, Marcell jóváhagyta, 2026-11-15): a két részben eltér. A hiányzó tisztítási mód azt jelenti, hogy nincs mosás (nincs követelmény), a hiányzó hőmérséklet viszont „bizonytalan”, mert hőmérséklete minden cellának van.
