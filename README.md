# Közelítéskapcsoló-tudásgráf

A _Tudásgráf alapú döntéstámogató rendszer szenzorválasztáshoz mechatronikai rendszerekben_ című szakdolgozat
(Óbudai Egyetem, Bánki Donát Gépész és Biztonságtechnikai Mérnöki Kar, 2026; szerző: Reichert Marcell) programkódja
és adatai: a közelítéskapcsoló-ontológia Neo4j-leképezése, 15 ipari közelítéskapcsoló adatai, a kompetenciakérdések
Cypher-lekérdezései, a paraméteralapú kereső és a kiértékelés szkriptjei.

A dolgozathoz beadott állapotot a `v1.0` címke (tag) jelöli.

Bemutató videó: _(a link később kerül ide)_

## Környezet

| Eszköz          | Verzió                          | Mire kell                                    |
| --------------- | ------------------------------- | -------------------------------------------- |
| Neo4j Aura Free | Neo4j `5.27-aura`, Cypher 25    | a tudásgráf és a lekérdezések                |
| Python          | 3.11 (csak a standard könyvtár) | a generáló és kiértékelő szkriptek, a kereső |
| Node.js         | 22                              | csak a `kinyeres.js` (lásd lent)             |

A Neo4j-verzió az Aurában így kérdezhető le: `CALL dbms.components() YIELD name, versions, edition`.

## A repó tartalma

| Hely                              | Tartalom                                                                                    |
| --------------------------------- | ------------------------------------------------------------------------------------------- |
| `neo4j/schema.cypher`             | a séma: 43 korlát (egyediség, tulajdonságtípus)                                             |
| `neo4j/load.cypher`               | a betöltő: a 15 kapcsoló, az elvek, az anyagok és a relációk                                |
| `neo4j/load_esettanulmany.cypher` | az esettanulmány (6. fejezet) három érzékelési feladata                                     |
| `neo4j/tests/`                    | a 20 ellenőrzéses számosságteszt (`szamossag_egyben.cypher` egy lekérdezésben)              |
| `neo4j/queries/`                  | az asszisztens 13 lekérdezése, kompetenciakérdésenként egy                                  |
| `neo4j/queries/sajat/`            | a saját 13 lekérdezésem ugyanezekre a kérdésekre                                            |
| `neo4j/data/`                     | a termékadatok: `kapcsolok.csv`, `korrekcios_tenyezok.csv`, soronként forrással és dátummal |
| `neo4j/kereso/`                   | a paraméteralapú kereső (`kereso.py`) és a referencia (`referencia.csv`)                    |
| `neo4j/eszkozok/`                 | a generáló és kiértékelő szkriptek                                                          |
| `neo4j/01–04*.md`                 | munkadokumentumok: a séma, a szabályok, a termékválasztás és a kereső terve                 |

## Betöltés

A szkripteket a Neo4j Aura lekérdezőablakába kell bemásolni és lefuttatni, ebben a sorrendben:

0. **Üres adatbázis:** `MATCH (n) DETACH DELETE n;` A betöltő újrafuttatható (`MERGE`), de csak hozzáad, semmit nem
   töröl, ezért egy korábbi betöltés adatai a gráfban maradnának.
1. `neo4j/schema.cypher`: 43 korlát (`IF NOT EXISTS`, többször is futtatható).
2. `neo4j/load.cypher`: utána 48 csomópont és 189 él van a gráfban; a szkript végén két ellenőrző lekérdezés kiírja
   a darabszámokat címkénként és éltípusonként.
3. `neo4j/load_esettanulmany.cypher`: 14 új csomópont és 27 új él (összesen 62 csomópont és 216 él).
4. `neo4j/tests/szamossag_egyben.cypher`: a teszt átment, ha nincs „HIBA” állapotú sor. Három „kimondott hiány” sor
   várható: a fotoelektromos elv három fajtájához nincs _érzékelheti_ él, mert ott nem az anyag, hanem az optikai
   jellemző dönt.

## A lekérdezések futtatása

Egy lekérdezést a lekérdezőablakba bemásolva lehet futtatni. A próbabemenet a lekérdezés elején (`WITH`) vagy a
`WHERE`-feltételben áll; ezt átírva más bemenettel is futtatható. Az 1. kérdés lekérdezése a bemenetet a gráfból
olvassa (az esettanulmány három feladata), ezért a 3. betöltési lépés után futtatható.

