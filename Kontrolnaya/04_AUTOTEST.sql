-- =====================================================================
--  04_AUTOTEST.sql — проверь себя (как на контрольной)
--  1) Перезапусти 01_setup.sql (чистые данные)
--  2) Реши задачи САМ в пустых местах, НЕ листая вниз
--  3) Сверь число строк (→ N) и потом решения в самом низу файла
-- =====================================================================
USE Kontrolnaya;

-- ===== Часть A. Работа с таблицами =====

-- A1. Создайте таблицу Sala (аудитория): idsala — первичный ключ с автоувеличением,
--     cod — строка до 10 символов, обязательная и уникальная,
--     capacitate — целое, больше 0, по умолчанию 30, etaj — целое.
DROP TABLE IF EXISTS Sala;

CREATE TABLE Sala (
    idsala     INT AUTO_INCREMENT PRIMARY KEY,
    cod        VARCHAR(10) NOT NULL UNIQUE,
    capacitate INT DEFAULT 30,
    etaj       INT,
    CHECK (capacitate > 0)
);
-- A2. Добавьте 3 аудитории одним INSERT: ('A-101', 40, 1), ('B-205', 25, 2), ('C-310', capacitate по умолчанию, 3)

INSERT INTO sala (cod, capacitate, etaj) VALUE ('A-101', 40, 1), ('B-205', 25, 2), ('C-310', DEFAULT, 3);

SELECT * FROM Sala;

-- A3. Добавьте в таблицу Curs колонку idsala и внешний ключ на Sala(idsala).

ALTER TABLE Curs ADD column idsala INT;

ALTER TABLE Curs
    ADD CONSTRAINT fk_curs_sala
    FOREIGN KEY (idsala) REFERENCES Sala(idsala);

ALTER TABLE Curs
    ADD COLUMN idsala INT,
    ADD CONSTRAINT fk_curs_sala FOREIGN KEY (idsala) REFERENCES Sala(idsala);


-- A4. Назначьте курсам 1-го семестра аудиторию 'A-101' (через подзапрос по cod).

UPDATE Curs
SET idsala = (select idsala FROM sala WHERE cod = 'A-101')
WHERE semestru = 1;

-- до: какие курсы изменятся (хорошая привычка перед UPDATE)
SELECT idcurs, denumire, semestru, idsala FROM Curs WHERE semestru = 1;

-- после UPDATE
SELECT c.denumire, c.semestru, s.cod AS sala
FROM Curs c
         LEFT JOIN Sala s ON c.idsala = s.idsala;


-- A5. Увеличьте вместимость всех аудиторий на 2-м и 3-м этажах на 5.

UPDATE Sala
SET capacitate = capacitate + 5
WHERE etaj = 2 OR etaj = 3;

-- A6. Удалите аудиторию 'C-310'. Удалите колонку etaj.

DELETE FROM Sala WHERE cod = 'C-310';

ALTER TABLE Sala DROP COLUMN etaj;


-- =====================================================================
--  Часть A (продолжение). Задачи идут ПО ПОРЯДКУ — каждая опирается на предыдущие.
--  Состояние после A6: есть Sala(idsala, cod, capacitate) с аудиториями A-101 и B-205,
--  у Curs есть колонка idsala с FK на Sala.
--  Сломалось? Перезапусти 01_setup.sql и выполни решения A1–A6 из низа файла.
-- =====================================================================

-- ----- A-II. Создание таблиц -----

-- A7. Создайте таблицу Echipament (оборудование):
--     idech — PK с автоувеличением;
--     denumire — строка до 50, обязательная;
--     tip — только одно из значений 'proiector', 'calculator', 'tabla' (ENUM), обязательное;
--     pret — дробное с 2 знаками после запятой (до 999999.99), не меньше 0;
--     data_achizitiei — дата, по умолчанию сегодняшняя;
--     idsala — внешний ключ на Sala; при удалении аудитории её оборудование удаляется автоматически.

