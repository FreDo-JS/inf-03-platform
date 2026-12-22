"use client";

import Link from "next/link";
import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { ProgressBar } from "@/components/ProgressBar";
import { confirmDialog } from "@/lib/dialog";
import { friendlyError, isDuplicateAttempt } from "@/lib/errors";
import {
  deviceId,
  isError,
  isMissingFunction,
  isRetryable,
  jitterMs,
  retryDelayMs,
} from "@/lib/exam";
import { useProctorGuard } from "@/lib/hooks/useProctorGuard";
import { useSingleTabLock } from "@/lib/hooks/useSingleTabLock";
import { shuffle } from "@/lib/shuffle";
import { getBrowserSupabase } from "@/lib/supabase/client";
import {
  clearTestDraft,
  readTestDraft,
  restoreLayout,
  writeTestDraft,
  type TestDraft,
} from "@/lib/testDraft";
import { formatDuration, pluralPytania } from "@/lib/tests";
import {
  LIMITS,
  gapsInCode,
  parseBeginSession,
  parseOpenTest,
  parseSubmitResult,
  parseTestProgress,
  parseTestResume,
  sanitizeAnswers,
  validatePin,
  validateStudentName,
} from "@/lib/validation";
import type {
  EndedReason,
  OpenedTest,
  PublicQuestion,
  QuizAnswer,
  SubmitResult,
  TestProgress,
} from "@/types/db";
import { GapsQuestionView } from "./GapsQuestionView";
import { MatchingQuestionView } from "./MatchingQuestionView";
import { PinInput } from "./PinInput";
import {
  FullscreenReturn,
  ProctorWarning,
  leaveConsequence,
} from "./ProctorWarning";
import { RetryNotice } from "./RetryNotice";
import { SecondTabBlocked } from "./SecondTabBlocked";
import {
  ArrowLeft,
  ArrowRight,
  Check,
  CircleCheckBig,
  CirclePause,
  RotateCcw,
  Timer,
  TriangleAlert,
  User,
  X,
} from "lucide-react";

type Props = {
  testId: string;
  title: string;
  timeLimitSec: number;
  questionCount: number;
};

/**
 * `resume` — w przeglądarce jest rozpoczęty test (po odświeżeniu albo awarii),
 * `locked` — za dużo opuszczeń okna, test czeka na decyzję nauczyciela.
 */
type Phase =
  | "resume"
  | "pin"
  | "name"
  | "running"
  | "locked"
  | "submitting"
  | "done"
  | "error";

// Kolory odpowiedzi w stylu Kahoot (pełne nazwy klas — wymagane przez Tailwind).
const OPTION_STYLES = [
  { badge: "bg-accent text-bg", ring: "border-accent bg-accent/10" },
  { badge: "bg-accent2 text-bg", ring: "border-accent2 bg-accent2/10" },
  { badge: "bg-violet text-bg", ring: "border-violet bg-violet/10" },
  { badge: "bg-warn text-bg", ring: "border-warn bg-warn/10" },
] as const;

const SESSION_ERRORS = ["session_invalid", "session_used", "session_expired"];

/** Limit opuszczeń, gdy baza go nie podaje (sprzed migracji 064 był wpisany w stronę). */
const OLD_LEAVE_LIMIT = 2;
/** Co ile odpowiedzi i czas uzgadniamy z serwerem oraz jak szybko po zmianie odpowiedzi. */
const SYNC_MS = 15000;
const SYNC_AFTER_CHANGE_MS = 1500;
/** Dłuższa przerwa przed powrotem liczy się jak opuszczenie okna. */
const GAP_COUNTS_MS = 30000;
/** Po końcu czasu cała klasa oddaje naraz — rozkładamy to na kilka sekund. */
const TIME_UP_SPREAD_MS = 3000;

/** Tasowanie na czas jednego podejścia; dane testu w bazie zostają bez zmian. */
function newLayout(questions: readonly PublicQuestion[]) {
  const rightColumns: Record<number, string[]> = {};
  questions.forEach((q, i) => {
    if (q.type === "matching") rightColumns[i] = shuffle(q.right);
  });
  return { order: shuffle(questions.map((_, i) => i)), rightColumns };
}

const enterFullscreen = async (): Promise<boolean> => {
  if (document.fullscreenElement !== null) return true;
  try {
    await document.documentElement.requestFullscreen();
    return true;
  } catch {
    return false;
  }
};
const leaveFullscreen = () => {
  if (document.fullscreenElement)
    void document.exitFullscreen().catch(() => undefined);
};

const TYPE_HINT: Record<string, string> = {
  closed: "wybierz jedną",
  select: "wybierz z listy",
  input: "wpisz odpowiedź",
  matching: "dopasuj pary",
  gaps: "uzupełnij luki",
  multi: "zaznacz wszystkie poprawne",
};

const isAnswered = (a: QuizAnswer | undefined): boolean =>
  Array.isArray(a)
    ? a.some((x) => x !== null && x !== "")
    : typeof a === "string" && a.trim() !== "";

