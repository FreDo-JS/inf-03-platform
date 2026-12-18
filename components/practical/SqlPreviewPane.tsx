"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import { Check, Database, Play, Table2, X } from "lucide-react";
import type { SqlRunResult, SqlSchemaTable } from "@/lib/practical/executor";
import { getSqlExecutor } from "@/lib/practical/sqlExecutor";
import type { ProjectFile } from "@/types/practical";

type Props = {
  files: ProjectFile[];
  /** wersja plików — zmiana oznacza „jest co odświeżyć” */
  revision: number;
  /** wzorcowe pliki zadania — baza startowa (baza.sql) jest brana wyłącznie stąd */
  taskFiles?: ProjectFile[];
};

const isSchemaFileName = (name: string) => {
  const lower = name.toLowerCase();
  return lower === "baza.sql" || lower === "schema.sql" || lower.includes("baza") || lower.includes("schema");
};

const isSqlLike = (name: string) => /\.(sql|txt)$/i.test(name);

function formatCell(v: string | number | null): string {
  if (v === null) return "NULL";
  return String(v);
}

export function SqlPreviewPane({ files, revision, taskFiles }: Props) {
  const schemaFile = useMemo(() => {
    const source = taskFiles && taskFiles.length > 0 ? taskFiles : files;
    return source.find((f) => isSchemaFileName(f.name) && f.name.toLowerCase().endsWith(".sql")) ?? null;
  }, [files, taskFiles]);

  const queryFiles = useMemo(() => {
    const candidates = files.filter((f) => isSqlLike(f.name) && f.name !== schemaFile?.name);
    if (candidates.length > 0) return candidates;
    return files.filter((f) => isSqlLike(f.name));
  }, [files, schemaFile]);

  const [selectedFile, setSelectedFile] = useState<string>(() => queryFiles[0]?.name ?? "");
  const [tab, setTab] = useState<"results" | "schema">("results");
  const [autoRun, setAutoRun] = useState(false);
  const [running, setRunning] = useState(false);
  const [result, setResult] = useState<SqlRunResult | null>(null);
  const [initialSchema, setInitialSchema] = useState<SqlSchemaTable[]>([]);
  const [schemaLoadError, setSchemaLoadError] = useState<string | null>(null);
  const [staleRevision, setStaleRevision] = useState<number | null>(null);

  useEffect(() => {
    if (queryFiles.length > 0 && !queryFiles.some((f) => f.name === selectedFile)) {
      setSelectedFile(queryFiles[0]?.name ?? "");
    }
  }, [queryFiles, selectedFile]);

  const schemaSql = schemaFile?.content ?? "";
  const activeQueryContent = useMemo(
    () => files.find((f) => f.name === selectedFile)?.content ?? "",
    [files, selectedFile],
  );

  // Ładujemy podgląd schematu bazy startowej od razu wyłącznie z zaufanych plików zadania
  // (w podglądzie pracy bez taskFiles użytkownik uruchamia zapytanie świadomie przyciskiem).
  useEffect(() => {
    if (!schemaSql.trim() || !taskFiles || taskFiles.length === 0) {
      setInitialSchema([]);
      setSchemaLoadError(null);
      return;
    }
    let cancelled = false;
    void getSqlExecutor()
      .run({ schemaSql, querySql: "" })
      .then((res) => {
        if (cancelled) return;
        setInitialSchema(res.schema);
        setSchemaLoadError(res.schemaError ?? null);
      });
    return () => {
      cancelled = true;
    };
  }, [schemaSql, taskFiles]);

  const run = useCallback(async () => {
    if (running) return;
    setRunning(true);
    try {
      const res = await getSqlExecutor().run({
        schemaSql,
        querySql: activeQueryContent,
      });
      setResult(res);
      setStaleRevision(null);
      setTab("results");
    } finally {
      setRunning(false);
    }
  }, [running, schemaSql, activeQueryContent]);

  useEffect(() => {
    if (revision === 0) return;
    if (autoRun) {
      const t = window.setTimeout(() => void run(), 450);
      return () => window.clearTimeout(t);
    }
    setStaleRevision(revision);
    return undefined;
  }, [revision, autoRun, run]);

  const schemaToShow = result && result.schema.length > 0 ? result.schema : initialSchema;
  const errorCount = result ? result.statements.filter((s) => !s.ok).length + (result.schemaError ? 1 : 0) : 0;

  return (
    <div className="flex h-full min-h-0 flex-col bg-bg">
      <div className="flex flex-wrap items-center gap-2 border-b border-white/[0.07] bg-panel/60 px-3 py-2">
        <button
          type="button"
          className="btn-primary btn-sm"
          onClick={() => void run()}
          disabled={running || !selectedFile}
          title="Uruchom zapytania z wybranego pliku"
        >
          <Play size={13} aria-hidden /> {running ? "Wykonywanie…" : "Wykonaj SQL"}
        </button>

        <label className="flex items-center gap-1.5 text-xs text-muted">
          <input
            type="checkbox"
            className="h-3.5 w-3.5 accent-[#2de2c1]"
            checked={autoRun}
            onChange={(e) => setAutoRun(e.target.checked)}
          />
          auto
        </label>

        <select
          className="input w-auto py-1 font-mono text-xs"
          value={selectedFile}
          onChange={(e) => setSelectedFile(e.target.value)}
          aria-label="Plik z zapytaniami SQL"
        >
          {queryFiles.length === 0 && <option value="">brak plików .sql</option>}
          {queryFiles.map((f) => (
            <option key={f.name} value={f.name}>
              {f.name}
            </option>
          ))}
        </select>

        <div role="tablist" aria-label="Widok SQL" className="flex gap-1 rounded-lg border border-white/[0.07] bg-bg/60 p-0.5">
          <button
            type="button"
            role="tab"
            aria-selected={tab === "results"}
            onClick={() => setTab("results")}
            className={`flex items-center gap-1 rounded-md px-2.5 py-1 text-xs transition ${
              tab === "results" ? "bg-accent/15 text-accent" : "text-muted hover:text-fg"
            }`}
          >
            <Table2 size={13} aria-hidden />
            Wyniki{result ? ` (${result.statements.length})` : ""}
            {errorCount > 0 && <span className="ml-1 text-danger">· {errorCount} bł.</span>}
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={tab === "schema"}
            onClick={() => setTab("schema")}
            className={`flex items-center gap-1 rounded-md px-2.5 py-1 text-xs transition ${
              tab === "schema" ? "bg-accent/15 text-accent" : "text-muted hover:text-fg"
            }`}
          >
            <Database size={13} aria-hidden />
            Schemat bazy ({schemaToShow.length})
          </button>
        </div>

        {staleRevision !== null && result && <span className="chip border-warn/50 text-warn">zmiany nieodświeżone</span>}

        <span
          className="chip ml-auto font-mono text-[11px]"
          title="Silnik bazy danych: SQLite w WebAssembly z obsługą dialektu MySQL/MariaDB"
        >
          {result?.backend === "docker-remote" ? "SQL · Docker" : "SQL · WASM"}
          {result ? ` · ${result.durationMs} ms` : ""}
        </span>
      </div>

      <div className="min-h-0 flex-1 overflow-y-auto p-3">
        {tab === "schema" ? (
          schemaLoadError ? (
            <p className="alert-error text-xs">{schemaLoadError}</p>
          ) : schemaToShow.length === 0 ? (
            <p className="text-sm text-muted">
              Brak tabel w bazie startowej{schemaFile ? ` (${schemaFile.name})` : ""}.
            </p>
          ) : (
            <div className="space-y-4">
              {schemaFile && (
                <p className="text-xs text-muted">
                  Źródło bazy startowej: <code className="font-mono text-fg">{schemaFile.name}</code>
                  {result ? " (stan po ostatnim wykonaniu skryptu)" : " (stan początkowy)"}
                </p>
              )}
              {schemaToShow.map((tbl) => (
                <section key={tbl.name} className="rounded-xl border border-white/[0.08] bg-panel/40 p-3">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <h4 className="font-mono text-sm font-semibold text-accent">{tbl.name}</h4>
                    <span className="chip text-xs">{tbl.rowCount} wierszy</span>
                  </div>
                  <div className="mt-2 flex flex-wrap gap-1.5">
                    {tbl.columns.map((col) => (
                      <span
                        key={col.name}
                        className="rounded-md border border-white/[0.08] bg-bg/70 px-2 py-0.5 font-mono text-xs"
                      >
                        <span className="text-fg">{col.name}</span>
                        {col.type && <span className="ml-1 text-muted">{col.type}</span>}
                        {col.pk && <span className="ml-1 text-accent">PK</span>}
                        {col.notNull && !col.pk && <span className="ml-1 text-muted/70">NN</span>}
                      </span>
                    ))}
                  </div>
                  {tbl.sampleRows.length > 0 && (
                    <div className="mt-2.5 overflow-x-auto rounded-lg border border-white/[0.07]">
                      <table className="w-full border-collapse text-left font-mono text-xs">
                        <thead>
                          <tr className="border-b border-white/[0.07] bg-panel/80 text-muted">
                            {tbl.columns.map((col) => (
                              <th key={col.name} className="whitespace-nowrap px-2.5 py-1.5 font-medium">
                                {col.name}
                              </th>
                            ))}
                          </tr>
                        </thead>
                        <tbody>
                          {tbl.sampleRows.map((row, rIdx) => (
                            <tr key={rIdx} className="border-b border-white/[0.04] last:border-0">
                              {row.map((cell, cIdx) => (
                                <td
                                  key={cIdx}
                                  className={`whitespace-nowrap px-2.5 py-1 ${cell === null ? "italic text-muted/60" : "text-fg/90"}`}
                                >
                                  {formatCell(cell)}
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
          )
        ) : !result ? (
          <div className="flex h-full flex-col items-center justify-center gap-2 text-center text-sm text-muted">
            <p>Kliknij „Wykonaj SQL”, aby uruchomić zapytania z pliku {selectedFile || "kwerendy.sql"}.</p>
            {schemaToShow.length > 0 && (
              <button type="button" className="btn-ghost btn-sm" onClick={() => setTab("schema")}>
                <Database size={13} aria-hidden /> Podejrzyj schemat bazy ({schemaToShow.length} tabele)
              </button>
            )}
          </div>
        ) : result.schemaError ? (
          <p className="alert-error text-xs">{result.schemaError}</p>
        ) : result.statements.length === 0 ? (
          <p className="text-sm text-muted">
            Plik <code className="font-mono">{selectedFile}</code> nie zawiera jeszcze żadnych zapytań SQL (same komentarze lub pusty).
          </p>
        ) : (
          <div className="space-y-3">
            {result.statements.map((stmt) => (
              <article
                key={stmt.index}
                className={`rounded-xl border p-3 ${
                  stmt.ok ? "border-white/[0.08] bg-panel/40" : "border-danger/50 bg-danger/5"
                }`}
              >
                <div className="flex flex-wrap items-center gap-2">
                  <span className={stmt.ok ? "text-accent" : "text-danger"}>
                    {stmt.ok ? <Check size={14} aria-hidden /> : <X size={14} aria-hidden />}
                  </span>
                  <span className="font-mono text-xs font-semibold text-fg">Zapytanie #{stmt.index}</span>
                  <code className="min-w-0 flex-1 truncate font-mono text-xs text-muted">
                    {stmt.sql.replace(/\s+/g, " ").trim()}
                  </code>
                  {stmt.table && <span className="chip text-xs">{stmt.table.rows.length} wierszy</span>}
                  {stmt.rowsAffected !== undefined && (
                    <span className="chip text-xs">zmieniono: {stmt.rowsAffected}</span>
                  )}
                </div>

                {stmt.error && (
                  <p className="mt-2 rounded-lg border border-danger/30 bg-danger/10 px-2.5 py-1.5 font-mono text-xs text-danger">
                    {stmt.error}
                  </p>
                )}

                {stmt.note && (
                  <p className="mt-2 rounded-lg border border-accent/25 bg-accent/5 px-2.5 py-1.5 text-xs text-accent">
                    {stmt.note}
                  </p>
                )}

                {stmt.table && (
                  <div className="mt-2.5 overflow-x-auto rounded-lg border border-white/[0.07]">
                    {stmt.table.rows.length === 0 ? (
                      <p className="px-3 py-2 text-xs text-muted">Zapytanie nie zwróciło żadnego wiersza.</p>
                    ) : (
                      <table className="w-full border-collapse text-left font-mono text-xs">
                        <thead>
                          <tr className="border-b border-white/[0.07] bg-panel/80 text-muted">
                            {stmt.table.columns.map((col, idx) => (
                              <th key={`${col}-${idx}`} className="whitespace-nowrap px-2.5 py-1.5 font-medium">
                                {col}
                              </th>
                            ))}
                          </tr>
                        </thead>
                        <tbody>
                          {stmt.table.rows.map((row, rIdx) => (
                            <tr key={rIdx} className="border-b border-white/[0.04] last:border-0 hover:bg-white/[0.02]">
                              {row.map((cell, cIdx) => (
                                <td
                                  key={cIdx}
                                  className={`whitespace-nowrap px-2.5 py-1 ${cell === null ? "italic text-muted/60" : "text-fg"}`}
                                >
                                  {formatCell(cell)}
                                </td>
                              ))}
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    )}
                  </div>
                )}
              </article>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
