"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import Link from "next/link";
import {
  ArrowLeft,
  ArrowRight,
  BookOpen,
  Check,
  RotateCcw,
  Stethoscope,
  TriangleAlert,
  User,
} from "lucide-react";
import { GapsQuestionView } from "@/components/tests/GapsQuestionView";
import { MatchingQuestionView } from "@/components/tests/MatchingQuestionView";
import { SecondTabBlocked } from "@/components/tests/SecondTabBlocked";
import { ProgressBar } from "@/components/ProgressBar";
import { confirmDialog } from "@/lib/dialog";
import {
  DIAGNOSTIC_DRAFT_KEY,
  isAnswered,
  parseDiagnosticResult,
  parseDiagnosticTest,
  percent,
  readStored,
  testStamp,
  validDraft,
  weakSubtopics,
  writeStored,
} from "@/lib/diagnostic";
import { friendlyError } from "@/lib/errors";
import { useSingleTabLock } from "@/lib/hooks/useSingleTabLock";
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
};

type Phase =
  "loading" | "missing" | "start" | "quiz" | "submitting" | "result" | "error";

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

/**
 * Pełny ekran jak w zwykłym teście — wywołany w samym kliknięciu (przeglądarka przyjmuje go tylko
 * tuż po geście). Nie czekamy na wynik: odmowa albo brak odpowiedzi przeglądarki nie blokuje diagnozy.
 */
function enterFullscreen() {
  if (document.fullscreenElement !== null) return;
  try {
    void document.documentElement.requestFullscreen().catch(() => undefined);
  } catch {
    /* brak obsługi pełnego ekranu — test działa w zwykłym oknie */
  }
}

function exitFullscreen() {
  if (document.fullscreenElement)
    void document.exitFullscreen().catch(() => undefined);
}

/**
 * Test diagnostyczny INF.03 na osobnej stronie (/teoria/test), otwieranej w nowej karcie — działa jak
 * zwykły test teorii: pytania w losowej kolejności, jedno po drugim, bez cofania. Nie ma PIN-u ani
 * limitu czasu. Odpowiedzi i miejsce w teście zapisują się w przeglądarce, więc odświeżenie strony
 * niczego nie kasuje (wraca się do tego samego pytania, nie wcześniej). Ocenę i rozbicie na działy
 * liczy serwer; po oddaniu uczeń widzi omówienie i listę podtematów do powtórki z przyciskiem do teorii.
 */
