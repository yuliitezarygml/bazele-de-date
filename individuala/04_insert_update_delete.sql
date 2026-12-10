-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 04 din 11: INSERT, UPDATE, DELETE (sarcinile 8-16)
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Se rulează o singură dată, după fișierul 03.
-- =============================================================================

-- Cheile străine se verifică doar dacă sunt activate în conexiunea curentă
PRAGMA foreign_keys = ON;

-- 8. Curs nou: semestrul 4, denumirea Algebra, 72 de ore, identificatorul 201
INSERT INTO CURS (SEMESTRU, CURS_DEN, ORE, CURS_ID)
VALUES (4, 'Algebra', 72, 201);

SELECT * FROM CURS WHERE CURS_ID = 201;

-- 9. Student nou Osman Nicolai: USB (în tabelă USARB, UNIV_ID = 10), anul I, orașul Bălți,
--    data nașterii și bursa necunoscute
INSERT INTO STUDENT (ST_ID, NUME, PRENUME, BURSA, ANUL, ORAS, DATA_N, UNIV_ID)
VALUES (700, 'Osman', 'Nicolai', NULL, 1, 'Balti', NULL, 10);

SELECT * FROM STUDENT WHERE NUME = 'Osman';

-- 10. Eliminarea din NOTE_EXAM a notelor studentului cu identificatorul 100
DELETE FROM NOTE_EXAM
WHERE ST_ID = 100;

SELECT COUNT(*) AS note_student_100 FROM NOTE_EXAM WHERE ST_ID = 100;

-- 11. Mărirea ratingului universităților din Cahul cu 5
UPDATE UNIVERSITATE
SET RATING = RATING + 5
WHERE ORAS = 'Cahul';

SELECT * FROM UNIVERSITATE WHERE ORAS = 'Cahul';

-- 12. Popescu se mută cu traiul în Bălți
UPDATE STUDENT
SET ORAS = 'Balti'
WHERE NUME = 'Popescu';

SELECT ST_ID, NUME, PRENUME, ORAS FROM STUDENT WHERE NUME = 'Popescu';

-- 13. Adăugarea în STUDENTI a studenților care învață la Chișinău
--     (universitatea lor se află în Chișinău)
INSERT INTO STUDENTI
SELECT *
FROM STUDENT
WHERE UNIV_ID IN (SELECT UNIV_ID FROM UNIVERSITATE WHERE ORAS = 'Chisinau');

SELECT ST_ID, NUME, PRENUME, UNIV_ID FROM STUDENTI;

-- 14. Adăugarea în STUDENTI a studenților care au susținut cu succes (nota >= 5)
--     mai mult de 5 examene
INSERT INTO STUDENTI
SELECT *
FROM STUDENT
WHERE ST_ID IN (SELECT ST_ID
                FROM NOTE_EXAM
                WHERE NOTA >= 5
                GROUP BY ST_ID
                HAVING COUNT(*) > 5);

SELECT ST_ID, NUME, PRENUME, UNIV_ID FROM STUDENTI;

-- 15. Eliminarea din CURS a cursurilor la care niciun student nu a obținut nicio notă
DELETE FROM CURS
WHERE CURS_ID NOT IN (SELECT CURS_ID FROM NOTE_EXAM WHERE NOTA IS NOT NULL);

SELECT * FROM CURS;

-- 16. Mărirea bursei cu 20% pentru studenții cu suma notelor mai mare de 50 de puncte
UPDATE STUDENT
SET BURSA = ROUND(BURSA * 1.20, 2)
WHERE ST_ID IN (SELECT ST_ID
                FROM NOTE_EXAM
                GROUP BY ST_ID
                HAVING SUM(NOTA) > 50);

SELECT ST_ID, NUME, PRENUME, BURSA
FROM STUDENT
WHERE ST_ID IN (SELECT ST_ID FROM NOTE_EXAM GROUP BY ST_ID HAVING SUM(NOTA) > 50);
