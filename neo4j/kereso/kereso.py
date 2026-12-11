# [AI3] A keresési stratégiák sajátok; a kódot az asszisztenstől (Claude) kapott részletekből állítottam össze. Részletek: README.md
# A paraméteralapú kereső
import csv
from pathlib import Path

# Az adatmappa a szkript helyéhez képest: neo4j/kereso/ → neo4j/data/
ADAT = Path(__file__).parent.parent / "data"

with open(ADAT / "kapcsolok.csv", encoding="utf-8") as f:
    kapcsolok = list(csv.DictReader(f))

with open(ADAT / "korrekcios_tenyezok.csv", encoding="utf-8") as f:
    tenyezok = list(csv.DictReader(f))

# A referencia: kérdésenként és próbánként minden kapcsoló ítélete (alkalmas, nem alkalmas, bizonytalan)
with open(Path(__file__).parent / "referencia.csv", encoding="utf-8") as f:
    referencia_sorok = list(csv.DictReader(f))

FEMEK = ["acél", "rozsdamentes acél", "alumínium", "réz", "sárgaréz"]


def tenyezo(tipuskod, anyag):
    """A kapcsoló korrekciós tényezője az adott anyagra, szövegként; üres, ha nincs adat.
    A SICK kapacitívnál a „fém” (Metal) tényező mind az öt fémre érvényes."""
    for r in tenyezok:
        if r["típuskód"] == tipuskod:
            if r["anyag"] == anyag or (r["anyag"] == "fém" and anyag in FEMEK):
                return r["érték"]
    return ""


def atmegy(kapcsolo, mezo, muvelet, ertek):
    """Igaz, ha a kapcsoló átmegy a szűrőn. Ha a mező üres, kiesik (a dolgozat szabálya)."""
    if mezo.startswith("tényező:"):
        adat = tenyezo(kapcsolo["típuskód"], mezo.split(":")[1])
    else:
        adat = kapcsolo[mezo]
    if adat == "":
        return False
    if muvelet == ">=":
        return float(adat) >= ertek
    if muvelet == "<=":
        return float(adat) <= ertek
    if muvelet == "=":
        return adat == ertek
    if muvelet == "egyike":
        # A mezőben több érték is lehet pontosvesszővel elválasztva, például "IP65;IP67".
        for e in adat.split(";"):
            if e in ertek:
                return True
        return False
    raise ValueError("Ismeretlen művelet: " + muvelet)


def keres(elv, szurok):
    """Egy keresés: az adott elv kapcsolói közül azok, amelyek minden szűrőn átmennek."""
    talalatok = []
    for k in kapcsolok:
        if elv is not None and k["érzékelésiElv"] != elv:
            continue
        jo = True
        for mezo, muvelet, ertek in szurok:
            if not atmegy(k, mezo, muvelet, ertek):
                jo = False
        if jo:
            talalatok.append(k["típuskód"])
    return talalatok


def strategia(keresesek):
    """Egy felhasználói stratégia: egy vagy több keresés találatai együtt, ismétlés nélkül."""
    osszes = []
    for elv, szurok in keresesek:
        for t in keres(elv, szurok):
            if t not in osszes:
                osszes.append(t)
    return osszes


def referencia(kerdes, proba):
    """A referencia egy próbára: szótár, típuskód → ítélet."""
    ref = {}
    for r in referencia_sorok:
        if r["kérdés"] == kerdes and r["próba"] == proba:
            ref[r["típuskód"]] = r["ítélet"]
    if not ref:
        raise ValueError("Nincs ilyen próba a referenciában: " + kerdes + ", " + proba)
    return ref


def ertekel(talalatok, referencia):
    """A találati lista összevetése a referenciával: a dolgozat táblázatának három száma."""
    nem_alkalmas = 0
    bizonytalan = 0
    kimarad = 0
    for tipus, itelet in referencia.items():
        if tipus in talalatok:
            if itelet == "nem alkalmas":
                nem_alkalmas += 1
            elif itelet == "bizonytalan":
                bizonytalan += 1
        elif itelet == "alkalmas":
            kimarad += 1
    return nem_alkalmas, bizonytalan, kimarad


