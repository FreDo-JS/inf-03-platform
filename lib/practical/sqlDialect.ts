// Czysta warstwa dialektu MySQL/MariaDB (arkusze INF.03) → SQLite (WASM)
// oraz deterministycznego porównywania wyników zapytań.
//
// Moduł nie zależy od DOM ani od Next.js: identyczny kod działa w Web Workerze
// w przeglądarce (public/vendor/sql-worker.js) i w testach automatycznych w Node.

import type { SqlCell, SqlQueryTable } from "@/lib/practical/executor";

export type TranslatedStatement =
  | { kind: "skip" }
  | { kind: "simulated"; note: string }
  | { kind: "blocked"; error: string }
  | { kind: "sql"; sql: string };

/**
 * Dzieli skrypt SQL na pojedyncze instrukcje po średnikach, szanując napisy
 * ('...', "..."), backticki (`...`) oraz komentarze (--, #, /* ... *\/).
 */
export function splitSqlStatements(source: string): string[] {
  const out: string[] = [];
  let buf = "";
  let i = 0;
  const n = source.length;
  let quote: "'" | '"' | "`" | null = null;

  while (i < n) {
    const ch = source[i] ?? "";
    const next = source[i + 1] ?? "";

    if (quote !== null) {
      buf += ch;
      if (ch === "\\" && quote !== "`" && i + 1 < n) {
        buf += next;
        i += 2;
        continue;
      }
      if (ch === quote) {
        if (next === quote) {
          buf += next;
          i += 2;
          continue;
        }
        quote = null;
      }
      i += 1;
      continue;
    }

    // komentarze liniowe: -- oraz MySQL-owe #
    if ((ch === "-" && next === "-") || ch === "#") {
      while (i < n && source[i] !== "\n") i += 1;
      buf += "\n";
      continue;
    }

    // komentarz blokowy /* ... */ (w tym warunkowy /*!40101 ... */)
    if (ch === "/" && next === "*") {
      i += 2;
      while (i < n && !(source[i] === "*" && source[i + 1] === "/")) i += 1;
      i += 2;
      buf += " ";
      continue;
    }

    if (ch === "'" || ch === '"' || ch === "`") {
      quote = ch;
      buf += ch;
      i += 1;
      continue;
    }

    if (ch === ";") {
      const trimmed = buf.trim();
      if (trimmed.length > 0) out.push(trimmed);
      buf = "";
      i += 1;
      continue;
    }

    buf += ch;
    i += 1;
  }

  const tail = buf.trim();
  if (tail.length > 0) out.push(tail);
  return out;
}

/**
 * Zamienia ucieczki MySQL wewnątrz literałów `'...'` (np. `\'` → `''`, `\\` → `\`)
 * na składnię standardowego SQL / SQLite. Nie rusza komentarzy ani identyfikatorów.
 */
export function fixMysqlStringEscapes(sql: string): string {
  let out = "";
  let i = 0;
  const n = sql.length;
  let quote: "'" | '"' | "`" | null = null;

  while (i < n) {
    const ch = sql[i] ?? "";
    const next = sql[i + 1] ?? "";

    if (quote === null) {
      // komentarz liniowy -- lub #
      if ((ch === "-" && next === "-") || ch === "#") {
        while (i < n && sql[i] !== "\n") {
          out += sql[i];
          i += 1;
        }
        continue;
      }
      // komentarz blokowy /* ... */
      if (ch === "/" && next === "*") {
        out += "/*";
        i += 2;
        while (i < n && !(sql[i] === "*" && sql[i + 1] === "/")) {
          out += sql[i];
          i += 1;
        }
        if (i + 1 < n) {
          out += "*/";
          i += 2;
        }
        continue;
      }
      out += ch;
      if (ch === "'" || ch === '"' || ch === "`") quote = ch;
      i += 1;
      continue;
    }

    if (quote !== "'") {
      out += ch;
      if (ch === quote) {
        if (next === quote) {
          out += next;
          i += 2;
          continue;
        }
        quote = null;
      }
      i += 1;
      continue;
    }

    if (ch === "\\" && i + 1 < n) {
      if (next === "'") out += "''";
      else if (next === "\\") out += "\\";
      else if (next === "n") out += "\n";
      else if (next === "r") out += "\r";
      else if (next === "t") out += "\t";
      else out += next;
      i += 2;
      continue;
    }

    if (ch === "'") {
      if (next === "'") {
        out += "''";
        i += 2;
        continue;
      }
      quote = null;
      out += "'";
      i += 1;
      continue;
    }

    out += ch;
    i += 1;
  }
  return out;
}

