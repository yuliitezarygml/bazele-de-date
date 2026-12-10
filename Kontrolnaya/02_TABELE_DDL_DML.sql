-- =====================================================================
--  02_TABELE_DDL_DML.sql — работа с таблицами
--  CREATE / ALTER / DROP / TRUNCATE  (DDL — структура)
--  INSERT / UPDATE / DELETE          (DML — данные)
--  Выполняй ПО ОДНОМУ запросу сверху вниз (курсор в запрос → ⌘↩).
--  Всё делается в отдельной базе Kontrolnaya, Lab3 не трогается.
--  Сломал что-то? Перезапусти 01_setup.sql — всё восстановится.
-- =====================================================================
USE Kontrolnaya;

-- #####################################################################
-- 1. CREATE TABLE — все виды ограничений (constraints)
-- #####################################################################
DROP TABLE IF EXISTS Inscriere;
DROP TABLE IF EXISTS Facultate;

CREATE TABLE Facultate (
    idfac     INT AUTO_INCREMENT PRIMARY KEY,      -- первичный ключ, сам увеличивается
    denumire  VARCHAR(100) NOT NULL UNIQUE,        -- обязательное и уникальное
    decan     VARCHAR(50),                         -- может быть NULL
    buget     DECIMAL(12,2) DEFAULT 0,             -- значение по умолчанию
    fondata   YEAR,
    CHECK (buget >= 0)                             -- проверка условия
);

CREATE TABLE Inscriere (                          -- запись студента на факультет
    idst       INT NOT NULL,
    idfac      INT NOT NULL,
    data_insc  DATE DEFAULT (CURRENT_DATE),       -- в MySQL 8 выражение в DEFAULT — в скобках
    an_studii  TINYINT CHECK (an_studii BETWEEN 1 AND 4),
    PRIMARY KEY (idst, idfac),                     -- составной первичный ключ
    CONSTRAINT fk_insc_st  FOREIGN KEY (idst)  REFERENCES Student(idst)
        ON DELETE CASCADE ON UPDATE CASCADE,       -- удалил студента → удалятся его записи
    CONSTRAINT fk_insc_fac FOREIGN KEY (idfac) REFERENCES Facultate(idfac)
        ON DELETE RESTRICT                         -- нельзя удалить факультет, пока есть записи
);

-- Посмотреть структуру таблицы
DESCRIBE Facultate;              -- = DESC Facultate; = SHOW COLUMNS FROM Facultate;
SHOW CREATE TABLE Inscriere;     -- полный SQL создания (с constraint-ами)
SHOW TABLES;


-- #####################################################################
-- 2. INSERT — добавление строк
-- #####################################################################

-- 2.1 С перечислением колонок (ЛУЧШИЙ вариант). idfac не указываем — AUTO_INCREMENT
INSERT INTO Facultate (denumire, decan, buget, fondata)
VALUES ('Calculatoare, Informatica si Microelectronica', 'Popescu Ion', 500000, 1964);

-- 2.2 Несколько строк одним запросом
INSERT INTO Facultate (denumire, decan, buget, fondata) VALUES
('Energetica', 'Rusu Elena', 300000, 1964),
('Constructii', NULL, 250000, 1970),
('Economie', 'Ceban Andrei', DEFAULT, 1995);      -- DEFAULT → возьмёт 0

-- 2.3 Без перечисления колонок — нужно указать ВСЕ значения по порядку
INSERT INTO Facultate VALUES (NULL, 'Textile', 'Lungu Maria', 100000, 1980); -- NULL в AUTO_INCREMENT → номер сам

-- 2.4 INSERT ... SELECT — вставить результат запроса
INSERT INTO Inscriere (idst, idfac, an_studii)
SELECT idst, 1, 2 FROM Student WHERE grupa LIKE 'TI%';

SELECT * FROM Facultate;
SELECT * FROM Inscriere;