CREATE TABLE Echipament (
    idech INT AUTO_INCREMENT PRIMARY KEY ,
    denumire VARCHAR(50) NOT NULL,
    tip ENUM('proiector', 'calculator', 'tabla') NOT NULL,
    pret DECIMAL(8, 2) CHECK ( pret >= 0 ),
    data_achizitiei DATE DEFAULT (CURRENT_DATE),
    idsala INT,
    CONSTRAINT fk_echip_sala FOREIGN KEY (idsala) REFERENCES Sala(idsala) ON DELETE CASCADE
);

-- A8. Создайте таблицу Orar (расписание):
--     idcurs, idsala — целые, обязательные;
--     zi — день недели: 'Luni','Marti','Miercuri','Joi','Vineri';
--     ora — время начала пары (тип TIME);
--     Одна аудитория не может быть занята дважды в один день в одно время →
--     составной первичный ключ (idsala, zi, ora).
--     FK idcurs → Curs (при удалении курса удаляется и его расписание),
--     FK idsala → Sala (удалять аудиторию с расписанием ЗАПРЕЩЕНО).

create table orar(
    idcurs  int not null,
    idsala int not null,
    zi enum('Luni','Marti','Miercuri','Joi','Vineri'),
    ora time,
    PRIMARY KEY (idsala, zi, ora),
    foreign key (idcurs) references Curs(idcurs) on delete cascade,
    foreign key (idsala) references Sala(idsala)
);


-- A9. Создайте таблицу Bursa (стипендия):
--     idbursa — PK с автоувеличением;
--     idst — FK на Student, при удалении студента удаляются его стипендии;
--     suma — дробное (7,2), обязательное, от 500 до 5000;
--     tip — строка до 20, по умолчанию 'merit';
--     luna — дата (месяц выплаты);
--     Студент не может получить 2 стипендии за один месяц → UNIQUE на пару (idst, luna).


CREATE TABLE Bursa (
    idbursa INT AUTO_INCREMENT PRIMARY KEY,
    idst INT,
    FOREIGN KEY (idst) REFERENCES Student(idst) ON DELETE CASCADE,
    suma DECIMAL(7,2) NOT NULL CHECK ( suma BETWEEN 500 and 5000),
    tip VARCHAR(20) DEFAULT ('merit'),
    luna DATE,
    UNIQUE (idst, luna)
);

-- ----- A-III. INSERT -----

-- A10. Добавьте оборудование одним INSERT; idsala берите ПОДЗАПРОСОМ по коду аудитории:
--      'Proiector Epson',   proiector,  8500.00,  '2024-09-01', аудитория A-101
--      'Calculator Dell',   calculator, 12000.00, '2025-01-15', аудитория A-101
--      'Tabla interactiva', tabla,      15000.00, дата по умолчанию, аудитория B-205
--      'Calculator HP',     calculator, 9000.00,  '2023-03-10', аудитория B-205

INSERT INTO Echipament (denumire, tip, pret, data_achizitiei, idsala) value
('Proiector Epson',   'proiector',  8500.00,  '2024-09-01',
 (SELECT idsala FROM Sala WHERE cod = 'A-101')),
('Calculator Dell',   'calculator', 12000.00, '2025-01-15',
 (SELECT idsala FROM Sala WHERE cod = 'A-101'));

SELECT * FROM Echipament;

-- A11. Добавьте в расписание (Orar) 4 пары:
--      курс 101 — A-101, Luni, 08:00
--      курс 102 — A-101, Luni, 09:45
--      курс 106 — B-205, Marti, 08:00
--      курс 104 — B-205, Miercuri, 11:30
--      Затем попробуйте поставить курс 103 в A-101 на Luni 08:00.
--      Какая ошибка? Почему? (ответ — комментарием)


-- A12. INSERT ... SELECT: всем студентам на бюджете со средней оценкой >= 8
--      назначьте стипендию 1500 за месяц '2025-02-01' (tip — по умолчанию).       → 3 строки
INSERT INTO Bursa (idst, suma, luna)
SELECT s.idst, 1500, '2025-02-01'
FROM Student s
JOIN Nota n ON s.idst = n.idst
WHERE s.forma = 'buget'
GROUP BY s.idst
HAVING AVG(n.nota) >= 8;


