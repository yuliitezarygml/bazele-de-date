-- Vizualizarea datelor din tabela firme
SELECT * FROM firme;

-- Vizualizarea datelor din tabela agenti
SELECT * FROM agenti;

-- Numarul total de angajati, produse si comenzi din schema companie
SELECT COUNT(*) AS total_angajati FROM angajati;
SELECT COUNT(*) AS total_produse FROM produse;
SELECT COUNT(*) AS total_comenzi FROM comenzi;

-- Crearea tabelei fosti_agenti cu coloanele codagent, numeagent, functia, codfirma, doar pentru agentul A15
DROP TABLE IF EXISTS fosti_agenti;

CREATE TABLE fosti_agenti AS
SELECT codagent, numeagent, functia, codfirma
FROM agenti
WHERE codagent = 'A15';

SELECT * FROM fosti_agenti;

-- 4.1 Redenumirea tabelei agenti in personal
ALTER TABLE agenti RENAME TO personal;

SELECT * FROM personal;

-- 4.2 Adaugarea coloanelor email si varsta in tabela personal
ALTER TABLE personal ADD COLUMN email TEXT;
ALTER TABLE personal ADD COLUMN varsta INT;

-- 4.3 Coloana email este deja de tip TEXT, selectare pentru verificare
SELECT codagent, numeagent, email, varsta FROM personal;

-- 4.4 Stergerea coloanei email din tabela personal
ALTER TABLE personal DROP COLUMN email;

-- 4.5 & 4.6 Eliminarea coloanei functia din tabela personal
ALTER TABLE personal DROP COLUMN functia;

-- 4.7 Adaugarea unui angajat nou cu varsta >= 18
INSERT INTO personal (codagent, numeagent, dataang, datanast, codfirma, varsta)
VALUES ('A99', 'Ionescu Radu', '2023-01-10', '2000-05-15', 11, 24);

-- 4.8 & 4.9 Verificarea datelor din tabela personal
SELECT * FROM personal;

-- Stergerea tabelei fosti_agenti
DROP TABLE IF EXISTS fosti_agenti;

-- Golirea tuturor inregistrarilor din tabela personal
DELETE FROM personal;

SELECT COUNT(*) AS total_inregistrari_personal FROM personal;

-- 7.1 Crearea tabelei salariati pe baza structurii tabelei angajati, fara date
DROP TABLE IF EXISTS salariati;

CREATE TABLE salariati AS 
SELECT * 
FROM angajati 
WHERE 1 = 0;

INSERT INTO salariati (id_angajat, prenume, nume, email, telefon, data_angajare, id_functie, salariu, comision, id_manager, id_departament)
VALUES (999, 'Alexandru', 'Moraru', 'amoraru@mail.com', '069123456', date('now'), 'IT_PROG', 4500.00, NULL, 102, 60);

SELECT * FROM salariati;

-- 7.2 Adaugarea in salariati a angajatilor din departamentele 20, 30 si 50
INSERT INTO salariati 
SELECT * 
FROM angajati 
WHERE id_departament IN (20, 30, 50);

SELECT id_angajat, prenume, nume, salariu, id_departament FROM salariati;

-- 7.3 Adaugarea unui angajat nou complet in tabela salariati
INSERT INTO salariati (id_angajat, prenume, nume, email, telefon, data_angajare, id_functie, salariu, comision, id_manager, id_departament)
VALUES (998, 'Mihai', 'Ciobanu', 'mciobanu@mail.com', '068112233', '2023-09-01', 'SA_REP', 3200.00, 0.15, 145, 50);

SELECT * FROM salariati WHERE id_angajat = 998;

-- 8.1 Majorarea cu 100 a salariului angajatilor din salariati care au salariul < 3000
UPDATE salariati 
SET salariu = salariu + 100 
WHERE salariu < 3000;

-- 8.2 Actualizarea salariului angajatilor al caror manager are id = 122 cu valoarea salariului angajatului cu id = 125
UPDATE salariati 
SET salariu = (SELECT salariu FROM angajati WHERE id_angajat = 125) 
WHERE id_manager = 122;

-- 8.3 Actualizarea salariului si comisionului angajatilor din dep. 50 cu salariul mai mic decat al angajatului 173, cu valorile de la angajatul 167
UPDATE salariati 
SET salariu = (SELECT salariu FROM angajati WHERE id_angajat = 167),
    comision = (SELECT comision FROM angajati WHERE id_angajat = 167)
WHERE id_departament = 50 
  AND salariu < (SELECT salariu FROM angajati WHERE id_angajat = 173);

SELECT id_angajat, nume, salariu, comision, id_departament FROM salariati WHERE id_departament = 50;

-- 9.1 Stergerea angajatilor din salariati care au id_manager 122 sau 123
DELETE FROM salariati 
WHERE id_manager IN (122, 123);

-- 9.2 Stergerea angajatilor din salariati angajati inainte de 2016
DELETE FROM salariati 
WHERE data_angajare < '2016-01-01';

-- 9.3 Stergerea tuturor angajatilor si restaurarea prin ROLLBACK
BEGIN TRANSACTION;

DELETE FROM salariati;

SELECT COUNT(*) AS total_in_timpul_tranzactiei FROM salariati;

ROLLBACK;

SELECT COUNT(*) AS total_dupa_rollback FROM salariati;
