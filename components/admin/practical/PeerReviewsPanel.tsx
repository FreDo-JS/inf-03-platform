"use client";

import { useEffect, useState } from "react";
import { parsePeerChecks } from "@/lib/practical/parse";
import type { TeacherVerdictSource } from "@/lib/practical/peer";
import { PeerReviewDetail, type PeerReviewView } from "@/components/admin/practical/PeerReviewDetail";
import { getBrowserSupabase } from "@/lib/supabase/client";
import type { AutoResult, ManualScore, PracticalAttemptRow, PracticalTaskRow, TestOverride } from "@/types/practical";
import { Users } from "lucide-react";

type Review = PeerReviewView;

type Person = TeacherVerdictSource & { name: string };

type Props = {
  attempt: PracticalAttemptRow;
  task: PracticalTaskRow;
};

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
        .select("id, reviewer_attempt_id, target_attempt_id, code, checks, comment, assigned_at, submitted_at")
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
        assignedAt: r.assigned_at,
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

  return (
    <div className="card overflow-hidden">
      <h3 className="flex items-center gap-2 border-b border-white/[0.06] px-4 py-2.5 font-semibold">
        <Users size={16} aria-hidden /> Ocena koleżeńska
        <span className="text-xs font-normal text-muted">podgląd — nie zmienia wyniku</span>
      </h3>

      <div className="px-4 py-3">
        <p className="label">Kto ocenił tę pracę</p>
        {received.length === 0 ? (
          <p className="text-sm text-muted">Tej pracy nikt jeszcze nie ocenił.</p>
        ) : (
          <ul className="space-y-5">
            {received.map((r) => (
              <li key={r.id}>
                <PeerReviewDetail review={r} task={task} work={attempt} reviewerName={name(r.reviewerId)} targetName={attempt.student_name} />
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="border-t border-white/[0.06] px-4 py-3">
        <p className="label">Jak {attempt.student_name} ocenił(a) pracę kolegi</p>
        {given ? (
          <PeerReviewDetail
            review={given}
            task={task}
            work={people.get(given.targetId)}
            reviewerName={attempt.student_name}
            targetName={name(given.targetId)}
          />
        ) : (
          <p className="text-sm text-muted">Nie dostał(a) pracy do oceny.</p>
        )}
      </div>
    </div>
  );
}
