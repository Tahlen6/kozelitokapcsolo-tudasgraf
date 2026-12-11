# [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
import json, re, sys
SP, OUT = sys.argv[1], sys.argv[2]
o = json.load(open(f'{SP}/onto.json', encoding='utf-8'))

def cimke(nev):  # PascalCase, ékezettel
    return ''.join(w[0].upper() + w[1:] for w in nev.split())
def tipus(rel):  # csupa nagybetű, aláhúzással
    return re.sub(r'\s+', '_', rel.strip()).upper()
def tiszta(t): return t.replace('~', '')

KORULMENY = ['Beépítési hely', 'Villamos csatlakozási környezet', 'Környezeti feltétel', 'Beépítési geometria']
KOVETELMENY_FAJTAI = ['Távolsági követelmény', 'Villamos követelmény', 'Beépítési követelmény', 'Környezeti követelmény', 'Dinamikai követelmény']
ELVEK = [('induktív', None), ('kapacitív', None), ('ultrahangos', None), ('fotoelektromos', None),
         ('D típus (diffúz reflektív)', 'fotoelektromos'), ('R típus (retroreflektív)', 'fotoelektromos'),
         ('T típus (átmenő sugaras)', 'fotoelektromos'), ('nem mechanikus mágneses', None)]

def cimkek(fogalom):
    if fogalom in KORULMENY: return ['Körülmény', cimke(fogalom)]
    return [cimke(fogalom)]

