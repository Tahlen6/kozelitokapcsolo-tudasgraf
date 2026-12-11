# [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
"""A 3. kompetenciakérdés kiértékelése: a paraméteralapú kereső felhasználói stratégiái a referenciához mérve.

Használat (a projekt gyökeréből):  python3 neo4j/eszkozok/kiertekeles_kq03.py
Adat: neo4j/data/kapcsolok.csv, neo4j/data/korrekcios_tenyezok.csv (ugyanazok, mint a tudásgráfé).
Referencia: az adatlapok adataiból a szabvány szerint: alkalmas, ha az elv érzékeli az anyagot,
van tényező, és sₐ · k ≥ a szükséges távolság; nem alkalmas, ha nincs tényező, de az sₐ is kisebb (k ≤ 1);
bizonytalan, ha nincs tényező vagy sₐ; különben nem alkalmas.
Hibák: a találatok között minden, ami a referencia szerint nem alkalmas vagy bizonytalan (a bizonytalan kiadása is hiba);
a találatokon kívül minden alkalmas kapcsoló.
A stratégiák (V1–V4) a kiértékelés előtt rögzítve.
"""
import csv
from pathlib import Path

GYOKER = Path(__file__).resolve().parents[2]
ADAT = GYOKER / 'neo4j' / 'data'
FEMEK = ['acél', 'rozsdamentes acél', 'alumínium', 'réz', 'sárgaréz']
NEMFEMEK = ['víz', 'PVC', 'olaj', 'üveg', 'kerámia', 'alkohol', 'fa']
ERZEKELI = {'induktív': set(FEMEK), 'kapacitív': set(FEMEK + NEMFEMEK)}  # R6, a betöltés szerint

K = {r['típuskód']: r for r in csv.DictReader(open(ADAT / 'kapcsolok.csv', encoding='utf-8'))}
T = {}
for r in csv.DictReader(open(ADAT / 'korrekcios_tenyezok.csv', encoding='utf-8')):
    if r['érték'].strip():
        for a in (FEMEK if r['anyag'] == 'fém' else [r['anyag']]):
            T[(r['típuskód'], a)] = float(r['érték'])


def szam(kod, mezo):
    v = K[kod][mezo].strip()
    return float(v) if v else None


def referencia(kod, anyag, tav):
    if anyag not in ERZEKELI[K[kod]['érzékelésiElv']]:
        return 'nem alkalmas'
    sa, k = szam(kod, 'saMaxMm'), T.get((kod, anyag))
    if k is None and sa is not None and sa < tav:
        return 'nem alkalmas'  # a tényező legfeljebb 1, így tényező nélkül is eldönthető
    if sa is None or k is None:
        return 'bizonytalan'
    return 'alkalmas' if sa * k >= tav else 'nem alkalmas'


def tenyezo1(kod):
    return all(T.get((kod, m)) == 1.0 for m in FEMEK)


def sn_legalabb(kod, h):
    sn = szam(kod, 'snMm')
    return sn is not None and sn >= h


STRATEGIAK = {
    'V1 induktív, sₙ ≥ 8 mm': lambda c: K[c]['érzékelésiElv'] == 'induktív' and sn_legalabb(c, 8),
    'V2 induktív + kapacitív, sₙ ≥ 8 mm': lambda c: sn_legalabb(c, 8),
    'V3 sₙ ≥ 8 mm + tényező = 1': lambda c: sn_legalabb(c, 8) and tenyezo1(c),
    'V4 induktív, kerülőút: sₙ ≥ 24,7 mm': lambda c: K[c]['érzékelésiElv'] == 'induktív' and sn_legalabb(c, 24.7),
}


def main(anyag='alumínium', tav=8.0):
    ref = {c: referencia(c, anyag, tav) for c in K}
    print(f'Referencia ({anyag}, {tav} mm):', {e: sorted(c for c in K if ref[c] == e) for e in ('alkalmas', 'bizonytalan')})
    for nev, fn in STRATEGIAK.items():
        hits = [c for c in K if fn(c)]
        rossz = [c for c in hits if ref[c] != 'alkalmas']
        kimaradt = [c for c in K if ref[c] == 'alkalmas' and c not in hits]
        print(f'{nev}: találat {len(hits)}, helyes {len(hits) - len(rossz)}, hibás a találatok között {rossz}, kimaradt alkalmas {kimaradt}')


if __name__ == '__main__':
    main()
