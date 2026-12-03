// Ocena koleżeńska (046) — rachunki wspólne dla ekranu ucznia i panelu nauczyciela.
// Czyste funkcje, bez Reacta i bez bazy.

import type { AutoResult, ManualScore, PeerCheck, PracticalTaskRow, TestOverride } from "@/types/practical";

/** Treść ostrzeżenia dla ucznia — jedno źródło dla ekranu zasad i potwierdzenia wysyłki. */
export const PEER_HONESTY_WARNING =
  "Ocena nie może być losowa. Jeśli ocenisz wszystko na „spełnia” albo wszystko na „nie spełnia”, Twoja ocena zostanie obniżona za nieuczciwe traktowanie kolegi i nieprofesjonalne podejście do zadania.";

/**
 * Czy sprawdzający zaznaczył wszystko tak samo. To sygnał dla nauczyciela, nie wyrok —
 * idealna praca może naprawdę spełniać wszystko. Przy jednej pozycji nie ma czego porównywać.
 */
export function uniformVerdict(checks: readonly PeerCheck[]): "all_met" | "all_unmet" | null {
  if (checks.length < 2) return null;
  if (checks.every((c) => c.met)) return "all_met";
  if (checks.every((c) => !c.met)) return "all_unmet";
  return null;
}

export const UNIFORM_LABEL = {
  all_met: "wszystko na „spełnia”",
  all_unmet: "wszystko na „nie spełnia”",
} as const;

/** Ocena nauczyciela/automatu pracy, z którą porównujemy ocenę koleżeńską. */
export type TeacherVerdictSource = {
  auto_results: AutoResult[];
  auto_checked_at: string | null;
  overrides: TestOverride[];
  manual_scores: ManualScore[];
};

/**
 * Zgodność oceny koleżeńskiej z oceną pracy: przy testach liczy się korekta nauczyciela,
 * a bez niej wynik automatu (o ile praca była sprawdzona); przy kryteriach — punkty
 * nauczyciela (spełnia = pełny punkt). Pozycje bez oceny nauczyciela pomijamy.
 */
export function teacherAgreement(
  checks: readonly PeerCheck[],
  task: Pick<PracticalTaskRow, "manual_criteria">,
  work: TeacherVerdictSource,
): { same: number; total: number } {
  let same = 0;
  let total = 0;
  for (const c of checks) {
    let teacher: boolean | undefined;
    if (c.kind === "test") {
      const override = work.overrides.find((o) => o.id === c.id);
      const auto = work.auto_checked_at ? work.auto_results.find((r) => r.id === c.id) : undefined;
      teacher = override?.passed ?? auto?.passed;
    } else {
      const score = work.manual_scores.find((m) => m.id === c.id);
      const max = task.manual_criteria.find((m) => m.id === c.id)?.points ?? 1;
      teacher = score === undefined ? undefined : score.points >= max && max > 0;
    }
    if (teacher === undefined) continue;
    total++;
    if (teacher === c.met) same++;
  }
  return { same, total };
}
