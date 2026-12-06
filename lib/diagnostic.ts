// Test diagnostyczny (048) — rachunki i odczyt danych wspólne dla ucznia i panelu.
// Czyste funkcje, bez Reacta i bez bazy. Ocenę liczy serwer; tu tylko ją pokazujemy.

import type { AnswerKey, Json, QuizAnswer } from "@/types/db";
import {
  DIAGNOSTIC_TEST_ID,
  type DiagnosticDraft,
  type DiagnosticMeta,
  type DiagnosticQuestion,
  type DiagnosticResult,
  type DiagnosticSection,
  type DiagnosticTest,
  type SectionScore,
} from "@/types/diagnostic";

const isObj = (v: unknown): v is Record<string, unknown> =>
  typeof v === "object" && v !== null && !Array.isArray(v);
const isStr = (v: unknown): v is string => typeof v === "string";
const strArr = (v: unknown): v is string[] =>
  Array.isArray(v) && v.every(isStr);

function parseQuestion(v: unknown): DiagnosticQuestion | null {
  if (!isObj(v) || !isStr(v.text)) return null;
  const code = isStr(v.code) ? v.code : undefined;
  switch (v.type) {
    case "closed":
    case "select":
      return strArr(v.options)
        ? {
            type: v.type,
            text: v.text,
            options: v.options,
            ...(code ? { code } : {}),
          }
        : null;
    case "multi":
      return strArr(v.options)
        ? { type: "multi", text: v.text, options: v.options }
        : null;
    case "input":
      return { type: "input", text: v.text };
    case "gaps":
      return isStr(v.code)
        ? { type: "gaps", text: v.text, code: v.code }
        : null;
    case "matching":
      return strArr(v.left) && strArr(v.right)
        ? { type: "matching", text: v.text, left: v.left, right: v.right }
        : null;
    default:
      return null;
  }
}

function parseSections(v: unknown): DiagnosticSection[] | null {
  if (!Array.isArray(v)) return null;
  const out: DiagnosticSection[] = [];
  for (const s of v) {
    if (!isObj(s) || !isStr(s.id) || !isStr(s.title)) return null;
    out.push({ id: s.id, title: s.title });
  }
  return out;
}

/** Odpowiedź `diagnostic_get` → test; `null`, gdy kształt się nie zgadza (albo testu nie ma). */
export function parseDiagnosticTest(raw: Json | null): DiagnosticTest | null {
  if (!isObj(raw) || !isStr(raw.id) || !isStr(raw.title)) return null;
  const sections = parseSections(raw.sections);
  if (!sections || !Array.isArray(raw.questions) || !Array.isArray(raw.meta))
    return null;
  const questions: DiagnosticQuestion[] = [];
  for (const q of raw.questions) {
    const p = parseQuestion(q);
    if (!p) return null;
    questions.push(p);
  }
  const meta: DiagnosticMeta[] = [];
  for (const m of raw.meta) {
    if (!isObj(m) || !isStr(m.dzial) || !isStr(m.podtemat)) return null;
    meta.push({ dzial: m.dzial, podtemat: m.podtemat });
  }
  if (meta.length !== questions.length || questions.length === 0) return null;
  return { id: raw.id, title: raw.title, sections, questions, meta };
}

/** Treść testu z kluczem z tabeli (panel nauczyciela) w tym samym kształcie co dla ucznia. */
export function parseTestWithKeys(row: {
  id: string;
  title: string;
  sections: Json;
  questions: Json;
  keys: Json;
  meta: Json;
}): { test: DiagnosticTest; keys: AnswerKey[]; explanations: string[] } | null {
  const test = parseDiagnosticTest({
    id: row.id,
    title: row.title,
    sections: row.sections,
    questions: row.questions,
    meta: row.meta,
  });
  if (!test || !Array.isArray(row.keys) || !Array.isArray(row.meta))
    return null;
  const keys = parseKeys(row.keys);
  const explanations = row.meta.map((m) =>
    isObj(m) && isStr(m.wyjasnienie) ? m.wyjasnienie : "",
  );
  return keys && keys.length === test.questions.length
    ? { test, keys, explanations }
    : null;
}

function parseKeys(v: unknown): AnswerKey[] | null {
  if (!Array.isArray(v)) return null;
  const out: AnswerKey[] = [];
  for (const k of v) {
    if (strArr(k)) out.push(k);
    else if (Array.isArray(k) && k.every(strArr)) out.push(k as string[][]);
    else return null;
  }
  return out;
}

