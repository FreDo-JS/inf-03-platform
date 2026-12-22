// Typy bazy danych (odpowiadają supabase/schema.sql).

import type { DiagnosticAttemptRow, DiagnosticTestRow } from "@/types/diagnostic";

export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[];

/** Kwalifikacje obsługiwane przez aplikację. Klasa decyduje, którą uczeń widzi. */
export const QUALIFICATIONS = ["inf03", "inf04"] as const;
export type Qualification = (typeof QUALIFICATIONS)[number];

export const QUALIFICATION_LABEL: Record<Qualification, string> = {
  inf03: "INF.03",
  inf04: "INF.04",
};

export const QUALIFICATION_FULL: Record<Qualification, string> = {
  inf03: "Tworzenie i administrowanie stronami i aplikacjami internetowymi oraz bazami danych",
  inf04: "Projektowanie, programowanie i testowanie aplikacji",
};

export const CLASS_NAMES = ["1a", "2a", "4e", "4d", "3a", "4a", "4g"] as const;
export type ClassName = (typeof CLASS_NAMES)[number];

/**
 * Do której kwalifikacji należy klasa. Odpowiednik tabeli classes w bazie —
 * tutaj jest po to, żeby interfejs nie musiał czekać na zapytanie.
 */
export const CLASS_QUALIFICATION: Record<ClassName, Qualification> = {
  "1a": "inf03",
  "2a": "inf03",
  "4e": "inf03",
  "4d": "inf03",
  "3a": "inf04",
  "4a": "inf04",
  "4g": "inf04",
};

export function classesOf(q: Qualification): ClassName[] {
  return CLASS_NAMES.filter((c) => CLASS_QUALIFICATION[c] === q);
}

export type ClassRow = {
  name: ClassName;
  qualification: Qualification;
  position: number;
};

export type QuestionType = "closed" | "select" | "input" | "matching" | "gaps" | "multi";

/** Pytanie w postaci publicznej (bez poprawnej odpowiedzi). */
/**
 * Obrazek do pytania (migracja 032): data URI obrazu rastrowego, tylko przy `closed`
 * i `input`; `alt` to opis dla czytników ekranu.
 */
export type QuestionImage = { image?: string; alt?: string };
export type ChoiceQuestion = { type: "closed" | "select"; text: string; options: string[] } & QuestionImage;
export type InputQuestion = { type: "input"; text: string } & QuestionImage;
/**
 * Wielokrotny wybór: poprawna może być więcej niż jedna opcja. Kształt taki
 * sam jak przy jednokrotnym wyborze — różni się klucz (podzbiór opcji)
 * i ocena: punkt wyłącznie za komplet, bez punktów cząstkowych.
 */
export type MultiQuestion = { type: "multi"; text: string; options: string[] };
/** Dopasowywanie par. Kolumna "right" jest zapisana w losowej kolejności — nie zdradza par. */
export type MatchingQuestion = { type: "matching"; text: string; left: string[]; right: string[] };
/**
 * Uzupełnianie luk w kodzie. `code` to zwykły tekst z markerami [[1]], [[2]]…
 * numerowanymi od 1 bez przerw — nigdy go nie wykonujemy, tylko renderujemy
 * w <pre>. Liczbę luk wylicza `gapsInCode` (lustro funkcji gaps_count z bazy).
 */
export type GapsQuestion = { type: "gaps"; text: string; code: string };
export type PublicQuestion = ChoiceQuestion | InputQuestion | MatchingQuestion | GapsQuestion | MultiQuestion;

/**
 * Odpowiedź ucznia na jedno pytanie: napis (closed/select/input) albo tablica —
 * dla matching wartości z prawej kolumny w kolejności lewej, dla gaps treść
 * kolejnych luk.
 */
export type QuizAnswer = string | null | (string | null)[];

/**
 * Klucz odpowiedzi do jednego pytania:
 *   closed/select/input — lista akceptowanych odpowiedzi,
 *   matching            — wartości prawej kolumny w kolejności lewej,
 *   gaps                — po jednej liście wariantów na każdą lukę.
 */
export type AnswerKey = string[] | string[][];
export type AnswerKeys = AnswerKey[];

export type ProgressRow = {
  class_name: ClassName;
  subtopic_id: string;
  updated_at: string;
  /** kto oznaczył podtemat — wpisuje trigger z auth.uid(), nie klient */
  marked_by: string | null;
};

/** Wpis dziennika oznaczeń (tabela progress_log, migracja 014). */
export type ProgressLogRow = {
  id: number;
  class_name: string;
  subtopic_id: string;
  action: "zaznaczono" | "odznaczono";
  actor: string | null;
  at: string;
};

