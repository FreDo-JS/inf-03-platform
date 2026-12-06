"use client";

import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import {
  ArrowLeft,
  ArrowRight,
  BookOpen,
  Check,
  ClipboardCheck,
  RotateCcw,
  Stethoscope,
  TriangleAlert,
  User,
} from "lucide-react";
import { GapsQuestionView } from "@/components/tests/GapsQuestionView";
import { MatchingQuestionView } from "@/components/tests/MatchingQuestionView";
import { ProgressBar } from "@/components/ProgressBar";
import { confirmDialog } from "@/lib/dialog";
import {
  isAnswered,
  parseDiagnosticResult,
  parseDiagnosticTest,
  percent,
  testStamp,
  weakSubtopics,
} from "@/lib/diagnostic";
import { friendlyError } from "@/lib/errors";
import { shuffle } from "@/lib/shuffle";
import { getBrowserSupabase } from "@/lib/supabase/client";
import { formatDuration, pluralPytania } from "@/lib/tests";
import { LIMITS } from "@/lib/validation";
import { classesOf, type ClassName, type QuizAnswer } from "@/types/db";
import {
  DIAGNOSTIC_TEST_ID,
  type DiagnosticDraft,
  type DiagnosticResult,
  type DiagnosticTest,
} from "@/types/diagnostic";
import { QuestionReview, SectionBars } from "./DiagnosticReview";

type Props = {
  /** tytuły podtematów mapy — do listy „do powtórki” */
  subtopicTitles: Record<string, string>;
  /** podtematy, które mają teorię (przycisk otwiera okno z notatką) */
  noteIds: readonly string[];
  onOpenTheory: (subtopicId: string, title: string) => void;
  /** test trwa — strona chowa wtedy listę teorii, żeby nie rozpraszała */
  onActiveChange: (active: boolean) => void;
};

type Phase =
  "loading" | "missing" | "start" | "quiz" | "submitting" | "result" | "error";

const DRAFT_KEY = `diag:${DIAGNOSTIC_TEST_ID}`;
const PROFILE_KEY = "diag:profile";
const CLASSES = classesOf("inf03");

const TYPE_HINT: Record<string, string> = {
  closed: "wybierz jedną",
  select: "wybierz z listy",
  input: "wpisz odpowiedź",
  matching: "przeciągnij pary",
  gaps: "uzupełnij kod",
  multi: "zaznacz wszystkie poprawne",
};

function readJson<T>(key: string): T | null {
  try {
    const raw = window.localStorage.getItem(key);
    return raw ? (JSON.parse(raw) as T) : null;
  } catch {
    return null;
  }
}

function writeJson(key: string, value: unknown) {
  try {
    if (value === null) window.localStorage.removeItem(key);
    else window.localStorage.setItem(key, JSON.stringify(value));
  } catch {
    /* tryb prywatny / pełny magazyn — test działa dalej, tylko bez wznawiania */
  }
}

/**
 * Test diagnostyczny INF.03: bez PIN-u i bez limitu czasu, z powrotem do poprzednich pytań.
 * Odpowiedzi zapisują się w przeglądarce na bieżąco (odświeżenie strony ich nie kasuje).
 * Ocenę i rozbicie na działy liczy serwer; po oddaniu uczeń widzi omówienie i listę
 * podtematów do powtórki z przyciskiem do teorii.
 */