export function parseSectionScores(v: unknown): SectionScore[] {
  if (!Array.isArray(v)) return [];
  return v.flatMap((s) =>
    isObj(s) &&
    isStr(s.id) &&
    isStr(s.title) &&
    typeof s.score === "number" &&
    typeof s.total === "number"
      ? [{ id: s.id, title: s.title, score: s.score, total: s.total }]
      : [],
  );
}

export function parseResults(v: unknown): boolean[] {
  return Array.isArray(v) ? v.map((x) => x === true) : [];
}

/** Odpowiedź `diagnostic_submit` → wynik; `null` przy niezgodnym kształcie. */
export function parseDiagnosticResult(
  raw: Json | null,
): DiagnosticResult | null {
  if (
    !isObj(raw) ||
    !isStr(raw.id) ||
    typeof raw.score !== "number" ||
    typeof raw.total !== "number"
  )
    return null;
  const keys = parseKeys(raw.keys);
  if (!keys || !strArr(raw.explanations)) return null;
  return {
    id: raw.id,
    score: raw.score,
    total: raw.total,
    results: parseResults(raw.results),
    breakdown: parseSectionScores(raw.breakdown),
    keys,
    explanations: raw.explanations,
  };
}

export function percent(score: number, total: number): number {
  return total > 0 ? Math.round((score / total) * 100) : 0;
}

export type Level = "ok" | "mid" | "low";

/** Próg opisu działu: od 80% opanowane, od 50% do utrwalenia, poniżej — do powtórki. */
export function levelOf(pct: number): Level {
  return pct >= 80 ? "ok" : pct >= 50 ? "mid" : "low";
}

export const LEVEL_LABEL: Record<Level, string> = {
  ok: "opanowane",
  mid: "do utrwalenia",
  low: "do powtórki",
};

/** Czy pytanie ma już jakąkolwiek odpowiedź (do licznika i siatki pytań). */
export function isAnswered(a: QuizAnswer | undefined): boolean {
  if (a === null || a === undefined) return false;
  if (typeof a === "string") return a.trim() !== "";
  return a.some((x) => x !== null && x.trim() !== "");
}

/**
 * Podtematy do powtórki: te, w których uczeń pomylił się choć raz, od najsłabszych.
 * Kolejność działów jak w teście, w obrębie działu — więcej błędów wyżej.
 */
export function weakSubtopics(
  test: Pick<DiagnosticTest, "meta" | "sections">,
  results: readonly boolean[],
): { podtemat: string; dzial: string; wrong: number; total: number }[] {
  const map = new Map<
    string,
    { podtemat: string; dzial: string; wrong: number; total: number }
  >();
  test.meta.forEach((m, i) => {
    const e = map.get(m.podtemat) ?? {
      podtemat: m.podtemat,
      dzial: m.dzial,
      wrong: 0,
      total: 0,
    };
    e.total++;
    if (results[i] !== true) e.wrong++;
    map.set(m.podtemat, e);
  });
  const order = new Map(test.sections.map((s, i) => [s.id, i]));
  return [...map.values()]
    .filter((e) => e.wrong > 0)
    .sort(
      (a, b) =>
        (order.get(a.dzial) ?? 99) - (order.get(b.dzial) ?? 99) ||
        b.wrong / b.total - a.wrong / a.total,
    );
}

/** Poprawna odpowiedź w postaci do wyświetlenia (po jednej linii na lukę / parę / opcję). */
export function keyLines(
  q: DiagnosticQuestion,
  key: AnswerKey | undefined,
): string[] {
  if (!key) return [];
  if (q.type === "gaps")
    return (key as string[][]).map(
      (w, i) => `[[${i + 1}]] → ${w.join(" lub ")}`,
    );
  if (q.type === "matching")
    return q.left.map((l, i) => `${l} → ${(key as string[])[i] ?? ""}`);
  if (q.type === "multi") return [...(key as string[])];
  if (q.type === "input") return [(key as string[]).join(" lub ")];
  return [(key as string[])[0] ?? ""];
}

/** Odpowiedź ucznia w postaci do wyświetlenia. Pusta tablica = brak odpowiedzi. */
export function answerLines(
  q: DiagnosticQuestion,
  a: QuizAnswer | Json | undefined,
): string[] {
  const s = (v: unknown) => (isStr(v) && v.trim() !== "" ? v : "— brak —");
  if (a === null || a === undefined) return [];
  if (q.type === "gaps") {
    if (!Array.isArray(a)) return [];
    const n = (q.code.match(/\[\[\d+\]\]/g) ?? []).length;
    return Array.from({ length: n }, (_, i) => `[[${i + 1}]] → ${s(a[i])}`);
  }
  if (q.type === "matching") {
    if (!Array.isArray(a)) return [];
    return q.left.map((l, i) => `${l} → ${s(a[i])}`);
  }
  if (q.type === "multi")
    return Array.isArray(a) ? (a as unknown[]).filter(isStr) : [];
  return isStr(a) && a.trim() !== "" ? [a] : [];
}

