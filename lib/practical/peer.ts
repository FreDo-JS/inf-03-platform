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

/** Skąd wzięła się ocena, z którą porównujemy: korekta nauczyciela, automat albo punkty kryterium. */
export type TeacherVerdict = { met: boolean; source: "override" | "auto" | "teacher" };

export const VERDICT_SOURCE_LABEL: Record<TeacherVerdict["source"], string> = {
  override: "Twoja korekta",
  auto: "automat",
  teacher: "Twoja ocena",
};

/**
 * Ocena jednej pozycji przez nauczyciela/automat: przy testach korekta nauczyciela, a bez niej
 * wynik automatu (o ile praca była sprawdzona); przy kryteriach — punkty nauczyciela
 * (spełnia = pełny punkt). `null`, gdy pozycja nie ma jeszcze oceny.
 */
export function teacherVerdict(
  check: Pick<PeerCheck, "id" | "kind">,
  task: Pick<PracticalTaskRow, "manual_criteria">,
  work: TeacherVerdictSource,
): TeacherVerdict | null {
  if (check.kind === "test") {
    const override = work.overrides.find((o) => o.id === check.id);
    if (override) return { met: override.passed, source: "override" };
    const auto = work.auto_checked_at ? work.auto_results.find((r) => r.id === check.id) : undefined;
    return auto ? { met: auto.passed, source: "auto" } : null;
  }
  const score = work.manual_scores.find((m) => m.id === check.id);
  if (score === undefined) return null;
  const max = task.manual_criteria.find((m) => m.id === check.id)?.points ?? 1;
  return { met: score.points >= max && max > 0, source: "teacher" };
}

/** Zgodność oceny koleżeńskiej z oceną pracy (zob. `teacherVerdict`). Pozycje bez oceny nauczyciela pomijamy. */
export function teacherAgreement(
  checks: readonly PeerCheck[],
  task: Pick<PracticalTaskRow, "manual_criteria">,
  work: TeacherVerdictSource,
): { same: number; total: number } {
  let same = 0;
  let total = 0;
  for (const c of checks) {
    const teacher = teacherVerdict(c, task, work);
    if (teacher === null) continue;
    total++;
    if (teacher.met === c.met) same++;
  }
  return { same, total };
}