-- A13. Назначьте социальную стипендию (tip 'social') 800 студентке Botnaru Irina за '2025-02-01'.
--      Её idst найдите по фамилии, не пишите число вручную.


-- A14. Попробуйте назначить Botnaru ещё одну стипендию за тот же месяц. Какая ошибка и почему?


-- ----- A-IV. ALTER TABLE -----

-- A15. В Echipament добавьте колонку nr_inventar (строка до 15, уникальная) сразу ПОСЛЕ denumire.

ALTER TABLE Echipament ADD COLUMN nr_inventar VARCHAR(15) UNIQUE AFTER denumire;

-- A16. Измените тип pret на DECIMAL(10,2) и сделайте его обязательным (NOT NULL).

ALTER TABLE Echipament MODIFY COLUMN pret DECIMAL(10, 2) NOT NULL;

-- A17. Переименуйте колонку data_achizitiei в data_cumpararii.

ALTER TABLE Echipament RENAME COLUMN data_achizitiei TO data_cumpararii;

-- A18. В Student добавьте колонку bursier (логическая, по умолчанию FALSE).

ALTER TABLE Student ADD COLUMN bursier BOOL default false;

-- A19. В Profesor добавьте ограничение с именем chk_sal_max: зарплата не больше 50000.
--      Проверьте его неудачным UPDATE, затем удалите это ограничение.

ALTER TABLE Profesor ADD CONSTRAINT chk_sal_max CHECK (salariu <= 50000);

-- A20. Измените значение по умолчанию колонки tip в Bursa на 'social'.

ALTER TABLE Bursa ALTER COLUMN tip set default 'social';

-- A21. Переименуйте таблицу Echipament в Inventar.

RENAME TABLE Echipament TO Inventar;

-- ----- A-V. UPDATE -----

-- A22. Отметьте bursier = TRUE у всех студентов, у которых есть хотя бы одна стипендия.   → 4 строки

UPDATE Student
SET bursier = TRUE
WHERE idst IN (SELECT idst FROM Student);

-- A23. Увеличьте на 20% стипендии студентам, у которых есть хотя бы одна оценка 10.     → 3 строки

UPDATE Bursa
SET suma = suma * 1.2
WHERE idst IN (SELECT idst FROM Nota WHERE nota = 10);

-- A24. Переоценка оборудования одним UPDATE (CASE):
--      проекторы дешевеют на 10%, компьютеры на 20%, остальное — без изменений.

UPDATE Inventar
SET pret = CASE
    WHEN tip = 'proiector' THEN pret = pret * 0.9
    WHEN tip = 'calculator' THEN pret = pret * 0.8
    ELSE pret
END

-- A25. UPDATE с JOIN: курсам, которые ведут преподаватели кафедры Informatica,
--      добавьте 1 кредит.                                                          → 4 строки

UPDATE Curs c
JOIN Profesor p ON c.idprof = p.idprof
SET c.credite = c.credite + 1
WHERE p.catedra = 'Informatica';


-- A26. Студента Rotaru Mihai переведите в группу 'IS-231' на бюджет — одной командой.

UPDATE Student
SET grupa = 'IS-231', forma = 'Buget'
WHERE nume = 'Rotaru' and prenume = 'Mihai';

-- A27. Заполните nr_inventar у всего оборудования как 'INV-' + idech  (например 'INV-1').

UPDATE Inventar
SET nr_inventar = CONCAT('INV-', idech);

-- ----- A-VI. DELETE -----

-- A28. Удалите оборудование, купленное до 2024 года.                               → 1 строка

DELETE FROM Inventar
WHERE data_achizitiei < '2024-01-01';


-- A29. Удалите все неудовлетворительные оценки (меньше 5).                           → 2 строки


-- A30. Попробуйте удалить аудиторию B-205.
--      а) Почему ошибка?
--      б) Сделайте так, чтобы удаление прошло.
--      в) Что стало с оборудованием этой аудитории? Почему?


-- A31. Удалите студентку Botnaru Irina. Что стало с её стипендией? Почему?


-- ----- A-VII. Разное -----

