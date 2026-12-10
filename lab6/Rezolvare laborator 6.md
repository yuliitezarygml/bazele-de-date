# Laboratorul 6 · Utilizarea indecșilor

Lucrarea este rezolvată în SQLite, pe baza de date `companie.db` (schema HR). Scriptul `Laborator 6.sql` conține sarcinile 1–8, 12, 13 și 15. Mai jos sunt răspunsurile scrise la sarcinile 9–11, 14 și 15.

## Adaptări față de enunț

Enunțul este scris pentru SQL Server. În SQLite s-au folosit echivalentele de mai jos.

| În enunț | În SQLite |
|---|---|
| `den_departament`, `data_angajarii` | coloanele se numesc `denumire_departament` și `data_angajare` |
| `CLUSTERED` / `NONCLUSTERED` | nu există; `CREATE INDEX` creează un index B-tree secundar, echivalent cu NONCLUSTERED |
| `ALTER TABLE ... ADD CONSTRAINT` pentru PRIMARY KEY și UNIQUE | nu este acceptat; constrângerile se declară în `CREATE TABLE` (tabela `angajati_auto`) |
| `DROP INDEX nume ON tabel` | `DROP INDEX nume` |
| dicționarul datelor | `sqlite_master`, `pragma_index_list`, `pragma_index_info` |
| planul de execuție | `EXPLAIN QUERY PLAN` |

Interogările a, b, c sunt tipărite în enunț sub punctul 7, iar punctul 8 nu are listă. Ele au fost tratate ca interogările punctului 8. Sarcina 13 („interogările din punctul 2”) se referă la aceleași interogări.

## 9. Planul primar de execuție

Fiecare plan este un arbore cu trei noduri: relația `angajati` (107 tupluri), selecția σ deasupra ei și proiecția π în rădăcină.

| | Interogarea | Planul primar | Tupluri |
|---|---|---|---:|
| a | salariu peste 2850 | `π nume, salariu (σ salariu > 2850 (angajati))` | 86 |
| b | angajatul nr. 104 | `π nume, id_departament (σ id_angajat = 104 (angajati))` | 1 |
| c | salariu în afara 1500–2850 | `π nume, salariu (σ !(salariu >= 1500 and salariu <= 2850) (angajati))` | 86 |

## 10. Planuri echivalente

| | Plan echivalent | Regula aplicată |
|---|---|---|
| a1 | `σ salariu > 2850 (π nume, salariu (angajati))` | selecția comută cu proiecția, fiindcă `salariu` rămâne în proiecție |
| a2 | `π nume, salariu (angajati) - π nume, salariu (σ salariu <= 2850 (angajati))` | selecția scrisă ca diferență |
| b1 | `π nume, id_departament (σ id_angajat = 104 (π id_angajat, nume, id_departament (angajati)))` | proiecție timpurie: se păstrează doar atributele necesare |
| b2 | `π nume, id_departament (angajati - σ id_angajat != 104 (angajati))` | selecția scrisă ca diferență |
| c1 | `π nume, salariu (σ salariu < 1500 or salariu > 2850 (angajati))` | legile lui De Morgan |
| c2 | `π nume, salariu (σ salariu < 1500 (angajati)) ∪ π nume, salariu (σ salariu > 2850 (angajati))` | disjuncția devine reuniune |
| c3 | `π nume, salariu (angajati) - π nume, salariu (σ salariu >= 1500 and salariu <= 2850 (angajati))` | negația devine diferență |

La b, selecția nu poate fi mutată deasupra proiecției `π nume, id_departament`, fiindcă proiecția elimină `id_angajat`. Variantele cu diferență sunt corecte aici pentru că `salariu` nu are valori NULL.

Sarcina 10 din script scrie toate planurile în SQL. Fiecare returnează același număr de tupluri ca planul primar: 86, 1 și 86.

## 11. Câmpurile care trebuie indexate

