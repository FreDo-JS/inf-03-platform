"use client";

import { newLocalId, validateAutoTest } from "@/lib/practical/validation";
import type { AutoTest, AutoTestType, InteractionStep, SourceMatchesTest, TextMatchMode } from "@/types/practical";
import { X } from "lucide-react";

type Props = {
  tests: AutoTest[];
  onChange: (tests: AutoTest[]) => void;
  fileNames: string[];
  pageNames: string[];
};

const TYPE_LABEL: Record<AutoTestType, string> = {
  file_not_empty: "Plik ma treść",
  selector_count: "Liczba elementów (selektor)",
  selector_text: "Tekst elementu",
  selector_attribute: "Atrybut elementu",
  css_computed: "Styl obliczony (CSS)",
  html_lang_doctype: "DOCTYPE i atrybut lang",
  interaction: "Scenariusz kliknięć i wpisywania",
  images_alt: "Obrazki mają opis (alt)",
  form_labels: "Pola formularza mają etykiety",
  heading_structure: "Struktura nagłówków (jeden h1, bez przeskoków)",
  css_media: "Media queries (RWD) w stylach",
  links_valid: "Linki do plików projektu działają",
  no_js_errors: "Strona działa bez błędów JavaScript",
  file_content: "Zawartość pliku (źródło)",
  source_matches: "Kod źródłowy zawiera / nie zawiera",
  sql_query_result: "SQL: wynik zapytania (SELECT)",
  sql_db_state: "SQL: stan bazy po skrypcie (INSERT / UPDATE / DELETE)",
  php_request: "PHP: żądanie GET / POST i stan bazy",
};

/** Tryby testu na kodzie źródłowym — inne niż przy porównywaniu tekstu w DOM. */
const SOURCE_MODE_LABEL: Record<SourceMatchesTest["mode"], string> = {
  contains: "zawiera",
  not_contains: "nie zawiera",
  regex: "pasuje do wyrażenia",
};

const MODE_LABEL: Record<TextMatchMode, string> = {
  equals: "równa się",
  contains: "zawiera",
  regex: "pasuje do wyrażenia",
};

function emptyTest(type: AutoTestType, page: string, file: string, fileNames: readonly string[]): AutoTest {
  const base = { id: newLocalId("t"), name: "", points: 1 };
  const schemaFile = fileNames.find((f) => f.toLowerCase() === "baza.sql") ?? file;
  const queryFile = fileNames.find((f) => f.toLowerCase().endsWith(".sql") && f !== schemaFile) ?? file;
  switch (type) {
    case "file_not_empty":
      return { ...base, type, file };
    case "selector_count":
      return { ...base, type, page, selector: "", min: 1 };
    case "selector_text":
      return { ...base, type, page, selector: "", mode: "contains", value: "", ignoreCase: true };
    case "selector_attribute":
      return { ...base, type, page, selector: "", attribute: "", mode: "equals", value: "" };
    case "css_computed":
      return { ...base, type, page, selector: "", property: "color", expected: "" };
    case "html_lang_doctype":
      return { ...base, type, page, lang: "pl" };
    case "interaction":
      return {
        ...base,
        type,
        page,
        steps: [{ action: "click", selector: "" }],
        expect: { selector: "", mode: "contains", value: "" },
      };
    case "images_alt":
    case "form_labels":
    case "links_valid":
    case "css_media":
      return { ...base, type, page, min: 1 };
    case "heading_structure":
    case "no_js_errors":
      return { ...base, type, page };
    case "file_content":
      return { ...base, type, file, mode: "contains", value: "", ignoreCase: false, negate: false };
    case "source_matches":
      return { ...base, type, file, mode: "contains", value: "" };
    case "sql_query_result":
      return {
        ...base,
        type,
        file: queryFile,
        schemaFile,
        statementIndex: 1,
        expectedSql: "",
        ordered: false,
        checkColumns: false,
      };
    case "sql_db_state":
      return {
        ...base,
        type,
        file: queryFile,
        schemaFile,
        checkSql: "",
        expected: "",
      };
    case "php_request": {
      const phpPage = fileNames.find((f) => f.toLowerCase().endsWith(".php")) ?? page;
      const hasSeed = fileNames.some((f) => f.toLowerCase() === "baza.sql");
      return {
        ...base,
        type,
        page: phpPage,
        method: "GET",
        query: "",
        schemaFile: hasSeed ? schemaFile : undefined,
        bodyMode: "contains",
        bodyValue: "",
        ignoreCase: true,
        followRedirects: true,
      };
    }
  }
}

