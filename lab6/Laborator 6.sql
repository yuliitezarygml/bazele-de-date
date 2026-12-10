-- =============================================================================
-- LUCRAREA DE LABORATOR NR. 6: UTILIZAREA INDECȘILOR
--
-- SGBD: SQLite
-- Baza de date: companie.db (schema HR / Companie, aceeași ca în laboratorul 5)
-- Scriptul poate fi rulat de mai multe ori: la început șterge tot ce creează.
-- Răspunsurile scrise (sarcinile 9-11, 14, 15) sunt în „Rezolvare laborator 6.md”.
-- =============================================================================

-- Pregătire: ștergerea obiectelor rămase de la o rulare anterioară
DROP INDEX IF EXISTS IDX_EMP_NUME_ANG;
DROP INDEX IF EXISTS IDX_ANG_ID_UNIC;
DROP INDEX IF EXISTS IDX_ANG_NUME_PREN_DATA;
DROP INDEX IF EXISTS IDX_ANG_ID_DEP;
DROP INDEX IF EXISTS IDX_DEP_UPPER_DEN;
DROP INDEX IF EXISTS IDX_ANG_LOWER_NUME;
DROP INDEX IF EXISTS IDX_ANG_SALARIU_NUME;
DROP TABLE IF EXISTS angajati_auto;


-- 1. Conectarea la baza de date HR: tabelele existente și numărul de înregistrări
SELECT name AS tabel
FROM sqlite_master
WHERE type = 'table'
ORDER BY name;

SELECT COUNT(*) AS total_angajati FROM angajati;
SELECT COUNT(*) AS total_departamente FROM departamente;


-- 2. Index normal (neunic) IDX_EMP_NUME_ANG asupra coloanei nume din tabelul angajati
CREATE INDEX IDX_EMP_NUME_ANG ON angajati (nume);

-- Verificare: căutarea după nume folosește indexul (SEARCH ... USING INDEX)
EXPLAIN QUERY PLAN
SELECT id_angajat, prenume, nume
FROM angajati
WHERE nume = 'King';


-- 3. Indecși unici asupra id_angajat și asupra combinației (nume, prenume, data_angajare)

-- 3.1 Metoda automată: SGBD-ul creează singur indecșii pentru constrângerile
--     PRIMARY KEY și UNIQUE. SQLite nu acceptă ALTER TABLE ... ADD CONSTRAINT pentru
--     aceste constrângeri, de aceea ele se declară la crearea tabelei
--     (angajati_auto este o copie a tabelei angajati).
CREATE TABLE angajati_auto (
    id_angajat     DECIMAL(6),
    prenume        VARCHAR(20),
    nume           VARCHAR(25) NOT NULL,
    email          VARCHAR(25) NOT NULL,
    telefon        VARCHAR(20),
    data_angajare  DATE NOT NULL,
    id_functie     VARCHAR(10) NOT NULL,
    salariu        DECIMAL(8,2),
    comision       DECIMAL(2,2),
    id_manager     DECIMAL(6),
    id_departament DECIMAL(4),
    CONSTRAINT pk_angajati_auto PRIMARY KEY (id_angajat),
    CONSTRAINT uq_ang_nume_pren_data UNIQUE (nume, prenume, data_angajare)
);

INSERT INTO angajati_auto
SELECT *
FROM angajati;

-- Indecșii creați automat: origin = pk (cheie primară) și u (constrângere UNIQUE)
PRAGMA index_list('angajati_auto');

-- 3.2 Metoda manuală: CREATE UNIQUE INDEX pe tabela angajati
--     (pentru id_angajat există deja și indexul automat al cheii primare)
CREATE UNIQUE INDEX IDX_ANG_ID_UNIC ON angajati (id_angajat);
CREATE UNIQUE INDEX IDX_ANG_NUME_PREN_DATA ON angajati (nume, prenume, data_angajare);


-- 4. Index neunic asupra coloanei id_departament din angajati, pentru join-ul cu departamente
CREATE INDEX IDX_ANG_ID_DEP ON angajati (id_departament);

-- Verificare: angajații departamentului sunt găsiți prin index, fără parcurgerea tabelei
EXPLAIN QUERY PLAN
SELECT a.nume, d.denumire_departament
FROM departamente d
JOIN angajati a ON a.id_departament = d.id_departament
WHERE d.denumire_departament = 'Sales';


-- 5. Indecși bazați pe expresii, pentru căutări case insensitive
--    (în această bază de date coloana den_departament se numește denumire_departament)
CREATE INDEX IDX_DEP_UPPER_DEN ON departamente (UPPER(denumire_departament));
CREATE INDEX IDX_ANG_LOWER_NUME ON angajati (LOWER(nume));