-- A32. Создайте представление (VIEW) v_bursieri: фамилия, имя, группа, сумма и тип стипендии.
--      Выведите из него стипендии больше 1000.                                     → 3 строки


-- A33. Создайте таблицу Grupa_IS как КОПИЮ студентов группы IS-231 (CREATE TABLE ... AS SELECT).
--      У копии нет первичного ключа — добавьте его на idst.                       → 3 строки


-- A34. Создайте индекс idx_nota на колонку nota таблицы Nota. Посмотрите индексы таблицы.


-- A35. Очистите таблицу Orar целиком самым быстрым способом (одной командой, без WHERE).
--      Чем эта команда отличается от DELETE FROM Orar и от DROP TABLE Orar? (комментарием)


-- A36. В транзакции удалите ВСЕ оценки, посмотрите количество, затем ОТМЕНИТЕ удаление.


-- A37. Найдите и исправьте ошибку в каждой команде (сначала подумай, потом запусти):
--   а) CREATE TABLE Test (id INT PRIMARY KEY, nume VARCHAR(20) NOT NULL, id INT);
--   б) INSERT INTO Sala (cod, capacitate) VALUES ('D-1', 20, 3);
--   в) UPDATE Sala capacitate = 50 WHERE cod = 'A-101';
--   г) ALTER TABLE Sala DELETE COLUMN capacitate;
--   д) DELETE * FROM Sala WHERE cod = 'A-101';
--   е) DROP TABLE Sala;          -- почему не удаляется?
--   ж) INSERT INTO Student (nume, prenume, grupa, email) VALUES ('Nou', 'Test', 'TI-231', 'ana.rusu@mail.md');
--   з) ALTER TABLE Bursa MODIFY suma DECIMAL(7,2) CHECK (suma > 10000);














-- ===== Часть B. Запросы =====
-- (Перед частью B можно снова запустить 01_setup.sql)

-- B1. Преподаватели кафедры Informatica с зарплатой > 10000, по убыванию зарплаты  → 2 строки


-- B2. Студенты, у которых нет email или нет города                                 → 3 строки


-- B3. Количество студентов из каждого города (без NULL), по убыванию количества    → 5 строк


-- B4. Курсы с 5 или более кредитами, название которых содержит 'Programare'       → 2 строки


-- B5. Для каждого курса: название и максимальная оценка (только курсы с оценками) → 5 строк


-- B6. Фамилии студентов и количество их оценок 10 (только у кого >= 1 десятки)  → 3 строки


-- B7. Студенты, которые получили хотя бы одну оценку ниже 5                       → 2 строки


-- B8. Студенты, которые не сдавали курс 'Matematica discreta' (idcurs 101)        → 4 строки


-- B9. Преподаватели, не ведущие ни одного курса                                   → 2 строки


-- B10. Курсы, средняя оценка по которым выше общей средней оценки                 → 3 строки


-- B11. Для каждой группы — количество студентов на контракте (включая 0!)        → 3 строки


-- B12. Список: фамилия студента, название курса, фамилия преподавателя, оценка —
--      только оценки >= 9, по убыванию оценки (курс без преподавателя тоже показать!) → 7 строк


-- B13. Самый молодой студент (фамилия, имя, дата рождения)                        → 1 строка


-- B14. Группы, в которых средняя оценка выше 7.5                                  → 1 строка


-- B15. Средняя оценка каждого студента по ПОСЛЕДНЕЙ попытке (без старых пересдач);
--      фамилия + средняя, по убыванию                                              → 8 строк




































-- =====================================================================
--  ↓↓↓ РЕШЕНИЯ ↓↓↓  (не подглядывай раньше времени)
-- =====================================================================

-- A1
DROP TABLE IF EXISTS Sala;
CREATE TABLE Sala (
    idsala     INT AUTO_INCREMENT PRIMARY KEY,
    cod        VARCHAR(10) NOT NULL UNIQUE,
    capacitate INT DEFAULT 30 CHECK (capacitate > 0),
    etaj       INT
);

-- A2
INSERT INTO Sala (cod, capacitate, etaj) VALUES
('A-101', 40, 1),
('B-205', 25, 2),
('C-310', DEFAULT, 3);