# --- tulajdonságok: (fogalom, attribútum eleje) -> [(név, Neo4j-típus, megjegyzés)]
P = [
 ('Közelítéskapcsoló', 'sₙ', [('snMm', 'FLOAT', '')]),
 ('Közelítéskapcsoló', 'sₐ', [('saMaxMm', 'FLOAT', 'az adatlap „Működési távolság” felső értéke; a szabvány szerinti felső határhoz (0,81 · sₙ, illetve 0,72 · sₙ) ellenőrző lekérdezés veti össze')]),
 ('Közelítéskapcsoló', 'az érzékelőfelületbe', [('érzékelőfelületÁtmérőMm', 'FLOAT', 'sok adatlap nem adja meg közvetlenül')]),
 ('Közelítéskapcsoló', 'méretek', [('menet', 'STRING', 'például „M12 × 1”'), ('hosszMm', 'FLOAT', '')]),
 ('Közelítéskapcsoló', 'oldalirányú szabad zóna', [('szabadZónaOldalMm', 'FLOAT', 'beépíthetőnél 0; nem beépíthetőnél a mélyedés (3 · d₁ széles, 2 · sₙ mély) az A melléklet szerint; hogy a két méret egy vagy két tulajdonság, a 4. kérdés lekérdezése dönti el')]),
 ('Közelítéskapcsoló', 'homlokirányú szabad zóna', [('szabadZónaElölMm', 'FLOAT', 'legalább 3 · sₙ; ha az adatlap nem adja meg, az A melléklet szerint számolva, a forrásban jelölve')]),
 ('Közelítéskapcsoló', 'üzemi feszültség', [('üzemiFeszültségMinV', 'FLOAT', ''), ('üzemiFeszültségMaxV', 'FLOAT', ''), ('áramnem', 'STRING', 'DC, AC vagy AC/DC')]),
 ('Közelítéskapcsoló', 'vezetékszám', [('vezetékszám', 'INTEGER', 'a szabványban: number of terminals [SZ, 4.6. pont, 26. o.]; a név a szakmai szóhasználatot követi (NAPLO, 2026-11-15)')]),
 ('Közelítéskapcsoló', 'kikapcsolt állapotú áram', [('kikapcsoltÁramMa', 'FLOAT', '')]),
 ('Közelítéskapcsoló', 'kimenet típusa', [('kimenetTípusa', 'STRING', 'PNP vagy NPN')]),
 ('Közelítéskapcsoló', 'csatlakozó', [('csatlakozóMéret', 'STRING', ''), ('csatlakozóKódolás', 'STRING', ''), ('érintkezőkSzáma', 'INTEGER', '')]),
 ('Közelítéskapcsoló', 'megengedett környezeti hőmérséklet', [('hőmérsékletMinC', 'FLOAT', ''), ('hőmérsékletMaxC', 'FLOAT', '')]),
 ('Közelítéskapcsoló', 'kapcsolási frekvencia', [('kapcsolásiFrekvenciaHz', 'FLOAT', '')]),
 ('Anyag', 'elektromos vezetőképesség', [('vezető', 'BOOLEAN', '')]),
 ('Anyag', 'relatív permittivitás', [('relatívPermittivitás', 'FLOAT', 'dimenzió nélküli')]),
 ('Anyag', 'optikai jellemző', [('optikaiJellemző', 'STRING', 'fényvisszaverő vagy fényt megszakító')]),
 ('Anyag', 'akusztikai jellemző', [('akusztikaiJellemző', 'STRING', 'hangvisszaverő vagy hangelnyelő')]),
 ('Anyag', 'saját mágneses tér', [('sajátMágnesesTér', 'BOOLEAN', '')]),
 ('Céltárgy', 'méret', [('méretMm', 'FLOAT', '')]),
 ('Céltárgy', 'sebesség', [('sebességMps', 'FLOAT', 'm/s; a szükséges kapcsolási frekvencia f_sz = 1000 · v / d (NAPLO, 2026-11-15)')]),
 ('Érzékelési feladat', 'szükséges érzékelési távolság', [('szükségesTávolságMm', 'FLOAT', '')]),
 ('Érzékelési feladat', 'a céltárgyak osztástávolsága', [('osztástávolságMm', 'FLOAT', 'd: a céltárgy hossza és a hézag összege')]),
 ('Beépítési hely', 'rendelkezésre álló szélesség', [('rendelkezésreÁllóSzélességMm', 'FLOAT', '≥ kapcsolóátmérő + 2 · oldalirányú szabad zóna')]),
 ('Beépítési hely', 'rendelkezésre álló mélység', [('rendelkezésreÁllóMélységMm', 'FLOAT', '≥ a kapcsoló hossza')]),
 ('Beépítési hely', 'a szemközti csillapító anyag távolsága', [('szemköztiCsillapítóTávolságMm', 'FLOAT', 'nem kötelező; ≥ homlokirányú szabad zóna; hiányában „bizonytalan”')]),
 ('Villamos csatlakozási környezet', 'tápfeszültség', [('tápfeszültségV', 'FLOAT', ''), ('áramnem', 'STRING', 'DC vagy AC')]),
 ('Villamos csatlakozási környezet', 'a PLC-bemenet típusa', [('plcBemenetTípusa', 'STRING', 'PNP vagy NPN')]),
 ('Villamos csatlakozási környezet', 'a PLC-bemenet megengedett', [('plcMegengedettKikapcsoltÁramMa', 'FLOAT', '')]),
 ('Villamos csatlakozási környezet', 'a meglévő kábel csatlakozója', [('csatlakozóMéret', 'STRING', 'ugyanazok a nevek, mint a kapcsolónál, hogy közvetlenül összevethetők legyenek'), ('csatlakozóKódolás', 'STRING', ''), ('érintkezőkSzáma', 'INTEGER', '')]),
 ('Környezeti feltétel', 'a gyártócella hőmérséklet-tartománya', [('hőmérsékletMinC', 'FLOAT', ''), ('hőmérsékletMaxC', 'FLOAT', '')]),
 ('Kiválasztási szempont', 'vizsgált jellemző', [('vizsgáltJellemző', 'STRING', 'a Közelítéskapcsoló egy tulajdonságának neve, például „kapcsolásiFrekvenciaHz”')]),
 ('Kiválasztási szempont', 'preferencia iránya', [('preferenciaIránya', 'STRING', 'minél nagyobb vagy minél kisebb')]),
 ('Kiválasztási szempont', 'súly', [('súly', 'FLOAT', '')]),
 ('Kiválasztási szempont', 'értékelési módszer', [('értékelésiMódszer', 'STRING', '')]),
 ('Konfiguráció', 'eredmény', [('eredmény', 'STRING', 'megfelel, nem felel meg vagy bizonytalan')]),
 ('Védettségi fokozat', 'kód', [('kód', 'STRING', 'például „IP67”')]),
 ('Tisztítási mód', 'megnevezés', [('megnevezés', 'STRING', '')]),
 ('Szabványos céltárgy', 'anyag', [('anyag', 'STRING', '')]),
 ('Szabványos céltárgy', 'vastagság', [('vastagságMm', 'FLOAT', '')]),
 ('Szabványos céltárgy', 'alak', [('alak', 'STRING', '')]),
 ('Szabványos céltárgy', 'oldalhossz', []),
]
attr = o['attributumok']
assert len(attr) == 41
def keres(f, eleje):
    t = [r for r in attr if r[0] == f and r[1].startswith(eleje)]
    assert len(t) == 1, (f, eleje, len(t)); return t[0]
