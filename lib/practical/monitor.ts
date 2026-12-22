"use client";

// Dane podglądu sesji na żywo w panelu nauczyciela. Osobno od widoku, bo trzy rzeczy łatwo tu
// zepsuć: baza oddaje najwyżej 1000 wierszy naraz, starsza baza nie ma nowszych kolumn, a cała
// klasa zapisuje co kilka sekund, więc nie wolno za każdym razem pobierać wszystkiego.

import { isMissingColumn } from "@/lib/exam";
import { parsePeerChecks } from "@/lib/practical/parse";
import type { TeacherVerdictSource } from "@/lib/practical/peer";
import { getBrowserSupabase } from "@/lib/supabase/client";
import type { PeerReviewView } from "@/components/admin/practical/PeerReviewDetail";
import type { AutoResult, ManualScore, PracticalAttemptRow, PracticalSessionRow, TestOverride } from "@/types/practical";

export type MonitorRow = Pick<
  PracticalAttemptRow,
  | "id"
  | "session_id"
  | "student_name"
  | "status"
  | "last_saved_at"
  | "submitted_at"
  | "ended_reason"
  | "tab_switch_count"
  | "large_paste_count"
  | "created_at"
> & {
  /** do kiedy uczeń może wrócić tym samym imieniem (064) */
  rejoin_until?: string | null;
};

export type SessionDetails = {
  rows: MonitorRow[];
  /** kto czyją pracę ocenia koleżeńsko (046) */
  peers: PeerReviewView[];
  /** ocena nauczyciela i automatu dla prac objętych oceną koleżeńską — do porównania */
  work: Map<string, TeacherVerdictSource>;
};

export type SessionList = {
  sessions: PracticalSessionRow[];
  /** migracja 046: ocenianie koleżeńskie */
  hasPeer: boolean;
  /** migracja 064: limit opuszczeń okna i „Przywróć pracę” */
  hasLimit: boolean;
};

const SESSION_COLUMNS =
  "id, task_id, class_name, pin, status, minutes, allow_paste, pass_threshold, started_at, ends_at, created_at";
const ATTEMPT_COLUMNS =
  "id, session_id, student_name, status, last_saved_at, submitted_at, ended_reason, tab_switch_count, large_paste_count, created_at";
const SESSION_LIMIT = 50;
const PAGE = 1000;

/** Najnowsze sesje; `null` = nie udało się pobrać. Brak nowszych kolumn w bazie nie jest błędem. */
export async function fetchSessions(): Promise<SessionList | null> {
  const variants = [
    { hasPeer: true, hasLimit: true, columns: `${SESSION_COLUMNS}, peer_review, leave_limit` },
    { hasPeer: true, hasLimit: false, columns: `${SESSION_COLUMNS}, peer_review` },
    { hasPeer: false, hasLimit: false, columns: SESSION_COLUMNS },
  ] as const;
  for (const { columns, hasPeer, hasLimit } of variants) {
    const { data, error } = await getBrowserSupabase()
      .from("practical_sessions")
      .select(columns)
      .order("created_at", { ascending: false })
      .limit(SESSION_LIMIT);
    // lista kolumn składana w czasie działania — supabase-js nie wywnioskuje kształtu wiersza
    if (!error) return { sessions: data as unknown as PracticalSessionRow[], hasPeer, hasLimit };
    if (!isMissingColumn(error)) return null;
  }
  return null;
}

type Page = { data: unknown; error: unknown };

/** Wszystkie wiersze zapytania, po 1000 naraz. `null`, gdy którakolwiek porcja się nie uda. */
async function allRows<T>(page: (from: number, to: number) => PromiseLike<Page>): Promise<T[] | null> {
  const out: T[] = [];
  for (let from = 0; ; from += PAGE) {
    const { data, error } = await page(from, from + PAGE - 1);
    if (error || !Array.isArray(data)) return null;
    out.push(...(data as T[]));
    if (data.length < PAGE) return out;
  }
}

type PeerRowDb = {
  id: string;
  session_id: string;
  reviewer_attempt_id: string;
  target_attempt_id: string;
  code: string;
  checks: unknown;
  comment: string;
  assigned_at: string;
  submitted_at: string | null;
};

type WorkRowDb = {
  id: string;
  session_id: string;
  auto_results: unknown;
  auto_checked_at: string | null;
  overrides: unknown;
  manual_scores: unknown;
};

const list = <T,>(v: unknown): T[] => (Array.isArray(v) ? (v as T[]) : []);

/** Uczniowie i oceny koleżeńskie podanych sesji; `null` = nie udało się pobrać. */
export async function fetchDetails(
  sessionIds: readonly string[],
  has: Pick<SessionList, "hasPeer" | "hasLimit">,
): Promise<Map<string, SessionDetails> | null> {
  const out = new Map<string, SessionDetails>(sessionIds.map((id) => [id, { rows: [], peers: [], work: new Map() }]));
  if (sessionIds.length === 0) return out;
  const supabase = getBrowserSupabase();

  const [rows, peers] = await Promise.all([
    allRows<MonitorRow>((from, to) =>
      supabase
        .from("practical_attempts")
        .select(has.hasLimit ? `${ATTEMPT_COLUMNS}, rejoin_until` : ATTEMPT_COLUMNS)
        .in("session_id", sessionIds)
        .order("created_at", { ascending: true })
        .order("id", { ascending: true })
        .range(from, to),
    ),
    has.hasPeer
      ? allRows<PeerRowDb>((from, to) =>
          supabase
            .from("practical_peer_reviews")
            .select("id, session_id, reviewer_attempt_id, target_attempt_id, code, checks, comment, assigned_at, submitted_at")
            .in("session_id", sessionIds)
            .order("assigned_at", { ascending: true })
            .order("id", { ascending: true })
            .range(from, to),
        )
      : [],
  ]);
  if (!rows || !peers) return null;

  for (const r of rows) out.get(r.session_id)?.rows.push(r);
  for (const r of peers)
    out.get(r.session_id)?.peers.push({
      id: r.id,
      reviewerId: r.reviewer_attempt_id,
      targetId: r.target_attempt_id,
      code: r.code,
      checks: parsePeerChecks(r.checks),
      comment: r.comment,
      assignedAt: r.assigned_at,
      submittedAt: r.submitted_at,
    });

  const reviewed = [...new Set(peers.map((p) => p.session_id))];
  if (reviewed.length === 0) return out;
  const work = await allRows<WorkRowDb>((from, to) =>
    supabase
      .from("practical_attempts")
      .select("id, session_id, auto_results, auto_checked_at, overrides, manual_scores")
      .in("session_id", reviewed)
      .order("id", { ascending: true })
      .range(from, to),
  );
  if (!work) return null;
  for (const w of work)
    out.get(w.session_id)?.work.set(w.id, {
      auto_results: list<AutoResult>(w.auto_results),
      auto_checked_at: w.auto_checked_at,
      overrides: list<TestOverride>(w.overrides),
      manual_scores: list<ManualScore>(w.manual_scores),
    });
  return out;
}

/** Dokładna liczba prac w sesji, liczona przez bazę; `null` = nie wiadomo. */
export async function countAttempts(sessionId: string): Promise<number | null> {
  const { count, error } = await getBrowserSupabase()
    .from("practical_attempts")
    .select("id", { count: "exact", head: true })
    .eq("session_id", sessionId);
  return error ? null : count;
}