function postDataToLines(postData?: Record<string, string>): string {
  if (!postData) return "";
  return Object.entries(postData)
    .map(([k, v]) => `${k}=${v}`)
    .join("\n");
}

function linesToPostData(text: string): Record<string, string> | undefined {
  const out: Record<string, string> = {};
  for (const rawLine of text.split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line) continue;
    const eq = line.indexOf("=");
    if (eq <= 0) continue;
    const k = line.slice(0, eq).trim();
    const v = line.slice(eq + 1);
    if (k) out[k] = v;
  }
  return Object.keys(out).length > 0 ? out : undefined;
}

export function AutoTestsEditor({ tests, onChange, fileNames, pageNames }: Props) {
  const defaultPage = pageNames[0] ?? "";
  const defaultFile = fileNames[0] ?? "";

  const update = (id: string, patch: Partial<AutoTest>) =>
    onChange(tests.map((t) => (t.id === id ? ({ ...t, ...patch } as AutoTest) : t)));

  return (
    <div className="card p-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h3 className="font-semibold">Testy automatyczne</h3>
          <p className="text-xs text-muted">
            Budowane formularzem — nauczyciel nie pisze kodu. Każdy test to 1 pkt: spełnia albo nie spełnia. Razem:{" "}
            {tests.length} pkt.
          </p>
        </div>
        <select
          className="input w-auto py-1.5 text-sm"
          value=""
          onChange={(e) => {
            const type = e.target.value as AutoTestType;
            if (type) onChange([...tests, emptyTest(type, defaultPage, defaultFile, fileNames)]);
            e.target.value = "";
          }}
          aria-label="Dodaj test"
        >
          <option value="">+ dodaj test…</option>
          {(Object.keys(TYPE_LABEL) as AutoTestType[]).map((t) => (
            <option key={t} value={t}>
              {TYPE_LABEL[t]}
            </option>
          ))}
        </select>
      </div>

      {tests.length === 0 ? (
        <p className="mt-3 text-sm text-muted">Brak testów — praca będzie oceniana tylko ręcznie.</p>
      ) : (
        <ul className="mt-3 space-y-3">
          {tests.map((test, index) => {
            const errors = validateAutoTest(test, fileNames);
            return (
              <li key={test.id} className={`rounded-xl border p-3 ${errors.length > 0 ? "border-danger/50" : "border-line"}`}>
                <div className="flex flex-wrap items-center gap-2">
                  <span className="font-mono text-xs text-accent">#{index + 1}</span>
                  <span className="chip">{TYPE_LABEL[test.type]}</span>
                  <input
                    className="input min-w-[12rem] flex-1 py-1.5 text-sm"
                    placeholder="Nazwa widoczna dla ucznia"
                    value={test.name}
                    maxLength={200}
                    onChange={(e) => update(test.id, { name: e.target.value })}
                    aria-label="Nazwa testu"
                  />
                  <span className="chip" title="Każdy test: spełnia (1 pkt) albo nie spełnia (0 pkt)">
                    1 pkt
                  </span>
                  <button
                    type="button"
                    className="btn-danger btn-sm"
                    onClick={() => onChange(tests.filter((t) => t.id !== test.id))}
                    aria-label="Usuń test"
                  >
                    <X size={14} aria-hidden />
                  </button>
                </div>

                <div className="mt-2 grid gap-2 sm:grid-cols-2">
                  {"page" in test && (
                    <label className="text-xs text-muted">
                      {test.type === "php_request" ? "Plik PHP" : "Strona"}
                      <select
                        className="input mt-1 py-1.5 text-sm"
                        value={test.page}
                        onChange={(e) => update(test.id, { page: e.target.value } as Partial<AutoTest>)}
                      >
                        {pageNames.length === 0 && <option value="">brak plików .html / .php</option>}
                        {(test.type === "php_request"
                          ? pageNames.filter((p) => p.endsWith(".php"))
                          : pageNames
                        ).map((p) => (
                          <option key={p} value={p}>
                            {p}
                          </option>
                        ))}
                      </select>
                    </label>
                  )}
                  {(test.type === "file_not_empty" ||
                    test.type === "file_content" ||
                    test.type === "source_matches" ||
                    test.type === "sql_query_result" ||
                    test.type === "sql_db_state") && (
                    <label className="text-xs text-muted">
                      {test.type === "sql_query_result" || test.type === "sql_db_state" ? "Plik z kwerendami ucznia" : "Plik"}
                      <select
                        className="input mt-1 py-1.5 text-sm"
                        value={test.file}
                        onChange={(e) => update(test.id, { file: e.target.value } as Partial<AutoTest>)}
                      >
                        {fileNames.map((f) => (
                          <option key={f} value={f}>
                            {f}
                          </option>
                        ))}
                      </select>
                    </label>
                  )}
                  {(test.type === "sql_query_result" || test.type === "sql_db_state") && (
                    <label className="text-xs text-muted">
                      Plik bazy startowej
                      <select
                        className="input mt-1 py-1.5 text-sm"
                        value={test.schemaFile}
                        onChange={(e) => update(test.id, { schemaFile: e.target.value } as Partial<AutoTest>)}
                      >
                        {fileNames.map((f) => (
                          <option key={f} value={f}>
                            {f}
                          </option>
                        ))}
                      </select>
                    </label>
                  )}
                  {"selector" in test && (
                    <label className="text-xs text-muted">
                      Selektor CSS
                      <input
                        className="input mt-1 py-1.5 font-mono text-sm"
                        placeholder="np. table tr"
                        value={test.selector}
                        onChange={(e) => update(test.id, { selector: e.target.value } as Partial<AutoTest>)}
                      />
                    </label>
                  )}
                  {(test.type === "images_alt" ||
                    test.type === "form_labels" ||
                    test.type === "links_valid" ||
                    test.type === "css_media") && (
                    <label className="text-xs text-muted">
                      Minimalna liczba ({test.type === "images_alt" ? "obrazków" : test.type === "form_labels" ? "pól" : test.type === "links_valid" ? "linków" : "reguł @media"})
                      <input
                        className="input mt-1 py-1.5 font-mono text-sm"
                        type="number"
                        min={0}
                        max={100}
                        value={test.min ?? ""}
                        onChange={(e) =>
                          update(test.id, { min: e.target.value === "" ? undefined : Number(e.target.value) } as Partial<AutoTest>)
                        }
                      />
                    </label>
                  )}
                  {test.type === "file_content" && (
                    <>
                      <label className="text-xs text-muted">
                        Porównanie
                        <select
                          className="input mt-1 py-1.5 text-sm"
                          value={test.mode}
                          onChange={(e) => update(test.id, { mode: e.target.value as TextMatchMode } as Partial<AutoTest>)}
                        >
                          {(Object.keys(MODE_LABEL) as TextMatchMode[]).map((m) => (
                            <option key={m} value={m}>
                              {MODE_LABEL[m]}
                            </option>
                          ))}
                        </select>
                      </label>
                      <label className="text-xs text-muted">
                        Szukany tekst lub wzorzec
                        <input
                          className="input mt-1 py-1.5 font-mono text-sm"
                          placeholder="np. addEventListener"
                          value={test.value}
                          onChange={(e) => update(test.id, { value: e.target.value } as Partial<AutoTest>)}
                        />
                      </label>
                      <label className="flex items-center gap-2 text-xs text-muted">
                        <input
                          type="checkbox"
                          className="h-3.5 w-3.5 accent-[#2de2c1]"
                          checked={test.ignoreCase ?? false}
                          onChange={(e) => update(test.id, { ignoreCase: e.target.checked } as Partial<AutoTest>)}
                        />
                        ignoruj wielkość liter
                      </label>
                      <label className="flex items-center gap-2 text-xs text-muted">
                        <input
                          type="checkbox"
                          className="h-3.5 w-3.5 accent-[#2de2c1]"
                          checked={test.negate ?? false}
                          onChange={(e) => update(test.id, { negate: e.target.checked } as Partial<AutoTest>)}
                        />
                        zalicz, gdy tego NIE MA w pliku
                      </label>
                    </>
                  )}
                  {(test.type === "selector_count" || test.type === "css_computed") && (
                    <label className="text-xs text-muted">
                      Szerokość okna, px (puste = domyślna 1024)
                      <input
                        className="input mt-1 py-1.5 font-mono text-sm"
                        type="number"
                        min={280}
                        max={2000}
                        placeholder="np. 375 dla telefonu"
                        value={test.viewport ?? ""}
                        onChange={(e) =>
                          update(test.id, { viewport: e.target.value === "" ? undefined : Number(e.target.value) } as Partial<AutoTest>)
                        }
                      />
                    </label>
                  )}
                  {test.type === "selector_count" && (
                    <div className="flex gap-2">
                      <label className="flex-1 text-xs text-muted">
                        Min.
                        <input
                          className="input mt-1 py-1.5 font-mono text-sm"
                          type="number"
                          min={0}
                          value={test.min ?? ""}
                          onChange={(e) =>
                            update(test.id, { min: e.target.value === "" ? undefined : Number(e.target.value) } as Partial<AutoTest>)
                          }
                        />
                      </label>
                      <label className="flex-1 text-xs text-muted">
                        Maks.
                        <input
                          className="input mt-1 py-1.5 font-mono text-sm"
                          type="number"
                          min={0}
                          value={test.max ?? ""}
                          onChange={(e) =>
                            update(test.id, { max: e.target.value === "" ? undefined : Number(e.target.value) } as Partial<AutoTest>)
                          }
                        />
                      </label>
                    </div>
                  )}
                  {test.type === "selector_attribute" && (
                    <label className="text-xs text-muted">
                      Atrybut
                      <input
                        className="input mt-1 py-1.5 font-mono text-sm"
                        placeholder="np. alt"
                        value={test.attribute}
                        onChange={(e) => update(test.id, { attribute: e.target.value } as Partial<AutoTest>)}
                      />
                    </label>
                  )}
                  {(test.type === "selector_text" || test.type === "selector_attribute") && (
                    <>
                      <label className="text-xs text-muted">
                        Porównanie
                        <select
                          className="input mt-1 py-1.5 text-sm"
                          value={test.mode}
                          onChange={(e) => update(test.id, { mode: e.target.value as TextMatchMode } as Partial<AutoTest>)}
                        >
                          {(Object.keys(MODE_LABEL) as TextMatchMode[]).map((m) => (
                            <option key={m} value={m}>
                              {MODE_LABEL[m]}
                            </option>
                          ))}
                        </select>
                      </label>
                      <label className="text-xs text-muted">
                        Oczekiwana wartość
                        <input
                          className="input mt-1 py-1.5 text-sm"
                          value={test.value}
                          onChange={(e) => update(test.id, { value: e.target.value } as Partial<AutoTest>)}
                        />
                      </label>
                      <label className="flex items-center gap-2 text-xs text-muted">
                        <input
                          type="checkbox"
                          className="h-3.5 w-3.5 accent-[#2de2c1]"
                          checked={test.ignoreCase ?? false}
                          onChange={(e) => update(test.id, { ignoreCase: e.target.checked } as Partial<AutoTest>)}
                        />
                        ignoruj wielkość liter
                      </label>
                    </>
                  )}
                  {test.type === "source_matches" && (
                    <>
                      <label className="text-xs text-muted">
                        Warunek
                        <select
                          className="input mt-1 py-1.5 text-sm"
                          value={test.mode}
                          onChange={(e) =>
                            update(test.id, { mode: e.target.value as SourceMatchesTest["mode"] } as Partial<AutoTest>)
                          }
                        >
                          {(Object.keys(SOURCE_MODE_LABEL) as SourceMatchesTest["mode"][]).map((m) => (
                            <option key={m} value={m}>
                              {SOURCE_MODE_LABEL[m]}
                            </option>
                          ))}
                        </select>
                      </label>
                      <label className="text-xs text-muted">
                        Szukany fragment kodu
                        <input
                          className="input mt-1 py-1.5 font-mono text-sm"
                          placeholder="np. useState"
                          value={test.value}
                          onChange={(e) => update(test.id, { value: e.target.value } as Partial<AutoTest>)}
                        />
                      </label>
                      <label className="flex items-center gap-2 text-xs text-muted">
                        <input
                          type="checkbox"
                          className="h-3.5 w-3.5 accent-[#2de2c1]"
                          checked={test.ignoreCase ?? false}
                          onChange={(e) => update(test.id, { ignoreCase: e.target.checked } as Partial<AutoTest>)}
                        />
                        ignoruj wielkość liter
                      </label>
                      <p className="text-xs text-muted sm:col-span-2">
                        Sprawdza treść pliku, nie wynik działania. Dowodzi, że dany zapis jest w kodzie — nie że jest
                        użyty poprawnie. Technikę oceń kryterium ręcznym.
                      </p>
                    </>
                  )}
                  {test.type === "css_computed" && (
                    <>
                      <label className="text-xs text-muted">
                        Właściwość
                        <input
                          className="input mt-1 py-1.5 font-mono text-sm"
                          placeholder="color"
                          value={test.property}
                          onChange={(e) => update(test.id, { property: e.target.value } as Partial<AutoTest>)}
                        />
                      </label>
                      <label className="text-xs text-muted">
                        Oczekiwana wartość
                        <input
                          className="input mt-1 py-1.5 font-mono text-sm"
                          placeholder="np. red albo #ff0000"
                          value={test.expected}
                          onChange={(e) => update(test.id, { expected: e.target.value } as Partial<AutoTest>)}
                        />
                      </label>
                    </>
                  )}
                  {test.type === "html_lang_doctype" && (
                    <label className="text-xs text-muted">
                      Oczekiwany lang (puste = dowolny)
                      <input
                        className="input mt-1 py-1.5 font-mono text-sm"
                        placeholder="pl"
                        value={test.lang ?? ""}
                        onChange={(e) => update(test.id, { lang: e.target.value } as Partial<AutoTest>)}
                      />
                    </label>
                  )}
                  {test.type === "sql_query_result" && (
                    <>
                      <label className="text-xs text-muted">
                        Numer zapytania w pliku (puste = ostatni SELECT)
                        <input
                          className="input mt-1 py-1.5 font-mono text-sm"
                          type="number"
                          min={1}
                          max={50}
                          placeholder="np. 1"
                          value={test.statementIndex ?? ""}
                          onChange={(e) =>
                            update(test.id, {
                              statementIndex: e.target.value === "" ? undefined : Number(e.target.value),
                            } as Partial<AutoTest>)
                          }
                        />
                      </label>
                      <div className="flex flex-wrap items-center gap-4 pt-4">
                        <label className="flex items-center gap-2 text-xs text-muted">
                          <input
                            type="checkbox"
                            className="h-3.5 w-3.5 accent-[#2de2c1]"
                            checked={test.ordered ?? false}
                            onChange={(e) => update(test.id, { ordered: e.target.checked } as Partial<AutoTest>)}
                          />
                          kolejność wierszy ma znaczenie (ORDER BY)
                        </label>
                        <label className="flex items-center gap-2 text-xs text-muted">
                          <input
                            type="checkbox"
                            className="h-3.5 w-3.5 accent-[#2de2c1]"
                            checked={test.checkColumns ?? false}
                            onChange={(e) => update(test.id, { checkColumns: e.target.checked } as Partial<AutoTest>)}
                          />
                          sprawdzaj nazwy kolumn
                        </label>
                      </div>
                      <label className="text-xs text-muted sm:col-span-2">
                        Wzorcowe zapytanie SQL (uruchamiane na tej samej bazie startowej)
                        <textarea
                          className="input mt-1 min-h-[4.5rem] py-1.5 font-mono text-xs"
                          placeholder="SELECT nazwa, cena FROM produkty WHERE cena < 1000 ORDER BY cena ASC"
                          value={test.expectedSql}
                          maxLength={4000}
                          onChange={(e) => update(test.id, { expectedSql: e.target.value } as Partial<AutoTest>)}
                        />
                      </label>
                    </>
                  )}
                  {test.type === "sql_db_state" && (
                    <>
                      <label className="text-xs text-muted sm:col-span-2">
                        Zapytanie weryfikujące stan bazy po skrypcie ucznia
                        <textarea
                          className="input mt-1 min-h-[4rem] py-1.5 font-mono text-xs"
                          placeholder="SELECT COUNT(*) FROM produkty WHERE nazwa = 'SSD SATA 512GB'"
                          value={test.checkSql}
                          maxLength={4000}
                          onChange={(e) => update(test.id, { checkSql: e.target.value } as Partial<AutoTest>)}
                        />
                      </label>
                      <label className="text-xs text-muted sm:col-span-2">
                        Oczekiwana wartość pierwszej komórki wyniku
                        <input
                          className="input mt-1 py-1.5 font-mono text-sm"
                          placeholder="np. 1 albo 899.1"
                          value={test.expected}
                          maxLength={500}
                          onChange={(e) => update(test.id, { expected: e.target.value } as Partial<AutoTest>)}
                        />
                      </label>
                    </>
                  )}
                  {test.type === "php_request" && (
                    <>
                      <label className="text-xs text-muted">
                        Metoda HTTP
                        <select
                          className="input mt-1 py-1.5 text-sm"
                          value={test.method ?? "GET"}
                          onChange={(e) =>
                            update(test.id, { method: e.target.value as "GET" | "POST" } as Partial<AutoTest>)
                          }
                        >
                          <option value="GET">GET</option>
                          <option value="POST">POST</option>
                        </select>
                      </label>
                      <label className="text-xs text-muted">
                        Plik bazy startowej (opcjonalnie)
                        <select
                          className="input mt-1 py-1.5 text-sm"
                          value={test.schemaFile ?? ""}
                          onChange={(e) =>
                            update(test.id, {
                              schemaFile: e.target.value === "" ? undefined : e.target.value,
                            } as Partial<AutoTest>)
                          }
                        >
                          <option value="">auto (baza.sql)</option>
                          {fileNames.map((f) => (
                            <option key={f} value={f}>
                              {f}
                            </option>
                          ))}
                        </select>
                      </label>
                      <label className="text-xs text-muted">
                        Parametry URL ($_GET, opcjonalnie)
                        <input
                          className="input mt-1 py-1.5 font-mono text-sm"
                          placeholder="np. kat=1&sort=cena"
                          value={test.query ?? ""}
                          maxLength={1000}
                          onChange={(e) => update(test.id, { query: e.target.value } as Partial<AutoTest>)}
                        />
                      </label>
                      {(test.method ?? "GET") === "POST" && (
                        <label className="text-xs text-muted sm:col-span-2">
                          Pola formularza $_POST (po jednym w linii: klucz=wartość)
                          <textarea
                            className="input mt-1 min-h-[4rem] py-1.5 font-mono text-xs"
                            placeholder={"nazwa=Klawiatura mechaniczna\ncena=299\nkategoria_id=1"}
                            value={postDataToLines(test.postData)}
                            onChange={(e) =>
                              update(test.id, { postData: linesToPostData(e.target.value) } as Partial<AutoTest>)
                            }
                          />
                        </label>
                      )}
                      <label className="text-xs text-muted">
                        Sprawdzenie odpowiedzi HTML
                        <select
                          className="input mt-1 py-1.5 text-sm"
                          value={test.bodyMode ?? ""}
                          onChange={(e) =>
                            update(test.id, {
                              bodyMode:
                                e.target.value === ""
                                  ? undefined
                                  : (e.target.value as "contains" | "not_contains" | "regex"),
                            } as Partial<AutoTest>)
                          }
                        >
                          <option value="">nie sprawdzaj treści HTML</option>
                          <option value="contains">zawiera tekst</option>
                          <option value="not_contains">nie zawiera tekstu</option>
                          <option value="regex">pasuje do wyrażenia regularnego</option>
                        </select>
                      </label>
                      {test.bodyMode && (
                        <label className="text-xs text-muted">
                          Szukany fragment w odpowiedzi HTML
                          <input
                            className="input mt-1 py-1.5 font-mono text-sm"
                            placeholder="np. Dodano produkt"
                            value={test.bodyValue ?? ""}
                            maxLength={500}
                            onChange={(e) => update(test.id, { bodyValue: e.target.value } as Partial<AutoTest>)}
                          />
                        </label>
                      )}
                      <div className="flex flex-wrap items-center gap-4 sm:col-span-2">
                        {test.bodyMode && (
                          <label className="flex items-center gap-2 text-xs text-muted">
                            <input
                              type="checkbox"
                              className="h-3.5 w-3.5 accent-[#2de2c1]"
                              checked={test.ignoreCase ?? false}
                              onChange={(e) => update(test.id, { ignoreCase: e.target.checked } as Partial<AutoTest>)}
                            />
                            ignoruj wielkość liter
                          </label>
                        )}
                        <label className="flex items-center gap-2 text-xs text-muted">
                          <input
                            type="checkbox"
                            className="h-3.5 w-3.5 accent-[#2de2c1]"
                            checked={test.followRedirects !== false}
                            onChange={(e) =>
                              update(test.id, { followRedirects: e.target.checked } as Partial<AutoTest>)
                            }
                          />
                          podążaj za przekierowaniem Location (Post/Redirect/Get)
                        </label>
                      </div>
                      <label className="text-xs text-muted sm:col-span-2">
                        Zapytanie sprawdzające stan bazy PO żądaniu PHP (opcjonalnie)
                        <textarea
                          className="input mt-1 min-h-[3.5rem] py-1.5 font-mono text-xs"
                          placeholder="SELECT COUNT(*) FROM zgloszenia WHERE imie = 'Anna'"
                          value={test.checkSql ?? ""}
                          maxLength={4000}
                          onChange={(e) => update(test.id, { checkSql: e.target.value } as Partial<AutoTest>)}
                        />
                      </label>
                      {(test.checkSql?.trim() ?? "") !== "" && (
                        <label className="text-xs text-muted sm:col-span-2">
                          Oczekiwana wartość pierwszej komórki wyniku z bazy
                          <input
                            className="input mt-1 py-1.5 font-mono text-sm"
                            placeholder="np. 1"
                            value={test.expectedSqlValue ?? ""}
                            maxLength={500}
                            onChange={(e) =>
                              update(test.id, { expectedSqlValue: e.target.value } as Partial<AutoTest>)
                            }
                          />
                        </label>
                      )}
                    </>
                  )}
                </div>

                {test.type === "interaction" && (
                  <InteractionEditor
                    test={test}
                    onChange={(patch) => update(test.id, patch as Partial<AutoTest>)}
                  />
                )}

                <input
                  className="input mt-2 py-1.5 text-sm"
                  placeholder="Opis (notatka dla nauczyciela, opcjonalnie)"
                  value={test.description ?? ""}
                  maxLength={500}
                  onChange={(e) => update(test.id, { description: e.target.value })}
                />

                {errors.length > 0 && (
                  <ul className="mt-2 space-y-0.5">
                    {errors.map((e) => (
                      <li key={e} className="text-xs text-danger">
                        • {e}
                      </li>
                    ))}
                  </ul>
                )}
              </li>
            );
          })}
        </ul>
      )}
    </div>
  );
}