for f, e, _ in P: keres(f, e)
assert len(P) == 41

# technikai (nem ontológiai) azonosítók
AZON = {'Közelítéskapcsoló': [('típuskód', 'STRING', 'egyedi; például „IF5997”'), ('átmérőMm', 'FLOAT', 'származtatott: a betöltő szkript a menetből számolja (M12 → 12); a beépítési szabályhoz kell'), ('gyártó', 'STRING', ''), ('forrás', 'STRING', 'az adatlap URL-je vagy helyi fájlja'), ('forrásDátuma', 'DATE', 'a lekérdezés napja')],
        'Anyag': [('név', 'STRING', 'egyedi; például „acél”, „alumínium”')],
        'Érzékelési elv': [('név', 'STRING', 'egyedi; lásd 4. pont')],
        'Megközelítési irány': [('név', 'STRING', 'egyedi; tengelyirányú, oldalirányú')],
        'Elhelyezés': [('név', 'STRING', 'egyedi; süllyesztett, kiálló')],
        'Szabványos céltárgy': [('név', 'STRING', 'egyedi; például „1 mm-es szénacéllemez”')],
        'Érzékelési feladat': [('azonosító', 'STRING', 'egyedi; például „F1”')],
        'Konfiguráció': [('azonosító', 'STRING', 'egyedi')]}

fogalmak = [f for f, _ in o['fogalmak']]
L = []
w = L.append
w('# Neo4j-séma – munkaváltozat\n')
w('Készült: 2026-11-15, a dolgozat vázának táblázataiból (`dolgozat/eszkozok/dolgozat.js`: 18 fogalom, 20 reláció, 41 attribútum, 2 relációtulajdonság) és a `NAPLO.md` 2026-11-15-i leképezési döntéseiből. '
  'A fájlt Claude állította össze; a leképezési döntések Marcellé, a **javaslatként** jelölt részekről (tulajdonságnevek, technikai azonosítók) Marcell dönt.\n')
w('Kapcsolódó fájlok: `schema.cypher` (korlátok), `tests/szamossag.cypher` (a számosság ellenőrzése).\n')
w('## 1. Leképezési szabályok\n')
w('| Az ontológiában | A Neo4j-ben |\n|---|---|')
for a, b in [('fogalom (osztály)', 'címke'), ('példány', 'csomópont'), ('attribútum', 'csomóponttulajdonság'),
             ('reláció', 'él; a típusa a reláció neve, az iránya a relációtábla szerinti'), ('relációtulajdonság', 'éltulajdonság'),
             ('számosság', 'nem séma: a betöltő szkript tartja be, és a `tests/szamossag.cypher` lekérdezései ellenőrzik (a Neo4j 5 korlátai: egyediség, létezés, kulcs, tulajdonságtípus)'),
             ('alosztály, amelynek sok példánya lesz (a Körülmény és az Alkalmazási követelmény fajtái)', 'több címke, például `:Körülmény:BeépítésiHely`'),
             ('alosztály, amely maga egyetlen dolog (az Érzékelési elv fajtái)', 'csomópont, a hierarchia `EGY_FAJTÁJA` él')]:
    w(f'| {a} | {b} |')
