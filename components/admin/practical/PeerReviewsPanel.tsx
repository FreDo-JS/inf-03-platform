"use client";

import { useEffect, useState } from "react";
import { parsePeerChecks } from "@/lib/practical/parse";
import { teacherAgreement, UNIFORM_LABEL, uniformVerdict, type TeacherVerdictSource } from "@/lib/practical/peer";
import { getBrowserSupabase } from "@/lib/supabase/client";
import type { AutoResult, ManualScore, PeerCheck, PracticalAttemptRow, PracticalTaskRow, TestOverride } from "@/types/practical";
import { AlertTriangle, Check, Users, X } from "lucide-react";

type Review = {
  id: string;
  reviewerId: string;
  targetId: string;
  code: string;
  checks: PeerCheck[];
  comment: string;
  submittedAt: string | null;
};

type Person = TeacherVerdictSource & { name: string };

type Props = {
  attempt: PracticalAttemptRow;
  task: PracticalTaskRow;
};

const time = (iso: string) =>
  new Date(iso).toLocaleString("pl-PL", { day: "2-digit", month: "2-digit", hour: "2-digit", minute: "2-digit" });

/**
 * Oceny koleżeńskie przy sprawdzaniu pracy (046): kto ocenił tę pracę i jak, oraz jak jej
 * autor ocenił pracę kolegi. Przy każdej ocenie: zgodność z oceną nauczyciela/automatu
 * i sygnał „wszystko na tak / wszystko na nie” — podstawa do obniżenia oceny za
 * nieuczciwe ocenianie. Sam panel niczego nie zmienia w wyniku.
 */
