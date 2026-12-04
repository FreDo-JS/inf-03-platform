"use client";

import { useCallback, useEffect, useId, useMemo, useState } from "react";
import { PinPresenter } from "@/components/admin/PinPresenter";
import { friendlyError } from "@/lib/errors";
import { fetchTasks } from "@/lib/practical/tasks";
import { getBrowserSupabase } from "@/lib/supabase/client";
import { CLASS_NAMES, CLASS_QUALIFICATION, QUALIFICATIONS, QUALIFICATION_LABEL } from "@/types/db";
import type { PracticalAttemptRow, PracticalSessionRow, PracticalTaskRow, SessionStatus } from "@/types/practical";
import { parsePeerChecks } from "@/lib/practical/parse";
import type { TeacherVerdictSource } from "@/lib/practical/peer";
import { PeerReviewDetail, PeerReviewSummary, type PeerReviewView } from "@/components/admin/practical/PeerReviewDetail";
import type { AutoResult, ManualScore, TestOverride } from "@/types/practical";
import { MonitorPlay, Timer, Trash2, Users } from "lucide-react";
import { confirmDialog } from "@/lib/dialog";

type PeerRow = PeerReviewView & { sessionId: string };

const SESSION_COLUMNS = "id, task_id, class_name, pin, status, minutes, allow_paste, pass_threshold, started_at, ends_at, created_at" as const;
// z kolumną oceniania koleżeńskiego (046); bez migracji wracamy do zestawu powyżej
const SESSION_COLUMNS_PEER = `${SESSION_COLUMNS}, peer_review` as const;
/** Kod błędu PostgREST/Postgres: brak kolumny albo tabeli (migracja niewgrana). */
const isMissingSchema = (code: string | undefined) => code === "42703" || code === "42P01" || code === "PGRST204" || code === "PGRST205";
const ATTEMPT_MONITOR_COLUMNS =
  "id, session_id, student_name, status, last_saved_at, submitted_at, ended_reason, tab_switch_count, large_paste_count, created_at" as const;

type MonitorRow = Pick<
  PracticalAttemptRow,
  "id" | "session_id" | "student_name" | "status" | "last_saved_at" | "submitted_at" | "ended_reason" | "tab_switch_count" | "large_paste_count" | "created_at"
>;

const STATUS_LABEL: Record<SessionStatus, string> = {
  lobby: "poczekalnia",
  active: "trwa",
  finished: "zakończona",
};

