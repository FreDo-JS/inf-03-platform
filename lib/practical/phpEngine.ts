// Rdzeń wykonania projektów PHP (PHP 8.3 WASM + nakładka mysqli nad SQLite3).
//
// Moduł nie zależy od DOM ani od Next.js: ten sam kod działa w Web Workerze
// w przeglądarce (public/vendor/php-worker.js) oraz w testach automatycznych w Node.

import { setPhpIniEntries, type PHP } from "@php-wasm/universal";
import type {
  PhpRunRequest,
  PhpRunResult,
  SqlSchemaTable,
  SqlStatementOutcome,
} from "@/lib/practical/executor";
import {
  PHP_DB_PATH,
  PHP_INIT_DB_SCRIPT,
  PHP_INSPECT_DB_SCRIPT,
  PHP_MYSQLI_SHIM,
  PHP_SESSIONS_DIR,
  PHP_WORKSPACE_DIR,
} from "@/lib/practical/phpMysqliShim";
import { splitSqlStatements, translateMysqlStatement } from "@/lib/practical/sqlDialect";
import type { ProjectFile } from "@/types/practical";

const SAFE_FILE_RE = /^[A-Za-z0-9_-]{1,40}\.(html|css|js|jsx|php|sql|txt)$/;
const MAX_REDIRECTS = 5;

const TEBBY_DIR = "/tebby";
const SHIM_PATH = `${TEBBY_DIR}/mysqli_shim.php`;
const INIT_DB_PATH = `${TEBBY_DIR}/init_db.php`;
const INSPECT_DB_PATH = `${TEBBY_DIR}/inspect_db.php`;
const SCHEMA_INIT_JSON = `${TEBBY_DIR}/schema_init.json`;
const INSPECT_REQ_JSON = `${TEBBY_DIR}/inspect_req.json`;

/** Pamiętamy, które instancje PHP mają już skonfigurowany auto_prepend_file. */
const initializedInstances = new WeakSet<PHP>();

function ensureDir(php: PHP, path: string): void {
  if (!php.fileExists(path)) {
    php.mkdir(path);
  }
}

function clearDirFiles(php: PHP, dir: string): void {
  if (!php.fileExists(dir)) return;
  let names: string[];
  try {
    names = php.listFiles(dir);
  } catch {
    return;
  }
  for (const name of names) {
    if (name === "." || name === "..") continue;
    const full = `${dir}/${name}`;
    try {
      if (php.isDir(full)) {
        clearDirFiles(php, full);
        php.rmdir(full);
      } else {
        php.unlink(full);
      }
    } catch {
      /* pomijamy pliki systemowe */
    }
  }
}

/**
 * Konfiguruje świeżą instancję PHP: katalogi, nakładkę mysqli, skrypty
 * pomocnicze bazy i wpisy php.ini (auto_prepend_file, sesje, display_errors).
 */
export async function preparePhpRuntime(php: PHP): Promise<void> {
  if (initializedInstances.has(php)) return;

  ensureDir(php, PHP_WORKSPACE_DIR);
  ensureDir(php, TEBBY_DIR);
  ensureDir(php, PHP_SESSIONS_DIR);

  php.writeFile(SHIM_PATH, PHP_MYSQLI_SHIM);
  php.writeFile(INIT_DB_PATH, PHP_INIT_DB_SCRIPT);
  php.writeFile(INSPECT_DB_PATH, PHP_INSPECT_DB_SCRIPT);

  await setPhpIniEntries(php, {
    auto_prepend_file: SHIM_PATH,
    display_errors: "1",
    display_startup_errors: "0",
    html_errors: "0",
    error_reporting: String(32767),
    "session.save_path": PHP_SESSIONS_DIR,
    "session.use_cookies": "1",
    "session.use_only_cookies": "1",
    "date.timezone": "Europe/Warsaw",
  });

  initializedInstances.add(php);
}

/** Znajduje plik startowy bazy (.sql) dla projektu PHP. */
export function resolvePhpSchemaFile(
  files: readonly ProjectFile[],
  preferred?: string,
): ProjectFile | undefined {
  if (preferred) {
    const exact = files.find((f) => f.name === preferred);
    if (exact) return exact;
  }
  const baza = files.find((f) => f.name.toLowerCase() === "baza.sql");
  if (baza) return baza;
  return files.find((f) => f.name.toLowerCase().endsWith(".sql"));
}

/** Tłumaczy plik zrzutu MySQL/phpMyAdmin na listę instrukcji SQLite. */
function compileSchemaStatements(schemaSql: string): string[] {
  const out: string[] = [];
  for (const raw of splitSqlStatements(schemaSql)) {
    const translated = translateMysqlStatement(raw);
    if (translated.kind === "sql" && translated.sql.trim().length > 0) {
      out.push(translated.sql);
    }
  }
  return out;
}