/** Nauczyciel widoczny przy podtemacie. Widok teachers: bez e-maila. */
export type TeacherRow = {
  id: string;
  display_name: string;
};

export type CategoryRow = {
  id: string;
  position: number;
  title: string;
  description: string;
  qualification: Qualification;
};

/** Przedmiot z programu nauczania (migracja 022). */
export type SubjectRow = {
  id: string;
  title: string;
  position: number;
  qualification: Qualification;
};

/**
 * Nauczyciel w planie przedmiotów. Celowo bez powiązania z kontem (`admins`) —
 * plan układa się dla całego grona, także dla osób bez konta w aplikacji.
 */
export type PlanTeacherRow = {
  id: string;
  name: string;
  position: number;
  created_at: string;
};

/**
 * Dział mapy należy do przedmiotu (migracja 030). Relacja wiele-do-wielu,
 * bo ten sam dział bywa realizowany na kilku przedmiotach — wcześniejsze
 * pojedyncze `categories.subject_id` wymuszało kopiowanie działów w mapie.
 */
export type CategorySubjectRow = {
  category_id: string;
  subject_id: string;
};

/** Krzyżyk w tabeli: ten nauczyciel prowadzi ten przedmiot. */
export type TeacherSubjectRow = {
  teacher_id: string;
  subject_id: string;
};

export type SubtopicRow = {
  id: string;
  category_id: string;
  position: number;
  title: string;
  theory_url: string | null;
  tasks_url: string | null;
};

export type SubtopicLinkRow = {
  id: string;
  subtopic_id: string;
  label: string;
  url: string;
  sort_order: number;
  created_at: string;
};

export type TestRow = {
  id: string;
  title: string;
  time_limit: number; // sekundy
  questions: Json;
  question_count: number; // kolumna generowana
  qualification: Qualification;
  created_at: string;
  created_by: string | null;
  /** po ilu opuszczeniach okna test staje (064); 0 = tylko ostrzeżenia, brak pola = migracja niewgrana */
  leave_limit?: number;
};

/** Powód zakończenia podejścia. */
export type EndedReason = "completed" | "time_up" | "tab_switch";

export type AttemptRow = {
  id: string;
  test_id: string | null;
  test_title: string;
  student_name: string;
  score: number;
  total: number;
  duration_sec: number;
  created_at: string;
  ended_reason: EndedReason;
  /** ile razy uczeń opuścił kartę w trakcie podejścia (sygnał, nie dowód) */
  tab_switch_count: number;
  /**
   * Odpowiedzi ucznia, indeks = indeks pytania (migracja 018). null w całej
   * kolumnie oznacza podejście sprzed tej migracji — panel to rozróżnia.
   */
  answers: Json | null;
  /** Wynik per pytanie policzony przez serwer, indeks = indeks pytania. */
  results: Json | null;
};

export type TestKeysRow = {
  test_id: string;
  answers: Json;
  pin: string; // 6 cyfr, widoczny tylko dla adminów
};

export type SubmitResult = {
  score: number;
  total: number;
  results: boolean[];
  durationSec: number;
  endedReason: EndedReason;
  tabSwitchCount: number;
};

/** Wynik open_test po poprawnym PIN-ie. */
export type OpenedTest = {
  sessionId: string;
  title: string;
  timeLimitSec: number;
  questions: PublicQuestion[];
  /** limit opuszczeń okna (064); null = baza bez tej migracji, czyli też bez zapisu w trakcie */
  leaveLimit: number | null;
};

/** Stan podejścia prowadzony przez serwer (quiz_time, a od 064 test_draft). */
export type TestProgress = {
  serverNow: number;
  endsAt: number | null;
  submitted: boolean;
  tabSwitches: number;
  leavesUsed: number;
  leaveLimit: number | null;
  /** limit opuszczeń przekroczony — test czeka na decyzję nauczyciela */
  locked: boolean;
};

/** Powrót do rozpoczętego testu po odświeżeniu strony (test_resume, 064). */
export type ResumedTest = {
  test: OpenedTest;
  testId: string;
  studentName: string;
  answers: QuizAnswer[] | null;
  progress: TestProgress;
};

/** Test rozpoczęty i nieoddany w panelu nauczyciela (test_sessions_open, 064). */
export type OpenTestSession = {
  id: string;
  studentName: string;
  testTitle: string;
  startedAt: string;
  endsAt: string;
  savedAt: string | null;
  answered: number;
  total: number;
  tabSwitches: number;
  resumes: number;
  locked: boolean;
};

export type OpenTestFailure = "bad_pin" | "rate_limited" | "not_found";

