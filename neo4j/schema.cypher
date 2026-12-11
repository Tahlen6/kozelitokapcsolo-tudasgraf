// [AI3] Az asszisztens (Claude) által írt kód; részletek: README.md
// Neo4j-séma: korlátok (munkaváltozat, 2026-11-15). Leírás: 01-sema.md.
// A korlátnevek ékezet nélküliek; a címkék és tulajdonságok ékezetesek (az ékezetes próba sikerült, 2026-11-15).

// Egyediség
CREATE CONSTRAINT kozeliteskapcsolo_tipuskod_egyedi IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.típuskód IS UNIQUE;
CREATE CONSTRAINT erzekelesielv_nev_egyedi IF NOT EXISTS FOR (n:ÉrzékelésiElv) REQUIRE n.név IS UNIQUE;
CREATE CONSTRAINT anyag_nev_egyedi IF NOT EXISTS FOR (n:Anyag) REQUIRE n.név IS UNIQUE;
CREATE CONSTRAINT megkozelitesiirany_nev_egyedi IF NOT EXISTS FOR (n:MegközelítésiIrány) REQUIRE n.név IS UNIQUE;
CREATE CONSTRAINT elhelyezes_nev_egyedi IF NOT EXISTS FOR (n:Elhelyezés) REQUIRE n.név IS UNIQUE;
CREATE CONSTRAINT szabvanyosceltargy_nev_egyedi IF NOT EXISTS FOR (n:SzabványosCéltárgy) REQUIRE n.név IS UNIQUE;
CREATE CONSTRAINT vedettsegifokozat_kod_egyedi IF NOT EXISTS FOR (n:VédettségiFokozat) REQUIRE n.kód IS UNIQUE;
CREATE CONSTRAINT tisztitasimod_megnevezes_egyedi IF NOT EXISTS FOR (n:TisztításiMód) REQUIRE n.megnevezés IS UNIQUE;
CREATE CONSTRAINT erzekelesifeladat_azonosito_egyedi IF NOT EXISTS FOR (n:ÉrzékelésiFeladat) REQUIRE n.azonosító IS UNIQUE;
CREATE CONSTRAINT konfiguracio_azonosito_egyedi IF NOT EXISTS FOR (n:Konfiguráció) REQUIRE n.azonosító IS UNIQUE;