-- A3
ALTER TABLE Curs ADD COLUMN idsala INT;
ALTER TABLE Curs ADD CONSTRAINT fk_curs_sala FOREIGN KEY (idsala) REFERENCES Sala(idsala);

-- A4
UPDATE Curs
SET idsala = (SELECT idsala FROM Sala WHERE cod = 'A-101')
WHERE semestru = 1;

-- A5
UPDATE Sala SET capacitate = capacitate + 5 WHERE etaj IN (2, 3);

-- A6
DELETE FROM Sala WHERE cod = 'C-310';
ALTER TABLE Sala DROP COLUMN etaj;

SELECT * FROM Sala;
SELECT * FROM Curs;

-- A7
CREATE TABLE Echipament (
    idech           INT AUTO_INCREMENT PRIMARY KEY,
    denumire        VARCHAR(50) NOT NULL,
    tip             ENUM('proiector', 'calculator', 'tabla') NOT NULL,
    pret            DECIMAL(8,2) CHECK (pret >= 0),
    data_achizitiei DATE DEFAULT (CURRENT_DATE),        -- выражение в DEFAULT — в скобках
    idsala          INT,
    CONSTRAINT fk_ech_sala FOREIGN KEY (idsala) REFERENCES Sala(idsala) ON DELETE CASCADE
);

-- A8
CREATE TABLE Orar (
    idcurs INT NOT NULL,
    idsala INT NOT NULL,
    zi     ENUM('Luni', 'Marti', 'Miercuri', 'Joi', 'Vineri'),
    ora    TIME,
    PRIMARY KEY (idsala, zi, ora),
    CONSTRAINT fk_orar_curs FOREIGN KEY (idcurs) REFERENCES Curs(idcurs) ON DELETE CASCADE,
    CONSTRAINT fk_orar_sala FOREIGN KEY (idsala) REFERENCES Sala(idsala) ON DELETE RESTRICT
);
-- RESTRICT можно не писать — это поведение по умолчанию.
-- Колонки PRIMARY KEY автоматически становятся NOT NULL.

-- A9
CREATE TABLE Bursa (
    idbursa INT AUTO_INCREMENT PRIMARY KEY,
    idst    INT,
    suma    DECIMAL(7,2) NOT NULL CHECK (suma BETWEEN 500 AND 5000),
    tip     VARCHAR(20) DEFAULT 'merit',
    luna    DATE,
    CONSTRAINT uq_bursa_luna UNIQUE (idst, luna),
    CONSTRAINT fk_bursa_st FOREIGN KEY (idst) REFERENCES Student(idst) ON DELETE CASCADE
);

-- A10
INSERT INTO Echipament (denumire, tip, pret, data_achizitiei, idsala) VALUES
('Proiector Epson',   'proiector',  8500.00,  '2024-09-01', (SELECT idsala FROM Sala WHERE cod = 'A-101')),
('Calculator Dell',   'calculator', 12000.00, '2025-01-15', (SELECT idsala FROM Sala WHERE cod = 'A-101')),
('Tabla interactiva', 'tabla',      15000.00, DEFAULT,      (SELECT idsala FROM Sala WHERE cod = 'B-205')),
('Calculator HP',     'calculator', 9000.00,  '2023-03-10', (SELECT idsala FROM Sala WHERE cod = 'B-205'));
SELECT * FROM Echipament;

-- A11
INSERT INTO Orar (idcurs, idsala, zi, ora) VALUES
(101, (SELECT idsala FROM Sala WHERE cod = 'A-101'), 'Luni',     '08:00'),
(102, (SELECT idsala FROM Sala WHERE cod = 'A-101'), 'Luni',     '09:45'),
(106, (SELECT idsala FROM Sala WHERE cod = 'B-205'), 'Marti',    '08:00'),
(104, (SELECT idsala FROM Sala WHERE cod = 'B-205'), 'Miercuri', '11:30');