export function PracticalSessionsTab() {
  const channelId = useId();
  const [tasks, setTasks] = useState<PracticalTaskRow[]>([]);
  // wszystkie zadania (także nieoznaczone jako gotowe) — nazwy pozycji w ocenach koleżeńskich
  const [allTasks, setAllTasks] = useState<PracticalTaskRow[]>([]);
  const [sessions, setSessions] = useState<PracticalSessionRow[] | null>(null);
  const [attempts, setAttempts] = useState<MonitorRow[]>([]);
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
  // czy baza ma migrację 046 (kolumnę peer_review i tabelę ocen)
  const [peerAvailable, setPeerAvailable] = useState(true);
  // przydziały i oceny koleżeńskie (kto czyją pracę ocenił)
  const [peerRows, setPeerRows] = useState<PeerRow[]>([]);
  // ocena nauczyciela/automatu prac objętych oceną koleżeńską — do porównania
  const [peerWork, setPeerWork] = useState<Map<string, TeacherVerdictSource>>(new Map());

  const load = useCallback(async () => {
    const supabase = getBrowserSupabase();
    const [taskRes, attemptRes] = await Promise.all([
      fetchTasks(),
      supabase.from("practical_attempts").select(ATTEMPT_MONITOR_COLUMNS).order("created_at", { ascending: true }).limit(500),
    ]);
    setTasks(taskRes.tasks.filter((t) => t.is_ready));
    setAllTasks(taskRes.tasks);

    const withPeer = await supabase
      .from("practical_sessions")
      .select(SESSION_COLUMNS_PEER)
      .order("created_at", { ascending: false })
      .limit(50);
    let hasPeer = true;
    let sessionData: PracticalSessionRow[] | null = withPeer.data as PracticalSessionRow[] | null;
    let sessionFailed = withPeer.error !== null;
    if (withPeer.error && isMissingSchema(withPeer.error.code)) {
      hasPeer = false;
      console.warn("[praktyka] Brak migracji 046_praktyka_ocena_kolezenska.sql — ocenianie koleżeńskie wyłączone.");
      const plain = await supabase.from("practical_sessions").select(SESSION_COLUMNS).order("created_at", { ascending: false }).limit(50);
      sessionData = plain.data as PracticalSessionRow[] | null;
      sessionFailed = plain.error !== null;
    }
    setPeerAvailable(hasPeer);

    if (sessionFailed || attemptRes.error || !sessionData) {
      setError("Nie udało się pobrać sesji.");
      setSessions([]);
      return;
    }
    setSessions(sessionData);
    setAttempts(attemptRes.data as MonitorRow[]);

    if (hasPeer) {
      const peerRes = await supabase
        .from("practical_peer_reviews")
        .select("id, session_id, reviewer_attempt_id, target_attempt_id, code, checks, comment, assigned_at, submitted_at")
        .order("assigned_at", { ascending: true })
        .limit(5000);
      const list: PeerRow[] = (peerRes.data ?? []).map((r) => ({
        id: r.id,
        sessionId: r.session_id,
        reviewerId: r.reviewer_attempt_id,
        targetId: r.target_attempt_id,
        code: r.code,
        checks: parsePeerChecks(r.checks),
        comment: r.comment,
        assignedAt: r.assigned_at,
        submittedAt: r.submitted_at,
      }));
      setPeerRows(list);
      const targetIds = [...new Set(list.map((r) => r.targetId))];
      if (targetIds.length > 0) {
        const workRes = await supabase
          .from("practical_attempts")
          .select("id, auto_results, auto_checked_at, overrides, manual_scores")
          .in("id", targetIds);
        setPeerWork(
          new Map(
            (workRes.data ?? []).map((w) => [
              w.id,
              {
                auto_results: (Array.isArray(w.auto_results) ? w.auto_results : []) as AutoResult[],
                auto_checked_at: w.auto_checked_at,
                overrides: (Array.isArray(w.overrides) ? w.overrides : []) as TestOverride[],
                manual_scores: (Array.isArray(w.manual_scores) ? w.manual_scores : []) as ManualScore[],
              },
            ]),
          ),
        );
      }
    }
  }, []);

  useEffect(() => {
    void load();
  }, [load]);

  // monitoring na żywo — dołączający uczniowie, autozapisy, oddania
  useEffect(() => {
    const supabase = getBrowserSupabase();
    const channel = supabase
      .channel(`practical-monitor:${channelId}`)
      .on("postgres_changes", { event: "*", schema: "public", table: "practical_attempts" }, () => void load())
      .on("postgres_changes", { event: "*", schema: "public", table: "practical_sessions" }, () => void load())
      .on("postgres_changes", { event: "*", schema: "public", table: "practical_peer_reviews" }, () => void load())
      .subscribe();
    return () => {
      void supabase.removeChannel(channel);
    };
  }, [channelId, load]);

  useEffect(() => {
    const task = tasks.find((t) => t.id === taskId);
    if (task) setMinutes(task.default_minutes);
  }, [taskId, tasks]);

  const taskById = useMemo(() => new Map(tasks.map((t) => [t.id, t])), [tasks]);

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
    // ocenianie koleżeńskie to zwykła kolumna sesji — ustawiamy ją zaraz po utworzeniu
    const created = data as { id?: unknown } | null;
    if (peerAvailable && peerReview && created && typeof created.id === "string") {
      const { error: updError } = await supabase.from("practical_sessions").update({ peer_review: true }).eq("id", created.id);
      if (updError) setError("Sesja powstała, ale nie udało się włączyć oceniania koleżeńskiego — włącz je przy sesji.");
    }
    setBusy(false);
    void load();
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
    void load();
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
    void load();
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
    void load();
  };

  /**
   * Usunięcie zakończonej sesji. Klucze obce mają ON DELETE CASCADE, więc razem
   * z sesją znikają wszystkie prace uczniów i zapisane zdarzenia — dlatego
   * w potwierdzeniu podajemy, ile prac przepadnie, i pozwalamy na to dopiero
   * po zakończeniu sesji.
   */
  const deleteSession = async (session: PracticalSessionRow) => {
    const prace = attempts.filter((a) => a.session_id === session.id).length;
    const ostrzezenie =
      prace === 0
        ? "Usunąć tę sesję?"
        : `Usunąć tę sesję razem z ${prace} pracami uczniów?\n\nPrace znikną z bazy bezpowrotnie — jeśli są potrzebne, najpierw wyeksportuj je do CSV w zakładce Prace.`;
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
    void load();
  };

  return (
    <div className="space-y-4">
      <form onSubmit={createSession} className="card grid grid-cols-2 gap-3 p-4 sm:grid-cols-[1fr_6rem_7rem_7rem_auto]">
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
        <div className="flex flex-col justify-end gap-2">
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
        Wykrywanie zmiany karty i pełnego ekranu to sygnały dla Ciebie, nie pełna blokada. Pełną kontrolę daje dopiero
        Safe Exam Browser (tu nie zintegrowany).
      </p>

      {error && <p className="alert-error">{error}</p>}

      {sessions === null ? (
        <p className="text-sm text-muted">Ładowanie…</p>
      ) : sessions.length === 0 ? (
        <p className="card p-8 text-center text-muted">Brak sesji.</p>
      ) : (
        <ul className="space-y-3">
          {sessions.map((s) => {
            const task = taskById.get(s.task_id);
            const rows = attempts.filter((a) => a.session_id === s.id);
            const submitted = rows.filter((a) => a.status !== "in_progress").length;
            const peers = peerRows.filter((p) => p.sessionId === s.id);
            const peersDone = peers.filter((p) => p.submittedAt !== null).length;
            const nameOf = (id: string) => rows.find((a) => a.id === id)?.student_name ?? "uczeń";
            return (
              <li key={s.id} className="card p-4">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div className="min-w-0">
                    <p className="text-lg font-semibold">{task?.title ?? "(zadanie usunięte)"}</p>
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
                  {s.status === "finished" && (
                    <button type="button" className="btn-danger btn-sm" onClick={() => void deleteSession(s)} disabled={busy}>
                      <Trash2 size={14} aria-hidden /> Usuń sesję z pracami
                    </button>
                  )}
                  {s.ends_at && s.status === "active" && (
                    <span className="self-center text-xs text-muted">
                      koniec o {new Date(s.ends_at).toLocaleTimeString("pl-PL", { hour: "2-digit", minute: "2-digit" })}
                    </span>
                  )}
                </div>

                {peers.length > 0 && (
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
                        const peerTask = allTasks.find((t) => t.id === s.task_id);
                        const work = peerWork.get(p.targetId);
                        return (
                          <li key={p.id}>
                            <details className="group rounded-lg border border-white/[0.06]">
                              <summary className="flex cursor-pointer flex-wrap items-center gap-x-2 gap-y-1 px-2.5 py-1.5">
                                <span className="font-medium">{nameOf(p.reviewerId)}</span>
                                <span className="text-muted">→ praca</span>
                                <span>{nameOf(p.targetId)}</span>
                                <span className="chip">{p.code}</span>
                                <PeerReviewSummary review={p} task={peerTask} work={work} />
                                {p.submittedAt && p.comment.trim() && <span className="chip">komentarz</span>}
                              </summary>
                              <div className="border-t border-white/[0.06] p-2.5">
                                <PeerReviewDetail
                                  review={p}
                                  task={peerTask}
                                  work={work}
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

                {rows.length > 0 && (
                  <ul className="mt-3 space-y-2 md:hidden">
                    {rows.map((a) => (
                      <li key={a.id} className="surface p-2.5">
                        <div className="flex items-start justify-between gap-2">
                          <p className="min-w-0 flex-1 break-words text-sm font-medium">{a.student_name}</p>
                          <span className="chip shrink-0">{a.status === "in_progress" ? "pracuje" : "oddane"}</span>
                        </div>
                        <div className="mt-1.5 flex flex-wrap items-center gap-1.5">
                          <span className="chip">
                            zapis {a.last_saved_at ? new Date(a.last_saved_at).toLocaleTimeString("pl-PL") : "—"}
                          </span>
                          {a.tab_switch_count > 0 && (
                            <span className="chip border-danger/40 text-danger">karta: {a.tab_switch_count}</span>
                          )}
                          {a.large_paste_count > 0 && (
                            <span className="chip border-warn/40 text-warn">wklejenia: {a.large_paste_count}</span>
                          )}
                          {a.submitted_at && (
                            <span className={`chip ${a.ended_reason === "tab_switch" ? "border-danger/40 text-danger" : "border-accent/40 text-accent"}`}>
                              oddane {new Date(a.submitted_at).toLocaleTimeString("pl-PL")}
                            </span>
                          )}
                        </div>
                      </li>
                    ))}
                  </ul>
                )}

                {rows.length > 0 && (
                  <div className="mt-3 hidden overflow-x-auto md:block">
                    <table className="w-full text-left text-sm">
                      <thead className="border-b border-white/[0.06] font-mono text-[11px] uppercase tracking-wider text-muted">
                        <tr>
                          <th className="px-2 py-2">Imię</th>
                          <th className="px-2 py-2">Status</th>
                          <th className="px-2 py-2">Ostatni zapis</th>
                          <th className="px-2 py-2 text-right">Zmiany karty</th>
                          <th className="px-2 py-2 text-right">Duże wklejenia</th>
                          <th className="px-2 py-2">Oddane</th>
                        </tr>
                      </thead>
                      <tbody className="divide-y divide-white/[0.05]">
                        {rows.map((a) => (
                          <tr key={a.id}>
                            <td className="px-2 py-2 font-medium">{a.student_name}</td>
                            <td className="px-2 py-2 text-muted">{a.status === "in_progress" ? "pracuje" : "oddane"}</td>
                            <td className="px-2 py-2 font-mono text-xs text-muted">
                              {a.last_saved_at ? new Date(a.last_saved_at).toLocaleTimeString("pl-PL") : "—"}
                            </td>
                            <td className={`px-2 py-2 text-right font-mono ${a.tab_switch_count > 0 ? "text-danger" : "text-muted"}`}>
                              {a.tab_switch_count}
                            </td>
                            <td className={`px-2 py-2 text-right font-mono ${a.large_paste_count > 0 ? "text-warn" : "text-muted"}`}>
                              {a.large_paste_count}
                            </td>
                            <td className="px-2 py-2 text-xs">
                              {a.submitted_at ? (
                                <span className={a.ended_reason === "tab_switch" ? "text-danger" : "text-accent"}>
                                  {new Date(a.submitted_at).toLocaleTimeString("pl-PL")}
                                  {a.ended_reason === "tab_switch" && " (zmiana karty)"}
                                  {a.ended_reason === "time_up" && " (czas)"}
                                  {a.ended_reason === "teacher_ended" && " (zakończone przez nauczyciela)"}
                                </span>
                              ) : (
                                <span className="text-muted">—</span>
                              )}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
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
