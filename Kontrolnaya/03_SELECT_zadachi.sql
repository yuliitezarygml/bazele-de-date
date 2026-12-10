-- =====================================================================
--  03_SELECT_zadachi.sql — задачи на запросы (SELECT) с решениями
--  База: Kontrolnaya (сначала запусти 01_setup.sql)
--  Как работать: ставь курсор в запрос → ⌘↩ → смотри результат внизу.
--  Лучше: сначала закрой решение, напиши сам, потом сравни.
--  "→ N строк" — сколько строк должно получиться.
-- =====================================================================
USE Kontrolnaya;

-- #####################################################################
-- БЛОК 1. Простой SELECT, WHERE, ORDER BY, LIMIT
-- #####################################################################

-- 1.1 Все студенты (все колонки)                               → 10 строк
SELECT * FROM Student;

-- 1.2 Только фамилия, имя и группа                            → 10 строк
SELECT nume, prenume, grupa FROM Student;

-- 1.3 Студенты группы TI-231                                  → 4 строки
SELECT * FROM Student WHERE grupa = 'TI-231';

-- 1.4 Студенты на контракте из Бельц (Balti)                  → 2 строки
SELECT nume, prenume FROM Student
WHERE forma = 'contract' AND oras = 'Balti';

-- 1.5 Студенты из Chisinau ИЛИ Cahul                          → 5 строк
SELECT nume, prenume, oras FROM Student
WHERE oras IN ('Chisinau', 'Cahul');
-- то же самое: WHERE oras = 'Chisinau' OR oras = 'Cahul'

-- 1.6 Оценки от 7 до 9 включительно                           → 12 строк
SELECT * FROM Nota WHERE nota BETWEEN 7 AND 9;

-- 1.7 Студенты, фамилия начинается на 'C'                     → 2 строки
SELECT nume, prenume FROM Student WHERE nume LIKE 'C%';

-- 1.8 Студенты, у которых в фамилии есть 'ru'                 → 5 строк
--     (Rusu тоже попадёт: в MySQL сравнение строк по умолчанию НЕ различает регистр)
SELECT nume FROM Student WHERE nume LIKE '%ru%';

-- 1.9 Имя ровно из 3 букв (_ = ровно один символ)             → 4 строки
SELECT prenume FROM Student WHERE prenume LIKE '___';

-- 1.10 Студенты БЕЗ email (NULL проверяем только через IS NULL!)  → 2 строки
SELECT nume, prenume FROM Student WHERE email IS NULL;
-- ОШИБКА: WHERE email = NULL  — всегда вернёт 0 строк!

-- 1.11 Студенты, у которых email указан                       → 8 строк
SELECT nume, email FROM Student WHERE email IS NOT NULL;

-- 1.12 Студенты по алфавиту (фамилия, потом имя)              → 10 строк
SELECT nume, prenume FROM Student ORDER BY nume ASC, prenume ASC;

-- 1.13 Преподаватели по убыванию зарплаты                     → 5 строк
SELECT nume, salariu FROM Profesor ORDER BY salariu DESC;

-- 1.14 Топ-3 самых высоких оценок (с данными)                 → 3 строки
SELECT * FROM Nota ORDER BY nota DESC LIMIT 3;

-- 1.15 Пропустить 2 строки, взять следующие 3 (пагинация)     → 3 строки
SELECT * FROM Student ORDER BY idst LIMIT 3 OFFSET 2;   -- = LIMIT 2, 3

-- 1.16 Список разных городов (без повторов)                   → 6 строк (включая NULL)
SELECT DISTINCT oras FROM Student;

-- 1.17 Вычисляемые колонки и псевдонимы (AS)                  → 5 строк
SELECT nume,
       salariu,
       salariu * 12          AS salariu_anual,
       salariu * 1.10        AS salariu_marit_10proc
FROM Profesor;

-- 1.18 Студенты, родившиеся в 2005 году                       → 5 строк
SELECT nume, prenume, data_nasterii FROM Student
WHERE YEAR(data_nasterii) = 2005;

-- 1.19 Возраст студентов (в годах на сегодня)                 → 10 строк
SELECT nume, prenume,
       TIMESTAMPDIFF(YEAR, data_nasterii, CURDATE()) AS varsta
