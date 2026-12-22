// Typy modułu „Praktyka” (symulator części praktycznej INF.03 i INF.04).
// Obsługiwane środowiska: html, react, sql, php.

export type ProjectFile = { name: string; content: string };

export type SessionStatus = "lobby" | "active" | "finished";
export type AttemptStatus = "in_progress" | "submitted" | "auto_checked" | "reviewed" | "published";
export type PracticalEndedReason = "completed" | "time_up" | "tab_switch" | "teacher_ended";

/**
 * Jak uruchamiamy pracę ucznia (migracje 037, 053 i 055).
 *
 * html  — strona statyczna; testy strukturalne biegną z WYŁĄCZONYM skryptem ucznia
 * react — aplikacja montowana skryptem; bez JS-u strona jest pusta, więc testy
 *         strukturalne muszą działać po zamontowaniu. Świadome ustępstwo:
 *         integralność spada do poziomu testów interaction.
 * sql   — zapytania SQL w przeglądarce (Web Worker + SQLite WASM z dialektem MySQL),
 *         z warstwą adaptera gotową na ewentualny kontener MariaDB na VPS.
 * php   — skrypty PHP 8.3 w przeglądarce (Web Worker + PHP-WASM + nakładka mysqli
 *         nad SQLite3 + formularze GET/POST), z adapterem gotowym pod kontener Docker.
 */
export const PRACTICAL_RUNTIMES = ["html", "react", "sql", "php"] as const;
export type PracticalRuntime = (typeof PRACTICAL_RUNTIMES)[number];

export const AUTO_TEST_TYPES = [
  "file_not_empty",
  "selector_count",
  "selector_text",
  "selector_attribute",
  "css_computed",
  "html_lang_doctype",
  "interaction",
  "images_alt",
  "form_labels",
  "heading_structure",
  "css_media",
  "links_valid",
  "no_js_errors",
  "file_content",
  "source_matches",
  "sql_query_result",
  "sql_db_state",
  "php_request",
] as const;
export type AutoTestType = (typeof AUTO_TEST_TYPES)[number];

export type TextMatchMode = "equals" | "contains" | "regex";

type TestBase = { id: string; name: string; description?: string; points: number };

export type FileNotEmptyTest = TestBase & { type: "file_not_empty"; file: string };
/** `viewport` (px) — sprawdzenie przy podanej szerokości okna, żeby testować RWD i media queries. */
export type SelectorCountTest = TestBase & {
  type: "selector_count";
  page: string;
  selector: string;
  min?: number;
  max?: number;
  viewport?: number;
};
export type SelectorTextTest = TestBase & {
  type: "selector_text";
  page: string;
  selector: string;
  mode: TextMatchMode;
  value: string;
  ignoreCase?: boolean;
};
export type SelectorAttributeTest = TestBase & {
  type: "selector_attribute";
  page: string;
  selector: string;
  attribute: string;
  mode: TextMatchMode;
  value: string;
  ignoreCase?: boolean;
};
export type CssComputedTest = TestBase & {
  type: "css_computed";
  page: string;
  selector: string;
  property: string;
  expected: string;
  viewport?: number;
};
export type HtmlLangDoctypeTest = TestBase & { type: "html_lang_doctype"; page: string; lang?: string };

export type InteractionStep =
  | { action: "fill"; selector: string; value: string }
  | { action: "select"; selector: string; value: string }
  | { action: "click"; selector: string }
  | { action: "wait"; ms: number };

export type InteractionExpect = {
  selector: string;
  mode: TextMatchMode | "exists" | "attribute";
  value?: string;
  attribute?: string;
  ignoreCase?: boolean;
};

export type InteractionTest = TestBase & {
  type: "interaction";
  page: string;
  steps: InteractionStep[];
  expect: InteractionExpect;
};

/** Każdy <img> ma niepusty alt (min. `min` obrazków na stronie). */
export type ImagesAltTest = TestBase & { type: "images_alt"; page: string; min?: number };
/** Każde pole formularza ma etykietę (label for/wrapper albo aria-label). */
export type FormLabelsTest = TestBase & { type: "form_labels"; page: string; min?: number };
/** Dokładnie jeden <h1> i brak przeskoków poziomów nagłówków (h2 → h4). */
export type HeadingStructureTest = TestBase & { type: "heading_structure"; page: string };
/** Arkusze stylów zawierają co najmniej `min` reguł @media z warunkiem szerokości. */
export type CssMediaTest = TestBase & { type: "css_media"; page: string; min?: number };
/** Wszystkie linki do plików projektu wskazują istniejące pliki (min. `min` takich linków). */
export type LinksValidTest = TestBase & { type: "links_valid"; page: string; min?: number };
/** Strona wczytuje się bez błędów JavaScript (uczniowski kod działa). */
export type NoJsErrorsTest = TestBase & { type: "no_js_errors"; page: string };
/** Sprawdzenie źródła pliku: zawiera / nie zawiera tekst lub wzorzec. */
export type FileContentTest = TestBase & {
  type: "file_content";
  file: string;
  mode: TextMatchMode;
  value: string;
  ignoreCase?: boolean;
  /** true = test zalicza się, gdy wzorca NIE ma w pliku (np. brak `innerHTML`). */
  negate?: boolean;
};