w('')
w('## 2. Elnevezés\n')
w('Ékezetes magyar azonosítók (NAPLO, 2026-11-15): címke PascalCase (`BeépítésiHely`), éltípus csupa nagybetű aláhúzással (`ÉRZÉKELÉSI_ELVE`), tulajdonság camelCase, a mértékegységgel a név végén (`snMm`, `sebességMps`). '
  '**A próba sikerült** (2026-11-15, Neo4j Aura, Cypher 25): az ékezetes címke (`Próba`), éltípus (`ÉRZÉKELÉSI_ELVE`) és tulajdonságnév (`név`) hiba nélkül létrejött, és törölhető volt.\n')
w('## 3. Címkék\n')
w('| Fogalom | Címke | Leképezés | Megjegyzés |\n|---|---|---|---|')
for f in fogalmak:
    if f in KORULMENY: m, mj = 'több címke', 'a Körülmény fajtája'
    elif f == 'Érzékelési elv': m, mj = 'csomópontok + `EGY_FAJTÁJA`', 'lásd 4. pont'
    elif f == 'Alkalmazási követelmény': m, mj = 'több címke', 'fajtái: ' + ', '.join(f'`:AlkalmazásiKövetelmény:{cimke(k)}`' for k in KOVETELMENY_FAJTAI) + '; a példányokat feladatonként a levezető lépés hozza létre csomópontként (R17), mert az R5 (*nem teljesíti*) éle rájuk mutat'
    elif f == 'Körülmény': m, mj = 'címke', 'önálló példánya nincs, mindig valamelyik fajtájával együtt áll'
    else: m, mj = 'címke', ''
    w(f'| {f} | `:{":".join(cimkek(f))}` | {m} | {mj} |')
w('')
w('## 4. Az Érzékelési elv csomópontjai\n')
w('Nyolc csomópont, `:ÉrzékelésiElv` címkével és `név` tulajdonsággal. A fotoelektromos fajtái `EGY_FAJTÁJA` éllel kapcsolódnak hozzá; a lekérdezés ezen át „örökli” a fotoelektromos elvről tárolt tényeket (például `(e)-[:EGY_FAJTÁJA*0..]->()-[:ÉRZÉKELHETI]->(a)`).\n')
w('| név | egy fajtája |\n|---|---|')
for n, sz in ELVEK: w(f'| {n} | {sz or "–"} |')
w('')
w('## 5. Éltípusok\n')
w('| Az. | Kiinduló | Éltípus | Cél | Számosság | Éltulajdonság |\n|---|---|---|---|---|---|')
for r in o['relaciok']:
    m = re.match(r'(.+?) → (.+?) → (.+)$', tiszta(r[1])); src, rel, tgt = m.groups()
    prop = ''
    pm = re.search(r'\{([^}]*)\}', rel)
    if pm: prop = f'`{pm.group(1)}`'; rel = rel[:pm.start()].strip()
    if prop == '`érték`': prop = '`érték` (FLOAT, dimenzió nélküli)'
    if prop == '`indoklás`': prop = '`indoklás` (STRING)'
    w(f'| {r[0]} | `:{cimkek(src)[-1]}` | `{tipus(rel)}` | `:{cimkek(tgt)[-1]}` | {r[3]} | {prop or "–"} |')
