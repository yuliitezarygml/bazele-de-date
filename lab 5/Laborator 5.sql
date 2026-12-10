-- Ex. 1: Interogarea corectata (coloana este salariu, nu salariul)
SELECT nume, id_functie, salariu AS sal 
FROM angajati;

-- Ex. 2: Selectarea tuturor datelor din tabela departamente
SELECT * 
FROM departamente;

-- Ex. 3: Tabela Salariu nu exista in baza de date, interogarea ar esua
-- SELECT * FROM Salariu;

-- Ex. 4: Corectarea erorilor - virgula dupa nume, operatorul *, alias cu ghilimele
SELECT id_angajat, nume, salariu * 12 AS "Salariu anual" 
FROM angajati;

-- Ex. 5: Structura si continutul tabelului departamente
PRAGMA table_info(departamente);

SELECT * 
FROM departamente;

-- Ex. 6: Structura tabelului angajati
PRAGMA table_info(angajati);

-- Ex. 7: Atributele id_angajat, nume, id_functie, data_angajare cu alias "Lucreaza din"
SELECT id_angajat, nume, id_functie, data_angajare AS "Lucreaza din" 
FROM angajati;

-- Ex. 8: Redenumirea atributelor cu aliasuri in limba romana
SELECT id_angajat AS "Identificatorul", 
       nume AS "Numele angajatului", 
       id_functie AS "Functia", 
       data_angajare AS "Data angajarii" 
FROM angajati;

-- Ex. 9: Lista functiilor din angajati cu duplicate si fara duplicate
SELECT id_functie 
FROM angajati;

SELECT DISTINCT id_functie 
FROM angajati;

-- Ex. 10: Numele concatenat cu functia, separate prin virgula si spatiu
SELECT nume || ', ' || id_functie AS "Angajat si functie" 
FROM angajati;

-- Ex. 11: Toate coloanele concatenate separate prin virgula
SELECT id_angajat || ', ' || prenume || ', ' || nume || ', ' || email || ', ' || telefon || ', ' || data_angajare || ', ' || id_functie || ', ' || salariu AS "Informatii complete" 
FROM angajati;

-- Ex. 12: Selectarea tuturor angajatilor
SELECT * 
FROM angajati;

-- Ex. 13: Selectarea coloanelor id_angajat, nume, prenume, id_functie
SELECT id_angajat, nume, prenume, id_functie 
FROM angajati;

-- Ex. 14: Salariati care castiga peste 12000 $
SELECT nume, salariu 
FROM angajati 
WHERE salariu > 12000;

-- Ex. 15: Numele si numarul departamentului pentru angajatul cu id = 176
SELECT nume, id_departament 
FROM angajati 
WHERE id_angajat = 176;

-- Ex. 16: Salariati al caror salariu NU se afla in intervalul 5000 - 12000 $
SELECT nume, salariu 
FROM angajati 
WHERE salariu NOT BETWEEN 5000 AND 12000;

-- Ex. 17: Angajatii cu numele Matos si Taylor, ordonati dupa data angajarii
SELECT nume, id_functie, data_angajare 
FROM angajati 
WHERE nume IN ('Matos', 'Taylor') 
ORDER BY data_angajare ASC;

-- Ex. 18: Salariati din departamentele 20 si 50, ordonati alfabetic dupa nume
SELECT nume, id_departament 
FROM angajati 
WHERE id_departament IN (20, 50) 
ORDER BY nume ASC;

-- Ex. 19: Nume si salariu (intre 5000 si 12000 $) din departamentul 20 sau 50
SELECT nume AS "Angajat", salariu AS "Salariu_lunar" 
FROM angajati 
WHERE (salariu BETWEEN 5000 AND 12000) 
  AND id_departament IN (20, 50);

-- Ex. 20: Angajati angajati intre 20 Februarie 1987 si 1 Mai 1989, ordonat crescator dupa data
SELECT nume, id_functie, data_angajare 
FROM angajati 
WHERE data_angajare BETWEEN '1987-02-20' AND '1989-05-01' 
ORDER BY data_angajare ASC;