| Interogare | Tabel | Câmpuri | Tipul indexului | Ordonare | Motiv |
|---|---|---|---|---|---|
| a, c | `angajati` | `salariu`, `nume` | compus, neunic, secundar (NONCLUSTERED) | ambele ASC | `salariu` este în WHERE; `nume` este adăugat ca interogarea să se rezolve doar din index, fără citirea tabelei |
| b | `angajati` | `id_angajat` | unic | ASC | există deja: indexul automat al cheii primare și `IDX_ANG_ID_UNIC` |

Pentru b nu se creează un index nou. În SQL Server, indexul pentru a și c s-ar scrie `CREATE NONCLUSTERED INDEX ... ON angajati (salariu ASC) INCLUDE (nume)`.

## 14. Compararea planurilor și a statisticilor

Statisticile au fost măsurate în consola `sqlite3` cu `.stats on`. „Pași scanare” este contorul Fullscan Steps: înaintările într-o parcurgere completă, 106 pentru cele 107 rânduri. „Pași VM” este contorul Virtual Machine Steps, adică volumul total de lucru al interogării.

| Interogare | Plan înainte | Plan după | Pași scanare | Pași VM |
|---|---|---|---:|---:|
| a | `SCAN angajati` | `SEARCH ... USING COVERING INDEX IDX_ANG_SALARIU_NUME (salariu>?)` | 106 → 0 | 586 → 351 |
| b | `SEARCH ... USING INDEX IDX_ANG_ID_UNIC (id_angajat=?)` | neschimbat | 0 → 0 | 12 → 12 |
| c, forma originală | `SCAN angajati` | `SCAN ... USING COVERING INDEX IDX_ANG_SALARIU_NUME` | 106 → 106 | 694 → 694 |
| c, rescrisă cu UNION ALL | două `SCAN angajati` | două `SEARCH ... USING COVERING INDEX` | 212 → 0 | 910 → 356 |

- **a** s-a optimizat: tabela nu mai este citită, iar rândurile sunt luate direct din index, începând de la 2850.
- **b** era deja optimă. Căutarea după cheia primară folosea un index unic și citea un singur rând.
- **c** nu s-a optimizat în forma originală. SQLite nu poate transforma `NOT BETWEEN` într-o căutare în index, așa că parcurge tot indexul. După rescrierea în două intervale, fiecare interval este căutat în index.
- Condițiile de la a și c sunt îndeplinite de 86 din 107 angajați, adică 80 %. Un index simplu pe `salariu` ar fi puțin selectiv. Câștigul vine din faptul că indexul conține și `nume`, deci acoperă interogarea.

## 15. Optimizare fără indecși

`NOT INDEXED` obligă SQLite să ignore indecșii, ca într-o tabelă neindexată.

| Interogare | Condiția | Pași scanare | Pași VM |
|---|---|---:|---:|
| b | `id_angajat = 104` | 106 | 331 |
| b | `id_angajat = 104 LIMIT 1` | 4 | 26 |
| c | `salariu NOT BETWEEN 1500 AND 2850` | 106 | 694 |
| c | `salariu > 2850 OR salariu < 1500` | 106 | 629 |
| c | `salariu < 1500 OR salariu > 2850` | 106 | 801 |

La b, `id_angajat` este unic, deci există cel mult un rând. `LIMIT 1` oprește parcurgerea la primul rând găsit. Angajatul 104 este al cincilea rând din tabelă; în cazul cel mai rău tabela este parcursă toată.

La c, fără index tabela trebuie parcursă toată în orice formulare. Contează ordinea condițiilor din OR: dacă prima este adevărată, a doua nu se mai evaluează. `salariu > 2850` este adevărată pentru 86 de rânduri, iar `salariu < 1500` pentru niciunul. Cu condiția frecventă pe primul loc, interogarea are 629 de pași față de 694. În ordinea inversă are 801, mai mult decât forma originală.
