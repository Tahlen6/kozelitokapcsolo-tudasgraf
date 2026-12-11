# [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
"""Az esettanulmány (6. fejezet) referenciaválasza: a három feladat minden kapcsolóra, a tudásgráftól függetlenül.

Használat (a projekt gyökeréből):  python3 neo4j/eszkozok/esettanulmany_referencia.py
Adat: neo4j/data/*.csv; a feladatok: a dolgozat 12. táblázata; a szabályok: a dolgozat 8. táblázata.
"""
import csv
from pathlib import Path

GYOKER = Path(__file__).resolve().parents[2]
ADAT = GYOKER / 'neo4j' / 'data'
FEMEK = ['acél', 'rozsdamentes acél', 'alumínium', 'réz', 'sárgaréz']
NEMFEMEK = ['víz', 'PVC', 'olaj', 'üveg', 'kerámia', 'alkohol', 'fa']
ERZEKELI = {'induktív': set(FEMEK), 'kapacitív': set(FEMEK + NEMFEMEK)}
MUKODTETHETO = {'induktív': {'tengelyirányú', 'oldalirányú'}, 'kapacitív': {'tengelyirányú', 'oldalirányú'}}

K = {r['típuskód']: r for r in csv.DictReader(open(ADAT / 'kapcsolok.csv', encoding='utf-8'))}
T = {}
for r in csv.DictReader(open(ADAT / 'korrekcios_tenyezok.csv', encoding='utf-8')):
    if r['érték'].strip():
        for a in (FEMEK if r['anyag'] == 'fém' else [r['anyag']]):
            T[(r['típuskód'], a)] = float(r['érték'])

CELLA = dict(tapV=24.0, aramnem='DC', plcHatarMa=1.5, bemenet='PNP', csatlakozo=('M12', 'A', 3), homMin=5.0, homMax=40.0)
FELADATOK = [
    dict(nev='1. alumínium munkadarab', anyag='alumínium', tav=8.0, kornyezo='alumínium', elhelyezes='süllyesztett', irany='oldalirányú', szuksegesHz=1 / 120, oldal=None),
    dict(nev='2. befogó helyzete', anyag='acél', tav=5.0, kornyezo='acél', elhelyezes='süllyesztett', irany='tengelyirányú', szuksegesHz=1 / 120, oldal=39.5),
    dict(nev='3. hűtőfolyadék-szint', anyag='víz', tav=5.0, kornyezo='acél', elhelyezes='kiálló', irany='tengelyirányú', szuksegesHz=0.0, oldal=None),
]


def sz(kod, mezo):
    v = K[kod][mezo].strip()
    return float(v) if v else None


def kriteriumok(kod, f):
    r = K[kod]; elv = r['érzékelésiElv']; out = {}
    sa, k = sz(kod, 'saMaxMm'), T.get((kod, f['anyag']))
    if f['anyag'] not in ERZEKELI[elv]: out['távolság'] = 'nem alkalmas'
    elif k is None and sa is not None and sa < f['tav']: out['távolság'] = 'nem alkalmas'
    elif k is None or sa is None: out['távolság'] = 'bizonytalan'
    else: out['távolság'] = 'alkalmas' if sa * k >= f['tav'] else 'nem alkalmas'
    if f['elhelyezes'] == 'kiálló' or f['kornyezo'] not in ERZEKELI[elv] or 'süllyesztett' in r['elhelyezhető']:
        out['beépítés'] = 'alkalmas'
    else:
        out['beépítés'] = 'nem alkalmas'
    umin, umax, vez, ir = sz(kod, 'üzemiFeszültségMinV'), sz(kod, 'üzemiFeszültségMaxV'), r['vezetékszám'].strip(), sz(kod, 'kikapcsoltÁramMa')
    if umin is None or umax is None or not r['áramnem'].strip() or not vez: out['villamos'] = 'bizonytalan'
    elif not (umin <= CELLA['tapV'] <= umax) or CELLA['aramnem'] not in r['áramnem']: out['villamos'] = 'nem alkalmas'
    elif int(vez) == 2 and ir is None: out['villamos'] = 'bizonytalan'
    elif int(vez) == 2 and ir > CELLA['plcHatarMa']: out['villamos'] = 'nem alkalmas'
    else: out['villamos'] = 'alkalmas'
    fr = sz(kod, 'kapcsolásiFrekvenciaHz')
    out['frekvencia'] = 'bizonytalan' if fr is None else ('alkalmas' if fr >= f['szuksegesHz'] else 'nem alkalmas')
    out['irány'] = 'alkalmas' if f['irany'] in MUKODTETHETO[elv] else 'nem alkalmas'
    # 9. kérdés: szabványos céltárgy = max(házátmérő, 3 sₙ); alkalmas, ha acél és legalább akkora
    sn, d = sz(kod, 'snMm'), sz(kod, 'átmérőMm')
    if sn is None or d is None or f['anyag'] != 'acél' or f['oldal'] is None: out['céltárgyméret'] = 'bizonytalan'
    else: out['céltárgyméret'] = 'alkalmas' if f['oldal'] >= max(d, 3 * sn) else 'bizonytalan'
    kim = r['kimenetTípusa'].strip()
    out['PLC-bemenet'] = 'bizonytalan' if not kim else ('alkalmas' if kim in (CELLA['bemenet'], 'PNP/NPN') else 'nem alkalmas')
    m, kd, e = r['csatlakozóMéret'].strip(), r['csatlakozóKódolás'].strip(), r['érintkezőkSzáma'].strip()
    cm, ck, ce = CELLA['csatlakozo']
    if m == 'kábel' or (m and m != cm) or (e and int(float(e)) != ce) or (kd and kd != ck): out['csatlakozó'] = 'nem alkalmas'
    elif not m or not e or not kd: out['csatlakozó'] = 'bizonytalan'
    else: out['csatlakozó'] = 'alkalmas'
    hmin, hmax = sz(kod, 'hőmérsékletMinC'), sz(kod, 'hőmérsékletMaxC')
    out['hőmérséklet'] = 'bizonytalan' if hmin is None or hmax is None else ('alkalmas' if hmin <= CELLA['homMin'] and hmax >= CELLA['homMax'] else 'nem alkalmas')
    return out


def osszesit(kr):
    v = kr.values()
    return 'nem alkalmas' if 'nem alkalmas' in v else ('bizonytalan' if 'bizonytalan' in v else 'alkalmas')


if __name__ == '__main__':
    for f in FELADATOK:
        print('==', f['nev'])
        for kod in K:
            kr = kriteriumok(kod, f); e = osszesit(kr)
            okok = [n for n, x in kr.items() if x != 'alkalmas']
            print(f'  {e:13} {kod:18} {", ".join(n + ": " + kr[n] for n in okok) or "minden követelmény teljesül"}')
