// Budowanie dokumentu podglądu pracy ucznia.
//
// Kod ucznia uruchamiamy w <iframe sandbox="allow-scripts allow-forms"> BEZ
// allow-same-origin, przez srcdoc. Dzięki temu skrypt ucznia nie ma dostępu do
// naszego origin: ani do sesji admina, ani do localStorage aplikacji. Jedyny
// kanał komunikacji to postMessage — i traktujemy jego treść jak dane, nie polecenia.
//
// Przed wstawieniem podmieniamy odwołania do plików projektu na treść inline,
// bo iframe nie ma serwera, z którego mógłby pobrać styl.css czy skrypt.js.

import { assetMap, assetNameFromUrl, assetRuntimeScript, isImageFileName, rewriteCssAssetUrls } from "@/lib/practical/assets";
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
    };

/**
 * Dokument-gospodarz piaskownicy (public/sandbox.html). Ma własną, luźną CSP,
 * bo kod ucznia musi wykonywać swoje skrypty inline — aplikacja ma politykę
 * z nonce i nie dopuszcza inline'u. Do tego dokumentu wpisujemy pracę ucznia
 * przez postMessage na własny origin.
 */
export const SANDBOX_URL = "/sandbox.html";

/** Generuje kryptograficznie losowy nonce / token (bez użycia Node-only API). */
function generateNonce(): string {
  if (typeof crypto !== "undefined" && typeof crypto.getRandomValues === "function") {
    const buf = new Uint8Array(16);
    crypto.getRandomValues(buf);
    return Array.from(buf, (b) => b.toString(16).padStart(2, "0")).join("");
  }
  return `${Math.random().toString(36).slice(2)}${Date.now().toString(36)}`;
}

/** Zabezpiecza treść <style> przed wcześniejszym zamknięciem znacznika (</style><script>). */
export function escapeStyleContent(css: string): string {
  return css.replace(/<\/(style)/gi, "<\\/$1");
}

/** Zabezpiecza treść <script> przed zamknięciem znacznika (</script>) i komentarzem HTML (<!--). */
export function escapeScriptContent(js: string): string {
  return js.replace(/<\/(script)/gi, "<\\/$1").replace(/<!--/g, "<\\!--");
}

/** Sprawdza, czy źródłowy HTML ucznia rzeczywiście zaczyna się od deklaracji <!DOCTYPE html>. */
export function hasRawHtmlDoctype(rawHtml: string): boolean {
  return /^\s*(?:\uFEFF)?(?:<!--[\s\S]*?-->\s*)*<!DOCTYPE\s+html(?:\s+[^>]*)?>/i.test(rawHtml);
}

/** Sprawdza, czy wartość atrybutu URL używa niebezpiecznego schematu (javascript:, vbscript:, data:text/html). */
export function isDangerousUrl(value: string): boolean {
  // Usuwamy znaki sterujące i białe znaki, którymi przeglądarki potrafią przełamać prosty regex
  const normalized = value.replace(/[\u0000-\u0020]+/g, "").toLowerCase();
  return (
    normalized.startsWith("javascript:") ||
    normalized.startsWith("vbscript:") ||
    normalized.startsWith("data:text/html") ||
    normalized.startsWith("data:application/xhtml")
  );
}

const URL_ATTRS = new Set(["href", "src", "action", "formaction", "xlink:href", "poster"]);

/** Wysyła zbudowany dokument do gospodarza piaskownicy (wyłącznie na własny origin). */
export function writeToSandbox(
  frame: HTMLIFrameElement | null,
  html: string,
  options?: { initToken?: string; port?: MessagePort },
): void {
  const targetOrigin = typeof window !== "undefined" ? window.location.origin : "*";
  const payload = {
    source: "inf03-host",
    type: "sandbox-write",
    html,
    ...(options?.initToken ? { initToken: options.initToken } : {}),
  };
  if (options?.port) {
    frame?.contentWindow?.postMessage(payload, targetOrigin, [options.port]);
  } else {
    frame?.contentWindow?.postMessage(payload, targetOrigin);
  }
}

