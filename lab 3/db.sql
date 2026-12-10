-- =============================================================================
-- BAZA DE DATE: lab3.db
-- Rulați acest fișier o singură dată pentru a crea și popula baza de date.
-- =============================================================================

PRAGMA foreign_keys = ON;
BEGIN TRANSACTION;

-- ---------------------------------------------------------------------------
-- Exercițiul 1 — Relații T și S
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS T (
    A INT NOT NULL,
    B INT NOT NULL,
    C INT NOT NULL,
    PRIMARY KEY (A, B, C)
);

INSERT OR IGNORE INTO T (A, B, C) VALUES
(1, 2, 3),
(5, 6, 7),
(1, 2, 4);

CREATE TABLE IF NOT EXISTS S (
    A INT NOT NULL,
    B INT NOT NULL,
    PRIMARY KEY (A, B)
);

INSERT OR IGNORE INTO S (A, B) VALUES
(3, 4),
(7, 8),
(1, 2);


-- ---------------------------------------------------------------------------
-- Exercițiul 2 — Student, Curs, Note
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS Student (
    idst INT PRIMARY KEY,
    nume_prenume TEXT,
    grupa TEXT,
    forma TEXT
);

CREATE TABLE IF NOT EXISTS Curs (
    idcurs INT PRIMARY KEY,
    denumire TEXT,
    credite INT,
    semestru INT
);

CREATE TABLE IF NOT EXISTS Note (
    idst INT NOT NULL,
    idcurs INT NOT NULL,
    data TEXT NOT NULL,
    nota INT NOT NULL,
    PRIMARY KEY (idst, idcurs, data),
    FOREIGN KEY (idst) REFERENCES Student(idst),
    FOREIGN KEY (idcurs) REFERENCES Curs(idcurs)
);

INSERT OR IGNORE INTO Student (idst, nume_prenume, grupa, forma) VALUES
(1, 'Ana Rusu',       'IT21', 'buget'),
(2, 'Ion Munteanu',   'IT22', 'contract'),
(3, 'Maria Lungu',    'IT21', 'buget'),
(4, 'Victor Popa',    'IS21', 'contract'),
(5, 'Elena Cojocaru', 'IT22', 'buget'),
(6, 'Dan Moraru',     'IT22', 'contract'),
(7, 'Irina Botnaru',  'IS21', 'buget'),
(8, 'Pavel Guțu',     'IT21', 'contract');

INSERT OR IGNORE INTO Curs (idcurs, denumire, credite, semestru) VALUES
(101, 'Matematică discretă',             5, 1),
(102, 'Programare procedurală',          6, 1),
(103, 'Arhitectura calculatoarelor',     4, 2),
(104, 'Programare orientată pe obiecte', 6, 2),
(105, 'Baze de date',                    5, 3);

INSERT OR IGNORE INTO Note (idst, idcurs, data, nota) VALUES
(1, 101, '14.01.2026', 9),
(1, 102, '21.01.2026', 8),
(1, 104, '17.06.2026', 10),
(2, 101, '14.01.2026', 6),
(2, 103, '10.06.2026', 7),
(3, 101, '14.01.2026', 10),
(3, 102, '21.01.2026', 9),
(3, 103, '10.06.2026', 8),
(4, 102, '21.01.2026', 5),
(5, 104, '17.06.2026', 7),
(6, 101, '14.01.2026', 4),
(6, 101, '05.02.2026', 6),
(8, 101, '14.01.2026', 7),
(8, 104, '17.06.2026', 6);


-- ---------------------------------------------------------------------------
-- Exercițiul 3 — Product, PC, Laptop, Printer
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS Product (
    maker TEXT,
    model INT PRIMARY KEY,
    type TEXT
);

CREATE TABLE IF NOT EXISTS PC (
    model INT PRIMARY KEY,
    speed REAL,
    ram INT,
    ssd INT,
    price REAL
);

CREATE TABLE IF NOT EXISTS Laptop (
    model INT PRIMARY KEY,
    speed REAL,
    ram INT,
    ssd INT,
    screen REAL,
    price REAL
);

CREATE TABLE IF NOT EXISTS Printer (
    model INT PRIMARY KEY,
    color TEXT,
    type TEXT,
    price REAL
);

INSERT OR IGNORE INTO Product (maker, model, type) VALUES
('A', 1001, 'pc'),
('A', 1002, 'pc'),
('A', 2001, 'laptop'),
('A', 3001, 'printer'),
('B', 1003, 'pc'),
('B', 2002, 'laptop'),
('C', 1004, 'pc'),
('C', 2003, 'laptop'),
('C', 2004, 'laptop'),
('C', 3002, 'printer'),
('D', 2005, 'laptop'),
('D', 3003, 'printer'),
('E', 1005, 'pc'),
('E', 3004, 'printer'),
('G', 3005, 'printer');


INSERT OR IGNORE INTO PC (model, speed, ram, ssd, price) VALUES
(1001, 3.2, 16, 512,  850),
(1002, 2.8,  8, 256,  520),
(1003, 3.6, 32, 1000, 1350),
(1004, 2.8, 16, 512,  780),
(1005, 3.2,  8, 256,  520);

INSERT OR IGNORE INTO Laptop (model, speed, ram, ssd, screen, price) VALUES
(2001, 2.4, 16, 512,  14.0, 1100),
(2002, 2.8,  8, 256,  15.6,  640),
(2003, 3.2, 32, 1000, 16.0, 1900),
(2004, 2.4,  8, 512,  13.3,  780),
(2005, 1.8,  8, 256,  15.6,  520);

INSERT OR IGNORE INTO Printer (model, color, type, price) VALUES
(3001, 'true',  'inkjet', 120),
(3002, 'false', 'laser',  210),
(3003, 'true',  'laser',  450),
(3004, 'true',  'inkjet',  95),
(3005, 'false', 'laser',  180);

COMMIT;