-- Verificare: condiția trebuie scrisă cu aceeași expresie ca în index
EXPLAIN QUERY PLAN
SELECT id_departament, denumire_departament
FROM departamente
WHERE UPPER(denumire_departament) = 'SALES';

SELECT id_departament, denumire_departament
FROM departamente
WHERE UPPER(denumire_departament) = 'SALES';

EXPLAIN QUERY PLAN
SELECT id_angajat, prenume, nume
FROM angajati
WHERE LOWER(nume) = 'king';

SELECT id_angajat, prenume, nume
FROM angajati
WHERE LOWER(nume) = 'king';


-- 6. Dicționarul datelor: numele indexului, coloana, poziția coloanei în index și
--    unicitatea, pentru toți indecșii tabelelor angajati și departamente
SELECT m.name AS tabel,
       il.name AS nume_index,
       COALESCE(ii.name, '<expresie>') AS coloana,
       ii.seqno + 1 AS pozitie,
       CASE il."unique" WHEN 1 THEN 'UNIC' ELSE 'NEUNIC' END AS unicitate,
       CASE il.origin
           WHEN 'pk' THEN 'automat (PRIMARY KEY)'
           WHEN 'u'  THEN 'automat (UNIQUE)'
           ELSE 'manual (CREATE INDEX)'
       END AS creat
FROM sqlite_master AS m
JOIN pragma_index_list(m.name) AS il
JOIN pragma_index_info(il.name) AS ii
WHERE m.type = 'table'
  AND m.name IN ('angajati', 'departamente')
ORDER BY m.name, il.name, ii.seqno;


-- 7. Eliminarea indexului de la exercițiul 2
DROP INDEX IDX_EMP_NUME_ANG;

-- Verificare: indexul nu mai apare în lista indecșilor tabelei angajati
PRAGMA index_list('angajati');


-- 8. Executarea interogărilor (în enunț sunt tipărite sub punctul 7: a, b, c).
--    Înaintea fiecăreia este afișat planul real ales de SQLite înainte de optimizare.

-- 8.a Numele și salariul angajaților care câștigă mai mult de 2850 $
EXPLAIN QUERY PLAN
SELECT nume, salariu
FROM angajati
WHERE salariu > 2850;

SELECT nume, salariu
FROM angajati
WHERE salariu > 2850;

-- 8.b Numele angajatului și numărul departamentului pentru angajatul nr. 104
EXPLAIN QUERY PLAN
SELECT nume, id_departament
FROM angajati
WHERE id_angajat = 104;

SELECT nume, id_departament
FROM angajati
WHERE id_angajat = 104;

-- 8.c Numele și salariul angajaților al căror salariu nu se află în domeniul 1500-2850 $
EXPLAIN QUERY PLAN
SELECT nume, salariu
FROM angajati
WHERE salariu NOT BETWEEN 1500 AND 2850;

SELECT nume, salariu
FROM angajati
WHERE salariu NOT BETWEEN 1500 AND 2850;


-- 9. Planul primar de execuție (algebra relațională)
--    a: π nume, salariu (σ salariu > 2850 (angajati))
--    b: π nume, id_departament (σ id_angajat = 104 (angajati))
--    c: π nume, salariu (σ !(salariu >= 1500 and salariu <= 2850) (angajati))


-- 10. Planuri echivalente cu planul primar, scrise în SQL.
--     Fiecare plan returnează același număr de tupluri ca planul primar.
--     a1: σ salariu > 2850 (π nume, salariu (angajati))
--     a2: π nume, salariu (angajati) - π nume, salariu (σ salariu <= 2850 (angajati))
--     b1: π nume, id_departament (σ id_angajat = 104 (π id_angajat, nume, id_departament (angajati)))
--     b2: π nume, id_departament (angajati - σ id_angajat != 104 (angajati))
--     c1: π nume, salariu (σ salariu < 1500 or salariu > 2850 (angajati))
--     c2: π nume, salariu (σ salariu < 1500 (angajati)) ∪ π nume, salariu (σ salariu > 2850 (angajati))
--     c3: π nume, salariu (angajati) - π nume, salariu (σ salariu >= 1500 and salariu <= 2850 (angajati))
SELECT 'a  primar' AS plan, COUNT(*) AS tupluri
FROM (SELECT DISTINCT nume, salariu FROM angajati WHERE salariu > 2850)
UNION ALL
SELECT 'a1', COUNT(*)
FROM (SELECT nume, salariu FROM (SELECT DISTINCT nume, salariu FROM angajati) WHERE salariu > 2850)
UNION ALL
SELECT 'a2', COUNT(*)
FROM (SELECT nume, salariu FROM angajati
      EXCEPT
      SELECT nume, salariu FROM angajati WHERE salariu <= 2850)
