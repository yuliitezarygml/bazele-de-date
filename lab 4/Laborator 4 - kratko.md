# Лабораторная 4 — кратко

**Тема:** изменение структуры таблиц (`ALTER TABLE`) и данных (`INSERT`, `UPDATE`, `DELETE`), транзакции.
**СУБД:** SQLite, база `lab4.db`.

## Файлы в папке

| Файл | Что это |
|---|---|
| `Laborator 4.sql` | решение лабораторной |
| `lab4.db` | база: таблицы `firme`, `agenti` и схема Companie (`angajati`, `departamente` и другие) |
| `Lab4_ScriptCompanieSt.sql` | создание таблиц схемы Companie |
| `Lab4_ScriptCompanieInsert.sql` | данные для схемы Companie |
| `Lucrarea de laborator nr 4 2020.pdf` | задание |

## Что делает `Laborator 4.sql`

| Задания | Что происходит | Команды |
|---|---|---|
| начало | просмотр `firme` и `agenti`, подсчёт строк | `SELECT`, `COUNT` |
| начало | `fosti_agenti` — копия одного агента, A15 | `CREATE TABLE … AS SELECT` |
| 4.1–4.6 | `agenti` переименована в `personal`; добавлены столбцы `email` и `varsta`; потом удалены `email` и `functia` | `ALTER TABLE … RENAME TO / ADD COLUMN / DROP COLUMN` |
| 4.7–4.9 | в `personal` добавлен сотрудник A99 | `INSERT` |
| после 4.9 | удалена таблица `fosti_agenti`; из `personal` удалены все строки | `DROP TABLE`, `DELETE` |
| 7.1–7.3 | `salariati` — пустая копия структуры `angajati`; в неё вставлены два новых сотрудника и все из отделов 20, 30, 50 | `CREATE TABLE … AS SELECT … WHERE 1 = 0`, `INSERT … VALUES`, `INSERT … SELECT` |
| 8.1–8.3 | изменение зарплаты и комиссии, в том числе значениями из подзапросов | `UPDATE … SET … WHERE` |
| 9.1–9.2 | удаление сотрудников по условию | `DELETE … WHERE` |
| 9.3 | удаление всех строк и отмена удаления | `BEGIN TRANSACTION`, `ROLLBACK` |

## Что остаётся в базе после запуска

- Таблицы `agenti` больше нет: она переименована в `personal`, и в `personal` 0 строк.
- Таблица `fosti_agenti` удалена.
- В `salariati` остаются 2 строки — сотрудники 998 и 999, добавленные вручную. Остальных удаляет задание 9.2: все они приняты на работу до 2016 года.

## Запуск

Из папки `lab 4`:

```
sqlite3 -header -column lab4.db < "Laborator 4.sql"
```

## Важно

- Скрипт рассчитан на один запуск. Во второй раз он выдаёт 6 ошибок в первой части (задания 4.1–4.6): таблицы `agenti` уже нет, а столбцы уже изменены. Часть с `salariati` при этом отрабатывает как обычно.
- Перед запуском сделай копию `lab4.db`. Скрипта, который заново создаёт `firme` и `agenti`, в папке нет.