/** Dzieli listę definicji w nawiasach CREATE TABLE po przecinkach najwyższego poziomu. */
function splitTopLevelCommas(body: string): string[] {
  const parts: string[] = [];
  let buf = "";
  let depth = 0;
  let quote: "'" | '"' | "`" | null = null;

  for (let i = 0; i < body.length; i += 1) {
    const ch = body[i] ?? "";
    const next = body[i + 1] ?? "";

    if (quote !== null) {
      buf += ch;
      if (ch === quote) {
        if (next === quote) {
          buf += next;
          i += 1;
          continue;
        }
        quote = null;
      }
      continue;
    }

    if (ch === "'" || ch === '"' || ch === "`") {
      quote = ch;
      buf += ch;
      continue;
    }
    if (ch === "(") {
      depth += 1;
      buf += ch;
      continue;
    }
    if (ch === ")") {
      depth = Math.max(0, depth - 1);
      buf += ch;
      continue;
    }
    if (ch === "," && depth === 0) {
      const trimmed = buf.trim();
      if (trimmed) parts.push(trimmed);
      buf = "";
      continue;
    }
    buf += ch;
  }
  const tail = buf.trim();
  if (tail) parts.push(tail);
  return parts;
}

/** Tłumaczy definicję CREATE TABLE z dialektu MariaDB/phpMyAdmin na SQLite. */
function translateCreateTable(sql: string): string {
  const openIdx = sql.indexOf("(");
  const closeIdx = sql.lastIndexOf(")");
  if (openIdx === -1 || closeIdx === -1 || closeIdx <= openIdx) return sql;

  const head = sql.slice(0, openIdx).trim();
  const body = sql.slice(openIdx + 1, closeIdx);
  const rawItems = splitTopLevelCommas(body);

  let autoCol: string | null = null;
  const cleaned: string[] = [];

  for (const item of rawItems) {
    // Pomijamy niewyjątkowe indeksy definiowane wewnątrz tabeli w MySQL: KEY / INDEX / FULLTEXT KEY
    if (/^(?:FULLTEXT\s+|SPATIAL\s+)?(?:KEY|INDEX)\s+/i.test(item)) {
      continue;
    }

    let line = item
      // UNIQUE KEY nazwa (kol) → UNIQUE (kol)
      .replace(/^UNIQUE\s+(?:KEY|INDEX)\s+(?:`[^`]+`|\w+)\s*\(/i, "UNIQUE (")
      // ENUM(...) / SET(...) → TEXT
      .replace(/\b(?:ENUM|SET)\s*\([^)]*\)/gi, "TEXT")
      // atrybuty typów specyficzne dla MySQL
      .replace(/\bUNSIGNED\b/gi, "")
      .replace(/\bZEROFILL\b/gi, "")
      .replace(/\bCHARACTER\s+SET\s+[A-Za-z0-9_]+/gi, "")
      .replace(/\bCOLLATE\s+[A-Za-z0-9_]+/gi, "")
      .replace(/\bON\s+UPDATE\s+CURRENT_TIMESTAMP(?:\s*\(\s*\))?/gi, "")
      .replace(/\bCOMMENT\s+'(?:''|[^'])*'/gi, "");

    if (/\bAUTO_INCREMENT\b/i.test(line)) {
      const colMatch = line.match(/^\s*(`[^`]+`|"[^"]+"|[A-Za-z_][A-Za-z0-9_]*)/);
      if (colMatch?.[1]) {
        autoCol = colMatch[1].replace(/^[`"]|[`"]$/g, "").toLowerCase();
      }
      // W SQLite AUTOINCREMENT działa wyłącznie z dokładnie `INTEGER PRIMARY KEY AUTOINCREMENT`.
      line = line
        .replace(
          /\b(?:TINY|SMALL|MEDIUM|BIG)?INT(?:EGER)?\s*(?:\(\s*\d+\s*\))?/i,
          "INTEGER",
        )
        .replace(/\bPRIMARY\s+KEY\b/gi, "")
        .replace(/\bAUTO_INCREMENT\b/gi, "PRIMARY KEY AUTOINCREMENT");
    }

    // Uproszczenie przestrzeni i zbędnych spacji
    line = line.replace(/\s+/g, " ").trim();
    if (line) cleaned.push(line);
  }

  // Jeśli kolumna ma już inline PRIMARY KEY AUTOINCREMENT, usuwamy osobne PRIMARY KEY (ta_sama_kolumna)
  const finalItems = cleaned.filter((line) => {
    if (!autoCol) return true;
    const pkMatch = line.match(/^PRIMARY\s+KEY\s*\(\s*(`[^`]+`|"[^"]+"|[A-Za-z_][A-Za-z0-9_]*)\s*\)$/i);
    if (!pkMatch?.[1]) return true;
    const pkCol = pkMatch[1].replace(/^[`"]|[`"]$/g, "").toLowerCase();
    return pkCol !== autoCol;
  });

  // Odrzucamy opcje tabeli po końcowym nawiasie (ENGINE=InnoDB DEFAULT CHARSET=... AUTO_INCREMENT=...)
  return `${head} (\n  ${finalItems.join(",\n  ")}\n)`;
}

const SKIP_PATTERNS: readonly RegExp[] = [
  /^SET\s+(?:SQL_MODE|TIME_ZONE|NAMES|CHARACTER\s+SET|FOREIGN_KEY_CHECKS|UNIQUE_CHECKS|AUTOCOMMIT|@)/i,
  /^START\s+TRANSACTION\b/i,
  /^BEGIN\b/i,
  /^COMMIT\b/i,
  /^USE\s+/i,
  /^CREATE\s+(?:DATABASE|SCHEMA)\b/i,
  /^DROP\s+(?:DATABASE|SCHEMA)\b/i,
  /^LOCK\s+TABLES\b/i,
  /^UNLOCK\s+TABLES\b/i,
];

const BLOCKED_DIRECTIVE_RE = /^(?:PRAGMA|ATTACH|DETACH|VACUUM|LOAD_EXTENSION)\b/i;

function matchAdminSimulated(fixed: string): string | null {
  if (/^CREATE\s+USER\s+\S+/i.test(fixed)) return "CREATE USER";
  if (/^ALTER\s+USER\s+\S+/i.test(fixed)) return "ALTER USER";
  if (/^DROP\s+USER\s+\S+/i.test(fixed)) return "DROP USER";
  if (/^SET\s+PASSWORD\s+/i.test(fixed)) return "SET PASSWORD";
  if (/^FLUSH\s+PRIVILEGES\b/i.test(fixed)) return "FLUSH PRIVILEGES";

  // Liniowe (bez ryzyka ReDoS) dopasowanie GRANT ... ON ... TO ... i REVOKE ... ON ... FROM ...
  const norm = fixed.replace(/\s+/g, " ").toUpperCase();
  if (norm.startsWith("GRANT ")) {
    const onIdx = norm.indexOf(" ON ", 6);
    const toIdx = onIdx !== -1 ? norm.indexOf(" TO ", onIdx + 4) : -1;
    if (onIdx > 6 && toIdx > onIdx + 4 && norm.slice(toIdx + 4).trim().length > 0) {
      return "GRANT";
    }
  }
  if (norm.startsWith("REVOKE ")) {
    const onIdx = norm.indexOf(" ON ", 7);
    const fromIdx = onIdx !== -1 ? norm.indexOf(" FROM ", onIdx + 4) : -1;
    if (onIdx > 7 && fromIdx > onIdx + 4 && norm.slice(fromIdx + 6).trim().length > 0) {
      return "REVOKE";
    }
  }
  return null;
}

function isPhpMyAdminAlterTable(fixed: string): boolean {
  if (!/^ALTER\s+TABLE\s+/i.test(fixed)) return false;
  // Nazwa tabeli jako pierwszy token po ALTER TABLE, bez zachłannego `.+` (brak ReDoS)
  const rest = fixed.replace(/^ALTER\s+TABLE\s+(?:`[^`]+`|"[^"]+"|[A-Za-z_][A-Za-z0-9_.]*)\s+/i, "");
  if (rest === fixed) return false;
  return /^(?:ADD\s+(?:PRIMARY\s+KEY|UNIQUE\s+KEY|KEY|INDEX|CONSTRAINT)|MODIFY\s+|CHANGE\s+|AUTO_INCREMENT\s*=)/i.test(
    rest,
  );
}

/**
 * Tłumaczy pojedynczą instrukcję MySQL/MariaDB na SQLite (lub oznacza jako
 * dyrektywę do pominięcia / symulowane polecenie administracyjne / zablokowane).
 */
export function translateMysqlStatement(raw: string): TranslatedStatement {
  const fixed = fixMysqlStringEscapes(raw.trim());
  if (!fixed) return { kind: "skip" };

  if (BLOCKED_DIRECTIVE_RE.test(fixed)) {
    const keyword = fixed.split(/\s+/)[0]?.toUpperCase() ?? "SQLite";
    return {
      kind: "blocked",
      error: `Polecenie ${keyword} jest zablokowane w piaskownicy SQL.`,
    };
  }

  if (SKIP_PATTERNS.some((re) => re.test(fixed))) {
    return { kind: "skip" };
  }

  const simulatedLabel = matchAdminSimulated(fixed);
  if (simulatedLabel) {
    return {
      kind: "simulated",
      note: `Polecenie ${simulatedLabel} (MySQL/MariaDB) zweryfikowane składniowo i zasymulowane w przeglądarce.`,
    };
  }

  // Zrzuty phpMyAdmin często dodają indeksy i AUTO_INCREMENT przez ALTER TABLE na końcu pliku.
  if (isPhpMyAdminAlterTable(fixed)) {
    return { kind: "skip" };
  }

  // SHOW TABLES
  if (/^SHOW\s+TABLES\b/i.test(fixed)) {
    return {
      kind: "sql",
      sql: "SELECT name AS Tables FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
    };
  }

  // DESCRIBE tabela / DESC tabela / SHOW COLUMNS FROM tabela
  const descMatch = fixed.match(/^(?:DESCRIBE|DESC|SHOW\s+COLUMNS\s+FROM)\s+(`[^`]+`|"[^"]+"|[A-Za-z_][A-Za-z0-9_]*)\s*$/i);
  if (descMatch?.[1]) {
    const tbl = descMatch[1].replace(/^[`"]|[`"]$/g, "");
    return { kind: "sql", sql: `PRAGMA table_info("${tbl.replace(/"/g, '""')}")` };
  }

  if (/^CREATE\s+(?:TEMPORARY\s+)?TABLE\b/i.test(fixed)) {
    return { kind: "sql", sql: translateCreateTable(fixed) };
  }

  // INSERT IGNORE INTO → INSERT OR IGNORE INTO
  let sql = fixed.replace(/^INSERT\s+IGNORE\s+INTO\b/i, "INSERT OR IGNORE INTO");
  // TRUNCATE TABLE nazwa → DELETE FROM nazwa
  sql = sql.replace(/^TRUNCATE\s+(?:TABLE\s+)?(`[^`]+`|"[^"]+"|[A-Za-z_][A-Za-z0-9_]*)\s*$/i, "DELETE FROM $1");
  // LIMIT offset, count (MySQL) → LIMIT count OFFSET offset (SQLite również wspiera oba, zostawiamy bez ryzyka)
  // Bezargumentowe CURRENT_DATE() / NOW() / CURDATE() / CURTIME() są obsługiwane przez funkcje własne SQLite.

  return { kind: "sql", sql };
}

type SqlJsDatabaseLike = {
  create_function(name: string, func: (...args: unknown[]) => unknown): void;
};

function parseDateParts(v: unknown): Date | null {
  if (v === null || v === undefined) return null;
  const s = String(v).trim();
  if (!s) return null;
  // Obsługuje YYYY-MM-DD oraz YYYY-MM-DD HH:MM:SS
  const iso = s.includes("T") ? s : s.replace(" ", "T");
  const d = new Date(iso);
  return Number.isNaN(d.getTime()) ? null : d;
}

function pad2(n: number): string {
  return String(n).padStart(2, "0");
}

function formatDate(d: Date): string {
  return `${d.getFullYear()}-${pad2(d.getMonth() + 1)}-${pad2(d.getDate())}`;
}

function formatDateTime(d: Date): string {
  return `${formatDate(d)} ${pad2(d.getHours())}:${pad2(d.getMinutes())}:${pad2(d.getSeconds())}`;
}

/**
 * Rejestruje w bazie SQLite (sql.js) najczęstsze funkcje z MariaDB/MySQL
 * spotykane na egzaminach INF.03.
 */
export function registerMysqlFunctions(db: SqlJsDatabaseLike): void {
  const fn = (name: string, impl: (...args: unknown[]) => unknown) => {
    db.create_function(name, impl);
  };

  // Tekstowe
  fn("CONCAT", (...args) => {
    for (const a of args) if (a === null || a === undefined) return null;
    return args.map(String).join("");
  });
  fn("CONCAT_WS", (sep, ...args) => {
    if (sep === null || sep === undefined) return null;
    const s = String(sep);
    return args
      .filter((a) => a !== null && a !== undefined)
      .map(String)
      .join(s);
  });
  fn("LEFT", (s, n) => (s == null || n == null ? null : String(s).slice(0, Math.max(0, Number(n)))));
  fn("RIGHT", (s, n) => {
    if (s == null || n == null) return null;
    const count = Math.max(0, Number(n));
    return count === 0 ? "" : String(s).slice(-count);
  });
  fn("REVERSE", (s) => (s == null ? null : [...String(s)].reverse().join("")));
  fn("CHAR_LENGTH", (s) => (s == null ? null : [...String(s)].length));
  fn("CHARACTER_LENGTH", (s) => (s == null ? null : [...String(s)].length));
  fn("LOCATE", (sub, s, pos) => {
    if (sub == null || s == null) return null;
    const start = pos == null ? 0 : Math.max(0, Number(pos) - 1);
    const idx = String(s).toLowerCase().indexOf(String(sub).toLowerCase(), start);
    return idx === -1 ? 0 : idx + 1;
  });
  fn("LCASE", (s) => (s == null ? null : String(s).toLowerCase()));
  fn("UCASE", (s) => (s == null ? null : String(s).toUpperCase()));

  // Warunkowe
  fn("IF", (cond, a, b) => (cond ? a : b));

  // Matematyczne
  fn("MOD", (a, b) => (a == null || b == null || Number(b) === 0 ? null : Number(a) % Number(b)));
  fn("POW", (a, b) => (a == null || b == null ? null : Math.pow(Number(a), Number(b))));
  fn("POWER", (a, b) => (a == null || b == null ? null : Math.pow(Number(a), Number(b))));
  fn("SQRT", (x) => (x == null || Number(x) < 0 ? null : Math.sqrt(Number(x))));
  fn("CEIL", (x) => (x == null ? null : Math.ceil(Number(x))));
  fn("CEILING", (x) => (x == null ? null : Math.ceil(Number(x))));
  fn("FLOOR", (x) => (x == null ? null : Math.floor(Number(x))));
  fn("TRUNCATE", (x, d) => {
    if (x == null || d == null) return null;
    const factor = Math.pow(10, Number(d));
    return Math.trunc(Number(x) * factor) / factor;
  });
  fn("PI", () => Math.PI);
  fn("RAND", () => Math.random());

  // Daty i czas
  fn("NOW", () => formatDateTime(new Date()));
  fn("SYSDATE", () => formatDateTime(new Date()));
  fn("CURDATE", () => formatDate(new Date()));
  fn("CURRENT_DATE", () => formatDate(new Date()));
  fn("CURTIME", () => {
    const d = new Date();
    return `${pad2(d.getHours())}:${pad2(d.getMinutes())}:${pad2(d.getSeconds())}`;
  });
  fn("YEAR", (v) => parseDateParts(v)?.getFullYear() ?? null);
  fn("MONTH", (v) => {
    const d = parseDateParts(v);
    return d ? d.getMonth() + 1 : null;
  });
  fn("DAY", (v) => parseDateParts(v)?.getDate() ?? null);
  fn("DAYOFMONTH", (v) => parseDateParts(v)?.getDate() ?? null);
  fn("HOUR", (v) => parseDateParts(v)?.getHours() ?? null);
  fn("MINUTE", (v) => parseDateParts(v)?.getMinutes() ?? null);
  fn("SECOND", (v) => parseDateParts(v)?.getSeconds() ?? null);
  fn("DATEDIFF", (a, b) => {
    const da = parseDateParts(a);
    const dbDate = parseDateParts(b);
    if (!da || !dbDate) return null;
    const utcA = Date.UTC(da.getFullYear(), da.getMonth(), da.getDate());
    const utcB = Date.UTC(dbDate.getFullYear(), dbDate.getMonth(), dbDate.getDate());
    return Math.round((utcA - utcB) / 86_400_000);
  });

  // REGEXP (w SQLite operator `a REGEXP b` wywołuje funkcję `regexp(pattern, value)`).
  // Ograniczamy długość wzorca/tekstu i odrzucamy oczywiste zagnieżdżone kwantyfikatory (ReDoS).
  fn("REGEXP", (pattern, value) => {
    if (pattern == null || value == null) return 0;
    const pat = String(pattern);
    const val = String(value);
    if (pat.length > 200 || val.length > 10_000) return 0;
    if (/\([^)]*[+*][^)]*\)[+*{]/.test(pat) || /\([^)]*\|[^)]*\)[+*{]/.test(pat)) return 0;
    try {
      return new RegExp(pat, "i").test(val) ? 1 : 0;
    } catch {
      return 0;
    }
  });
}

// --- Porównywanie wyników zapytań --------------------------------------------

/** Normalizuje komórkę do postaci kanonicznej, odpornej na szum zmiennoprzecinkowy. */
export function canonicalCell(cell: SqlCell): string {
  if (cell === null || cell === undefined) return "∅";
  if (typeof cell === "number") {
    if (!Number.isFinite(cell)) return String(cell);
    // Zaokrąglenie do 6 miejsc likwiduje różnice 3.3333333333333335 vs 3.333333
    const rounded = Math.round(cell * 1e6) / 1e6;
    return `N:${Object.is(rounded, -0) ? 0 : rounded}`;
  }
  const trimmed = cell.trim();
  if (/^-?\d+(?:\.\d+)?$/.test(trimmed)) {
    const n = Number(trimmed);
    if (Number.isFinite(n)) {
      const rounded = Math.round(n * 1e6) / 1e6;
      return `N:${Object.is(rounded, -0) ? 0 : rounded}`;
    }
  }
  return `S:${cell}`;
}

function rowKey(row: readonly SqlCell[]): string {
  return JSON.stringify(row.map(canonicalCell));
}

function previewRow(row: readonly SqlCell[]): string {
  return `[${row.map((c) => (c === null ? "NULL" : String(c))).join(", ")}]`;
}

export type SqlCompareOptions = {
  ordered?: boolean;
  checkColumns?: boolean;
};

export function compareSqlTables(
  actual: SqlQueryTable,
  expected: SqlQueryTable,
  options: SqlCompareOptions = {},
): { passed: boolean; message: string } {
  if (actual.columns.length !== expected.columns.length) {
    return {
      passed: false,
      message: `Oczekiwano ${expected.columns.length} kolumn (${expected.columns.join(", ")}), otrzymano ${actual.columns.length} (${actual.columns.join(", ")}).`,
    };
  }

  if (options.checkColumns) {
    const actCols = actual.columns.map((c) => c.trim().toLowerCase());
    const expCols = expected.columns.map((c) => c.trim().toLowerCase());
    const mismatchIdx = actCols.findIndex((c, i) => c !== expCols[i]);
    if (mismatchIdx !== -1) {
      return {
        passed: false,
        message: `Kolumna #${mismatchIdx + 1}: oczekiwano „${expected.columns[mismatchIdx] ?? ""}”, otrzymano „${actual.columns[mismatchIdx] ?? ""}”.`,
      };
    }
  }

  if (actual.rows.length !== expected.rows.length) {
    return {
      passed: false,
      message: `Oczekiwano ${expected.rows.length} wierszy, otrzymano ${actual.rows.length}.`,
    };
  }

  if (options.ordered) {
    for (let i = 0; i < expected.rows.length; i += 1) {
      const a = actual.rows[i] ?? [];
      const e = expected.rows[i] ?? [];
      if (rowKey(a) !== rowKey(e)) {
        return {
          passed: false,
          message: `Wiersz #${i + 1} różni się od wzorca (otrzymano ${previewRow(a)}, oczekiwano ${previewRow(e)}).`,
        };
      }
    }
    return { passed: true, message: `Zwrócono ${actual.rows.length} wierszy w oczekiwanej kolejności.` };
  }

  const counts = new Map<string, number>();
  for (const row of expected.rows) {
    const k = rowKey(row);
    counts.set(k, (counts.get(k) ?? 0) + 1);
  }
  for (const row of actual.rows) {
    const k = rowKey(row);
    const left = counts.get(k) ?? 0;
    if (left === 0) {
      return {
        passed: false,
        message: `Nieoczekiwany wiersz w wyniku: ${previewRow(row)}.`,
      };
    }
    counts.set(k, left - 1);
  }
  return { passed: true, message: `Zwrócono ${actual.rows.length} wierszy zgodnych z wzorcem.` };
}
