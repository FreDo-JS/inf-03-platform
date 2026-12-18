// Budowanie dokumentu podglądu pracy ucznia.
//
// Kod ucznia uruchamiamy w <iframe sandbox="allow-scripts allow-forms"> BEZ
// allow-same-origin, przez srcdoc. Dzięki temu skrypt ucznia nie ma dostępu do
// naszego origin: ani do sesji admina, ani do localStorage aplikacji. Jedyny
// kanał komunikacji to postMessage — i traktujemy jego treść jak dane, nie polecenia.
//
// Przed wstawieniem podmieniamy odwołania do plików projektu na treść inline,
// bo iframe nie ma serwera, z którego mógłby pobrać styl.css czy skrypt.js.

import type { ProjectFile } from "@/types/practical";

export type PreviewMessage =
  | { type: "sandbox-ready" }
  | { type: "ready" }
  | { type: "console"; level: "log" | "info" | "warn" | "error"; text: string }
  | { type: "navigate"; page: string; query?: string }
  | {
      type: "form-submit";
      method: "GET" | "POST";
      action: string;
      query: string;
      fields: Array<[string, string]>;
    }
  | { type: "test-result"; payload: unknown };

/**
 * Dokument-gospodarz piaskownicy (public/sandbox.html). Ma własną, luźną CSP,
 * bo kod ucznia musi wykonywać swoje skrypty inline — aplikacja ma politykę
 * z nonce i nie dopuszcza inline'u. Do tego dokumentu wpisujemy pracę ucznia
 * przez postMessage.
 */
export const SANDBOX_URL = "/sandbox.html";

/** Wysyła zbudowany dokument do gospodarza piaskownicy. */
export function writeToSandbox(frame: HTMLIFrameElement | null, html: string): void {
  frame?.contentWindow?.postMessage({ source: "inf03-host", type: "sandbox-write", html }, "*");
}

/** Skrypt mostka wstrzykiwany jako PIERWSZY element <head> — przed kodem ucznia. */
function bridgeScript(frameId: string, enableFormBridge: boolean, currentPage: string): string {
  return `
(function () {
  var FRAME_ID = ${JSON.stringify(frameId)};
  var FORM_BRIDGE = ${JSON.stringify(enableFormBridge)};
  var CURRENT_PAGE = ${JSON.stringify(currentPage)};
  function post(msg) {
    try { parent.postMessage(Object.assign({ source: "inf03-preview", frameId: FRAME_ID }, msg), "*"); } catch (e) {}
  }
  function fmt(v) {
    if (typeof v === "string") return v;
    try { return JSON.stringify(v); } catch (e) { return String(v); }
  }
  ["log", "info", "warn", "error"].forEach(function (level) {
    var orig = console[level];
    console[level] = function () {
      post({ type: "console", level: level, text: Array.prototype.map.call(arguments, fmt).join(" ") });
      if (orig) orig.apply(console, arguments);
    };
  });
  window.addEventListener("error", function (e) {
    post({ type: "console", level: "error", text: (e.message || "Błąd skryptu") + " (linia " + (e.lineno || 0) + ")" });
  });
  window.addEventListener("unhandledrejection", function (e) {
    post({ type: "console", level: "error", text: "Nieobsłużony błąd Promise: " + fmt(e.reason) });
  });
  // kliknięcie linku do innego pliku projektu przełącza stronę w podglądzie (z zachowaniem ?query)
  document.addEventListener("click", function (e) {
    var el = e.target;
    while (el && el.nodeType === 1 && !el.hasAttribute("data-inf03-page")) el = el.parentElement;
    if (el && el.nodeType === 1) {
      e.preventDefault();
      post({
        type: "navigate",
        page: el.getAttribute("data-inf03-page"),
        query: el.getAttribute("data-inf03-query") || "",
      });
    }
  });
  // Formularze: w trybie PHP przekazujemy GET/POST do Web Workera PHP-WASM;
  // w trybie statycznym HTML zostawiamy bezpieczną informację w konsoli.
  document.addEventListener("submit", function (e) {
    if (e.defaultPrevented) return;
    e.preventDefault();
    if (!FORM_BRIDGE) {
      post({ type: "console", level: "warn", text: "Wysłanie formularza działa w zadaniach w trybie PHP. Podgląd HTML pokazuje samą stronę." });
      return;
    }
    var form = e.target;
    if (!form || form.tagName !== "FORM") return;
    var methodRaw = (form.getAttribute("method") || "GET").toUpperCase();
    var method = methodRaw === "POST" ? "POST" : "GET";
    var action = form.getAttribute("data-inf03-action") || CURRENT_PAGE;
    var query = form.getAttribute("data-inf03-query") || "";
    var fields = [];
    try {
      var fd = new FormData(form);
      fd.forEach(function (val, key) {
        if (typeof val === "string") fields.push([String(key), val]);
      });
      var sub = e.submitter;
      if (sub && sub.name) {
        var already = fields.some(function (p) { return p[0] === sub.name && p[1] === (sub.value || ""); });
        if (!already) fields.push([String(sub.name), String(sub.value || "")]);
      }
    } catch (err) {
      post({ type: "console", level: "error", text: "Nie udało się odczytać pól formularza." });
      return;
    }
    post({ type: "form-submit", method: method, action: action, query: query, fields: fields });
  });
  document.addEventListener("DOMContentLoaded", function () { post({ type: "ready" }); });
})();`;
}

