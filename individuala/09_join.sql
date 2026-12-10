-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 09 din 11: JOIN (sarcinile 46-53)
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Se rulează după fișierul 04. Conține doar interogări, deci poate fi rulat
-- de mai multe ori.
-- =============================================================================

-- 46. Numele studenților și denumirea universității la care învață
SELECT s.NUME, s.PRENUME, u.UNIV_DEN
FROM STUDENT s
INNER JOIN UNIVERSITATE u ON s.UNIV_ID = u.UNIV_ID;

-- 47. Lista notelor, cu numele studentului și denumirea cursului
SELECT s.NUME, s.PRENUME, c.CURS_DEN, n.NOTA, n.DATA_EXAM
FROM NOTE_EXAM n
JOIN STUDENT s ON n.ST_ID = s.ST_ID
JOIN CURS c ON n.CURS_ID = c.CURS_ID
ORDER BY s.NUME, c.CURS_DEN;

-- 48. Toți profesorii și denumirea cursurilor pe care le predau
SELECT p.NUME, p.PRENUME, c.CURS_DEN
FROM PROFESOR p
LEFT JOIN CURS_PROF cp ON p.PR_ID = cp.PR_ID
LEFT JOIN CURS c ON cp.CURS_ID = c.CURS_ID
ORDER BY p.NUME;

-- 49. Toți studenții, inclusiv cei care nu au susținut niciun examen
SELECT s.ST_ID, s.NUME, s.PRENUME, n.CURS_ID, n.NOTA
FROM STUDENT s
LEFT JOIN NOTE_EXAM n ON s.ST_ID = n.ST_ID
ORDER BY s.ST_ID;

-- 50. Studenții care locuiesc în același oraș în care se află universitatea lor
SELECT s.NUME, s.PRENUME, s.ORAS, u.UNIV_DEN
FROM STUDENT s
JOIN UNIVERSITATE u ON s.UNIV_ID = u.UNIV_ID
WHERE s.ORAS = u.ORAS;

-- 51. Perechile de studenți care locuiesc în același oraș
--     (a.ST_ID < b.ST_ID elimină auto-perechile și perechile repetate)
SELECT a.NUME AS student_1, b.NUME AS student_2, a.ORAS
FROM STUDENT a
JOIN STUDENT b ON a.ORAS = b.ORAS
              AND a.ST_ID < b.ST_ID
ORDER BY a.ORAS;

-- 52. Universitățile și bursa maximă primită de studenții lor
SELECT u.UNIV_DEN, MAX(s.BURSA) AS bursa_maxima
FROM UNIVERSITATE u
LEFT JOIN STUDENT s ON s.UNIV_ID = u.UNIV_ID
GROUP BY u.UNIV_ID, u.UNIV_DEN;

-- 53. Profesorii care predau la universități cu rating mai mare de 300
SELECT p.NUME, p.PRENUME, u.UNIV_DEN, u.RATING
FROM PROFESOR p
JOIN UNIVERSITATE u ON p.UNIV_ID = u.UNIV_ID
WHERE u.RATING > 300;
