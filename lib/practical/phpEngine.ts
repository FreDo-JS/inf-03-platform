// Rdzeń wykonania projektów PHP (PHP 8.3 WASM + nakładka mysqli nad SQLite3).
//
// Moduł nie zależy od DOM ani od Next.js: ten sam kod działa w Web Workerze
// w przeglądarce (public/vendor/php-worker.js) oraz w testach automatycznych w Node.

import { setPhpIniEntries, type PHP } from "@php-wasm/universal";
import type { SqlJsStatic } from "sql.js";
import type {
  PhpRunRequest,
  PhpRunResult,
  SqlSchemaTable,
  SqlStatementOutcome,
} from "@/lib/practical/executor";
import {
  PHP_DATA_DIR,
  PHP_DB_PATH,
  PHP_MYSQLI_SHIM,
  PHP_SESSIONS_DIR,
  PHP_WORKSPACE_DIR,
} from "@/lib/practical/phpMysqliShim";
import { createSqliteBufferFromSchema, inspectSqliteBuffer } from "@/lib/practical/sqlEngine";
import type { ProjectFile } from "@/types/practical";

const SAFE_FILE_RE = /^[A-Za-z0-9_-]{1,40}\.(html|css|js|jsx|php|sql|txt)$/;
const MAX_REDIRECTS = 5;
const MAX_HTML_CHARS = 2 * 1024 * 1024;

const TEBBY_DIR = "/tebby";
const SHIM_PATH = `${TEBBY_DIR}/mysqli_shim.php`;
const ERROR_LOG_PATH = `${TEBBY_DIR}/php_errors.log`;

/** Pamiętamy, które instancje PHP mają już skonfigurowany auto_prepend_file i php.ini. */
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
 * Konfiguruje świeżą instancję PHP: katalogi, nakładkę mysqli, izolację open_basedir
 * i wpisy php.ini (wyłączony OPcache, brak wrapperów sieciowych, błędy wyłącznie do logu).
 */
export async function preparePhpRuntime(php: PHP): Promise<void> {
  ensureDir(php, PHP_WORKSPACE_DIR);
  ensureDir(php, TEBBY_DIR);
  ensureDir(php, PHP_DATA_DIR);
  ensureDir(php, PHP_SESSIONS_DIR);

  // Zawsze odtwarzamy czystą nakładkę przed uruchomieniem — nawet jeśli poprzedni
  // skrypt próbował ją nadpisać, kolejny zawsze dostaje niezmienioną kopię.
  php.writeFile(SHIM_PATH, PHP_MYSQLI_SHIM);

  if (initializedInstances.has(php)) return;

  await setPhpIniEntries(php, {
    auto_prepend_file: SHIM_PATH,
    open_basedir: `${PHP_WORKSPACE_DIR}:${PHP_DATA_DIR}:${PHP_SESSIONS_DIR}:${SHIM_PATH}:/tmp`,
    "opcache.enable": "0",
    "opcache.enable_cli": "0",
    allow_url_fopen: "0",
    allow_url_include: "0",
    display_errors: "0",
    display_startup_errors: "0",
    log_errors: "1",
    error_log: ERROR_LOG_PATH,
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
    .replace(/^\[[^\]]+\]\s*PHP\s+/i, "")
    .replaceAll(`${PHP_WORKSPACE_DIR}/`, "")
    .replaceAll(`${PHP_DATA_DIR}/`, "")
    .replaceAll(`${TEBBY_DIR}/`, "")
    .trim();
}

function extractPhpErrors(stderr: string, errorLog: string): { errors: string[]; hasFatal: boolean } {
  const errors: string[] = [];
  const seen = new Set<string>();
  const push = (msg: string) => {
    const cleaned = cleanPhpMessage(msg);
    if (!cleaned || seen.has(cleaned)) return;
    seen.add(cleaned);
    errors.push(cleaned);
  };

  for (const source of [stderr, errorLog]) {
    if (source.trim().length === 0) continue;
    for (const line of source.split(/\r?\n/)) {
      if (line.trim().length > 0) push(line);
    }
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
 * Wykonuje żądanie PHP w piaskownicy WASM z opcjonalną inicjalizacją bazy SQL
 * (po stronie JS w sql.js), obsługą formularzy GET/POST, ciasteczek/sesji,
 * przekierowań oraz inspekcją/weryfikacją bazy poza kodem PHP ucznia.
 */
export async function executePhpRequest(
  php: PHP,
  req: PhpRunRequest,
  sqlJs: SqlJsStatic,
): Promise<PhpRunResult> {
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

  // 3. Opcjonalna inicjalizacja bazy danych z pliku .sql w pełni po stronie JS (sql.js)
  const shouldInitDb = req.resetDb !== false || !php.fileExists(PHP_DB_PATH);
  if (shouldInitDb) {
    clearDirFiles(php, PHP_DATA_DIR);
    const schemaFile = resolvePhpSchemaFile(req.files, req.schemaFile);
    const created = createSqliteBufferFromSchema(sqlJs, schemaFile?.content ?? "");
    if (!created.ok) {
      return {
        ok: false,
        status: 500,
        html: "",
        errors: [created.error],
        headers: {},
        cookies: { ...(req.cookies ?? {}) },
        finalEntry: req.entry,
        finalQuery: normalizeQuery(req.query),
        redirected: false,
        backend: "browser-wasm",
        durationMs: Date.now() - started,
      };
    }
    php.writeFile(PHP_DB_PATH, created.bytes);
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

    // Czyścimy log błędów przed każdym wywołaniem (poza open_basedir ucznia)
    php.writeFile(ERROR_LOG_PATH, "");
    // Odtwarzamy nakładkę przed każdym przeskokiem przekierowania
    php.writeFile(SHIM_PATH, PHP_MYSQLI_SHIM);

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

    const resErrorLog = php.fileExists(ERROR_LOG_PATH) ? php.readFileAsText(ERROR_LOG_PATH) : "";

    finalStatus = resStatus;
    finalHeaders = resHeaders;
    cookies = parseSetCookies(finalHeaders, cookies);
    if (resText.length > MAX_HTML_CHARS) {
      finalHtml = resText.slice(0, MAX_HTML_CHARS);
      allErrors = [...allErrors, `Odpowiedź HTML przekroczyła limit ${Math.round(MAX_HTML_CHARS / 1024)} KB i została przycięta.`];
    } else {
      finalHtml = resText;
    }

    const parsedErr = extractPhpErrors(resStderr, resErrorLog);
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

  // 5. Opcjonalna inspekcja schematu bazy lub zapytanie weryfikujące — bezpośrednio w JS (sql.js),
  // całkowicie poza środowiskiem PHP, więc kod ucznia nie może sfałszować wyniku verifySql.
  let schema: SqlSchemaTable[] | undefined;
  let verify: SqlStatementOutcome | undefined;

  if (req.inspectSchema === true || (req.verifySql && req.verifySql.trim().length > 0)) {
    let dbBytes: Uint8Array | null = null;
    try {
      if (php.fileExists(PHP_DB_PATH)) {
        dbBytes = php.readFileAsBuffer(PHP_DB_PATH);
      }
    } catch {
      dbBytes = null;
    }
    const inspected = inspectSqliteBuffer(sqlJs, dbBytes, {
      inspectSchema: req.inspectSchema === true,
      verifySql: req.verifySql,
    });
    schema = inspected.schema;
    verify = inspected.verify;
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
