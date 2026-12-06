"use client";

import { Fragment, useCallback, useEffect, useMemo, useState } from "react";
import { ChevronDown, ChevronRight, RefreshCw, Trash2 } from "lucide-react";
import {
  QuestionReview,
  SectionBars,
  SectionCell,
} from "@/components/teoria/DiagnosticReview";
import { confirmDialog } from "@/lib/dialog";
import {
  attemptNumbers,
  levelOf,
  parseResults,
  parseSectionScores,
  parseTestWithKeys,
  percent,
  sectionAverages,
} from "@/lib/diagnostic";
import { friendlyError } from "@/lib/errors";
import { getBrowserSupabase } from "@/lib/supabase/client";
import { formatDuration } from "@/lib/tests";
import { classesOf } from "@/types/db";
import {
  DIAGNOSTIC_ATTEMPT_COLUMNS,
  DIAGNOSTIC_TEST_ID,
  type DiagnosticAttemptRow,
} from "@/types/diagnostic";

const CLASSES = classesOf("inf03");
const LIMIT = 2000;

/** Brak tabeli = migracja 048 jeszcze niewgrana (kod idzie na Vercela przed SQL-em). */
function brakTabeli(
  error: { code?: string; message?: string } | null,
): boolean {
  if (!error) return false;
  if (error.code === "42P01" || error.code === "PGRST205") return true;
  const m = (error.message ?? "").toLowerCase();
  return m.includes("does not exist") || m.includes("schema cache");
}

const dataGodzina = (iso: string) =>
  new Date(iso).toLocaleString("pl-PL", {
    day: "2-digit",
    month: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
  });

/**
 * Wyniki testu diagnostycznego z zakładki Teoria: średnie działów dla klasy (kto czego nie umie)
 * i lista podejść z rozbiciem na działy. Domyślnie liczy się tylko PIERWSZE podejście ucznia —
 * po nim zna już poprawne odpowiedzi.
 */