// Tulajdonságtípus (Neo4j 5.9-től; ha a futtató környezet nem támogatja, ez a rész kihagyható)
CREATE CONSTRAINT kozeliteskapcsolo_snmm_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.snMm IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_samaxmm_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.saMaxMm IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_erzekelofeluletatmeromm_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.érzékelőfelületÁtmérőMm IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_hosszmm_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.hosszMm IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_szabadzonaoldalmm_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.szabadZónaOldalMm IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_szabadzonaelolmm_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.szabadZónaElölMm IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_uzemifeszultsegminv_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.üzemiFeszültségMinV IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_uzemifeszultsegmaxv_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.üzemiFeszültségMaxV IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_vezetekszam_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.vezetékszám IS :: INTEGER;
CREATE CONSTRAINT kozeliteskapcsolo_kikapcsoltaramma_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.kikapcsoltÁramMa IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_erintkezokszama_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.érintkezőkSzáma IS :: INTEGER;
CREATE CONSTRAINT kozeliteskapcsolo_homersekletminc_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.hőmérsékletMinC IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_homersekletmaxc_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.hőmérsékletMaxC IS :: FLOAT;
CREATE CONSTRAINT kozeliteskapcsolo_kapcsolasifrekvenciahz_tipus IF NOT EXISTS FOR (n:Közelítéskapcsoló) REQUIRE n.kapcsolásiFrekvenciaHz IS :: FLOAT;
CREATE CONSTRAINT anyag_vezeto_tipus IF NOT EXISTS FOR (n:Anyag) REQUIRE n.vezető IS :: BOOLEAN;
CREATE CONSTRAINT anyag_relativpermittivitas_tipus IF NOT EXISTS FOR (n:Anyag) REQUIRE n.relatívPermittivitás IS :: FLOAT;
CREATE CONSTRAINT anyag_sajatmagnesester_tipus IF NOT EXISTS FOR (n:Anyag) REQUIRE n.sajátMágnesesTér IS :: BOOLEAN;
CREATE CONSTRAINT celtargy_meretmm_tipus IF NOT EXISTS FOR (n:Céltárgy) REQUIRE n.méretMm IS :: FLOAT;
CREATE CONSTRAINT celtargy_sebessegmps_tipus IF NOT EXISTS FOR (n:Céltárgy) REQUIRE n.sebességMps IS :: FLOAT;
CREATE CONSTRAINT erzekelesifeladat_szuksegestavolsagmm_tipus IF NOT EXISTS FOR (n:ÉrzékelésiFeladat) REQUIRE n.szükségesTávolságMm IS :: FLOAT;
CREATE CONSTRAINT erzekelesifeladat_osztastavolsagmm_tipus IF NOT EXISTS FOR (n:ÉrzékelésiFeladat) REQUIRE n.osztástávolságMm IS :: FLOAT;
CREATE CONSTRAINT beepitesihely_rendelkezesrealloszelessegmm_tipus IF NOT EXISTS FOR (n:BeépítésiHely) REQUIRE n.rendelkezésreÁllóSzélességMm IS :: FLOAT;
CREATE CONSTRAINT beepitesihely_rendelkezesreallomelysegmm_tipus IF NOT EXISTS FOR (n:BeépítésiHely) REQUIRE n.rendelkezésreÁllóMélységMm IS :: FLOAT;
CREATE CONSTRAINT beepitesihely_szemkozticsillapitotavolsagmm_tipus IF NOT EXISTS FOR (n:BeépítésiHely) REQUIRE n.szemköztiCsillapítóTávolságMm IS :: FLOAT;
CREATE CONSTRAINT villamoscsatlakozasikornyezet_tapfeszultsegv_tipus IF NOT EXISTS FOR (n:VillamosCsatlakozásiKörnyezet) REQUIRE n.tápfeszültségV IS :: FLOAT;
CREATE CONSTRAINT villamoscsatlakozasikornyezet_plcmegengedettkikapcsoltaramma_tipus IF NOT EXISTS FOR (n:VillamosCsatlakozásiKörnyezet) REQUIRE n.plcMegengedettKikapcsoltÁramMa IS :: FLOAT;
CREATE CONSTRAINT villamoscsatlakozasikornyezet_erintkezokszama_tipus IF NOT EXISTS FOR (n:VillamosCsatlakozásiKörnyezet) REQUIRE n.érintkezőkSzáma IS :: INTEGER;
CREATE CONSTRAINT kornyezetifeltetel_homersekletminc_tipus IF NOT EXISTS FOR (n:KörnyezetiFeltétel) REQUIRE n.hőmérsékletMinC IS :: FLOAT;
CREATE CONSTRAINT kornyezetifeltetel_homersekletmaxc_tipus IF NOT EXISTS FOR (n:KörnyezetiFeltétel) REQUIRE n.hőmérsékletMaxC IS :: FLOAT;
CREATE CONSTRAINT kivalasztasiszempont_suly_tipus IF NOT EXISTS FOR (n:KiválasztásiSzempont) REQUIRE n.súly IS :: FLOAT;
CREATE CONSTRAINT szabvanyosceltargy_vastagsagmm_tipus IF NOT EXISTS FOR (n:SzabványosCéltárgy) REQUIRE n.vastagságMm IS :: FLOAT;
CREATE CONSTRAINT korrekcios_tenyezoje_ertek_tipus IF NOT EXISTS FOR ()-[r:KORREKCIÓS_TÉNYEZŐJE]-() REQUIRE r.érték IS :: FLOAT;
CREATE CONSTRAINT nem_teljesiti_indoklas_tipus IF NOT EXISTS FOR ()-[r:NEM_TELJESÍTI]-() REQUIRE r.indoklás IS :: STRING;