/**
 * Sprawdzenie kodu źródłowego. Jedyny sposób, żeby zweryfikować technikę
 * („czy jest komponent”, „czy użyto useState”, „czy nie grzebano w DOM ręcznie”) —
 * tego nie widać w wyrenderowanym HTML-u. Dowodzi, że tekst jest w pliku,
 * nie że jest użyty poprawnie; ocenę techniki zostaw kryterium ręcznemu.
 */
export type SourceMatchesTest = TestBase & {
  type: "source_matches";
  file: string;
  mode: "contains" | "not_contains" | "regex";
  value: string;
  ignoreCase?: boolean;
};

/**
 * Uruchamia plik SQL ucznia na świeżej bazie startowej i porównuje wynik
 * wskazanego zapytania z wynikiem zapytania wzorcowego (`expectedSql`).
 */
export type SqlQueryResultTest = TestBase & {
  type: "sql_query_result";
  file: string;
  schemaFile: string;
  /** Numer zapytania w pliku ucznia (od 1); brak = ostatnie zapytanie zwracające tabelę. */
  statementIndex?: number;
  expectedSql: string;
  ordered?: boolean;
  checkColumns?: boolean;
};

/**
 * Wykonuje plik SQL ucznia (np. INSERT / UPDATE / DELETE) na świeżej bazie,
 * a potem sprawdza stan bazy zapytaniem `checkSql` (porównuje komórkę [0][0]).
 */
export type SqlDbStateTest = TestBase & {
  type: "sql_db_state";
  file: string;
  schemaFile: string;
  checkSql: string;
  expected: string;
};

/**
 * Symuluje żądanie HTTP (GET lub POST) do pliku PHP ucznia na świeżej kopii bazy
 * startowej. Pozwala sprawdzić odpowiedź HTML/tekst oraz stan bazy po wykonaniu
 * skryptu (np. czy formularz POST dopisał nowy wiersz przez mysqli_query).
 */
export type PhpRequestTest = TestBase & {
  type: "php_request";
  page: string;
  method?: "GET" | "POST";
  query?: string;
  postData?: Record<string, string>;
  schemaFile?: string;
  bodyMode?: "contains" | "not_contains" | "regex";
  bodyValue?: string;
  ignoreCase?: boolean;
  checkSql?: string;
  expectedSqlValue?: string;
  followRedirects?: boolean;
};

export type AutoTest =
  | FileNotEmptyTest
  | SelectorCountTest
  | SelectorTextTest
  | SelectorAttributeTest
  | CssComputedTest
  | HtmlLangDoctypeTest
  | InteractionTest
  | ImagesAltTest
  | FormLabelsTest
  | HeadingStructureTest
  | CssMediaTest
  | LinksValidTest
  | NoJsErrorsTest
  | FileContentTest
  | SourceMatchesTest
  | SqlQueryResultTest
  | SqlDbStateTest
  | PhpRequestTest;

/** Typy, dla których kod ucznia musi działać (reszta jest sprawdzana z wyłączonym JS). */
export const SCRIPT_TEST_TYPES: readonly AutoTestType[] = ["interaction", "no_js_errors"];

export type ManualCriterion = { id: string; name: string; description?: string; points: number };

/** Wynik jednego testu automatycznego. */
export type AutoResult = { id: string; passed: boolean; points: number; message: string };
/** Korekta nauczyciela — oryginalny wynik automatu zostaje nienaruszony. */
export type TestOverride = { id: string; passed: boolean; points: number; reason: string };
/** Ocena jednego kryterium; `comment` widzi uczeń po publikacji wyniku (maks. 300 znaków). */
export type ManualScore = { id: string; points: number; comment?: string };

export type PracticalTaskRow = {
  id: string;
  title: string;
  summary: string;
  content_md: string;
  files: ProjectFile[];
  reference_files: ProjectFile[];
  auto_tests: AutoTest[];
  manual_criteria: ManualCriterion[];
  default_minutes: number;
  allow_new_files: boolean;
  student_can_run_tests: boolean;
  /** zadanie dostępne w trybie ćwiczeniowym (bez PIN-u); uczniowie widzą wtedy jego testy */
  practice: boolean;
  runtime: PracticalRuntime;
  is_ready: boolean;
  created_at: string;
};

/** Pozycja na liście ćwiczeń dla ucznia. */
export type PracticeListItem = { id: string; title: string; summary: string; minutes: number; tests: number; points: number };

/** Zadanie ćwiczeniowe: wszystko, co przeglądarka ucznia potrzebuje do pracy i uruchamiania testów. */
export type PracticeTask = {
  id: string;
  title: string;
  summary: string;
  contentMd: string;
  files: ProjectFile[];
  allowNewFiles: boolean;
  runtime: PracticalRuntime;
  tests: AutoTest[];
  criteria: { name: string; description?: string; points: number }[];
};

