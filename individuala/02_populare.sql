-- =============================================================================
-- LUCRUL INDIVIDUAL, SARCINA NR. 1: INTEROGAREA BAZELOR DE DATE
-- Fișierul 02 din 11: popularea bazei de date
--
-- SGBD: SQLite   |   Baza de date: universitate.db
-- Se rulează o singură dată, după fișierul 01.
--
-- Primele rânduri din fiecare INSERT sunt cele din enunț. Rândurile de după
-- comentariul „date proprii” sunt adăugate, ca fiecare sarcină să aibă rezultat.
-- Datele sunt scrise fără diacritice (Balti, Chisinau), fiindcă în SQLite UPPER
-- și LIKE tratează corect doar literele ASCII.
-- =============================================================================

-- Cheile străine se verifică doar dacă sunt activate în conexiunea curentă
PRAGMA foreign_keys = ON;

INSERT INTO UNIVERSITATE (UNIV_ID, UNIV_DEN, RATING, ORAS) VALUES
(22, 'USM',   606, 'Chisinau'),
(10, 'USARB', 296, 'Balti'),
(11, 'ULIM',  345, 'Chisinau'),
(32, 'USC',   416, 'Cahul'),
(14, 'UTM',   368, 'Chisinau');

INSERT INTO STUDENT (ST_ID, NUME, PRENUME, BURSA, ANUL, ORAS, DATA_N, UNIV_ID) VALUES
(1,   'Popescu',  'Ion',     150, 1, 'Orhei',    '1982-12-03', 10),
(3,   'Ionescu',  'Petru',   200, 3, 'Cahul',    '1980-12-01', 10),
(6,   'Sima',     'Vadim',   150, 4, 'Chisinau', '1979-06-07', 22),
(10,  'Osman',    'Nicolai', 0,   2, 'Briceni',  '1981-12-08', 10),
(12,  'Casta',    'Olga',    250, 2, 'Lipcani',  '1981-05-01', 10),
(265, 'Mantes',   'Andrei',  0,   3, 'Balti',    '1979-11-05', 10),
(32,  'Colesnic', 'Petru',   150, 5, 'Drochia',  NULL,         14),
(654, 'Luca',     'Artur',   200, 3, 'Balti',    '1981-12-01', 10),
(276, 'Petrescu', 'Elena',   200, 4, NULL,       '1981-08-05', 22),
(55,  'Banescu',  'Vald',    250, 5, 'Balti',    '1980-01-07', 10),
-- date proprii
(100, 'Rusu',     'Maria',   180, 1, 'Chisinau', '1983-04-18', 14),
(101, 'Pavlov',   'Dan',     220, 3, 'Orhei',    '1982-09-21', 11);

INSERT INTO PROFESOR (PR_ID, NUME, PRENUME, ORAS, UNIV_ID) VALUES
(24,  'Iordachi', 'Boris',   'Balti',    10),
(46,  'Nuca',     'Ion',     'Balti',    10),
(74,  'Lasescu',  'Pavel',   'Chisinau', 22),
(108, 'Stanescu', 'Nicolai', 'Chisinau', 22),
(276, 'Negrescu', 'Victor',  'Balti',    10),
(328, 'Sorescu',  'Andrei',  'Orhei',    10);

INSERT INTO CURS (CURS_ID, CURS_DEN, ORE, SEMESTRU) VALUES
(10,  'Informatica',          56, 1),
(22,  'Fizica',               34, 1),
(43,  'Matematica',           56, 2),
(56,  'Istoria',              34, 4),
(94,  'Limba Engleza',        56, 3),
(73,  'Educatia fizica',      34, 5),
-- date proprii
(105, 'Informatica aplicata', 60, 4);

INSERT INTO NOTE_EXAM (EXAM_ID, ST_ID, CURS_ID, NOTA, DATA_EXAM) VALUES
(145, 12,  10,  10,   '2025-01-12'),
(34,  32,  10,  9,    '2025-01-23'),
(75,  55,  10,  9,    '2025-01-05'),
(238, 12,  22,  6,    '2025-06-17'),
(639, 55,  22,  NULL, '2025-06-22'),
(43,  6,   22,  5,    '2025-01-18'),
-- date proprii
(801, 654, 10,  9,    '2025-01-12'),
(802, 654, 22,  8,    '2025-01-18'),
(803, 654, 43,  10,   '2025-06-17'),
(804, 654, 56,  9,    '2025-06-22'),
(805, 654, 94,  8,    '2025-06-25'),
(806, 654, 105, 9,    '2025-06-27'),
(807, 1,   10,  8,    '2025-01-12'),
(808, 1,   43,  7,    '2025-06-17'),
(809, 3,   10,  10,   '2025-01-12'),
(810, 3,   43,  10,   '2025-06-17'),
(811, 100, 10,  7,    '2025-01-23'),
(812, 100, 22,  4,    '2025-01-18'),
(813, 265, 105, 7,    '2025-06-27'),
(814, 276, 105, 8,    '2025-06-27'),
(815, 276, 56,  6,    '2025-06-22'),
(816, 101, 94,  9,    '2025-06-25');

-- În enunț, CURS_ID din CURS_PROF repetă PR_ID (24, 46, ...) și nu există în CURS.
-- Valorile au fost înlocuite cu cursuri existente, ca să fie respectată cheia străină.
INSERT INTO CURS_PROF (PR_ID, CURS_ID) VALUES
(24,  10),
(46,  22),
(74,  43),
(108, 56),
(276, 94),
(328, 73),
-- date proprii
(24,  105);
