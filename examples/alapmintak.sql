-- ADATB2 – alapminták Oracle SQL / PL/SQL gyakorláshoz
-- Oktatási példák: futtatás előtt ellenőrizd, hogy a saját sémádban
-- léteznek-e a hivatkozott táblák és oszlopok.

-- 1. Megszorítások utólagos felvétele
ALTER TABLE pelda ADD CONSTRAINT pk_pelda PRIMARY KEY (id);
ALTER TABLE pelda ADD CONSTRAINT uq_pelda_nev UNIQUE (nev);
ALTER TABLE pelda ADD CONSTRAINT ck_pelda_ertek CHECK (ertek > 0);

-- 2. LEFT JOIN: a kapcsolódó rekord nélküli bal oldali sor is megmarad
SELECT u.id, u.ugynok_nev, m.id AS megbizas_id
FROM ugynok u
LEFT JOIN megbizas m ON m.ugynok_id = u.id;

-- 3. NULL helyettesítése
SELECT u.ugynok_nev,
       NVL(m.iranyar, 0) AS iranyar
FROM ugynok u
LEFT JOIN megbizas m ON m.ugynok_id = u.id;

-- 4. Analitikus összeg: sorok megtartása mellett szakterületi összeg
SELECT u.szakterulet,
       m.id,
       m.iranyar,
       SUM(m.iranyar) OVER (PARTITION BY u.szakterulet) AS szakteruleti_osszeg
FROM ugynok u
JOIN megbizas m ON m.ugynok_id = u.id;

-- 5. Ügynökönkénti sorszám csökkenő irányár szerint
SELECT m.ugynok_id,
       m.id,
       m.iranyar,
       ROW_NUMBER() OVER (
           PARTITION BY m.ugynok_id
           ORDER BY m.iranyar DESC
       ) AS sorszam
FROM megbizas m;

-- 6. MERGE: csak a még nem létező sorok beszúrása
MERGE INTO megbizas_archivum a
USING megbizas m
ON (a.id = m.id)
WHEN NOT MATCHED THEN
    INSERT (id, ingatlan_id, ugynok_id, statusz, iranyar)
    VALUES (m.id, m.ingatlan_id, m.ugynok_id, m.statusz, m.iranyar);

-- 7. Explicit kurzor
DECLARE
    CURSOR c_ugynok IS
        SELECT id, ugynok_nev
        FROM ugynok;
BEGIN
    FOR r IN c_ugynok LOOP
        DBMS_OUTPUT.PUT_LINE(r.id || ' - ' || r.ugynok_nev);
    END LOOP;
END;
/

-- 8. Asszociatív tömb szöveges indexszel
DECLARE
    TYPE t_helyrajz IS TABLE OF VARCHAR2(30) INDEX BY VARCHAR2(30);
    v_helyrajz t_helyrajz;
    v_kulcs VARCHAR2(30);
BEGIN
    v_helyrajz('1') := '1452/3';
    v_helyrajz('2') := '8820/12';

    v_kulcs := v_helyrajz.FIRST;
    WHILE v_kulcs IS NOT NULL LOOP
        DBMS_OUTPUT.PUT_LINE(v_kulcs || ' -> ' || v_helyrajz(v_kulcs));
        v_kulcs := v_helyrajz.NEXT(v_kulcs);
    END LOOP;
END;
/

-- 9. CASE többágú elágazás
DECLARE
    v_db NUMBER := 2;
    v_minosites VARCHAR2(30);
BEGIN
    CASE
        WHEN v_db = 0 THEN v_minosites := 'Nincs megbízás';
        WHEN v_db = 1 THEN v_minosites := 'Kezdő';
        ELSE v_minosites := 'Tapasztalt';
    END CASE;

    DBMS_OUTPUT.PUT_LINE(v_minosites);
END;
/

-- 10. Táblaszintű zárolás (a segédtáblának léteznie kell)
LOCK TABLE zarolasi_segedtabla IN EXCLUSIVE MODE;

-- 11. Saját SQL objektumtípus és kollekció
-- CREATE TYPE ty_talalat_type AS OBJECT (
--     id NUMBER,
--     statusz VARCHAR2(30),
--     iranyar NUMBER
-- );
-- /
-- CREATE TYPE ty_talalat_list AS TABLE OF ty_talalat_type;
-- /

-- 12. Dinamikus SQL elve:
-- A lekérdezés szövegéhez csak a szükséges feltétel kerül hozzá.
-- Az értékeket bind változóként add át, soha ne SQL-szövegbe fűzve.
