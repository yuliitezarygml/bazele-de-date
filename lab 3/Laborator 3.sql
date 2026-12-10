-- =============================================================================
-- LUCRAREA DE LABORATOR NR. 3: ALGEBRA RELAȚIONALĂ ȘI INTEROGĂRI SQL
--
-- SGBD: SQLite / MySQL / MariaDB (compatibil cu toți)
-- Baza de date: lab3.db  →  rulați mai întâi db.sql pentru a crea tabelele
-- NOTĂ: INTERSECT și EXCEPT sunt rescrise cu IN / NOT IN (compatibilitate maximă)
-- =============================================================================


-- #############################################################################
-- EXERCIȚIUL 1: EXPRESII DE ALGEBRĂ RELAȚIONALĂ
-- R = π_{A,B}(T)   |   S = relația S
-- #############################################################################

-- 1.1  R = π_A,B (T)
SELECT DISTINCT A, B
FROM T;


-- 1.2  σ_{A+B < 5} (R)
SELECT DISTINCT A, B
FROM T
WHERE A + B < 5;


-- 1.3  π_A (R)
SELECT DISTINCT A
FROM T;


-- 1.4  R × S  (produs cartezian)
SELECT R.A AS R_A, R.B AS R_B, S.A AS S_A, S.B AS S_B
FROM (SELECT DISTINCT A, B FROM T) AS R
CROSS JOIN S;


-- 1.5  R ⋈_{R.B < S.B} S  (teta-joncțiune)
SELECT R.A AS R_A, R.B AS R_B, S.A AS S_A, S.B AS S_B
FROM (SELECT DISTINCT A, B FROM T) AS R
JOIN S ON R.B < S.B;


-- 1.6  R ∪ R
SELECT DISTINCT A, B FROM T
UNION
SELECT DISTINCT A, B FROM T;


-- 1.7  R ∪ S
SELECT DISTINCT A, B FROM T
UNION
SELECT A, B FROM S;


-- 1.8  R ∩ S  (echivalent INTERSECT → JOIN pe atribute comune)
SELECT DISTINCT R.A, R.B
FROM (SELECT DISTINCT A, B FROM T) AS R
JOIN S ON R.A = S.A AND R.B = S.B;


-- 1.9  R − S  (echivalent EXCEPT → NOT IN)
SELECT DISTINCT A, B
FROM T
WHERE (A, B) NOT IN (SELECT A, B FROM S);


-- 1.10  S − R  (echivalent EXCEPT → NOT IN)
SELECT A, B
FROM S
WHERE (A, B) NOT IN (SELECT DISTINCT A, B FROM T);



-- #############################################################################
-- EXERCIȚIUL 2: OPTIMIZAREA INTEROGĂRILOR (ALGEBRĂ RELAȚIONALĂ ȘI SQL)
-- #############################################################################

-- 2.1  π_nume_prenume (Student ⋈ Note)
--      Optimizat cu semi-joncțiune: evităm joncțiunea completă
SELECT DISTINCT s.nume_prenume
FROM Student s
WHERE s.idst IN (SELECT DISTINCT idst FROM Note);


-- 2.2  σ_{idst = 3} (Student ⋈ Note)
--      Împingerea selecției pe ambele tabele înainte de joncțiune
SELECT s.idst, s.nume_prenume, s.grupa, s.forma,
       n.idcurs, n.data, n.nota
FROM (SELECT * FROM Student WHERE idst = 3) s
JOIN (SELECT * FROM Note    WHERE idst = 3) n ON s.idst = n.idst;


-- 2.3  σ_{grupa = 'IT22'} (Student ⋈ Note)
--      Împingerea selecției pe Student (grupa nu există în Note)
SELECT s.idst, s.nume_prenume, s.grupa, s.forma,
       n.idcurs, n.data, n.nota
FROM (SELECT * FROM Student WHERE grupa = 'IT22') s
JOIN Note n ON s.idst = n.idst;


-- 2.4  σ_{forma = 'buget' ∧ nota >= 9} (Student ⋈ Note)
--      Ambele condiții se pot împinge separat (AND între tabele diferite)
SELECT s.idst, s.nume_prenume, s.grupa, s.forma,
       n.idcurs, n.data, n.nota
FROM (SELECT * FROM Student WHERE forma  = 'buget') s
JOIN (SELECT * FROM Note    WHERE nota  >= 9      ) n ON s.idst = n.idst;


-- 2.5  σ_{forma = 'contract' ∨ nota >= 9} (Student ⋈ Note)
--      OR între coloane din tabele diferite → selecția nu poate fi împinsă
SELECT s.idst, s.nume_prenume, s.grupa, s.forma,
       n.idcurs, n.data, n.nota
FROM Student s
JOIN Note n ON s.idst = n.idst
WHERE s.forma = 'contract' OR n.nota >= 9;


-- 2.6  Rescrierea lui 2.5 prin UNION (permite împingerea selecției)
SELECT s.idst, s.nume_prenume, s.grupa, s.forma,
       n.idcurs, n.data, n.nota
FROM (SELECT * FROM Student WHERE forma = 'contract') s
JOIN Note n ON s.idst = n.idst
UNION
SELECT s.idst, s.nume_prenume, s.grupa, s.forma,
       n.idcurs, n.data, n.nota
FROM Student s
JOIN (SELECT * FROM Note WHERE nota >= 9) n ON s.idst = n.idst;


-- 2.7  π_{denumire, nota} (σ_{idcurs = 101} (Note ⋈ Curs))
--      Filtrăm mai întâi, produs cartezian cu constantă
SELECT c.denumire, n.nota
FROM  (SELECT denumire FROM Curs WHERE idcurs = 101        ) c
CROSS JOIN
      (SELECT DISTINCT nota FROM Note WHERE idcurs = 101   ) n;