export function DiagnosticQuiz({
  subtopicTitles,
  noteIds,
  onOpenTheory,
  onActiveChange,
}: Props) {
  const [phase, setPhase] = useState<Phase>("loading");
  const [test, setTest] = useState<DiagnosticTest | null>(null);
  const [draft, setDraft] = useState<DiagnosticDraft | null>(null);
  const [savedDraft, setSavedDraft] = useState<DiagnosticDraft | null>(null);
  const [name, setName] = useState("");
  const [className, setClassName] = useState<ClassName>(CLASSES[0] ?? "2a");
  const [formError, setFormError] = useState<string | null>(null);
  const [result, setResult] = useState<DiagnosticResult | null>(null);
  const [resultAnswers, setResultAnswers] = useState<QuizAnswer[]>([]);
  const [duration, setDuration] = useState(0);
  const [errorMsg, setErrorMsg] = useState("");
  const [onlyWrong, setOnlyWrong] = useState(true);
  const topRef = useRef<HTMLDivElement>(null);

  // pobranie testu + wersja robocza z poprzedniej wizyty
  useEffect(() => {
    let cancelled = false;
    void (async () => {
      const { data, error } = await getBrowserSupabase().rpc("diagnostic_get", {
        p_test: DIAGNOSTIC_TEST_ID,
      });
      if (cancelled) return;
      if (error) {
        setErrorMsg(friendlyError(error, "Nie udało się wczytać testu."));
        setPhase(
          error.code === "PGRST202" || error.code === "42883"
            ? "missing"
            : "error",
        );
        return;
      }
      const t = parseDiagnosticTest(data);
      if (!t) {
        setPhase("missing");
        return;
      }
      setTest(t);
      const profile = readJson<{ name: string; className: ClassName }>(
        PROFILE_KEY,
      );
      if (profile) {
        setName(profile.name);
        if (CLASSES.includes(profile.className))
          setClassName(profile.className);
      }
      const d = readJson<DiagnosticDraft>(DRAFT_KEY);
      if (d && d.stamp === testStamp(t) && Array.isArray(d.answers))
        setSavedDraft(d);
      else writeJson(DRAFT_KEY, null);
      setPhase("start");
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  useEffect(() => {
    onActiveChange(phase === "quiz" || phase === "submitting");
  }, [phase, onActiveChange]);

  // autozapis wersji roboczej
  useEffect(() => {
    if (phase === "quiz" && draft) writeJson(DRAFT_KEY, draft);
  }, [phase, draft]);

  const scrollTop = () =>
    topRef.current?.scrollIntoView({ behavior: "smooth", block: "start" });

  const begin = () => {
    if (!test) return;
    const clean = name.trim().replace(/\s+/g, " ");
    if (
      clean.length < LIMITS.studentName.min ||
      clean.length > LIMITS.studentName.max
    ) {
      setFormError(
        `Podaj imię i nazwisko (${LIMITS.studentName.min}–${LIMITS.studentName.max} znaków).`,
      );
      return;
    }
    setFormError(null);
    writeJson(PROFILE_KEY, { name: clean, className });
    const rightColumns: Record<number, string[]> = {};
    test.questions.forEach((q, i) => {
      if (q.type === "matching") rightColumns[i] = shuffle(q.right);
    });
    setDraft({
      stamp: testStamp(test),
      name: clean,
      className,
      answers: test.questions.map(() => null),
      rightColumns,
      step: 0,
      startedAt: Date.now(),
    });
    setSavedDraft(null);
    setPhase("quiz");
    scrollTop();
  };

  const resume = () => {
    if (!savedDraft) return;
    setDraft(savedDraft);
    setSavedDraft(null);
    setPhase("quiz");
    scrollTop();
  };

  const discard = async () => {
    if (
      !(await confirmDialog({
        title: "Zacząć od nowa?",
        message:
          "Odpowiedzi z przerwanego podejścia zostaną usunięte z tej przeglądarki.",
        confirmLabel: "Zacznij od nowa",
        tone: "danger",
      }))
    )
      return;
    writeJson(DRAFT_KEY, null);
    setSavedDraft(null);
  };

  const setAnswer = useCallback((value: QuizAnswer) => {
    setDraft((d) =>
      d
        ? { ...d, answers: d.answers.map((a, i) => (i === d.step ? value : a)) }
        : d,
    );
  }, []);

  const goTo = (step: number) => {
    setDraft((d) => (d ? { ...d, step } : d));
    scrollTop();
  };

  const submit = async () => {
    if (!test || !draft) return;
    const missing = draft.answers.filter(
      (a) => !isAnswered(a ?? undefined),
    ).length;
    const ok = await confirmDialog({
      title: "Oddać test?",
      message:
        missing > 0
          ? `Bez odpowiedzi: ${missing} ${pluralPytania(missing)}. Liczą się jako błędne — możesz jeszcze wrócić i je uzupełnić.\n\nPo oddaniu zobaczysz wynik, poprawne odpowiedzi i wyjaśnienia.`
          : "Po oddaniu zobaczysz wynik, poprawne odpowiedzi i wyjaśnienia. Odpowiedzi nie da się już zmienić.",
      confirmLabel: "Oddaj test",
    });
    if (!ok) return;
    setPhase("submitting");
    const seconds = Math.round((Date.now() - draft.startedAt) / 1000);
    const { data, error } = await getBrowserSupabase().rpc(
      "diagnostic_submit",
      {
        p_test: test.id,
        p_name: draft.name,
        p_class: draft.className,
        p_answers: draft.answers,
        p_duration_sec: seconds,
      },
    );
    const parsed = error ? null : parseDiagnosticResult(data);
    if (!parsed) {
      setErrorMsg(
        friendlyError(
          error,
          "Nie udało się zapisać wyniku. Odpowiedzi są zachowane — spróbuj ponownie.",
        ),
      );
      setPhase("error");
      return;
    }
    writeJson(DRAFT_KEY, null);
    setResult(parsed);
    setResultAnswers(draft.answers);
    setDuration(seconds);
    setOnlyWrong(true);
    setPhase("result");
    scrollTop();
  };

  const weak = useMemo(
    () => (test && result ? weakSubtopics(test, result.results) : []),
    [test, result],
  );
  const notes = useMemo(() => new Set(noteIds), [noteIds]);

  // =================================================================== widoki
  if (phase === "loading") {
    return (
      <div className="card h-48 animate-pulse" aria-label="Wczytywanie testu" />
    );
  }

  if (phase === "missing") {
    return (
      <div className="card p-6 text-sm text-muted">
        <p className="flex items-center gap-2 font-semibold text-fg">
          <Stethoscope size={16} aria-hidden /> Test diagnostyczny
        </p>
        <p className="mt-2">
          Test nie jest jeszcze dostępny. Nauczyciel musi wgrać go do bazy.
        </p>
      </div>
    );
  }

  if (phase === "error" && !draft) {
    return (
      <div className="card p-6 text-center">
        <TriangleAlert size={28} className="mx-auto text-warn" aria-hidden />
        <p className="mt-2 text-muted">{errorMsg}</p>
      </div>
    );
  }

  if (!test) return null;

  // ------------------------------------------------------------------ start
  if (phase === "start") {
    const counts = test.sections.map((s) => ({
      ...s,
      n: test.meta.filter((m) => m.dzial === s.id).length,
    }));
    const resumed = savedDraft
      ? savedDraft.answers.filter((a) => isAnswered(a ?? undefined)).length
      : 0;
    return (
      <div ref={topRef} className="card p-5 sm:p-7">
        <p className="eyebrow">{"// test diagnostyczny"}</p>
        <h2 className="mt-2 flex items-center gap-2 text-xl font-semibold">
          <Stethoscope size={20} className="text-accent" aria-hidden />{" "}
          {test.title}
        </h2>
        <p className="mt-2 max-w-2xl text-sm leading-relaxed text-muted">
          {test.questions.length} {pluralPytania(test.questions.length)} z całej
          teorii INF.03: ABCD, zaznaczanie kilku odpowiedzi, uzupełnianie kodu,
          przeciąganie par i krótkie odpowiedzi. Bez limitu czasu — możesz
          wracać do pytań. Po oddaniu zobaczysz wynik z podziałem na działy,
          wyjaśnienia i listę tematów do powtórki. Wynik trafia też do
          nauczyciela.
        </p>
        <ul className="mt-4 flex flex-wrap gap-1.5">
          {counts.map((s) => (
            <li key={s.id} className="chip">
              {s.title} · {s.n}
            </li>
          ))}
        </ul>

        {savedDraft ? (
          <div className="mt-6 rounded-xl border border-accent/30 bg-accent/5 p-4">
            <p className="font-medium">Masz przerwane podejście</p>
            <p className="mt-1 text-sm text-muted">
              {savedDraft.name} ({savedDraft.className}) · odpowiedzi: {resumed}
              /{test.questions.length}
            </p>
            <div className="mt-3 flex flex-wrap gap-2">
              <button type="button" className="btn-primary" onClick={resume}>
                Wróć do testu <ArrowRight size={16} aria-hidden />
              </button>
              <button
                type="button"
                className="btn-ghost"
                onClick={() => void discard()}
              >
                <RotateCcw size={14} aria-hidden /> Zacznij od nowa
              </button>
            </div>
          </div>
        ) : (
          <form
            className="mt-6 grid gap-3 sm:grid-cols-[1fr_auto_auto] sm:items-end"
            onSubmit={(e) => {
              e.preventDefault();
              begin();
            }}
          >
            <label className="block text-sm">
              <span className="text-muted">Imię i nazwisko</span>
              <input
                className="input mt-1"
                value={name}
                maxLength={LIMITS.studentName.max}
                onChange={(e) => setName(e.target.value)}
                autoComplete="off"
                placeholder="np. Ola Nowak"
              />
            </label>
            <label className="block text-sm">
              <span className="text-muted">Klasa</span>
              <select
                className="input mt-1"
                value={className}
                onChange={(e) => setClassName(e.target.value as ClassName)}
              >
                {CLASSES.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </select>
            </label>
            <button type="submit" className="btn-primary">
              Rozpocznij <ArrowRight size={16} aria-hidden />
            </button>
            {formError && (
              <p className="alert-error text-sm sm:col-span-3" role="alert">
                {formError}
              </p>
            )}
          </form>
        )}
      </div>
    );
  }

  // ------------------------------------------------------------------ wynik
  if (phase === "result" && result) {
    const pct = percent(result.score, result.total);
    return (
      <div ref={topRef} className="space-y-4">
        <div className="card p-5 sm:p-7">
          <p className="eyebrow">{"// diagnoza"}</p>
          <div className="mt-3 flex flex-wrap items-end justify-between gap-4">
            <div>
              <p className="font-mono text-4xl font-bold">
                {result.score}/{result.total}{" "}
                <span className="text-2xl text-accent">{pct}%</span>
              </p>
              <p className="mt-1 text-sm text-muted">
                {draft?.name} · {draft?.className} · czas{" "}
                {formatDuration(duration)}
              </p>
            </div>
            <button
              type="button"
              className="btn-ghost"
              onClick={() => {
                setResult(null);
                setDraft(null);
                setPhase("start");
              }}
            >
              <RotateCcw size={14} aria-hidden /> Rozwiąż jeszcze raz
            </button>
          </div>
          <div className="mt-6">
            <SectionBars scores={result.breakdown} />
          </div>
        </div>

        {weak.length > 0 && (
          <div className="card p-5 sm:p-7">
            <h3 className="flex items-center gap-2 font-semibold">
              <BookOpen size={16} className="text-accent" aria-hidden /> Do
              powtórki
            </h3>
            <p className="mt-1 text-sm text-muted">
              Tematy, w których były błędy — od najsłabszych w każdym dziale.
            </p>
            <ul className="mt-4 grid gap-2 sm:grid-cols-2">
              {weak.map((w) => {
                const title = subtopicTitles[w.podtemat] ?? w.podtemat;
                return (
                  <li
                    key={w.podtemat}
                    className="flex items-center justify-between gap-3 rounded-xl border border-line bg-white/[0.02] p-3"
                  >
                    <span className="min-w-0">
                      <span
                        className="block truncate text-sm font-medium"
                        title={title}
                      >
                        {title}
                      </span>
                      <span className="font-mono text-xs text-danger">
                        błędy: {w.wrong}/{w.total}
                      </span>
                    </span>
                    {notes.has(w.podtemat) && (
                      <button
                        type="button"
                        className="btn-ghost btn-sm shrink-0"
                        onClick={() => onOpenTheory(w.podtemat, title)}
                      >
                        <BookOpen size={14} aria-hidden /> Teoria
                      </button>
                    )}
                  </li>
                );
              })}
            </ul>
          </div>
        )}

        <div className="flex flex-wrap items-center justify-between gap-2">
          <h3 className="font-semibold">Omówienie pytań</h3>
          <label className="flex items-center gap-2 text-sm text-muted">
            <input
              type="checkbox"
              checked={onlyWrong}
              onChange={(e) => setOnlyWrong(e.target.checked)}
            />
            tylko błędne
          </label>
        </div>
        <QuestionReview
          questions={test.questions}
          sections={test.sections}
          meta={test.meta}
          results={result.results}
          answers={resultAnswers}
          keys={result.keys}
          explanations={result.explanations}
          onlyWrong={onlyWrong}
        />
      </div>
    );
  }

  // ------------------------------------------------------------------ pytania
  if (!draft) return null;
  const total = test.questions.length;
  const step = Math.min(Math.max(draft.step, 0), total - 1);
  const q = test.questions[step];
  if (!q) return null;
  const answer = draft.answers[step] ?? null;
  const answered = draft.answers.filter((a) =>
    isAnswered(a ?? undefined),
  ).length;
  const section = test.sections.find((s) => s.id === test.meta[step]?.dzial);
  const busy = phase === "submitting";

  return (
    <div ref={topRef} className="space-y-4">
      {phase === "error" && (
        <div
          className="alert-error flex flex-wrap items-center justify-between gap-2"
          role="alert"
        >
          <span>{errorMsg}</span>
          <button
            type="button"
            className="btn-ghost btn-sm"
            onClick={() => setPhase("quiz")}
          >
            Wróć do pytań
          </button>
        </div>
      )}

      <div className="card p-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="min-w-0">
            <p className="truncate font-semibold">{test.title}</p>
            <p className="flex items-center gap-1.5 truncate text-sm text-muted">
              <User size={14} aria-hidden /> {draft.name} · {draft.className}
            </p>
          </div>
          <button
            type="button"
            className="btn-primary"
            disabled={busy}
            onClick={() => void submit()}
          >
            {busy ? (
              "Sprawdzanie…"
            ) : (
              <>
                <ClipboardCheck size={16} aria-hidden /> Oddaj test
              </>
            )}
          </button>
        </div>
        <div className="mt-3">
          <ProgressBar
            value={answered}
            max={total}
            label="odpowiedzi"
            size="sm"
          />
        </div>
        {/* siatka pytań: można wrócić do każdego */}
        <nav aria-label="Pytania" className="mt-3 flex flex-wrap gap-1">
          {test.questions.map((_, i) => {
            const done = isAnswered(draft.answers[i] ?? undefined);
            const current = i === step;
            return (
              <button
                key={i}
                type="button"
                onClick={() => goTo(i)}
                aria-current={current ? "step" : undefined}
                aria-label={`Pytanie ${i + 1}${done ? ", z odpowiedzią" : ""}`}
                className={`h-7 w-7 rounded-md font-mono text-[11px] transition ${
                  current
                    ? "bg-accent text-bg"
                    : done
                      ? "bg-accent/15 text-accent hover:bg-accent/25"
                      : "bg-white/[0.04] text-muted hover:bg-white/[0.08]"
                }`}
              >
                {i + 1}
              </button>
            );
          })}
        </nav>
      </div>

      <div key={step} className="card animate-fade-up p-5 sm:p-8">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <span className="eyebrow">
            pytanie {step + 1} z {total}
            {section ? ` · ${section.title}` : ""}
          </span>
          <span className="chip">{TYPE_HINT[q.type]}</span>
        </div>
        <h2 className="mt-4 break-words text-lg font-semibold leading-snug sm:text-xl">
          {q.text}
        </h2>
        {q.type === "closed" && q.code && (
          <pre className="mt-4 overflow-x-auto whitespace-pre-wrap break-words rounded-xl border border-line bg-white/[0.03] p-4 font-mono text-sm leading-7">
            {q.code}
          </pre>
        )}

        <div className="mt-6">
          {q.type === "closed" && (
            <div
              className="grid gap-3 sm:grid-cols-2"
              role="radiogroup"
              aria-label="Odpowiedzi"
            >
              {q.options.map((opt, i) => {
                const selected = answer === opt;
                return (
                  <button
                    key={opt}
                    type="button"
                    role="radio"
                    aria-checked={selected}
                    disabled={busy}
                    onClick={() => setAnswer(opt)}
                    className={`flex min-h-[3.5rem] items-center gap-3 rounded-xl border-2 p-3 text-left transition focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/70 ${
                      selected
                        ? "border-accent bg-accent/10"
                        : "border-line bg-bg/50 hover:border-white/20 hover:bg-white/[0.03]"
                    }`}
                  >
                    <span
                      className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-lg font-mono text-sm font-bold ${
                        selected
                          ? "bg-accent text-bg"
                          : "bg-white/[0.06] text-muted"
                      }`}
                    >
                      {String.fromCharCode(65 + i)}
                    </span>
                    <span className="break-words text-[15px]">{opt}</span>
                  </button>
                );
              })}
            </div>
          )}

          {q.type === "input" && (
            <input
              className="input py-3 font-mono text-lg"
              value={typeof answer === "string" ? answer : ""}
              disabled={busy}
              maxLength={LIMITS.answer.max}
              onChange={(e) => setAnswer(e.target.value)}
              placeholder="wpisz odpowiedź…"
              autoComplete="off"
              autoCapitalize="off"
              spellCheck={false}
              aria-label="Twoja odpowiedź"
            />
          )}

          {q.type === "multi" && (
            <>
              <div
                className="grid gap-3 sm:grid-cols-2"
                role="group"
                aria-label="Odpowiedzi"
              >
                {q.options.map((opt) => {
                  const chosen = Array.isArray(answer)
                    ? answer.filter((x): x is string => x !== null)
                    : [];
                  const selected = chosen.includes(opt);
                  return (
                    <button
                      key={opt}
                      type="button"
                      role="checkbox"
                      aria-checked={selected}
                      disabled={busy}
                      onClick={() =>
                        setAnswer(
                          selected
                            ? chosen.filter((o) => o !== opt)
                            : [...chosen, opt],
                        )
                      }
                      className={`flex min-h-[3.5rem] items-center gap-3 rounded-xl border-2 p-3 text-left transition focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/70 ${
                        selected
                          ? "border-accent bg-accent/10"
                          : "border-line bg-bg/50 hover:border-white/20 hover:bg-white/[0.03]"
                      }`}
                    >
                      <span
                        className={`flex h-6 w-6 shrink-0 items-center justify-center rounded-md border-2 ${
                          selected
                            ? "border-accent bg-accent text-bg"
                            : "border-line"
                        }`}
                        aria-hidden
                      >
                        {selected && <Check size={14} />}
                      </span>
                      <span className="break-words text-[15px]">{opt}</span>
                    </button>
                  );
                })}
              </div>
              <p className="mt-3 text-xs text-muted">
                Poprawna może być więcej niż jedna odpowiedź. Punkt jest za
                komplet — zaznacz wszystkie właściwe i żadnej zbędnej.
              </p>
            </>
          )}

          {q.type === "gaps" && (
            <GapsQuestionView
              question={q}
              value={Array.isArray(answer) ? answer : []}
              onChange={(next) => setAnswer(next)}
              disabled={busy}
            />
          )}

          {q.type === "matching" && (
            <MatchingQuestionView
              question={q}
              right={draft.rightColumns[step] ?? q.right}
              value={
                Array.isArray(answer)
                  ? answer
                  : q.left.map((): string | null => null)
              }
              onChange={(next) => setAnswer(next)}
              disabled={busy}
            />
          )}
        </div>
      </div>

      <div className="flex items-center justify-between gap-3">
        <button
          type="button"
          className="btn-ghost"
          disabled={busy || step === 0}
          onClick={() => goTo(step - 1)}
        >
          <ArrowLeft size={16} aria-hidden /> Wstecz
        </button>
        <span className="chip">
          {step + 1}/{total}
        </span>
        {step < total - 1 ? (
          <button
            type="button"
            className="btn-primary"
            disabled={busy}
            onClick={() => goTo(step + 1)}
          >
            Dalej <ArrowRight size={16} aria-hidden />
          </button>
        ) : (
          <button
            type="button"
            className="btn-primary"
            disabled={busy}
            onClick={() => void submit()}
          >
            <ClipboardCheck size={16} aria-hidden /> Oddaj test
          </button>
        )}
      </div>
      <p className="text-center text-xs text-muted">
        Odpowiedzi zapisują się w tej przeglądarce na bieżąco — możesz odświeżyć
        stronę i wrócić do testu.
      </p>
    </div>
  );
}