SELECT * FROM Orar;
-- INSERT INTO Orar VALUES (103, (SELECT idsala FROM Sala WHERE cod = 'A-101'), 'Luni', '08:00');
-- → ERROR 1062: Duplicate entry '...-Luni-08:00:00' for key 'orar.PRIMARY'
--   Пара (A-101, Luni, 08:00) уже занята курсом 101, а (idsala, zi, ora) — первичный ключ,
--   повторяться не может. Именно это ограничение и защищает от "двух пар в одной аудитории".

-- A12
INSERT INTO Bursa (idst, suma, luna)
SELECT s.idst, 1500, '2025-02-01'
FROM Student s
JOIN Nota n ON s.idst = n.idst
WHERE s.forma = 'buget'
GROUP BY s.idst
HAVING AVG(n.nota) >= 8;
-- → 3 строки: Rusu Ana (8.5), Lungu Maria (9), Ceban Ana (9)

-- A13
INSERT INTO Bursa (idst, suma, tip, luna)
SELECT idst, 800, 'social', '2025-02-01'
FROM Student
WHERE nume = 'Botnaru' AND prenume = 'Irina';
-- вариант через VALUES:
-- INSERT INTO Bursa (idst, suma, tip, luna)
-- VALUES ((SELECT idst FROM Student WHERE nume = 'Botnaru'), 800, 'social', '2025-02-01');
SELECT * FROM Bursa;

-- A14
-- INSERT INTO Bursa (idst, suma, luna)
-- VALUES ((SELECT idst FROM Student WHERE nume = 'Botnaru'), 1000, '2025-02-01');
-- → ERROR 1062: Duplicate entry '7-2025-02-01' for key 'bursa.uq_bursa_luna'
--   Сработало ограничение UNIQUE (idst, luna): за этот месяц у студента 7 стипендия уже есть.

-- A15
ALTER TABLE Echipament ADD COLUMN nr_inventar VARCHAR(15) UNIQUE AFTER denumire;

-- A16
ALTER TABLE Echipament MODIFY COLUMN pret DECIMAL(10,2) NOT NULL;
-- Сработает только если в pret нет NULL (иначе ошибка 1138).

-- A17
ALTER TABLE Echipament RENAME COLUMN data_achizitiei TO data_cumpararii;
-- или: ALTER TABLE Echipament CHANGE COLUMN data_achizitiei data_cumpararii DATE DEFAULT (CURRENT_DATE);
--      (в CHANGE нужно заново указать тип и всё остальное)
DESCRIBE Echipament;

-- A18
ALTER TABLE Student ADD COLUMN bursier BOOLEAN DEFAULT FALSE;

-- A19
ALTER TABLE Profesor ADD CONSTRAINT chk_sal_max CHECK (salariu <= 50000);
-- UPDATE Profesor SET salariu = 60000 WHERE idprof = 1;
-- → ERROR 3819: Check constraint 'chk_sal_max' is violated.
ALTER TABLE Profesor DROP CHECK chk_sal_max;
-- (DROP CONSTRAINT chk_sal_max — тоже работает)

-- A20
ALTER TABLE Bursa ALTER COLUMN tip SET DEFAULT 'social';

-- A21
RENAME TABLE Echipament TO Inventar;
-- или: ALTER TABLE Echipament RENAME TO Inventar;

-- A22
UPDATE Student
SET bursier = TRUE
WHERE idst IN (SELECT idst FROM Bursa);
-- → 4 rows affected (Rusu, Lungu, Botnaru, Ceban)

-- A23
UPDATE Bursa
SET suma = suma * 1.2
WHERE idst IN (SELECT idst FROM Nota WHERE nota = 10);
-- → 3 rows affected: 1500 → 1800 у Rusu, Lungu, Ceban

-- A24
UPDATE Inventar
SET pret = CASE tip
               WHEN 'proiector'  THEN pret * 0.9
               WHEN 'calculator' THEN pret * 0.8
               ELSE pret
           END;
SELECT * FROM Inventar;   -- 8500→7650, 12000→9600, 15000 без изменений, 9000→7200