Lekérdezés az 1–10. és a 13–15. kérdéshez készült; a 4. kérdésnél csak az a) részhez. A 11. és a 12. kérdésre az

1. kérdés lekérdezése felel (a `nemTeljesül` oszlop).

**A két lekérdezéskészlet.** A `queries/` mappa lekérdezéseit az asszisztens írta, ezekkel készültek a dolgozat
eredményei. A `queries/sajat/` lekérdezéseit én írtam az Aurában. A két készlet a `kereso/referencia.csv` mind a 16
próbabemenetére, a 8. kérdés rangsorára (alumínium, 2 mm) és az esettanulmányra (45 sor: 1 alkalmas, 2 bizonytalan,
42 nem alkalmas) ugyanazt az eredményt adja. Az összevetés az 1. és a 8. kérdésnél soronként, a többinél a
darabszámok szintjén történt.

## A szkriptek

A parancsokat a repó gyökeréből kell futtatni.

| Parancs                                              | Mit csinál                                                                           |
| ---------------------------------------------------- | ------------------------------------------------------------------------------------ |
| `python3 neo4j/eszkozok/betolto_gen.py`              | a `load.cypher` előállítása a `data/` CSV-fájljaiból                                 |
| `python3 neo4j/eszkozok/teszt_egyben.py`             | a `tests/szamossag_egyben.cypher` előállítása a `tests/szamossag.cypher`-ből         |
| `python3 neo4j/eszkozok/referencia_gen.py`           | a kereső referenciájának (`kereso/referencia.csv`) előállítása                       |
| `python3 neo4j/eszkozok/esettanulmany_referencia.py` | az esettanulmány referenciaválasza, a tudásgráftól külön számolva (kiírja)           |
| `python3 neo4j/eszkozok/kiertekeles_kq03.py`         | a 3. kérdés kiértékelése a kereső stratégiáival (kiírja)                             |
| `python3 neo4j/kereso/kereso.py`                     | a kereső stratégiái a referenciához mérve, a dolgozat 14. táblázata szerint (kiírja) |

A séma a dolgozat vázának táblázataiból készült (`node neo4j/eszkozok/kinyeres.js <mappa>`, majd
`python3 neo4j/eszkozok/sema_gen.py <mappa> neo4j`). A kiinduló fájl a dolgozat része, nem a repóé, ezért ez a lépés
innen nem futtatható; az eredménye (`01-sema.md`, `schema.cypher`, `tests/szamossag.cypher`) benne van a repóban.

## Adatok és források

A `data/kapcsolok.csv` minden sora tartalmazza a gyártói forrás címét (`forrás`) és a megtekintés dátumát
(`forrásDátuma`). A szabvány (MSZ EN IEC 60947-5-2:2020) és a gyártói adatlapok PDF-fájljai szerzői jogi okból nem
részei a repónak.

## MI-használat

A jelek a dolgozat „Használt Mesterséges Intelligencia Eszközök” jegyzékére utalnak.

- **[AI3]:** az asszisztens (Claude) által írt fájlok; mindegyik első sora ezt jelöli. Ilyen a séma, a betöltők,
  a teszt, a `queries/` 13 lekérdezése, az `eszkozok/` szkriptjei és a négy munkadokumentum. A `kereso.py`
  vegyes: a keresési stratégiák sajátok, a kódot az asszisztenstől kapott részletekből állítottam össze. A
  `kereso/referencia.csv` a `referencia_gen.py` kimenete. Ezt a README-t is az asszisztens írta, én néztem át.
- **[AI2]:** a `data/` CSV-fájljai. Az adatokat az asszisztens gyűjtötte ki a gyártói forrásokból, én tételesen
  összevetettem őket a forrásokkal. A CSV-fájlokban nincs fejléc-megjegyzés, mert az elrontaná a beolvasásukat.
- **Saját:** a `queries/sajat/` lekérdezései. Ezekhez az asszisztens útmutatást (feladatleírás, tippek) és
  ellenőrzést (kódátnézés, összevetés a referenciával) adott.

## Megjegyzések

- A fájlok megjegyzései és a generált szövegek helyenként a dolgozat munkafájljaira hivatkoznak (például NAPLO); ezek
  nem részei a repónak.
- A generált fájlok (`load.cypher`, `schema.cypher`, `tests/`, `01-sema.md`) első sora az [AI3]-jelölés, amelyet a
  generátor nem ír bele; újragenerálásnál ez a sor elvész.
