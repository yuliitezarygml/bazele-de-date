# Laboratorul 3 · Algebra relațională
## 1. Valorile expresiilor
R este proiecția lui T pe (A, B). Cele două tupluri cu A = 1 și B = 2 contribuie cu o singură pereche. În produs și în theta-joncțiune, primele două coloane provin din R.

| Punct | Atribute | Tupluri |
|---|---|---|
| 1.1 | A, B | (1, 2) · (5, 6) |
| 1.2 | A, B | (1, 2) |
| 1.3 | A | (1) · (5) |
| 1.4 | R_A, R_B, S_A, S_B | (1, 2, 1, 2) · (1, 2, 3, 4) · (1, 2, 7, 8) · (5, 6, 1, 2) · (5, 6, 3, 4) · (5, 6, 7, 8) |
| 1.5 | R_A, R_B, S_A, S_B | (1, 2, 3, 4) · (1, 2, 7, 8) · (5, 6, 7, 8) |
| 1.6 | A, B | (1, 2) · (5, 6) |
| 1.7 | A, B | (1, 2) · (3, 4) · (5, 6) · (7, 8) |
| 1.8 | A, B | (1, 2) |
| 1.9 | A, B | (5, 6) |
| 1.10 | A, B | (3, 4) · (7, 8) |

## 2. Optimizarea interogărilor
S = Student, N = Note, C = Curs, nom = nume_prenume. Proiecțiile elimină duplicatele. Simbolul ⋉ desemnează semijoncțiunea și păstrează atributele relației din stânga.

Pentru comparație folosim un cost logic în celule. Pentru fiecare operator adunăm numărul de coloane × numărul de tupluri produse, inclusiv rezultatul final. Citirea unei relații de bază adaugă zero. Aplicăm aceeași convenție ambelor expresii. Timpii SQLite depind și de indecși și de planul de execuție.

| Punct | Expresia evaluată | Regula | Cost inițial | Cost după rescriere | Tupluri |
|---|---|---|---|---|---:|
| 2.1 | π_nom(S ⋉ π_idst(N)) | Semijoncțiune și proiecție | 98 + 7 = 105 | 7 + 28 + 7 = 42 | 7 |
| 2.2 | σ_idst=3(S) ⋈ σ_idst=3(N) | Selecție pe cheia comună | 98 + 21 = 119 | 4 + 12 + 21 = 37 | 3 |
| 2.3 | σ_grupa=IT22(S) ⋈ N | Selecție pe Student | 98 + 35 = 133 | 12 + 35 = 47 | 5 |
| 2.4 | σ_forma=buget(S) ⋈ σ_nota≥9(N) | Distribuirea conjuncției | 98 + 28 = 126 | 16 + 16 + 28 = 60 | 4 |
| 2.5 | σ_(forma=contract ∨ nota≥9)(S ⋈ N) | Disjuncție peste două relații | 98 + 77 = 175 | 98 + 77 = 175 | 11 |
| 2.6 | (σ_forma=contract(S) ⋈ N) ∪ (S ⋈ σ_nota≥9(N)) | Două ramuri și reuniune | 175 | 16 + 49 + 16 + 28 + 77 = 186 | 11 |
| 2.7 | π_denumire(σ_idcurs=101(C)) × π_nota(σ_idcurs=101(N)) | Cheie fixată și proiecții distincte | 98 + 42 + 10 = 150 | 4 + 1 + 24 + 5 + 10 = 44 | 5 |
| 2.8 | π_denumire(C ⋉ π_idcurs(N)) | Semijoncțiune | 98 + 4 = 102 | 4 + 16 + 4 = 24 | 4 |
| 2.9 | S ⋈ (N ⋈ σ_semestru=2(C)) | Selecție și reordonarea joncțiunilor | 98 + 140 + 50 = 288 | 8 + 35 + 50 = 93 | 5 |
| 2.10a | N | Eliminarea joncțiunii prin cheia străină | 98 + 56 = 154 | 0 | 14 |
| 2.10b | S ⋉ π_idst(N) | Semijoncțiune | 98 + 28 = 126 | 7 + 28 = 35 | 7 |

La 2.2, joncțiunea inițială produce 7 × 14 = 98 de celule, iar selecția produce 7 × 3 = 21. După rescriere intră în joncțiune un student (4 × 1) și trei note (4 × 3). Rezultatul are aceleași 21 de celule.

La 2.4, Ana Rusu și Maria Lungu îndeplinesc condiția dată, fiecare cu două note eligibile. La 2.5, aplicarea ambelor filtre înaintea unei singure joncțiuni ar transforma disjuncția în conjuncție. La 2.6, reuniunea păstrează aceleași 11 tupluri și elimină eventualele suprapuneri. Pe datele date, cele două joncțiuni și reuniunea au împreună un cost logic mai mare.

La 2.7, după fixarea cursului 101, produsul cartezian asociază o singură denumire cu cele cinci note distincte: 4, 6, 7, 9 și 10. La 2.8 s-au susținut examene la Matematică discretă, Programare procedurală, Arhitectura calculatoarelor și Programare orientată pe obiecte. La 2.9 filtrăm mai întâi cele două cursuri din semestrul 2 și le unim cu notele. Doar cinci rânduri mai trebuie asociate cu studenții.

La 2.10a fiecare notă are un idst obligatoriu care referă un student existent. Proiecția reproduce toate cele 14 note. La 2.10b relația Student conține și studenți fără examen. Din cei opt studenți apar șapte, iar Irina Botnaru lipsește din rezultat.

## 3. Produse și calculatoare
La 3.3, o joncțiune naturală compară atât model, cât și type. Valoarea printer din Product diferă de laser și inkjet din Printer. Asociem tabelele prin model și filtrăm imprimantele laser color.

La 3.11, fie P = π_maker,type(Product), M = π_maker(P) și D = π_type(P). Cu diviziune obținem **P ÷ D**. Cu operatorii de bază obținem **M − π_maker((M × D) − P)**. Diferența interioară găsește combinațiile lipsă, iar diferența exterioară elimină producătorii cărora le lipsește cel puțin un tip.

| Punct | Atribute | Rezultat |
|---|---|---|
| 3.1 | model, price | (1001, 850.0) · (1003, 1350.0) · (1005, 520.0) |
| 3.2 | model, price | (2002, 640.0) · (2005, 520.0) |
| 3.3 | maker | (D) |
| 3.4 | model, price | (1001, 850.0) · (1002, 520.0) · (2001, 1100.0) · (3001, 120.0) |
| 3.5 | maker | (D) |
| 3.6 | speed | (2.8) · (3.2) |
| 3.7 | model_1, model_2 | (1001, 1005) · (1002, 1004) |
| 3.8 | maker | (A) · (B) · (C) |
| 3.9 | laptop_model | (2002) |
| 3.10 | model | (1003) |
| 3.11 | maker | (A) · (C) |
| 3.12 | model_pc, model_imprimanta | (1002, 3001) · (1002, 3004) · (1005, 3001) · (1005, 3004) |
| 3.13 | maker, model_imprimanta | (A, 3001) · (B, NULL) · (C, 3002) · (D, 3003) · (E, 3004) |
| 3.14 | maker, nr_modele_pc, pret_mediu | (A, 2, 685.0) · (B, 1, 1350.0) · (C, 1, 780.0) · (E, 1, 520.0) |
