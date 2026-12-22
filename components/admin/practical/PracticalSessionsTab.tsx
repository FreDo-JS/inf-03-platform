"use client";

import { useEffect, useId, useMemo, useRef, useState } from "react";
import { LeaveLimitSelect } from "@/components/admin/LeaveLimitSelect";
import { PinPresenter } from "@/components/admin/PinPresenter";
import { PeerReviewDetail, PeerReviewSummary } from "@/components/admin/practical/PeerReviewDetail";
import { SessionStudents } from "@/components/admin/practical/SessionStudents";
import { confirmDialog } from "@/lib/dialog";
import { friendlyError } from "@/lib/errors";
import {
  countAttempts,
  fetchDetails,
  fetchSessions,
  type MonitorRow,
  type SessionDetails,
  type SessionList,
} from "@/lib/practical/monitor";
import { fetchTasks } from "@/lib/practical/tasks";
import { getBrowserSupabase } from "@/lib/supabase/client";
import { CLASS_NAMES, CLASS_QUALIFICATION, QUALIFICATIONS, QUALIFICATION_LABEL } from "@/types/db";
import type { PracticalSessionRow, PracticalTaskRow, SessionStatus } from "@/types/practical";
import { MonitorPlay, Timer, Trash2, Users } from "lucide-react";

/** Klasa zapisuje co kilka sekund — zmiany z tego czasu pobieramy jednym odświeżeniem. */
const REFRESH_MS = 2000;
const RETRY_MS = 8000;
/** W części szkół zapora blokuje powiadomienia na żywo, więc trwającą sesję sprawdzamy też co jakiś czas. */
const POLL_MS = 30_000;
const DEFAULT_LEAVE_LIMIT = 2;

const EMPTY: SessionDetails = { rows: [], peers: [], work: new Map() };

const STATUS_LABEL: Record<SessionStatus, string> = {
  lobby: "poczekalnia",
  active: "trwa",
  finished: "zakończona",
};