// Wiersze modułu Praktyka w postaci „bazodanowej” (jsonb jako Json)
type PracticalTaskRowDb = {
  id: string;
  title: string;
  summary: string;
  content_md: string;
  files: Json;
  reference_files: Json;
  auto_tests: Json;
  manual_criteria: Json;
  default_minutes: number;
  allow_new_files: boolean;
  student_can_run_tests: boolean;
  practice: boolean;
  runtime: string;
  is_ready: boolean;
  schema_info: string;
  db_sql: string;
  db_sql_sqlite: string;
  assets: Json;
  created_by: string | null;
  created_at: string;
  updated_at: string;
};

type PracticalSessionRowDb = {
  id: string;
  task_id: string;
  class_name: string;
  pin: string;
  status: string;
  minutes: number;
  allow_paste: boolean;
  pass_threshold: number;
  started_at: string | null;
  ends_at: string | null;
  created_by: string | null;
  created_at: string;
  // ocenianie koleżeńskie (046) — bez tej migracji kolumny nie ma
  peer_review: boolean;
  // limit opuszczeń okna (064) — jak wyżej
  leave_limit: number;
};

type PracticalPeerReviewRowDb = {
  id: string;
  session_id: string;
  reviewer_attempt_id: string;
  target_attempt_id: string;
  code: string;
  checks: Json;
  comment: string;
  assigned_at: string;
  submitted_at: string | null;
};

type PracticalAttemptRowDb = {
  id: string;
  session_id: string;
  student_name: string;
  attempt_token_hash: string;
  result_token: string;
  files: Json;
  last_saved_at: string | null;
  status: string;
  submitted_at: string | null;
  ended_reason: string | null;
  tab_switch_count: number;
  large_paste_count: number;
  auto_results: Json;
  auto_checked_at: string | null;
  overrides: Json;
  manual_scores: Json;
  teacher_comment: string;
  final_percent: number | null;
  published_at: string | null;
  created_at: string;
  // 064: od której liczby opuszczeń liczymy limit i do kiedy wolno wrócić tym samym imieniem
  leave_base: number;
  rejoin_until: string | null;
};

type Table<Row, Insert, Update = Partial<Insert>> = {
  Row: Row;
  Insert: Insert;
  Update: Update;
  Relationships: [];
};