export function DiagnosticQuiz({
  subtopicTitles,
  noteIds,
  onOpenTheory,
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

  // Test tylko w jednej karcie — dwie karty pisałyby tę samą wersję roboczą.
  const secondTab = useSingleTabLock(
    `diag-${DIAGNOSTIC_TEST_ID}`,
    phase === "quiz" || phase === "submitting",
  );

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
      const profile = readStored(PROFILE_KEY) as {
        name?: unknown;
        className?: unknown;
      } | null;
      if (profile && typeof profile.name === "string") setName(profile.name);
      const saved = CLASSES.find((c) => c === profile?.className);
      if (saved) setClassName(saved);
      const d = validDraft(readStored(DIAGNOSTIC_DRAFT_KEY), t);
      if (d) setSavedDraft(d);
      else writeStored(DIAGNOSTIC_DRAFT_KEY, null);
      setPhase("start");
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  // autozapis wersji roboczej
  useEffect(() => {
    if (phase === "quiz" && draft) writeStored(DIAGNOSTIC_DRAFT_KEY, draft);
  }, [phase, draft]);

  const scrollTop = () => window.scrollTo({ top: 0, behavior: "smooth" });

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
    enterFullscreen();
    writeStored(PROFILE_KEY, { name: clean, className });
    const rightColumns: Record<number, string[]> = {};
    test.questions.forEach((q, i) => {
      if (q.type === "matching") rightColumns[i] = shuffle(q.right);
    });
    setDraft({
      stamp: testStamp(test),
      name: clean,
      className,
      answers: test.questions.map(() => null),
      // każde podejście dostaje własną kolejność pytań (Fisher–Yates)
      order: shuffle(test.questions.map((_, i) => i)),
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
    enterFullscreen();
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
    writeStored(DIAGNOSTIC_DRAFT_KEY, null);
    setSavedDraft(null);
  };

  const setAnswer = useCallback((value: QuizAnswer) => {
    setDraft((d) => {
      if (!d) return d;
      const index = d.order[d.step];
      return {
        ...d,
        answers: d.answers.map((a, i) => (i === index ? value : a)),
      };
    });
  }, []);

  const submit = async (d: DiagnosticDraft) => {
    if (!test) return;
    setPhase("submitting");
    const seconds = Math.round((Date.now() - d.startedAt) / 1000);
    const { data, error } = await getBrowserSupabase().rpc(
      "diagnostic_submit",
      {
        p_test: test.id,
        p_name: d.name,
        p_class: d.className,
        p_answers: d.answers,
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
    writeStored(DIAGNOSTIC_DRAFT_KEY, null);
    exitFullscreen();
    setResult(parsed);
    setResultAnswers(d.answers);
    setDuration(seconds);
    setOnlyWrong(true);
    setPhase("result");
    scrollTop();
  };

  /** Dalej albo zakończenie — bez drogi powrotnej, więc przy pustej odpowiedzi pytamy. */
  const next = async () => {
    if (!test || !draft) return;
    const total = test.questions.length;
    const current = draft.answers[draft.order[draft.step] ?? 0];
    const last = draft.step >= total - 1;
    if (!isAnswered(current ?? undefined)) {
      const ok = await confirmDialog({
        title: "Brak odpowiedzi",
        message: last
          ? "Ostatnie pytanie jest bez odpowiedzi. Puste odpowiedzi liczą się jako błędne. Zakończyć test?"
          : "To pytanie jest bez odpowiedzi, a do poprzednich pytań nie można wrócić. Przejść dalej?",
        confirmLabel: last ? "Zakończ test" : "Przejdź dalej",
      });
      if (!ok) return;
    } else if (last) {
      const ok = await confirmDialog({
        title: "Zakończyć test?",
        message:
          "Po zakończeniu zobaczysz wynik, poprawne odpowiedzi i wyjaśnienia. Odpowiedzi nie da się już zmienić.",
        confirmLabel: "Zakończ test",
      });
      if (!ok) return;
    }
    if (last) {
      await submit(draft);
      return;
    }
    setDraft({ ...draft, step: draft.step + 1 });
    scrollTop();
  };

  const weak = useMemo(
    () => (test && result ? weakSubtopics(test, result.results) : []),
    [test, result],
  );
  const notes = useMemo(() => new Set(noteIds), [noteIds]);

  // =================================================================== widoki
  if (secondTab)
    return <SecondTabBlocked title="Test diagnostyczny jest już otwarty w innej karcie" />;

  if (phase === "loading") {
    return (
      <div
        className="card mx-auto h-64 max-w-3xl animate-pulse"
        aria-label="Wczytywanie testu"
      />
    );
  }

  if (phase === "missing") {
    return (
      <div className="card mx-auto max-w-md p-8 text-center">
        <Stethoscope size={32} className="mx-auto text-muted" aria-hidden />
        <h1 className="mt-3 text-xl font-bold">Test diagnostyczny</h1>
        <p className="mt-2 text-muted">
          Test nie jest jeszcze dostępny. Nauczyciel musi wgrać go do bazy.
        </p>
        <BackToTheory />
      </div>
    );
  }

  if (phase === "error" && !draft) {
    return (
      <div className="card mx-auto max-w-md p-8 text-center">
        <TriangleAlert size={28} className="mx-auto text-warn" aria-hidden />
        <p className="mt-2 text-muted">{errorMsg}</p>
        <BackToTheory />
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
    return (
      <div className="mx-auto max-w-3xl animate-fade-up">
        <div className="card p-6 sm:p-8">
          <div className="text-center">
            <Stethoscope size={32} className="mx-auto text-accent" aria-hidden />
            <h1 className="mt-3 text-2xl font-bold tracking-tight sm:text-3xl">
              {test.title}
            </h1>
            <div className="mt-3 flex flex-wrap justify-center gap-2">
              <span className="chip">
                {test.questions.length} {pluralPytania(test.questions.length)}
              </span>
              <span className="chip">bez limitu czasu</span>
            </div>
          </div>
          <ul className="mt-6 space-y-1.5 text-sm leading-relaxed text-muted">
            <li>
              • Pytania są w losowej kolejności i idą jedno po drugim —{" "}
              <strong className="text-fg">
                do poprzedniego pytania nie można wrócić
              </strong>
              .
            </li>
            <li>
              • ABCD, zaznaczanie kilku odpowiedzi, uzupełnianie kodu,
              przeciąganie par i krótkie odpowiedzi.
            </li>
            <li>
              • Odpowiedzi zapisują się w tej przeglądarce — po odświeżeniu
              wrócisz do tego samego pytania.
            </li>
            <li>
              • Po zakończeniu zobaczysz wynik z podziałem na działy, wyjaśnienia
              i tematy do powtórki. Wynik trafia też do nauczyciela.
            </li>
          </ul>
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
                {savedDraft.name} ({savedDraft.className}) · pytanie{" "}
                {savedDraft.step + 1} z {test.questions.length}
              </p>
              <div className="mt-3 flex flex-wrap gap-2">
                <button
                  type="button"
                  className="btn-primary"
                  onClick={resume}
                >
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
              className="mt-6 grid gap-3 sm:grid-cols-[1fr_auto]"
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
                  autoFocus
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
              {formError && (
                <p className="alert-error text-sm sm:col-span-2" role="alert">
                  {formError}
                </p>
              )}
              <button
                type="submit"
                className="btn-primary w-full py-3 sm:col-span-2"
              >
                Rozpocznij test <ArrowRight size={16} aria-hidden />
              </button>
            </form>
          )}
        </div>
      </div>
    );
  }

  // ------------------------------------------------------------------ wynik
  if (phase === "result" && result) {
    const pct = percent(result.score, result.total);
    return (
      <div className="mx-auto max-w-3xl space-y-4 animate-fade-up">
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
            <div className="flex flex-wrap gap-2">
              <Link href="/teoria" className="btn-ghost">
                <BookOpen size={14} aria-hidden /> Teoria
              </Link>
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
          </div>
          <div className="mt-6">
            <SectionBars scores={result.breakdown} />
          </div>
        </div>

        {weak.length > 0 && (
          <div className="card p-5 sm:p-7">
            <h2 className="flex items-center gap-2 font-semibold">
              <BookOpen size={16} className="text-accent" aria-hidden /> Do
              powtórki
            </h2>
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
          <h2 className="font-semibold">Omówienie pytań</h2>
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
  const index = draft.order[step] ?? 0;
  const q = test.questions[index];
  if (!q) return null;
  const answer = draft.answers[index] ?? null;
  const answered = draft.answers.filter((a) =>
    isAnswered(a ?? undefined),
  ).length;
  const section = test.sections.find((s) => s.id === test.meta[index]?.dzial);
  const busy = phase === "submitting";
  const isLast = step === total - 1;

  return (
    <div className="mx-auto max-w-3xl space-y-4">
      {phase === "error" && (
        <div
          className="alert-error flex flex-wrap items-center justify-between gap-2"
          role="alert"
        >
          <span>{errorMsg}</span>
          <button
            type="button"
            className="btn-ghost btn-sm"
            onClick={() => void submit(draft)}
          >
            Spróbuj ponownie
          </button>
        </div>
      )}

      {/* pasek: tytuł + uczeń */}
      <div className="card flex items-center justify-between gap-3 p-4">
        <div className="min-w-0">
          <p className="truncate font-semibold">{test.title}</p>
          <p className="flex items-center gap-1.5 truncate text-sm text-muted">
            <User size={14} aria-hidden /> {draft.name} · {draft.className}
          </p>
        </div>
        <span className="chip shrink-0">bez limitu czasu</span>
      </div>

      {/* postęp — bez nawigacji wstecz: do poprzednich pytań nie można wrócić */}
      <ProgressBar
        value={step + 1}
        max={total}
        label={`pytanie ${step + 1} z ${total}`}
        size="sm"
      />

      <div key={step} className="card animate-fade-up p-5 sm:p-8">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <span className="eyebrow">
            pytanie {step + 1} z {total}
            {section ? ` · ${section.title}` : ""}
          </span>
          <span className="chip">{TYPE_HINT[q.type]}</span>
        </div>
        <h2 className="mt-4 break-words text-xl font-semibold leading-snug sm:text-2xl">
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
                    className={`flex min-h-[3.75rem] items-center gap-3 rounded-xl border-2 p-3 text-left transition active:scale-[0.99] focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/70 ${
                      selected
                        ? "border-accent bg-accent/10"
                        : "border-line bg-bg/50 hover:border-white/20 hover:bg-white/[0.03]"
                    }`}
                  >
                    <span
                      className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg font-mono text-sm font-bold ${
                        selected
                          ? "bg-accent text-bg"
                          : "bg-white/[0.06] text-muted"
                      }`}
                    >
                      {String.fromCharCode(65 + i)}
                    </span>
                    <span className="break-words text-[15px] font-medium">
                      {opt}
                    </span>
                    {selected && (
                      <Check
                        size={16}
                        className="ml-auto shrink-0 text-accent"
                        aria-hidden
                      />
                    )}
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
              autoFocus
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
                      className={`flex min-h-[3.75rem] items-center gap-3 rounded-xl border-2 p-3 text-left transition active:scale-[0.99] focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/70 ${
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
                      <span className="break-words text-[15px] font-medium">
                        {opt}
                      </span>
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
              onChange={(v) => setAnswer(v)}
              disabled={busy}
            />
          )}

          {q.type === "matching" && (
            <MatchingQuestionView
              question={q}
              right={draft.rightColumns[index] ?? q.right}
              value={
                Array.isArray(answer)
                  ? answer
                  : q.left.map((): string | null => null)
              }
              onChange={(v) => setAnswer(v)}
              disabled={busy}
            />
          )}
        </div>
      </div>

      <div className="flex items-center justify-between gap-3">
        <span className="chip">
          odpowiedzi: {answered}/{total}
        </span>
        <button
          type="button"
          className="btn-primary px-6"
          disabled={busy}
          onClick={() => void next()}
        >
          {busy ? (
            "Sprawdzanie…"
          ) : isLast ? (
            <>
              Zakończ test <Check size={16} aria-hidden />
            </>
          ) : (
            <>
              Dalej <ArrowRight size={16} aria-hidden />
            </>
          )}
        </button>
      </div>
      <p className="text-center text-xs text-muted">
        Po przejściu dalej nie można wrócić do poprzedniego pytania ani zmienić
        odpowiedzi.
      </p>
    </div>
  );
}

function BackToTheory() {
  return (
    <Link href="/teoria" className="btn-ghost mt-6">
      <ArrowLeft size={14} aria-hidden /> zakładka Teoria
    </Link>
  );
}
