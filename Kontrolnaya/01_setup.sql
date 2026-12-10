-- =====================================================================
--  01_setup.sql — учебная база для подготовки к контрольной
--  Запусти ЦЕЛИКОМ один раз: ⌘A (выделить всё) → ⌘↩ (Execute)
--  Создаёт отдельную базу Kontrolnaya (твою Lab3 НЕ трогает).
--  Можно перезапускать сколько угодно — всё пересоздаётся с нуля.
-- =====================================================================

DROP DATABASE IF EXISTS Kontrolnaya;
CREATE DATABASE Kontrolnaya CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE Kontrolnaya;

-- ---------- Profesor -------------------------------------------------
CREATE TABLE Profesor (
    idprof          INT AUTO_INCREMENT PRIMARY KEY,
    nume            VARCHAR(50)  NOT NULL,
    catedra         VARCHAR(30),
    salariu         DECIMAL(8,2) CHECK (salariu > 0),
    data_angajarii  DATE
);

-- ---------- Student --------------------------------------------------
CREATE TABLE Student (
    idst           INT AUTO_INCREMENT PRIMARY KEY,
    nume           VARCHAR(30) NOT NULL,
    prenume        VARCHAR(30) NOT NULL,
    grupa          VARCHAR(10) NOT NULL,
    forma          ENUM('buget','contract') DEFAULT 'buget',
    data_nasterii  DATE,
    oras           VARCHAR(30),
    email          VARCHAR(60) UNIQUE
);

-- ---------- Curs -----------------------------------------------------
CREATE TABLE Curs (
    idcurs    INT PRIMARY KEY,
    denumire  VARCHAR(80) NOT NULL,
    credite   INT CHECK (credite BETWEEN 1 AND 10),
    semestru  INT,
    idprof    INT,
    CONSTRAINT fk_curs_prof FOREIGN KEY (idprof)
        REFERENCES Profesor(idprof) ON DELETE SET NULL
);

-- ---------- Nota (связь многие-ко-многим Student <-> Curs) ----------
CREATE TABLE Nota (
    idst         INT,
    idcurs       INT,
    data_examen  DATE,
    nota         INT CHECK (nota BETWEEN 1 AND 10),
    PRIMARY KEY (idst, idcurs, data_examen),
    CONSTRAINT fk_nota_st   FOREIGN KEY (idst)   REFERENCES Student(idst) ON DELETE CASCADE,
    CONSTRAINT fk_nota_curs FOREIGN KEY (idcurs) REFERENCES Curs(idcurs)
);

-- ---------- Данные ---------------------------------------------------
INSERT INTO Profesor (nume, catedra, salariu, data_angajarii) VALUES
('Popescu Ion',     'Informatica', 15000.00, '2010-09-01'),
('Rusu Elena',      'Matematica',  12500.00, '2015-02-15'),
('Ceban Andrei',    'Informatica', 18000.00, '2008-09-01'),
('Lungu Maria',     'Fizica',      11000.00, '2020-09-01'),
('Moraru Victor',   'Informatica',  9500.00, '2023-01-10');   -- без курсов

INSERT INTO Student (nume, prenume, grupa, forma, data_nasterii, oras, email) VALUES
('Rusu',      'Ana',    'TI-231', 'buget',    '2005-03-12', 'Chisinau', 'ana.rusu@mail.md'),
('Munteanu',  'Ion',    'TI-232', 'contract', '2004-11-02', 'Balti',    'ion.m@mail.md'),
('Lungu',     'Maria',  'TI-231', 'buget',    '2005-07-25', 'Chisinau', 'maria.l@mail.md'),
('Popa',      'Victor', 'IS-231', 'contract', '2003-01-30', 'Orhei',    NULL),
('Cojocaru',  'Elena',  'TI-232', 'buget',    '2005-05-05', 'Chisinau', 'elena.c@mail.md'),
('Moraru',    'Dan',    'TI-232', 'contract', '2004-09-14', NULL,       'dan.moraru@mail.md'),
('Botnaru',   'Irina',  'IS-231', 'buget',    '2005-12-01', 'Cahul',    'irina.b@mail.md'),   -- без оценок
('Gutu',      'Pavel',  'TI-231', 'contract', '2004-02-18', 'Balti',    NULL),
('Ceban',     'Ana',    'IS-231', 'buget',    '2005-08-08', 'Chisinau', 'ana.ceban@mail.md'),
('Rotaru',    'Mihai',  'TI-231', 'contract', '2003-10-10', 'Ungheni',  'mihai.r@mail.md');   -- без оценок

INSERT INTO Curs (idcurs, denumire, credite, semestru, idprof) VALUES
(101, 'Matematica discreta',          5, 1, 2),
(102, 'Programare procedurala',       6, 1, 1),
(103, 'Arhitectura calculatoarelor',  4, 2, 3),
(104, 'Programare orientata obiect',  6, 2, 1),
(105, 'Baze de date',                 5, 3, 3),   -- нет оценок
(106, 'Fizica',                       4, 1, NULL);-- нет преподавателя

INSERT INTO Nota (idst, idcurs, data_examen, nota) VALUES
(1, 101, '2025-01-14',  9),
(1, 102, '2025-01-21',  8),
(1, 104, '2025-06-17', 10),
(1, 106, '2025-01-25',  7),
(2, 101, '2025-01-14',  6),
(2, 103, '2025-06-10',  7),
(3, 101, '2025-01-14', 10),
(3, 102, '2025-01-21',  9),
(3, 103, '2025-06-10',  8),
(3, 104, '2025-06-17',  9),
(4, 102, '2025-01-21',  4),
(4, 102, '2025-02-05',  6),   -- пересдача
(5, 104, '2025-06-17',  7),
(5, 106, '2025-01-25',  8),
(6, 101, '2025-01-14',  4),
(6, 101, '2025-02-05',  5),   -- пересдача
(8, 101, '2025-01-14',  7),
(8, 104, '2025-06-17',  6),
(9, 101, '2025-01-14',  8),
(9, 102, '2025-01-21', 10),
(9, 106, '2025-01-25',  9);

-- Проверка: должно быть 5 / 10 / 6 / 21
SELECT (SELECT COUNT(*) FROM Profesor) AS profesori,
       (SELECT COUNT(*) FROM Student)  AS studenti,
       (SELECT COUNT(*) FROM Curs)     AS cursuri,
       (SELECT COUNT(*) FROM Nota)     AS note;