/** Klucz grupowania ucznia w panelu: to samo imię (bez wielkości liter i nadmiaru spacji) w tej samej klasie. */
export function studentKey(name: string, className: string): string {
  return `${className}|${name.trim().replace(/\s+/g, " ").toLocaleLowerCase("pl")}`;
}

/**
 * Numer podejścia ucznia (1 = pierwsze). Wiersze w dowolnej kolejności; liczy się czas oddania.
 * Pierwsze podejście to właściwa diagnoza — po nim uczeń zna już odpowiedzi.
 */
export function attemptNumbers<
  T extends {
    id: string;
    student_name: string;
    class_name: string;
    created_at: string;
  },
>(rows: readonly T[]): Map<string, number> {
  const sorted = [...rows].sort((a, b) =>
    a.created_at.localeCompare(b.created_at),
  );
  const seen = new Map<string, number>();
  const out = new Map<string, number>();
  for (const r of sorted) {
    const k = studentKey(r.student_name, r.class_name);
    const n = (seen.get(k) ?? 0) + 1;
    seen.set(k, n);
    out.set(r.id, n);
  }
  return out;
}

/** Średni wynik działów dla grupy podejść (suma punktów / suma pytań), w kolejności działów testu. */
export function sectionAverages(
  sections: readonly DiagnosticSection[],
  breakdowns: readonly SectionScore[][],
): { id: string; title: string; pct: number; n: number }[] {
  return sections.map((s) => {
    let score = 0;
    let total = 0;
    let n = 0;
    for (const b of breakdowns) {
      const e = b.find((x) => x.id === s.id);
      if (!e) continue;
      score += e.score;
      total += e.total;
      n++;
    }
    return { id: s.id, title: s.title, pct: percent(score, total), n };
  });
}

/** Odcisk treści testu — wersja robocza z innej treści nie może się podpiąć pod nowe pytania. */
export function testStamp(test: Pick<DiagnosticTest, "questions">): string {
  let h = 0;
  const s = JSON.stringify(test.questions);
  for (let i = 0; i < s.length; i++)
    h = (Math.imul(h, 31) + s.charCodeAt(i)) | 0;
  return `${test.questions.length}:${(h >>> 0).toString(36)}`;
}

// ----------------------------------------------------------------- wersja robocza ucznia (localStorage)

/** Klucz wersji roboczej podejścia w localStorage przeglądarki ucznia. */
export const DIAGNOSTIC_DRAFT_KEY = `diag:${DIAGNOSTIC_TEST_ID}`;

/** Czy `order` to permutacja 0…n−1 (kolejność pytań wylosowana na start podejścia). */
export function isOrder(order: unknown, n: number): order is number[] {
  if (!Array.isArray(order) || order.length !== n) return false;
  const seen = new Set<number>();
  for (const i of order) {
    if (typeof i !== "number" || !Number.isInteger(i) || i < 0 || i >= n || seen.has(i)) return false;
    seen.add(i);
  }
  return true;
}

/**
 * Wersja robocza, jeśli pasuje do tego testu — inaczej null (zmieniona treść testu, stary zapis
 * bez wylosowanej kolejności albo zepsuty wpis).
 */
export function validDraft(d: unknown, test: DiagnosticTest): DiagnosticDraft | null {
  if (!isObj(d)) return null;
  const n = test.questions.length;
  const ok =
    d.stamp === testStamp(test) &&
    typeof d.name === "string" &&
    typeof d.className === "string" &&
    Array.isArray(d.answers) &&
    d.answers.length === n &&
    isOrder(d.order, n) &&
    isObj(d.rightColumns) &&
    typeof d.startedAt === "number" &&
    typeof d.step === "number" &&
    Number.isInteger(d.step) &&
    d.step >= 0 &&
    d.step < n;
  return ok ? (d as DiagnosticDraft) : null;
}

/** Odczyt JSON-a z localStorage — null przy braku, błędzie albo zablokowanym magazynie. */
export function readStored(key: string): unknown {
  try {
    const raw = window.localStorage.getItem(key);
    return raw ? (JSON.parse(raw) as unknown) : null;
  } catch {
    return null;
  }
}

/** Zapis (albo usunięcie przy null) — tryb prywatny / pełny magazyn nie przerywa testu. */
export function writeStored(key: string, value: unknown) {
  try {
    if (value === null) window.localStorage.removeItem(key);
    else window.localStorage.setItem(key, JSON.stringify(value));
  } catch {
    /* test działa dalej, tylko bez wznawiania */
  }
}
