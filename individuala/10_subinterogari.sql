-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 10 din 11: subinterogări și operatori pe mulțimi (sarcinile 54-61)
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Se rulează după fișierul 04. Conține doar interogări, deci poate fi rulat
-- de mai multe ori.
-- =============================================================================

-- 54. Notele primite de Popescu, fără a-i cunoaște identificatorul
SELECT *
FROM NOTE_EXAM
WHERE ST_ID IN (SELECT ST_ID FROM STUDENT WHERE NUME = 'Popescu');

-- 55. Studenții cu bursa mai mare decât bursa medie generală
SELECT ST_ID, NUME, PRENUME, BURSA
FROM STUDENT
WHERE BURSA > (SELECT AVG(BURSA) FROM STUDENT);

-- 56. Studenții cu cea mai mare bursă din orașul lor (subinterogare corelată)
SELECT s.ST_ID, s.NUME, s.PRENUME, s.ORAS, s.BURSA
FROM STUDENT s
WHERE s.BURSA = (SELECT MAX(x.BURSA)
                 FROM STUDENT x
                 WHERE x.ORAS = s.ORAS);

-- 57. Universitățile cu ratingul mai mare decât al oricărei universități din Bălți.
--     SQLite nu are operatorul ALL; forma standard este:
--         WHERE RATING > ALL (SELECT RATING FROM UNIVERSITATE WHERE ORAS = 'Balti')
--     Mai mare decât toate valorile înseamnă mai mare decât cea mai mare dintre ele.
SELECT *
FROM UNIVERSITATE
WHERE RATING > (SELECT MAX(RATING) FROM UNIVERSITATE WHERE ORAS = 'Balti');

-- 58. Studenții care nu au susținut niciun examen
SELECT s.ST_ID, s.NUME, s.PRENUME
FROM STUDENT s
WHERE NOT EXISTS (SELECT 1
                  FROM NOTE_EXAM n
                  WHERE n.ST_ID = s.ST_ID);

-- 59. Cursurile la care s-au obținut note mai mari decât orice notă de la cursul 105.
--     SQLite nu are operatorul ANY; forma standard este:
--         WHERE n.NOTA > ANY (SELECT NOTA FROM NOTE_EXAM WHERE CURS_ID = 105)
--     Mai mare decât cel puțin o valoare înseamnă mai mare decât cea mai mică dintre ele.
SELECT DISTINCT c.CURS_ID, c.CURS_DEN
FROM CURS c
JOIN NOTE_EXAM n ON n.CURS_ID = c.CURS_ID
WHERE c.CURS_ID <> 105
  AND n.NOTA > (SELECT MIN(NOTA) FROM NOTE_EXAM WHERE CURS_ID = 105);

-- 60. Orașele unde sunt studenți, combinate cu orașele unde sunt universități
SELECT ORAS FROM STUDENT WHERE ORAS IS NOT NULL
UNION
SELECT ORAS FROM UNIVERSITATE;

-- 61. Orașele care au și studenți, și universități
SELECT ORAS FROM STUDENT
INTERSECT
SELECT ORAS FROM UNIVERSITATE;
