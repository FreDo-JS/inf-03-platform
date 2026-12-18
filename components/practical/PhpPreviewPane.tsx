"use client";

import { useCallback, useEffect, useId, useMemo, useRef, useState } from "react";
import type { PhpHttpMethod, SqlCell, SqlSchemaTable } from "@/lib/practical/executor";
import { getPhpExecutor } from "@/lib/practical/phpExecutor";
import { enforceTaskSchemaFiles } from "@/lib/practical/phpTests";
import {
  SANDBOX_URL,
  buildPreviewDocument,
  isPreviewMessage,
  previewablePages,
  writeToSandbox,
} from "@/lib/practical/preview";
import type { ProjectFile } from "@/types/practical";
import { Database, RotateCcw } from "lucide-react";

type ConsoleEntry = { id: number; level: "log" | "info" | "warn" | "error"; text: string; at: string };

type Props = {
  files: ProjectFile[];
  revision: number;
  /** wzorcowe pliki zadania — chronią baza.sql przed podmianą przez ucznia */
  taskFiles?: ProjectFile[];
};

const MAX_FORM_FIELDS = 200;
const MAX_FORM_TOTAL_CHARS = 50_000;
const FORM_THROTTLE_MS = 150;

function sanitizeFormFields(raw: unknown): Array<[string, string]> {
  if (!Array.isArray(raw)) return [];
  const out: Array<[string, string]> = [];
  let totalChars = 0;
  for (const item of raw) {
    if (out.length >= MAX_FORM_FIELDS) break;
    if (!Array.isArray(item) || item.length !== 2) continue;
    const [k, v] = item;
    if (typeof k !== "string" || typeof v !== "string") continue;
    if (totalChars + k.length + v.length > MAX_FORM_TOTAL_CHARS) break;
    totalChars += k.length + v.length;
    out.push([k, v]);
  }
  return out;
}

const LEVEL_STYLE: Record<ConsoleEntry["level"], string> = {
  log: "text-fg/80",
  info: "text-accent2",
  warn: "text-warn",
  error: "text-danger",
};

function formatCell(cell: SqlCell): string {
  return cell === null ? "NULL" : String(cell);
}

