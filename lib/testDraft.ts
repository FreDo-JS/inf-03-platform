// Rozpoczęty test w pamięci przeglądarki: tylko tyle, ile trzeba, żeby po odświeżeniu albo
// awarii wrócić w to samo miejsce. Pytania i czas zawsze oddaje serwer (test_resume, 064).

import { parseQuizAnswers } from "@/lib/validation";
import type { PublicQuestion, QuizAnswer } from "@/types/db";

export type TestDraft = {
  sessionId: string;
  name: string;
  /** numer kroku (pytania w wylosowanej kolejności) */
  step: number;
  order: number[];
  rightColumns: Record<number, string[]>;
  answers: QuizAnswer[];
  /** koniec testu według zegara tego komputera (ms) */
  endsAt: number;
  /** kiedy karta z testem ostatnio działała (ms) */
  seenAt: number;
};

const keyOf = (testId: string) => `inf03.test.${testId}`;

/** Serwer przyjmuje odpowiedzi jeszcze 5 minut po czasie — tyle samo trzymamy szkic. */
const KEEP_AFTER_END_MS = 5 * 60 * 1000;

const isRecord = (v: unknown): v is Record<string, unknown> => typeof v === "object" && v !== null && !Array.isArray(v);
const isTime = (v: unknown): v is number => typeof v === "number" && Number.isFinite(v) && v > 0;

export function parseTestDraft(raw: string | null, now: number): TestDraft | null {
  if (raw === null) return null;
  let v: unknown;
  try {
    v = JSON.parse(raw);
  } catch {
    return null;
  }
  if (!isRecord(v) || v.v !== 1) return null;
  const { sessionId, name, step, order, rightColumns, answers, endsAt, seenAt } = v;
  if (typeof sessionId !== "string" || typeof name !== "string" || !isTime(endsAt) || !isTime(seenAt)) return null;
  if (now > endsAt + KEEP_AFTER_END_MS) return null;
  if (!Array.isArray(order) || !Array.isArray(answers)) return null;
  const list = parseQuizAnswers(answers, answers.length);
  if (list === null) return null;
  const columns: Record<number, string[]> = {};
  if (isRecord(rightColumns)) {
    for (const [k, col] of Object.entries(rightColumns)) {
      if (Array.isArray(col) && col.every((x): x is string => typeof x === "string")) columns[Number(k)] = col;
    }
  }
  return {
    sessionId,
    name,
    step: typeof step === "number" && Number.isInteger(step) && step >= 0 ? step : 0,
    order: order.filter((x): x is number => typeof x === "number"),
    rightColumns: columns,
    answers: list,
    endsAt,
    seenAt,
  };
}

export function readTestDraft(testId: string, now: number = Date.now()): TestDraft | null {
  try {
    const raw = window.localStorage.getItem(keyOf(testId));
    const draft = parseTestDraft(raw, now);
    if (raw !== null && draft === null) window.localStorage.removeItem(keyOf(testId));
    return draft;
  } catch {
    return null;
  }
}

export function writeTestDraft(testId: string, draft: TestDraft): void {
  try {
    window.localStorage.setItem(keyOf(testId), JSON.stringify({ v: 1, ...draft }));
  } catch {
    /* brak miejsca albo pamięć wyłączona — odpowiedzi i tak co chwilę trafiają na serwer */
  }
}

export function clearTestDraft(testId: string): void {
  try {
    window.localStorage.removeItem(keyOf(testId));
  } catch {
    /* jak wyżej */
  }
}

const samePermutation = (a: readonly string[], b: readonly string[]): boolean =>
  a.length === b.length && [...a].sort().join("\u0000") === [...b].sort().join("\u0000");

/**
 * Układ testu po powrocie. Zapis w przeglądarce może być uszkodzony, a nauczyciel mógł zmienić
 * test, więc każdy element sprawdzamy z pytaniami z serwera; `null` = trzeba wylosować od nowa.
 */
export function restoreLayout(
  draft: TestDraft,
  questions: readonly PublicQuestion[],
): { step: number; order: number[]; rightColumns: Record<number, string[]>; answers: QuizAnswer[] } | null {
  const n = questions.length;
  if (draft.order.length !== n || draft.answers.length !== n || draft.step >= n) return null;
  if (new Set(draft.order).size !== n || draft.order.some((i) => !Number.isInteger(i) || i < 0 || i >= n)) return null;
  const rightColumns: Record<number, string[]> = {};
  questions.forEach((q, i) => {
    if (q.type !== "matching") return;
    const saved = draft.rightColumns[i];
    rightColumns[i] = saved !== undefined && samePermutation(saved, q.right) ? saved : q.right;
  });
  return { step: draft.step, order: draft.order, rightColumns, answers: draft.answers };
}
