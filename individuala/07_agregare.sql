-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 07 din 11: funcții de agregare (sarcinile 34-39)
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Se rulează după fișierul 04. Conține doar interogări, deci poate fi rulat
-- de mai multe ori.
-- =============================================================================

-- 34. Numărul total de studenți
SELECT COUNT(*) AS total_studenti
FROM STUDENT;

-- 35. Bursa medie
SELECT ROUND(AVG(BURSA), 2) AS bursa_medie
FROM STUDENT;

-- 36. Cea mai mare și cea mai mică notă obținută la examene
SELECT MAX(NOTA) AS nota_maxima, MIN(NOTA) AS nota_minima
FROM NOTE_EXAM;

-- 37. Numărul de cursuri diferite la care s-au susținut examene
SELECT COUNT(DISTINCT CURS_ID) AS cursuri_cu_examene
FROM NOTE_EXAM;

-- 38. Suma burselor acordate studenților din anul 1
SELECT SUM(BURSA) AS suma_burse_anul_1
FROM STUDENT
WHERE ANUL = 1;

-- 39. Nota medie pentru cursul cu identificatorul 10
SELECT ROUND(AVG(NOTA), 2) AS nota_medie_curs_10
FROM NOTE_EXAM
WHERE CURS_ID = 10;
