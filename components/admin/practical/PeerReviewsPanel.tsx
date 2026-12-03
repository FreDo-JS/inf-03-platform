"use client";

import { useEffect, useState } from "react";
import { parsePeerChecks } from "@/lib/practical/parse";
import { getBrowserSupabase } from "@/lib/supabase/client";
import type { AutoResult, PeerCheck, PracticalTaskRow } from "@/types/practical";
import { Check, Users, X } from "lucide-react";

type Review = {
  id: string;
  reviewerId: string;
  targetId: string;
  code: string;
  checks: PeerCheck[];
  comment: string;
  submittedAt: string | null;
};

type Props = {
  attemptId: string;
  task: PracticalTaskRow;
  /** wyniki automatu tej pracy — do porównania z oceną kolegi przy testach */
  autoResults: AutoResult[];
};

const time = (iso: string) =>
  new Date(iso).toLocaleString("pl-PL", { day: "2-digit", month: "2-digit", hour: "2-digit", minute: "2-digit" });

/**
 * Oceny koleżeńskie tej pracy (046): kto ją sprawdzał i jak, oraz czyją pracę
 * sprawdzał jej autor. Tylko podgląd — nie wpływa na wynik. Bez migracji 046
 * (brak tabeli) panel się nie pokazuje.
 */
export function PeerReviewsPanel({ attemptId, task, autoResults }: Props) {
  const [reviews, setReviews] = useState<Review[] | null>(null);
  const [names, setNames] = useState<Map<string, string>>(new Map());

  useEffect(() => {
    let cancelled = false;
    void (async () => {
      const supabase = getBrowserSupabase();
      const { data, error } = await supabase
        .from("practical_peer_reviews")
        .select("id, reviewer_attempt_id, target_attempt_id, code, checks, comment, submitted_at")
        .or(`target_attempt_id.eq.${attemptId},reviewer_attempt_id.eq.${attemptId}`);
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
        const { data: people } = await supabase.from("practical_attempts").select("id, student_name").in("id", ids);
        if (!cancelled) setNames(new Map((people ?? []).map((p) => [p.id, p.student_name])));
      }
      if (!cancelled) setReviews(list);
    })();
    return () => {
      cancelled = true;
    };
  }, [attemptId]);

  if (reviews === null || reviews.length === 0) return null;

  const received = reviews.filter((r) => r.targetId === attemptId);
  const given = reviews.find((r) => r.reviewerId === attemptId);
  const name = (id: string) => names.get(id) ?? "uczeń";

  const itemName = (c: PeerCheck) =>
    c.kind === "criterion"
      ? (task.manual_criteria.find((m) => m.id === c.id)?.name ?? c.id)
      : (task.auto_tests.find((t) => t.id === c.id)?.name ?? c.id);

  return (
    <div className="card overflow-hidden">
      <h3 className="flex items-center gap-2 border-b border-white/[0.06] px-4 py-2.5 font-semibold">
        <Users size={16} aria-hidden /> Ocena koleżeńska
        <span className="text-xs font-normal text-muted">podgląd — nie zmienia wyniku</span>
      </h3>

      {received.length === 0 ? (
        <p className="px-4 py-3 text-sm text-muted">Tej pracy nikt jeszcze nie ocenił.</p>
      ) : (
        <ul className="divide-y divide-white/[0.06]">
          {received.map((r) => {
            const met = r.checks.filter((c) => c.met).length;
            return (
              <li key={r.id} className="p-4">
                <div className="flex flex-wrap items-center gap-2">
                  <p className="font-medium">{name(r.reviewerId)}</p>
                  <span className="chip">praca widoczna jako {r.code}</span>
                  {r.submittedAt ? (
                    <span className="chip border-accent/40 text-accent">
                      spełnia {met}/{r.checks.length} · {time(r.submittedAt)}
                    </span>
                  ) : (
                    <span className="chip border-warn/40 text-warn">w trakcie oceniania</span>
                  )}
                </div>
                {r.submittedAt && (
                  <ul className="mt-2 space-y-1 text-sm">
                    {r.checks.map((c) => {
                      const auto = c.kind === "test" ? autoResults.find((a) => a.id === c.id) : undefined;
                      return (
                        <li key={`${c.kind}:${c.id}`} className="flex items-start gap-2">
                          {c.met ? (
                            <Check size={16} className="mt-0.5 shrink-0 text-accent" aria-label="spełnia" />
                          ) : (
                            <X size={16} className="mt-0.5 shrink-0 text-danger" aria-label="nie spełnia" />
                          )}
                          <span className="min-w-0 flex-1">
                            {itemName(c)}
                            {auto && auto.passed !== c.met && (
                              <span className="ml-2 text-xs text-warn">(automat: {auto.passed ? "zaliczony" : "niezaliczony"})</span>
                            )}
                          </span>
                        </li>
                      );
                    })}
                  </ul>
                )}
                {r.comment && <p className="surface mt-2 whitespace-pre-wrap p-2.5 text-sm">{r.comment}</p>}
              </li>
            );
          })}
        </ul>
      )}

      {given && (
        <p className="border-t border-white/[0.06] px-4 py-3 text-sm text-muted">
          Autor tej pracy oceniał pracę: <span className="text-text">{name(given.targetId)}</span> ({given.code}) —{" "}
          {given.submittedAt ? "ocena wysłana" : "nie wysłał oceny"}.
        </p>
      )}
    </div>
  );
}
