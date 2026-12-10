// Rulează în SQLite textul selectat (sau tot fișierul, dacă nu e nimic selectat).
// Baza de date: primul fișier *.db din folderul fișierului .sql.
// Pornit de butonul ▷ (Run) din Touch Bar / F5, prin .vscode/launch.json.
const fs = require("fs");
const path = require("path");
const { spawnSync } = require("child_process");

const [file, selected = ""] = process.argv.slice(2);
if (!file || !file.endsWith(".sql")) {
  console.log("Deschide un fișier .sql și selectează codul de rulat.");
  process.exit(0);
}

const dir = path.dirname(file);
const db = fs.readdirSync(dir).filter((f) => f.endsWith(".db")).sort()[0];
const sql = selected.trim() ? selected : fs.readFileSync(file, "utf8");

const res = spawnSync("/usr/bin/sqlite3", ["-header", "-column", db ? path.join(dir, db) : ":memory:"], {
  input: sql,
  encoding: "utf8",
});

console.log(`[${db || ":memory:"}] ${selected.trim() ? "selecție" : "tot fișierul"}\n`);
if (res.stdout) console.log(res.stdout);
if (res.stderr) console.error(res.stderr);