-- 2.5 Ошибки, которые надо уметь объяснить (раскомментируй и запусти по одной):
-- INSERT INTO Facultate (denumire) VALUES ('Energetica');      -- Duplicate entry → нарушен UNIQUE
-- INSERT INTO Facultate (decan) VALUES ('X');                  -- Field 'denumire' doesn't have a default value → NOT NULL
-- INSERT INTO Facultate (denumire, buget) VALUES ('Y', -5);    -- Check constraint ... is violated → CHECK
-- INSERT INTO Inscriere (idst, idfac) VALUES (999, 1);         -- Cannot add or update a child row → FOREIGN KEY
-- INSERT INTO Inscriere (idst, idfac) VALUES (1, 1);           -- Duplicate entry '1-1' for key PRIMARY


-- #####################################################################
-- 3. UPDATE — изменение данных   (ВСЕГДА с WHERE! без WHERE меняет ВСЕ строки)
-- #####################################################################

-- Совет: сначала SELECT с тем же WHERE — увидишь, что будет изменено
SELECT * FROM Facultate WHERE denumire = 'Constructii';

UPDATE Facultate SET decan = 'Moraru Victor' WHERE denumire = 'Constructii';

-- Несколько колонок сразу + вычисление
UPDATE Facultate
SET buget = buget * 1.10, fondata = 1971
WHERE denumire = 'Constructii';

-- Увеличить на 10% зарплату преподавателям кафедры Informatica
UPDATE Profesor SET salariu = salariu * 1.1 WHERE catedra = 'Informatica';

-- UPDATE с условием через подзапрос: поднять все оценки студента 'Gutu' на 1 (но не выше 10)
UPDATE Nota
SET nota = LEAST(nota + 1, 10)
WHERE idst = (SELECT idst FROM Student WHERE nume = 'Gutu');

-- UPDATE с JOIN (MySQL-синтаксис): студентам из Balti поставить an_studii = 3 в Inscriere
UPDATE Student s
JOIN Inscriere i ON s.idst = i.idst
SET i.an_studii = 3
WHERE s.oras = 'Balti';

-- UPDATE с CASE
UPDATE Facultate
SET buget = CASE
                WHEN buget >= 300000 THEN buget - 10000
                ELSE buget + 10000
            END;

SELECT * FROM Facultate;


-- #####################################################################
-- 4. DELETE — удаление строк   (ВСЕГДА с WHERE!)
-- #####################################################################
DELETE FROM Facultate WHERE denumire = 'Textile';

-- Удалить по условию с подзапросом: записи студентов-контрактников
DELETE FROM Inscriere
WHERE idst IN (SELECT idst FROM Student WHERE forma = 'contract');

-- ON DELETE CASCADE в действии: удаляем студента 1 → его оценки в Nota удалятся сами
SELECT COUNT(*) FROM Nota WHERE idst = 1;   -- 4 оценки
DELETE FROM Student WHERE idst = 1;
SELECT COUNT(*) FROM Nota WHERE idst = 1;   -- 0 — удалились автоматически

-- ON DELETE RESTRICT: пока у факультета 1 есть записи, удалить его нельзя
-- DELETE FROM Facultate WHERE idfac = 1;   -- ERROR 1451: Cannot delete or update a parent row

-- ON DELETE SET NULL (таблица Curs из setup): удалим преподавателя 2 → у курса 101 idprof станет NULL
DELETE FROM Profesor WHERE idprof = 2;
SELECT * FROM Curs;


-- #####################################################################
-- 5. ALTER TABLE — изменение структуры
-- #####################################################################
ALTER TABLE Facultate ADD COLUMN telefon VARCHAR(20);                 -- добавить колонку
ALTER TABLE Facultate ADD COLUMN email VARCHAR(60) AFTER decan;       -- в нужное место
UPDATE Facultate SET telefon = '-' WHERE telefon IS NULL;               -- сначала заполнить NULL-ы,
ALTER TABLE Facultate MODIFY COLUMN telefon VARCHAR(30) NOT NULL DEFAULT '-';  -- иначе NOT NULL даст ошибку 1138
ALTER TABLE Facultate CHANGE COLUMN telefon tel VARCHAR(30);          -- переименовать + тип
ALTER TABLE Facultate RENAME COLUMN tel TO nr_telefon;                -- только переименовать (MySQL 8)
ALTER TABLE Facultate DROP COLUMN nr_telefon;                         -- удалить колонку