export function Quiz({ testId, title, timeLimitSec, questionCount }: Props) {
  const [phase, setPhase] = useState<Phase>("pin");
  const [test, setTest] = useState<OpenedTest | null>(null);

  // PIN
  const [pin, setPin] = useState("");
  const [pinError, setPinError] = useState<string | null>(null);
  const [pinShake, setPinShake] = useState(0);
  const [checkingPin, setCheckingPin] = useState(false);

  // imię
  const [nameInput, setNameInput] = useState("");
  const [nameError, setNameError] = useState<string | null>(null);
  const [starting, setStarting] = useState(false);
  const [studentName, setStudentName] = useState("");

  // przebieg
  const [answers, setAnswers] = useState<QuizAnswer[]>([]);
  /** kolejność pytań na to podejście (indeksy w test.questions), tasowana przy starcie */
  const [order, setOrder] = useState<number[]>([]);
  /** potasowana prawa kolumna pytań matching, klucz = indeks pytania w test.questions */
  const [rightColumns, setRightColumns] = useState<Record<number, string[]>>(
    {},
  );
  const [step, setStep] = useState(0);
  const [remaining, setRemaining] = useState(timeLimitSec);
  const [result, setResult] = useState<SubmitResult | null>(null);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [canRetry, setCanRetry] = useState(false);
  /** odpowiedzi są na serwerze, tylko nie ma wyniku do pokazania */
  const [savedElsewhere, setSavedElsewhere] = useState(false);
  const [timedOut, setTimedOut] = useState(false);
  /** kiedy ponowimy nieudane wysłanie (ms); null = nic nie czeka */
  const [retryAt, setRetryAt] = useState<number | null>(null);

  // powrót po odświeżeniu (064)
  const [draft, setDraft] = useState<TestDraft | null>(null);
  const [resuming, setResuming] = useState(false);
  const [resumeError, setResumeError] = useState<string | null>(null);

  // opuszczenia okna
  const [leavesUsed, setLeavesUsed] = useState(0);
  /** nauczyciel zdjął blokadę — czekamy na kliknięcie, bo pełny ekran wymaga gestu */
  const [unlocked, setUnlocked] = useState(false);

  const testRef = useRef<OpenedTest | null>(null);
  const phaseRef = useRef<Phase>("pin");
  const answersRef = useRef(answers);
  // zegar: termin i przesunięcie względem czasu serwera (klientowi nie ufamy)
  const endsAtRef = useRef<number | null>(null);
  const clockOffsetRef = useRef(0);
  const submittingRef = useRef(false);
  const submittedRef = useRef(false);
  const lastReasonRef = useRef<EndedReason>("completed");
  /** wszystkie opuszczenia w tym podejściu; nigdy nie maleje */
  const tabSwitchesRef = useRef(0);
  /** ile z nich nauczyciel już darował („Wpuść z powrotem”) */
  const leaveBaseRef = useRef(0);
  const syncingRef = useRef(false);
  const syncAgainRef = useRef(false);
  const aliveRef = useRef(true);
  /** budzi czekające ponowienie („Spróbuj teraz”) */
  const wakeRef = useRef<(() => void) | null>(null);

  useEffect(() => {
    answersRef.current = answers;
  }, [answers]);

  useEffect(() => {
    aliveRef.current = true;
    return () => {
      aliveRef.current = false;
    };
  }, []);

  /** Faza w stanie i w refie — odpowiedzi serwera przychodzą poza renderem. */
  const goTo = useCallback((next: Phase) => {
    phaseRef.current = next;
    setPhase(next);
  }, []);

  const openTest = useCallback((value: OpenedTest) => {
    testRef.current = value;
    setTest(value);
  }, []);

  const total = test?.questions.length ?? questionCount;
  const limitSec = test?.timeLimitSec ?? timeLimitSec;
  const leaveLimit = test?.leaveLimit ?? OLD_LEAVE_LIMIT;

  // Rozpoczęty test w pamięci przeglądarki: proponujemy powrót zamiast PIN-u.
  useEffect(() => {
    const saved = readTestDraft(testId);
    if (saved === null) return;
    setDraft(saved);
    goTo("resume");
  }, [testId, goTo]);

  // ------------------------------------------------------------ 1. PIN
  const checkPin = useCallback(
    async (raw: string) => {
      if (checkingPin) return;
      const v = validatePin(raw);
      if (!v.ok) {
        setPinError(v.error);
        return;
      }
      setCheckingPin(true);
      setPinError(null);
      const args = { p_test_id: testId, p_pin: v.value };
      let { data, error } = await getBrowserSupabase().rpc("open_test", {
        ...args,
        p_device: deviceId(),
      });
      // baza bez migracji 064 nie zna trzeciego parametru
      if (isMissingFunction(error))
        ({ data, error } = await getBrowserSupabase().rpc("open_test", args));
      setCheckingPin(false);

      if (error) {
        setPinError(
          friendlyError(
            error,
            "Nie udało się sprawdzić PIN-u. Spróbuj ponownie.",
          ),
        );
        return;
      }
      const parsed = parseOpenTest(data);
      if (!parsed) {
        setPinError("Nie udało się otworzyć testu.");
        return;
      }
      if (!parsed.ok) {
        setPin("");
        setPinShake((n) => n + 1);
        setPinError(
          parsed.reason === "bad_pin"
            ? "Nieprawidłowy PIN. Zapytaj nauczyciela o aktualny kod."
            : parsed.reason === "rate_limited"
              ? "Zbyt wiele błędnych prób. Odczekaj kilka minut."
              : "Ten test już nie istnieje.",
        );
        return;
      }
      openTest(parsed.value);
      setAnswers(Array<QuizAnswer>(parsed.value.questions.length).fill(null));
      setStep(0);
      goTo("name");
    },
    [checkingPin, testId, openTest, goTo],
  );

  const resetToPin = useCallback(
    (msg: string | null) => {
      testRef.current = null;
      setTest(null);
      setDraft(null);
      setPin("");
      setPinError(msg);
      goTo("pin");
      leaveFullscreen();
    },
    [goTo],
  );

  // ------------------------------------------------------------ zegar i zapis w trakcie
  const showRemaining = useCallback(() => {
    const endsAt = endsAtRef.current;
    if (endsAt === null) return null;
    const left = Math.max(
      0,
      Math.round((endsAt - (Date.now() + clockOffsetRef.current)) / 1000),
    );
    setRemaining(left);
    return left;
  }, []);

  /** Test jest już oddany (np. nauczyciel ocenił zapisane odpowiedzi). */
  const endedElsewhere = useCallback(() => {
    submittedRef.current = true;
    clearTestDraft(testId);
    setCanRetry(false);
    setSavedElsewhere(true);
    setErrorMsg("Odpowiedzi są zapisane, a wynik widzi nauczyciel.");
    goTo("error");
    leaveFullscreen();
  }, [testId, goTo]);

  /** Uzgodnienie z serwerem: czas, opuszczenia okna i blokada. */
  const applyProgress = useCallback(
    (p: TestProgress) => {
      clockOffsetRef.current = p.serverNow - Date.now();
      if (p.endsAt !== null) endsAtRef.current = p.endsAt;
      showRemaining();
      if (p.leaveLimit === null) return; // quiz_time: sam czas

      const current = testRef.current;
      if (current && current.leaveLimit !== p.leaveLimit)
        openTest({ ...current, leaveLimit: p.leaveLimit });
      tabSwitchesRef.current = Math.max(tabSwitchesRef.current, p.tabSwitches);
      leaveBaseRef.current = p.tabSwitches - p.leavesUsed;
      const used = tabSwitchesRef.current - leaveBaseRef.current;
      setLeavesUsed(used);

      if (p.submitted) {
        if (!submittingRef.current && !submittedRef.current) endedElsewhere();
        return;
      }
      // blokada z serwera albo opuszczenie, które jeszcze do niego nie dotarło
      const locked = p.locked || (p.leaveLimit > 0 && used >= p.leaveLimit);
      if (locked && phaseRef.current === "running") goTo("locked");
      if (phaseRef.current === "locked") setUnlocked(!locked);
    },
    [showRemaining, openTest, endedElsewhere, goTo],
  );

  /**
   * Odpowiedzi, licznik opuszczeń i czas idą na serwer jednym zapytaniem (test_draft).
   * Dzięki temu po awarii komputera nauczyciel ma co ocenić. Bez migracji 064 zostaje
   * samo pytanie o czas. Terminu i tak pilnuje baza przy zapisie wyniku.
   */
  const sync = useCallback(async () => {
    const current = testRef.current;
    if (!current || submittedRef.current || submittingRef.current) return;
    if (syncingRef.current) {
      syncAgainRef.current = true;
      return;
    }
    syncingRef.current = true;
    const supabase = getBrowserSupabase();
    const { data, error } =
      current.leaveLimit === null
        ? await supabase.rpc("quiz_time", { p_session_id: current.sessionId })
        : await supabase.rpc("test_draft", {
            p_session_id: current.sessionId,
            p_answers: sanitizeAnswers(
              answersRef.current,
              current.questions.length,
            ),
            p_tab_switches: tabSwitchesRef.current,
          });
    syncingRef.current = false;
    if (!aliveRef.current || testRef.current?.sessionId !== current.sessionId)
      return;

    const parsed = error ? null : parseTestProgress(data);
    if (parsed) applyProgress(parsed);
    if (endsAtRef.current === null) {
      // serwer nie podał terminu — odliczamy lokalnie, żeby zegar nie stanął
      clockOffsetRef.current = 0;
      endsAtRef.current = Date.now() + current.timeLimitSec * 1000;
      showRemaining();
    }
    if (syncAgainRef.current) {
      syncAgainRef.current = false;
      void sync();
    }
  }, [applyProgress, showRemaining]);

  // ------------------------------------------------------------ 2. imię + start
  const start = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!test || starting) return;
    const r = validateStudentName(nameInput);
    if (!r.ok) {
      setNameError(r.error);
      return;
    }
    // Pełny ekran PRZED zużyciem sesji i w tym samym kliknięciu — przeglądarka
    // przyjmuje to żądanie tylko tuż po geście użytkownika. Gdyby prosić o niego
    // po zapytaniu do serwera, mogłoby zostać odrzucone, a sesja byłaby już
    // rozpoczęta: kolejna próba dostawałaby „sesja już rozpoczęta" i odsyłała
    // ucznia z powrotem do PIN-u.
    setNameError(null);
    if (!(await enterFullscreen())) {
      setNameError(
        "Test musi działać na pełnym ekranie. Zezwól przeglądarce na pełny ekran i kliknij „Rozpocznij test” jeszcze raz.",
      );
      return;
    }

    setStarting(true);
    const { data, error } = await getBrowserSupabase().rpc("begin_session", {
      p_session_id: test.sessionId,
      p_student_name: r.value,
    });
    setStarting(false);

    if (error) {
      if (SESSION_ERRORS.some((x) => error.message.includes(x))) {
        resetToPin(friendlyError(error));
        return;
      }
      setNameError(friendlyError(error, "Nie udało się rozpocząć testu."));
      return;
    }
    const name = parseBeginSession(data);
    if (!name) {
      setNameError("Nie udało się rozpocząć testu.");
      return;
    }

    // Od tego miejsca nic nie może przerwać startu — sesja jest już zużyta.
    const layout = newLayout(test.questions);
    setOrder(layout.order);
    setRightColumns(layout.rightColumns);
    setStudentName(name);
    await sync();
    setStep(0);
    goTo("running");
  };

  // ------------------------------------------------------------ powrót po odświeżeniu
  const resume = async () => {
    if (!draft || resuming) return;
    setResumeError(null);
    if (!(await enterFullscreen())) {
      setResumeError(
        "Test musi działać na pełnym ekranie. Zezwól przeglądarce na pełny ekran i spróbuj jeszcze raz.",
      );
      return;
    }
    setResuming(true);
    const { data, error } = await getBrowserSupabase().rpc("test_resume", {
      p_session_id: draft.sessionId,
    });
    setResuming(false);
    const parsed = error ? null : parseTestResume(data);
    if (parsed === null) {
      setResumeError(
        friendlyError(
          error,
          "Nie udało się wczytać testu. Odpowiedzi są bezpieczne, spróbuj jeszcze raz.",
        ),
      );
      return;
    }
    if (!parsed.ok) {
      clearTestDraft(testId);
      resetToPin(
        parsed.reason === "submitted"
          ? "Ten test został już oddany. Wynik widzi nauczyciel."
          : parsed.reason === "expired"
            ? "Czas tego testu już minął. Zapisane odpowiedzi widzi nauczyciel."
            : "Tego podejścia już nie ma. Wpisz PIN, żeby zacząć od nowa.",
      );
      return;
    }

    const { test: opened, progress, studentName: name } = parsed.value;
    const n = opened.questions.length;
    const saved = restoreLayout(draft, opened.questions);
    const layout = saved ?? { step: 0, ...newLayout(opened.questions) };
    const restored =
      saved?.answers ??
      parsed.value.answers ??
      Array<QuizAnswer>(n).fill(null);
    openTest(opened);
    setOrder(layout.order);
    setRightColumns(layout.rightColumns);
    setStep(layout.step);
    setAnswers(restored);
    answersRef.current = restored;
    setStudentName(name);
    setDraft(null);

    // Dłuższa nieobecność liczy się jak opuszczenie okna, ale sama nigdy nie wstrzymuje
    // testu: awaria komputera nie może go odebrać.
    const limit = opened.leaveLimit ?? OLD_LEAVE_LIMIT;
    const room = limit === 0 || progress.leavesUsed + 1 < limit;
    tabSwitchesRef.current =
      progress.tabSwitches +
      (room && Date.now() - draft.seenAt > GAP_COUNTS_MS ? 1 : 0);
    goTo("running");
    applyProgress(progress); // może od razu przejść do „locked”
    void sync();
  };

  const startFresh = async () => {
    if (
      await confirmDialog({
        title: "Zacząć nowy test?",
        message: `Na tym komputerze jest rozpoczęty test: ${draft?.name ?? ""}. Jeśli to Twój test, wróć do niego.\n\nPo rozpoczęciu nowego nie da się tu wrócić do poprzedniego. Zapisane odpowiedzi zobaczy nauczyciel.`,
        confirmLabel: "Zaczynam nowy",
        cancelLabel: "Wstecz",
        tone: "danger",
      })
    ) {
      clearTestDraft(testId);
      resetToPin(null);
    }
  };

  // ------------------------------------------------------------ 3. wysłanie
  const pause = useCallback(
    (ms: number) =>
      new Promise<void>((resolve) => {
        const done = () => {
          window.clearTimeout(id);
          wakeRef.current = null;
          resolve();
        };
        const id = window.setTimeout(done, ms);
        wakeRef.current = done;
      }),
    [],
  );

  const submit = useCallback(
    async (reason: EndedReason = "completed") => {
      const current = testRef.current;
      if (!current || submittingRef.current || submittedRef.current) return;
      submittingRef.current = true;
      lastReasonRef.current = reason;
      goTo("submitting");
      setErrorMsg(null);
      if (reason === "time_up") await pause(Math.random() * TIME_UP_SPREAD_MS);

      // Brak sieci albo przeciążony serwer: ponawiamy sami, z rosnącym odstępem.
      for (let attempt = 0; aliveRef.current; attempt++) {
        const { data, error } = await getBrowserSupabase().rpc(
          "submit_attempt",
          {
            p_session_id: current.sessionId,
            p_answers: sanitizeAnswers(
              answersRef.current,
              current.questions.length,
            ),
            p_ended_reason: reason,
            p_tab_switches: tabSwitchesRef.current,
          },
        );
        if (!aliveRef.current) return;

        if (error && isRetryable(error)) {
          const wait = retryDelayMs(attempt);
          setRetryAt(Date.now() + wait);
          await pause(wait);
          setRetryAt(null);
          continue;
        }

        submittingRef.current = false;
        if (error) {
          // poprzednia próba dotarła, tylko odpowiedź zginęła po drodze
          if (isDuplicateAttempt(error)) {
            endedElsewhere();
            return;
          }
          const fatal = SESSION_ERRORS.some((x) => isError(error, x));
          if (fatal) {
            submittedRef.current = true;
            clearTestDraft(testId);
          }
          setCanRetry(!fatal);
          setSavedElsewhere(false);
          setErrorMsg(
            friendlyError(
              error,
              "Nie udało się zapisać wyniku. Spróbuj ponownie.",
            ),
          );
          goTo("error");
          return;
        }

        submittedRef.current = true;
        clearTestDraft(testId);
        leaveFullscreen();
        const parsed = parseSubmitResult(data);
        if (!parsed) {
          setCanRetry(false);
          setErrorMsg("Wynik zapisano, ale nie udało się go wyświetlić.");
          goTo("error");
          return;
        }
        setResult(parsed);
        goTo("done");
        return;
      }
    },
    [testId, goTo, pause, endedElsewhere],
  );

  // ------------------------------------------------------------ nadzór
  /** Szkic w przeglądarce: powrót po odświeżeniu w to samo miejsce. */
  const saveLocal = useCallback(() => {
    const current = testRef.current;
    // bez migracji 064 serwer nie odda pytań drugi raz, więc nie ma do czego wracać
    if (!current || current.leaveLimit === null || submittedRef.current) return;
    const now = Date.now();
    writeTestDraft(testId, {
      sessionId: current.sessionId,
      name: studentName,
      step,
      order,
      rightColumns,
      answers: answersRef.current,
      endsAt:
        endsAtRef.current === null
          ? now + current.timeLimitSec * 1000
          : endsAtRef.current - clockOffsetRef.current,
      seenAt: now,
    });
  }, [testId, studentName, step, order, rightColumns]);

  const { showWarning, dismissWarning, lastKind, fullscreenLeft } =
    useProctorGuard({
      active: phase === "running",
      onViolation: () => {
        tabSwitchesRef.current += 1;
        const used = tabSwitchesRef.current - leaveBaseRef.current;
        setLeavesUsed(used);
        if (leaveLimit > 0 && used >= leaveLimit) {
          // stara baza nie umie wstrzymać testu, więc zostaje dawne zakończenie
          if (test?.leaveLimit === null) {
            void submit("tab_switch");
            return;
          }
          setUnlocked(false);
          goTo("locked");
        }
        void sync();
      },
    });

  // Egzamin tylko w jednej karcie — druga dostaje ekran z informacją.
  const secondTab = useSingleTabLock(`test-${testId}`, phase !== "pin");

  // Odliczanie względem terminu z serwera (a nie zegara systemowego ucznia).
  // Wstrzymany test też ma swój koniec — czas nie staje.
  const ticking = phase === "running" || phase === "locked";
  useEffect(() => {
    if (!ticking) return;
    const tick = () => {
      if (showRemaining() !== 0) return;
      setTimedOut(true);
      void submit(phaseRef.current === "locked" ? "tab_switch" : "time_up");
    };
    tick();
    const id = window.setInterval(tick, 250);
    return () => window.clearInterval(id);
  }, [ticking, showRemaining, submit]);

  // Stałe uzgadnianie z serwerem: prostuje przestawiony zegar, zapisuje odpowiedzi,
  // a we wstrzymanym teście sprawdza, czy nauczyciel już wpuścił ucznia.
  useEffect(() => {
    if (!ticking) return;
    let id: number;
    const plan = () => {
      id = window.setTimeout(
        () => {
          void sync();
          plan();
        },
        jitterMs(phase === "locked" ? 8000 : SYNC_MS),
      );
    };
    plan();
    return () => window.clearTimeout(id);
  }, [ticking, phase, sync]);

  // Każda zmiana odpowiedzi: od razu do przeglądarki, po chwili na serwer.
  useEffect(() => {
    if (phase !== "running") return;
    saveLocal();
    const id = window.setTimeout(() => void sync(), SYNC_AFTER_CHANGE_MS);
    return () => window.clearTimeout(id);
  }, [phase, answers, saveLocal, sync]);

  // „Ostatnio widziany” — po powrocie wiadomo, jak długa była przerwa.
  useEffect(() => {
    if (!ticking) return;
    const id = window.setInterval(saveLocal, 5000);
    window.addEventListener("pagehide", saveLocal);
    return () => {
      window.clearInterval(id);
      window.removeEventListener("pagehide", saveLocal);
    };
  }, [ticking, saveLocal]);

  // Pytanie przeglądarki przed zamknięciem strony. Odpowiedzi nie przepadną,
  // ale czas płynie dalej, więc przypadkowe wyjście kosztuje.
  const unsent = ticking || phase === "submitting";
  useEffect(() => {
    if (!unsent) return;
    const onBeforeUnload = (e: BeforeUnloadEvent) => e.preventDefault();
    window.addEventListener("beforeunload", onBeforeUnload);
    return () => window.removeEventListener("beforeunload", onBeforeUnload);
  }, [unsent]);

  /** Nauczyciel wpuścił z powrotem: kliknięcie wraca na pełny ekran i do pytania. */
  const backFromLock = async () => {
    if (!(await enterFullscreen())) return;
    dismissWarning();
    setUnlocked(false);
    goTo("running");
  };

  const submitLocked = async () => {
    if (
      await confirmDialog({
        title: "Oddać test?",
        message:
          "Oddasz test z odpowiedziami, które masz teraz. Nie będzie można do niego wrócić.",
        confirmLabel: "Oddaję test",
        cancelLabel: "Czekam na nauczyciela",
      })
    )
      void submit("tab_switch");
  };

  const questionIndex = order[step] ?? 0;
  const setAnswer = (value: QuizAnswer) =>
    setAnswers((prev) => {
      const next = [...prev];
      next[questionIndex] = value;
      return next;
    });

  const answeredCount = useMemo(
    () => answers.filter(isAnswered).length,
    [answers],
  );

  const header = (
    <div className="text-center">
      {/* <p className="eyebrow">{"$ ./start-test"}</p> */}
      <h1 className="mt-2 text-2xl font-bold tracking-tight sm:text-3xl">
        {test?.title ?? title}
      </h1>
      <div className="mt-3 flex flex-wrap justify-center gap-2">
        <span className="chip">
          {total} {pluralPytania(total)}
        </span>
        <span className="chip">
          <Timer size={12} aria-hidden /> {Math.round(limitSec / 60)} min
        </span>
      </div>
    </div>
  );

  if (secondTab)
    return (
      <SecondTabBlocked title="Ten test jest już otwarty w innej karcie" />
    );

  // ================================================================ POWRÓT PO ODŚWIEŻENIU
  if (phase === "resume" && draft) {
    return (
      <div className="mx-auto max-w-md animate-fade-up">
        <div className="card p-6 text-center sm:p-8">
          {header}
          <RotateCcw size={36} className="mx-auto mt-6 text-accent" aria-hidden />
          <p className="mt-4 text-lg font-semibold">
            Masz rozpoczęty test: {draft.name}
          </p>
          <p className="mt-2 text-sm leading-relaxed text-muted">
            Odpowiedzi są zapisane, ale czas płynie dalej. Wrócisz do tego samego
            pytania.
          </p>
          {resumeError && (
            <p className="alert-error mt-4 text-left" role="alert">
              {resumeError}
            </p>
          )}
          <button
            type="button"
            className="btn-primary mt-6 w-full py-3"
            disabled={resuming}
            onClick={() => void resume()}
          >
            {resuming ? "Wczytywanie…" : "Wracam do testu"}
          </button>
          <button
            type="button"
            className="btn-ghost mt-3 w-full"
            disabled={resuming}
            onClick={() => void startFresh()}
          >
            To nie ja, zaczynam nowy
          </button>
        </div>
      </div>
    );
  }

  // ================================================================ PIN
  if (phase === "pin") {
    return (
      <div className="mx-auto max-w-md animate-fade-up">
        <div className="card p-6 sm:p-8">
          {header}
          <form
            className="mt-8"
            onSubmit={(e) => {
              e.preventDefault();
              void checkPin(pin);
            }}
            noValidate
          >
            <p className="label text-center">Wpisz PIN od nauczyciela</p>
            <div className="mt-3">
              <PinInput
                key={pinShake}
                value={pin}
                onChange={(v) => {
                  setPin(v);
                  if (pinError) setPinError(null);
                }}
                onComplete={(v) => void checkPin(v)}
                disabled={checkingPin}
                invalid={pinError !== null && pinShake > 0}
                autoFocus
              />
            </div>
            <div className="mt-4 min-h-[1.5rem] text-center" aria-live="polite">
              {pinError && <p className="text-sm text-danger">{pinError}</p>}
            </div>
            <button
              type="submit"
              className="btn-primary mt-2 w-full py-3"
              disabled={checkingPin || pin.length !== LIMITS.pinLength}
            >
              {checkingPin ? (
                "Sprawdzanie…"
              ) : (
                <>
                  Dalej <ArrowRight size={16} aria-hidden />
                </>
              )}
            </button>
          </form>
          <p className="mt-5 text-center text-xs leading-relaxed text-muted">
            PIN chroni test przed osobami spoza klasy. Nauczyciel może go
            zmienić przed każdą lekcją.
          </p>
        </div>
        <div className="mt-4 text-center">
          <Link
            href="/testy"
            className="text-sm text-muted transition hover:text-accent"
          >
            <ArrowLeft size={14} aria-hidden /> wszystkie testy
          </Link>
        </div>
      </div>
    );
  }

  // ================================================================ IMIĘ
  if (phase === "name") {
    return (
      <div className="mx-auto max-w-md animate-fade-up">
        <div className="card p-6 sm:p-8">
          {header}
          <div className="alert-ok mt-6 flex items-center justify-center gap-1.5">
            <Check size={15} aria-hidden /> PIN poprawny — możesz podejść do
            testu
          </div>
          <form onSubmit={start} className="mt-6 space-y-4" noValidate>
            <div>
              <label htmlFor="student-name" className="label">
                Twoje imię
              </label>
              <input
                id="student-name"
                className="input py-3 text-base"
                value={nameInput}
                onChange={(e) => {
                  setNameInput(e.target.value);
                  if (nameError) setNameError(null);
                }}
                maxLength={LIMITS.studentName.max}
                autoComplete="given-name"
                placeholder="np. Ania K."
                autoFocus
                aria-invalid={nameError !== null}
                aria-describedby={nameError ? "name-error" : undefined}
              />
              {nameError && (
                <p id="name-error" className="field-error">
                  {nameError}
                </p>
              )}
            </div>
            <button
              type="submit"
              className="btn-primary w-full py-3"
              disabled={starting}
            >
              {starting ? "Startowanie…" : "Rozpocznij test ▶"}
            </button>
          </form>
          <ul className="mt-4 space-y-1 text-left text-xs leading-relaxed text-muted">
            <li>• Test otworzy się na pełnym ekranie i musi w nim pozostać.</li>
            <li>
              • Zmiana karty lub przejście do innego okna są rejestrowane
              {leaveLimit === 0
                ? "."
                : test?.leaveLimit === null
                  ? "; za drugim razem test kończy się sam."
                  : `; opuszczenie nr ${leaveLimit} wstrzyma test do decyzji nauczyciela.`}
            </li>
            <li>
              • Czas liczy serwer — zmiana zegara w komputerze nic nie daje.
            </li>
            <li>
              • Pytania są w losowej kolejności, a do poprzedniego pytania nie
              można wrócić.
            </li>
            {test?.leaveLimit !== null && (
              <li>
                • Odpowiedzi zapisują się same. Po awarii otwórz ten test
                ponownie na tym samym komputerze.
              </li>
            )}
          </ul>
        </div>
      </div>
    );
  }

  // ================================================================ WYNIK
  if (phase === "done" && result && test) {
    const pct = Math.round((result.score / result.total) * 100);
    const r = 52;
    const circ = 2 * Math.PI * r;
    const verdict =
      pct >= 75
        ? "Świetny wynik"
        : pct >= 50
          ? "Nieźle, tak trzymaj"
          : "Warto powtórzyć materiał";
    return (
      <div className="mx-auto max-w-2xl animate-fade-up space-y-4">
        {result.endedReason === "tab_switch" && (
          <div className="alert-error text-center font-medium" role="alert">
            Test zakończony po przekroczeniu limitu opuszczeń okna. Pytania bez
            odpowiedzi zostały policzone jako błędne.
          </div>
        )}
        <div className="card p-6 text-center sm:p-8">
          <p className="eyebrow">
            {result.endedReason === "tab_switch"
              ? "// zakończony po opuszczeniu okna"
              : result.endedReason === "time_up" || timedOut
                ? "// czas minął"
                : "// test zakończony"}
          </p>
          <div className="relative mx-auto mt-5 h-36 w-36">
            <svg viewBox="0 0 120 120" className="h-full w-full -rotate-90">
              <defs>
                <linearGradient id="ring" x1="0" x2="1">
                  <stop offset="0%" stopColor="#2de2c1" />
                  <stop offset="100%" stopColor="#38bdf8" />
                </linearGradient>
              </defs>
              <circle
                cx="60"
                cy="60"
                r={r}
                fill="none"
                stroke="rgba(255,255,255,0.07)"
                strokeWidth="10"
              />
              <circle
                cx="60"
                cy="60"
                r={r}
                fill="none"
                stroke="url(#ring)"
                strokeWidth="10"
                strokeLinecap="round"
                strokeDasharray={circ}
                strokeDashoffset={circ * (1 - pct / 100)}
                className="transition-[stroke-dashoffset] duration-1000 ease-out"
              />
            </svg>
            <div className="absolute inset-0 flex flex-col items-center justify-center">
              <span className="font-mono text-3xl font-bold">
                {result.score}/{result.total}
              </span>
              <span className="font-mono text-sm text-accent">{pct}%</span>
            </div>
          </div>
          <p className="mt-4 text-xl font-semibold">{verdict}</p>
          <p className="mt-1 text-muted">
            {studentName} · czas {formatDuration(result.durationSec)}
          </p>
          {result.tabSwitchCount > 0 && (
            <p className="mt-2 text-sm text-warn">
              Opuszczenia okna w trakcie testu: {result.tabSwitchCount}
            </p>
          )}
        </div>

        <ol className="card divide-y divide-white/[0.06] overflow-hidden">
          {test.questions.map((q, i) => {
            const ok = result.results[i] === true;
            const given = answers[i];
            return (
              <li key={i} className="flex items-start gap-3 p-4 sm:p-5">
                <span
                  className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-full font-mono text-sm font-bold ${
                    ok ? "bg-accent/15 text-accent" : "bg-danger/15 text-danger"
                  }`}
                  aria-label={ok ? "poprawna" : "błędna"}
                  role="img"
                >
                  {ok ? (
                    <Check size={14} aria-hidden />
                  ) : (
                    <X size={14} aria-hidden />
                  )}
                </span>
                <div className="min-w-0">
                  <p className="font-mono text-xs text-muted">
                    pytanie {i + 1}
                  </p>
                  <p className="mt-0.5 break-words leading-snug">{q.text}</p>
                  {q.type === "multi" ? (
                    <p className="mt-1.5 break-words text-sm text-muted">
                      Zaznaczono:{" "}
                      <span className={ok ? "text-accent" : "text-fg"}>
                        {Array.isArray(given) && given.length > 0
                          ? given.filter((g) => g !== null).join(", ")
                          : "— nic —"}
                      </span>
                    </p>
                  ) : q.type === "gaps" ? (
                    <ul className="mt-1.5 space-y-0.5 text-sm text-muted">
                      {Array.from({ length: gapsInCode(q.code) }, (_, gi) => (
                        <li key={gi} className="break-words">
                          <span className="font-mono">[[{gi + 1}]]</span>{" "}
                          <span className="text-muted">→</span>{" "}
                          <span className={ok ? "text-accent" : "text-fg"}>
                            {(Array.isArray(given) && given[gi]) || "— brak —"}
                          </span>
                        </li>
                      ))}
                    </ul>
                  ) : q.type === "matching" ? (
                    <ul className="mt-1.5 space-y-0.5 text-sm text-muted">
                      {q.left.map((leftItem, li) => (
                        <li key={leftItem} className="break-words">
                          {leftItem} <span className="text-muted">→</span>{" "}
                          <span className="text-fg">
                            {(Array.isArray(given) && given[li]) || "— brak —"}
                          </span>
                        </li>
                      ))}
                    </ul>
                  ) : (
                    <p className="mt-1.5 break-words text-sm text-muted">
                      Twoja odpowiedź:{" "}
                      <span className={ok ? "text-accent" : "text-fg"}>
                        {typeof given === "string" && given !== ""
                          ? given
                          : "— brak —"}
                      </span>
                    </p>
                  )}
                </div>
              </li>
            );
          })}
        </ol>
        <p className="text-center text-xs text-muted">
          Poprawne odpowiedzi nie są pokazywane — test można powtórzyć.
        </p>
        <div className="flex justify-center">
          <Link href="/testy" className="btn-ghost">
            <ArrowLeft size={14} aria-hidden /> wróć do listy testów
          </Link>
        </div>
      </div>
    );
  }

  // ================================================================ BŁĄD
  if (phase === "error") {
    return (
      <div className="card mx-auto max-w-md animate-fade-up p-8 text-center">
        {savedElsewhere ? (
          <CircleCheckBig size={32} className="mx-auto text-accent" aria-hidden />
        ) : (
          <TriangleAlert size={32} className="mx-auto text-warn" aria-hidden />
        )}
        <p className="mt-3 text-lg font-semibold">
          {savedElsewhere ? "Test oddany" : "Coś poszło nie tak"}
        </p>
        <p className="mt-1 text-muted">{errorMsg}</p>
        <div className="mt-6 flex flex-wrap justify-center gap-3">
          {canRetry && (
            <button
              type="button"
              className="btn-primary"
              onClick={() => void submit(lastReasonRef.current)}
            >
              Spróbuj ponownie
            </button>
          )}
          <Link href="/testy" className="btn-ghost">
            Lista testów
          </Link>
        </div>
      </div>
    );
  }

  // ================================================================ WSTRZYMANY
  if (phase === "locked") {
    return (
      <div className="card mx-auto max-w-md animate-fade-up border-warn/50 p-6 text-center sm:p-8">
        <CirclePause size={40} className="mx-auto text-warn" aria-hidden />
        <h1 className="mt-4 text-2xl font-bold">
          {unlocked ? "Możesz wrócić do testu" : "Test wstrzymany"}
        </h1>
        <p className="mt-3 leading-relaxed text-muted">
          {unlocked
            ? "Nauczyciel wpuścił Cię z powrotem. Odpowiedzi są na miejscu."
            : `${studentName}, okno testu zostało opuszczone za dużo razy. Zgłoś się do nauczyciela, może wpuścić Cię z powrotem. Odpowiedzi są zapisane.`}
        </p>
        <p className="mt-4 text-sm text-muted">
          Czas płynie dalej, zostało{" "}
          <span className="font-mono text-warn">{formatDuration(remaining)}</span>
        </p>
        {unlocked ? (
          <button
            type="button"
            className="btn-primary mt-6 w-full py-3"
            onClick={() => void backFromLock()}
          >
            Wracam do testu
          </button>
        ) : (
          <>
            <p className="mt-6 animate-pulse text-sm text-muted">
              Czekam na decyzję nauczyciela, strona sprawdza ją sama…
            </p>
            <button
              type="button"
              className="btn-ghost mt-4 w-full"
              onClick={() => void submitLocked()}
            >
              Oddaję test teraz
            </button>
          </>
        )}
      </div>
    );
  }

  // ================================================================ PYTANIA
  if (!test) return null;
  const q = test.questions[questionIndex];
  if (!q) return null;
  const answer = answers[questionIndex] ?? null;
  const isLast = step === total - 1;
  const lowTime = remaining <= 30;
  const busy = phase === "submitting";
  const timePct = limitSec > 0 ? (remaining / limitSec) * 100 : 0;

  return (
    <div className="mx-auto max-w-3xl space-y-4">
      {phase === "running" && showWarning && (
        <ProctorWarning
          kind={lastKind}
          consequence={leaveConsequence(
            leavesUsed,
            leaveLimit,
            test.leaveLimit === null
              ? "zakończy test automatycznie"
              : "wstrzyma test",
          )}
          onConfirm={dismissWarning}
          onReturnFullscreen={() => void enterFullscreen()}
        />
      )}
      {phase === "running" && !showWarning && fullscreenLeft !== null && (
        <FullscreenReturn
          secondsLeft={fullscreenLeft}
          onReturn={() => void enterFullscreen()}
        />
      )}
      {retryAt !== null && (
        <RetryNotice
          at={retryAt}
          text="Serwer nie odpowiada. Odpowiedzi są bezpieczne na tym komputerze, nie zamykaj strony."
          onNow={() => wakeRef.current?.()}
        />
      )}

      {/* pasek: tytuł + zegar */}
      <div className="card overflow-hidden">
        <div className="flex items-center justify-between gap-3 p-4">
          <div className="min-w-0">
            <p className="truncate font-semibold">{test.title}</p>
            <p className="flex items-center gap-1.5 truncate text-sm text-muted">
              <User size={14} aria-hidden /> {studentName}
            </p>
          </div>
          <div
            className={`shrink-0 rounded-xl border px-3.5 py-1.5 font-mono text-xl font-bold tabular-nums sm:text-2xl ${
              lowTime
                ? "animate-pulse border-danger/60 bg-danger/10 text-danger"
                : "border-accent/40 bg-accent/5 text-accent"
            }`}
            role="timer"
            aria-label="Pozostały czas"
          >
            {formatDuration(remaining)}
          </div>
        </div>
        <div className="h-1 bg-white/[0.05]">
          <div
            className={`h-full transition-[width] duration-300 ${lowTime ? "bg-danger" : "bg-accent"}`}
            style={{ width: `${timePct}%` }}
          />
        </div>
      </div>

      {/* postęp — bez nawigacji wstecz: do poprzednich pytań nie można wrócić */}
      <ProgressBar
        value={step + 1}
        max={total}
        label={`pytanie ${step + 1} z ${total}`}
        size="sm"
      />

      {/* pytanie */}
      <div key={step} className="card animate-fade-up p-5 sm:p-8">
        <div className="flex items-center justify-between gap-2">
          <span className="eyebrow">
            pytanie {step + 1} z {total}
          </span>
          <span className="chip">{TYPE_HINT[q.type]}</span>
        </div>
        <h2 className="mt-4 break-words text-xl font-semibold leading-snug sm:text-2xl">
          {q.text}
        </h2>
        {(q.type === "closed" || q.type === "input") && q.image && (
          // eslint-disable-next-line @next/next/no-img-element -- obrazek przychodzi jako data URI w treści pytania
          <img
            src={q.image}
            alt={q.alt || "Ilustracja do pytania"}
            className="mt-4 max-h-[22rem] max-w-full rounded-xl border border-line bg-white/[0.02]"
          />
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
                const style =
                  OPTION_STYLES[i % OPTION_STYLES.length] ?? OPTION_STYLES[0];
                return (
                  <button
                    key={i}
                    type="button"
                    role="radio"
                    aria-checked={selected}
                    disabled={busy}
                    onClick={() => setAnswer(opt)}
                    className={`group flex min-h-[3.75rem] items-center gap-3 rounded-xl border-2 p-3 text-left transition active:scale-[0.99]
                      focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/70 ${
                        selected
                          ? style.ring
                          : "border-line bg-bg/50 hover:border-white/20 hover:bg-white/[0.03]"
                      }`}
                  >
                    <span
                      className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg font-mono text-sm font-bold ${style.badge} ${
                        selected ? "" : "opacity-80 group-hover:opacity-100"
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

          {q.type === "select" && (
            <select
              className="input py-3 text-base"
              value={typeof answer === "string" ? answer : ""}
              disabled={busy}
              onChange={(e) =>
                setAnswer(e.target.value === "" ? null : e.target.value)
              }
              aria-label="Wybierz odpowiedź"
            >
              <option value="">— wybierz odpowiedź —</option>
              {q.options.map((opt, i) => (
                <option key={i} value={opt}>
                  {opt}
                </option>
              ))}
            </select>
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
              <div className="grid gap-3 sm:grid-cols-2" role="group" aria-label="Odpowiedzi">
                {q.options.map((opt, i) => {
                  const wybrane = Array.isArray(answer) ? answer : [];
                  const selected = wybrane.includes(opt);
                  const style = OPTION_STYLES[i % OPTION_STYLES.length] ?? OPTION_STYLES[0];
                  return (
                    <button
                      key={i}
                      type="button"
                      role="checkbox"
                      aria-checked={selected}
                      disabled={busy}
                      onClick={() =>
                        setAnswer(
                          selected
                            ? wybrane.filter((o) => o !== opt)
                            : [...wybrane.filter((o): o is string => o !== null), opt],
                        )
                      }
                      className={`group flex min-h-[3.75rem] items-center gap-3 rounded-xl border-2 p-3 text-left transition active:scale-[0.99]
                        focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/70 ${
                          selected
                            ? style.ring
                            : "border-line bg-bg/50 hover:border-white/20 hover:bg-white/[0.03]"
                        }`}
                    >
                      <span
                        className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border-2 font-mono text-sm font-bold ${
                          selected ? style.badge + " border-transparent" : "border-line text-muted"
                        }`}
                        aria-hidden
                      >
                        {selected ? <Check size={16} /> : String.fromCharCode(65 + i)}
                      </span>
                      <span className="break-words text-[15px] font-medium">{opt}</span>
                    </button>
                  );
                })}
              </div>
              <p className="mt-3 text-xs text-muted">
                Poprawna może być więcej niż jedna odpowiedź. Punkt jest za komplet — zaznacz
                wszystkie właściwe i żadnej zbędnej.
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
              right={rightColumns[questionIndex] ?? q.right}
              value={
                Array.isArray(answer)
                  ? answer
                  : Array.from(
                      { length: q.left.length },
                      (): string | null => null,
                    )
              }
              onChange={(next) => setAnswer(next)}
              disabled={busy}
            />
          )}
        </div>
      </div>

      <div className="flex items-center justify-between gap-3">
        <span className="chip">
          odpowiedzi: {answeredCount}/{total}
        </span>
        {isLast ? (
          <button
            type="button"
            className="btn-primary px-6"
            disabled={busy}
            onClick={() => void submit("completed")}
          >
            {busy ? (
              "Zapisywanie…"
            ) : (
              <>
                Zakończ test <Check size={16} aria-hidden />
              </>
            )}
          </button>
        ) : (
          <button
            type="button"
            className="btn-primary px-6"
            disabled={busy}
            onClick={() => setStep((s) => s + 1)}
          >
            Dalej <ArrowRight size={16} aria-hidden />
          </button>
        )}
      </div>
      <p className="text-center text-xs text-muted">
        Po przejściu dalej nie można wrócić do poprzedniego pytania ani zmienić
        odpowiedzi.
      </p>
    </div>
  );
}
