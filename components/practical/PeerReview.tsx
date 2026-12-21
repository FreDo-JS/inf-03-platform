"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { PreviewPane } from "@/components/practical/PreviewPane";
import { StudentFilesViewer } from "@/components/practical/StudentFilesViewer";
import { TaskSheet } from "@/components/practical/TaskSheet";
import { friendlyError } from "@/lib/errors";
import { parsePeerState } from "@/lib/practical/parse";
import { PEER_HONESTY_WARNING, UNIFORM_LABEL, uniformVerdict } from "@/lib/practical/peer";
import { getBrowserSupabase } from "@/lib/supabase/client";
import { previewImages } from "@/lib/practical/assets";
import type { PeerCheck, PeerState } from "@/types/practical";
import { Check, ChevronDown, ChevronRight, CircleCheckBig, Hourglass, ShieldAlert, Users, X } from "lucide-react";
import { confirmDialog } from "@/lib/dialog";

/** Tyle samo co limit w practical_peer_submit. */
const COMMENT_MAX = 1000;
const POLL_MS = 4000;

type Props = {
  token: string;
  studentName: string;
  /** zwolnienie komputera — powrót do ekranu PIN-u */
  onRelease: () => void;
};

/**
 * Ocenianie koleżeńskie po oddaniu pracy (migracja 046). Uczeń czeka w poczekalni,
 * aż serwer przydzieli mu cudzą pracę, ocenia ją według listy z zadania
 * (spełnia / nie spełnia) i wysyła. Imienia autora nie zna — widzi tylko kod pracy.
 * Ocena nie zmienia wyniku kolegi; trafia do nauczyciela.
 */