FROM Student;

-- 1.20 Полное имя одной строкой + город, NULL → 'necunoscut'  → 10 строк
SELECT CONCAT(nume, ' ', prenume)       AS nume_complet,
       IFNULL(oras, 'necunoscut')        AS oras,   -- или COALESCE(oras,'necunoscut')
       UPPER(grupa)                      AS grupa
FROM Student;

-- 1.21 CASE: словесная оценка                                 → 21 строка
SELECT idst, idcurs, nota,
       CASE
           WHEN nota >= 9 THEN 'excelent'
           WHEN nota >= 7 THEN 'bine'
           WHEN nota >= 5 THEN 'satisfacator'
           ELSE 'nepromovat'
       END AS calificativ
FROM Nota;


-- #####################################################################
-- БЛОК 2. Агрегатные функции, GROUP BY, HAVING
-- #####################################################################

-- 2.1 Сколько всего студентов                                 → 10
SELECT COUNT(*) AS nr_studenti FROM Student;

-- 2.2 COUNT(*) vs COUNT(колонка): COUNT(email) не считает NULL → 10 и 8
SELECT COUNT(*) AS toti, COUNT(email) AS cu_email FROM Student;

-- 2.3 Средняя, мин, макс, сумма оценок                        → 1 строка
SELECT AVG(nota)           AS media,
       ROUND(AVG(nota), 2) AS media_rotunjita,
       MIN(nota), MAX(nota), SUM(nota)
FROM Nota;

-- 2.4 Сколько студентов в каждой группе                       → 3 строки
SELECT grupa, COUNT(*) AS nr
FROM Student
GROUP BY grupa;

-- 2.5 Сколько студентов в каждой группе по форме обучения     → 6 строк
SELECT grupa, forma, COUNT(*) AS nr
FROM Student
GROUP BY grupa, forma
ORDER BY grupa, forma;

-- 2.6 Средняя оценка каждого студента (по idst)               → 8 строк
SELECT idst, ROUND(AVG(nota), 2) AS media
FROM Nota
GROUP BY idst
ORDER BY media DESC;

-- 2.7 Студенты со средней оценкой >= 8 (HAVING — фильтр ГРУПП) → 3 строки (1, 3, 9)
SELECT idst, ROUND(AVG(nota), 2) AS media
FROM Nota
GROUP BY idst
HAVING AVG(nota) >= 8;

-- 2.8 WHERE + HAVING вместе: считаем только оценки >= 5,
--     показываем студентов, у которых таких оценок >= 3          → 3 строки (1, 3, 9)
SELECT idst, COUNT(*) AS nr_promovate
FROM Nota
WHERE nota >= 5          -- фильтр СТРОК до группировки
GROUP BY idst
HAVING COUNT(*) >= 3;    -- фильтр ГРУПП после группировки

-- 2.9 Сколько курсов у каждого преподавателя (по idprof)      → 4 строки (NULL тоже группа)
SELECT idprof, COUNT(*) AS nr_cursuri
FROM Curs
GROUP BY idprof;

-- 2.10 Средняя зарплата по кафедрам, только где > 1 человека  → 1 строка
SELECT catedra, COUNT(*) AS nr, AVG(salariu) AS salariu_mediu
FROM Profesor
GROUP BY catedra
HAVING COUNT(*) > 1;

-- 2.11 Количество РАЗНЫХ студентов, сдававших курс 101        → 6
SELECT COUNT(DISTINCT idst) FROM Nota WHERE idcurs = 101;


-- #####################################################################
-- БЛОК 3. JOIN (соединения таблиц)
-- #####################################################################

-- 3.1 INNER JOIN: оценки с фамилией студента                  → 21 строка
SELECT s.nume, s.prenume, n.idcurs, n.nota
FROM Student s
JOIN Nota n ON s.idst = n.idst;          -- JOIN = INNER JOIN

-- 3.2 Три таблицы: студент + название курса + оценка          → 21 строка
SELECT s.nume, s.prenume, c.denumire, n.nota, n.data_examen
FROM Nota n
JOIN Student s ON n.idst   = s.idst
JOIN Curs    c ON n.idcurs = c.idcurs
ORDER BY s.nume, c.denumire;

