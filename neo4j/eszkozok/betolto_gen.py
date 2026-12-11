# [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
"""A betöltő Cypher-szkript (neo4j/load.cypher) előállítása a termékadat-CSV-kből.

Használat (a projekt gyökeréből):  python3 neo4j/eszkozok/betolto_gen.py
A kimenet újrafuttatható (MERGE), az Aura lekérdezőablakába bemásolható.
Leképezés: neo4j/01-sema.md.
"""
import csv
import json
from pathlib import Path

GYOKER = Path(__file__).resolve().parents[2]
ADAT = GYOKER / 'neo4j' / 'data'
KI = GYOKER / 'neo4j' / 'load.cypher'

FEMEK = ['acél', 'rozsdamentes acél', 'alumínium', 'réz', 'sárgaréz']
NEMFEMEK = ['víz', 'PVC', 'olaj', 'üveg', 'kerámia', 'alkohol', 'fa']

# R7: melyik elv honnan működtethető
NEGY_ELV = ['induktív', 'kapacitív', 'ultrahangos', 'nem mechanikus mágneses']
MUKODTETHETO = ([[e, i] for e in NEGY_ELV for i in ('tengelyirányú', 'oldalirányú')]
                + [['D típus (diffúz reflektív)', 'tengelyirányú'], ['D típus (diffúz reflektív)', 'oldalirányú'],
                   ['R típus (retroreflektív)', 'oldalirányú'], ['T típus (átmenő sugaras)', 'oldalirányú']])

# R14: melyik tisztítási mód melyik IP-kódot fogadja el
TISZTITAS = [{'m': 'vízsugaras mosás', 'ip': ['IP65', 'IP67']},
             {'m': 'nagynyomású, forró vizes mosás', 'ip': ['IP69K']}]

# Tulajdonságok és Neo4j-típusuk (01-sema.md, 6. pont); a FLOAT-korlát miatt a számokat lebegőpontosként írjuk ki.
FLOAT = ['átmérőMm', 'hosszMm', 'snMm', 'saMaxMm', 'kapcsolásiFrekvenciaHz', 'üzemiFeszültségMinV',
         'üzemiFeszültségMaxV', 'kikapcsoltÁramMa', 'hőmérsékletMinC', 'hőmérsékletMaxC']
INTEGER = ['vezetékszám', 'érintkezőkSzáma']
STRING = ['gyártó', 'menet', 'kimenetTípusa', 'csatlakozóMéret', 'csatlakozóKódolás', 'áramnem', 'forrás']


def cypher_ertek(v):
    """Python-érték Cypher-literálként (a kulcsok ékezetesek, ezért backtick nélkül is érvényesek)."""
    if isinstance(v, str):
        return json.dumps(v, ensure_ascii=False)
    if isinstance(v, float):
        return repr(v)
    if isinstance(v, int):
        return str(v)
    if isinstance(v, list):
        return '[' + ', '.join(cypher_ertek(x) for x in v) + ']'
    if isinstance(v, dict):
        return '{' + ', '.join(f'{k}: {cypher_ertek(x)}' for k, x in v.items()) + '}'
    raise TypeError(v)


def kapcsolok():
    out = []
    for r in csv.DictReader(open(ADAT / 'kapcsolok.csv', encoding='utf-8')):
        p = {'típuskód': r['típuskód']}
        for k in STRING:
            if r[k].strip():
                p[k] = r[k].strip()
        for k in FLOAT:
            if r[k].strip():
                p[k] = float(r[k])
        for k in INTEGER:
            if r[k].strip():
                p[k] = int(float(r[k]))
        out.append({
            'p': p,
            'datum': r['forrásDátuma'],
            'elv': r['érzékelésiElv'],
            'elhelyezes': [x for x in r['elhelyezhető'].split(';') if x],
            'ip': [x for x in r['védettség'].split(';') if x],
        })
    return out


def tenyezok():
    """Korrekciós tényezők; a kapacitív adatlapok „Metal” sora mind az öt fémre vonatkozik;
      üres érték (például a fa tartománya) nem kap élt, így a szabály „bizonytalan”-t ad."""
    out = []
    for r in csv.DictReader(open(ADAT / 'korrekcios_tenyezok.csv', encoding='utf-8')):
        if not r['érték'].strip():
            continue
        anyagok = FEMEK if r['anyag'] == 'fém' else [r['anyag']]
        for a in anyagok:
            out.append({'t': r['típuskód'], 'a': a, 'e': float(r['érték'])})
    return out