const byName = (files: readonly ProjectFile[], name: string) => files.find((f) => f.name === name);

/** "./styl.css?v=2" → "styl.css" (podgląd nie ma serwera, więc liczy się sama nazwa) */
function baseName(href: string): string {
  const cleaned = href.trim().split("#")[0]?.split("?")[0] ?? "";
  const parts = cleaned.split("/");
  return parts[parts.length - 1] ?? "";
}

function splitHrefQuery(href: string): { pathName: string; query: string } {
  const noHash = href.trim().split("#")[0] ?? "";
  const qIdx = noHash.indexOf("?");
  const rawPath = qIdx >= 0 ? noHash.slice(0, qIdx) : noHash;
  const query = qIdx >= 0 ? noHash.slice(qIdx + 1) : "";
  const parts = rawPath.split("/");
  return { pathName: parts[parts.length - 1] ?? "", query };
}

export type BuildResult = { html: string; missing: string[] };

/**
 * Składa kompletny dokument HTML dla iframe: podmienia <link>, <script src>
 * i linki do innych stron projektu, dokleja mostek konsoli, a w trybie testów
 * także skrypt sprawdzający.
 */
export function buildPreviewDocument(
  files: readonly ProjectFile[],
  page: string,
  options: {
    frameId: string;
    extraScript?: string;
    disableStudentScripts?: boolean;
    /** React i rejestr modułów dla zadań reactowych (patrz lib/practical/jsx.ts). */
    preludeScript?: string;
    /** Gotowy HTML wyrenderowany przez PHP (zastępuje treść pliku `page`). */
    overrideHtml?: string;
    /** true = mostek przechwytuje formularze GET/POST i wysyła je do rodzica (tryb PHP). */
    enableFormBridge?: boolean;
  },
): BuildResult {
  const pageFile = byName(files, page);
  const missing: string[] = [];

  if (!pageFile && options.overrideHtml === undefined) {
    return {
      html: `<!DOCTYPE html><html lang="pl"><body style="font-family:sans-serif;padding:1rem">Brak pliku ${escapeHtml(page)}</body></html>`,
      missing: [page],
    };
  }

  const rawHtml = options.overrideHtml ?? pageFile?.content ?? "";

  if (typeof DOMParser === "undefined") {
    return { html: rawHtml, missing };
  }

  const doc = new DOMParser().parseFromString(rawHtml || "<!DOCTYPE html><html><body></body></html>", "text/html");

  // <link rel="stylesheet" href="styl.css"> → <style>…</style>
  doc.querySelectorAll("link[href]").forEach((link) => {
    const rel = (link.getAttribute("rel") ?? "").toLowerCase();
    if (!rel.split(/\s+/).includes("stylesheet")) return;
    const name = baseName(link.getAttribute("href") ?? "");
    const file = byName(files, name);
    if (!file) {
      if (name) missing.push(name);
      return;
    }
    const style = doc.createElement("style");
    style.setAttribute("data-inf03-file", name);
    style.textContent = file.content;
    link.replaceWith(style);
  });

  if (options.disableStudentScripts === true) {
    // Sprawdzanie testów strukturalnych bez JS ucznia: skrypt ucznia działa
    // w tym samym kontekście co nasz sprawdzacz, więc mógłby podmienić DOM
    // albo podszyć się pod wynik testu. Testy, które JS-u nie potrzebują,
    // uruchamiamy na samym HTML i CSS.
    doc.querySelectorAll("script").forEach((script) => script.remove());
  } else {
    // <script src="skrypt.js"> → <script>…</script>
    doc.querySelectorAll("script[src]").forEach((script) => {
      const name = baseName(script.getAttribute("src") ?? "");
      const file = byName(files, name);
      if (!file) {
        if (name) missing.push(name);
        return;
      }
      const inline = doc.createElement("script");
      inline.setAttribute("data-inf03-file", name);
      inline.textContent = file.content;
      script.replaceWith(inline);
    });
  }

  // linki do innych stron projektu — przełączają podgląd zamiast wychodzić z aplikacji
  doc.querySelectorAll("a[href]").forEach((a) => {
    const href = (a.getAttribute("href") ?? "").trim();
    if (!href || /^(https?:|mailto:|tel:|#|javascript:)/i.test(href)) return;
    const { pathName, query } = splitHrefQuery(href);
    const target = pathName === "" && query !== "" ? page : pathName;
    if (byName(files, target)) {
      a.setAttribute("data-inf03-page", target);
      if (query) a.setAttribute("data-inf03-query", query);
      a.setAttribute("href", "#");
    }
  });

  // formularze w trybie PHP: rozwiązujemy atrybut action do pliku projektu + opcjonalnego query
  if (options.enableFormBridge === true) {
    doc.querySelectorAll("form").forEach((form) => {
      const rawAction = (form.getAttribute("action") ?? "").trim();
      if (!rawAction || rawAction === "#" || rawAction.startsWith("?")) {
        form.setAttribute("data-inf03-action", page);
        if (rawAction.startsWith("?")) {
          form.setAttribute("data-inf03-query", rawAction.slice(1));
        }
        return;
      }
      if (/^(https?:|mailto:|tel:|javascript:)/i.test(rawAction)) return;
      const { pathName, query } = splitHrefQuery(rawAction);
      const target = pathName || page;
      form.setAttribute("data-inf03-action", target);
      if (query) form.setAttribute("data-inf03-query", query);
    });
  }

  // Kolejność w <head> ma znaczenie: mostek pierwszy, żeby przechwycić błędy
  // i console.log kodu ucznia; potem React z rejestrem modułów, bo kod ucznia
  // od razu po nim woła __inf03_require; na końcu skrypt sprawdzający.
  const head = doc.head ?? doc.createElement("head");
  if (!doc.head) doc.documentElement.prepend(head);

  const wstepne = [
    bridgeScript(options.frameId, options.enableFormBridge === true, page),
    options.preludeScript,
    options.extraScript,
  ]
    .filter((src): src is string => typeof src === "string" && src !== "")
    .reverse(); // prepend odwraca kolejność
  for (const src of wstepne) {
    const el = doc.createElement("script");
    el.textContent = src;
    head.prepend(el);
  }

  return { html: `<!DOCTYPE html>\n${doc.documentElement.outerHTML}`, missing: [...new Set(missing)] };
}

export function escapeHtml(value: string): string {
  return value.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c] ?? c);
}