function encodeFormFields(fields: ReadonlyArray<readonly [string, string]>): Uint8Array {
  const parts: string[] = [];
  for (const [k, v] of fields) {
    parts.push(`${encodeURIComponent(k)}=${encodeURIComponent(v)}`);
  }
  return new TextEncoder().encode(parts.join("&"));
}

function normalizeQuery(query?: string): string {
  if (!query) return "";
  return query.trim().replace(/^\?+/, "");
}

function parseSetCookies(
  headers: Record<string, string[]>,
  current: Record<string, string>,
): Record<string, string> {
  const next: Record<string, string> = { ...current };
  const rawList = headers["set-cookie"] ?? headers["Set-Cookie"] ?? [];
  for (const line of rawList) {
    const segments = line.split(";").map((s) => s.trim());
    const pair = segments[0] ?? "";
    const eq = pair.indexOf("=");
    if (eq <= 0) continue;
    const name = pair.slice(0, eq).trim();
    const val = pair.slice(eq + 1).trim();
    const lowerAttrs = segments.slice(1).map((s) => s.toLowerCase());
    const expired =
      val === "deleted" ||
      lowerAttrs.some((a) => a === "max-age=0" || a.startsWith("max-age=-")) ||
      lowerAttrs.some((a) => {
        if (!a.startsWith("expires=")) return false;
        const ts = Date.parse(a.slice("expires=".length));
        return Number.isFinite(ts) && ts <= Date.now();
      });
    if (expired) {
      delete next[name];
    } else {
      next[name] = val;
    }
  }
  return next;
}

function buildCookieHeader(cookies: Record<string, string>): string {
  return Object.entries(cookies)
    .map(([k, v]) => `${k}=${v}`)
    .join("; ");
}

function resolveRedirectTarget(
  locationHeader: string,
  currentEntry: string,
  files: readonly ProjectFile[],
): { entry: string; query: string } | null {
  const trimmed = locationHeader.trim();
  if (!trimmed || /^(?:https?:|mailto:|tel:|javascript:|\/\/)/i.test(trimmed)) {
    return null;
  }
  const withoutHash = trimmed.split("#")[0] ?? "";
  const [rawPath = "", rawQuery = ""] = withoutHash.split("?", 2);
  let targetName = currentEntry;
  if (rawPath.trim().length > 0) {
    const segments = rawPath.split("/").filter(Boolean);
    targetName = segments[segments.length - 1] ?? currentEntry;
  }
  if (!SAFE_FILE_RE.test(targetName)) return null;
  if (!files.some((f) => f.name === targetName)) return null;
  return { entry: targetName, query: rawQuery };
}

function cleanPhpMessage(raw: string): string {
  return raw
    .replaceAll(`${PHP_WORKSPACE_DIR}/`, "")
    .replaceAll(`${TEBBY_DIR}/`, "")
    .trim();
}

function extractPhpErrors(stderr: string, html: string): { errors: string[]; hasFatal: boolean } {
  const errors: string[] = [];
  const seen = new Set<string>();
  const push = (msg: string) => {
    const cleaned = cleanPhpMessage(msg);
    if (!cleaned || seen.has(cleaned)) return;
    seen.add(cleaned);
    errors.push(cleaned);
  };

  if (stderr.trim().length > 0) {
    for (const line of stderr.split(/\r?\n/)) {
      if (line.trim().length > 0) push(line);
    }
  }

  // PHP z display_errors=1 wypisuje błędy także na stdout (np. Parse error / Fatal error / Warning)
  const inlineErrorRe = /(?:^|\n)((?:Fatal error|Parse error|Warning|Notice|Deprecated|Uncaught [^:\n]+):[^\n]+)/g;
  let match: RegExpExecArray | null;
  while ((match = inlineErrorRe.exec(html)) !== null) {
    if (match[1]) push(match[1]);
  }

  const hasFatal = errors.some((e) => /^(?:Fatal error|Parse error|Uncaught )/i.test(e));
  return { errors, hasFatal };
}

function findHeaderValue(headers: Record<string, string[]>, name: string): string | undefined {
  const lower = name.toLowerCase();
  for (const [k, vals] of Object.entries(headers)) {
    if (k.toLowerCase() === lower && vals.length > 0) {
      return vals[vals.length - 1];
    }
  }
  return undefined;
}

/**
 * Wykonuje żądanie PHP w piaskownicy WASM z opcjonalną inicjalizacją bazy SQL,
 * obsługą formularzy GET/POST, ciasteczek/sesji, przekierowań oraz inspekcją bazy.
 */
