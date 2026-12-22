"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { IdeWorkspace } from "@/components/practical/IdeWorkspace";
import { PeerReview } from "@/components/practical/PeerReview";
import {
  BackupScreen,
  ConnectingScreen,
  endingNote,
  JoinScreen,
  LobbyScreen,
  MessageCard,
  SubmittedScreen,
} from "@/components/practical/StudentScreens";
import { FullscreenReturn, leaveConsequence, ProctorWarning } from "@/components/tests/ProctorWarning";
import { RetryNotice } from "@/components/tests/RetryNotice";
import { SecondTabBlocked } from "@/components/tests/SecondTabBlocked";
import { confirmDialog } from "@/lib/dialog";
import { friendlyError } from "@/lib/errors";
import { deviceId, isError, isMissingFunction, isRetryable, jitterMs, retryDelayMs } from "@/lib/exam";
import { useProctorGuard, type ProctorKind } from "@/lib/hooks/useProctorGuard";
import { useSingleTabLock } from "@/lib/hooks/useSingleTabLock";
import { withTaskAssets, withoutTaskAssets } from "@/lib/practical/assets";
import {
  forgetBackup,
  forgetWork,
  readBackup,
  readToken,
  readUnsaved,
  writeBackup,
  writeToken,
  writeUnsaved,
  type WorkBackup,
} from "@/lib/practical/localWork";
import {
  parseAttemptState,
  parseEvent,
  parseJoin,
  parseLateFiles,
  parsePeerState,
  parsePracticalTime,
  parseSave,
  parseSubmit,
} from "@/lib/practical/parse";
import { createSaver, type SaveStatus, type SendResult } from "@/lib/practical/saver";
import { validateFiles, validatePracticalName } from "@/lib/practical/validation";
import { getBrowserSupabase } from "@/lib/supabase/client";
import { formatClock } from "@/lib/tests";
import { validatePin } from "@/lib/validation";
import type { AttemptState, PracticalEndedReason, PracticalTime, ProjectFile } from "@/types/practical";
import { Lock } from "lucide-react";

/** Co ile pytamy serwer o czas i stan pracy (z rozrzutem ±15%). */
const WORK_POLL_MS = 15000;
const LOBBY_POLL_MS = 5000;
const SUBMITTED_POLL_MS = 10000;
/** Dłuższa nieobecność przed powrotem do pracy liczy się jak opuszczenie okna. */
const GAP_COUNTS_MS = 30000;
/** Po końcu czasu cała klasa oddaje naraz — rozkładamy to na kilka sekund. */
const TIME_UP_SPREAD_MS = 3000;
const LATE_FILES_TRIES = 4;

const RESET_SEC = 20;
/** Po zakończeniu za opuszczenie okna czekamy dłużej: nauczyciel może pracę przywrócić. */
const RESET_AFTER_LEAVE_SEC = 120;

const WORK_GONE = "Ta praca została otwarta na innym komputerze albo usunięta. Wpisz PIN, żeby dołączyć jeszcze raz.";

/**
 * `connecting` — wczytujemy rozpoczętą pracę, `backup` — pytamy, czy to praca tej osoby,
 * `ending` — nauczyciel zakończył sesję, dosyłamy ostatnie zmiany.
 */
type Phase = "join" | "connecting" | "backup" | "lobby" | "working" | "ending" | "submitted" | "finished";

type EventType = "start" | "rejoin" | "tab_hidden" | "focus_lost" | "fullscreen_exit" | "large_paste";
type PendingEvent = { type: EventType; details: { length: number; file: string } | Record<string, never> };

const LEAVE_EVENT: Record<ProctorKind, EventType> = {
  tab: "tab_hidden",
  focus: "focus_lost",
  fullscreen: "fullscreen_exit",
};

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
  if (document.fullscreenElement) void document.exitFullscreen().catch(() => undefined);
};