# A stratégiák a dolgozat 14. táblázata szerint. Egy sor:
# (kérdés, próba a referencia.csv-ből, felhasználó, keresések, a táblázat száma: (nem alkalmas, bizonytalan, kimarad))
STRATEGIAK = [
    ("6", "vízsugaras mosás", "csak a feladatot ismeri", [(None, [("védettség", "egyike", ["IP69K"])])], (0, 2, 9)),
    ("6", "vízsugaras mosás", "a termékről is tud", [(None, [("védettség", "egyike", ["IP65", "IP66", "IP67"])])], (0, 0, 0)),
    ("15", "−10 … +60 °C", "csak a feladatot ismeri", [(None, [("hőmérsékletMinC", "<=", -10), ("hőmérsékletMaxC", ">=", 60)])], (0, 0, 0)),
    # 2. kérdés: aki csak a feladatot ismeri, az induktív keresőben keres; aki tud a termékről, a kapacitívban
    ("2", "PVC céltárgy", "csak a feladatot ismeri", [("induktív", [])], (10, 0, 5)),
    ("2", "PVC céltárgy", "a termékről is tud", [("kapacitív", [])], (0, 0, 0)),
    # 3. kérdés: legalább 8 mm biztos távolság; aki tud a termékről, az alumíniumtényezőre is szűr
    ("3", "alumínium, 8 mm", "csak a feladatot ismeri", [(None, [("saMaxMm", ">=", 8)])], (1, 0, 0)),
    ("3", "alumínium, 8 mm", "a termékről is tud", [(None, [("saMaxMm", ">=", 8), ("tényező:alumínium", "=", "1")])], (0, 0, 1)),
    # 7. kérdés: K-kérdés, egy szűrő elég
    ("7", "2 m/s, 5 mm → 400 Hz", "csak a feladatot ismeri", [(None, [("kapcsolásiFrekvenciaHz", ">=", 400)])], (0, 0, 0)),
    # 9. kérdés: a feladatból nincs mire szűrni; aki tud a termékről, sₙ ≤ 6,67 mm-re szűr
    ("9", "acél, 20 mm", "csak a feladatot ismeri", [(None, [])], (0, 9, 0)),
    ("9", "acél, 20 mm", "a termékről is tud", [(None, [("snMm", "<=", 6.67)])], (0, 0, 0)),
    # 10. kérdés: megközelítésiirány-szűrő nincs, ezért szűrés nélkül
    ("10", "tengelyirányú megközelítés", "csak a feladatot ismeri", [(None, [])], (0, 0, 0)),
    ("10", "oldalirányú megközelítés", "csak a feladatot ismeri", [(None, [])], (0, 0, 0)),
    # 13. és 14. kérdés: K-kérdések
    ("13", "PNP-bemenet", "csak a feladatot ismeri", [(None, [("kimenetTípusa", "egyike", ["PNP", "PNP/NPN"])])], (0, 0, 0)),
    ("14", "M12, A-kódolás, 4 érintkező", "csak a feladatot ismeri", [(None, [("csatlakozóMéret", "=", "M12"), ("csatlakozóKódolás", "=", "A"), ("érintkezőkSzáma", "=", "4")])], (0, 0, 0)),
    # 4. a) kérdés: egy keresés „süllyesztve beépíthető” szűrővel; PVC-tartónál két keresés kell:
    # az induktív nem érzékeli a PVC-t, ezért ott nem kell szűrni, a kapacitívnál igen
    ("4a", "süllyesztett, acéltartó", "csak a feladatot ismeri", [(None, [("elhelyezhető", "egyike", ["süllyesztett"])])], (0, 0, 0)),
    ("4a", "süllyesztett, PVC-tartó", "csak a feladatot ismeri", [(None, [("elhelyezhető", "egyike", ["süllyesztett"])])], (0, 0, 2)),
    ("4a", "süllyesztett, PVC-tartó", "a termékről is tud", [("induktív", []), ("kapacitív", [("elhelyezhető", "egyike", ["süllyesztett"])])], (0, 0, 0)),
    # 5. kérdés: egy keresés „DC, kikapcsolt állapotú áram ≤ határ” szűrővel; a háromvezetékeseknél a mező üres, ezért kiesnek.
    # Két keresés: a határ csak a kétvezetékeseknél számít, a három- és négyvezetékeseket külön, áramszűrő nélkül keresi
    ("5", "24 V DC, PLC-határ 1,5 mA", "csak a feladatot ismeri", [(None, [("áramnem", "=", "DC"), ("kikapcsoltÁramMa", "<=", 1.5)])], (0, 0, 13)),
    ("5", "24 V DC, PLC-határ 1,5 mA", "a termékről is tud", [(None, [("áramnem", "=", "DC"), ("vezetékszám", "egyike", ["3", "4"])]), (None, [("áramnem", "=", "DC"), ("vezetékszám", "=", "2"), ("kikapcsoltÁramMa", "<=", 1.5)])], (0, 0, 0)),
    ("5", "24 V DC, PLC-határ 0,9 mA", "csak a feladatot ismeri", [(None, [("áramnem", "=", "DC"), ("kikapcsoltÁramMa", "<=", 0.9)])], (0, 0, 13)),
    ("5", "24 V DC, PLC-határ 0,9 mA", "a termékről is tud", [(None, [("áramnem", "=", "DC"), ("vezetékszám", "egyike", ["3", "4"])]), (None, [("áramnem", "=", "DC"), ("vezetékszám", "=", "2"), ("kikapcsoltÁramMa", "<=", 0.9)])], (0, 0, 0)),
    ("5", "24 V DC, PLC-határ 0,5 mA", "csak a feladatot ismeri", [(None, [("áramnem", "=", "DC"), ("kikapcsoltÁramMa", "<=", 0.5)])], (0, 0, 13)),
    ("5", "24 V DC, PLC-határ 0,5 mA", "a termékről is tud", [(None, [("áramnem", "=", "DC"), ("vezetékszám", "egyike", ["3", "4"])]), (None, [("áramnem", "=", "DC"), ("vezetékszám", "=", "2"), ("kikapcsoltÁramMa", "<=", 0.5)])], (0, 0, 0)),
    # 6. kérdés, a második próba: nagynyomású mosásnál az „IP69K mindre” beállítás pontos
    ("6", "nagynyomású, forró vizes mosás", "csak a feladatot ismeri", [(None, [("védettség", "egyike", ["IP69K"])])], (0, 0, 0)),
]

for kerdes, proba, felhasznalo, keresesek, tabla in STRATEGIAK:
    eredmeny = ertekel(strategia(keresesek), referencia(kerdes, proba))
    if eredmeny == tabla:
        jel = "egyezik"
    else:
        jel = "ELTÉR, a táblázatban: " + str(tabla)
    print(f"{kerdes}. kérdés, {proba} – {felhasznalo}: {eredmeny} {jel}")