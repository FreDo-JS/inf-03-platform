/**
 * Generator skryptu sprawdzającego wstrzykiwanego do iframe z pracą ucznia.
 *
 * Utwardzenie integralności:
 * 1. Skrypt uruchamia się w <head> PRZED jakimkolwiek kodem ucznia i natychmiast
 *    usuwa swój własny węzeł <script> z DOM (document.currentScript.remove()),
 *    więc kod ucznia nie odczyta jednorazowego tokenu startowego ani kodu runnera.
 * 2. Zapisuje czyste referencje do natywnych API przeglądarki (Promise, setTimeout,
 *    RegExp, postMessage, MessagePort, DOM) w prywatnym domknięciu przed kodem ucznia.
 * 3. Komunikacja z silnikiem oceniania odbywa się wyłącznie po prywatnym MessageChannel
 *    przekazanym jednorazowo przez sandbox.html — kod ucznia nie widzi obiektu `test`
 *    w window.onmessage ani nie ma dostępu do portu, którym wraca wynik.
 * 4. `html_lang_doctype` sprawdza faktyczną obecność `<!DOCTYPE html>` w kodzie ucznia
 *    (przekazaną w domknięciu), a `normalizeCss` izoluje próbkę w zamkniętym Shadow DOM,
 *    więc reguły `div { ... }` lub `* { ... }` ucznia nie fałszują `css_computed`.
 */
