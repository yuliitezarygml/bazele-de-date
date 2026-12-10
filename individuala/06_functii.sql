-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 06 din 11: funcții (sarcinile 28-33)
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Se rulează după fișierul 04. Conține doar interogări, deci poate fi rulat
-- de mai multe ori.
-- =============================================================================

-- 28. Numele și prenumele studenților cu majuscule, într-o singură coloană
SELECT UPPER(CONCAT(NUME, ' ', PRENUME)) AS student
FROM STUDENT;

-- 29. Formatul „Prenume N. - născut la data de ...”
SELECT PRENUME || ' ' || SUBSTR(NUME, 1, 1) || '. - nascut la data de '
       || COALESCE(strftime('%d.%m.%Y', DATA_N), 'necunoscuta') AS student
FROM STUDENT;

-- 30. Bursa mărită cu 20%, alături de valoarea actuală
SELECT NUME, PRENUME, BURSA, ROUND(BURSA * 1.20, 2) AS bursa_marita
FROM STUDENT;

-- 31. Anul nașterii din câmpul DATA_N
SELECT NUME, PRENUME, CAST(strftime('%Y', DATA_N) AS INTEGER) AS anul_nasterii
FROM STUDENT;

-- 32. Studenții născuți într-o zi de luni (strftime('%w') returnează 0 = duminică, 1 = luni)
SELECT NUME, PRENUME, DATA_N
FROM STUDENT
WHERE strftime('%w', DATA_N) = '1';

-- 33. Numele universităților și ratingul rotunjit la prima cifră (606 -> 600, 368 -> 400).
--     În MySQL și SQL Server: ROUND(RATING, -2)
SELECT UNIV_DEN, RATING, CAST(ROUND(RATING / 100.0) * 100 AS INTEGER) AS rating_rotunjit
FROM UNIVERSITATE;