w('| – | `:ÉrzékelésiElv` | `EGY_FAJTÁJA` | `:ÉrzékelésiElv` | 0..* : 0..1 | – |')
w('\nA `RENDELKEZIK` három relációt jelöl (R16, R17, R18); a cél címkéje különbözteti meg őket.\n')
w('## 6. Tulajdonságok (Marcell elfogadta, 2026-11-15)\n')
w('| Fogalom | Attribútum | Tulajdonság | Típus | Megjegyzés |\n|---|---|---|---|---|')
for f, e, props in P:
    a = keres(f, e)[1]
    a_rov = a if len(a) < 60 else a[:57] + '…'
    if not props:
        w(f'| {f} | {a_rov} | – | – | nem tárolt: kapcsolónként számított érték, az érzékelőfelület átmérője és 3 · sₙ közül a nagyobb |')
    for i, (n, t, mj) in enumerate(props):
        w(f'| {f if i == 0 else ""} | {a_rov if i == 0 else ""} | `{n}` | {t} | {mj} |')
w('')
w('## 7. Technikai azonosítók (nem ontológiai attribútumok; Marcell elfogadta, 2026-11-15)\n')
w('A betöltéshez és a forrás nyomon követéséhez kellenek (a `neo4j/README.md` szerint minden adat mellé forrás jár); az ontológia attribútumtáblájában nem szerepelnek.\n')
w('| Fogalom | Tulajdonság | Típus | Megjegyzés |\n|---|---|---|---|')
for f, props in AZON.items():
    for i, (n, t, mj) in enumerate(props):
        w(f'| {f if i == 0 else ""} | `{n}` | {t} | {mj} |')
w('')
w('## 8. Korlátok és ellenőrzések\n')
w('- `schema.cypher`: egyediségi korlátok az azonosítókra, tulajdonságtípus-korlátok a szám- és logikai tulajdonságokra. **Lefuttatva 2026-11-15 este a Neo4j Aura Free-ben (Cypher 25): mind a 43 korlát létrejött** (10 `NODE_PROPERTY_UNIQUENESS`, 31 `NODE_PROPERTY_TYPE`, 2 `RELATIONSHIP_PROPERTY_TYPE`).')
w('- `tests/szamossag.cypher`: a relációtábla minden olyan számosságára egy lekérdezés, amelynek alsó határa legalább 1, vagy felső határa véges. Mindegyiknek **üres eredményt** kell adnia.\n')
w('## 9. Nyitott kérdések\n')
for t in [          '**Az sₐ:** tárolt adatlapi érték vagy számított (0,81 · sₙ); most tárolt, és ellenőrző lekérdezés veti össze a szabvány határával.',
          '**A követelmények attribútumai az ontológiában:** a követelménycsomópontok a határértékeiket tárolják (eldőlt 2026-11-15, `02-szabalyok.md`); kérdés, hogy ezek fajtánként bekerüljenek-e az ontológia attribútumtáblájába is.']:
    w(f'- {t}')
w('')
open(f'{OUT}/01-sema.md', 'w', encoding='utf-8').write('\n'.join(L))

# ---- schema.cypher
C = ['// Neo4j-séma: korlátok (munkaváltozat, 2026-11-15). Leírás: 01-sema.md.',
     '// A korlátnevek ékezet nélküliek; a címkék és tulajdonságok ékezetesek (az ékezetes próba sikerült, 2026-11-15).', '', '// Egyediség']
uniq = [('Közelítéskapcsoló', 'típuskód'), ('ÉrzékelésiElv', 'név'), ('Anyag', 'név'), ('MegközelítésiIrány', 'név'), ('Elhelyezés', 'név'),
        ('SzabványosCéltárgy', 'név'), ('VédettségiFokozat', 'kód'), ('TisztításiMód', 'megnevezés'), ('ÉrzékelésiFeladat', 'azonosító'), ('Konfiguráció', 'azonosító')]
import unicodedata
def ascii_(s): return unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode().lower()
for l, p in uniq:
    C.append(f'CREATE CONSTRAINT {ascii_(l)}_{ascii_(p)}_egyedi IF NOT EXISTS FOR (n:{l}) REQUIRE n.{p} IS UNIQUE;')
C += ['', '// Tulajdonságtípus (Neo4j 5.9-től; ha a futtató környezet nem támogatja, ez a rész kihagyható)']
for f, e, props in P:
    lab = cimkek(f)[-1]
    for n, t, _ in props:
        if t in ('FLOAT', 'INTEGER', 'BOOLEAN'):
            C.append(f'CREATE CONSTRAINT {ascii_(lab)}_{ascii_(n)}_tipus IF NOT EXISTS FOR (n:{lab}) REQUIRE n.{n} IS :: {t};')