-- Ex. 21: Salariati angajati in anul 1994
SELECT nume, data_angajare 
FROM angajati 
WHERE strftime('%Y', data_angajare) = '1994';

-- Ex. 22: Angajatii fara manager (IS NULL)
SELECT nume, id_functie 
FROM angajati 
WHERE id_manager IS NULL;

-- Ex. 23: Salariati cu comision, ordonati descrescator dupa salariu si comision
SELECT nume, salariu, comision 
FROM angajati 
WHERE comision IS NOT NULL AND comision > 0 
ORDER BY salariu DESC, comision DESC;

-- Ex. 24: Toti angajatii ordonati descrescator dupa salariu si comision (NULL apare ultimul)
SELECT nume, salariu, comision 
FROM angajati 
ORDER BY salariu DESC, comision DESC;

-- Ex. 25: Numele angajatilor care contin literele a si e
SELECT nume 
FROM angajati 
WHERE LOWER(nume) LIKE '%a%' 
  AND LOWER(nume) LIKE '%e%';

-- Ex. 26: Angajatii cu a treia litera din nume A
SELECT nume 
FROM angajati 
WHERE UPPER(nume) LIKE '__A%';

-- Ex. 27: Angajatii cu doua litere L in nume si (departamentul 30 sau manager 101)
SELECT nume, id_departament, id_manager 
FROM angajati 
WHERE UPPER(nume) LIKE '%L%L%' 
  AND (id_departament = 30 OR id_manager = 101);

-- Ex. 28: Functia contine clerk sau rep, iar salariul nu este 2500, 3500 sau 7000
SELECT nume, id_functie, salariu 
FROM angajati 
WHERE (LOWER(id_functie) LIKE '%clerk%' OR LOWER(id_functie) LIKE '%rep%') 
  AND salariu NOT IN (2500, 3500, 7000);

-- Ex. 29: Salariul mai mare decat comisionul marit de 5 ori
SELECT nume, salariu, comision 
FROM angajati 
WHERE comision IS NOT NULL 
  AND salariu > ((salariu * comision) * 5);

-- Ex. 30: Angajatii din categoria functionari (id_functie contine CLERK)
SELECT * 
FROM angajati 
WHERE UPPER(id_functie) LIKE '%CLERK%';

-- Ex. 31: Comenzile incheiate de angajatul cu id_angajat = 161
SELECT * 
FROM comenzi 
WHERE id_angajat = 161;

-- Ex. 32: Comenzile lansate online dupa 1 ianuarie 2000
SELECT * 
FROM comenzi 
WHERE LOWER(modalitate) = 'online' 
  AND data_comanda > '2000-01-01';

-- Ex. 33: Jonctiunea angajati cu departamente
SELECT a.id_angajat, a.nume, a.prenume, a.id_manager, a.id_departament, d.denumire_departament 
FROM angajati a 
JOIN departamente d ON a.id_departament = d.id_departament;

-- Ex. 34: Data curenta in formate diferite
SELECT datetime('now') AS "Data curenta", 
       strftime('%d-%m-%Y', 'now') AS "Format zi-luna-an", 
       strftime('%Y-%m-%d %H:%M:%S', 'now') AS "Format ISO";

-- Ex. 35: Salariul marit cu 15.5% (rotunjit)
SELECT id_angajat, nume, salariu, 
       ROUND(salariu * 1.155) AS "Salariu majorat" 
FROM angajati;

-- Ex. 36: Coloana Majorare = salariul nou - salariul vechi
SELECT id_angajat, nume, salariu, 
       ROUND(salariu * 1.155) AS "Salariu majorat",
       ROUND(salariu * 1.155) - salariu AS "Majorare" 
FROM angajati;

-- Ex. 37: Numele cu majuscule (incepe cu J, A, M) si lungimea numelui
SELECT UPPER(nume) AS "Nume majuscule", 
       LENGTH(nume) AS "Lungime nume" 
FROM angajati 
WHERE UPPER(nume) LIKE 'J%' 
   OR UPPER(nume) LIKE 'A%' 
   OR UPPER(nume) LIKE 'M%' 