ALTER TABLE Facultate ADD CONSTRAINT uq_fac_email UNIQUE (email);     -- добавить UNIQUE
ALTER TABLE Facultate ADD CONSTRAINT chk_fondata CHECK (fondata > 1900);
ALTER TABLE Facultate DROP CHECK chk_fondata;                         -- удалить CHECK
ALTER TABLE Facultate DROP INDEX uq_fac_email;                        -- UNIQUE удаляется как INDEX

-- Внешний ключ: добавить / удалить
ALTER TABLE Inscriere DROP FOREIGN KEY fk_insc_fac;
ALTER TABLE Inscriere ADD CONSTRAINT fk_insc_fac
    FOREIGN KEY (idfac) REFERENCES Facultate(idfac) ON DELETE CASCADE;

ALTER TABLE Facultate ALTER COLUMN buget SET DEFAULT 1000;            -- сменить DEFAULT
ALTER TABLE Facultate RENAME TO Facultati;                            -- переименовать таблицу
RENAME TABLE Facultati TO Facultate;                                  -- то же, другой синтаксис

DESCRIBE Facultate;


-- #####################################################################
-- 6. Индексы и представления (VIEW)
-- #####################################################################
CREATE INDEX idx_student_grupa ON Student(grupa);       -- ускоряет WHERE grupa = ...
SHOW INDEX FROM Student;
DROP INDEX idx_student_grupa ON Student;

-- VIEW — сохранённый SELECT, используется как таблица
CREATE OR REPLACE VIEW v_medii AS
SELECT s.idst, s.nume, s.prenume, s.grupa, ROUND(AVG(n.nota), 2) AS media
FROM Student s JOIN Nota n ON s.idst = n.idst
GROUP BY s.idst, s.nume, s.prenume, s.grupa;

SELECT * FROM v_medii WHERE media >= 8 ORDER BY media DESC;
DROP VIEW v_medii;

-- Создать таблицу из результата запроса (копия)
CREATE TABLE Student_backup AS SELECT * FROM Student;
-- Копия только структуры (с ключами и индексами)
CREATE TABLE Student_gol LIKE Student;


-- #####################################################################
-- 7. TRUNCATE vs DELETE vs DROP
-- #####################################################################
-- DELETE FROM t;      удаляет строки (можно с WHERE), AUTO_INCREMENT НЕ сбрасывается
-- TRUNCATE TABLE t;   удаляет ВСЕ строки быстро, сбрасывает AUTO_INCREMENT, WHERE нельзя
-- DROP TABLE t;       удаляет таблицу целиком (структуру + данные)
TRUNCATE TABLE Student_backup;
DROP TABLE Student_backup;
DROP TABLE Student_gol;

-- Порядок удаления таблиц со связями: СНАЧАЛА дочерние (с FK), ПОТОМ родительские
DROP TABLE IF EXISTS Inscriere;   -- дочерняя
DROP TABLE IF EXISTS Facultate;   -- родительская


-- #####################################################################
-- 8. Транзакции (если спросят) — можно отменить изменения
-- #####################################################################
START TRANSACTION;
DELETE FROM Nota WHERE nota < 5;
SELECT COUNT(*) FROM Nota;       -- строки "пропали"
ROLLBACK;                        -- отмена! (COMMIT — подтвердить)
SELECT COUNT(*) FROM Nota;       -- всё вернулось
-- В DataGrip: если стоит режим Auto-commit (по умолчанию) — каждая команда сразу сохраняется.
--             START TRANSACTION … ROLLBACK работает и так.

-- ⚠ После этого файла данные изменены (удалён студент 1, преподаватель 2 и т.д.).
--   Перед решением 03_SELECT_zadachi.sql перезапусти 01_setup.sql!
