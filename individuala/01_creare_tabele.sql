-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 01 din 11: crearea tabelelor (sarcinile 1-5)
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Fișierele se rulează în ordine, de la 01 la 11. Acest fișier șterge și recreează
-- toate tabelele, deci orice reluare începe de aici.
-- =============================================================================

-- Cheile străine se verifică doar dacă sunt activate în conexiunea curentă
PRAGMA foreign_keys = ON;

-- Pregătire: ștergerea tabelelor de la o rulare anterioară (întâi tabelele copil)
DROP TABLE IF EXISTS CURS_PROF;
DROP TABLE IF EXISTS NOTE_EXAM;
DROP TABLE IF EXISTS STUDENTI;
DROP TABLE IF EXISTS STUDENT;
DROP TABLE IF EXISTS PROFESOR;
DROP TABLE IF EXISTS CURS;
DROP TABLE IF EXISTS UNIVERSITATE;

-- Tabelul STUDENT este dat în enunț. Cheia străină UNIV_ID face referire la tabela
-- UNIVERSITATE, creată la sarcina 3: SQLite permite acest lucru, iar în MySQL sau
-- SQL Server tabela UNIVERSITATE trebuie creată prima.
CREATE TABLE STUDENT (
    ST_ID   INTEGER PRIMARY KEY,
    NUME    VARCHAR(30) NOT NULL,
    PRENUME VARCHAR(30) NOT NULL,
    BURSA   DECIMAL(8,2) CHECK (BURSA >= 0),
    ANUL    INTEGER NOT NULL CHECK (ANUL BETWEEN 1 AND 6),
    ORAS    VARCHAR(30),
    DATA_N  DATE,
    UNIV_ID INTEGER,
    CONSTRAINT fk_student_univ FOREIGN KEY (UNIV_ID) REFERENCES UNIVERSITATE (UNIV_ID)
);

-- Tabelul STUDENTI are aceeași structură ca STUDENT (folosit la sarcinile 13 și 14)
CREATE TABLE STUDENTI (
    ST_ID   INTEGER PRIMARY KEY,
    NUME    VARCHAR(30) NOT NULL,
    PRENUME VARCHAR(30) NOT NULL,
    BURSA   DECIMAL(8,2) CHECK (BURSA >= 0),
    ANUL    INTEGER NOT NULL CHECK (ANUL BETWEEN 1 AND 6),
    ORAS    VARCHAR(30),
    DATA_N  DATE,
    UNIV_ID INTEGER,
    CONSTRAINT fk_studenti_univ FOREIGN KEY (UNIV_ID) REFERENCES UNIVERSITATE (UNIV_ID)
);


-- 1. Tabelul PROFESOR
CREATE TABLE PROFESOR (
    PR_ID   INTEGER PRIMARY KEY,
    NUME    VARCHAR(30) NOT NULL,
    PRENUME VARCHAR(30) NOT NULL,
    ORAS    VARCHAR(30),
    UNIV_ID INTEGER,
    CONSTRAINT fk_profesor_univ FOREIGN KEY (UNIV_ID) REFERENCES UNIVERSITATE (UNIV_ID)
);

-- 2. Tabelul CURS
CREATE TABLE CURS (
    CURS_ID  INTEGER PRIMARY KEY,
    CURS_DEN VARCHAR(60) NOT NULL,
    ORE      INTEGER NOT NULL CHECK (ORE > 0),
    SEMESTRU INTEGER NOT NULL CHECK (SEMESTRU BETWEEN 1 AND 12)
);

-- 3. Tabelul UNIVERSITATE
CREATE TABLE UNIVERSITATE (
    UNIV_ID  INTEGER PRIMARY KEY,
    UNIV_DEN VARCHAR(60) NOT NULL UNIQUE,
    RATING   INTEGER CHECK (RATING >= 0),
    ORAS     VARCHAR(30)
);

-- 4. Tabelul NOTE_EXAM (NOTA poate fi NULL: examenul există, dar nota nu a fost încă introdusă)
CREATE TABLE NOTE_EXAM (
    EXAM_ID   INTEGER PRIMARY KEY,
    ST_ID     INTEGER NOT NULL,
    CURS_ID   INTEGER NOT NULL,
    NOTA      INTEGER CHECK (NOTA BETWEEN 1 AND 10),
    DATA_EXAM DATE NOT NULL,
    CONSTRAINT fk_note_student FOREIGN KEY (ST_ID) REFERENCES STUDENT (ST_ID) ON DELETE CASCADE,
    CONSTRAINT fk_note_curs FOREIGN KEY (CURS_ID) REFERENCES CURS (CURS_ID)
);

-- 5. Tabelul CURS_PROF (legătura mulți-la-mulți dintre profesori și cursuri)
CREATE TABLE CURS_PROF (
    PR_ID   INTEGER NOT NULL,
    CURS_ID INTEGER NOT NULL,
    CONSTRAINT pk_curs_prof PRIMARY KEY (PR_ID, CURS_ID),
    CONSTRAINT fk_cp_profesor FOREIGN KEY (PR_ID) REFERENCES PROFESOR (PR_ID) ON DELETE CASCADE,
    CONSTRAINT fk_cp_curs FOREIGN KEY (CURS_ID) REFERENCES CURS (CURS_ID) ON DELETE CASCADE
);
