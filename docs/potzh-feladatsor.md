# ADATB2 pót ZH – feladatsor értelmezése és ellenőrzőlista

Ez az áttekintés a feltöltött **Adatbázis 2 pót ZH** (4 oldalas) feladatlap alapján készült. A feladatok sorrendjét és megnevezéseit követi. Nem helyettesíti a feladatlapot vagy az aktuális oktatói utasításokat.

## 1. Séma létrehozása – beugró

**Követelmény:** `INGATLANIRODA` séma, jelszó: `ingatlanJelszo`; szükséges fejlesztői jogosultságok; ha már létezik, a szkript hiba nélkül újrafuttatható legyen.

Ellenőrzés:
- A felhasználó törlésekor csak a „nem létezik” állapotot kezeld ártalmatlanul.
- A jogosultságokat adminisztrátori kapcsolattal add meg.
- A további objektumokat az INGATLANIRODA felhasználóval hozd létre.

## 2. Táblák és megszorítások – 5 pont

A három tábla neve és oszlopnevei pontosan egyezzenek a mellékelt `insert.sql`-lel.

### INGATLAN

- `id`
- `helyrajzi_szam` – kötelező
- `telepules` – kötelező
- `energia_kod` – kötelező, fixen 1 karakteres szöveg, tehát CHAR(1)
- `alapterulet` – kötelező, 6 számjegy összesen, ebből 2 tizedesjegy: NUMBER(6,2)

### UGYNOK

- `id`
- `ugynok_nev` – kötelező
- `telefonszam` – kötelező
- `szakterulet` – kötelező
- `alapber` – kötelező

### MEGBIZAS

- `id`
- `ingatlan_id` – kötelező
- `ugynok_id` – kötelező
- `leiras` – opcionális szöveg
- `statusz` – kötelező
- `iranyar` – kötelező
- `hatarido` – kötelező dátum

**Megszorítások:**
- Mindhárom táblában az `id` elsődleges kulcs.
- A megbízás táblában két idegen kulcs: ingatlan és ügynök.
- `ingatlan.helyrajzi_szam` UNIQUE.
- `ugynok.telefonszam` UNIQUE.
- `ingatlan.alapterulet > 0`.
- `ugynok.alapber > 0`.
- `megbizas.iranyar > 0`.
- `LENGTH(ugynok_nev) >= 8`.

**Kiemelt formai követelmény:** a NOT NULL kivételével a megszorításokat utólag, `ALTER TABLE` segítségével kell felvenni. Minden constraint neve legyen egyedi és beszédes, utaljon a táblára/oszlopra és a típusra.

## 3. Identity és az INSERT script – 4 pont

A feladatlap szerint a mellékelt `insert.sql` fájlt **nem szabad módosítani**, és az azonosítók automatikus kitöltését kell megoldani.

Kezdő azonosítók:
| Tábla | Kezdő ID |
|---|---:|
| INGATLAN | 10100 |
| UGYNOK | 200 |
| MEGBIZAS | 1 |

A feltöltött INSERT fájlban 4 ingatlan, 4 ügynök és 5 megbízás szerepel. A beszúrások nem adnak meg ID oszlopot; a generált azonosítókra támaszkodnak. Ezért a három identity kezdőértékének pontosnak kell lennie.

**Munkamenet:** előbb táblák + megszorítások + identity, utána a mellékelt `insert.sql` változtatás nélküli futtatása. Ne gépeld be kézzel újra az INSERT-eket.

## 4. Ügynökstatisztika nézet – 4 pont

Név: `vw_ugynok_statisztika`

A nézet minden ügynököt mutasson, akkor is, ha nincs megbízása. Elvárt adatok:
1. ügynök neve
2. szakterület
3. helyrajzi szám; megbízás nélküli ügynöknél `'Nincs ingatlan'`
4. megbízás értéke; megbízás nélküli ügynöknél 0
5. az adott szakterülethez tartozó megbízások irányárainak összege, minden sor mellett
6. az ügynök saját megbízásainak sorszáma irányár szerint csökkenő sorrendben

Gondolkodási támpont:
- A kiinduló tábla az ügynök legyen.
- A hiányzó kapcsolódó rekordok megtartásához LEFT JOIN szükséges.
- NULL megjelenítéséhez NVL vagy CASE használható.
- A szakterületi összeghez analitikus SUM(... ) OVER (PARTITION BY szakterület) illik, mert az eredeti részletsorok is megmaradnak.
- Az ügynökönkénti rangsorhoz ROW_NUMBER() OVER (PARTITION BY ügynök ORDER BY irányár DESC) használható.
- Figyeld meg, hogyan viselkedjen a sorszám, ha nincs megbízás.

## 5. Archív tábla és szinkronizáló eljárás – 4 pont

Objektumok:
- tábla: `megbizas_archivum`
- oszlopok: `id` (PK), `ingatlan_id`, `ugynok_id`, `statusz`, `iranyar`
- eljárás: `prc_megbizas_szinkron`

Követelmények:
- A forrás a `megbizas`, a cél a `megbizas_archivum`.
- Az egyezés kulcsa az `id`.
- Ha a forrássor még nincs a célban, kerüljön be.
- Egyetlen utasítással történjen a szinkronizálás.
- DELETE, TRUNCATE és egyszerű INSERT ... SELECT tilos.
- Az eljárás többszöri futtatása is hibamentes legyen.
- Váratlan hiba esetén konzolüzenet kell.