export function DiagnosticTab() {
  const [rows, setRows] = useState<DiagnosticAttemptRow[] | null>(null);
  const [testRow, setTestRow] = useState<
    Parameters<typeof parseTestWithKeys>[0] | null
  >(null);
  const [error, setError] = useState<string | null>(null);
  const [missing, setMissing] = useState(false);
  const [loading, setLoading] = useState(false);
  const [klasa, setKlasa] = useState<string>("wszystkie");
  const [tylkoPierwsze, setTylkoPierwsze] = useState(true);
  const [szukaj, setSzukaj] = useState("");
  const [otwarte, setOtwarte] = useState<string | null>(null);
  const [usuwanie, setUsuwanie] = useState<string | null>(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError(null);
    const supabase = getBrowserSupabase();
    const [t, a] = await Promise.all([
      supabase
        .from("diagnostic_tests")
        .select("id, title, sections, questions, keys, meta")
        .eq("id", DIAGNOSTIC_TEST_ID)
        .maybeSingle(),
      supabase
        .from("diagnostic_attempts")
        .select(DIAGNOSTIC_ATTEMPT_COLUMNS)
        .eq("test_id", DIAGNOSTIC_TEST_ID)
        .order("created_at", { ascending: false })
        .limit(LIMIT),
    ]);
    setLoading(false);
    if (brakTabeli(t.error) || brakTabeli(a.error)) {
      setMissing(true);
      setRows([]);
      return;
    }
    if (t.error || a.error) {
      setError(
        friendlyError(
          t.error ?? a.error,
          "Nie udało się pobrać wyników diagnozy.",
        ),
      );
      setRows([]);
      return;
    }
    setMissing(false);
    setTestRow(t.data);
    setRows(a.data);
  }, []);

  useEffect(() => {
    void load();
  }, [load]);

  const parsed = useMemo(
    () => (testRow ? parseTestWithKeys(testRow) : null),
    [testRow],
  );
  const numery = useMemo(() => attemptNumbers(rows ?? []), [rows]);

  const widoczne = useMemo(() => {
    const fraza = szukaj.trim().toLocaleLowerCase("pl");
    return (rows ?? []).filter(
      (r) =>
        (klasa === "wszystkie" || r.class_name === klasa) &&
        (!tylkoPierwsze || numery.get(r.id) === 1) &&
        (fraza === "" ||
          r.student_name.toLocaleLowerCase("pl").includes(fraza)),
    );
  }, [rows, klasa, tylkoPierwsze, szukaj, numery]);

  const sekcje = useMemo(() => parsed?.test.sections ?? [], [parsed]);
  const srednie = useMemo(
    () =>
      sectionAverages(
        sekcje,
        widoczne.map((r) => parseSectionScores(r.breakdown)),
      ),
    [sekcje, widoczne],
  );
  const sredniWynik = widoczne.length
    ? Math.round(
        widoczne.reduce((s, r) => s + percent(r.score, r.total), 0) /
          widoczne.length,
      )
    : 0;

  const usun = async (r: DiagnosticAttemptRow) => {
    if (
      !(await confirmDialog({
        title: "Usunąć podejście?",
        message: `${r.student_name} (${r.class_name}), ${dataGodzina(r.created_at)}, wynik ${r.score}/${r.total}. Tego nie da się cofnąć.`,
        confirmLabel: "Usuń",
        tone: "danger",
      }))
    )
      return;
    setUsuwanie(r.id);
    const { error: e } = await getBrowserSupabase()
      .from("diagnostic_attempts")
      .delete()
      .eq("id", r.id);
    setUsuwanie(null);
    if (e) {
      setError(friendlyError(e, "Nie udało się usunąć podejścia."));
      return;
    }
    setRows((prev) => (prev ?? []).filter((x) => x.id !== r.id));
  };

  if (missing) {
    return (
      <div className="alert-warn text-sm">
        Brakuje migracji <code>048_test_diagnostyczny.sql</code> i{" "}
        <code>049_test_diagnostyczny_inf03.sql</code> — wklej je w SQL Editorze
        Supabase, a test pojawi się uczniom w zakładce Teoria.
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <h2 className="text-lg font-semibold">Diagnoza INF.03</h2>
          <p className="mt-1 max-w-2xl text-sm text-muted">
            Wyniki testu diagnostycznego z zakładki Teoria. Uczeń po oddaniu
            widzi poprawne odpowiedzi, więc prawdziwą diagnozą jest jego{" "}
            <strong>pierwsze podejście</strong>.
          </p>
        </div>
        <button
          type="button"
          className="btn-ghost btn-sm"
          onClick={() => void load()}
          disabled={loading}
        >
          <RefreshCw
            size={14}
            aria-hidden
            className={loading ? "animate-spin" : ""}
          />{" "}
          Odśwież
        </button>
      </div>

      {error && (
        <p className="alert-error text-sm" role="alert">
          {error}
        </p>
      )}

      <div className="card flex flex-wrap items-center gap-3 p-4">
        <div className="flex flex-wrap gap-1" role="group" aria-label="Klasa">
          {["wszystkie", ...CLASSES].map((k) => (
            <button
              key={k}
              type="button"
              className={`btn-sm ${klasa === k ? "btn-primary" : "btn-ghost"}`}
              aria-pressed={klasa === k}
              onClick={() => setKlasa(k)}
            >
              {k}
            </button>
          ))}
        </div>
        <label className="flex items-center gap-2 text-sm text-muted">
          <input
            type="checkbox"
            checked={tylkoPierwsze}
            onChange={(e) => setTylkoPierwsze(e.target.checked)}
          />
          tylko pierwsze podejście
        </label>
        <input
          className="input ml-auto w-full max-w-xs py-1.5 text-sm"
          placeholder="szukaj ucznia…"
          value={szukaj}
          onChange={(e) => setSzukaj(e.target.value)}
          aria-label="Szukaj ucznia"
        />
      </div>

      {rows === null ? (
        <div className="card h-40 animate-pulse" />
      ) : widoczne.length === 0 ? (
        <p className="card p-6 text-center text-sm text-muted">
          Brak podejść dla wybranego filtra.
        </p>
      ) : (
        <>
          <div className="card p-5">
            <div className="flex flex-wrap items-baseline justify-between gap-2">
              <h3 className="font-semibold">
                Działy —{" "}
                {klasa === "wszystkie" ? "wszystkie klasy" : `klasa ${klasa}`}
              </h3>
              <p className="font-mono text-sm text-muted">
                uczniów: {widoczne.length} · średnio {sredniWynik}%
              </p>
            </div>
            <p className="mt-1 text-xs text-muted">
              Suma punktów z działu ÷ suma pytań z działu.
            </p>
            <div className="mt-4">
              <SectionBars
                scores={srednie.map((s) => ({
                  id: s.id,
                  title: s.title,
                  score: s.pct,
                  total: 100,
                }))}
                unit="%"
              />
            </div>
          </div>

          <ul className="space-y-2">
            {widoczne.map((r) => {
              const scores = parseSectionScores(r.breakdown);
              const nr = numery.get(r.id) ?? 1;
              const pct = percent(r.score, r.total);
              const rozwiniete = otwarte === r.id;
              const lvl = levelOf(pct);
              return (
                <li key={r.id} className="card overflow-hidden">
                  <div className="p-3 sm:p-4">
                    <div className="flex items-center gap-3">
                      <button
                        type="button"
                        className="flex min-w-0 flex-1 items-center gap-2 text-left"
                        onClick={() => setOtwarte(rozwiniete ? null : r.id)}
                        aria-expanded={rozwiniete}
                      >
                        {rozwiniete ? (
                          <ChevronDown size={16} aria-hidden />
                        ) : (
                          <ChevronRight size={16} aria-hidden />
                        )}
                        <span className="min-w-0">
                          <span className="block truncate font-medium">
                            {r.student_name}
                          </span>
                          <span className="font-mono text-xs text-muted">
                            {r.class_name} · {dataGodzina(r.created_at)} ·{" "}
                            {formatDuration(r.duration_sec)}
                            {nr > 1 ? ` · podejście ${nr}` : ""}
                          </span>
                        </span>
                      </button>
                      <span
                        className={`shrink-0 font-mono text-sm font-semibold ${
                          lvl === "ok"
                            ? "text-accent"
                            : lvl === "mid"
                              ? "text-warn"
                              : "text-danger"
                        }`}
                      >
                        {r.score}/{r.total} · {pct}%
                      </span>
                      <button
                        type="button"
                        className="btn-ghost btn-sm"
                        onClick={() => void usun(r)}
                        disabled={usuwanie === r.id}
                        aria-label={`Usuń podejście: ${r.student_name}`}
                      >
                        <Trash2 size={14} aria-hidden />
                      </button>
                    </div>
                    <span
                      className="mt-2 flex flex-wrap gap-1 pl-6"
                      aria-label="Wyniki działów"
                    >
                      {scores.map((s) => (
                        <SectionCell
                          key={s.id}
                          score={s.score}
                          total={s.total}
                          title={s.title}
                        />
                      ))}
                    </span>
                  </div>
                  {rozwiniete && (
                    <div className="space-y-4 border-t border-line p-3 sm:p-4">
                      <SectionBars scores={scores} />
                      {parsed &&
                      Array.isArray(r.answers) &&
                      r.answers.length === parsed.test.questions.length ? (
                        <Fragment>
                          <p className="text-xs text-muted">
                            Pytania z błędem:
                          </p>
                          <QuestionReview
                            questions={parsed.test.questions}
                            sections={parsed.test.sections}
                            meta={parsed.test.meta}
                            results={parseResults(r.results)}
                            answers={r.answers}
                            keys={parsed.keys}
                            explanations={parsed.explanations}
                            onlyWrong
                          />
                        </Fragment>
                      ) : (
                        <p className="text-xs text-muted">
                          Szczegóły pytań niedostępne — treść testu zmieniła się
                          po tym podejściu.
                        </p>
                      )}
                    </div>
                  )}
                </li>
              );
            })}
          </ul>
        </>
      )}
    </div>
  );
}