def main():
    k = kapcsolok()
    t = tenyezok()
    ipk = sorted({ip for x in k for ip in x['ip']})
    S = []
    w = S.append
    w('// Betöltő szkript (generálva: neo4j/eszkozok/betolto_gen.py). Újrafuttatható: MERGE.')
    w('// Előfeltétel: a schema.cypher korlátai. Utána: tests/szamossag_egyben.cypher.')
    w('')
    w('// 1. Az Érzékelési elv csomópontjai és az egy fajtája élek (NAPLO, 2026-11-15: B változat)')
    w('UNWIND ["induktív", "kapacitív", "ultrahangos", "fotoelektromos", "D típus (diffúz reflektív)", '
      '"R típus (retroreflektív)", "T típus (átmenő sugaras)", "nem mechanikus mágneses"] AS név\n'
      'MERGE (:ÉrzékelésiElv {név: név});')
    w('MATCH (f:ÉrzékelésiElv {név: "fotoelektromos"})\n'
      'UNWIND ["D típus (diffúz reflektív)", "R típus (retroreflektív)", "T típus (átmenő sugaras)"] AS név\n'
      'MATCH (e:ÉrzékelésiElv {név: név})\nMERGE (e)-[:EGY_FAJTÁJA]->(f);')
    w('')
    w('// 2. Elhelyezés, anyag, védettségi fokozat')
    w('UNWIND ["süllyesztett", "kiálló"] AS név MERGE (:Elhelyezés {név: név});')
    w(f'UNWIND {cypher_ertek(FEMEK)} AS név MERGE (a:Anyag {{név: név}}) SET a.vezető = true;')
    w(f'UNWIND {cypher_ertek(NEMFEMEK)} AS név MERGE (:Anyag {{név: név}});')
    w(f'UNWIND {cypher_ertek(ipk)} AS kód MERGE (:VédettségiFokozat {{kód: kód}});')
    w('')
    w('// 3. Mit érzékelhet az elv (R6) [OM]: az induktív a fémeket, a kapacitív a fémeket és a nemfémeket is')
    w(f'MATCH (e:ÉrzékelésiElv {{név: "induktív"}}) UNWIND {cypher_ertek(FEMEK)} AS név\n'
      'MATCH (a:Anyag {név: név}) MERGE (e)-[:ÉRZÉKELHETI]->(a);')
    w(f'MATCH (e:ÉrzékelésiElv {{név: "kapacitív"}}) UNWIND {cypher_ertek(FEMEK + NEMFEMEK)} AS név\n'
      'MATCH (a:Anyag {név: név}) MERGE (e)-[:ÉRZÉKELHETI]->(a);')
    w('// 3b. Az ultrahangos és a mágneses elv (R6, NAPLO 2026-11-17)')
    w('//    Ultrahangos: az ultrahangot visszaverő vagy megszakító szilárd és folyékony tárgyak [SZ, 3.1.1.3. pont, 17. o., 3.2.7–3.2.8. pont, 19. o.].')
    w('//    A 12 anyag mind szilárd vagy folyékony, egyik sem erősen hangelnyelő [OM-UH: a szín és az átlátszóság nem számít, üveg és fekete műanyag')
    w('//    ugyanúgy, nehezen érzékelhető csak az erősen hangelnyelő anyag, például friss hó, üveggyapot].')
    w(f'MATCH (e:ÉrzékelésiElv {{név: "ultrahangos"}}) UNWIND {cypher_ertek(FEMEK + NEMFEMEK)} AS név\n'
      'MATCH (a:Anyag {név: név}) MERGE (e)-[:ÉRZÉKELHETI]->(a);')
    w('//    Nem mechanikus mágneses: mágneses teret érzékel [SZ, 3.1.1.5. pont, 18. o.], a céltárgyat a gyártó adja meg [SZ, 9.3.2.1.5. pont, 58. o.].')
    w('//    A 12 anyag egyikének sincs saját mágneses tere, ezért új Anyag-csomópont: állandó mágnes (A17: saját mágneses tér = igen).')
    w('MERGE (a:Anyag {név: "állandó mágnes"}) SET a.sajátMágnesesTér = true\n'
      'WITH a MATCH (e:ÉrzékelésiElv {név: "nem mechanikus mágneses"}) MERGE (e)-[:ÉRZÉKELHETI]->(a);')
    w('')
    w('// 4. Megközelítési irányok [SZ, 3.3.2. pont, 21. o., 3.3.3. pont, 22. o.] és hogy melyik elv honnan működtethető (R7)')
    w('//    D típus: tengely- és oldalirányú [SZ, 3.1.1.4.1. pont, 18. o.], R és T típus: oldalirányú [SZ, 3.1.1.4.2–3.1.1.4.3. pont, 18. o.]')
    w('//    induktív, kapacitív, ultrahangos, mágneses: tengelyirányú [SZ, 3.3.1. pont, 20. o., 9.4.1.1. pont, 65. o.],')
    w('//    oldalirányú [SZ, 9.5.2. pont, 70. o.: a céltárgyak az érzékelőfelület előtt haladnak el, értelmezés, Marcell elfogadta, 2026-11-17]')
    w('UNWIND ["tengelyirányú", "oldalirányú"] AS név MERGE (:MegközelítésiIrány {név: név});')
    w(f'UNWIND {cypher_ertek(MUKODTETHETO)} AS pár\n'
      'MATCH (e:ÉrzékelésiElv {név: pár[0]}), (i:MegközelítésiIrány {név: pár[1]})\n'
      'MERGE (e)-[:MŰKÖDTETHETŐ]->(i);')
    w('')
    w('// 5. A szabványos céltárgy induktív és kapacitív kapcsolóhoz (R8) [SZ, 9.3.2.1.2. pont, 56–57. o.]')
    w('MERGE (c:SzabványosCéltárgy {név: "1 mm-es szénacéllemez, négyzet"})\n'
      'SET c.anyag = "szénacél", c.vastagságMm = 1.0, c.alak = "négyzet"\n'
      'WITH c MATCH (e:ÉrzékelésiElv) WHERE e.név IN ["induktív", "kapacitív"]\n'
      'MERGE (e)-[:SZABVÁNYOS_CÉLTÁRGYA]->(c);')
    w('')
    w(f'// 6. A {len(k)} kapcsoló a tulajdonságaival, az elvével, az elhelyezésével és a védettségével')
    w(f'UNWIND {cypher_ertek([{"p": x["p"], "datum": x["datum"], "elv": x["elv"], "elhelyezes": x["elhelyezes"], "ip": x["ip"]} for x in k])} AS sor\n'
      'MERGE (k:Közelítéskapcsoló {típuskód: sor.p.típuskód})\n'
      'SET k += sor.p, k.forrásDátuma = date(sor.datum)\n'
      'WITH k, sor\n'
      'MATCH (e:ÉrzékelésiElv {név: sor.elv}) MERGE (k)-[:ÉRZÉKELÉSI_ELVE]->(e)\n'
      'WITH k, sor\n'
      'UNWIND sor.elhelyezes AS eh MATCH (h:Elhelyezés {név: eh}) MERGE (k)-[:ELHELYEZHETŐ]->(h)\n'
      'WITH DISTINCT k, sor\n'
      'UNWIND sor.ip AS kód MATCH (v:VédettségiFokozat {kód: kód}) MERGE (k)-[:VÉDETTSÉGE]->(v);')
    w('')
    w(f'// 7. A {len(t)} korrekciós tényező (R2, éltulajdonság: érték)')
    w(f'UNWIND {cypher_ertek(t)} AS sor\n'
      'MATCH (k:Közelítéskapcsoló {típuskód: sor.t}), (a:Anyag {név: sor.a})\n'
      'MERGE (k)-[r:KORREKCIÓS_TÉNYEZŐJE]->(a) SET r.érték = sor.e;')
    w('')
    w('// 7b. Tisztítási módok és az elfogadott védettségi fokozatok (R14) [BA: Baumer, Protection classes, megnézve 2026-11-22]')
    w('//    vízsugaras mosás: IP65 (vízsugár bármely irányból) és IP67 (a Baumer szerint az alacsonyabb fokozatokat is teljesíti)')
    w('//    nagynyomású, forró vizes mosás: IP69K (80–100 bar, +80 °C, a vizsgálat eltér a többitől)')
    w('//    Ahol a forrás nem mond semmit (például IP68 és vízsugár), ott nincs él: nyílt világ (Marcell, 2026-11-22).')
    w(f'UNWIND {cypher_ertek(TISZTITAS)} AS sor\n'
      'MERGE (t:TisztításiMód {megnevezés: sor.m})\n'
      'WITH t, sor UNWIND sor.ip AS kód\n'
      'MATCH (v:VédettségiFokozat {kód: kód}) MERGE (t)-[:ELFOGADJA]->(v);')
    w('')
    w('// 8. Ellenőrzés: darabszámok címkénként és éltípusonként')
    w('MATCH (n) UNWIND labels(n) AS címke RETURN címke, count(*) AS db ORDER BY címke;')
    w('MATCH ()-[r]->() RETURN type(r) AS éltípus, count(*) AS db ORDER BY éltípus;')
    KI.write_text('\n'.join(S) + '\n', encoding='utf-8')
    print(f'kész: {KI} ({len(k)} kapcsoló, {len(t)} tényező, {len(ipk)} IP-kód)')


if __name__ == '__main__':
    main()