export function PeerReviewsPanel({ attempt, task }: Props) {
  const [reviews, setReviews] = useState<Review[] | null>(null);
  const [people, setPeople] = useState<Map<string, Person>>(new Map());

  useEffect(() => {
    let cancelled = false;
    void (async () => {
      const supabase = getBrowserSupabase();
      const { data, error } = await supabase
        .from("practical_peer_reviews")
        .select("id, reviewer_attempt_id, target_attempt_id, code, checks, comment, submitted_at")
        .or(`target_attempt_id.eq.${attempt.id},reviewer_attempt_id.eq.${attempt.id}`);
      if (cancelled) return;
      if (error || !data) {
        setReviews([]);
        return;
      }
      const list: Review[] = data.map((r) => ({
        id: r.id,
        reviewerId: r.reviewer_attempt_id,
        targetId: r.target_attempt_id,
        code: r.code,
        checks: parsePeerChecks(r.checks),
        comment: r.comment,
        submittedAt: r.submitted_at,
      }));
      const ids = [...new Set(list.flatMap((r) => [r.reviewerId, r.targetId]))];
      if (ids.length > 0) {
        const { data: rows } = await supabase
          .from("practical_attempts")
          .select("id, student_name, auto_results, auto_checked_at, overrides, manual_scores")
          .in("id", ids);
        if (!cancelled)
          setPeople(
            new Map(
              (rows ?? []).map((p) => [
                p.id,
                {
                  name: p.student_name,
                  auto_results: (Array.isArray(p.auto_results) ? p.auto_results : []) as AutoResult[],
                  auto_checked_at: p.auto_checked_at,
                  overrides: (Array.isArray(p.overrides) ? p.overrides : []) as TestOverride[],
                  manual_scores: (Array.isArray(p.manual_scores) ? p.manual_scores : []) as ManualScore[],
                },
              ]),
            ),
          );
      }
      if (!cancelled) setReviews(list);
    })();
    return () => {
      cancelled = true;
    };
  }, [attempt.id]);

  if (reviews === null || reviews.length === 0) return null;

  const received = reviews.filter((r) => r.targetId === attempt.id);
  const given = reviews.find((r) => r.reviewerId === attempt.id);
  const name = (id: string) => (id === attempt.id ? attempt.student_name : (people.get(id)?.name ?? "uczeń"));

  const itemName = (c: PeerCheck) =>
    c.kind === "criterion"
      ? (task.manual_criteria.find((m) => m.id === c.id)?.name ?? c.id)
      : (task.auto_tests.find((t) => t.id === c.id)?.name ?? c.id);

  /** Ocena oceniającego: ile pozycji, zgodność z nauczycielem, sygnał ostrzegawczy. */
  const renderSummary = (review: Review, work: TeacherVerdictSource | undefined) => {
    if (!review.submittedAt) return <span className="chip border-warn/40 text-warn">w trakcie oceniania</span>;
    const met = review.checks.filter((c) => c.met).length;
    const uniform = uniformVerdict(review.checks);
    const agree = work ? teacherAgreement(review.checks, task, work) : { same: 0, total: 0 };
    const pct = agree.total > 0 ? Math.round((agree.same / agree.total) * 100) : null;
    return (
      <>
        <span className="chip">
          spełnia {met}/{review.checks.length} · {time(review.submittedAt)}
        </span>
        {pct !== null && (
          <span
            className={`chip ${pct >= 75 ? "border-accent/40 text-accent" : pct >= 50 ? "border-warn/40 text-warn" : "border-danger/40 text-danger"}`}
            title="Zgodność z Twoją oceną (testy: korekta albo automat, kryteria: Twoje punkty). Pozycje bez Twojej oceny pominięte."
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
  };

  return (
    <div className="card overflow-hidden">
      <h3 className="flex items-center gap-2 border-b border-white/[0.06] px-4 py-2.5 font-semibold">
        <Users size={16} aria-hidden /> Ocena koleżeńska
        <span className="text-xs font-normal text-muted">podgląd — nie zmienia wyniku</span>
      </h3>

      <div className="px-4 py-3">
        <p className="label">Ocenił tę pracę</p>
        {received.length === 0 ? (
          <p className="text-sm text-muted">Tej pracy nikt jeszcze nie ocenił.</p>
        ) : (
          <ul className="space-y-4">
            {received.map((r) => (
              <li key={r.id}>
                <div className="flex flex-wrap items-center gap-2">
                  <p className="font-medium">{name(r.reviewerId)}</p>
                  <span className="chip">widział pracę jako {r.code}</span>
                  {renderSummary(r, attempt)}
                </div>
                {r.submittedAt && (
                  <ul className="mt-2 space-y-1 text-sm">
                    {r.checks.map((c) => {
                      const override = c.kind === "test" ? attempt.overrides.find((o) => o.id === c.id) : undefined;
                      const auto =
                        c.kind === "test" && attempt.auto_checked_at ? attempt.auto_results.find((a) => a.id === c.id) : undefined;
                      const teacher = override?.passed ?? auto?.passed;
                      return (
                        <li key={`${c.kind}:${c.id}`} className="flex items-start gap-2">
                          {c.met ? (
                            <Check size={16} className="mt-0.5 shrink-0 text-accent" aria-label="spełnia" />
                          ) : (
                            <X size={16} className="mt-0.5 shrink-0 text-danger" aria-label="nie spełnia" />
                          )}
                          <span className="min-w-0 flex-1">
                            {itemName(c)}
                            {teacher !== undefined && teacher !== c.met && (
                              <span className="ml-2 text-xs text-warn">
                                ({override ? "Twoja korekta" : "automat"}: {teacher ? "spełnia" : "nie spełnia"})
                              </span>
                            )}
                          </span>
                        </li>
                      );
                    })}
                  </ul>
                )}
                {r.comment && <p className="surface mt-2 whitespace-pre-wrap p-2.5 text-sm">{r.comment}</p>}
              </li>
            ))}
          </ul>
        )}
      </div>

      {given && (
        <div className="border-t border-white/[0.06] px-4 py-3">
          <p className="label">{attempt.student_name} oceniał(a)</p>
          <div className="flex flex-wrap items-center gap-2 text-sm">
            <span>
              pracę <span className="font-medium text-text">{name(given.targetId)}</span> ({given.code})
            </span>
            {given.submittedAt ? (
              renderSummary(given, people.get(given.targetId))
            ) : (
              <span className="chip border-warn/40 text-warn">nie wysłał(a) oceny</span>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