export function buildRunnerScript(options: { initToken: string; hasRawDoctype: boolean }): string {
  const initTokenJson = JSON.stringify(options.initToken);
  const hasRawDoctypeJson = JSON.stringify(options.hasRawDoctype);

  return `
(function () {
  var D = document;
  var cs = D.currentScript;
  if (cs && cs.parentNode) cs.parentNode.removeChild(cs);

  var INIT_TOKEN = ${initTokenJson};
  var HAS_RAW_DOCTYPE = ${hasRawDoctypeJson};
  var parentWin = window.parent;

  // Komplet czystych referencji API zapisanych przed uruchomieniem kodu ucznia
  var NativePromise = Promise;
  var promiseThen = Promise.prototype.then;
  var promiseCatch = Promise.prototype.catch;
  var NativeRegExp = RegExp;
  var regExpTest = RegExp.prototype.test;
  var NativeEvent = Event;
  var NativeString = String;
  var NativeNumber = Number;
  var fnCall = Function.prototype.call;
  var arraySlice = Array.prototype.slice;
  var arrayFilter = Array.prototype.filter;
  var arrayForEach = Array.prototype.forEach;
  var arrayJoin = Array.prototype.join;
  var arrayPush = Array.prototype.push;
  var objectCreate = Object.create;
  var getOwnPropDesc = Object.getOwnPropertyDescriptor;
  var setTimeoutFn = window.setTimeout.bind(window);
  var addListenerWin = window.addEventListener.bind(window);
  var removeListenerWin = window.removeEventListener.bind(window);
  var addListenerDoc = D.addEventListener.bind(D);
  var parentPostMessage = parentWin && parentWin.postMessage ? parentWin.postMessage.bind(parentWin) : null;
  var portPostMessage = typeof MessagePort !== "undefined" ? MessagePort.prototype.postMessage : null;
  var portStart = typeof MessagePort !== "undefined" ? MessagePort.prototype.start : null;

  var pristine = {
    qsa: Document.prototype.querySelectorAll,
    qs: Document.prototype.querySelector,
    createEl: Document.prototype.createElement,
    gcs: window.getComputedStyle.bind(window),
    attr: Element.prototype.getAttribute,
    closest: Element.prototype.closest,
    remove: Element.prototype.remove,
    appendChild: Node.prototype.appendChild,
    dispatchEvent: EventTarget.prototype.dispatchEvent,
    click: HTMLElement.prototype.click,
    attachShadow: HTMLElement.prototype.attachShadow,
    setCssProp: CSSStyleDeclaration.prototype.setProperty,
    getCssProp: CSSStyleDeclaration.prototype.getPropertyValue,
    inputValSet: (getOwnPropDesc(HTMLInputElement.prototype, "value") || {}).set,
    textareaValSet: (getOwnPropDesc(HTMLTextAreaElement.prototype, "value") || {}).set,
    selectValSet: (getOwnPropDesc(HTMLSelectElement.prototype, "value") || {}).set,
    now: Date.now
  };

  // Błędy skryptów zbieramy od pierwszej chwili — ten skrypt wchodzi przed kodem ucznia
  var jsErrors = [];
  addListenerWin("error", function (e) {
    arrayPush.call(jsErrors, e && e.message ? NativeString(e.message) : "Błąd skryptu");
  });
  addListenerWin("unhandledrejection", function (e) {
    var r = e && e.reason;
    arrayPush.call(jsErrors, "Nieobsłużony błąd Promise: " + (r && r.message ? r.message : NativeString(r)));
  });

  function all(sel) {
    try { return arraySlice.call(fnCall.call(pristine.qsa, D, sel)); } catch (e) { return null; }
  }
  function one(sel) { var l = all(sel); return l && l.length ? l[0] : null; }
  function text(el) { return NativeString(el.textContent || "").replace(/\\s+/g, " ").trim(); }

  function matches(actual, mode, expected, ignoreCase) {
    var a = actual == null ? "" : NativeString(actual);
    var b = expected == null ? "" : NativeString(expected);
    if (mode === "regex") {
      try {
        var re = new NativeRegExp(b, ignoreCase ? "i" : "");
        return fnCall.call(regExpTest, re, a);
      } catch (e) { return false; }
    }
    if (ignoreCase) { a = a.toLowerCase(); b = b.toLowerCase(); }
    if (mode === "contains") return a.indexOf(b) !== -1;
    return a === b;
  }

  // Normalizacja wartości CSS w izolowanym, zamkniętym Shadow DOM:
  // reguły ucznia typu "div { ... }" lub "* { ... }" nie wpływają na próbkę.
  function normalizeCss(prop, value) {
    var host = fnCall.call(pristine.createEl, D, "tebby-css-probe");
    host.style.cssText = "all:initial !important;position:fixed !important;left:-9999px !important;top:-9999px !important;width:100px !important;font-size:16px !important;display:block !important;";
    var probe = host;
    if (typeof pristine.attachShadow === "function") {
      try {
        var shadow = fnCall.call(pristine.attachShadow, host, { mode: "closed" });
        var inner = fnCall.call(pristine.createEl, D, "div");
        inner.style.cssText = "all:initial;width:100px;font-size:16px;display:block;";
        fnCall.call(pristine.appendChild, shadow, inner);
        probe = inner;
      } catch (e) {}
    }
    try { fnCall.call(pristine.setCssProp, probe.style, prop, value); } catch (e) {}
    var mount = D.body || D.documentElement;
    if (mount) fnCall.call(pristine.appendChild, mount, host);
    var computed = "";
    try { computed = fnCall.call(pristine.getCssProp, pristine.gcs(probe), prop).trim(); } catch (e) {}
    try { fnCall.call(pristine.remove, host); } catch (e) {}
    return computed || NativeString(value).trim();
  }

  function sleep(ms) {
    return new NativePromise(function (r) {
      setTimeoutFn(r, Math.min(2000, Math.max(0, ms || 0)));
    });
  }

  async function settleReact() {
    var deadline = pristine.now() + 1200;
    while (pristine.now() < deadline) {
      var root = one("#root") || one("[data-root]") || D.body;
      if (root && root.children && root.children.length > 0) break;
      await sleep(25);
    }
    await sleep(40);
  }

  function setValue(el, value) {
    if (el instanceof HTMLTextAreaElement && pristine.textareaValSet) {
      fnCall.call(pristine.textareaValSet, el, value);
    } else if (el instanceof HTMLSelectElement && pristine.selectValSet) {
      fnCall.call(pristine.selectValSet, el, value);
    } else if (pristine.inputValSet) {
      fnCall.call(pristine.inputValSet, el, value);
    } else {
      el.value = value;
    }
    fnCall.call(pristine.dispatchEvent, el, new NativeEvent("input", { bubbles: true }));
    fnCall.call(pristine.dispatchEvent, el, new NativeEvent("change", { bubbles: true }));
  }

  function checkExpect(exp) {
    var el = one(exp.selector);
    if (!el) return { passed: false, message: "Nie znaleziono elementu „" + exp.selector + "” po wykonaniu kroków." };
    if (exp.mode === "exists") return { passed: true, message: "Element „" + exp.selector + "” pojawił się." };
    if (exp.mode === "attribute") {
      var got = fnCall.call(pristine.attr, el, exp.attribute);
      return {
        passed: matches(got, "equals", exp.value, exp.ignoreCase),
        message: "Atrybut " + exp.attribute + ": oczekiwano „" + exp.value + "”, znaleziono „" + (got == null ? "brak" : got) + "”."
      };
    }
    var got2 = text(el);
    return {
      passed: matches(got2, exp.mode, exp.value, exp.ignoreCase),
      message: "Tekst elementu „" + exp.selector + "”: oczekiwano „" + exp.value + "”, znaleziono „" + got2 + "”."
    };
  }

  async function runTest(test, runtime) {
    if (runtime === "react") await settleReact();
    switch (test.type) {
      case "selector_count": {
        var els = all(test.selector);
        if (els === null) return { passed: false, message: "Nieprawidłowy selektor CSS: " + test.selector };
        var n = els.length;
        var okMin = test.min === undefined || test.min === null || n >= test.min;
        var okMax = test.max === undefined || test.max === null || n <= test.max;
        var want = test.min !== undefined && test.min !== null && test.max !== undefined && test.max !== null && test.min === test.max
          ? "dokładnie " + test.min
          : (test.min !== undefined && test.min !== null ? "min. " + test.min : "") +
            (test.max !== undefined && test.max !== null ? (test.min !== undefined && test.min !== null ? ", " : "") + "maks. " + test.max : "");
        return { passed: okMin && okMax, message: "Elementy „" + test.selector + "”: oczekiwano " + want + ", znaleziono " + n + "." };
      }
      case "selector_text": {
        var el = one(test.selector);
        if (!el) return { passed: false, message: "Nie znaleziono elementu „" + test.selector + "”." };
        var got = text(el);
        return {
          passed: matches(got, test.mode, test.value, test.ignoreCase),
          message: "Tekst „" + test.selector + "”: oczekiwano „" + test.value + "”, znaleziono „" + got + "”."
        };
      }
      case "selector_attribute": {
        var el2 = one(test.selector);
        if (!el2) return { passed: false, message: "Nie znaleziono elementu „" + test.selector + "”." };
        var got2 = fnCall.call(pristine.attr, el2, test.attribute);
        return {
          passed: got2 !== null && matches(got2, test.mode, test.value, test.ignoreCase),
          message: "Atrybut " + test.attribute + " elementu „" + test.selector + "”: oczekiwano „" + test.value +
            "”, znaleziono „" + (got2 === null ? "brak atrybutu" : got2) + "”."
        };
      }
      case "css_computed": {
        var el3 = one(test.selector);
        if (!el3) return { passed: false, message: "Nie znaleziono elementu „" + test.selector + "”." };
        var actual = "";
        try { actual = fnCall.call(pristine.getCssProp, pristine.gcs(el3), test.property).trim(); } catch (e) {}
        var expected = normalizeCss(test.property, test.expected);
        return {
          passed: actual === expected || actual === NativeString(test.expected).trim(),
          message: "Styl " + test.property + " dla „" + test.selector + "”: oczekiwano „" + expected + "”, obliczono „" + (actual || "brak") + "”."
        };
      }
      case "html_lang_doctype": {
        var hasDoctype = HAS_RAW_DOCTYPE === true;
        var lang = NativeString(fnCall.call(pristine.attr, D.documentElement, "lang") || "").toLowerCase();
        var wantLang = NativeString(test.lang || "").toLowerCase();
        var langOk = wantLang === "" ? lang.length > 0 : lang.indexOf(wantLang) === 0;
        return {
          passed: hasDoctype && langOk,
          message: (hasDoctype ? "Deklaracja <!DOCTYPE html> jest. " : "Brak deklaracji <!DOCTYPE html>. ") +
            (langOk ? "Atrybut lang: „" + lang + "”." : "Atrybut lang: oczekiwano „" + (wantLang || "dowolny") + "”, znaleziono „" + (lang || "brak") + "”.")
        };
      }
      case "images_alt": {
        var imgs = all("img") || [];
        var minImg = test.min == null ? 1 : test.min;
        var noAlt = arrayFilter.call(imgs, function (im) {
          var a = fnCall.call(pristine.attr, im, "alt");
          return a === null || a.trim() === "";
        });
        return {
          passed: imgs.length >= minImg && noAlt.length === 0,
          message: "Obrazki: " + imgs.length + " (min. " + minImg + "), bez opisu alt: " + noAlt.length + "."
        };
      }
      case "form_labels": {
        var skip = objectCreate(null);
        skip.hidden = 1; skip.submit = 1; skip.button = 1; skip.reset = 1; skip.image = 1;
        var controls = arrayFilter.call(all("input, select, textarea") || [], function (c) {
          return !(c.tagName === "INPUT" && skip[NativeString(fnCall.call(pristine.attr, c, "type") || "text").toLowerCase()]);
        });
        var labelFor = objectCreate(null);
        arrayForEach.call(all("label[for]") || [], function (l) {
          var f = fnCall.call(pristine.attr, l, "for");
          if (f) labelFor[f] = true;
        });
        var minCtl = test.min == null ? 1 : test.min;
        var unlabeled = arrayFilter.call(controls, function (c) {
          var aria = NativeString(fnCall.call(pristine.attr, c, "aria-label") || "").trim();
          var id = fnCall.call(pristine.attr, c, "id");
          return !(aria || fnCall.call(pristine.attr, c, "aria-labelledby") || (id && labelFor[id]) || fnCall.call(pristine.closest, c, "label"));
        });
        return {
          passed: controls.length >= minCtl && unlabeled.length === 0,
          message: "Pola formularza: " + controls.length + " (min. " + minCtl + "), bez etykiety: " + unlabeled.length + "."
        };
      }
      case "heading_structure": {
        var hs = all("h1, h2, h3, h4, h5, h6") || [];
        var h1s = arrayFilter.call(hs, function (h) { return h.tagName === "H1"; }).length;
        var prev = 0, skipped = false;
        arrayForEach.call(hs, function (h) {
          var lvl = NativeNumber(h.tagName.charAt(1));
          if (lvl > prev + 1) skipped = true;
          prev = lvl;
        });
        return {
          passed: h1s === 1 && !skipped,
          message: "Nagłówki h1: " + h1s + " (ma być 1). " + (skipped ? "Są przeskoki poziomów (np. h2 → h4)." : "Poziomy nagłówków są po kolei.")
        };
      }
      case "css_media": {
        var count = 0;
        var widthRe = new NativeRegExp("width", "i");
        function walk(rules) {
          for (var r = 0; r < rules.length; r++) {
            var rule = rules[r];
            if (rule.type === 4) {
              var cond = NativeString(rule.conditionText || (rule.media && rule.media.mediaText) || "");
              if (fnCall.call(regExpTest, widthRe, cond)) count++;
            }
            if (rule.cssRules) walk(rule.cssRules);
          }
        }
        for (var s = 0; s < D.styleSheets.length; s++) {
          try { walk(D.styleSheets[s].cssRules); } catch (e) {}
        }
        var minMq = test.min == null ? 1 : test.min;
        return { passed: count >= minMq, message: "Reguły @media z warunkiem szerokości: " + count + " (min. " + minMq + ")." };
      }
      case "links_valid": {
        var external = new NativeRegExp("^(https?:|mailto:|tel:|#|javascript:)", "i");
        var anchors = all("a[href]") || [];
        var okLinks = 0, broken = [];
        arrayForEach.call(anchors, function (a) {
          if (fnCall.call(pristine.attr, a, "data-inf03-page")) { okLinks++; return; }
          var href = NativeString(fnCall.call(pristine.attr, a, "href") || "").trim();
          if (href && !fnCall.call(regExpTest, external, href)) arrayPush.call(broken, href);
        });
        var minLinks = test.min == null ? 1 : test.min;
        return {
          passed: okLinks >= minLinks && broken.length === 0,
          message: "Linki do plików projektu: " + okLinks + " (min. " + minLinks + "), prowadzących donikąd: " + broken.length +
            (broken.length ? " (" + arrayJoin.call(arraySlice.call(broken, 0, 3), ", ") + ")" : "") + "."
        };
      }
      case "no_js_errors": {
        await sleep(300);
        return {
          passed: jsErrors.length === 0,
          message: jsErrors.length === 0 ? "Strona wczytała się bez błędów JavaScript." : "Błędy JavaScript (" + jsErrors.length + "): " + jsErrors[0]
        };
      }
      case "interaction": {
        for (var i = 0; i < test.steps.length; i++) {
          var step = test.steps[i];
          if (step.action === "wait") { await sleep(step.ms); continue; }
          var target = one(step.selector);
          if (!target) return { passed: false, message: "Krok " + (i + 1) + ": nie znaleziono „" + step.selector + "”." };
          if (step.action === "click") fnCall.call(pristine.click, target);
          else setValue(target, step.value);
          await sleep(30);
        }
        await sleep(60);
        return checkExpect(test.expect);
      }
      default:
        return { passed: false, message: "Nieobsługiwany typ testu: " + test.type };
    }
  }

  // Prywatny kanał MessageChannel przekazany jednorazowo z sandbox.html
  var boundPort = null;
  var domReady = D.readyState !== "loading";
  var readySent = false;
  var ranOnce = false;

  function sendOverPort(msg) {
    if (!boundPort || !portPostMessage) return;
    try { fnCall.call(portPostMessage, boundPort, msg); } catch (e) {}
  }

  function maybeSignalReady() {
    if (readySent || !boundPort || !domReady) return;
    readySent = true;
    sendOverPort({ type: "runner-ready" });
  }

  if (!domReady) {
    addListenerDoc("DOMContentLoaded", function () {
      domReady = true;
      maybeSignalReady();
    });
  }

  function onPortMessage(event) {
    var data = event && event.data;
    if (!data || data.type !== "run-test" || ranOnce) return;
    ranOnce = true;
    var test = data.test;
    var p = new NativePromise(function (resolve) { resolve(); });
    var p2 = fnCall.call(promiseThen, p, function () { return runTest(test, data.runtime); });
    var p3 = fnCall.call(promiseCatch, p2, function (e) {
      return { passed: false, message: "Błąd podczas sprawdzania: " + (e && e.message ? e.message : NativeString(e)) };
    });
    fnCall.call(promiseThen, p3, function (result) {
      sendOverPort({
        type: "test-result",
        payload: { id: test.id, passed: !!(result && result.passed), message: NativeString((result && result.message) || "") }
      });
    });
  }

  function onBind(event) {
    if (event.source !== parentWin) return;
    var data = event.data;
    if (!data || data.source !== "inf03-runner-bind" || data.token !== INIT_TOKEN) return;
    if (!event.ports || !event.ports[0]) return;
    removeListenerWin("message", onBind);
    boundPort = event.ports[0];
    boundPort.onmessage = onPortMessage;
    if (portStart) {
      try { fnCall.call(portStart, boundPort); } catch (e) {}
    }
    maybeSignalReady();
  }

  addListenerWin("message", onBind);
  if (parentPostMessage) {
    try { parentPostMessage({ source: "inf03-runner-boot", token: INIT_TOKEN }, "*"); } catch (e) {}
  }
})();
`;
}