-- 3.3 Четыре таблицы: кто у кого сдавал (студент → курс → преподаватель) → 18 строк
--     (3 оценки по курсу 106 без преподавателя пропадут при INNER JOIN!)
SELECT s.nume AS student, c.denumire, p.nume AS profesor, n.nota
FROM Nota n
JOIN Student  s ON n.idst   = s.idst
JOIN Curs     c ON n.idcurs = c.idcurs
JOIN Profesor p ON c.idprof = p.idprof;

-- 3.4 LEFT JOIN: ВСЕ студенты, даже без оценок (у них NULL)   → 23 строки
SELECT s.nume, s.prenume, n.idcurs, n.nota
FROM Student s
LEFT JOIN Nota n ON s.idst = n.idst;

-- 3.5 Студенты, у которых НЕТ ни одной оценки (LEFT JOIN + IS NULL) → 2 строки
SELECT s.nume, s.prenume
FROM Student s
LEFT JOIN Nota n ON s.idst = n.idst
WHERE n.idst IS NULL;

-- 3.6 Курсы, по которым не было экзаменов                     → 1 строка (Baze de date)
SELECT c.denumire
FROM Curs c
LEFT JOIN Nota n ON c.idcurs = n.idcurs
WHERE n.idcurs IS NULL;

-- 3.7 Все курсы + преподаватель (курс без препода тоже)        → 6 строк
SELECT c.denumire, p.nume AS profesor
FROM Curs c
LEFT JOIN Profesor p ON c.idprof = p.idprof;

-- 3.8 RIGHT JOIN: все преподаватели + их курсы (Lungu и Moraru без курсов) → 7 строк
SELECT p.nume AS profesor, c.denumire
FROM Curs c
RIGHT JOIN Profesor p ON c.idprof = p.idprof;

-- 3.9 FULL OUTER JOIN в MySQL НЕТ → эмулируем LEFT UNION RIGHT  → 8 строк
SELECT p.nume AS profesor, c.denumire
FROM Profesor p LEFT JOIN Curs c ON c.idprof = p.idprof
UNION
SELECT p.nume, c.denumire
FROM Profesor p RIGHT JOIN Curs c ON c.idprof = p.idprof;

-- 3.10 JOIN + GROUP BY: средняя оценка с ФАМИЛИЕЙ             → 8 строк
SELECT s.idst, s.nume, s.prenume, ROUND(AVG(n.nota), 2) AS media
FROM Student s
JOIN Nota n ON s.idst = n.idst
GROUP BY s.idst, s.nume, s.prenume
ORDER BY media DESC;

-- 3.11 Количество оценок у КАЖДОГО студента, включая 0         → 10 строк
--      ВАЖНО: COUNT(n.nota), а не COUNT(*) — иначе у "пустых" будет 1
SELECT s.nume, s.prenume, COUNT(n.nota) AS nr_note
FROM Student s
LEFT JOIN Nota n ON s.idst = n.idst
GROUP BY s.idst, s.nume, s.prenume
ORDER BY nr_note DESC;

-- 3.12 Средняя оценка по каждому курсу (название)              → 5 строк
SELECT c.denumire, ROUND(AVG(n.nota), 2) AS media, COUNT(*) AS nr_examene
FROM Curs c
JOIN Nota n ON c.idcurs = n.idcurs
GROUP BY c.idcurs, c.denumire;

-- 3.13 Сколько курсов ведёт каждый преподаватель (включая 0)  → 5 строк
SELECT p.nume, COUNT(c.idcurs) AS nr_cursuri
FROM Profesor p
LEFT JOIN Curs c ON p.idprof = c.idprof
GROUP BY p.idprof, p.nume;

-- 3.14 SELF JOIN: пары студентов из одной группы (каждая пара один раз) → 12 строк
SELECT a.nume AS student1, b.nume AS student2, a.grupa
FROM Student a
JOIN Student b ON a.grupa = b.grupa AND a.idst < b.idst;