function InteractionEditor({
  test,
  onChange,
}: {
  test: Extract<AutoTest, { type: "interaction" }>;
  onChange: (patch: Partial<Extract<AutoTest, { type: "interaction" }>>) => void;
}) {
  const setStep = (i: number, step: InteractionStep) =>
    onChange({ steps: test.steps.map((s, k) => (k === i ? step : s)) });

  return (
    <div className="mt-3 rounded-lg border border-line bg-bg/40 p-3">
      <p className="label mb-2">Kroki scenariusza</p>
      <ul className="space-y-2">
        {test.steps.map((step, i) => (
          <li key={i} className="flex flex-wrap items-center gap-2">
            <span className="font-mono text-xs text-muted">{i + 1}.</span>
            <select
              className="input w-auto py-1 text-xs"
              value={step.action}
              onChange={(e) => {
                const action = e.target.value as InteractionStep["action"];
                setStep(
                  i,
                  action === "wait"
                    ? { action: "wait", ms: 300 }
                    : action === "click"
                      ? { action: "click", selector: "" }
                      : { action, selector: "", value: "" },
                );
              }}
            >
              <option value="fill">wpisz</option>
              <option value="select">wybierz z listy</option>
              <option value="click">kliknij</option>
              <option value="wait">czekaj (ms)</option>
            </select>
            {step.action === "wait" ? (
              <input
                className="input w-28 py-1 font-mono text-xs"
                type="number"
                min={0}
                max={2000}
                value={step.ms}
                onChange={(e) => setStep(i, { action: "wait", ms: Number(e.target.value) })}
              />
            ) : (
              <>
                <input
                  className="input min-w-[10rem] flex-1 py-1 font-mono text-xs"
                  placeholder="selektor"
                  value={step.selector}
                  onChange={(e) => setStep(i, { ...step, selector: e.target.value })}
                />
                {step.action !== "click" && (
                  <input
                    className="input min-w-[8rem] flex-1 py-1 text-xs"
                    placeholder="wartość"
                    value={step.value}
                    onChange={(e) => setStep(i, { ...step, value: e.target.value })}
                  />
                )}
              </>
            )}
            <button
              type="button"
              className="btn-ghost px-2 py-1 text-xs"
              onClick={() => onChange({ steps: test.steps.filter((_, k) => k !== i) })}
              aria-label={`Usuń krok ${i + 1}`}
            >
              −
            </button>
          </li>
        ))}
      </ul>
      <button
        type="button"
        className="btn-ghost btn-sm mt-2"
        onClick={() => onChange({ steps: [...test.steps, { action: "click", selector: "" }] })}
      >
        + krok
      </button>

      <p className="label mb-2 mt-4">Oczekiwany wynik</p>
      <div className="grid gap-2 sm:grid-cols-3">
        <input
          className="input py-1.5 font-mono text-xs"
          placeholder="selektor"
          value={test.expect.selector}
          onChange={(e) => onChange({ expect: { ...test.expect, selector: e.target.value } })}
        />
        <select
          className="input py-1.5 text-xs"
          value={test.expect.mode}
          onChange={(e) =>
            onChange({ expect: { ...test.expect, mode: e.target.value as typeof test.expect.mode } })
          }
        >
          <option value="exists">istnieje</option>
          <option value="contains">zawiera tekst</option>
          <option value="equals">ma tekst równy</option>
          <option value="regex">tekst pasuje do wyrażenia</option>
          <option value="attribute">ma atrybut równy</option>
        </select>
        {test.expect.mode !== "exists" && (
          <input
            className="input py-1.5 text-xs"
            placeholder={test.expect.mode === "attribute" ? "atrybut=wartość" : "wartość"}
            value={test.expect.mode === "attribute" ? `${test.expect.attribute ?? ""}=${test.expect.value ?? ""}` : (test.expect.value ?? "")}
            onChange={(e) => {
              if (test.expect.mode === "attribute") {
                const [attribute = "", ...rest] = e.target.value.split("=");
                onChange({ expect: { ...test.expect, attribute, value: rest.join("=") } });
              } else {
                onChange({ expect: { ...test.expect, value: e.target.value } });
              }
            }}
          />
        )}
      </div>
    </div>
  );
}