export function PeerReview({ token, studentName, onRelease }: Props) {
  const [state, setState] = useState<PeerState | null>(null);
  const [answers, setAnswers] = useState<Record<string, boolean>>({});
  const [comment, setComment] = useState("");
  const [sending, setSending] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [showSheet, setShowSheet] = useState(false);
  // zasady uczciwej oceny: uczeń musi je potwierdzić, zanim zobaczy pracę
  const [accepted, setAccepted] = useState(false);
  const [ackChecked, setAckChecked] = useState(false);
  const stateRef = useRef<PeerState | null>(null);

  const fetchState = useCallback(async () => {
    const { data, error: rpcError } = await getBrowserSupabase().rpc("practical_peer_state", { p_token: token });
    if (rpcError) {
      setError(friendlyError(rpcError, "Nie udało się pobrać pracy do sprawdzenia."));
      return;
    }
    const parsed = parsePeerState(data);
    if (!parsed) return;
    // przydział się nie zmienia — nie nadpisujemy stanu formularza tym samym obiektem
    const prev = stateRef.current;
    if (prev?.status === "assigned" && parsed.status === "assigned" && prev.code === parsed.code) return;
    stateRef.current = parsed;
    setState(parsed);
    setError(null);
  }, [token]);

  useEffect(() => {
    void fetchState();
  }, [fetchState]);

  // poczekalnia: pytamy co kilka sekund, czy ktoś oddał pracę
  useEffect(() => {
    if (state?.status !== "waiting" && state?.status !== "not_submitted") return;
    const id = window.setInterval(() => void fetchState(), POLL_MS);
    return () => window.clearInterval(id);
  }, [state?.status, fetchState]);

  const key = (kind: string, id: string) => `${kind}:${id}`;

  if (state === null) {
    return (
      <Shell>
        <p className="animate-pulse text-muted">Sprawdzam, czy jest praca do oceny…</p>
        {error && <p className="alert-error mt-4 text-left">{error}</p>}
      </Shell>
    );
  }

  if (state.status === "waiting" || state.status === "not_submitted") {
    return (
      <Shell>
        <Hourglass size={36} className="mx-auto text-accent" aria-hidden />
        <h1 className="mt-4 text-2xl font-bold">Praca oddana — teraz ocenisz kolegę</h1>
        <p className="mt-2 text-muted">
          {studentName}, czekamy na zakończenie sesji przez nauczyciela. Wtedy dostaniesz cudzą pracę do sprawdzenia bez imienia autora.
        </p>
        {state.status === "waiting" && state.stillWriting > 0 && (
          <p className="mt-4 inline-flex items-center gap-2 text-sm text-muted">
            <Users size={14} aria-hidden /> jeszcze pisze: <span className="font-mono text-accent">{state.stillWriting}</span>
          </p>
        )}
        <p className="alert-warn mt-6 text-left">{PEER_HONESTY_WARNING}</p>
        <p className="mt-4 animate-pulse text-sm text-muted">Strona odświeża się sama…</p>
        {error && <p className="alert-error mt-4 text-left">{error}</p>}
      </Shell>
    );
  }

  if (state.status === "done" || state.status === "nothing" || state.status === "disabled") {
    return (
      <Shell>
        <CircleCheckBig size={40} className="mx-auto text-accent" aria-hidden />
        <h1 className="mt-4 text-2xl font-bold">
          {state.status === "done" ? "Dziękujemy za ocenę" : "Praca oddana"}
        </h1>
        <p className="mt-2 text-muted">
          {state.status === "done"
            ? `Twoja ocena pracy ${state.code} trafiła do nauczyciela. Wynik ogłosi nauczyciel po sprawdzeniu.`
            : "W tej sesji nie ma pracy do sprawdzenia. Wynik ogłosi nauczyciel po sprawdzeniu."}
        </p>
        <button type="button" className="btn-primary mt-6 w-full py-3" onClick={onRelease}>
          Gotowe — zwolnij komputer
        </button>
      </Shell>
    );
  }

  // ---------------------------------------------------------------- ocenianie
  if (state.status !== "assigned") return null;
  const work = state;

  if (!accepted) {
    return (
      <Shell>
        <ShieldAlert size={36} className="mx-auto text-warn" aria-hidden />
        <h1 className="mt-4 text-2xl font-bold">Zanim ocenisz pracę {work.code}</h1>
        <p className="mt-2 text-muted">
          Dostajesz pracę kolegi bez imienia autora. Sprawdź ją rzetelnie, pozycja po pozycji — tak jak egzaminator.
        </p>
        <ul className="mt-4 space-y-1.5 text-left text-sm text-muted">
          <li>• Przy każdej pozycji wybierz <b className="text-text">spełnia</b> albo <b className="text-text">nie spełnia</b>.</li>
          <li>• Otwórz kod i uruchom podgląd — nie oceniaj „na oko”.</li>
          <li>• Twoja ocena nie zmienia wyniku kolegi, ale nauczyciel widzi, kto i jak ocenił.</li>
        </ul>
        <p className="alert-warn mt-5 text-left font-medium">{PEER_HONESTY_WARNING}</p>
        <label className="mt-5 flex items-start gap-2 text-left text-sm">
          <input
            type="checkbox"
            className="mt-0.5 h-4 w-4 accent-[#2de2c1]"
            checked={ackChecked}
            onChange={(e) => setAckChecked(e.target.checked)}
          />
          Rozumiem zasady i ocenię pracę uczciwie.
        </label>
        <button
          type="button"
          className="btn-primary mt-5 w-full py-3"
          disabled={!ackChecked}
          onClick={() => setAccepted(true)}
        >
          Przechodzę do oceniania
        </button>
      </Shell>
    );
  }

  const { checklist } = work;
  const answered = checklist.filter((c) => answers[key(c.kind, c.id)] !== undefined).length;
  const complete = answered === checklist.length;
  const met = checklist.filter((c) => answers[key(c.kind, c.id)] === true).length;

  const send = async () => {
    if (!complete || sending) return;
    const checks: PeerCheck[] = checklist.map((c) => ({ id: c.id, kind: c.kind, met: answers[key(c.kind, c.id)] === true }));
    const uniform = uniformVerdict(checks);
    const question = uniform
      ? `Oceniłeś ${UNIFORM_LABEL[uniform]}.\n\n${PEER_HONESTY_WARNING}\n\nCzy na pewno ta praca tak wygląda? Wysłanej oceny nie można zmienić.`
      : "Wysłać ocenę? Po wysłaniu nie można jej zmienić.";
    if (
      !(await confirmDialog({
        title: uniform ? "Sprawdź swoją ocenę" : "Wysłać ocenę?",
        message: question,
        confirmLabel: "Wyślij ocenę",
        cancelLabel: "Wracam do oceniania",
        tone: uniform ? "danger" : "default",
      }))
    )
      return;
    setSending(true);
    setError(null);
    const { error: rpcError } = await getBrowserSupabase().rpc("practical_peer_submit", {
      p_token: token,
      p_checks: checks,
      p_comment: comment.trim(),
    });
    setSending(false);
    if (rpcError) {
      setError(friendlyError(rpcError, "Nie udało się wysłać oceny. Spróbuj jeszcze raz."));
      return;
    }
    stateRef.current = { status: "done", code: work.code };
    setState(stateRef.current);
  };

  const criteria = checklist.filter((c) => c.kind === "criterion");
  const tests = checklist.filter((c) => c.kind === "test");

  const renderItem = (c: (typeof checklist)[number]) => {
    const value = answers[key(c.kind, c.id)];
    const set = (v: boolean) => setAnswers((a) => ({ ...a, [key(c.kind, c.id)]: v }));
    return (
      <li key={key(c.kind, c.id)} className="p-3">
        <p className="font-medium">{c.name}</p>
        {c.description && <p className="text-sm text-muted">{c.description}</p>}
        <div className="mt-2 flex gap-2" role="radiogroup" aria-label={c.name}>
          <button
            type="button"
            role="radio"
            aria-checked={value === true}
            className={`inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg border px-3 py-1.5 text-sm transition ${
              value === true ? "border-accent bg-accent/15 text-accent" : "border-line text-muted hover:text-text"
            }`}
            onClick={() => set(true)}
          >
            <Check size={14} aria-hidden /> spełnia
          </button>
          <button
            type="button"
            role="radio"
            aria-checked={value === false}
            className={`inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg border px-3 py-1.5 text-sm transition ${
              value === false ? "border-danger bg-danger/15 text-danger" : "border-line text-muted hover:text-text"
            }`}
            onClick={() => set(false)}
          >
            <X size={14} aria-hidden /> nie spełnia
          </button>
        </div>
      </li>
    );
  };

  return (
    <div className="space-y-4">
      <div className="card flex flex-wrap items-center justify-between gap-3 p-4">
        <div>
          <p className="eyebrow">{"// ocena koleżeńska"}</p>
          <h1 className="mt-1 text-xl font-bold">Sprawdzasz pracę {work.code}</h1>
          <p className="mt-1 text-sm text-muted">
            {work.taskTitle} · Oceń każdą pozycję. Twoja ocena nie zmienia wyniku kolegi — trafia do nauczyciela.
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <span className="chip">
            ocenione: {answered}/{checklist.length}
          </span>
          {answered > 0 && <span className="chip">spełnia: {met}</span>}
        </div>
      </div>

      <p className="alert-warn flex items-start gap-2">
        <ShieldAlert size={16} className="mt-0.5 shrink-0" aria-hidden />
        <span>{PEER_HONESTY_WARNING}</span>
      </p>

      <div className="card overflow-hidden">
        <button
          type="button"
          className="flex w-full items-center gap-2 px-4 py-2.5 text-left font-semibold transition hover:bg-white/[0.03]"
          aria-expanded={showSheet}
          onClick={() => setShowSheet((v) => !v)}
        >
          {showSheet ? <ChevronDown size={16} aria-hidden /> : <ChevronRight size={16} aria-hidden />}
          Arkusz zadania
        </button>
        {showSheet && (
          <div className="max-h-[40vh] overflow-auto border-t border-white/[0.06]">
            <TaskSheet text={work.contentMd} title={work.taskTitle} pageViews={previewImages(work.files)} />
          </div>
        )}
      </div>

      <div className="grid gap-4 xl:grid-cols-2">
        <div className="card overflow-hidden">
          <h2 className="border-b border-white/[0.06] px-4 py-2.5 font-semibold">Kod pracy (tylko odczyt)</h2>
          <StudentFilesViewer files={work.files} height={380} />
        </div>
        <div className="card overflow-hidden" style={{ minHeight: 440 }}>
          <h2 className="border-b border-white/[0.06] px-4 py-2.5 font-semibold">Podgląd pracy</h2>
          <div style={{ height: 400 }}>
            <PreviewPane files={work.files} revision={0} runtime={work.runtime} />
          </div>
        </div>
      </div>

      {criteria.length > 0 && (
        <div className="card overflow-hidden">
          <h2 className="border-b border-white/[0.06] px-4 py-2.5 font-semibold">Kryteria</h2>
          <ul className="divide-y divide-white/[0.06]">{criteria.map(renderItem)}</ul>
        </div>
      )}
      {tests.length > 0 && (
        <div className="card overflow-hidden">
          <h2 className="border-b border-white/[0.06] px-4 py-2.5 font-semibold">Wymagania sprawdzane testami</h2>
          <ul className="divide-y divide-white/[0.06]">{tests.map(renderItem)}</ul>
        </div>
      )}

      <div className="card p-4">
        <label className="label" htmlFor="peer-comment">
          Komentarz dla autora (opcjonalny — przeczyta go nauczyciel)
        </label>
        <textarea
          id="peer-comment"
          className="input min-h-[5rem]"
          value={comment}
          maxLength={COMMENT_MAX}
          onChange={(e) => setComment(e.target.value)}
          placeholder="Co jest dobrze zrobione, a co warto poprawić?"
        />
        <p className="mt-1 text-right font-mono text-xs text-muted">
          {comment.length}/{COMMENT_MAX}
        </p>
        {error && <p className="alert-error mt-3">{error}</p>}
        <button
          type="button"
          className="btn-primary mt-3 w-full py-3"
          onClick={() => void send()}
          disabled={!complete || sending}
        >
          {sending
            ? "Wysyłanie…"
            : complete
              ? "Wyślij ocenę"
              : `Oceń wszystkie pozycje (zostało ${checklist.length - answered})`}
        </button>
      </div>
    </div>
  );
}

function Shell({ children }: { children: React.ReactNode }) {
  return (
    <div className="mx-auto max-w-lg animate-fade-up">
      <div className="card p-6 text-center sm:p-8">{children}</div>
    </div>
  );
}
