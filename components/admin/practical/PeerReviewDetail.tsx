"use client";

import {
  teacherAgreement,
  teacherVerdict,
  UNIFORM_LABEL,
  uniformVerdict,
  VERDICT_SOURCE_LABEL,
  type TeacherVerdictSource,
} from "@/lib/practical/peer";
import type { PeerCheck, PracticalTaskRow } from "@/types/practical";
import { AlertTriangle, ArrowRight, Check, Minus, X } from "lucide-react";

/** Jedna ocena koleżeńska w postaci potrzebnej do podglądu. */
export type PeerReviewView = {
  id: string;
  reviewerId: string;
  targetId: string;
  code: string;
  checks: PeerCheck[];
  comment: string;
  assignedAt: string | null;
  submittedAt: string | null;
};

type Props = {
  review: PeerReviewView;
  /** zadanie — nazwy pozycji listy; bez niego pokazujemy identyfikatory */
  task: Pick<PracticalTaskRow, "manual_criteria" | "auto_tests"> | undefined;
  /** ocena ocenianej pracy przez nauczyciela/automat; bez niej nie ma porównania */
  work: TeacherVerdictSource | undefined;
  reviewerName: string;
  targetName: string;
  /** czy pokazać nagłówek „kto → czyją pracę” (w panelu pracy bywa zbędny) */
  showWho?: boolean;
};

const time = (iso: string) =>
  new Date(iso).toLocaleString("pl-PL", { day: "2-digit", month: "2-digit", hour: "2-digit", minute: "2-digit" });

function duration(from: string, to: string): string | null {
  const ms = new Date(to).getTime() - new Date(from).getTime();
  if (!Number.isFinite(ms) || ms < 0) return null;
  const min = Math.floor(ms / 60000);
  const sec = Math.round((ms % 60000) / 1000);
  return min > 0 ? `${min} min ${sec} s` : `${sec} s`;
}

/** Krótkie podsumowanie oceny: liczba „spełnia”, zgodność z nauczycielem, flaga jednolitej oceny. */
export function PeerReviewSummary({ review, task, work }: Pick<Props, "review" | "task" | "work">) {
  if (!review.submittedAt) return <span className="chip border-warn/40 text-warn">ocenia…</span>;
  const met = review.checks.filter((c) => c.met).length;
  const uniform = uniformVerdict(review.checks);
  const agree = task && work ? teacherAgreement(review.checks, task, work) : { same: 0, total: 0 };
  const pct = agree.total > 0 ? Math.round((agree.same / agree.total) * 100) : null;
  return (
    <>
      <span className="chip">
        spełnia {met}/{review.checks.length}
      </span>
      {pct !== null && (
        <span
          className={`chip ${pct >= 75 ? "border-accent/40 text-accent" : pct >= 50 ? "border-warn/40 text-warn" : "border-danger/40 text-danger"}`}
          title="Zgodność z Twoją oceną (testy: korekta albo automat, kryteria: Twoja ocena). Pozycje bez Twojej oceny pominięte."
        >
          zgodność z nauczycielem {agree.same}/{agree.total} ({pct}%)
        </span>
      )}
      {uniform && (
        <span className="chip border-danger/50 bg-danger/10 text-danger" title="Możliwa ocena losowa lub nieuczciwa">
          <AlertTriangle size={12} aria-hidden /> {UNIFORM_LABEL[uniform]}
        </span>
      )}
    </>
  );
}

function Verdict({ met, label }: { met: boolean | null; label?: string }) {
  if (met === null)
    return (
      <span className="inline-flex items-center gap-1 text-muted">
        <Minus size={14} aria-hidden /> brak oceny
      </span>
    );
  return (
    <span className={`inline-flex items-center gap-1 ${met ? "text-accent" : "text-danger"}`}>
      {met ? <Check size={14} aria-hidden /> : <X size={14} aria-hidden />}
      {met ? "spełnia" : "nie spełnia"}
      {label && <span className="text-xs text-muted">({label})</span>}
    </span>
  );
}