export function PracticalStudent() {
  const [phase, setPhase] = useState<Phase>("join");
  const [state, setState] = useState<AttemptState | null>(null);
  const [files, setFiles] = useState<ProjectFile[]>([]);

  // ekran dołączania
  const [pin, setPin] = useState("");
  const [name, setName] = useState("");
  const [joinError, setJoinError] = useState<string | null>(null);
  const [joining, setJoining] = useState(false);
  const [pinShake, setPinShake] = useState(0);

  // powrót do rozpoczętej pracy
  const [backup, setBackup] = useState<WorkBackup | null>(null);
  const [resumed, setResumed] = useState(false);
  const [loadRetryAt, setLoadRetryAt] = useState<number | null>(null);

  // praca
  const [saveStatus, setSaveStatus] = useState<SaveStatus>("idle");
  const [lastSavedAt, setLastSavedAt] = useState<string | null>(null);
  const [remainingSec, setRemainingSec] = useState<number | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [leaves, setLeaves] = useState({ used: 0, limit: 0 });
  /** trwa oddawanie pracy; `retryAt` = kiedy kolejna próba (null = właśnie wysyłamy) */
  const [sending, setSending] = useState<{ retryAt: number | null } | null>(null);

  // po oddaniu
  const [ending, setEnding] = useState<{ reason: PracticalEndedReason | null; lost: boolean }>({ reason: null, lost: false });
  const [resetIn, setResetIn] = useState(RESET_SEC);
  // ocenianie koleżeńskie po oddaniu (046): czy sesja je ma — i token, którym się ocenia
  const [peer, setPeer] = useState<{ mode: "checking" | "off" | "on"; token: string | null }>({
    mode: "checking",
    token: null,
  });

  /** numer wczytania — spóźniona odpowiedź starszego nie może cofnąć ucznia do poczekalni */
  const loadIdRef = useRef(0);
  /** Klucz do pracy. Zmiana lub brak = odpowiedzi serwera na starsze pytania są nieważne. */
  const tokenRef = useRef<string | null>(null);
  const stateRef = useRef<AttemptState | null>(null);
  const filesRef = useRef<ProjectFile[]>([]);
  const taskFilesRef = useRef<ProjectFile[]>([]);
  const clockOffsetRef = useRef(0); // czas serwera minus czas przeglądarki
  const endsAtRef = useRef<number | null>(null);
  /** uczeń kliknął „Rozpocznij pracę” (także przed odświeżeniem strony) */
  const startedRef = useRef(false);
  /** edytor był otwarty od ostatniego wczytania, więc treść z ekranu jest nowsza niż na serwerze */
  const editingRef = useRef(false);
  /** wrócił po dłuższej przerwie — zgłaszamy to przy wejściu do edytora */
  const awayRef = useRef(false);
  const closedRef = useRef(false);
  const submittingRef = useRef(false);
  const eventsRef = useRef<PendingEvent[]>([]);
  const sendingEventsRef = useRef(false);
  /** budzi wszystkie czekające ponowienia („Spróbuj teraz”, powrót internetu) */
  const sleepersRef = useRef(new Set<() => void>());

  const sendFilesRef = useRef<() => Promise<SendResult>>(async () => "stop");
  const [saver] = useState(() => createSaver({ send: () => sendFilesRef.current(), onStatus: setSaveStatus }));

  const pause = useCallback(
    (ms: number) =>
      new Promise<void>((resolve) => {
        const done = () => {
          window.clearTimeout(id);
          sleepersRef.current.delete(done);
          resolve();
        };
        const id = window.setTimeout(done, ms);
        sleepersRef.current.add(done);
      }),
    [],
  );
  const wakeAll = useCallback(() => {
    for (const wake of [...sleepersRef.current]) wake();
  }, []);

  const ownFiles = useCallback(() => withoutTaskAssets(filesRef.current, taskFilesRef.current), []);

  /** Treść z ekranu, gdy serwer jej nie przyjął: odświeżenie strony nie może jej zabrać. */
  const keepUnsaved = useCallback(() => {
    const attemptId = stateRef.current?.attemptId;
    if (attemptId && !closedRef.current && saver.dirty())
      writeUnsaved({ attemptId, at: Date.now() + clockOffsetRef.current, files: ownFiles() });
  }, [ownFiles, saver]);

  /** Kopia dostępu na wypadek awarii przeglądarki; `seenAt` mówi potem, jak długa była przerwa. */
  const touchBackup = useCallback(() => {
    const token = tokenRef.current;
    const current = stateRef.current;
    if (!token || !current || closedRef.current) return;
    writeBackup({ token, name: current.studentName, started: startedRef.current, seenAt: Date.now() });
  }, []);

  // ------------------------------------------------------------- stan z serwera
  const applyState = useCallback(
    (next: AttemptState) => {
      const writing = next.status === "in_progress" && next.session.status === "active";
      const unsaved = writing ? readUnsaved(next.attemptId, next.lastSavedAt) : null;
      // serwer nie powtarza obrazów zadania w plikach ucznia — dokładamy je z zadania
      const merged = withTaskAssets(unsaved ?? next.files, next.task.files);
      stateRef.current = next;
      filesRef.current = merged;
      taskFilesRef.current = next.task.files;
      clockOffsetRef.current = Date.parse(next.session.serverNow) - Date.now();
      endsAtRef.current = next.session.endsAt ? Date.parse(next.session.endsAt) : null;
      closedRef.current = next.status !== "in_progress";
      submittingRef.current = false;
      editingRef.current = false;
      if (next.lastSavedAt !== null) startedRef.current = true;

      saver.reset();
      if (unsaved !== null) saver.change(); // niedokończony zapis sprzed odświeżenia

      setState(next);
      setFiles(merged);
      setLastSavedAt(next.lastSavedAt);
      setLeaves({ used: next.leavesUsed, limit: next.session.leaveLimit });
      setResumed(startedRef.current);
      setSending(null);
      setRemainingSec(null);

      if (closedRef.current) {
        forgetBackup();
        setEnding({ reason: next.endedReason, lost: false });
        setResetIn(next.endedReason === "tab_switch" ? RESET_AFTER_LEAVE_SEC : RESET_SEC);
        setPhase("submitted");
      } else {
        touchBackup();
        setPhase(next.session.status === "finished" ? "finished" : "lobby");
      }
    },
    [saver, touchBackup],
  );

  /**
   * Powrót do ekranu wyboru egzaminu (wpisania PIN-u). Czyścimy token podejścia
   * i całą pracę z pamięci, żeby kolejny uczeń przy tym komputerze zaczynał
   * od zera i nie wszedł w cudze podejście.
   */
  const resetToJoin = useCallback(
    (message: string | null = null) => {
      saver.stop();
      forgetWork();
      tokenRef.current = null;
      stateRef.current = null;
      filesRef.current = [];
      taskFilesRef.current = [];
      eventsRef.current = [];
      endsAtRef.current = null;
      clockOffsetRef.current = 0;
      startedRef.current = false;
      editingRef.current = false;
      awayRef.current = false;
      closedRef.current = false;
      submittingRef.current = false;
      wakeAll(); // czekające ponowienia zobaczą zmianę tokenu i się skończą

      setState(null);
      setFiles([]);
      setPin("");
      setName("");
      setJoinError(message);
      setBackup(null);
      setResumed(false);
      setNotice(null);
      setSending(null);
      setSaveStatus("idle");
      setLastSavedAt(null);
      setRemainingSec(null);
      setResetIn(RESET_SEC);
      setPeer({ mode: "checking", token: null });
      setPhase("join");
      leaveFullscreen();
    },
    [saver, wakeAll],
  );

  /** Wczytanie pracy. Dostęp kasujemy tylko wtedy, gdy serwer wprost mówi, że tej pracy nie ma. */
  const load = useCallback(
    async (token: string) => {
      tokenRef.current = token;
      const id = ++loadIdRef.current;
      const mine = () => tokenRef.current === token && loadIdRef.current === id;
      setLoadRetryAt(null);
      setPhase("connecting");
      for (let attempt = 0; ; attempt++) {
        const { data, error } = await getBrowserSupabase().rpc("practical_state", { p_token: token });
        if (!mine()) return;
        const parsed = error ? null : parseAttemptState(data);
        if (parsed) {
          applyState(parsed);
          return;
        }
        if (isError(error, "attempt_invalid")) {
          resetToJoin(WORK_GONE);
          return;
        }
        const wait = retryDelayMs(attempt);
        setLoadRetryAt(Date.now() + wait);
        await pause(wait);
        if (!mine()) return;
        setLoadRetryAt(null);
      }
    },
    [applyState, pause, resetToJoin],
  );

  // Po otwarciu strony: praca z tej karty wczytuje się sama, a praca po awarii przeglądarki
  // czeka na potwierdzenie, bo przy komputerze może siedzieć już ktoś inny.
  useEffect(() => {
    const saved = readBackup();
    const token = readToken();
    if (saved && (token === null || token === saved.token)) {
      startedRef.current = saved.started;
      awayRef.current = saved.started && Date.now() - saved.seenAt > GAP_COUNTS_MS;
    }
    if (token) {
      void load(token);
    } else if (saved) {
      tokenRef.current = saved.token;
      setPhase("connecting");
      void (async () => {
        const { data, error } = await getBrowserSupabase().rpc("practical_time", { p_token: saved.token });
        if (tokenRef.current !== saved.token) return;
        const time = error ? null : parsePracticalTime(data);
        const over = time !== null && (time.attemptStatus !== "in_progress" || time.sessionStatus === "finished");
        if (over || isError(error, "attempt_invalid")) {
          resetToJoin();
          return;
        }
        setBackup(saved);
        setPhase("backup");
      })();
    }
    return () => {
      tokenRef.current = null;
      saver.stop();
    };
  }, [load, resetToJoin, saver]);

  const forgetOldWork = async () => {
    if (
      await confirmDialog({
        title: "Zostawić tę pracę?",
        message:
          "Jeśli to Twoja praca, nie wrócisz do niej z tego ekranu. Kod zostanie na serwerze, a dostęp może przywrócić nauczyciel.",
        confirmLabel: "To nie moja praca",
        cancelLabel: "Wstecz",
        tone: "danger",
      })
    )
      resetToJoin();
  };

  // ------------------------------------------------------------- dołączanie
  const join = async (e: React.FormEvent) => {
    e.preventDefault();
    if (joining) return;
    const pinCheck = validatePin(pin);
    if (!pinCheck.ok) {
      setJoinError(pinCheck.error);
      return;
    }
    const nameCheck = validatePracticalName(name);
    if (!nameCheck.ok) {
      setJoinError(nameCheck.error);
      return;
    }

    setJoining(true);
    setJoinError(null);
    const args = { p_pin: pinCheck.value, p_name: nameCheck.value };
    let { data, error } = await getBrowserSupabase().rpc("practical_join", { ...args, p_device: deviceId() });
    // baza bez migracji 064 nie zna trzeciego parametru
    if (isMissingFunction(error)) ({ data, error } = await getBrowserSupabase().rpc("practical_join", args));
    setJoining(false);

    if (error) {
      setJoinError(
        isError(error, "invalid_name")
          ? "Imię może zawierać tylko litery, spację, myślnik i apostrof."
          : friendlyError(error, "Nie udało się dołączyć. Spróbuj ponownie."),
      );
      return;
    }
    const parsed = parseJoin(data);
    if (!parsed) {
      setJoinError("Nie udało się dołączyć do sesji.");
      return;
    }
    if (!parsed.ok) {
      if (parsed.reason === "bad_pin") {
        setPin("");
        setPinShake((n) => n + 1);
      }
      setJoinError(
        parsed.reason === "bad_pin"
          ? "Nie ma sesji z takim PIN-em. Zapytaj nauczyciela."
          : parsed.reason === "session_ended"
            ? "Czas tej sesji już minął — nie można dołączyć."
            : parsed.reason === "name_taken"
              ? "To imię jest już zajęte w tej sesji — dopisz pierwszą literę nazwiska. Jeśli to Twoja praca po awarii komputera, poproś nauczyciela o „Przywróć pracę” i dołącz jeszcze raz."
              : "Zbyt wiele prób. Odczekaj minutę.",
      );
      return;
    }

    tokenRef.current = parsed.attemptToken;
    writeToken(parsed.attemptToken);
    setNotice(null);
    applyState(parsed.state);
  };

  // ------------------------------------------------------------- koniec pracy
  /**
   * Praca jest już zamknięta na serwerze. Gdy zamknął ją nauczyciel, a w edytorze zostało coś
   * niezapisanego, dosyłamy to PRZED ekranem końcowym: tam rusza ocena koleżeńska, a po
   * przydzieleniu cudzej pracy serwer nie przyjmie już zmian we własnej.
   */
  const close = useCallback(
    async (reason: PracticalEndedReason | null) => {
      const token = tokenRef.current;
      if (!token || closedRef.current) return;
      closedRef.current = true;
      submittingRef.current = false;
      saver.stop();
      eventsRef.current = [];
      let lost = false;
      if ((reason === "teacher_ended" || reason === null) && saver.dirty() && validateFiles(filesRef.current).ok) {
        lost = true;
        setPhase("ending");
        for (let attempt = 0; attempt < LATE_FILES_TRIES; attempt++) {
          if (attempt > 0) await pause(retryDelayMs(attempt - 1));
          if (tokenRef.current !== token) return;
          const { data, error } = await getBrowserSupabase().rpc("practical_late_files", {
            p_token: token,
            p_files: ownFiles(),
          });
          if (!error) lost = !parseLateFiles(data);
          if (!isRetryable(error)) break;
        }
        if (tokenRef.current !== token) return;
      }
      forgetBackup();
      setSending(null);
      setNotice(null);
      setEnding({ reason, lost });
      setResetIn(reason === "tab_switch" || lost ? RESET_AFTER_LEAVE_SEC : RESET_SEC);
      setPhase("submitted");
      leaveFullscreen();
    },
    [ownFiles, pause, saver],
  );

  /** Czas i stan pracy według serwera; `null` = nie wiadomo (sieć). */
  const askTime = useCallback(async (): Promise<PracticalTime | null> => {
    const token = tokenRef.current;
    if (!token) return null;
    const { data, error } = await getBrowserSupabase().rpc("practical_time", { p_token: token });
    if (tokenRef.current !== token) return null;
    if (isError(error, "attempt_invalid")) {
      resetToJoin(WORK_GONE);
      return null;
    }
    const time = error ? null : parsePracticalTime(data);
    if (time) {
      clockOffsetRef.current = time.serverNow - Date.now();
      if (time.endsAt !== null) endsAtRef.current = time.endsAt;
    }
    return time;
  }, [resetToJoin]);

  /**
   * Uzgodnienie z serwerem w poczekalni i podczas pracy: start sesji, przestawiony zegar,
   * a przede wszystkim „Zakończ sesję” kliknięte przez nauczyciela.
   */
  const sync = useCallback(async () => {
    if (closedRef.current) return;
    const time = await askTime();
    if (time === null || closedRef.current) return;
    if (time.attemptStatus !== "in_progress") {
      void close(time.endedReason);
      return;
    }
    if (time.sessionStatus === "finished") {
      saver.stop();
      setPhase("finished");
      return;
    }
    touchBackup();
    if (eventsRef.current.length === 0) setLeaves({ used: time.leavesUsed, limit: time.leaveLimit });
    // nauczyciel właśnie wystartował — obrazy zadania serwer oddaje dopiero teraz
    if (time.sessionStatus === "active" && stateRef.current?.session.status === "lobby") {
      const token = tokenRef.current;
      if (!token) return;
      const { data, error } = await getBrowserSupabase().rpc("practical_state", { p_token: token });
      const parsed = error ? null : parseAttemptState(data);
      if (parsed && tokenRef.current === token && stateRef.current?.session.status === "lobby") applyState(parsed);
    }
  }, [askTime, close, applyState, saver, touchBackup]);

  // ------------------------------------------------------------- oddanie
  const submit = useCallback(
    async (reason: PracticalEndedReason) => {
      const token = tokenRef.current;
      if (!token || closedRef.current || submittingRef.current) return;
      submittingRef.current = true;
      const mine = () => tokenRef.current === token && submittingRef.current && !closedRef.current;
      const backToWork = (message: string | null) => {
        submittingRef.current = false;
        setSending(null);
        setNotice(message);
        saver.resume();
      };
      saver.stop();
      setSending({ retryAt: null });

      if (reason === "time_up") {
        await pause(Math.random() * TIME_UP_SPREAD_MS);
        // przestawiony zegar komputera nie może oddać pracy przed czasem
        const time = await askTime();
        if (!mine()) return;
        if (time?.endsAt && time.endsAt - time.serverNow > TIME_UP_SPREAD_MS) {
          backToWork(null);
          return;
        }
      }

      // W automatycznym oddaniu złe pliki nie mogą zatrzymać pracy — zostaje wtedy ostatni zapis.
      let useFiles = editingRef.current || saver.dirty();
      for (let attempt = 0; mine(); attempt++) {
        const check = validateFiles(filesRef.current);
        if (!check.ok && reason === "completed") {
          backToWork(check.error);
          return;
        }
        const { data, error } = await getBrowserSupabase().rpc("practical_submit", {
          p_token: token,
          p_files: useFiles && check.ok ? ownFiles() : null,
          p_reason: reason,
        });
        if (!mine()) return;
        if (!error) {
          const parsed = parseSubmit(data);
          // pracę zamknięto wcześniej (np. „Zakończ sesję”), więc te pliki nie zostały przyjęte
          const refused = parsed?.already || parsed?.endedReason === "teacher_ended";
          if (!refused) saver.reset();
          void close(parsed?.endedReason ?? reason);
          return;
        }
        if (isError(error, "attempt_invalid")) {
          resetToJoin(WORK_GONE);
          return;
        }
        if (isError(error, "session_not_active")) {
          await sync();
          if (!mine()) return;
        } else if (!isRetryable(error)) {
          if (reason === "completed") {
            backToWork(friendlyError(error, "Nie udało się oddać pracy. Spróbuj jeszcze raz."));
            return;
          }
          useFiles = false;
        }
        const wait = retryDelayMs(attempt);
        setSending({ retryAt: Date.now() + wait });
        await pause(wait);
        if (!mine()) return;
        setSending({ retryAt: null });
      }
    },
    [askTime, close, ownFiles, pause, resetToJoin, saver, sync],
  );

  // ------------------------------------------------------------- zapis pracy
  const sendFiles = useCallback(async (): Promise<SendResult> => {
    const token = tokenRef.current;
    if (!token || closedRef.current) return "stop";
    const check = validateFiles(filesRef.current);
    if (!check.ok) {
      setNotice(check.error);
      return "invalid";
    }
    const { data, error } = await getBrowserSupabase().rpc("practical_save", { p_token: token, p_files: ownFiles() });
    if (tokenRef.current !== token) return "stop";
    const parsed = error ? null : parseSave(data);
    if (parsed) {
      clockOffsetRef.current = Date.parse(parsed.serverNow) - Date.now();
      if (parsed.endsAt) endsAtRef.current = Date.parse(parsed.endsAt);
      if (parsed.throttled) return "throttled";
      setLastSavedAt(parsed.savedAt);
      setNotice(null);
      writeUnsaved(null);
      return "saved";
    }

    if (isError(error, "time_up")) {
      void submit("time_up");
      return "stop";
    }
    if (isError(error, "tab_switch_limit")) {
      void submit("tab_switch");
      return "stop";
    }
    if (isError(error, "already_submitted", "session_not_active", "attempt_invalid")) {
      void sync(); // nauczyciel zakończył sesję albo praca jest już gdzie indziej
      return "retry";
    }
    if (error && !isRetryable(error)) {
      setNotice(friendlyError(error, "Serwer nie przyjął plików. Powiedz o tym nauczycielowi."));
      return "invalid";
    }
    setNotice("Nie ma połączenia z serwerem. Pisz dalej i nie zamykaj karty, zapis ponawia się sam.");
    keepUnsaved();
    return "retry";
  }, [keepUnsaved, ownFiles, submit, sync]);

  useEffect(() => {
    sendFilesRef.current = sendFiles;
  }, [sendFiles]);

  const onFilesChange = useCallback(
    (next: ProjectFile[]) => {
      setFiles(next);
      filesRef.current = next;
      saver.change();
    },
    [saver],
  );

  // ------------------------------------------------- nadzór: karta i pełny ekran
  /** Zdarzenia idą po kolei i czekają na sieć — opuszczenie okna bez internetu też się policzy. */
  const report = useCallback(
    async (type: EventType, details: PendingEvent["details"] = {}) => {
      if (!tokenRef.current || closedRef.current) return;
      eventsRef.current.push({ type, details });
      if (sendingEventsRef.current) return;
      sendingEventsRef.current = true;
      for (let attempt = 0; ; ) {
        const token: string | null = tokenRef.current;
        const next = eventsRef.current[0];
        if (!token || !next) break;
        const { data, error } = await getBrowserSupabase().rpc("practical_event", {
          p_token: token,
          p_type: next.type,
          p_details: next.details,
        });
        if (tokenRef.current !== token) continue;
        if (error && isRetryable(error)) {
          await pause(retryDelayMs(attempt++));
          continue;
        }
        attempt = 0;
        if (eventsRef.current[0] === next) eventsRef.current.shift();
        // inny błąd (np. 'rejoin' w bazie bez migracji 064) nie może zatrzymać kolejki
        if (isError(error, "already_submitted", "attempt_invalid")) void sync();
        const parsed = error ? null : parseEvent(data);
        if (!parsed) continue;
        setLeaves({ used: parsed.leavesUsed, limit: parsed.leaveLimit });
        // o zakończeniu decyduje serwer, który prowadzi licznik
        if (parsed.shouldEnd) void submit("tab_switch");
      }
      sendingEventsRef.current = false;
    },
    [pause, submit, sync],
  );

  const { showWarning, dismissWarning, lastKind, fullscreenLeft } = useProctorGuard({
    active: phase === "working" && sending === null,
    onViolation: (kind) => {
      setLeaves((l) => ({ ...l, used: l.used + 1 }));
      void report(LEAVE_EVENT[kind]);
    },
  });

  // Praca tylko w jednej karcie — druga dostaje ekran z informacją i niczego nie wysyła.
  const inWork = phase === "working" || phase === "lobby";
  const secondTab = useSingleTabLock("praktyka", inWork || phase === "ending");
  const live = inWork && !secondTab;
  const waiting = phase === "lobby" && state?.session.status === "lobby";

  // Druga karta przejmuje pracę dopiero po zamknięciu pierwszej. W międzyczasie tamta mogła
  // zapisać nowszy kod, więc wczytujemy go z serwera zamiast pokazywać stary.
  const wasBlockedRef = useRef(false);
  useEffect(() => {
    if (secondTab) {
      wasBlockedRef.current = true;
      keepUnsaved();
    } else if (wasBlockedRef.current) {
      wasBlockedRef.current = false;
      if (tokenRef.current && !closedRef.current) void load(tokenRef.current);
    }
  }, [secondTab, keepUnsaved, load]);

  // logujemy sam fakt i długość — bez treści
  const onLargePaste = useCallback(
    (length: number, file: string) => void report("large_paste", { length, file }),
    [report],
  );

  /** Po oddaniu: czy nauczyciel nie kliknął „Przywróć pracę”. */
  const checkRestored = useCallback(async () => {
    const token = tokenRef.current;
    const time = await askTime();
    if (!token || time === null) return;
    // po zakończeniu sesji nie ma już na co czekać — przestajemy pytać
    if (time.sessionStatus === "finished")
      setState((s) => s && { ...s, session: { ...s.session, status: "finished" } });
    if (time.attemptStatus !== "in_progress" || time.sessionStatus !== "active") return;
    startedRef.current = true;
    awayRef.current = false;
    setPeer({ mode: "checking", token: null });
    void load(token);
  }, [askTime, load]);

  const sessionOver = state?.session.status === "finished" || ending.reason === "teacher_ended";
  const poll = live ? sync : phase === "submitted" && !sessionOver ? checkRestored : null;
  const pollMs = phase === "submitted" ? SUBMITTED_POLL_MS : waiting ? LOBBY_POLL_MS : WORK_POLL_MS;
  useEffect(() => {
    if (poll === null) return;
    let id: number;
    const plan = () => {
      id = window.setTimeout(() => {
        void poll();
        plan();
      }, jitterMs(pollMs));
    };
    plan();
    // po powrocie sieci albo do karty nie czekamy na kolejną turę
    const now = () => {
      if (document.hidden) return;
      wakeAll();
      saver.flush();
      void poll();
    };
    window.addEventListener("online", now);
    document.addEventListener("visibilitychange", now);
    return () => {
      window.clearTimeout(id);
      window.removeEventListener("online", now);
      document.removeEventListener("visibilitychange", now);
    };
  }, [poll, pollMs, saver, wakeAll]);

  // ------------------------------------------------------------- zegar
  const ticking = live && state?.session.status === "active";
  useEffect(() => {
    if (!ticking) return;
    const tick = () => {
      const endsAt = endsAtRef.current;
      if (endsAt === null) return;
      const left = Math.max(0, Math.round((endsAt - (Date.now() + clockOffsetRef.current)) / 1000));
      setRemainingSec(left);
      if (left <= 0) void submit("time_up");
    };
    tick();
    const id = window.setInterval(tick, 500);
    return () => window.clearInterval(id);
  }, [ticking, submit]);

  // Odświeżenie lub zamknięcie karty: niezapisana treść zostaje w przeglądarce.
  useEffect(() => {
    if (!live) return;
    const onPageHide = () => {
      touchBackup();
      keepUnsaved();
    };
    window.addEventListener("pagehide", onPageHide);
    return () => window.removeEventListener("pagehide", onPageHide);
  }, [live, keepUnsaved, touchBackup]);

  // ostrzeżenie przed zamknięciem karty w trakcie pracy
  const unsent = phase === "working" || phase === "ending";
  useEffect(() => {
    if (!unsent) return;
    const onBeforeUnload = (e: BeforeUnloadEvent) => e.preventDefault();
    window.addEventListener("beforeunload", onBeforeUnload);
    return () => window.removeEventListener("beforeunload", onBeforeUnload);
  }, [unsent]);

  // ------------------------------------------------------------- po oddaniu
  // Pytamy, czy sesja ma ocenianie koleżeńskie. Bez migracji 046 (brak funkcji)
  // albo przy błędzie zostaje ekran „Praca oddana”.
  useEffect(() => {
    if (phase !== "submitted" || peer.mode !== "checking") return;
    const token = tokenRef.current;
    if (!token) {
      setPeer({ mode: "off", token: null });
      return;
    }
    let cancelled = false;
    void (async () => {
      const { data, error } = await getBrowserSupabase().rpc("practical_peer_state", { p_token: token });
      if (cancelled) return;
      const parsed = error ? null : parsePeerState(data);
      setPeer(parsed && parsed.status !== "disabled" ? { mode: "on", token } : { mode: "off", token: null });
    })();
    return () => {
      cancelled = true;
    };
  }, [phase, peer.mode]);

  // odliczanie do automatycznego powrotu na ekran PIN-u
  const countingDown = phase === "submitted" && peer.mode === "off";
  useEffect(() => {
    if (!countingDown) return;
    const id = window.setInterval(() => setResetIn((n) => Math.max(0, n - 1)), 1000);
    return () => window.clearInterval(id);
  }, [countingDown]);
  useEffect(() => {
    if (countingDown && resetIn === 0) resetToJoin();
  }, [countingDown, resetIn, resetToJoin]);

  // ------------------------------------------------------------- przyciski
  const startWork = async () => {
    if (!tokenRef.current || !state) return;
    if (!(await enterFullscreen())) {
      setNotice(
        "Bez trybu pełnoekranowego nie można rozpocząć. Zezwól przeglądarce na pełny ekran i spróbuj ponownie.",
      );
      return;
    }
    // Gdyby serwer nie podał terminu (sesja bez ends_at albo błąd RPC), odliczamy
    // lokalnie od limitu sesji — lepiej to niż zamrożone 0:00. Najbliższa
    // synchronizacja z serwerem i tak nadpisze ten termin.
    endsAtRef.current ??= Date.now() + clockOffsetRef.current + state.session.minutes * 60000;
    startedRef.current = true;
    editingRef.current = true;
    touchBackup();
    void report("start");
    if (awayRef.current) void report("rejoin");
    awayRef.current = false;
    setNotice(null);
    dismissWarning();
    setPhase("working");
  };

  const confirmSubmit = async () => {
    const left = remainingSec ? `Do końca zostało jeszcze ${formatClock(remainingSec)}. ` : "";
    if (
      await confirmDialog({
        title: "Oddać pracę?",
        message: `${left}Zakończyć podejście i oddać pracę? Po oddaniu nie można już nic zmienić.`,
        confirmLabel: "Oddaj pracę",
        cancelLabel: "Wracam do pracy",
      })
    )
      void submit("completed");
  };

  // =============================================================== ekrany
  if (secondTab) return <SecondTabBlocked title="Praca praktyczna jest już otwarta w innej karcie" />;

  const retryNotice = sending !== null && sending.retryAt !== null && (
    <RetryNotice
      className="shadow-card"
      at={sending.retryAt}
      text="Praca jeszcze nie dotarła na serwer. Nie zamykaj tej karty."
      onNow={wakeAll}
    />
  );

  if (phase === "working" && state) {
    return (
      <>
        {showWarning && sending === null && (
          <ProctorWarning
            kind={lastKind}
            consequence={
              leaves.limit > 0 && leaves.used >= leaves.limit
                ? "Limit opuszczeń jest wykorzystany, praca zostanie oddana."
                : leaveConsequence(leaves.used, leaves.limit, "zakończy pracę automatycznie")
            }
            onConfirm={dismissWarning}
            onReturnFullscreen={() => void enterFullscreen()}
          />
        )}
        {fullscreenLeft !== null && !showWarning && (
          <FullscreenReturn secondsLeft={fullscreenLeft} onReturn={() => void enterFullscreen()} />
        )}
        <IdeWorkspace
          state={state}
          files={files}
          onFilesChange={onFilesChange}
          remainingSec={remainingSec ?? 0}
          saveStatus={saveStatus}
          lastSavedAt={lastSavedAt}
          onSubmit={() => void confirmSubmit()}
          submitting={sending !== null}
          readOnly={sending !== null}
          onLargePaste={onLargePaste}
        />
        {(retryNotice || notice) && (
          <div className="fixed bottom-4 left-1/2 z-50 w-max max-w-[92vw] -translate-x-1/2">
            {retryNotice || <p className="alert-error shadow-card">{notice}</p>}
          </div>
        )}
      </>
    );
  }

  if (phase === "connecting")
    return <ConnectingScreen retryAt={loadRetryAt} onNow={wakeAll} onGiveUp={() => void forgetOldWork()} />;

  if (phase === "backup" && backup) {
    const resume = () => {
      writeToken(backup.token);
      void load(backup.token);
    };
    return <BackupScreen name={backup.name} onResume={resume} onForget={() => void forgetOldWork()} />;
  }

  if (phase === "ending")
    return (
      <MessageCard title="Nauczyciel zakończył sesję">
        <p className="mt-2 animate-pulse text-muted">Dosyłam Twoje ostatnie zmiany. Nie zamykaj tej karty…</p>
      </MessageCard>
    );

  if (phase === "submitted") {
    if (peer.mode === "checking")
      return (
        <MessageCard title="Praca oddana">
          <p className="mt-2 animate-pulse text-muted">Chwileczkę…</p>
        </MessageCard>
      );
    const note = endingNote(ending.reason, ending.lost, lastSavedAt);
    const warn = ending.lost || ending.reason === "tab_switch";
    if (peer.mode === "on" && peer.token)
      return (
        <>
          {warn && note && <p className="alert-warn mx-auto mb-4 max-w-lg">{note}</p>}
          <PeerReview token={peer.token} studentName={state?.studentName ?? ""} onRelease={() => resetToJoin()} />
        </>
      );
    return (
      <SubmittedScreen
        studentName={state?.studentName ?? ""}
        note={note}
        warn={warn}
        resetIn={resetIn}
        onRelease={() => resetToJoin()}
      />
    );
  }

  if (phase === "finished")
    return (
      <MessageCard
        icon={<Lock size={32} className="mx-auto text-muted" aria-hidden />}
        title="Sesja została zakończona"
      >
        <p className="mt-2 text-muted">Nauczyciel zamknął tę sesję. Zapisana praca czeka na ocenę.</p>
        <button type="button" className="btn-primary mt-6 w-full py-3" onClick={() => resetToJoin()}>
          Wróć do wpisywania PIN-u
        </button>
      </MessageCard>
    );

  if (phase === "lobby" && state)
    return (
      <LobbyScreen
        state={state}
        resumed={resumed}
        leaveLimit={leaves.limit}
        remainingSec={remainingSec}
        notice={notice}
        sending={
          sending === null
            ? null
            : retryNotice || <p className="mt-6 animate-pulse text-muted">Czas minął, oddaję Twoją pracę…</p>
        }
        onStart={() => void startWork()}
      />
    );

  return (
    <JoinScreen
      pin={pin}
      name={name}
      error={joinError}
      joining={joining}
      pinShake={pinShake}
      onPin={(v) => {
        setPin(v);
        setJoinError(null);
      }}
      onName={(v) => {
        setName(v);
        setJoinError(null);
      }}
      onSubmit={(e) => void join(e)}
    />
  );
}