ORDER BY nume ASC;

-- Ex. 38: Text compus cu operatorul de concatenare ||
SELECT prenume || ' ' || nume || ' castiga ' || salariu || ' lunar dar doreste ' || (salariu * 3) AS "Salariu ideal" 
FROM angajati;

-- Ex. 39: Prenume cu initiala mare, nume cu majuscule, lungimea numelui
SELECT UPPER(SUBSTR(prenume, 1, 1)) || LOWER(SUBSTR(prenume, 2)) AS "Prenume", 
       UPPER(nume) AS "Nume", 
       LENGTH(nume) AS "Lungime" 
FROM angajati 
WHERE UPPER(nume) LIKE 'J%' 
   OR UPPER(nume) LIKE 'M%' 
   OR UPPER(nume) LIKE '__A%' 
ORDER BY LENGTH(nume) DESC;

-- Ex. 40: Angajatii cu prenumele Steven (case-insensitive, eliminare spatii)
SELECT id_angajat, nume, id_departament 
FROM angajati 
WHERE UPPER(TRIM(prenume)) = 'STEVEN';

-- Ex. 41: Nume terminat cu e, lungimea numelui si prima aparitie a literei a
SELECT id_angajat, nume, 
       LENGTH(nume) AS "Lungime nume", 
       INSTR(LOWER(nume), 'a') AS "Pozitie prima litera a" 
FROM angajati 
WHERE LOWER(nume) LIKE '%e';

-- Ex. 42: Salariati care au lucrat un numar intreg de saptamani
SELECT id_angajat, nume, data_angajare 
FROM angajati 
WHERE CAST((julianday('now') - julianday(data_angajare)) AS INT) % 7 = 0;

-- Ex. 43: Salariul marit cu 15% si numarul de sute, pentru salarii nedivizibile cu 1000
SELECT id_angajat, nume, salariu, 
       ROUND(salariu * 1.15, 2) AS "Salariu nou", 
       CAST((salariu * 1.15) / 100 AS INT) AS "Numar sute" 
FROM angajati 
WHERE salariu % 1000 != 0;

-- Ex. 44: Numele si data angajarii celor cu comision, formatate cu latime fixa
SELECT printf('%-20s', nume) AS "Nume angajat", 
       printf('%-15s', data_angajare) AS "Data angajarii" 
FROM angajati 
WHERE comision IS NOT NULL AND comision > 0;

-- Ex. 45: Numarul de luni lucrate de la angajare (MONTHS_WORKED)
SELECT nume, 
       CAST((julianday('now') - julianday(data_angajare)) / 30.4375 AS INT) AS MONTHS_WORKED 
FROM angajati 
ORDER BY MONTHS_WORKED DESC;

-- Ex. 46: Data de peste 30 de zile
SELECT datetime('now', '+30 days') AS "Peste 30 zile";

-- Ex. 47: Numarul de zile ramase pana la sfarsitul anului curent
SELECT CAST(julianday(strftime('%Y', 'now') || '-12-31') - julianday('now') AS INT) AS "Zile pana la sfarsitul anului";

-- Ex. 48: Data de peste 12 ore si peste 5 minute
SELECT datetime('now', '+12 hours') AS "Peste 12 ore", 
       datetime('now', '+5 minutes') AS "Peste 5 minute";

-- Ex. 49: Nume si prenume, data angajarii si data negocierii (prima zi de Luni dupa 6 luni)
SELECT prenume || ' ' || nume AS "Angajat", 
       data_angajare, 
       date(data_angajare, '+6 months', 'weekday 1') AS "Negociere" 
FROM angajati;

-- Ex. 50: Numele si numarul de luni de la data angajarii
SELECT nume, 
       ROUND((julianday('now') - julianday(data_angajare)) / 30.4375) AS "Luni lucrate" 
FROM angajati 
ORDER BY "Luni lucrate" DESC;