-- 3.15 CROSS JOIN: все комбинации (декартово произведение)    → 10*6 = 60 строк
SELECT s.nume, c.denumire FROM Student s CROSS JOIN Curs c;


-- #####################################################################
-- БЛОК 4. Подзапросы (subquery)
-- #####################################################################

-- 4.1 Оценки выше средней по всем                             → 11 строк
SELECT * FROM Nota
WHERE nota > (SELECT AVG(nota) FROM Nota);

-- 4.2 Преподаватель с максимальной зарплатой                  → 1 строка (Ceban)
SELECT nume, salariu FROM Profesor
WHERE salariu = (SELECT MAX(salariu) FROM Profesor);

-- 4.3 IN: студенты, сдававшие курс Fizica (106)               → 3 строки
SELECT nume, prenume FROM Student
WHERE idst IN (SELECT idst FROM Nota WHERE idcurs = 106);

-- 4.4 NOT IN: студенты без оценок (второй способ, сравни с 3.5) → 2 строки
SELECT nume, prenume FROM Student
WHERE idst NOT IN (SELECT idst FROM Nota);
-- ОСТОРОЖНО: если подзапрос вернёт хоть один NULL, NOT IN вернёт 0 строк.

-- 4.5 EXISTS: студенты, у которых есть хотя бы одна 10         → 3 строки
SELECT s.nume, s.prenume FROM Student s
WHERE EXISTS (SELECT 1 FROM Nota n WHERE n.idst = s.idst AND n.nota = 10);

-- 4.6 NOT EXISTS: студенты без ни одной неудовлетворительной (<5)
--     и у которых есть оценки                                  → 6 строк
SELECT s.nume, s.prenume FROM Student s
WHERE EXISTS     (SELECT 1 FROM Nota n WHERE n.idst = s.idst)
  AND NOT EXISTS (SELECT 1 FROM Nota n WHERE n.idst = s.idst AND n.nota < 5);

-- 4.7 Коррелированный подзапрос: оценки выше средней ЭТОГО курса → 10 строк
SELECT n.* FROM Nota n
WHERE n.nota > (SELECT AVG(n2.nota) FROM Nota n2 WHERE n2.idcurs = n.idcurs);

-- 4.8 Подзапрос в FROM (производная таблица, нужен псевдоним!)
--     Максимальная средняя оценка среди студентов              → 1 строка
SELECT MAX(t.media) AS cea_mai_mare_medie
FROM (SELECT idst, AVG(nota) AS media FROM Nota GROUP BY idst) AS t;

-- 4.9 Студент(ы) с лучшей средней оценкой                       → 2 строки (Lungu Maria и Ceban Ana, обе 9.00)
--     Поэтому так надёжнее, чем ORDER BY ... LIMIT 1 — тот вернул бы только одну!
SELECT s.nume, s.prenume, AVG(n.nota) AS media
FROM Student s JOIN Nota n ON s.idst = n.idst
GROUP BY s.idst, s.nume, s.prenume
HAVING AVG(n.nota) = (
    SELECT MAX(media) FROM (SELECT AVG(nota) AS media FROM Nota GROUP BY idst) t
);

-- 4.10 Подзапрос в SELECT: каждый студент + кол-во его оценок  → 10 строк
SELECT s.nume,
       (SELECT COUNT(*) FROM Nota n WHERE n.idst = s.idst) AS nr_note
FROM Student s;

-- 4.11 ALL / ANY: преподаватели, получающие больше ВСЕХ с кафедры Matematica → 2 строки
SELECT nume, salariu FROM Profesor
WHERE salariu > ALL (SELECT salariu FROM Profesor WHERE catedra = 'Matematica');

-- 4.12 Группа с наибольшим числом студентов                     → 1 строка
SELECT grupa, COUNT(*) AS nr FROM Student
GROUP BY grupa
ORDER BY nr DESC
LIMIT 1;


-- #####################################################################
-- БЛОК 5. UNION / INTERSECT / EXCEPT, CTE (WITH)
-- #####################################################################

-- 5.1 UNION (без дублей) — все города студентов и кафедры одним списком → 8 строк
SELECT oras AS denumire FROM Student WHERE oras IS NOT NULL
UNION
SELECT catedra FROM Profesor;
-- UNION ALL оставит дубли. Количество и типы колонок должны совпадать!