-- 2.8  π_denumire (Curs ⋈ Note)  — la ce cursuri s-au susținut examene?
SELECT DISTINCT c.denumire
FROM Curs c
WHERE c.idcurs IN (SELECT DISTINCT idcurs FROM Note);


-- 2.9  σ_{semestru = 2} ((Student ⋈ Note) ⋈ Curs)
--      Filtrăm Curs mai întâi, reducând dimensiunea joncțiunii
SELECT s.idst, s.nume_prenume, s.grupa, s.forma,
       n.idcurs, n.data, n.nota,
       c.denumire, c.credite, c.semestru
FROM (SELECT * FROM Curs WHERE semestru = 2) c
JOIN Note    n ON c.idcurs = n.idcurs
JOIN Student s ON n.idst   = s.idst;


-- 2.10a  Toate notele (echivalent cu relația Note)
SELECT idst, idcurs, data, nota FROM Note;

-- 2.10b  Studenții care au susținut cel puțin un examen
SELECT s.idst, s.nume_prenume, s.grupa, s.forma
FROM Student s
WHERE s.idst IN (SELECT DISTINCT idst FROM Note);



-- #############################################################################
-- EXERCIȚIUL 3: PRODUSE ȘI CALCULATOARE (Product, PC, Laptop, Printer)
-- #############################################################################

-- 3.1  Modelul și prețul PC-urilor cu viteza >= 3.0 GHz
SELECT model, price
FROM PC
WHERE speed >= 3.0;


-- 3.2  Modelul și prețul laptopurilor cu ecran >= 15" SAU SSD >= 1000 GB și preț < 1000
SELECT model, price
FROM Laptop
WHERE (screen >= 15.0 OR ssd >= 1000)
  AND price < 1000;


-- 3.3  Producătorii imprimantelor laser color
--      Joncțiunea se face pe 'model' (Product.type ≠ Printer.type ca domeniu)
SELECT DISTINCT pr.maker
FROM Product pr
JOIN Printer p ON pr.model = p.model
WHERE p.type  = 'laser'
  AND p.color = 'true';


-- 3.4  Modelul și prețul tuturor produselor producătorului 'A'
SELECT p.model, pc.price
FROM Product p JOIN PC      pc ON p.model = pc.model WHERE p.maker = 'A'
UNION
SELECT p.model, l.price
FROM Product p JOIN Laptop  l  ON p.model = l.model  WHERE p.maker = 'A'
UNION
SELECT p.model, pr.price
FROM Product p JOIN Printer pr ON p.model = pr.model WHERE p.maker = 'A';


-- 3.5  Producătorii care fac laptopuri, dar nu fac PC-uri
SELECT DISTINCT maker
FROM Product
WHERE type = 'laptop'
  AND maker NOT IN (SELECT maker FROM Product WHERE type = 'pc');


-- 3.6  Vitezele care apar atât la PC-uri, cât și la laptopuri
--      (echivalent INTERSECT → IN)
SELECT DISTINCT speed
FROM PC
WHERE speed IN (SELECT speed FROM Laptop);


-- 3.7  Perechile de modele PC cu aceeași viteză (fiecare pereche o singură dată)
SELECT a.model AS model_1, b.model AS model_2
FROM PC a
JOIN PC b ON a.speed = b.speed AND a.model < b.model;


-- 3.8  Producătorii cu cel puțin 2 modele diferite de PC sau laptop
SELECT maker
FROM Product
WHERE type IN ('pc', 'laptop')
GROUP BY maker
HAVING COUNT(DISTINCT model) >= 2;


-- 3.9  Laptopurile mai ieftine decât cel puțin un PC al aceluiași producător
SELECT DISTINCT l.model AS laptop_model
FROM Laptop  l
JOIN Product p_l  ON l.model    = p_l.model
JOIN Product p_pc ON p_l.maker  = p_pc.maker
JOIN PC      pc   ON p_pc.model = pc.model
WHERE l.price < pc.price;


-- 3.10  Modelul celui mai scump PC (fără funcții de agregare)
SELECT model
FROM PC
WHERE model NOT IN (
    SELECT a.model
    FROM PC a
    JOIN PC b ON a.price < b.price
);


-- 3.11  Producătorii care fabrică toate tipurile de produse (diviziune relațională)
SELECT maker
FROM Product
GROUP BY maker
HAVING COUNT(DISTINCT type) = (SELECT COUNT(DISTINCT type) FROM Product);


-- 3.12  Combinații PC + Imprimantă color în bugetul de 700
SELECT pc.model AS model_pc, pr.model AS model_imprimanta
FROM PC pc
CROSS JOIN Printer pr
WHERE pr.color = 'true'
  AND (pc.price + pr.price) <= 700;


-- 3.13  Toți producătorii cu imprimantele lor (fără imprimantă → NULL)
SELECT m.maker, i.model AS model_imprimanta
FROM (SELECT DISTINCT maker FROM Product) AS m
LEFT JOIN (
    SELECT p.maker, pr.model
    FROM Product p
    JOIN Printer pr ON pr.model = p.model
) AS i ON i.maker = m.maker
ORDER BY m.maker, i.model;


-- 3.14  Numărul de PC-uri și prețul mediu pentru fiecare producător
SELECT p.maker,
       COUNT(pc.model) AS nr_modele_pc,
       AVG(pc.price)   AS pret_mediu
FROM Product p
JOIN PC pc ON p.model = pc.model
GROUP BY p.maker;