**Gondolkodási támpont:** a MERGE ... WHEN NOT MATCHED THEN INSERT pontosan az új sorok beszúrására alkalmas. A cél tábla létezését és oszloptípusait külön kell megoldani; a szinkronizálás maga legyen a MERGE utasítás.

## 6. Ügynök értékelése – 8 pont

Eljárás: `prc_ugynok_ertekel`

Paraméterek:
- ügynökazonosító IN
- ingatlanok listája OUT szöveg
- minősítés OUT szöveg

Követelmények:
- Explicit kurzor járja be az adott ügynök megbízásait és a hozzájuk tartozó ingatlanokat.
- Lokális asszociatív tömb tárolja a kapcsolatot.
- A tömb szöveges indexe a megbízás ID-je.
- A tömb értéke az ingatlan helyrajzi száma.
- Bejáráskor a helyrajzi számok `' | '` elválasztóval kerüljenek az OUT listába.
- Ha nincs megbízás, a lista értéke `'-'`.

A minősítés többágú elágazással készüljön, ne IF-fel:
| Megbízások száma | Minősítés |
|---:|---|
| 0 | Nincs megbízás |
| 1 | Kezdő |
| 2 vagy több | Tapasztalt |

**Gondolkodási támpont:** a CASE alkalmas a három ág kezelésére. Az asszociatív tömb bejárásához FIRST/NEXT használható. A szöveges indexek bejárása lexikografikus lehet, nem numerikus.

## 7. Csomag, hívásnapló és zárolás – 10 pont

Csomag: `pkg_megbizas_kezelo`

Eljárás: `prc_megbizas_modosit`

Feladat: meglévő megbízás ügynökének és irányárának módosítása.

További objektumok:
- hívásnaplózó tábla: hívás ideje (alapértelmezésben aktuális időpont), eljárás neve (NOT NULL), paraméterek (NOT NULL), státusz (NOT NULL)
- zárolásra szolgáló segédtábla

Elvárt működési sorrend:
1. A művelet elején táblaszinten zárold a segédtáblát.
2. Ellenőrizd, hogy a megbízás létezik-e.
3. Ellenőrizd, hogy az új ügynök létezik-e.
4. Ellenőrizd, hogy az új irányár pozitív-e.
5. Hiba esetén írj beszédes konzolüzenetet, amely tartalmazza a csomag.eljárás nevét és a kapott paramétereket; a megbízást ne módosítsd.
6. Sikeres módosítás esetén kerüljön a hívásnaplóba `OK` státuszú sor.
7. Váratlan hibánál is írd ki a hibaüzenetet, a csomag.eljárás nevét és a paramétereket.

Ellenőrzési szempontok:
- A csomag specifikációjában és törzsében egyezzen a publikus eljárás fejléce.
- A validáció még az UPDATE előtt történjen.
- A naplózási követelményt a sikeres és hibás ágakra is a feladat pontos szövege szerint értelmezd.
- Ne felejtsd el, hogy a LOCK tranzakcióhoz kötött.

## 8. Dinamikus SQL és saját visszatérési típus – 10 pont

Függvény: `fnc_megbizas_kereso`

Bemenő paraméterek:
- státusz
- minimális irányár

Visszatérési típus:
- objektumtípus: `ty_megbizas_talalat_type`
- kollekciótípus: `ty_megbizas_talalat_list`, amely a fenti objektumokat tárolja

Egy találat adatai:
- megbízás azonosító
- ingatlan helyrajzi száma
- státusz
- irányár

Dinamikus lekérdezés:
- státuszfeltétel csak akkor legyen benne, ha a státusz paraméter nem NULL.
- minimális ár feltétel csak akkor legyen benne, ha a paraméter nem NULL.
- A feladat „nagyobb irányárú” feltételt ír, vagyis szigorú `>` összehasonlítást, nem `>=`-t.
- A paramétereket bind változóként add át; ne fűzd bele az értékeket az SQL-szövegbe.
- Váratlan hiba esetén írd ki a hibát, a függvény nevét és a paramétereket, majd dobd tovább a hibát (`RAISE;`).

## Gyors ellenőrzőlista

- [ ] Pontos objektum- és oszlopnevek
- [ ] NOT NULL oszlopdefinícióban
- [ ] A többi megszorítás ALTER TABLE-lel
- [ ] Identity kezdőértékek pontosak
- [ ] Eredeti insert.sql módosítás nélkül lefut
- [ ] LEFT JOIN megtartja a megbízás nélküli ügynököket
- [ ] Analitikus összeg és ügynökönkénti sorszám
- [ ] MERGE csak a hiányzó archív sorokat szúrja be
- [ ] Explicit kurzor és szöveges indexű asszociatív tömb
- [ ] CASE többágú elágazás
- [ ] Csomag specifikáció és törzs
- [ ] Zárolás a művelet elején
- [ ] Validáció az UPDATE előtt
- [ ] Dinamikus SQL csak megadott feltételekkel
- [ ] Bind változók, szigorú nagyobb mint (`>`)
- [ ] Váratlan hiba továbbdobása ott, ahol a feladat kéri