-- 5.2 INTERSECT (MySQL 8.0.31+): студенты, сдававшие и 101, и 102 → 3 строки
SELECT idst FROM Nota WHERE idcurs = 101
INTERSECT
SELECT idst FROM Nota WHERE idcurs = 102;

-- 5.3 EXCEPT: сдавали 101, но не сдавали 102                   → 3 строки
SELECT idst FROM Nota WHERE idcurs = 101
EXCEPT
SELECT idst FROM Nota WHERE idcurs = 102;

-- 5.4 CTE (WITH): сначала считаем средние, потом используем    → 3 строки
WITH medii AS (
    SELECT idst, AVG(nota) AS media FROM Nota GROUP BY idst
)
SELECT s.nume, s.prenume, ROUND(m.media, 2) AS media
FROM medii m JOIN Student s ON s.idst = m.idst
WHERE m.media >= 8;


-- #####################################################################
-- БЛОК 6. «Типичные задачи контрольной» (комбинированные)
-- #####################################################################

-- 6.1 Для каждой группы: кол-во студентов, сколько на бюджете, сколько на контракте
SELECT grupa,
       COUNT(*)                                       AS total,
       SUM(forma = 'buget')                           AS buget,      -- MySQL: true = 1
       SUM(CASE WHEN forma = 'contract' THEN 1 ELSE 0 END) AS contract
FROM Student
GROUP BY grupa;

-- 6.2 Средняя оценка по группам (через JOIN)                    → 3 строки
SELECT s.grupa, ROUND(AVG(n.nota), 2) AS media_grupei
FROM Student s JOIN Nota n ON s.idst = n.idst
GROUP BY s.grupa
ORDER BY media_grupei DESC;

-- 6.3 Последняя (по дате) оценка студента по каждому курсу — учитывая пересдачи → 19 строк
SELECT n.* FROM Nota n
WHERE n.data_examen = (SELECT MAX(n2.data_examen) FROM Nota n2
                       WHERE n2.idst = n.idst AND n2.idcurs = n.idcurs);

-- 6.4 Студенты, у которых были пересдачи (>1 экзамена по одному курсу) → 2 строки
SELECT s.nume, n.idcurs, COUNT(*) AS incercari
FROM Nota n JOIN Student s ON s.idst = n.idst
GROUP BY s.idst, s.nume, n.idcurs
HAVING COUNT(*) > 1;

-- 6.5 Сумма кредитов, набранных каждым студентом (только курсы с nota>=5, без дублей курсов)
SELECT s.nume, s.prenume, SUM(c.credite) AS credite_acumulate
FROM Student s
JOIN (SELECT DISTINCT idst, idcurs FROM Nota WHERE nota >= 5) n ON s.idst = n.idst
JOIN Curs c ON c.idcurs = n.idcurs
GROUP BY s.idst, s.nume, s.prenume
ORDER BY credite_acumulate DESC;

-- 6.6 Кол-во экзаменов по месяцам                               → 3 строки
SELECT MONTH(data_examen) AS luna, COUNT(*) AS nr_examene
FROM Nota
GROUP BY MONTH(data_examen)
ORDER BY luna;

-- 6.7 Студенты, сдавшие ВСЕ курсы 1-го семестра (деление)       → 2 строки (Rusu Ana, Ceban Ana)
SELECT s.nume, s.prenume
FROM Student s
JOIN Nota n ON s.idst = n.idst
JOIN Curs c ON c.idcurs = n.idcurs
WHERE c.semestru = 1
GROUP BY s.idst, s.nume, s.prenume
HAVING COUNT(DISTINCT c.idcurs) = (SELECT COUNT(*) FROM Curs WHERE semestru = 1);

-- 6.8 Рейтинг студентов по средней (оконная функция, MySQL 8+)
SELECT s.nume, ROUND(AVG(n.nota), 2) AS media,
       RANK() OVER (ORDER BY AVG(n.nota) DESC) AS loc
FROM Student s JOIN Nota n ON s.idst = n.idst
GROUP BY s.idst, s.nume;