/** Skrypt mostka wstrzykiwany jako PIERWSZY element <head> — przed kodem ucznia. */
function bridgeScript(frameId: string, enableFormBridge: boolean, currentPage: string, assetScript = ""): string {
  return `
(function () {
  var cs = document.currentScript;
  if (cs && cs.parentNode) cs.parentNode.removeChild(cs);${assetScript}
  var FRAME_ID = ${JSON.stringify(frameId)};
  var FORM_BRIDGE = ${JSON.stringify(enableFormBridge)};
  var CURRENT_PAGE = ${JSON.stringify(currentPage)};
  var parentPost = window.parent && window.parent.postMessage ? window.parent.postMessage.bind(window.parent) : null;
  function post(msg) {
    if (!parentPost) return;
    try { parentPost(Object.assign({ source: "inf03-preview", frameId: FRAME_ID }, msg), "*"); } catch (e) {}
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
  // kliknięcie linku: pliki projektu przełączają podgląd, zewnętrzne linki blokujemy (anty-phishing)
  document.addEventListener("click", function (e) {
    var el = e.target;
    while (el && el.nodeType === 1 && el.tagName !== "A") el = el.parentElement;
    if (!el || el.nodeType !== 1) return;
    if (el.hasAttribute("data-inf03-page")) {
      e.preventDefault();
      post({
        type: "navigate",
        page: el.getAttribute("data-inf03-page"),
        query: el.getAttribute("data-inf03-query") || "",
      });
      return;
    }
    var href = (el.getAttribute("href") || "").trim();
    if (href && !href.startsWith("#")) {
      e.preventDefault();
      post({ type: "console", level: "info", text: "Zewnętrzny link zablokowany w podglądzie: " + href.slice(0, 120) });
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
        if (typeof val === "string" && fields.length < 200) fields.push([String(key), val]);
      });
      var sub = e.submitter;
      if (sub && sub.name && fields.length < 200) {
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

export type BuildResult = { html: string; missing: string[]; hasRawDoctype: boolean };

/**
 * Składa kompletny dokument HTML dla iframe: podmienia <link>, <script src>
 * i linki do innych stron projektu, dokleja mostek konsoli, a w trybie testów
 * także skrypt sprawdzający i izolację CSP.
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
    /** Opcjonalny DOMParser (ułatwia testy jednostkowe w Node bez przeglądarki). */
    domParser?: { parseFromString(str: string, type: DOMParserSupportedType): Document };
  },
): BuildResult {
  const pageFile = byName(files, page);
  const missing: string[] = [];

  if (!pageFile && options.overrideHtml === undefined) {
    return {
      html: `<!DOCTYPE html><html lang="pl"><body style="font-family:sans-serif;padding:1rem">Brak pliku ${escapeHtml(page)}</body></html>`,
      missing: [page],
      hasRawDoctype: false,
    };
  }

  const rawHtml = options.overrideHtml ?? pageFile?.content ?? "";
  const hasRawDoctype = hasRawHtmlDoctype(rawHtml);

  const parser =
    options.domParser ?? (typeof DOMParser !== "undefined" ? new DOMParser() : null);
  if (!parser) {
    return { html: rawHtml, missing, hasRawDoctype };
  }

  const doc = parser.parseFromString(rawHtml || "<!DOCTYPE html><html><body></body></html>", "text/html");

  // Zawsze usuwamy <base> i <meta http-equiv="refresh"> (anty-phishing i brak przejmowania względnych adresów)
  doc.querySelectorAll("base").forEach((el) => el.remove());
  doc.querySelectorAll("meta[http-equiv]").forEach((meta) => {
    const val = (meta.getAttribute("http-equiv") ?? "").trim().toLowerCase();
    if (options.disableStudentScripts === true || val === "refresh" || val === "set-cookie" || val === "content-security-policy") {
      meta.remove();
    }
  });

  // <link rel="stylesheet" href="styl.css"> → <style>…</style> (z ucieczką </style>)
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
    style.textContent = escapeStyleContent(file.content);
    link.replaceWith(style);
  });

  // Obrazy zadania (telefon1.webp…) → treść data URI z parametrem name=<plik>
  const assets = assetMap(files);

  // Uciekamy </style> także w osadzonych znacznikach <style> ucznia; url(obraz) → data URI
  doc.querySelectorAll("style").forEach((style) => {
    if (style.textContent) {
      style.textContent = escapeStyleContent(rewriteCssAssetUrls(style.textContent, assets));
    }
  });

  if (assets.size > 0) {
    doc.querySelectorAll("[style]").forEach((el) => {
      const css = el.getAttribute("style") ?? "";
      const next = rewriteCssAssetUrls(css, assets);
      if (next !== css) el.setAttribute("style", next);
    });
    doc.querySelectorAll("img[src], source[src], input[src]").forEach((el) => {
      const name = assetNameFromUrl(el.getAttribute("src") ?? "");
      const uri = name ? assets.get(name) : undefined;
      if (uri) el.setAttribute("src", uri);
    });
    doc.querySelectorAll("video[poster]").forEach((el) => {
      const name = assetNameFromUrl(el.getAttribute("poster") ?? "");
      const uri = name ? assets.get(name) : undefined;
      if (uri) el.setAttribute("poster", uri);
    });
  }

  let strictCspNonce: string | null = null;

  if (options.disableStudentScripts === true) {
    // Sprawdzanie testów strukturalnych bez JS ucznia:
    // 1. usuwamy <script>, zagnieżdżone ramki, obiekty i osadzenia,
    // 2. opróżniamy wszystkie atrybuty zdarzeń on* (kod znika, ale sam atrybut zostaje, żeby test
    //    „element ma onclick” dalej działał) i usuwamy niebezpieczne URL-e (javascript:, vbscript:, data:text/html),
    // 3. nakładamy <meta http-equiv="Content-Security-Policy"> z losowym nonce wyłącznie dla naszego skryptu.
    doc.querySelectorAll("script, iframe, object, embed, applet").forEach((el) => el.remove());
    doc.querySelectorAll("*").forEach((el) => {
      const attrs = Array.from(el.attributes);
      for (const attr of attrs) {
        const lower = attr.name.toLowerCase();
        if (lower === "srcdoc" || (lower.startsWith("on") && attr.value.trim() === "")) {
          el.removeAttribute(attr.name);
        } else if (lower.startsWith("on")) {
          el.setAttribute(attr.name, "");
        } else if (URL_ATTRS.has(lower) && isDangerousUrl(attr.value)) {
          el.removeAttribute(attr.name);
        }
      }
    });
    strictCspNonce = generateNonce();
  } else {
    // <script src="skrypt.js"> → <script>…</script> (z ucieczką </script> i <!--)
    doc.querySelectorAll("script[src]").forEach((script) => {
      const name = baseName(script.getAttribute("src") ?? "");
      const file = byName(files, name);
      if (!file) {
        if (name) missing.push(name);
        return;
      }
      const inline = doc.createElement("script");
      inline.setAttribute("data-inf03-file", name);
      inline.textContent = escapeScriptContent(file.content);
      script.replaceWith(inline);
    });
    // Uciekamy </script> i <!-- także w skryptach inline ucznia
    doc.querySelectorAll("script").forEach((script) => {
      if (script.textContent) {
        script.textContent = escapeScriptContent(script.textContent);
      }
    });
  }

  // linki do innych stron projektu — przełączają podgląd zamiast wychodzić z aplikacji
  doc.querySelectorAll("a[href]").forEach((a) => {
    const href = (a.getAttribute("href") ?? "").trim();
    if (!href) return;
    if (isDangerousUrl(href)) {
      a.removeAttribute("href");
      return;
    }
    if (/^(https?:|mailto:|tel:|#|\/\/)/i.test(href)) {
      if (/^(https?:|\/\/)/i.test(href)) {
        a.setAttribute("rel", "noopener noreferrer");
      }
      return;
    }
    const { pathName, query } = splitHrefQuery(href);
    const target = pathName === "" && query !== "" ? page : pathName;
    if (byName(files, target) && !isImageFileName(target)) {
      a.setAttribute("data-inf03-page", target);
      if (query) a.setAttribute("data-inf03-query", query);
      a.setAttribute("href", "#");
    }
  });

  // formularze: blokujemy niebezpieczne action i w trybie PHP rozwiązujemy cel do pliku projektu
  doc.querySelectorAll("form").forEach((form) => {
    const rawAction = (form.getAttribute("action") ?? "").trim();
    if (rawAction && isDangerousUrl(rawAction)) {
      form.removeAttribute("action");
    }
    if (options.enableFormBridge !== true) return;
    if (!rawAction || rawAction === "#" || rawAction.startsWith("?")) {
      form.setAttribute("data-inf03-action", page);
      if (rawAction.startsWith("?")) {
        form.setAttribute("data-inf03-query", rawAction.slice(1));
      }
      return;
    }
    if (/^(https?:|mailto:|tel:|javascript:|\/\/)/i.test(rawAction)) return;
    const { pathName, query } = splitHrefQuery(rawAction);
    const target = pathName || page;
    form.setAttribute("data-inf03-action", target);
    if (query) form.setAttribute("data-inf03-query", query);
  });

  // Kolejność w <head> ma znaczenie: najpierw ewentualna <meta CSP>, potem nasz skrypt
  // sprawdzający / mostek, na końcu React z rejestrem modułów.
  const head = doc.head ?? doc.createElement("head");
  if (!doc.head) doc.documentElement.prepend(head);

  const wstepne = [
    bridgeScript(options.frameId, options.enableFormBridge === true, page, assetRuntimeScript(assets)),
    options.extraScript,
    options.preludeScript,
  ]
    .filter((src): src is string => typeof src === "string" && src !== "")
    .reverse(); // prepend odwraca kolejność
  for (const src of wstepne) {
    const el = doc.createElement("script");
    if (strictCspNonce) el.setAttribute("nonce", strictCspNonce);
    el.textContent = src;
    head.prepend(el);
  }

  if (strictCspNonce) {
    const cspMeta = doc.createElement("meta");
    cspMeta.setAttribute("http-equiv", "Content-Security-Policy");
    cspMeta.setAttribute("content", `script-src 'nonce-${strictCspNonce}'; object-src 'none'; base-uri 'none'`);
    head.prepend(cspMeta);
  }

  return {
    html: `<!DOCTYPE html>\n${doc.documentElement.outerHTML}`,
    missing: [...new Set(missing)],
    hasRawDoctype,
  };
}

export function escapeHtml(value: string): string {
  return value.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c] ?? c);
}

/**
 * Sprawdza, czy wiadomość faktycznie przyszła z naszego iframe podglądu (i z naszego origin).
 * Treść wiadomości to dane od kodu ucznia — nigdy ich nie wykonujemy.
 */
export function isPreviewMessage(
  event: MessageEvent,
  frameWindow: Window | null,
  frameId: string,
): event is MessageEvent<PreviewMessage & { source: "inf03-preview"; frameId?: string }> {
  if (frameWindow === null || event.source !== frameWindow) return false;
  if (typeof window !== "undefined" && event.origin !== window.location.origin) return false;
  const data: unknown = event.data;
  if (typeof data !== "object" || data === null) return false;
  const msg = data as { source?: unknown; frameId?: unknown; type?: unknown };
  if (msg.source !== "inf03-preview" || typeof msg.type !== "string") return false;
  if (msg.type === "test-result") return false;
  return msg.type === "sandbox-ready" || msg.frameId === frameId;
}

/** Strony, które da się wyświetlić w podglądzie (.html oraz .php). */
export function previewablePages(files: readonly ProjectFile[]): string[] {
  return files.filter((f) => f.name.endsWith(".html") || f.name.endsWith(".php")).map((f) => f.name);
}

/** Pliki, które uczeń edytuje w edytorze kodu (obrazy pokazujemy osobno). */
export function editableFiles(files: readonly ProjectFile[]): ProjectFile[] {
  return files.filter((f) => !isImageFileName(f.name));
}