-- Ex. 51: Numele, data angajarii si ziua saptamanii, ordonat incepand cu Luni
SELECT nume, data_angajare, 
       CASE strftime('%w', data_angajare) 
            WHEN '0' THEN 'Duminica' 
            WHEN '1' THEN 'Luni' 
            WHEN '2' THEN 'Marti' 
            WHEN '3' THEN 'Miercuri' 
            WHEN '4' THEN 'Joi' 
            WHEN '5' THEN 'Vineri' 
            WHEN '6' THEN 'Sambata' 
       END AS "Zi" 
FROM angajati 
ORDER BY ((CAST(strftime('%w', data_angajare) AS INT) + 6) % 7);

-- Ex. 52: Numele si comisionul; daca e NULL se afiseaza Fara comision
SELECT nume, 
       IFNULL(CAST(comision AS TEXT), 'Fara comision') AS "Comision" 
FROM angajati;

-- Ex. 53: Salariati al caror venit total depaseste 10000 $
SELECT nume, salariu, comision 
FROM angajati 
WHERE (salariu + (salariu * IFNULL(comision, 0))) > 10000;

-- Ex. 54: Marirea de salariu conditionata (CASE) - coloana Salariu renegociat
SELECT nume, id_functie, salariu, 
       CASE id_functie 
            WHEN 'IT_PROG' THEN salariu * 1.20 
            WHEN 'SA_REP'  THEN salariu * 1.25 
            WHEN 'SA_MAN'  THEN salariu * 1.35 
            ELSE salariu 
       END AS "Salariu renegociat" 
FROM angajati;

-- Ex. 55: Angajatii cu salariu mai mic decat maximul din IT_PROG
SELECT id_angajat, prenume, id_functie, salariu 
FROM angajati 
WHERE id_functie != 'IT_PROG' 
  AND salariu < (
      SELECT MAX(salariu) 
      FROM angajati 
      WHERE id_functie = 'IT_PROG'
  );

-- Ex. 56: Angajatii cu salariu mai mic decat minimul din IT_PROG
SELECT id_angajat, prenume, id_functie, salariu 
FROM angajati 
WHERE id_functie != 'IT_PROG' 
  AND salariu < (
      SELECT MIN(salariu) 
      FROM angajati 
      WHERE id_functie = 'IT_PROG'
  );

-- Ex. 57: Comenzile incheiate de angajati (jonctiune comenzi cu angajati)
SELECT c.numar_comanda, c.data_comanda, c.modalitate, a.id_angajat, a.nume, a.prenume 
FROM comenzi c 
JOIN angajati a ON c.id_angajat = a.id_angajat;

-- Ex. 58: Comenzile incheiate de angajatul Greene in luna noiembrie
SELECT c.numar_comanda, c.data_comanda, a.nume 
FROM comenzi c 
JOIN angajati a ON c.id_angajat = a.id_angajat 
WHERE a.nume = 'Greene' 
  AND strftime('%m', c.data_comanda) = '11';

-- Ex. 59: Valoarea produselor comandate (cantitate * pret)
SELECT p.denumire_produs, rc.pret, rc.cantitate, 
       (rc.cantitate * rc.pret) AS valoare 
FROM rand_comenzi rc 
JOIN produse p ON rc.id_produs = p.id_produs;

-- Ex. 60: Doar produsele cu valoarea cuprinsa intre 1000 si 2000
SELECT p.denumire_produs, rc.pret, rc.cantitate, 
       (rc.cantitate * rc.pret) AS valoare 
FROM rand_comenzi rc 
JOIN produse p ON rc.id_produs = p.id_produs 
WHERE (rc.cantitate * rc.pret) BETWEEN 1000 AND 2000;

-- Ex. 61: LEFT JOIN - toate produsele, chiar daca nu au fost comandate
SELECT p.id_produs, p.denumire_produs, rc.cantitate 
FROM produse p 
LEFT JOIN rand_comenzi rc ON p.id_produs = rc.id_produs;

-- Ex. 62: Numele angajatului si numele sefului direct (self-join)
SELECT a.nume AS "Nume Angajat", 
       m.nume AS "Nume Sef Direct" 
FROM angajati a 
JOIN angajati m ON a.id_manager = m.id_angajat;