-- A25
UPDATE Curs c
JOIN Profesor p ON c.idprof = p.idprof
SET c.credite = c.credite + 1
WHERE p.catedra = 'Informatica';
-- → 4 rows affected (курсы 102, 103, 104, 105)
-- То же через подзапрос:
-- UPDATE Curs SET credite = credite + 1
-- WHERE idprof IN (SELECT idprof FROM Profesor WHERE catedra = 'Informatica');

-- A26
UPDATE Student
SET grupa = 'IS-231', forma = 'buget'
WHERE nume = 'Rotaru' AND prenume = 'Mihai';

-- A27
UPDATE Inventar SET nr_inventar = CONCAT('INV-', idech);
SELECT * FROM Inventar;

-- A28
DELETE FROM Inventar WHERE data_cumpararii < '2024-01-01';
-- или: WHERE YEAR(data_cumpararii) < 2024        → удалится Calculator HP

-- A29
DELETE FROM Nota WHERE nota < 5;
-- → 2 rows affected

-- A30
-- а) DELETE FROM Sala WHERE cod = 'B-205';
--    → ERROR 1451: Cannot delete or update a parent row ... fk_orar_sala
--    В Orar есть пары в B-205, а FK fk_orar_sala запрещает (RESTRICT) удалять аудиторию с расписанием.
-- б) сначала удаляем то, что мешает (дочерние строки), потом саму аудиторию:
DELETE FROM Orar WHERE idsala = (SELECT idsala FROM Sala WHERE cod = 'B-205');
DELETE FROM Sala WHERE cod = 'B-205';
-- в) Оборудование B-205 (Tabla interactiva) исчезло из Inventar само:
--    у fk_ech_sala стоит ON DELETE CASCADE.
SELECT * FROM Inventar;   -- остались только вещи из A-101

-- A31
DELETE FROM Student WHERE nume = 'Botnaru' AND prenume = 'Irina';
SELECT * FROM Bursa;      -- её стипендии больше нет: fk_bursa_st ... ON DELETE CASCADE

-- A32
CREATE OR REPLACE VIEW v_bursieri AS
SELECT s.nume, s.prenume, s.grupa, b.suma, b.tip
FROM Student s
JOIN Bursa b ON s.idst = b.idst;

SELECT * FROM v_bursieri WHERE suma > 1000;
-- → 3 строки

-- A33
CREATE TABLE Grupa_IS AS
SELECT * FROM Student WHERE grupa = 'IS-231';
ALTER TABLE Grupa_IS ADD PRIMARY KEY (idst);
SELECT * FROM Grupa_IS;   -- → 3 строки: Popa, Ceban, Rotaru (Rotaru перевели в A26, Botnaru удалили в A31)

-- A34
CREATE INDEX idx_nota ON Nota(nota);
SHOW INDEX FROM Nota;

-- A35
TRUNCATE TABLE Orar;
-- DELETE FROM Orar   — удаляет строки по одной, можно с WHERE, AUTO_INCREMENT не сбрасывается;
-- TRUNCATE TABLE     — мгновенно удаляет ВСЕ строки, WHERE нельзя, AUTO_INCREMENT сбрасывается;
-- DROP TABLE Orar    — удаляет саму таблицу (структуру + данные), её больше нет.

-- A36
START TRANSACTION;
DELETE FROM Nota;
SELECT COUNT(*) FROM Nota;   -- 0
ROLLBACK;
SELECT COUNT(*) FROM Nota;   -- 19 (21 минус 2 удалённые в A29) — всё вернулось

-- A37
-- а) Две колонки с именем id → ERROR 1060 Duplicate column name.
--    CREATE TABLE Test (id INT PRIMARY KEY, nume VARCHAR(20) NOT NULL, id2 INT);
-- б) 2 колонки, а значений 3 → ERROR 1136 Column count doesn't match value count.
--    INSERT INTO Sala (cod, capacitate) VALUES ('D-1', 20);
-- в) Нет слова SET → ERROR 1064 (синтаксис).
--    UPDATE Sala SET capacitate = 50 WHERE cod = 'A-101';
-- г) Колонку удаляют через DROP, не DELETE → ERROR 1064.
--    ALTER TABLE Sala DROP COLUMN capacitate;
-- д) В DELETE не пишут * → ERROR 1064.
--    DELETE FROM Sala WHERE cod = 'A-101';
-- е) На Sala ссылаются внешние ключи (Curs.idsala, Inventar.idsala) →
--    ERROR 3730 Cannot drop table 'Sala' referenced by a foreign key constraint.
--    Сначала удалить FK (или дочерние таблицы), потом Sala.
-- ж) email 'ana.rusu@mail.md' уже есть, а email — UNIQUE → ERROR 1062 Duplicate entry.
--    Нужен другой email (или NULL).
-- з) В Bursa уже есть суммы 1800 — они не проходят новое условие → ERROR 3819 Check constraint violated.
--    Новое ограничение нельзя добавить, пока старые данные ему не соответствуют.

