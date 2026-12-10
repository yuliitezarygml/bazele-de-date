# Шпаргалка MySQL к контрольной (запросы + работа с таблицами)

Файлы в этой папке — проходи по порядку:

| Файл | Что там | Время |
|---|---|---|
| `00_SHPARGALKA.md` | эта теория — прочитай целиком | 30–40 мин |
| `01_setup.sql` | создаёт учебную базу `Kontrolnaya` (Lab3 не трогает) | 1 мин |
| `02_TABELE_DDL_DML.sql` | CREATE / ALTER / INSERT / UPDATE / DELETE / VIEW | 40 мин |
| `03_SELECT_zadachi.sql` | ~75 задач на SELECT с решениями, от простых к сложным | 1.5–2 ч |
| `04_AUTOTEST.sql` | 20 задач БЕЗ решений — проверь себя (ответы внизу) | 1 ч |

---

## 0. DataGrip — как работать (macOS)

**Запустить setup:**
1. Открой `01_setup.sql` (двойной клик в дереве проекта слева).
2. Сверху справа в редакторе выбери data source **Lab3** (то же подключение к `localhost:3306`).
3. `⌘A` (выделить всё) → `⌘↩` (Execute). Если спросит, что выполнить — выбери весь скрипт.
4. Чтобы база `Kontrolnaya` появилась в дереве слева: в Database Explorer у data source **Lab3** нажми на надпись `1 of N` (рядом с именем) → отметь `Kontrolnaya` (или *All schemas*) → обнови `⌘R`.

**Горячие клавиши:**

| Действие | Клавиши |
|---|---|
| Выполнить запрос под курсором / выделенное | `⌘↩` |
| Автодополнение (таблицы, колонки) | `⌃Space` |
| Закомментировать строку | `⌘/` |
| Отформатировать SQL | `⌥⌘L` |
| Открыть данные таблицы | двойной клик по таблице / `F4` |
| Изменить таблицу через UI (Modify Table) | правый клик по таблице → *Modify Table…* |
| Схема связей (диаграмма) | правый клик по схеме → *Diagrams → Show Diagram* |
| Новая консоль | правый клик по data source → *New → Query Console* |

