// Walidacja modułu Praktyka po stronie przeglądarki.
// To tylko szybki feedback — właściwą walidację robią funkcje w bazie
// (supabase/006_practical.sql), bo przeglądarce nie ufamy.

import { isImageFile, isValidImageContent } from "@/lib/practical/assets";
import type { Result } from "@/lib/validation";
import { AUTO_TEST_TYPES, type AutoTest, type AutoTestType, type ManualCriterion, type ProjectFile } from "@/types/practical";

export const PRACTICAL_LIMITS = {
  studentName: { min: 2, max: 40 },
  title: { min: 1, max: 120 },
  summary: { max: 300 },
  contentMd: { max: 20000 },
  fileContent: { max: 200000 },
  filesTotal: { max: 1000000 },
  files: { max: 15 },
  minutes: { min: 5, max: 300 },
  threshold: { min: 1, max: 100 },
  testName: { min: 1, max: 200 },
  points: { min: 0, max: 100 },
  viewport: { min: 280, max: 2000 },
  criteria: { max: 30 },
  tests: { max: 80 }, // 80 od migracji 058 (arkusz rozpisany po jednym wymaganiu na punkt)
  pasteLog: 200, // od tylu znaków wklejenie trafia do dziennika
} as const;

// jsx doszło z migracją 037 (React), sql z 053 (SQL), php z 055 (PHP),
// obrazy z 058 — wzorzec jak w SQL-u
const FILE_NAME_RE = /^[A-Za-z0-9_-]{1,40}\.(html|css|js|jsx|php|sql|txt|png|jpg|jpeg|gif|webp)$/;
// te same znaki co practical_clean_name() w SQL
const NAME_RE = /^[\p{L}][\p{L} '-]*$/u;

export function isProjectFileName(name: unknown): name is string {
  return typeof name === "string" && FILE_NAME_RE.test(name);
}

export function validatePracticalName(raw: unknown): Result<string> {
  const name = typeof raw === "string" ? raw.replace(/\s+/g, " ").trim() : "";
  if (name.length < PRACTICAL_LIMITS.studentName.min) return { ok: false, error: "Podaj imię (min. 2 znaki)." };
  if ([...name].length > PRACTICAL_LIMITS.studentName.max) return { ok: false, error: "Imię jest za długie." };
  if (!NAME_RE.test(name)) return { ok: false, error: "Imię może zawierać tylko litery, spację, myślnik i apostrof." };
  return { ok: true, value: name };
}

export function validateFiles(files: readonly ProjectFile[]): Result<ProjectFile[]> {
  if (files.length > PRACTICAL_LIMITS.files.max) return { ok: false, error: `Maksymalnie ${PRACTICAL_LIMITS.files.max} plików.` };
  const names = new Set<string>();
  let total = 0;
  for (const f of files) {
    if (!isProjectFileName(f.name)) return { ok: false, error: `Nieprawidłowa nazwa pliku: ${f.name}` };
    if (names.has(f.name)) return { ok: false, error: `Powtórzona nazwa pliku: ${f.name}` };
    names.add(f.name);
    const size = new Blob([f.content]).size;
    if (size > PRACTICAL_LIMITS.fileContent.max) return { ok: false, error: `Plik ${f.name} przekracza 200 KB.` };
    if (isImageFile(f) && !isValidImageContent(f.content)) {
      return { ok: false, error: `Plik ${f.name} nie zawiera poprawnego obrazu.` };
    }
    total += size;
  }
  if (total > PRACTICAL_LIMITS.filesTotal.max) return { ok: false, error: "Projekt przekracza 1 MB." };
  return { ok: true, value: [...files] };
}

export function isAutoTestType(v: unknown): v is AutoTestType {
  return typeof v === "string" && (AUTO_TEST_TYPES as readonly string[]).includes(v);
}

/** Sprawdza pojedynczy test z kreatora; zwraca listę błędów po polsku. */
export function validateAutoTest(test: AutoTest, fileNames: readonly string[]): string[] {
  const errors: string[] = [];
  const name = test.name?.trim() ?? "";
  if (name.length === 0) errors.push("Nazwa testu jest wymagana.");
  if (name.length > PRACTICAL_LIMITS.testName.max) errors.push("Nazwa testu jest za długa.");
  // ocena zero-jedynkowa (047): każdy test za 1 pkt — baza i tak to wymusza
  if (test.points !== 1) errors.push("Każdy test jest wart 1 pkt (spełnia / nie spełnia).");

  const requirePage = (page: string) => {
    if (!page) errors.push("Wybierz stronę do sprawdzenia.");
    else if (!fileNames.includes(page)) errors.push(`Plik ${page} nie istnieje w zadaniu.`);
    else if (!page.endsWith(".html") && !page.endsWith(".php")) errors.push("Testy strony działają na plikach .html lub .php.");
  };
  const requireSelector = (selector: string) => {
    if (!selector?.trim()) errors.push("Podaj selektor CSS.");
  };
  const checkViewport = (viewport: number | undefined) => {
    if (viewport === undefined) return;
    if (!Number.isFinite(viewport) || viewport < PRACTICAL_LIMITS.viewport.min || viewport > PRACTICAL_LIMITS.viewport.max) {
      errors.push(`Szerokość okna: ${PRACTICAL_LIMITS.viewport.min}–${PRACTICAL_LIMITS.viewport.max} px.`);
    }
  };
  const checkMin = (min: number | undefined) => {
    if (min !== undefined && (!Number.isInteger(min) || min < 0 || min > 100)) errors.push("Minimum: liczba całkowita 0–100.");
  };

  switch (test.type) {
    case "file_not_empty":
      if (!test.file) errors.push("Wybierz plik.");
      else if (!fileNames.includes(test.file)) errors.push(`Plik ${test.file} nie istnieje w zadaniu.`);
      break;
    case "selector_count":
      requirePage(test.page);
      requireSelector(test.selector);
      if (test.min === undefined && test.max === undefined) errors.push("Podaj min. lub maks. liczbę elementów.");
      if (test.min !== undefined && test.max !== undefined && test.min > test.max) errors.push("Minimum jest większe niż maksimum.");
      checkViewport(test.viewport);
      break;
    case "selector_text":
    case "selector_attribute":
      requirePage(test.page);
      requireSelector(test.selector);
      if (!test.value?.trim()) errors.push("Podaj oczekiwaną wartość.");
      if (test.type === "selector_attribute" && !test.attribute?.trim()) errors.push("Podaj nazwę atrybutu.");
      if (test.mode === "regex") {
        try {
          new RegExp(test.value);
        } catch {
          errors.push("Nieprawidłowe wyrażenie regularne.");
        }
      }
      break;
    case "css_computed":
      requirePage(test.page);
      requireSelector(test.selector);
      if (!test.property?.trim()) errors.push("Podaj właściwość CSS (np. color).");
      if (!test.expected?.trim()) errors.push("Podaj oczekiwaną wartość właściwości.");
      checkViewport(test.viewport);
      break;
    case "html_lang_doctype":
      requirePage(test.page);
      break;
    case "images_alt":
    case "form_labels":
    case "links_valid":
    case "css_media":
      requirePage(test.page);
      checkMin(test.min);
      break;
    case "heading_structure":
    case "no_js_errors":
      requirePage(test.page);
      break;
    case "file_content":
    case "source_matches":
      if (!test.file) errors.push("Wybierz plik.");
      else if (!fileNames.includes(test.file)) errors.push(`Plik ${test.file} nie istnieje w zadaniu.`);
      if (!test.value?.trim()) {
        errors.push(test.type === "source_matches" ? "Podaj szukany fragment kodu." : "Podaj szukany tekst lub wzorzec.");
      }
      if (test.mode === "regex") {
        try {
          new RegExp(test.value);
        } catch {
          errors.push("Nieprawidłowe wyrażenie regularne.");
        }
      }
      break;
    case "interaction":
      requirePage(test.page);
      if (test.steps.length === 0) errors.push("Dodaj co najmniej jeden krok.");
      if (test.steps.length > 20) errors.push("Maksymalnie 20 kroków.");
      test.steps.forEach((s, i) => {
        if (s.action === "wait") {
          if (!Number.isFinite(s.ms) || s.ms < 0 || s.ms > 2000) errors.push(`Krok ${i + 1}: czekanie 0–2000 ms.`);
        } else if (!s.selector?.trim()) {
          errors.push(`Krok ${i + 1}: podaj selektor.`);
        } else if ((s.action === "fill" || s.action === "select") && s.value === undefined) {
          errors.push(`Krok ${i + 1}: podaj wartość.`);
        }
      });
      if (!test.expect?.selector?.trim()) errors.push("Podaj selektor oczekiwanego wyniku.");
      if (test.expect?.mode === "attribute" && !test.expect.attribute?.trim()) errors.push("Podaj atrybut w oczekiwanym wyniku.");
      break;
    case "sql_query_result":
      if (!test.file) errors.push("Wybierz plik z zapytaniami ucznia.");
      else if (!fileNames.includes(test.file)) errors.push(`Plik ${test.file} nie istnieje w zadaniu.`);
      if (!test.schemaFile) errors.push("Wybierz plik bazy startowej (np. baza.sql).");
      else if (!fileNames.includes(test.schemaFile)) errors.push(`Plik bazy ${test.schemaFile} nie istnieje w zadaniu.`);
      if (
        test.statementIndex !== undefined &&
        (!Number.isInteger(test.statementIndex) || test.statementIndex < 1 || test.statementIndex > 50)
      ) {
        errors.push("Numer zapytania: liczba całkowita od 1 do 50.");
      }
      if (!test.expectedSql?.trim()) errors.push("Podaj wzorcowe zapytanie SQL.");
      else if (test.expectedSql.length > 4000) errors.push("Wzorcowe zapytanie SQL jest za długie (maks. 4000 znaków).");
      break;
    case "sql_db_state":
      if (!test.file) errors.push("Wybierz plik z zapytaniami ucznia.");
      else if (!fileNames.includes(test.file)) errors.push(`Plik ${test.file} nie istnieje w zadaniu.`);
      if (!test.schemaFile) errors.push("Wybierz plik bazy startowej (np. baza.sql).");
      else if (!fileNames.includes(test.schemaFile)) errors.push(`Plik bazy ${test.schemaFile} nie istnieje w zadaniu.`);
      if (!test.checkSql?.trim()) errors.push("Podaj zapytanie sprawdzające stan bazy.");
      else if (test.checkSql.length > 4000) errors.push("Zapytanie sprawdzające jest za długie (maks. 4000 znaków).");
      if (test.expected === undefined || test.expected.trim().length === 0) errors.push("Podaj oczekiwaną wartość wyniku.");
      else if (test.expected.length > 500) errors.push("Oczekiwana wartość jest za długa (maks. 500 znaków).");
      break;
    case "php_request":
      if (!test.page) errors.push("Wybierz plik PHP do uruchomienia.");
      else if (!fileNames.includes(test.page)) errors.push(`Plik ${test.page} nie istnieje w zadaniu.`);
      else if (!test.page.endsWith(".php")) errors.push("Test php_request wymaga pliku z rozszerzeniem .php.");
      if (test.method !== undefined && test.method !== "GET" && test.method !== "POST") {
        errors.push("Metoda żądania musi być GET lub POST.");
      }
      if (test.query && test.query.length > 1000) {
        errors.push("Parametry URL (query) są za długie (maks. 1000 znaków).");
      }
      if (test.schemaFile && !fileNames.includes(test.schemaFile)) {
        errors.push(`Plik bazy ${test.schemaFile} nie istnieje w zadaniu.`);
      }
      if (test.bodyMode) {
        if (!test.bodyValue?.trim()) errors.push("Podaj szukany fragment odpowiedzi HTML.");
        else if (test.bodyValue.length > 500) errors.push("Szukany fragment odpowiedzi jest za długi (maks. 500 znaków).");
        if (test.bodyMode === "regex" && test.bodyValue) {
          try {
            new RegExp(test.bodyValue);
          } catch {
            errors.push("Nieprawidłowe wyrażenie regularne w odpowiedzi HTML.");
          }
        }
      }
      if (test.checkSql?.trim()) {
        if (test.checkSql.length > 4000) errors.push("Zapytanie sprawdzające bazę jest za długie (maks. 4000 znaków).");
        if (!test.expectedSqlValue?.trim()) errors.push("Podaj oczekiwaną wartość zapytania sprawdzającego bazę.");
        else if (test.expectedSqlValue.length > 500) errors.push("Oczekiwana wartość z bazy jest za długa (maks. 500 znaków).");
      }
      break;
  }
  return errors;
}

export function validateCriterion(c: ManualCriterion): string[] {
  const errors: string[] = [];
  if (!c.name?.trim()) errors.push("Nazwa kryterium jest wymagana.");
  if (c.name && c.name.length > PRACTICAL_LIMITS.testName.max) errors.push("Nazwa kryterium jest za długa.");
  if (c.points !== 1) errors.push("Każde kryterium jest warte 1 pkt (spełnia / nie spełnia).");
  return errors;
}

/** Identyfikator testu/kryterium — krótki, stabilny, bez znaków specjalnych. */
export function newLocalId(prefix: string): string {
  const buf = new Uint32Array(2);
  crypto.getRandomValues(buf);
  return `${prefix}-${buf[0]?.toString(36) ?? "0"}${buf[1]?.toString(36) ?? "0"}`.slice(0, 40);
}