-- Ex. 63: Angajatii care sunt in acelasi departament cu Smith
SELECT nume, prenume, id_departament 
FROM angajati 
WHERE id_departament = (
    SELECT id_departament 
    FROM angajati 
    WHERE nume = 'Smith'
) 
AND nume != 'Smith';

-- Ex. 64: Produsele cu pretul de lista cel mai mic
SELECT id_produs, denumire_produs, pret_lista 
FROM produse 
WHERE pret_lista = (
    SELECT MIN(pret_lista) 
    FROM produse
);

-- Ex. 65: Numele salariatului, codul si numele departamentului
SELECT a.nume, a.id_departament, d.denumire_departament 
FROM angajati a 
LEFT JOIN departamente d ON a.id_departament = d.id_departament;

-- Ex. 66: Titlurile functiilor prezente in departamentul 30
SELECT DISTINCT f.denumire_functie 
FROM angajati a 
JOIN functii f ON a.id_functie = f.id_functie 
WHERE a.id_departament = 30;

-- Ex. 67: Numele salariatului, departamentul si orasul pentru cei cu comision
SELECT a.nume, d.denumire_departament, l.oras 
FROM angajati a 
JOIN departamente d ON a.id_departament = d.id_departament 
JOIN locatii l ON d.id_locatie = l.id_locatie 
WHERE a.comision IS NOT NULL AND a.comision > 0;

-- Ex. 68: Numele salariatilor si departamentul pentru cei cu litera A in nume
SELECT a.nume, d.denumire_departament 
FROM angajati a 
JOIN departamente d ON a.id_departament = d.id_departament 
WHERE UPPER(a.nume) LIKE '%A%';

-- Ex. 69: Numele, functia, departamentul pentru salariati din Oxford
SELECT a.nume, a.id_functie, a.id_departament, d.denumire_departament 
FROM angajati a 
JOIN departamente d ON a.id_departament = d.id_departament 
JOIN locatii l ON d.id_locatie = l.id_locatie 
WHERE UPPER(l.oras) = 'OXFORD';

-- Ex. 70: Cod angajat, nume angajat, cod manager, nume manager
SELECT a.id_angajat AS "Ang#", 
       a.nume AS "Angajat", 
       m.id_angajat AS "Mgr#", 
       m.nume AS "Manager" 
FROM angajati a 
JOIN angajati m ON a.id_manager = m.id_angajat;

-- Ex. 71: Toti angajatii inclusiv cei fara sef (LEFT JOIN)
SELECT a.id_angajat AS "Ang#", 
       a.nume AS "Angajat", 
       m.id_angajat AS "Mgr#", 
       m.nume AS "Manager" 
FROM angajati a 
LEFT JOIN angajati m ON a.id_manager = m.id_angajat;

-- Ex. 72: Numele angajatului, departamentul si colegii din acelasi departament
SELECT a.nume AS "Angajat", 
       a.id_departament AS "Dept", 
       c.nume AS "Coleg Departament" 
FROM angajati a 
JOIN angajati c ON a.id_departament = c.id_departament 
WHERE a.id_angajat != c.id_angajat 
ORDER BY a.id_departament, a.nume;

-- Ex. 73: Informatii complete angajat - nume, functie, denumire functie, departament, salariu
SELECT a.nume, a.id_functie, f.denumire_functie, d.denumire_departament, a.salariu 
FROM angajati a 
JOIN functii f ON a.id_functie = f.id_functie 
LEFT JOIN departamente d ON a.id_departament = d.id_departament;

-- Ex. 74: Salariati angajati DUPA Gates
SELECT nume, data_angajare 
FROM angajati 
WHERE data_angajare > (
    SELECT data_angajare 
    FROM angajati 
    WHERE nume = 'Gates'
);

-- Ex. 75: Salariati angajati INAINTEA sefilor lor directi
SELECT a.nume AS "Angajat", 
       a.data_angajare AS "Data_ang", 
       m.nume AS "Manager", 
       m.data_angajare AS "Data_mgr" 
FROM angajati a 
JOIN angajati m ON a.id_manager = m.id_angajat 
WHERE a.data_angajare < m.data_angajare;