-- ⚠ Перед частью B перезапусти 01_setup.sql — он вернёт все таблицы в исходное состояние.

-- B1
SELECT nume, salariu FROM Profesor
WHERE catedra = 'Informatica' AND salariu > 10000
ORDER BY salariu DESC;

-- B2
SELECT nume, prenume, email, oras FROM Student
WHERE email IS NULL OR oras IS NULL;

-- B3
SELECT oras, COUNT(*) AS nr FROM Student
WHERE oras IS NOT NULL
GROUP BY oras
ORDER BY nr DESC;

-- B4
SELECT denumire, credite FROM Curs
WHERE credite >= 5 AND denumire LIKE '%Programare%';

-- B5
SELECT c.denumire, MAX(n.nota) AS nota_max
FROM Curs c JOIN Nota n ON c.idcurs = n.idcurs
GROUP BY c.idcurs, c.denumire;

-- B6
SELECT s.nume, COUNT(*) AS nr_de_10
FROM Student s JOIN Nota n ON s.idst = n.idst
WHERE n.nota = 10
GROUP BY s.idst, s.nume;

-- B7
SELECT DISTINCT s.nume, s.prenume
FROM Student s JOIN Nota n ON s.idst = n.idst
WHERE n.nota < 5;

-- B8
SELECT nume, prenume FROM Student
WHERE idst NOT IN (SELECT idst FROM Nota WHERE idcurs = 101);

-- B9
SELECT p.nume FROM Profesor p
LEFT JOIN Curs c ON p.idprof = c.idprof
WHERE c.idcurs IS NULL;

-- B10
SELECT c.denumire, ROUND(AVG(n.nota), 2) AS media
FROM Curs c JOIN Nota n ON c.idcurs = n.idcurs
GROUP BY c.idcurs, c.denumire
HAVING AVG(n.nota) > (SELECT AVG(nota) FROM Nota);

-- B11
SELECT grupa, SUM(forma = 'contract') AS nr_contract
FROM Student
GROUP BY grupa;

-- B12
SELECT s.nume AS student, c.denumire, p.nume AS profesor, n.nota
FROM Nota n
JOIN Student  s ON s.idst   = n.idst
JOIN Curs     c ON c.idcurs = n.idcurs
LEFT JOIN Profesor p ON p.idprof = c.idprof   -- LEFT: у курса 106 нет преподавателя
WHERE n.nota >= 9
ORDER BY n.nota DESC;
-- → 7 строк с LEFT JOIN (оценка 9 по Fizica видна, profesor = NULL); с обычным JOIN было бы 6 — это ловушка.

-- B13
SELECT nume, prenume, data_nasterii FROM Student
WHERE data_nasterii = (SELECT MAX(data_nasterii) FROM Student);

-- B14
SELECT s.grupa, ROUND(AVG(n.nota), 2) AS media
FROM Student s JOIN Nota n ON s.idst = n.idst
GROUP BY s.grupa
HAVING AVG(n.nota) > 7.5;

-- B15
SELECT s.nume, ROUND(AVG(n.nota), 2) AS media
FROM Student s
JOIN Nota n ON s.idst = n.idst
WHERE n.data_examen = (SELECT MAX(n2.data_examen) FROM Nota n2
                       WHERE n2.idst = n.idst AND n2.idcurs = n.idcurs)
GROUP BY s.idst, s.nume
ORDER BY media DESC;