export function PracticalSessionsTab() {
  const channelId = useId();
  // wszystkie zadania (także nieoznaczone jako gotowe) — tytuły sesji i nazwy pozycji w ocenach koleżeńskich
  const [allTasks, setAllTasks] = useState<PracticalTaskRow[] | null>(null);
  const [list, setList] = useState<SessionList | null>(null);
  const [details, setDetails] = useState<ReadonlyMap<string, SessionDetails>>(new Map());
  const [loadError, setLoadError] = useState<string | null>(null);
  // zakończone sesje pokazują listę uczniów dopiero po rozwinięciu
  const [expanded, setExpanded] = useState<ReadonlySet<string>>(new Set());
  const [notice, setNotice] = useState<{ sessionId: string; text: string } | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [presenting, setPresenting] = useState<{ title: string; pin: string } | null>(null);

  // formularz nowej sesji
  const [taskId, setTaskId] = useState("");
  const [className, setClassName] = useState<string>("4e");
  const [minutes, setMinutes] = useState(150);
  const [allowPaste, setAllowPaste] = useState(true);
  const [threshold, setThreshold] = useState(75);
  const [peerReview, setPeerReview] = useState(false);
  const [leaveLimit, setLeaveLimit] = useState(DEFAULT_LEAVE_LIMIT);
  const peerAvailable = list?.hasPeer ?? false;
  const limitAvailable = list?.hasLimit ?? false;

  const reload = useRef<() => void>(() => {});

  useEffect(() => {
    void fetchTasks().then((res) => setAllTasks(res.tasks));
  }, []);

  // monitoring na żywo — dołączający uczniowie, autozapisy, oddania
  useEffect(() => {
    // Zakończone sesje pobieramy raz i potem tylko po zmianie. Inaczej każdy autozapis
    // ciągnąłby listy ze wszystkich poprzednich sprawdzianów.
    const known = new Set<string>();
    const changed = new Set<string>();
    let all = true;
    let loading = false;
    let again = false;
    let timer: number | null = null;
    let closed = false;
    let live = false;

    const schedule = (ms: number) => {
      if (timer !== null || closed) return;
      timer = window.setTimeout(() => {
        timer = null;
        void load();
      }, ms);
    };

    const refresh = async (): Promise<boolean> => {
      const next = await fetchSessions();
      if (!next) return false;
      const wanted = next.sessions
        .filter((s) => all || s.status !== "finished" || changed.has(s.id) || !known.has(s.id))
        .map((s) => s.id);
      all = false;
      changed.clear();
      const fresh = await fetchDetails(wanted, next);
      if (!fresh) return false;
      if (closed) return true;
      for (const id of wanted) known.add(id);
      live = next.sessions.some((s) => s.status !== "finished");
      setList(next);
      setDetails((prev) => new Map([...prev, ...fresh]));
      return true;
    };

    const load = async () => {
      again = loading;
      if (loading) return;
      loading = true;
      let ok: boolean;
      do {
        again = false;
        ok = await refresh();
      } while (ok && again && !closed);
      loading = false;
      if (closed) return;
      // przy błędzie poprzednia lista zostaje na ekranie: w trakcie sprawdzianu stare dane są lepsze niż pusta strona
      setLoadError(ok ? null : "Nie udało się pobrać aktualnej listy sesji. Ponawiam za chwilę.");
      if (!ok) {
        all = true;
        schedule(RETRY_MS);
      }
    };

    const onChange = (payload: { new: object }) => {
      const id = "session_id" in payload.new ? payload.new.session_id : null;
      if (typeof id === "string") changed.add(id);
      else all = true; // usunięcie nie mówi, z której sesji
      schedule(REFRESH_MS);
    };

    reload.current = () => void load();
    void load();
    const poll = window.setInterval(() => {
      if (live) void load();
    }, POLL_MS);
    const supabase = getBrowserSupabase();
    const channel = supabase
      .channel(`practical-monitor:${channelId}`)
      .on("postgres_changes", { event: "*", schema: "public", table: "practical_attempts" }, onChange)
      .on("postgres_changes", { event: "*", schema: "public", table: "practical_peer_reviews" }, onChange)
      .on("postgres_changes", { event: "*", schema: "public", table: "practical_sessions" }, () => schedule(REFRESH_MS))
      .subscribe();
    return () => {
      closed = true;
      if (timer !== null) window.clearTimeout(timer);
      window.clearInterval(poll);
      void supabase.removeChannel(channel);
    };
  }, [channelId]);

  const tasks = useMemo(() => (allTasks ?? []).filter((t) => t.is_ready), [allTasks]);

  useEffect(() => {
    const task = tasks.find((t) => t.id === taskId);
    if (task) setMinutes(task.default_minutes);
  }, [taskId, tasks]);

  const taskById = useMemo(() => new Map((allTasks ?? []).map((t) => [t.id, t])), [allTasks]);

  const createSession = async (e: React.FormEvent) => {
    e.preventDefault();
    if (busy || taskId === "") return;
    setBusy(true);
    setError(null);
    const supabase = getBrowserSupabase();
    const { data, error: rpcError } = await supabase.rpc("practical_create_session", {
      p_task_id: taskId,
      p_class: className,
      p_minutes: minutes,
      p_allow_paste: allowPaste,
      p_pass_threshold: threshold,
    });
    if (rpcError) {
      setBusy(false);
      setError(friendlyError(rpcError, "Nie udało się utworzyć sesji."));
      return;
    }
    // ocenianie koleżeńskie i limit opuszczeń to zwykłe kolumny sesji — ustawiamy je zaraz po utworzeniu
    const created = data as { id?: unknown } | null;
    const extra = {
      ...(peerAvailable && peerReview ? { peer_review: true } : {}),
      ...(limitAvailable && leaveLimit !== DEFAULT_LEAVE_LIMIT ? { leave_limit: leaveLimit } : {}),
    };
    if (Object.keys(extra).length > 0 && created && typeof created.id === "string") {
      const { error: updError } = await supabase.from("practical_sessions").update(extra).eq("id", created.id);
      if (updError)
        setError("Sesja powstała, ale bez wybranych ustawień (ocena koleżeńska, limit opuszczeń) — ustaw je przy sesji.");
    }
    setBusy(false);
    reload.current();
  };

  const togglePeer = async (session: PracticalSessionRow) => {
    const next = !session.peer_review;
    if (
      !next &&
      !(await confirmDialog({
        title: "Wyłączyć ocenę koleżeńską?",
        message: "Wyłączyć ocenianie koleżeńskie? Uczniowie, którzy jeszcze oceniają, nie będą mogli wysłać oceny.",
        confirmLabel: "Wyłącz",
        tone: "danger",
      }))
    )
      return;
    setBusy(true);
    const { error: dbError } = await getBrowserSupabase().from("practical_sessions").update({ peer_review: next }).eq("id", session.id);
    setBusy(false);
    if (dbError) setError(friendlyError(dbError, "Nie udało się zmienić ustawienia."));
    reload.current();
  };

  const changeLimit = async (session: PracticalSessionRow, limit: number) => {
    setBusy(true);
    const { error: dbError } = await getBrowserSupabase()
      .from("practical_sessions")
      .update({ leave_limit: limit })
      .eq("id", session.id);
    setBusy(false);
    if (dbError) setError(friendlyError(dbError, "Nie udało się zmienić limitu opuszczeń okna."));
    reload.current();
  };

  /** Cofnięcie oddania albo ponowne wpuszczenie ucznia, który stracił dostęp (zmiana komputera, wyczyszczona przeglądarka). */
  const restoreAttempt = async (session: PracticalSessionRow, row: MonitorRow) => {
    const submitted = row.status !== "in_progress";
    if (
      !(await confirmDialog({
        title: submitted ? "Przywrócić pracę?" : "Wpuścić ponownie?",
        message: submitted
          ? `${row.student_name}: praca wróci do edycji z ostatnim zapisem, a opuszczenia okna będą liczone od nowa. Czas sesji się nie zmienia.`
          : `${row.student_name}: przez 15 minut będzie można wejść do tej pracy ponownie, także na innym komputerze. Poprzednie okno straci wtedy dostęp.`,
        confirmLabel: submitted ? "Przywróć pracę" : "Wpuść ponownie",
      }))
    )
      return;
    setBusy(true);
    setError(null);
    const { error: rpcError } = await getBrowserSupabase().rpc("practical_reopen_attempt", { p_attempt_id: row.id });
    setBusy(false);
    if (rpcError) setError(friendlyError(rpcError, "Nie udało się przywrócić pracy."));
    else
      setNotice({
        sessionId: session.id,
        text:
          (submitted ? "Jeśli strona ucznia jest nadal otwarta, edytor wróci sam w ciągu kilkunastu sekund. " : "") +
          `Na innym komputerze albo po zamknięciu strony: PIN ${session.pin} i dokładnie to samo imię („${row.student_name}”), w ciągu 15 minut.`,
      });
    reload.current();
  };

  const startSession = async (session: PracticalSessionRow) => {
    if (
      !(await confirmDialog({
        title: "Rozpocząć sesję?",
        message: `Rozpocząć sesję dla klasy ${session.class_name}? Od tej chwili liczy się czas dla wszystkich.`,
        confirmLabel: "Start",
      }))
    )
      return;
    setBusy(true);
    const { error: rpcError } = await getBrowserSupabase().rpc("practical_start_session", { p_session_id: session.id });
    setBusy(false);
    if (rpcError) setError(friendlyError(rpcError, "Nie udało się wystartować sesji."));
    reload.current();
  };

  const finishSession = async (session: PracticalSessionRow) => {
    if (
      !(await confirmDialog({
        title: "Zakończyć sesję?",
        message: "Zakończyć sesję dla wszystkich? Prace w toku zostaną oddane automatycznie.",
        confirmLabel: "Zakończ sesję",
        tone: "danger",
      }))
    )
      return;
    setBusy(true);
    const { error: rpcError } = await getBrowserSupabase().rpc("practical_finish_session", { p_session_id: session.id });
    setBusy(false);
    if (rpcError) setError(friendlyError(rpcError, "Nie udało się zakończyć sesji."));
    reload.current();
  };

  /**
   * Usunięcie zakończonej sesji. Klucze obce mają ON DELETE CASCADE, więc razem
   * z sesją znikają wszystkie prace uczniów i zapisane zdarzenia — dlatego
   * w potwierdzeniu podajemy, ile prac przepadnie, i pozwalamy na to dopiero
   * po zakończeniu sesji.
   */
  const deleteSession = async (session: PracticalSessionRow) => {
    setBusy(true);
    const prace = await countAttempts(session.id);
    setBusy(false);
    if (prace === null) {
      setError("Nie udało się sprawdzić, ile prac jest w tej sesji, więc niczego nie usunięto. Spróbuj ponownie.");
      return;
    }
    const ostrzezenie =
      prace === 0
        ? "Usunąć tę sesję?"
        : `Usunąć tę sesję razem z pracami uczniów (${prace})?\n\nPrace znikną z bazy bezpowrotnie — jeśli są potrzebne, najpierw wyeksportuj je do CSV w zakładce Prace.`;
    if (
      !(await confirmDialog({
        title: "Usunąć sesję?",
        message: `${ostrzezenie}\n\nTej operacji nie da się cofnąć.`,
        confirmLabel: "Usuń sesję",
        tone: "danger",
      }))
    )
      return;

    setBusy(true);
    setError(null);
    const { error: dbError } = await getBrowserSupabase().from("practical_sessions").delete().eq("id", session.id);
    setBusy(false);
    if (dbError) {
      setError(friendlyError(dbError, "Nie udało się usunąć sesji."));
      return;
    }
    reload.current();
  };

  return (
    <div className="space-y-4">
      <form
        onSubmit={createSession}
        className={`card grid grid-cols-2 gap-3 p-4 ${
          limitAvailable
            ? "sm:grid-cols-[1fr_6rem_6rem_6rem] xl:grid-cols-[1fr_6rem_6rem_6rem_9rem_auto]"
            : "sm:grid-cols-[1fr_6rem_7rem_7rem_auto]"
        }`}
      >
        <div>
          <label className="label" htmlFor="sess-task">
            Zadanie (tylko gotowe)
          </label>
          <select id="sess-task" className="input" value={taskId} onChange={(e) => setTaskId(e.target.value)}>
            <option value="">— wybierz —</option>
            {tasks.map((t) => (
              <option key={t.id} value={t.id}>
                {t.title}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="label" htmlFor="sess-class">
            Klasa
          </label>
          <select id="sess-class" className="input" value={className} onChange={(e) => setClassName(e.target.value)}>
            {QUALIFICATIONS.map((q) => (
              <optgroup key={q} label={QUALIFICATION_LABEL[q]}>
                {CLASS_NAMES.filter((c) => CLASS_QUALIFICATION[c] === q).map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </optgroup>
            ))}
          </select>
        </div>
        <div>
          <label className="label" htmlFor="sess-minutes">
            Czas (min)
          </label>
          <input
            id="sess-minutes"
            className="input font-mono"
            type="number"
            min={5}
            max={300}
            value={minutes}
            onChange={(e) => setMinutes(Number(e.target.value))}
          />
        </div>
        <div>
          <label className="label" htmlFor="sess-threshold">
            Próg (%)
          </label>
          <input
            id="sess-threshold"
            className="input font-mono"
            type="number"
            min={1}
            max={100}
            value={threshold}
            onChange={(e) => setThreshold(Number(e.target.value))}
          />
        </div>
        {limitAvailable && (
          <div>
            <label className="label" htmlFor="sess-leave">
              Limit opuszczeń okna
            </label>
            <LeaveLimitSelect id="sess-leave" value={leaveLimit} onChange={setLeaveLimit} />
          </div>
        )}
        <div className={`flex flex-col justify-end gap-2 ${limitAvailable ? "sm:col-span-3 xl:col-span-1" : ""}`}>
          <label className="flex items-center gap-2 text-xs text-muted">
            <input
              type="checkbox"
              className="h-4 w-4 accent-[#2de2c1]"
              checked={allowPaste}
              onChange={(e) => setAllowPaste(e.target.checked)}
            />
            wklejanie
          </label>
          {peerAvailable && (
            <label
              className="flex items-center gap-2 text-xs text-muted"
              title="Po oddaniu pracy uczeń dostaje do sprawdzenia anonimową pracę kolegi. Ocena nie zmienia wyniku."
            >
              <input
                type="checkbox"
                className="h-4 w-4 accent-[#2de2c1]"
                checked={peerReview}
                onChange={(e) => setPeerReview(e.target.checked)}
              />
              ocena koleżeńska
            </label>
          )}
          <button type="submit" className="btn-primary btn-sm" disabled={busy || taskId === ""}>
            Utwórz sesję
          </button>
        </div>
      </form>

      <p className="text-xs text-muted">
        Wykrywanie opuszczenia okna i pełnego ekranu to sygnały dla Ciebie, nie pełna blokada. Pełną kontrolę daje dopiero
        Safe Exam Browser (tu nie zintegrowany).
        {limitAvailable &&
          " Po przekroczeniu limitu opuszczeń praca oddaje się sama, a Ty możesz ją przywrócić przy nazwisku ucznia. „Bez limitu” oznacza same ostrzeżenia i licznik dla Ciebie."}
      </p>

      {error && (
        <p className="alert-error" role="alert">
          {error}
        </p>
      )}
      {loadError && (
        <p className="alert-warn" role="status">
          {loadError}
        </p>
      )}

      {list === null ? (
        <p className="text-sm text-muted">Ładowanie…</p>
      ) : list.sessions.length === 0 ? (
        <p className="card p-8 text-center text-muted">Brak sesji.</p>
      ) : (
        <ul className="space-y-3">
          {list.sessions.map((s) => {
            const task = taskById.get(s.task_id);
            const { rows, peers, work } = details.get(s.id) ?? EMPTY;
            const open = s.status !== "finished" || expanded.has(s.id);
            const submitted = rows.filter((a) => a.status !== "in_progress").length;
            const peersDone = peers.filter((p) => p.submittedAt !== null).length;
            const nameOf = (id: string) => rows.find((a) => a.id === id)?.student_name ?? "uczeń";
            return (
              <li key={s.id} className="card p-4">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div className="min-w-0">
                    <p className="text-lg font-semibold">{task?.title ?? (allTasks === null ? "Wczytywanie…" : "(zadanie usunięte)")}</p>
                    <div className="mt-2 flex flex-wrap gap-2">
                      <span className="chip">klasa {s.class_name}</span>
                      <span
                        className={`chip ${s.status === "active" ? "border-accent/50 text-accent" : s.status === "lobby" ? "border-warn/50 text-warn" : ""}`}
                      >
                        {STATUS_LABEL[s.status]}
                      </span>
                      <span className="chip">
                  <Timer size={12} aria-hidden /> {s.minutes} min
                </span>
                      <span className="chip">próg {s.pass_threshold}%</span>
                      <span className="chip">{s.allow_paste ? "wklejanie: tak" : "wklejanie: nie"}</span>
                      <span className="chip">
                        uczniowie: {rows.length} · oddane: {submitted}
                      </span>
                      {s.status === "finished" && s.leave_limit !== undefined && (
                        <span className="chip">opuszczenia okna: {s.leave_limit === 0 ? "bez limitu" : `limit ${s.leave_limit}`}</span>
                      )}
                      {s.peer_review && (
                        <span className="chip border-accent/40 text-accent">
                          <Users size={12} aria-hidden /> ocena koleżeńska · wysłane: {peersDone}
                        </span>
                      )}
                    </div>
                  </div>
                  <div className="rounded-xl border border-line bg-bg/60 p-3 text-center">
                    <p className="label mb-1">PIN</p>
                    <p className="font-mono text-2xl font-bold tracking-[0.25em] text-accent">{s.pin}</p>
                  </div>
                </div>

                <div className="mt-3 flex flex-wrap gap-2 border-t border-white/[0.06] pt-3">
                  <button
                    type="button"
                    className="btn-ghost btn-sm"
                    onClick={() => setPresenting({ title: task?.title ?? "Praktyka", pin: s.pin })}
                  >
                    <MonitorPlay size={14} aria-hidden /> Pokaż PIN klasie
                  </button>
                  {s.status === "lobby" && (
                    <button type="button" className="btn-primary btn-sm" onClick={() => void startSession(s)} disabled={busy}>
                      ▶ Start dla wszystkich
                    </button>
                  )}
                  {s.status !== "finished" && (
                    <button type="button" className="btn-danger btn-sm" onClick={() => void finishSession(s)} disabled={busy}>
                      Zakończ sesję
                    </button>
                  )}
                  {peerAvailable && (
                    <button
                      type="button"
                      className="btn-ghost btn-sm"
                      onClick={() => void togglePeer(s)}
                      disabled={busy}
                      title="Po oddaniu pracy uczeń ocenia anonimową pracę kolegi. Ocena nie zmienia wyniku."
                    >
                      <Users size={14} aria-hidden /> {s.peer_review ? "Wyłącz ocenę koleżeńską" : "Włącz ocenę koleżeńską"}
                    </button>
                  )}
                  {s.status === "finished" && rows.length > 0 && (
                    <button
                      type="button"
                      className="btn-ghost btn-sm"
                      aria-expanded={open}
                      onClick={() =>
                        setExpanded((prev) => {
                          const next = new Set(prev);
                          if (!next.delete(s.id)) next.add(s.id);
                          return next;
                        })
                      }
                    >
                      {open ? "Ukryj uczniów" : `Pokaż uczniów (${rows.length})`}
                    </button>
                  )}
                  {s.status === "finished" && (
                    <button type="button" className="btn-danger btn-sm" onClick={() => void deleteSession(s)} disabled={busy}>
                      <Trash2 size={14} aria-hidden /> Usuń sesję z pracami
                    </button>
                  )}
                  {s.status !== "finished" && s.leave_limit !== undefined && (
                    <span className="flex items-center gap-2 text-xs text-muted">
                      <label htmlFor={`limit-${s.id}`}>limit opuszczeń okna</label>
                      <LeaveLimitSelect
                        id={`limit-${s.id}`}
                        className="input w-auto px-2 py-1 text-xs"
                        value={s.leave_limit}
                        onChange={(n) => void changeLimit(s, n)}
                        disabled={busy}
                      />
                    </span>
                  )}
                  {s.ends_at && s.status === "active" && (
                    <span className="self-center text-xs text-muted">
                      koniec o {new Date(s.ends_at).toLocaleTimeString("pl-PL", { hour: "2-digit", minute: "2-digit" })}
                    </span>
                  )}
                </div>

                {notice?.sessionId === s.id && (
                  <p className="alert-ok mt-3" role="status">
                    {notice.text}
                  </p>
                )}

                {open && peers.length > 0 && (
                  <details className="surface mt-3 p-2.5">
                    <summary className="cursor-pointer text-sm font-medium">
                      Kto czyją pracę ocenił ({peersDone}/{peers.length} wysłanych)
                    </summary>
                    <p className="mt-1 text-xs text-muted">
                      Ocena koleżeńska nie zmienia wyników. Kliknij wiersz, żeby zobaczyć ocenę każdej pozycji obok
                      Twojej oceny i automatu, komentarz oraz czas oceniania.
                    </p>
                    <ul className="mt-2 space-y-1.5 text-sm">
                      {peers.map((p) => {
                        const reviewed = work.get(p.targetId);
                        return (
                          <li key={p.id}>
                            <details className="group rounded-lg border border-white/[0.06]">
                              <summary className="flex cursor-pointer flex-wrap items-center gap-x-2 gap-y-1 px-2.5 py-1.5">
                                <span className="font-medium">{nameOf(p.reviewerId)}</span>
                                <span className="text-muted">→ praca</span>
                                <span>{nameOf(p.targetId)}</span>
                                <span className="chip">{p.code}</span>
                                <PeerReviewSummary review={p} task={task} work={reviewed} />
                                {p.submittedAt && p.comment.trim() && <span className="chip">komentarz</span>}
                              </summary>
                              <div className="border-t border-white/[0.06] p-2.5">
                                <PeerReviewDetail
                                  review={p}
                                  task={task}
                                  work={reviewed}
                                  reviewerName={nameOf(p.reviewerId)}
                                  targetName={nameOf(p.targetId)}
                                  showWho={false}
                                />
                              </div>
                            </details>
                          </li>
                        );
                      })}
                    </ul>
                  </details>
                )}

                {open && rows.length > 0 && (
                  <SessionStudents
                    rows={rows}
                    busy={busy}
                    onRestore={
                      limitAvailable && s.status !== "finished" ? (row) => void restoreAttempt(s, row) : undefined
                    }
                  />
                )}
              </li>
            );
          })}
        </ul>
      )}

      {presenting && (
        <PinPresenter title={presenting.title} pin={presenting.pin} path="/praktyka" onClose={() => setPresenting(null)} />
      )}
    </div>
  );
}