/**
 * Sprawdza, czy wiadomość faktycznie przyszła z naszego iframe podglądu.
 * Treść wiadomości to dane od kodu ucznia — nigdy ich nie wykonujemy.
 * Wyjątek na frameId dotyczy tylko „sandbox-ready", które wysyła gospodarz
 * piaskownicy, zanim wpiszemy do niego dokument z identyfikatorem.
 */
export function isPreviewMessage(
  event: MessageEvent,
  frameWindow: Window | null,
  frameId: string,
): event is MessageEvent<PreviewMessage & { source: "inf03-preview"; frameId?: string }> {
  if (frameWindow === null || event.source !== frameWindow) return false;
  const data: unknown = event.data;
  if (typeof data !== "object" || data === null) return false;
  const msg = data as { source?: unknown; frameId?: unknown; type?: unknown };
  if (msg.source !== "inf03-preview" || typeof msg.type !== "string") return false;
  return msg.type === "sandbox-ready" || msg.frameId === frameId;
}

// Atrybut sandbox nakłada gospodarz piaskownicy na ramkę wewnętrzną
// (public/sandbox.html) — tam działa kod ucznia z origin null.

/** Strony, które da się wyświetlić w podglądzie (.html oraz .php). */
export function previewablePages(files: readonly ProjectFile[]): string[] {
  return files.filter((f) => f.name.endsWith(".html") || f.name.endsWith(".php")).map((f) => f.name);
}
