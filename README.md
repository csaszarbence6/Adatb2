# ADATB2 – Oracle SQL és PL/SQL tanulási segédlet

Magyar nyelvű, gyakorlatorientált jegyzet az ADATB2 Oracle SQL/PLSQL témáihoz. A repository elsődleges célja a fogalmak megértése, a tipikus feladatminták felismerése és az önálló gyakorlás.

> **Fontos:** ez tanulási segédlet, nem vizsga közbeni megoldásgyűjtemény. Mindig az aktuális Moodle-/oktatói ZH-szabályzat az irányadó. A korábban feltöltött szabályzat külön korlátozásokat tartalmazott az AI-használatra és a teljes kódblokkok másolására; ezért a példákat tanulásra, átalakításra és önálló begyakorlásra használd.

## Tartalom

- [1. Oracle SQL és adatbázis-alapok](docs/sql-plsql-alapok.md)
- [2. A pót ZH feladatsorának értelmezése](docs/potzh-feladatsor.md)
- [3. Gyakorló SQL-példák](examples/alapmintak.sql)

## A feladatsor fő témái

1. Séma létrehozása és jogosultságok
2. Táblák, adattípusok és megszorítások
3. Identity oszlopok és előre megadott INSERT script futtatása
4. Nézet, JOIN, aggregáció és analitikus függvények
5. MERGE-alapú, ismételhető szinkronizálás
6. Explicit kurzor és asszociatív tömb
7. PL/SQL csomag, naplózás, zárolás és validáció
8. Saját SQL-típusok, kollekció és dinamikus SQL bind változókkal

## Ajánlott tanulási sorrend

1. Először értsd meg a táblák közötti kapcsolatokat és a megszorításokat.
2. Gyakorold a JOIN, GROUP BY, NVL és analitikus függvények használatát.
3. Ezután jöhet a PL/SQL blokk, változók, kurzorok és kollekciók.
4. Végül gyakorold a MERGE, csomag, tranzakciókezelés és dinamikus SQL témákat.
5. Minden példát futtass le saját Oracle-környezetben, és nézd meg az eredményt.

## Oracle-eszközök

- Oracle SQL Developer
- Oracle Database 12c vagy újabb az identity oszlopos példákhoz
- Script futtatása SQL Developerben: **F5 (Run Script)**
- PL/SQL blokk után a scriptben a lezáró perjel külön sorban áll: `/`

## Forrás és pontosság

A ZH-specifikus követelmények a feltöltött **Adatbázis 2 pót ZH** feladatsor alapján készültek. A példák általános oktatási minták; a pontos oszlopneveket, adattípusokat és követelményeket mindig az aktuális feladatlap és a mellékelt `insert.sql` szerint kell ellenőrizni.

