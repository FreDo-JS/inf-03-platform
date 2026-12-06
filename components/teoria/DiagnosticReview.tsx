"use client";

import { Check, X } from "lucide-react";
import {
  answerLines,
  keyLines,
  LEVEL_LABEL,
  levelOf,
  percent,
} from "@/lib/diagnostic";
import type { AnswerKey, Json, QuizAnswer } from "@/types/db";
import type {
  DiagnosticQuestion,
  DiagnosticSection,
  SectionScore,
} from "@/types/diagnostic";

const LEVEL_BAR = {
  ok: "bg-accent",
  mid: "bg-warn",
  low: "bg-danger",
} as const;
const LEVEL_TEXT = {
  ok: "text-accent",
  mid: "text-warn",
  low: "text-danger",
} as const;

/** Paski wyniku działów: procent, liczba punktów i opis (opanowane / do utrwalenia / do powtórki). */
export function SectionBars({
  scores,
  unit,
}: {
  scores: readonly SectionScore[];
  unit?: "%";
}) {
  return (
    <ul className="space-y-3">
      {scores.map((s) => {
        const pct = percent(s.score, s.total);
        const level = levelOf(pct);
        return (
          <li key={s.id}>
            <div className="mb-1 flex items-baseline justify-between gap-3 text-sm">
              <span className="min-w-0 truncate">{s.title}</span>
              <span className="shrink-0 font-mono text-xs text-muted">
                {unit === "%" ? "średnio " : `${s.score}/${s.total} · `}
                <span className={LEVEL_TEXT[level]}>
                  {pct}% {LEVEL_LABEL[level]}
                </span>
              </span>
            </div>
            <div className="h-2 overflow-hidden rounded-full bg-white/[0.06]">
              <div
                className={`h-full ${LEVEL_BAR[level]}`}
                style={{ width: `${Math.max(pct, 2)}%` }}
              />
            </div>
          </li>
        );
      })}
    </ul>
  );
}

/** Etykieta działu z procentem — do wierszy w panelu nauczyciela. */
export function SectionCell({
  score,
  total,
  title,
}: {
  score: number;
  total: number;
  title: string;
}) {
  const pct = percent(score, total);
  const level = levelOf(pct);
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-md px-1.5 py-0.5 text-xs ${
        level === "ok"
          ? "bg-accent/15 text-accent"
          : level === "mid"
            ? "bg-warn/15 text-warn"
            : "bg-danger/15 text-danger"
      }`}
      title={`${title}: ${score}/${total} (${pct}%)`}
    >
      <span className="max-w-[11rem] truncate">{title}</span>
      <span className="font-mono">{pct}%</span>
    </span>
  );
}

type ReviewProps = {
  questions: readonly DiagnosticQuestion[];
  sections: readonly DiagnosticSection[];
  meta: readonly { dzial: string }[];
  results: readonly boolean[];
  answers: readonly (QuizAnswer | Json)[];
  keys: readonly AnswerKey[];
  explanations: readonly string[];
  /** pokazuj tylko pytania z błędem */
  onlyWrong: boolean;
};

/**
 * Omówienie pytań po teście: odpowiedź ucznia, poprawna odpowiedź i wyjaśnienie.
 * Kod i odpowiedzi są zawsze renderowane jako tekst, nigdy jako HTML.
 */
export function QuestionReview({
  questions,
  sections,
  meta,
  results,
  answers,
  keys,
  explanations,
  onlyWrong,
}: ReviewProps) {
  const title = new Map(sections.map((s) => [s.id, s.title]));
  const items = questions
    .map((q, i) => ({ q, i, ok: results[i] === true }))
    .filter((x) => !onlyWrong || !x.ok);
  if (items.length === 0) {
    return (
      <p className="card p-5 text-center text-sm text-muted">
        Brak błędnych odpowiedzi — wszystko dobrze.
      </p>
    );
  }
  return (
    <ol className="card divide-y divide-white/[0.06] overflow-hidden">
      {items.map(({ q, i, ok }) => {
        const given = answerLines(
          q,
          answers[i] as QuizAnswer | Json | undefined,
        );
        const correct = keyLines(q, keys[i]);
        return (
          <li key={i} className="flex items-start gap-3 p-4 sm:p-5">
            <span
              className={`mt-0.5 flex h-7 w-7 shrink-0 items-center justify-center rounded-full ${
                ok ? "bg-accent/15 text-accent" : "bg-danger/15 text-danger"
              }`}
              role="img"
              aria-label={ok ? "poprawna" : "błędna"}
            >
              {ok ? (
                <Check size={14} aria-hidden />
              ) : (
                <X size={14} aria-hidden />
              )}
            </span>
            <div className="min-w-0 flex-1">
              <p className="font-mono text-xs text-muted">
                pytanie {i + 1} · {title.get(meta[i]?.dzial ?? "") ?? ""}
              </p>
              <p className="mt-0.5 break-words leading-snug">{q.text}</p>
              {q.code && (
                <pre className="mt-2 overflow-x-auto whitespace-pre-wrap break-words rounded-lg border border-line bg-white/[0.03] p-3 font-mono text-xs leading-6">
                  {q.code}
                </pre>
              )}
              <div className="mt-2 grid gap-2 text-sm sm:grid-cols-2">
                <div className="min-w-0">
                  <p className="text-xs text-muted">Odpowiedź ucznia</p>
                  {given.length === 0 ? (
                    <p className="text-muted">— brak —</p>
                  ) : (
                    <ul className={ok ? "text-accent" : "text-fg"}>
                      {given.map((g, k) => (
                        <li
                          key={k}
                          className="break-words font-mono text-[13px]"
                        >
                          {g}
                        </li>
                      ))}
                    </ul>
                  )}
                </div>
                {!ok && (
                  <div className="min-w-0">
                    <p className="text-xs text-muted">Poprawna odpowiedź</p>
                    <ul className="text-accent">
                      {correct.map((c, k) => (
                        <li
                          key={k}
                          className="break-words font-mono text-[13px]"
                        >
                          {c}
                        </li>
                      ))}
                    </ul>
                  </div>
                )}
              </div>
              {explanations[i] && (
                <p className="mt-2 rounded-lg bg-white/[0.03] px-3 py-2 text-sm leading-relaxed text-muted">
                  {explanations[i]}
                </p>
              )}
            </div>
          </li>
        );
      })}
    </ol>
  );
}