/**
 * Pełny podgląd jednej oceny koleżeńskiej dla nauczyciela: kto oceniał czyją pracę, kiedy
 * i jak długo, każda pozycja listy z oceną ucznia obok oceny nauczyciela/automatu
 * (rozbieżności wyróżnione), komentarz i sygnał „wszystko tak samo”. Niczego nie zmienia.
 */
export function PeerReviewDetail({ review, task, work, reviewerName, targetName, showWho = true }: Props) {
  const itemName = (c: PeerCheck) =>
    c.kind === "criterion"
      ? (task?.manual_criteria.find((m) => m.id === c.id)?.name ?? c.id)
      : (task?.auto_tests.find((t) => t.id === c.id)?.name ?? c.id);

  const took = review.assignedAt && review.submittedAt ? duration(review.assignedAt, review.submittedAt) : null;
  const mismatches =
    task && work
      ? review.checks.filter((c) => {
          const t = teacherVerdict(c, task, work);
          return t !== null && t.met !== c.met;
        }).length
      : 0;

  return (
    <div className="space-y-3">
      {showWho && (
        <div className="flex flex-wrap items-center gap-2 text-sm">
          <span className="font-medium">{reviewerName}</span>
          <ArrowRight size={14} className="text-muted" aria-hidden />
          <span>
            praca <span className="font-medium">{targetName}</span>
          </span>
          <span className="chip" title="Pod tym kodem oceniający widział pracę (bez imienia autora)">
            {review.code}
          </span>
        </div>
      )}

      <div className="flex flex-wrap items-center gap-2 text-xs text-muted">
        {review.assignedAt && <span>przydzielono {time(review.assignedAt)}</span>}
        {review.submittedAt ? (
          <>
            <span>· wysłano {time(review.submittedAt)}</span>
            {took && <span>· oceniał(a) {took}</span>}
          </>
        ) : (
          <span className="text-warn">· jeszcze nie wysłał(a) oceny</span>
        )}
      </div>

      {review.submittedAt && (
        <>
          <div className="flex flex-wrap items-center gap-2">
            <PeerReviewSummary review={review} task={task} work={work} />
            {mismatches > 0 && <span className="chip border-warn/40 text-warn">rozbieżności: {mismatches}</span>}
          </div>

          <ul className="divide-y divide-white/[0.05] rounded-lg border border-white/[0.06] text-sm">
            {review.checks.map((c) => {
              const t = task && work ? teacherVerdict(c, task, work) : null;
              const differs = t !== null && t.met !== c.met;
              return (
                <li
                  key={`${c.kind}:${c.id}`}
                  className={`grid gap-1 px-3 py-2 md:grid-cols-[minmax(0,1fr)_9rem_13rem] md:items-center md:gap-3 ${differs ? "bg-warn/[0.06]" : ""}`}
                >
                  <span className="min-w-0 break-words">
                    {itemName(c)}
                    <span className="ml-2 text-xs text-muted">{c.kind === "criterion" ? "kryterium" : "test"}</span>
                  </span>
                  <span>
                    <span className="mr-1 text-xs text-muted md:hidden">uczeń:</span>
                    <Verdict met={c.met} />
                  </span>
                  <span className={differs ? "font-medium" : ""}>
                    <span className="mr-1 text-xs text-muted md:hidden">nauczyciel:</span>
                    <Verdict met={t?.met ?? null} label={t ? VERDICT_SOURCE_LABEL[t.source] : undefined} />
                  </span>
                </li>
              );
            })}
          </ul>

          <div>
            <p className="label">Komentarz oceniającego</p>
            {review.comment.trim() ? (
              <p className="surface whitespace-pre-wrap p-2.5 text-sm">{review.comment}</p>
            ) : (
              <p className="text-sm text-muted">bez komentarza</p>
            )}
          </div>
        </>
      )}
    </div>
  );
}
