# [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
"""A számosság-ellenőrzés egyetlen lekérdezésben (neo4j/tests/szamossag_egyben.cypher).

Használat (a projekt gyökeréből):  python3 neo4j/eszkozok/teszt_egyben.py
A tests/szamossag.cypher 20 lekérdezését UNION ALL-lal fűzi össze, így az Aurában egy táblázatot kapunk:
minden sor egy szabálysértés, az üres táblázat azt jelenti, hogy minden ellenőrzés teljesül.
Az elementId helyett a csomópont olvasható azonosítóját írja ki (név, típuskód, kód, azonosító, megnevezés).
A KIMONDOTT_HIANYOK sorai „kimondott hiány” állapotot kapnak, minden más sor „HIBA”.
A teszt akkor megy át, ha nincs „HIBA” sor.
"""
from pathlib import Path

GYOKER = Path(__file__).resolve().parents[2]
BE = GYOKER / 'neo4j' / 'tests' / 'szamossag.cypher'
KI = GYOKER / 'neo4j' / 'tests' / 'szamossag_egyben.cypher'

# Ismert, a dolgozatban kimondott hiányok: (ellenőrzés, csomópont, a döntés helye)
KIMONDOTT_HIANYOK = [
    ('R6 jobb', 'D típus (diffúz reflektív)', 'NAPLO 2026-11-17: a fotoelektromos elvnél az optikai jellemző dönt, nem az anyag'),
    ('R6 jobb', 'R típus (retroreflektív)', 'NAPLO 2026-11-17: a fotoelektromos elvnél az optikai jellemző dönt, nem az anyag'),
    ('R6 jobb', 'T típus (átmenő sugaras)', 'NAPLO 2026-11-17: a fotoelektromos elvnél az optikai jellemző dönt, nem az anyag'),
]


def olvashato(valtozo):
    return (f'coalesce({valtozo}.név, {valtozo}.típuskód, {valtozo}.kód, {valtozo}.azonosító, '
            f'{valtozo}.megnevezés, elementId({valtozo}))')


def main():
    reszek = []
    # A megjegyzéssorokat a szétvágás előtt kell kiszedni, mert a fejlécben is van pontosvessző.
    kod = '\n'.join(s for s in BE.read_text(encoding='utf-8').splitlines() if not s.lstrip().startswith('//'))
    for blokk in kod.split(';'):
        sorok = [s for s in blokk.strip().splitlines() if s.strip()]
        if not sorok:
            continue
        q = '\n'.join(sorok)
        q = q.replace('elementId(x) AS csomópont', f'{olvashato("x")} AS csomópont')
        q = q.replace('elementId(t) AS csomópont', f'{olvashato("t")} AS csomópont')
        q = q.replace('x.név AS csomópont', f'{olvashato("x")} AS csomópont')
        reszek.append(q)
    fej = ('// A számosság-ellenőrzés egy lekérdezésben (generálva: neo4j/eszkozok/teszt_egyben.py a tests/szamossag.cypher-ből).\n'
           f'// {len(reszek)} ellenőrzés. Minden sor egy szabálysértés. A teszt átment, ha nincs HIBA állapotú sor.\n'
           '// Kimondott hiányok (a dolgozatban korlátként szerepelnek):\n'
           + ''.join(f'//   {e} – {c}: {m}\n' for e, c, m in KIMONDOTT_HIANYOK))
    lista = '[' + ', '.join(f'["{e}", "{c}"]' for e, c, _ in KIMONDOTT_HIANYOK) + ']'
    test = ('CALL () {\n' + '\nUNION ALL\n'.join(reszek) + '\n}\n'
            f'RETURN CASE WHEN [ellenőrzés, csomópont] IN {lista} THEN "kimondott hiány" ELSE "HIBA" END AS állapot,\n'
            '       ellenőrzés, csomópont, n\n'
            'ORDER BY állapot, ellenőrzés, csomópont;\n')
    KI.write_text(fej + test, encoding='utf-8')
    print(f'kész: {KI} ({len(reszek)} ellenőrzés)')


if __name__ == '__main__':
    main()