UNION ALL
SELECT 'b  primar', COUNT(*)
FROM (SELECT DISTINCT nume, id_departament FROM angajati WHERE id_angajat = 104)
UNION ALL
SELECT 'b1', COUNT(*)
FROM (SELECT DISTINCT nume, id_departament
      FROM (SELECT id_angajat, nume, id_departament FROM angajati)
      WHERE id_angajat = 104)
UNION ALL
SELECT 'b2', COUNT(*)
FROM (SELECT DISTINCT nume, id_departament
      FROM (SELECT * FROM angajati
            EXCEPT
            SELECT * FROM angajati WHERE id_angajat <> 104))
UNION ALL
SELECT 'c  primar', COUNT(*)
FROM (SELECT DISTINCT nume, salariu FROM angajati WHERE NOT (salariu >= 1500 AND salariu <= 2850))
UNION ALL
SELECT 'c1', COUNT(*)
FROM (SELECT DISTINCT nume, salariu FROM angajati WHERE salariu < 1500 OR salariu > 2850)
UNION ALL
SELECT 'c2', COUNT(*)
FROM (SELECT nume, salariu FROM angajati WHERE salariu < 1500
      UNION
      SELECT nume, salariu FROM angajati WHERE salariu > 2850)
UNION ALL
SELECT 'c3', COUNT(*)
FROM (SELECT nume, salariu FROM angajati
      EXCEPT
      SELECT nume, salariu FROM angajati WHERE salariu >= 1500 AND salariu <= 2850);


-- 11. Câmpurile care trebuie indexate
--     a, c: angajati (salariu, nume) - index compus, neunic, ascendent. salariu este în
--           WHERE, iar nume este adăugat ca interogarea să se rezolve doar din index.
--     b:    angajati (id_angajat) - are deja index unic (cheia primară și IDX_ANG_ID_UNIC),
--           nu este nevoie de un index nou.


-- 12. Crearea indexului necesar pentru optimizarea interogărilor a și c
CREATE INDEX IDX_ANG_SALARIU_NUME ON angajati (salariu ASC, nume ASC);


-- 13. Executarea din nou a interogărilor de la punctul 8, cu planul de după indexare

-- 13.a
EXPLAIN QUERY PLAN
SELECT nume, salariu
FROM angajati
WHERE salariu > 2850;

SELECT nume, salariu
FROM angajati
WHERE salariu > 2850;

-- 13.b
EXPLAIN QUERY PLAN
SELECT nume, id_departament
FROM angajati
WHERE id_angajat = 104;

SELECT nume, id_departament
FROM angajati
WHERE id_angajat = 104;

-- 13.c
EXPLAIN QUERY PLAN
SELECT nume, salariu
FROM angajati
WHERE salariu NOT BETWEEN 1500 AND 2850;

SELECT nume, salariu
FROM angajati
WHERE salariu NOT BETWEEN 1500 AND 2850;

-- 13.c rescris: NOT BETWEEN nu permite căutarea în index (planul rămâne SCAN),
--     de aceea condiția este împărțită în două intervale, fiecare căutat în index
EXPLAIN QUERY PLAN
SELECT nume, salariu FROM angajati WHERE salariu < 1500
UNION ALL
SELECT nume, salariu FROM angajati WHERE salariu > 2850;

SELECT nume, salariu FROM angajati WHERE salariu < 1500
UNION ALL
SELECT nume, salariu FROM angajati WHERE salariu > 2850;


-- 14. Compararea planurilor de execuție și a statisticilor
--     a: SCAN angajati  ->  SEARCH ... USING COVERING INDEX IDX_ANG_SALARIU_NUME (salariu>?)
--     b: SEARCH ... USING INDEX IDX_ANG_ID_UNIC (id_angajat=?)  ->  neschimbat
--     c: SCAN angajati  ->  SCAN ... USING COVERING INDEX (forma originală)
--                       ->  două SEARCH ... USING COVERING INDEX (forma rescrisă)
--     Tabelul cu statistici este în „Rezolvare laborator 6.md”.


-- 15. Formulări care optimizează interogările fără indecși.
--     NOT INDEXED obligă SQLite să ignore indecșii, ca într-o tabelă neindexată.

-- 15.b id_angajat este unic, deci există cel mult un rând: LIMIT 1 oprește
--      parcurgerea tabelei la primul rând găsit
SELECT nume, id_departament
FROM angajati NOT INDEXED
WHERE id_angajat = 104
LIMIT 1;

-- 15.c Negația este înlocuită cu două comparații simple; în OR prima este pusă
--      condiția care este adevărată cel mai des, a doua nu se mai evaluează
SELECT nume, salariu
FROM angajati NOT INDEXED
WHERE salariu > 2850 OR salariu < 1500;
