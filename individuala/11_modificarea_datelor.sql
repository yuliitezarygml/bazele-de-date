-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 11 din 11: modificarea datelor (sarcinile 62-65)
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Se rulează o singură dată, ultimul.
-- =============================================================================

-- Cheile străine se verifică doar dacă sunt activate în conexiunea curentă
PRAGMA foreign_keys = ON;

-- 62. Student nou, cu bursa și data nașterii necompletate
INSERT INTO STUDENT (ST_ID, NUME, PRENUME, ANUL, ORAS, UNIV_ID)
VALUES (701, 'Cebotari', 'Irina', 2, 'Cahul', 32);

SELECT * FROM STUDENT WHERE ST_ID = 701;

-- 63. Mărirea cu 10% a bursei studenților cu nota medie mai mare de 9
UPDATE STUDENT
SET BURSA = ROUND(BURSA * 1.10, 2)
WHERE ST_ID IN (SELECT ST_ID
                FROM NOTE_EXAM
                GROUP BY ST_ID
                HAVING AVG(NOTA) > 9);

SELECT ST_ID, NUME, PRENUME, BURSA
FROM STUDENT
WHERE ST_ID IN (SELECT ST_ID FROM NOTE_EXAM GROUP BY ST_ID HAVING AVG(NOTA) > 9);

-- 64. Ștergerea din NOTE_EXAM a înregistrărilor studenților cu identificatorul mai mare de 100
DELETE FROM NOTE_EXAM
WHERE ST_ID > 100;

SELECT COUNT(*) AS note_ramase_id_peste_100 FROM NOTE_EXAM WHERE ST_ID > 100;

-- 65. Profesorul Sorescu s-a mutat în Bălți
UPDATE PROFESOR
SET ORAS = 'Balti'
WHERE PR_ID = 328;

SELECT * FROM PROFESOR WHERE PR_ID = 328;
