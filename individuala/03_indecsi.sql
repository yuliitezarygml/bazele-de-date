-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 03 din 11: indecși (sarcinile 6-7)
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Se rulează o singură dată, după fișierul 02.
-- =============================================================================

-- 6. Mărirea vitezei de selectare a studenților după anul de studii
CREATE INDEX IDX_STUDENT_ANUL ON STUDENT (ANUL);

-- 7. Index pentru regăsirea rapidă a notelor fiecărui student, grupate după data examinării
CREATE INDEX IDX_NOTE_ST_DATA ON NOTE_EXAM (ST_ID, DATA_EXAM);
