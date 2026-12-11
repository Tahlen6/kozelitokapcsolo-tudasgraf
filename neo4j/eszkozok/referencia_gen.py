# [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
"""A kereső referenciájának (neo4j/kereso/referencia.csv) előállítása.

Használat (a projekt gyökeréből):  python3 neo4j/eszkozok/referencia_gen.py
Kérdésenként és próbánként mind a 15 kapcsolóra kiszámolja az ítéletet (alkalmas, nem alkalmas, bizonytalan)
a referencia szabályai szerint (neo4j/queries, neo4j/04-kereso-terv.md), majd összeveti a tervfájlban rögzített,
az Aurában ellenőrzött referencialistákkal. Eltérés esetén kiírja; a CSV-t mindenképp megírja.
A kereső kiértékeléséhez használt referencia ebből a szkriptből jön.
"""
import csv
from pathlib import Path

gyoker = Path(__file__).resolve().parents[2]
kap = list(csv.DictReader(open(gyoker / "neo4j/data/kapcsolok.csv", encoding="utf-8")))
ten = list(csv.DictReader(open(gyoker / "neo4j/data/korrekcios_tenyezok.csv", encoding="utf-8")))
FEMEK = {"acél", "rozsdamentes acél", "alumínium", "réz", "sárgaréz"}
ERZEKELI = {"induktív": FEMEK, "kapacitív": FEMEK | {"PVC", "víz", "olaj", "üveg", "kerámia", "alkohol", "fa"}}


def tenyezo(tk, anyag):
    for r in ten:
        if r["típuskód"] == tk and r["érték"] != "" and (r["anyag"] == anyag or (r["anyag"] == "fém" and anyag in FEMEK)):
            return float(r["érték"])
    return None


def f(v):
    return None if v == "" else float(v)


sorok = []


def ad(kerdes, proba, fv):
    for k in kap:
        sorok.append((kerdes, proba, k["típuskód"], fv(k)))


ad("2", "PVC céltárgy", lambda k: "alkalmas" if "PVC" in ERZEKELI[k["érzékelésiElv"]] else "nem alkalmas")


def q3(k, anyag="alumínium", tav=8.0):
    if anyag not in ERZEKELI[k["érzékelésiElv"]]:
        return "nem alkalmas"
    sa, t = f(k["saMaxMm"]), tenyezo(k["típuskód"], anyag)
    if sa is not None and t is not None:
        return "alkalmas" if sa * t >= tav else "nem alkalmas"
    if sa is None:
        return "bizonytalan"
    return "bizonytalan" if sa >= tav else "nem alkalmas"


ad("3", "alumínium, 8 mm", q3)


def q4a(k, kornyezo):
    if kornyezo in ERZEKELI[k["érzékelésiElv"]]:
        return "alkalmas" if "süllyesztett" in k["elhelyezhető"].split(";") else "nem alkalmas"
    return "alkalmas"


ad("4a", "süllyesztett, acéltartó", lambda k: q4a(k, "acél"))
ad("4a", "süllyesztett, PVC-tartó", lambda k: q4a(k, "PVC"))


def q5(k, hatar):
    if not (k["áramnem"] == "DC" and f(k["üzemiFeszültségMinV"]) <= 24 <= f(k["üzemiFeszültségMaxV"])):
        return "nem alkalmas"
    if k["vezetékszám"] != "2":
        return "alkalmas"
    i = f(k["kikapcsoltÁramMa"])
    if i is None:
        return "bizonytalan"
    return "alkalmas" if i <= hatar else "nem alkalmas"


for h, nev in [(1.5, "1,5"), (0.9, "0,9"), (0.5, "0,5")]:
    ad("5", f"24 V DC, PLC-határ {nev} mA", lambda k, h=h: q5(k, h))


def q6(k, elfogad):
    return "alkalmas" if set(k["védettség"].split(";")) & elfogad else "bizonytalan"


ad("6", "vízsugaras mosás", lambda k: q6(k, {"IP65", "IP67"}))
ad("6", "nagynyomású, forró vizes mosás", lambda k: q6(k, {"IP69K"}))
ad("7", "2 m/s, 5 mm → 400 Hz", lambda k: "alkalmas" if f(k["kapcsolásiFrekvenciaHz"]) >= 400 else "nem alkalmas")


def q9(k, oldal=20.0):
    sn, d = f(k["snMm"]), f(k["átmérőMm"])
    if sn is None or d is None:
        return "bizonytalan"
    return "alkalmas" if oldal >= max(d, 3 * sn) else "bizonytalan"


ad("9", "acél, 20 mm", q9)
ad("10", "tengelyirányú megközelítés", lambda k: "alkalmas")
ad("10", "oldalirányú megközelítés", lambda k: "alkalmas")
ad("13", "PNP-bemenet", lambda k: "bizonytalan" if k["kimenetTípusa"] == "" else ("alkalmas" if k["kimenetTípusa"] in ("PNP", "PNP/NPN") else "nem alkalmas"))