**Полезно:**
- Перед файлом пиши `USE Kontrolnaya;` или выбери схему в выпадающем списке справа сверху редактора.
- Если выполняешь `UPDATE/DELETE` без `WHERE`, DataGrip спросит подтверждение — это нормально, читай что он пишет.
- Результаты появляются во вкладке *Services* внизу; в таблице результата можно прямо редактировать ячейки и нажать `⌘↩`/*Submit*.
- Ошибка подсвечивается красным в консоли внизу — читай код ошибки (список типичных — в разделе 10).

---

## 1. Типы данных (самые нужные)

| Тип | Что хранит | Пример |
|---|---|---|
| `INT`, `TINYINT`, `BIGINT` | целые | `idst INT` |
| `DECIMAL(p,s)` | точные дробные (деньги). `DECIMAL(8,2)` → до 999999.99 | `salariu DECIMAL(8,2)` |
| `FLOAT`, `DOUBLE` | приближённые дробные | |
| `VARCHAR(n)` | строка до n символов | `nume VARCHAR(50)` |
| `CHAR(n)` | строка фиксированной длины | `cod CHAR(5)` |
| `TEXT` | длинный текст | |
| `DATE` / `TIME` / `DATETIME` | `'2025-01-14'` / `'14:30:00'` / `'2025-01-14 14:30:00'` | |
| `YEAR` | год | `1995` |
| `BOOLEAN` | на самом деле `TINYINT(1)`: `TRUE`=1, `FALSE`=0 | |
| `ENUM('a','b')` | одно значение из списка | `forma ENUM('buget','contract')` |

Строки и даты — **в одинарных кавычках** `'...'`. Числа — без кавычек.

---

## 2. Ограничения (constraints)

| Ограничение | Смысл |
|---|---|
| `PRIMARY KEY` | уникально + NOT NULL; одна на таблицу (может быть составной: `PRIMARY KEY (a, b)`) |
| `FOREIGN KEY (col) REFERENCES T(col)` | значение должно существовать в родительской таблице |
| `UNIQUE` | без повторов (NULL допускается) |
| `NOT NULL` | обязательно к заполнению |
| `DEFAULT x` | значение, если не указано |
| `CHECK (условие)` | проверка (MySQL 8.0.16+) |
| `AUTO_INCREMENT` | автоматически +1 (только для ключа) |

**Действия внешнего ключа** при удалении/изменении родителя:
- `ON DELETE CASCADE` — удалить и дочерние строки
- `ON DELETE SET NULL` — в дочерних поставить NULL
- `ON DELETE RESTRICT` / `NO ACTION` (по умолчанию) — запретить удаление

**Порядок:** создаём сначала родителя, потом дочернюю; удаляем — наоборот.

```sql
CREATE TABLE Curs (
    idcurs   INT PRIMARY KEY,
    denumire VARCHAR(80) NOT NULL,
    credite  INT CHECK (credite BETWEEN 1 AND 10),
    idprof   INT,
    CONSTRAINT fk_curs_prof FOREIGN KEY (idprof)
        REFERENCES Profesor(idprof) ON DELETE SET NULL
);
```

---

## 3. Работа с таблицами — DDL

```sql
CREATE DATABASE nume;  USE nume;  DROP DATABASE nume;
CREATE TABLE IF NOT EXISTS t (...);
DROP TABLE IF EXISTS t;
DESCRIBE t;            SHOW CREATE TABLE t;      SHOW TABLES;

ALTER TABLE t ADD COLUMN c VARCHAR(20);              -- добавить колонку
ALTER TABLE t ADD COLUMN c INT AFTER other;          -- в конкретное место (FIRST — в начало)
ALTER TABLE t MODIFY COLUMN c VARCHAR(50) NOT NULL;  -- сменить тип / ограничения
ALTER TABLE t CHANGE COLUMN old new VARCHAR(50);     -- переименовать + тип
ALTER TABLE t RENAME COLUMN old TO new;              -- только переименовать
ALTER TABLE t DROP COLUMN c;                         -- удалить колонку
ALTER TABLE t ADD PRIMARY KEY (id);
ALTER TABLE t ADD CONSTRAINT uq UNIQUE (c);
ALTER TABLE t ADD CONSTRAINT fk FOREIGN KEY (c) REFERENCES p(id);
ALTER TABLE t DROP FOREIGN KEY fk;
ALTER TABLE t DROP INDEX uq;                         -- так удаляется UNIQUE
ALTER TABLE t ALTER COLUMN c SET DEFAULT 0;
ALTER TABLE t RENAME TO t2;     -- или RENAME TABLE t TO t2;

CREATE INDEX idx ON t(c);       DROP INDEX idx ON t;
CREATE VIEW v AS SELECT ...;    DROP VIEW v;
CREATE TABLE copie AS SELECT * FROM t;   -- копия данных (без ключей)
CREATE TABLE goala LIKE t;               -- копия структуры
```

| Команда | Что удаляет | WHERE | AUTO_INCREMENT |
|---|---|---|---|
| `DELETE FROM t` | строки | можно | не сбрасывается |
| `TRUNCATE TABLE t` | все строки | нельзя | сбрасывается |
| `DROP TABLE t` | всю таблицу | — | — |

---

## 4. Работа с данными — DML

```sql
INSERT INTO t (c1, c2) VALUES (1, 'a');                 -- одна строка
INSERT INTO t (c1, c2) VALUES (1,'a'), (2,'b'), (3,'c'); -- несколько
INSERT INTO t VALUES (...все колонки по порядку...);
INSERT INTO t (c1, c2) SELECT x, y FROM other WHERE ...; -- из запроса

UPDATE t SET c1 = 5, c2 = c2 * 1.1 WHERE id = 3;        -- ВСЕГДА с WHERE
UPDATE t1 JOIN t2 ON t1.id = t2.id SET t1.c = ... WHERE ...;  -- с JOIN

DELETE FROM t WHERE id = 3;                             -- ВСЕГДА с WHERE
DELETE FROM t WHERE id IN (SELECT ...);
```

> Нельзя в `UPDATE/DELETE` таблицы `t` использовать подзапрос **из той же** `t` (ошибка 1093). Обход — обернуть подзапрос в ещё один: `WHERE id IN (SELECT id FROM (SELECT id FROM t WHERE ...) x)`.

**Транзакция:** `START TRANSACTION; ... ROLLBACK;` (отменить) или `COMMIT;` (сохранить).

---

## 5. SELECT — полный шаблон и ПОРЯДОК ВЫПОЛНЕНИЯ

```sql
SELECT   [DISTINCT] колонки, выражения AS псевдоним, агрегаты
FROM     таблица t
JOIN     другая o ON t.id = o.id
WHERE    условие на СТРОКИ          -- агрегаты тут НЕЛЬЗЯ
GROUP BY колонки
HAVING   условие на ГРУППЫ          -- тут агрегаты МОЖНО
ORDER BY колонка [ASC|DESC]
LIMIT    n [OFFSET k];
```

**Пишем** в таком порядке, а **выполняется** так:

`FROM/JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT`

Отсюда правила:
- псевдоним из `SELECT` **нельзя** использовать в `WHERE` (он ещё не существует) → ошибка `Unknown column`; в `ORDER BY` — можно (в `HAVING` MySQL тоже разрешает);
- `WHERE` не видит `COUNT/AVG/...` → для условий по агрегатам — `HAVING`.

---

## 6. Условия в WHERE

| Оператор | Пример |
|---|---|
| `= <> != < > <= >=` | `nota >= 5`, `grupa <> 'TI-231'` |
| `AND`, `OR`, `NOT` | `(a OR b) AND c` — **ставь скобки** при смешивании! |
| `BETWEEN a AND b` | включительно: `nota BETWEEN 7 AND 9` |
| `IN (...)` | `oras IN ('Balti','Cahul')` |
| `LIKE` | `%` — любые символы (0+), `_` — ровно один: `'C%'`, `'%ru%'`, `'___'` |
| `IS NULL` / `IS NOT NULL` | **единственный** способ проверить NULL. `= NULL` всегда пусто! |
| `REGEXP` | `nume REGEXP '^[A-C]'` |

В MySQL сравнение строк по умолчанию **без учёта регистра**: `'rusu' = 'Rusu'` → истина.

---

## 7. Функции

**Агрегатные** (по группе → одно значение): `COUNT(*)`, `COUNT(col)` (без NULL), `COUNT(DISTINCT col)`, `SUM`, `AVG`, `MIN`, `MAX`. Все кроме `COUNT(*)` игнорируют NULL.

**Строки:** `CONCAT(a,' ',b)`, `CONCAT_WS(', ', a, b)`, `UPPER`, `LOWER`, `LENGTH` (байты), `CHAR_LENGTH` (символы), `SUBSTRING(s, start, len)`, `LEFT(s,n)`, `RIGHT(s,n)`, `TRIM`, `REPLACE(s,'a','b')`, `LOCATE('a', s)`.

**Числа:** `ROUND(x, 2)`, `CEIL`, `FLOOR`, `ABS`, `MOD(a,b)` / `a % b`, `TRUNCATE(x,2)`.

**Даты:** `NOW()`, `CURDATE()`, `YEAR(d)`, `MONTH(d)`, `DAY(d)`, `DAYNAME(d)`, `DATEDIFF(d1, d2)` (дни), `TIMESTAMPDIFF(YEAR, d1, d2)` (возраст), `DATE_ADD(d, INTERVAL 1 MONTH)`, `DATE_FORMAT(d, '%d.%m.%Y')`.

**NULL и условия:** `IFNULL(x, 'зам')`, `COALESCE(a, b, c)` (первое не-NULL), `IF(усл, да, нет)`,
```sql
CASE WHEN nota >= 9 THEN 'excelent'
     WHEN nota >= 5 THEN 'promovat'
     ELSE 'nepromovat' END AS rezultat
```

---

## 8. GROUP BY / HAVING

```sql
SELECT grupa, COUNT(*) AS nr, AVG(nota) AS media
FROM Student s JOIN Nota n ON s.idst = n.idst
WHERE n.nota >= 5               -- сначала отбросили строки
GROUP BY grupa                  -- потом сгруппировали
HAVING COUNT(*) > 3             -- потом отбросили группы
ORDER BY media DESC;
```

**Золотое правило:** всё в `SELECT`, что **не** внутри агрегатной функции, должно быть в `GROUP BY`. Иначе ошибка **1055** (`only_full_group_by`).

Подсчёт по условию в одной строке: `SUM(forma = 'buget')` или `SUM(CASE WHEN ... THEN 1 ELSE 0 END)`.

---

## 9. JOIN — соединения

| Вид | Что вернёт |
|---|---|
| `[INNER] JOIN ... ON` | только пары, где условие выполнилось |
| `LEFT JOIN` | **все** строки левой + совпадения справа (иначе NULL) |
| `RIGHT JOIN` | **все** строки правой + совпадения слева |
| `CROSS JOIN` | все комбинации (n × m строк) |
| `FULL OUTER JOIN` | **в MySQL нет!** → `LEFT JOIN ... UNION ... RIGHT JOIN` |
| self join | таблица с самой собой, разные псевдонимы: `Student a JOIN Student b ON a.grupa = b.grupa AND a.idst < b.idst` |
| `NATURAL JOIN` / `JOIN ... USING(col)` | по одноимённым колонкам (осторожно — по **всем** одноимённым!) |

**Типовые приёмы:**
```sql
-- «у кого НЕТ ...» (анти-соединение)
SELECT s.* FROM Student s LEFT JOIN Nota n ON s.idst = n.idst WHERE n.idst IS NULL;

-- «посчитать, включая нули» → LEFT JOIN + COUNT(колонка_справа), НЕ COUNT(*)
SELECT p.nume, COUNT(c.idcurs) FROM Profesor p LEFT JOIN Curs c ON p.idprof = c.idprof
GROUP BY p.idprof, p.nume;
```

Условие на правую таблицу при `LEFT JOIN`: если положить его в `WHERE` — LEFT превратится в INNER (NULL-строки отфильтруются). Если нужно сохранить все левые строки — ставь условие в `ON ... AND ...`.

---

## 10. Подзапросы

| Где | Пример |
|---|---|
| в `WHERE` — одно значение | `WHERE salariu = (SELECT MAX(salariu) FROM Profesor)` |
| в `WHERE` — список | `WHERE idst IN (SELECT idst FROM Nota WHERE nota = 10)` |
| `NOT IN` | осторожно с NULL в подзапросе → вернёт 0 строк |
| `EXISTS` / `NOT EXISTS` | `WHERE EXISTS (SELECT 1 FROM Nota n WHERE n.idst = s.idst)` |
| `> ALL (...)`, `> ANY (...)` | больше всех / хотя бы одного |
| в `FROM` (производная таблица) | `FROM (SELECT ...) AS t` — **псевдоним обязателен** (ошибка 1248) |
| в `SELECT` | `(SELECT COUNT(*) FROM Nota n WHERE n.idst = s.idst) AS nr` |
| коррелированный | внутренний запрос ссылается на внешнюю строку (`n2.idcurs = n.idcurs`) |
| `WITH t AS (...) SELECT ...` | CTE — именованный подзапрос, читается проще |

«Максимум среди групп» (у кого лучшая средняя):
```sql
SELECT idst, AVG(nota) FROM Nota GROUP BY idst
HAVING AVG(nota) = (SELECT MAX(m) FROM (SELECT AVG(nota) m FROM Nota GROUP BY idst) t);
```
(`ORDER BY ... LIMIT 1` проще, но теряет одинаковых лидеров.)

**Операции над множествами** (колонок должно быть одинаковое количество):
`UNION` (без дублей), `UNION ALL` (с дублями), `INTERSECT`, `EXCEPT` (MySQL 8.0.31+; в старых — через `IN` / `NOT IN`).

---

## 11. Типичные ошибки MySQL (проверено)

| Код | Сообщение | Причина |
|---|---|---|
| 1062 | Duplicate entry 'x' for key ... | нарушен `PRIMARY KEY` / `UNIQUE` |
| 1364 | Field 'x' doesn't have a default value | не указали `NOT NULL`-колонку без DEFAULT |
| 3819 | Check constraint '...' is violated | нарушен `CHECK` |
| 1452 | Cannot add or update a child row: a foreign key constraint fails | ссылаемся на несуществующего родителя |
| 1451 | Cannot delete or update a parent row | удаляем родителя, на которого ссылаются |
| 1138 | Invalid use of NULL value | ставим `NOT NULL`, а в колонке есть NULL |
| 1055 | ... not in GROUP BY clause ... only_full_group_by | колонка в SELECT не в GROUP BY |
| 1054 | Unknown column 'x' in 'where clause' | опечатка или псевдоним в WHERE |
| 1248 | Every derived table must have its own alias | подзапрос в FROM без `AS t` |
| 1146 | Table '...' doesn't exist | не та база (`USE ...`) или опечатка |
| 1064 | You have an error in your SQL syntax | синтаксис: запятые, кавычки, `;` |
| 1093 | You can't specify target table for update in FROM clause | подзапрос из той же таблицы в UPDATE/DELETE |

---

## 12. Алгоритм решения любой задачи на запрос

1. **Какие колонки** нужно вывести? → `SELECT`
2. **В каких таблицах** они лежат? Если в нескольких → `JOIN` по ключам (PK = FK).
3. **«Для каждого / по каждому / в каждой ...»** → `GROUP BY`.
4. **«Сколько / средний / максимальный / сумма»** → агрегат.
5. Условие на обычные колонки → `WHERE`; на агрегат → `HAVING`.
6. **«Ни одного / нет / не ...»** → `LEFT JOIN ... IS NULL` или `NOT EXISTS` / `NOT IN`.
7. **«Больше среднего / самый ...»** → подзапрос.
8. **«Все / каждый курс»** (деление) → `GROUP BY ... HAVING COUNT(DISTINCT x) = (SELECT COUNT(*) ...)`.
9. Сортировка → `ORDER BY`; «первые N» → `LIMIT N`.
10. Запусти, посмотри на число строк — оно логичное?

---

## 13. Словарик RO → RU (формулировки задач)

| Румынский | Русский | SQL |
|---|---|---|
| Afișați / Selectați / Extrageți | Выведите | `SELECT` |
| Creați tabelul | Создайте таблицу | `CREATE TABLE` |
| Adăugați / Inserați | Добавьте | `INSERT` / `ALTER ... ADD` |
| Modificați / Actualizați | Измените / обновите | `UPDATE` / `ALTER ... MODIFY` |
| Ștergeți | Удалите | `DELETE` / `DROP` |
| cheie primară / cheie străină | первичный / внешний ключ | `PRIMARY KEY` / `FOREIGN KEY` |
| constrângere / restricție | ограничение | constraint |
| câmp / coloană / atribut | поле / колонка | column |
| înregistrare / rând / tuplu | запись / строка | row |
| pentru fiecare | для каждого | `GROUP BY` |
| numărul de | количество | `COUNT` |
| media / suma / maximul / minimul | среднее / сумма / макс / мин | `AVG/SUM/MAX/MIN` |
| în ordine crescătoare / descrescătoare | по возрастанию / убыванию | `ASC` / `DESC` |
| fără repetări | без повторов | `DISTINCT` |
| care nu au | у которых нет | `LEFT JOIN … IS NULL` / `NOT EXISTS` |
| cel puțin / cel mult | как минимум / как максимум | `>=` / `<=` |
| mai mare decât media | больше среднего | подзапрос с `AVG` |
| interogare / subinterogare | запрос / подзапрос | query / subquery |
| joncțiune / jonctiune externă | соединение / внешнее | `JOIN` / `LEFT/RIGHT JOIN` |
| vedere / vizualizare | представление | `VIEW` |
| valoare implicită | значение по умолчанию | `DEFAULT` |
