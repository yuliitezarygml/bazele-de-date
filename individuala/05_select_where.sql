-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 05 din 11: SELECT, WHERE (sarcinile 17-27)
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Se rulează după fișierul 04. Conține doar interogări, deci poate fi rulat
-- de mai multe ori.
-- =============================================================================

-- 17. Întreaga informație din tabelul STUDENT
SELECT *
FROM STUDENT;

-- 18. Orașele în care locuiesc studenții, fără duplicate
SELECT DISTINCT ORAS
FROM STUDENT;

-- 19. Codul, denumirea și numărul de ore ale cursurilor, ordonate alfabetic după denumire
SELECT CURS_ID, CURS_DEN, ORE
FROM CURS
ORDER BY CURS_DEN;

-- 20. Primele 5 înregistrări din PROFESOR (în SQLite și MySQL: LIMIT; în SQL Server: TOP 5)
SELECT *
FROM PROFESOR
LIMIT 5;

-- 21. Studenții din anul 3 care beneficiază de bursă
SELECT *
FROM STUDENT
WHERE ANUL = 3
  AND BURSA > 0;

-- 22. Cursurile din semestrul 4 cu mai mult de 30 de ore
SELECT *
FROM CURS
WHERE SEMESTRU = 4
  AND ORE > 30;

-- 23. Universitățile cu rating între 300 și 600
SELECT *
FROM UNIVERSITATE
WHERE RATING BETWEEN 300 AND 600;

-- 24. Studenții din Bălți, Chișinău sau Orhei
SELECT *
FROM STUDENT
WHERE ORAS IN ('Balti', 'Chisinau', 'Orhei');

-- 25. Studenții al căror nume începe cu litera P
SELECT *
FROM STUDENT
WHERE NUME LIKE 'P%';

-- 26. Examenele la care nota nu a fost încă introdusă
SELECT *
FROM NOTE_EXAM
WHERE NOTA IS NULL;

-- 27. Cursurile a căror denumire conține cuvântul „Informatica”, indiferent de poziție
SELECT *
FROM CURS
WHERE CURS_DEN LIKE '%Informatica%';