export async function executePhpRequest(php: PHP, req: PhpRunRequest): Promise<PhpRunResult> {
  const started = Date.now();
  await preparePhpRuntime(php);

  // 1. Walidacja punktu wejścia i zapisanie plików projektu do /workspace
  if (!SAFE_FILE_RE.test(req.entry)) {
    return {
      ok: false,
      status: 400,
      html: "",
      errors: [`Nieprawidłowa nazwa pliku startowego: ${req.entry}`],
      headers: {},
      cookies: { ...(req.cookies ?? {}) },
      finalEntry: req.entry,
      finalQuery: normalizeQuery(req.query),
      redirected: false,
      backend: "browser-wasm",
      durationMs: Date.now() - started,
    };
  }

  clearDirFiles(php, PHP_WORKSPACE_DIR);
  for (const file of req.files) {
    if (!SAFE_FILE_RE.test(file.name)) continue;
    php.writeFile(`${PHP_WORKSPACE_DIR}/${file.name}`, file.content);
  }

  if (!php.fileExists(`${PHP_WORKSPACE_DIR}/${req.entry}`)) {
    return {
      ok: false,
      status: 404,
      html: "",
      errors: [`Brak pliku ${req.entry} w projekcie.`],
      headers: {},
      cookies: { ...(req.cookies ?? {}) },
      finalEntry: req.entry,
      finalQuery: normalizeQuery(req.query),
      redirected: false,
      backend: "browser-wasm",
      durationMs: Date.now() - started,
    };
  }

  // 2. Opcjonalne czyszczenie sesji
  if (req.resetSession === true) {
    clearDirFiles(php, PHP_SESSIONS_DIR);
  }

  // 3. Opcjonalna inicjalizacja bazy danych z pliku .sql
  const shouldInitDb = req.resetDb !== false || !php.fileExists(PHP_DB_PATH);
  if (shouldInitDb) {
    const schemaFile = resolvePhpSchemaFile(req.files, req.schemaFile);
    const statements = schemaFile ? compileSchemaStatements(schemaFile.content) : [];
    php.writeFile(SCHEMA_INIT_JSON, JSON.stringify(statements));
    const initRes = await php.run({ scriptPath: INIT_DB_PATH, method: "GET" });
    try {
      const parsed = JSON.parse(initRes.text) as { ok?: boolean; error?: string };
      if (parsed.ok !== true) {
        return {
          ok: false,
          status: 500,
          html: "",
          errors: [parsed.error ?? "Nie udało się zainicjalizować bazy startowej."],
          headers: {},
          cookies: { ...(req.cookies ?? {}) },
          finalEntry: req.entry,
          finalQuery: normalizeQuery(req.query),
          redirected: false,
          backend: "browser-wasm",
          durationMs: Date.now() - started,
        };
      }
    } catch {
      return {
        ok: false,
        status: 500,
        html: "",
        errors: [cleanPhpMessage(initRes.errors || initRes.text || "Błąd inicjalizacji bazy danych.")],
        headers: {},
        cookies: { ...(req.cookies ?? {}) },
        finalEntry: req.entry,
        finalQuery: normalizeQuery(req.query),
        redirected: false,
        backend: "browser-wasm",
        durationMs: Date.now() - started,
      };
    }
  }

  // 4. Wykonanie skryptu PHP (z opcjonalnym podążaniem za nagłówkiem Location)
  let currentEntry = req.entry;
  let currentMethod = req.method ?? "GET";
  let currentQuery = normalizeQuery(req.query);
  let currentPostFields = req.postFields;
  let cookies: Record<string, string> = { ...(req.cookies ?? {}) };
  let redirected = false;
  const followRedirects = req.followRedirects !== false;

  let finalHtml = "";
  let finalStatus = 200;
  let finalHeaders: Record<string, string[]> = {};
  let allErrors: string[] = [];
  let hasFatal = false;

  for (let hop = 0; hop <= MAX_REDIRECTS; hop += 1) {
    const scriptPath = `${PHP_WORKSPACE_DIR}/${currentEntry}`;
    if (!php.fileExists(scriptPath)) {
      allErrors.push(`Brak pliku ${currentEntry} w projekcie.`);
      finalStatus = 404;
      hasFatal = true;
      break;
    }

    // Plik .html docelowy po przekierowaniu / linku zwracamy bezpośrednio
    if (!currentEntry.toLowerCase().endsWith(".php")) {
      const target = req.files.find((f) => f.name === currentEntry);
      finalHtml = target?.content ?? "";
      finalStatus = 200;
      finalHeaders = { "content-type": ["text/html; charset=UTF-8"] };
      break;
    }

    const relativeUri = currentQuery ? `/${currentEntry}?${currentQuery}` : `/${currentEntry}`;
    const headers: Record<string, string> = {};
    const cookieHeader = buildCookieHeader(cookies);
    if (cookieHeader.length > 0) {
      headers.cookie = cookieHeader;
    }

    let body: Uint8Array | undefined;
    if (currentMethod === "POST") {
      headers["content-type"] = "application/x-www-form-urlencoded";
      body = encodeFormFields(currentPostFields ?? []);
    }

    let resStatus = 200;
    let resHeaders: Record<string, string[]> = {};
    let resText = "";
    let resStderr = "";
    let resExitCode = 0;

    try {
      const res = await php.run({
        scriptPath,
        relativeUri,
        method: currentMethod,
        headers,
        ...(body !== undefined ? { body } : {}),
      });
      resStatus = res.httpStatusCode || 200;
      resHeaders = res.headers ?? {};
      resText = res.text ?? "";
      resStderr = res.errors ?? "";
      resExitCode = res.exitCode ?? 0;
    } catch (err) {
      // @php-wasm/universal rzuca PHPExecutionFailureError przy Parse error / Fatal error (exitCode != 0)
      const maybe = err as {
        message?: string;
        response?: {
          httpStatusCode?: number;
          headers?: Record<string, string[]>;
          text?: string;
          errors?: string;
          exitCode?: number;
        };
      };
      if (maybe?.response) {
        resStatus = maybe.response.httpStatusCode && maybe.response.httpStatusCode >= 400 ? maybe.response.httpStatusCode : 500;
        resHeaders = maybe.response.headers ?? {};
        resText = maybe.response.text ?? "";
        resStderr = maybe.response.errors ?? "";
        resExitCode = maybe.response.exitCode ?? 255;
      } else {
        resStatus = 500;
        resStderr = err instanceof Error ? err.message : "Nieznany błąd wykonania PHP.";
        resExitCode = 255;
      }
      hasFatal = true;
    }

    finalStatus = resStatus;
    finalHeaders = resHeaders;
    cookies = parseSetCookies(finalHeaders, cookies);
    finalHtml = resText;

    const parsedErr = extractPhpErrors(resStderr, finalHtml);
    if (parsedErr.errors.length > 0) {
      allErrors = [...allErrors, ...parsedErr.errors];
    }
    if (parsedErr.hasFatal || resExitCode !== 0 || finalStatus >= 500) {
      hasFatal = true;
    }

    const location = findHeaderValue(finalHeaders, "location");
    if (followRedirects && location && finalStatus >= 300 && finalStatus < 400) {
      const target = resolveRedirectTarget(location, currentEntry, req.files);
      if (target) {
        redirected = true;
        currentEntry = target.entry;
        currentQuery = target.query;
        // Post/Redirect/Get — przekierowanie przełącza na GET bez ponownego POST
        currentMethod = "GET";
        currentPostFields = undefined;
        continue;
      }
    }
    break;
  }

  // 5. Opcjonalna inspekcja schematu bazy lub zapytanie weryfikujące stan bazy
  let schema: SqlSchemaTable[] | undefined;
  let verify: SqlStatementOutcome | undefined;

  if (req.inspectSchema === true || (req.verifySql && req.verifySql.trim().length > 0)) {
    let translatedVerify = "";
    const verifyOriginal = req.verifySql?.trim() ?? "";
    if (verifyOriginal.length > 0) {
      const stmts = splitSqlStatements(verifyOriginal);
      const lastRaw = stmts[stmts.length - 1] ?? verifyOriginal;
      const tr = translateMysqlStatement(lastRaw);
      translatedVerify = tr.kind === "sql" ? tr.sql : lastRaw;
    }

    php.writeFile(
      INSPECT_REQ_JSON,
      JSON.stringify({
        inspectSchema: req.inspectSchema === true,
        verifySql: translatedVerify,
        verifyOriginal,
      }),
    );

    const inspectRes = await php.run({ scriptPath: INSPECT_DB_PATH, method: "GET" });
    try {
      const parsed = JSON.parse(inspectRes.text) as {
        schema?: SqlSchemaTable[] | null;
        verify?: SqlStatementOutcome | null;
      };
      if (Array.isArray(parsed.schema)) schema = parsed.schema;
      if (parsed.verify) verify = parsed.verify;
    } catch {
      if (verifyOriginal.length > 0) {
        verify = {
          index: 1,
          sql: verifyOriginal,
          ok: false,
          error: "Nie udało się odczytać stanu bazy po wykonaniu skryptu PHP.",
        };
      }
    }
  }

  return {
    ok: !hasFatal && finalStatus < 500,
    status: finalStatus,
    html: finalHtml,
    errors: [...new Set(allErrors)],
    headers: finalHeaders,
    cookies,
    finalEntry: currentEntry,
    finalQuery: currentQuery,
    redirected,
    ...(schema !== undefined ? { schema } : {}),
    ...(verify !== undefined ? { verify } : {}),
    backend: "browser-wasm",
    durationMs: Date.now() - started,
  };
}
