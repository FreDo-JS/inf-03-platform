// Test diagnostyczny w zakładce Teoria (migracje 048–049).

import type {
  AnswerKey,
  ClassName,
  Json,
  PublicQuestion,
  QuizAnswer,
} from "@/types/db";

/** Identyfikator testu diagnostycznego INF.03 w tabeli diagnostic_tests. */
export const DIAGNOSTIC_TEST_ID = "inf03";

/**
 * Pytanie testu diagnostycznego: zwykłe pytanie platformy, a pytanie zamknięte może mieć
 * fragment kodu (`code`) pokazywany pod treścią jako tekst w <pre>.
 */
export type DiagnosticQuestion = PublicQuestion & { code?: string };

export type DiagnosticSection = { id: string; title: string };

/** Dział i podtemat mapy, z którego pochodzi pytanie. */
export type DiagnosticMeta = { dzial: string; podtemat: string };

/** Co uczeń dostaje z `diagnostic_get` — bez klucza i bez wyjaśnień. */
export type DiagnosticTest = {
  id: string;
  title: string;
  sections: DiagnosticSection[];
  questions: DiagnosticQuestion[];
  meta: DiagnosticMeta[];
};

export type SectionScore = {
  id: string;
  title: string;
  score: number;
  total: number;
};

/** Wynik z `diagnostic_submit`: ocena serwera, klucz i wyjaśnienia do omówienia. */
export type DiagnosticResult = {
  id: string;
  score: number;
  total: number;
  results: boolean[];
  breakdown: SectionScore[];
  keys: AnswerKey[];
  explanations: string[];
};

/** Podejście ucznia w panelu nauczyciela (bez skrótu adresu). */
export type DiagnosticAttemptRow = {
  id: string;
  test_id: string;
  student_name: string;
  class_name: ClassName;
  score: number;
  total: number;
  breakdown: Json;
  results: Json;
  answers: Json | null;
  duration_sec: number;
  created_at: string;
};

/** Treść testu z kluczem — tylko dla nauczyciela (RLS). */
export type DiagnosticTestRow = {
  id: string;
  qualification: string;
  title: string;
  sections: Json;
  questions: Json;
  keys: Json;
  meta: Json;
  updated_at: string;
};

export const DIAGNOSTIC_ATTEMPT_COLUMNS =
  "id, test_id, student_name, class_name, score, total, breakdown, results, answers, duration_sec, created_at" as const;

/** Wersja robocza podejścia w przeglądarce ucznia (localStorage) — przeżywa odświeżenie strony. */
export type DiagnosticDraft = {
  /** odcisk treści testu: po zmianie pytań stara wersja robocza przepada */
  stamp: string;
  name: string;
  className: ClassName;
  /** odpowiedzi pod ORYGINALNYMI indeksami pytań (tak idą do serwera) */
  answers: QuizAnswer[];
  /** kolejność pytań wylosowana na start podejścia: order[krok] = indeks pytania */
  order: number[];
  /** kolejność prawej kolumny w pytaniach z parami, wylosowana na start podejścia */
  rightColumns: Record<number, string[]>;
  /** krok w wylosowanej kolejności — rośnie tylko do przodu (bez cofania) */
  step: number;
  startedAt: number;
};