C.append('CREATE CONSTRAINT korrekcios_tenyezoje_ertek_tipus IF NOT EXISTS FOR ()-[r:KORREKCIÓS_TÉNYEZŐJE]-() REQUIRE r.érték IS :: FLOAT;')
C.append('CREATE CONSTRAINT nem_teljesiti_indoklas_tipus IF NOT EXISTS FOR ()-[r:NEM_TELJESÍTI]-() REQUIRE r.indoklás IS :: STRING;')
open(f'{OUT}/schema.cypher', 'w', encoding='utf-8').write('\n'.join(C) + '\n')

# ---- tests/szamossag.cypher
T = ['// A relációtábla számosságának ellenőrzése (munkaváltozat, 2026-11-15; a 3. táblázatból generálva).',
     '// Minden lekérdezésnek ÜRES eredményt kell adnia. A Neo4j a számosságot korláttal nem tudja kikötni (01-sema.md, 1. pont).',
     '// Az Érzékelési elv relációinál a levélcsomópontokat vizsgáljuk, és az EGY_FAJTÁJA élen át örökölt kapcsolatot is beszámítjuk.', '']
def hatar(s):
    lo, hi = s.split('..'); return int(lo), (None if hi == '*' else int(hi))
for r in o['relaciok']:
    m = re.match(r'(.+?) → (.+?) → (.+)$', tiszta(r[1])); src, rel, tgt = m.groups()
    rel = re.sub(r'\s*\{[^}]*\}', '', rel).strip()
    S, R, G = cimkek(src)[-1], tipus(rel), cimkek(tgt)[-1]
    bal, jobb = [x.strip() for x in r[3].split(':')]
    (blo, bhi), (jlo, jhi) = hatar(bal), hatar(jobb)
    if jlo >= 1 or jhi is not None:
        felt = ' OR '.join(x for x in [f'n < {jlo}' if jlo >= 1 else '', f'n > {jhi}' if jhi is not None else ''] if x)
        if S == 'ÉrzékelésiElv':
            T.append(f'// {r[0]}, jobb oldal ({jobb}): egy {src} hány {tgt} felé mutat')
            T.append(f'MATCH (x:{S}) WHERE NOT ()-[:EGY_FAJTÁJA]->(x)\nOPTIONAL MATCH (x)-[:EGY_FAJTÁJA*0..]->(:{S})-[:{R}]->(t:{G})\nWITH x, count(DISTINCT t) AS n WHERE {felt}\nRETURN \'{r[0]} jobb\' AS ellenőrzés, x.név AS csomópont, n;\n')
        else:
            T.append(f'// {r[0]}, jobb oldal ({jobb}): egy {src} hány {tgt} felé mutat')
            T.append(f'MATCH (x:{S})\nOPTIONAL MATCH (x)-[:{R}]->(t:{G})\nWITH x, count(DISTINCT t) AS n WHERE {felt}\nRETURN \'{r[0]} jobb\' AS ellenőrzés, elementId(x) AS csomópont, n;\n')
    if blo >= 1 or bhi is not None:
        felt = ' OR '.join(x for x in [f'n < {blo}' if blo >= 1 else '', f'n > {bhi}' if bhi is not None else ''] if x)
        T.append(f'// {r[0]}, bal oldal ({bal}): egy {tgt} felé hány {src} mutat')
        T.append(f'MATCH (t:{G})\nOPTIONAL MATCH (x:{S})-[:{R}]->(t)\nWITH t, count(DISTINCT x) AS n WHERE {felt}\nRETURN \'{r[0]} bal\' AS ellenőrzés, elementId(t) AS csomópont, n;\n')
open(f'{OUT}/tests/szamossag.cypher', 'w', encoding='utf-8').write('\n'.join(T))
print('kész')