export function PhpPreviewPane({ files, revision, taskFiles }: Props) {
  const effectiveFiles = useMemo(() => enforceTaskSchemaFiles(files, taskFiles), [files, taskFiles]);
  const frameId = useId();
  const frameRef = useRef<HTMLIFrameElement>(null);
  const pages = useMemo(() => {
    const all = previewablePages(effectiveFiles);
    // W zadaniach PHP pokazujemy pliki .php przed .html (np. index.php jako pierwszy)
    return [...all].sort((a, b) => Number(b.endsWith(".php")) - Number(a.endsWith(".php")));
  }, [effectiveFiles]);
  const hasSqlSeed = useMemo(() => effectiveFiles.some((f) => f.name.toLowerCase().endsWith(".sql")), [effectiveFiles]);

  const [page, setPage] = useState<string>(() => pages[0] ?? "");
  const [viewTab, setViewTab] = useState<"page" | "db">("page");
  const [runId, setRunId] = useState(0);
  const [hasRun, setHasRun] = useState(false);
  const [running, setRunning] = useState(false);
  const [statusLabel, setStatusLabel] = useState<string>("");
  const [missing, setMissing] = useState<string[]>([]);
  const [entries, setEntries] = useState<ConsoleEntry[]>([]);
  const [consoleOpen, setConsoleOpen] = useState(false);
  const [schema, setSchema] = useState<SqlSchemaTable[]>([]);
  const [staleRevision, setStaleRevision] = useState<number | null>(null);

  const pendingHtml = useRef<string | null>(null);
  const cookiesRef = useRef<Record<string, string>>({});
  const activeRunToken = useRef(0);
  const runningRef = useRef(false);
  const lastInteractiveAt = useRef(0);
  const nextId = useRef(0);

  useEffect(() => {
    if (pages.length > 0 && !pages.includes(page)) setPage(pages[0] ?? "");
  }, [pages, page]);

  const pushEntries = useCallback((items: Array<{ level: ConsoleEntry["level"]; text: string }>) => {
    if (items.length === 0) return;
    const at = new Date().toLocaleTimeString("pl-PL");
    setEntries((prev) => [
      ...prev.slice(-199),
      ...items.map((item) => ({ id: nextId.current++, level: item.level, text: item.text, at })),
    ]);
    if (items.some((i) => i.level === "error")) setConsoleOpen(true);
  }, []);

  const execute = useCallback(
    async (opts: {
      entry?: string;
      method?: PhpHttpMethod;
      query?: string;
      postFields?: ReadonlyArray<readonly [string, string]>;
      resetDb?: boolean;
      resetSession?: boolean;
      clearConsole?: boolean;
    }) => {
      const targetEntry = opts.entry ?? page;
      if (!targetEntry) return;
      const token = ++activeRunToken.current;
      const method = opts.method ?? "GET";
      const query = opts.query ?? "";
      const resetDb = opts.resetDb ?? false;
      const resetSession = opts.resetSession ?? false;

      if (resetSession) cookiesRef.current = {};
      if (opts.clearConsole) setEntries([]);
      runningRef.current = true;
      setRunning(true);

      const res = await getPhpExecutor().run({
        files: effectiveFiles,
        entry: targetEntry,
        method,
        query,
        postFields: opts.postFields,
        cookies: cookiesRef.current,
        resetDb,
        resetSession,
        followRedirects: true,
        inspectSchema: hasSqlSeed,
      });

      if (token !== activeRunToken.current) return;
      runningRef.current = false;
      setRunning(false);
      cookiesRef.current = res.cookies;
      if (res.schema) setSchema(res.schema);
      setPage(res.finalEntry);

      const reqDesc = `${method} ${targetEntry}${query ? `?${query}` : ""}`;
      const finalDesc = res.redirected
        ? `${reqDesc} → ${res.finalEntry}${res.finalQuery ? `?${res.finalQuery}` : ""}`
        : reqDesc;
      setStatusLabel(`${finalDesc} · HTTP ${res.status} (${res.durationMs} ms)`);

      if (res.errors.length > 0) {
        pushEntries(res.errors.map((e) => ({ level: res.ok ? "warn" : "error", text: `PHP: ${e}` })));
      }

      const htmlToRender =
        res.html.trim().length > 0
          ? res.html
          : !res.ok
            ? `<!DOCTYPE html><html lang="pl"><body style="font-family:monospace;padding:1rem;color:#b91c1c;background:#fef2f2"><h3>Błąd wykonania PHP (${res.finalEntry})</h3><pre>${res.errors.join("\n").replace(/[<>&]/g, (c) => ({ "<": "&lt;", ">": "&gt;", "&": "&amp;" })[c] ?? c)}</pre></body></html>`
            : "<!DOCTYPE html><html lang=\"pl\"><body style=\"font-family:sans-serif;padding:1rem;color:#64748b\">Skrypt nie wygenerował żadnej treści HTML.</body></html>";

      const built = buildPreviewDocument(effectiveFiles, res.finalEntry, {
        frameId,
        overrideHtml: htmlToRender,
        enableFormBridge: true,
      });
      pendingHtml.current = built.html;
      setMissing(built.missing);
      setHasRun(true);
      setRunId((n) => n + 1);
      setStaleRevision(null);
    },
    [effectiveFiles, page, hasSqlSeed, frameId, pushEntries],
  );

  useEffect(() => {
    if (revision > 0) setStaleRevision(revision);
  }, [revision]);

  // Obsługa wiadomości z iframe: konsola JS, kliknięcie linku (?query) i wysłanie formularza GET/POST
  useEffect(() => {
    const onMessage = (event: MessageEvent) => {
      const frameWindow = frameRef.current?.contentWindow ?? null;
      if (!isPreviewMessage(event, frameWindow, frameId)) return;
      const data = event.data;

      if (data.type === "sandbox-ready") {
        const html = pendingHtml.current;
        if (html !== null) writeToSandbox(frameRef.current, html);
      } else if (data.type === "console") {
        const level =
          data.level === "error" || data.level === "warn" || data.level === "info" ? data.level : "log";
        pushEntries([{ level, text: String(data.text ?? "").slice(0, 2000) }]);
      } else if (data.type === "navigate" && typeof data.page === "string") {
        const now = Date.now();
        if (runningRef.current || now - lastInteractiveAt.current < FORM_THROTTLE_MS) return;
        if (pages.includes(data.page)) {
          lastInteractiveAt.current = now;
          void execute({
            entry: data.page,
            method: "GET",
            query: typeof data.query === "string" ? data.query.slice(0, 4096) : "",
            resetDb: false,
            resetSession: false,
          });
        }
      } else if (data.type === "form-submit") {
        const now = Date.now();
        if (runningRef.current || now - lastInteractiveAt.current < FORM_THROTTLE_MS) return;
        lastInteractiveAt.current = now;
        const target = typeof data.action === "string" && pages.includes(data.action) ? data.action : page;
        const fields = sanitizeFormFields(data.fields);
        const safeQuery = typeof data.query === "string" ? data.query.slice(0, 4096) : "";
        if (data.method === "GET") {
          const params = new URLSearchParams(safeQuery);
          for (const [k, v] of fields) params.append(k, v);
          void execute({
            entry: target,
            method: "GET",
            query: params.toString(),
            resetDb: false,
            resetSession: false,
          });
        } else {
          void execute({
            entry: target,
            method: "POST",
            query: safeQuery,
            postFields: fields,
            resetDb: false,
            resetSession: false,
          });
        }
      }
    };
    window.addEventListener("message", onMessage);
    return () => window.removeEventListener("message", onMessage);
  }, [frameId, pages, page, execute, pushEntries]);

  const errorCount = entries.filter((e) => e.level === "error").length;

  return (
    <div className="flex h-full min-h-0 flex-col">
      <div className="flex flex-wrap items-center gap-2 border-b border-white/[0.07] bg-panel/60 px-3 py-2">
        <button
          type="button"
          className="btn-primary btn-sm"
          disabled={running || !page}
          onClick={() => void execute({ entry: page, method: "GET", resetDb: !hasRun, resetSession: !hasRun, clearConsole: true })}
          title="Uruchom skrypt PHP"
        >
          {running ? "Wykonywanie…" : "▶ Uruchom PHP"}
        </button>

        <select
          className="input w-auto py-1 text-xs"
          value={page}
          onChange={(e) => {
            const next = e.target.value;
            setPage(next);
            void execute({ entry: next, method: "GET", resetDb: !hasRun, resetSession: !hasRun });
          }}
          aria-label="Plik startowy PHP"
        >
          {pages.length === 0 && <option value="">brak plików .php / .html</option>}
          {pages.map((p) => (
            <option key={p} value={p}>
              {p}
            </option>
          ))}
        </select>

        {hasRun && (
          <button
            type="button"
            className="btn-ghost btn-sm"
            disabled={running}
            onClick={() => void execute({ entry: page, method: "GET", resetDb: true, resetSession: true, clearConsole: true })}
            title="Przywróć początkowy stan bazy z baza.sql i wyczyść $_SESSION"
          >
            <RotateCcw size={13} aria-hidden /> Resetuj bazę
          </button>
        )}

        {hasSqlSeed && (
          <div className="flex rounded-lg border border-white/[0.08] bg-bg/50 p-0.5 text-xs">
            <button
              type="button"
              onClick={() => setViewTab("page")}
              className={`rounded-md px-2.5 py-1 transition ${
                viewTab === "page" ? "bg-accent/15 text-accent" : "text-muted hover:text-fg"
              }`}
            >
              Strona
            </button>
            <button
              type="button"
              onClick={() => setViewTab("db")}
              className={`flex items-center gap-1 rounded-md px-2.5 py-1 transition ${
                viewTab === "db" ? "bg-accent/15 text-accent" : "text-muted hover:text-fg"
              }`}
            >
              <Database size={12} aria-hidden /> Stan bazy{schema.length > 0 ? ` (${schema.length})` : ""}
            </button>
          </div>
        )}

        {staleRevision !== null && hasRun && <span className="chip border-warn/50 text-warn">zmiany nieodświeżone</span>}

        <button
          type="button"
          className={`btn-ghost btn-sm ml-auto ${errorCount > 0 ? "border-danger/50 text-danger" : ""}`}
          onClick={() => setConsoleOpen((o) => !o)}
        >
          Konsola PHP{errorCount > 0 ? ` (${errorCount})` : ""} {consoleOpen ? "▾" : "▴"}
        </button>
      </div>

      {statusLabel && (
        <div className="flex flex-wrap items-center justify-between gap-2 border-b border-white/[0.05] bg-bg/60 px-3 py-1 font-mono text-[11px] text-muted">
          <span>{statusLabel}</span>
          <span>PHP 8.3 · mysqli (WASM)</span>
        </div>
      )}

      {missing.length > 0 && (
        <p className="border-b border-warn/30 bg-warn/10 px-3 py-1.5 text-xs text-warn">
          Brak plików w projekcie: {missing.join(", ")}
        </p>
      )}

      <div className="relative min-h-0 flex-1 bg-white">
        {viewTab === "db" ? (
          <div className="h-full overflow-y-auto bg-bg p-3 text-sm">
            {schema.length === 0 ? (
              <p className="text-muted">
                Uruchom najpierw skrypt PHP, aby załadować i podejrzeć aktualne tabele bazy.
              </p>
            ) : (
              <div className="space-y-4">
                {schema.map((tbl) => (
                  <section key={tbl.name} className="rounded-xl border border-white/[0.08] bg-panel/40 p-3">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <h4 className="font-mono text-sm font-semibold text-accent">{tbl.name}</h4>
                      <span className="text-xs text-muted">{tbl.rowCount} wierszy</span>
                    </div>
                    <div className="mt-2 flex flex-wrap gap-1.5">
                      {tbl.columns.map((c) => (
                        <span key={c.name} className="chip font-mono text-[11px]">
                          {c.pk && <span className="mr-1 text-accent">PK</span>}
                          {c.name}
                          <span className="ml-1 text-muted">{c.type}</span>
                          {c.notNull && !c.pk && <span className="ml-1 text-warn">NN</span>}
                        </span>
                      ))}
                    </div>
                    {tbl.sampleRows.length > 0 && (
                      <div className="mt-2.5 overflow-x-auto rounded-lg border border-white/[0.06]">
                        <table className="w-full border-collapse text-left font-mono text-xs">
                          <thead className="bg-white/[0.04] text-muted">
                            <tr>
                              {tbl.columns.map((c) => (
                                <th key={c.name} className="border-b border-white/[0.06] px-2.5 py-1.5 font-medium">
                                  {c.name}
                                </th>
                              ))}
                            </tr>
                          </thead>
                          <tbody>
                            {tbl.sampleRows.map((row, rIdx) => (
                              <tr key={rIdx} className="border-b border-white/[0.04] last:border-0">
                                {row.map((cell, cIdx) => (
                                  <td key={cIdx} className="px-2.5 py-1 text-fg/90">
                                    {cell === null ? <span className="italic text-muted">NULL</span> : formatCell(cell)}
                                  </td>
                                ))}
                              </tr>
                            ))}
                          </tbody>
                        </table>
                      </div>
                    )}
                  </section>
                ))}
              </div>
            )}
          </div>
        ) : !hasRun ? (
          <div className="flex h-full flex-col items-center justify-center gap-2 bg-bg p-4 text-center text-sm text-muted">
            <p>{running ? "Ładowanie silnika PHP 8.3 (WASM) i uruchamianie skryptu…" : "Kliknij „Uruchom PHP”, aby wykonać skrypt i zobaczyć stronę."}</p>
            <p className="text-xs opacity-75">
              Obsługiwane są formularze GET/POST, sesje PHP oraz funkcje <code>mysqli_*</code> na lokalnej bazie z <code>baza.sql</code>.
            </p>
          </div>
        ) : (
          <iframe
            key={runId}
            ref={frameRef}
            title="Podgląd PHP"
            className="h-full w-full border-0 bg-white"
            src={SANDBOX_URL}
          />
        )}
      </div>

      {consoleOpen && (
        <div className="max-h-48 min-h-[6rem] overflow-y-auto border-t border-white/[0.07] bg-bg/90 p-2 font-mono text-xs">
          {entries.length === 0 ? (
            <p className="text-muted">Konsola jest pusta.</p>
          ) : (
            <ul className="space-y-0.5">
              {entries.map((e) => (
                <li key={e.id} className={LEVEL_STYLE[e.level]}>
                  <span className="mr-2 text-muted/60">{e.at}</span>
                  <span className="whitespace-pre-wrap break-words">{e.text}</span>
                </li>
              ))}
            </ul>
          )}
        </div>
      )}
    </div>
  );
}