/** Obraz zadania widziany przez ucznia — bez wzorca i bez parametrów testów. */
export type PracticalTaskPublic = {
  id: string;
  title: string;
  summary: string;
  content_md: string;
  files: ProjectFile[];
  allow_new_files: boolean;
  student_can_run_tests: boolean;
  runtime: PracticalRuntime;
  test_names: { id: string; name: string }[];
};

export type PracticalSessionRow = {
  id: string;
  task_id: string;
  class_name: string;
  pin: string;
  status: SessionStatus;
  minutes: number;
  allow_paste: boolean;
  pass_threshold: number;
  started_at: string | null;
  ends_at: string | null;
  created_at: string;
  /** ocenianie koleżeńskie po oddaniu (046); brak pola = migracja niewgrana */
  peer_review?: boolean;
  /** po ilu opuszczeniach okna praca się kończy (064); 0 = tylko ostrzeżenia, brak pola = migracja niewgrana */
  leave_limit?: number;
};

export type PracticalAttemptRow = {
  id: string;
  session_id: string;
  student_name: string;
  result_token: string;
  files: ProjectFile[];
  last_saved_at: string | null;
  status: AttemptStatus;
  submitted_at: string | null;
  ended_reason: PracticalEndedReason | null;
  tab_switch_count: number;
  large_paste_count: number;
  auto_results: AutoResult[];
  auto_checked_at: string | null;
  overrides: TestOverride[];
  manual_scores: ManualScore[];
  teacher_comment: string;
  final_percent: number | null;
  published_at: string | null;
  created_at: string;
};

/** Stan podejścia zwracany uczniowi przez practical_join / practical_state. */
export type AttemptState = {
  attemptId: string;
  studentName: string;
  status: AttemptStatus;
  files: ProjectFile[];
  resultToken: string;
  tabSwitchCount: number;
  /** opuszczenia okna liczone do limitu — po przywróceniu pracy przez nauczyciela od zera (064) */
  leavesUsed: number;
  lastSavedAt: string | null;
  endedReason: PracticalEndedReason | null;
  session: {
    id: string;
    /** 0 = bez limitu; baza bez migracji 064 ma stały limit 2 */
    leaveLimit: number;
    status: SessionStatus;
    allowPaste: boolean;
    minutes: number;
    startedAt: string | null;
    endsAt: string | null;
    serverNow: string;
  };
  task: PracticalTaskPublic;
};

/** Lekki stan z practical_time: czas serwera i to, czy nauczyciel zakończył sesję. */
export type PracticalTime = {
  serverNow: number;
  endsAt: number | null;
  sessionStatus: SessionStatus;
  attemptStatus: AttemptStatus;
  endedReason: PracticalEndedReason | null;
  leavesUsed: number;
  leaveLimit: number;
};

export type JoinFailure = "bad_pin" | "rate_limited" | "name_taken" | "session_ended";

/** Pozycja listy w ocenianiu koleżeńskim (migracja 046): kryterium ręczne albo test (sama nazwa). */
export type PeerCheckItem = { id: string; kind: "criterion" | "test"; name: string; description: string };

/** Odpowiedź sprawdzającego przy jednej pozycji. */
export type PeerCheck = { id: string; kind: "criterion" | "test"; met: boolean };

/** Stan oceniania koleżeńskiego zwracany przez practical_peer_state. */
export type PeerState =
  | { status: "disabled" | "not_submitted" | "nothing" }
  | { status: "waiting"; stillWriting: number }
  | { status: "done"; code: string }
  | {
      status: "assigned";
      code: string;
      taskTitle: string;
      contentMd: string;
      runtime: PracticalRuntime;
      files: ProjectFile[];
      checklist: PeerCheckItem[];
    };

/** Wiersz tabeli practical_peer_reviews widziany przez nauczyciela. */
export type PeerReviewRow = {
  id: string;
  session_id: string;
  reviewer_attempt_id: string;
  target_attempt_id: string;
  code: string;
  checks: PeerCheck[];
  comment: string;
  assigned_at: string;
  submitted_at: string | null;
};

/** Wynik widziany przez ucznia pod linkiem z tokenem. */
export type PublishedResult = {
  published: true;
  studentName: string;
  taskTitle: string;
  submittedAt: string | null;
  endedReason: PracticalEndedReason | null;
  finalPercent: number;
  passThreshold: number;
  passed: boolean;
  teacherComment: string;
  files: ProjectFile[];
  tests: { id: string; name: string; passed: boolean; points: number; maxPoints: number; message: string }[];
  criteria: { id: string; name: string; description?: string; maxPoints: number; points: number; comment: string }[];
};

export type PendingResult = {
  published: false;
  studentName: string;
  taskTitle: string;
  submittedAt: string | null;
};

export type ResultPayload = PublishedResult | PendingResult;