export type Database = {
  public: {
    Tables: {
      progress: Table<ProgressRow, { class_name: ClassName; subtopic_id: string; updated_at?: string }>;
      classes: Table<ClassRow, ClassRow>;
      // dziennik zapisuje trigger — z API wolno go tylko czytać i kasować
      progress_log: Table<ProgressLogRow, never, never>;
      // subject_id dochodzi z migracją 022 i jest potrzebne tylko w sekcji
      // „Nauczyciele" — CategoryRow zostaje bez niego, żeby zapytania reszty
      // aplikacji (i fallbacki w compat.ts) nie musiały go wybierać.
      categories: Table<CategoryRow & { subject_id: string | null }, CategoryRow>;
      subtopics: Table<SubtopicRow, SubtopicRow>;
      // teoria podtematu (033) — odczyt publiczny, zapis nauczyciela
      subtopic_notes: Table<
        { subtopic_id: string; content_md: string; updated_at: string; updated_by: string | null },
        { subtopic_id: string; content_md: string; updated_by?: string | null }
      >;
      subtopic_links: Table<
        SubtopicLinkRow,
        { id?: string; subtopic_id: string; label: string; url: string; sort_order?: number; created_at?: string },
        { label?: string; url?: string; sort_order?: number }
      >;
      tests: Table<
        TestRow,
        {
          id?: string;
          title: string;
          time_limit: number;
          questions: Json;
          qualification?: Qualification;
          created_at?: string;
          created_by?: string | null;
        },
        { title?: string; time_limit?: number; questions?: Json; qualification?: Qualification; leave_limit?: number }
      >;
      attempts: Table<
        AttemptRow,
        {
          id?: string;
          test_id?: string | null;
          test_title: string;
          student_name: string;
          score: number;
          total: number;
          duration_sec: number;
          created_at?: string;
        }
      >;
      test_keys: Table<TestKeysRow, { test_id: string; answers: Json; pin?: string }>;
      // plan przedmiotów (migracja 022) — tylko dla zalogowanego nauczyciela
      subjects: Table<SubjectRow, SubjectRow>;
      plan_teachers: Table<PlanTeacherRow, { id?: string; name: string; position?: number }, { name?: string; position?: number }>;
      teacher_subjects: Table<TeacherSubjectRow, TeacherSubjectRow, never>;
      category_subjects: Table<CategorySubjectRow, CategorySubjectRow, never>;
      // moduł Praktyka — uczeń nie ma do tych tabel dostępu (RLS), admin tak
      practical_tasks: Table<PracticalTaskRowDb, Partial<PracticalTaskRowDb> & { title: string }>;
      practical_sessions: Table<PracticalSessionRowDb, Partial<PracticalSessionRowDb>>;
      practical_attempts: Table<PracticalAttemptRowDb, Partial<PracticalAttemptRowDb>>;
      practical_events: Table<
        { id: number; attempt_id: string; type: string; details: Json; created_at: string },
        { attempt_id: string; type: string; details?: Json }
      >;
      // przydziały i oceny koleżeńskie (046) — wiersze tworzą funkcje ucznia, nauczyciel czyta i kasuje
      practical_peer_reviews: Table<PracticalPeerReviewRowDb, never, never>;
      // test diagnostyczny w zakładce Teoria (048) — tylko nauczyciel; uczeń wyłącznie przez funkcje
      diagnostic_tests: Table<DiagnosticTestRow, never, never>;
      diagnostic_attempts: Table<DiagnosticAttemptRow & { ip_hash: string }, never, never>;
    };
    Views: {
      teachers: { Row: TeacherRow; Relationships: [] };
    };
    Functions: {
      create_test: {
        Args: {
          p_title: string;
          p_time_limit: number;
          p_questions: Json;
          p_keys: Json;
          p_pin?: string | null;
          p_qualification?: Qualification;
        };
        Returns: Json;
      };
      open_test: {
        Args: { p_test_id: string; p_pin: string; p_device?: string };
        Returns: Json;
      };
      begin_session: {
        Args: { p_session_id: string; p_student_name: string };
        Returns: Json;
      };
      submit_attempt: {
        Args: { p_session_id: string; p_answers: Json; p_ended_reason?: EndedReason; p_tab_switches?: number };
        Returns: Json;
      };
      set_test_pin: {
        Args: { p_test_id: string; p_pin?: string | null };
        Returns: string;
      };
      practical_join: { Args: { p_pin: string; p_name: string; p_device?: string }; Returns: Json };
      practical_state: { Args: { p_token: string }; Returns: Json };
      practical_save: { Args: { p_token: string; p_files: Json }; Returns: Json };
      practical_event: { Args: { p_token: string; p_type: string; p_details?: Json }; Returns: Json };
      practical_submit: { Args: { p_token: string; p_files: Json | null; p_reason?: string }; Returns: Json };
      practical_result: { Args: { p_result_token: string }; Returns: Json };
      practical_practice_list: { Args: Record<string, never>; Returns: Json };
      practical_practice_task: { Args: { p_task_id: string }; Returns: Json };
      practical_create_session: {
        Args: { p_task_id: string; p_class: string; p_minutes: number; p_allow_paste?: boolean; p_pass_threshold?: number };
        Returns: Json;
      };
      practical_start_session: { Args: { p_session_id: string }; Returns: Json };
      practical_finish_session: { Args: { p_session_id: string }; Returns: Json };
      practical_recalc: { Args: { p_attempt_id: string }; Returns: number };
      set_my_display_name: { Args: { p_name: string }; Returns: string };
      quiz_time: { Args: { p_session_id: string }; Returns: Json };
      practical_time: { Args: { p_token: string }; Returns: Json };
      // sprawdzian bez utraty pracy (064)
      practical_late_files: { Args: { p_token: string; p_files: Json }; Returns: Json };
      practical_reopen_attempt: { Args: { p_attempt_id: string }; Returns: Json };
      test_draft: { Args: { p_session_id: string; p_answers?: Json; p_tab_switches?: number }; Returns: Json };
      test_resume: { Args: { p_session_id: string }; Returns: Json };
      test_sessions_open: { Args: Record<string, never>; Returns: Json };
      test_session_allow: { Args: { p_session_id: string }; Returns: Json };
      test_session_grade: { Args: { p_session_id: string }; Returns: Json };
      // ocenianie koleżeńskie (046)
      practical_peer_state: { Args: { p_token: string }; Returns: Json };
      practical_peer_submit: { Args: { p_token: string; p_checks: Json; p_comment?: string }; Returns: Json };
      // test diagnostyczny (048)
      diagnostic_get: { Args: { p_test: string }; Returns: Json };
      diagnostic_submit: {
        Args: { p_test: string; p_name: string; p_class: string; p_answers: Json; p_duration_sec?: number };
        Returns: Json;
      };
      is_admin: { Args: Record<string, never>; Returns: boolean };
    };
    Enums: { [_ in never]: never };
    CompositeTypes: { [_ in never]: never };
  };
};