def q14(k):
    if k["csatlakozóMéret"] != "M12" or k["érintkezőkSzáma"] != "4":
        return "nem alkalmas"
    if k["csatlakozóKódolás"] == "":
        return "bizonytalan"
    return "alkalmas" if k["csatlakozóKódolás"] == "A" else "nem alkalmas"


ad("14", "M12, A-kódolás, 4 érintkező", q14)
ad("15", "−10 … +60 °C", lambda k: "alkalmas" if f(k["hőmérsékletMinC"]) <= -10 and f(k["hőmérsékletMaxC"]) >= 60 else "nem alkalmas")

# Összevetés a tervfájl (neo4j/04-kereso-terv.md) referencia-listáival
VART = {
    ("2", "PVC céltárgy"): {"alkalmas": {"CM18-08BPP-EC1", "CM18-12NNP-EC1", "KG5043", "KI5083", "KG5065"}, "bizonytalan": set()},
    ("3", "alumínium, 8 mm"): {"alkalmas": {"CM18-12NNP-EC1", "IIW204", "IME30-38NPOZC0S"}, "bizonytalan": {"KG5065", "KI5083"}},
    ("4a", "süllyesztett, acéltartó"): {"nem alkalmas": {"CM18-12NNP-EC1", "KG5043", "KI5083", "KG5065", "IME30-38NPOZC0S", "IG5954"}, "bizonytalan": set()},
    ("4a", "süllyesztett, PVC-tartó"): {"nem alkalmas": {"CM18-12NNP-EC1", "KG5043", "KI5083", "KG5065"}, "bizonytalan": set()},
    ("5", "24 V DC, PLC-határ 1,5 mA"): {"nem alkalmas": set(), "bizonytalan": set()},
    ("5", "24 V DC, PLC-határ 0,9 mA"): {"nem alkalmas": {"IG5954"}, "bizonytalan": set()},
    ("5", "24 V DC, PLC-határ 0,5 mA"): {"nem alkalmas": {"IG5954", "E2EC-C1R5D1"}, "bizonytalan": set()},
    ("6", "vízsugaras mosás"): {"bizonytalan": {"CM18-12NNP-EC1", "IFT240", "IG5954"}, "nem alkalmas": set()},
    ("6", "nagynyomású, forró vizes mosás"): {"alkalmas": {"CM18-08BPP-EC1", "CM18-12NNP-EC1", "IES204", "IFT240", "IIW204"}, "nem alkalmas": set()},
    ("7", "2 m/s, 5 mm → 400 Hz"): {"alkalmas": {"IF5997", "IGS204", "E2EC-C1R5D1", "IME12-04BPSZW2S", "IES204", "IIW204", "IME08-02BPSZT0S"}, "bizonytalan": set()},
    ("9", "acél, 20 mm"): {"alkalmas": {"E2EC-C1R5D1", "IES204", "IF5997", "IFT240", "IME08-02BPSZT0S", "IME12-04BPSZW2S"}, "nem alkalmas": set()},
    ("10", "tengelyirányú megközelítés"): {"nem alkalmas": set(), "bizonytalan": set()},
    ("10", "oldalirányú megközelítés"): {"nem alkalmas": set(), "bizonytalan": set()},
    ("13", "PNP-bemenet"): {"nem alkalmas": {"IF5997", "CM18-12NNP-EC1"}, "bizonytalan": {"E2EC-C1R5D1"}},
    ("14", "M12, A-kódolás, 4 érintkező"): {"alkalmas": {"IFT240", "KI5083", "KG5065"}, "bizonytalan": {"IME30-38NPOZC0S", "CM18-08BPP-EC1", "CM18-12NNP-EC1"}},
    ("15", "−10 … +60 °C"): {"nem alkalmas": {"IFT240"}, "bizonytalan": set()},
}
hiba = 0
for (kerdes, proba), vart in VART.items():
    tenyleges = {}
    for kq, pr, tk, it in sorok:
        if (kq, pr) == (kerdes, proba):
            tenyleges.setdefault(it, set()).add(tk)
    for itelet, halmaz in vart.items():
        if tenyleges.get(itelet, set()) != halmaz:
            print("ELTÉRÉS:", kerdes, proba, itelet, "szabály:", sorted(tenyleges.get(itelet, set())), "terv:", sorted(halmaz))
            hiba += 1
print("próbák:", len(VART), "| sorok:", len(sorok), "| eltérés:", hiba)

with open(gyoker / "neo4j/kereso/referencia.csv", "w", encoding="utf-8", newline="") as fo:
    w = csv.writer(fo)
    w.writerow(["kérdés", "próba", "típuskód", "ítélet"])
    w.writerows(sorok)
