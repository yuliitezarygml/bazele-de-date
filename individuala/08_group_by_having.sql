-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 08 din 11: GROUP BY, HAVING (sarcinile 40-45)
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Se rulează după fișierul 04. Conține doar interogări, deci poate fi rulat
-- de mai multe ori.
-- =============================================================================

-- 40. Numărul de studenți pentru fiecare an de studii
SELECT ANUL, COUNT(*) AS nr_studenti
FROM STUDENT
GROUP BY ANUL
ORDER BY ANUL;

-- 41. Nota medie pentru fiecare curs
SELECT c.CURS_ID, c.CURS_DEN, ROUND(AVG(n.NOTA), 2) AS nota_medie
FROM CURS c
LEFT JOIN NOTE_EXAM n ON n.CURS_ID = c.CURS_ID
GROUP BY c.CURS_ID, c.CURS_DEN;

-- 42. Bursa maximă pentru fiecare oraș de proveniență a studenților
SELECT ORAS, MAX(BURSA) AS bursa_maxima
FROM STUDENT
WHERE ORAS IS NOT NULL
GROUP BY ORAS;

-- 43. Anii de studii cu bursa medie mai mare de 150
SELECT ANUL, ROUND(AVG(BURSA), 2) AS bursa_medie
FROM STUDENT
GROUP BY ANUL
HAVING AVG(BURSA) > 150;

-- 44. Cursurile la care au susținut examen mai mult de 5 studenți
SELECT c.CURS_ID, c.CURS_DEN, COUNT(DISTINCT n.ST_ID) AS nr_studenti
FROM CURS c
JOIN NOTE_EXAM n ON n.CURS_ID = c.CURS_ID
GROUP BY c.CURS_ID, c.CURS_DEN
HAVING COUNT(DISTINCT n.ST_ID) > 5;

-- 45. Pentru fiecare dată de examen, numărul de note de 9 și 10
SELECT DATA_EXAM, COUNT(CASE WHEN NOTA IN (9, 10) THEN 1 END) AS note_de_9_si_10
FROM NOTE_EXAM
GROUP BY DATA_EXAM
ORDER BY DATA_EXAM;
