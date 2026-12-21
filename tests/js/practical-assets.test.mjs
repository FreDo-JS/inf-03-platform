// Testy jednostkowe obrazów w zadaniach i planszy arkusza:
// - lib/practical/assets.ts (walidacja data URI, podmiana nazw, pliki do wysyłki, skrypt mostka)
// - lib/practical/sheet.ts (rozbiór planszy, punkty, odmiana)
// - lib/practical/validation.ts (obrazy w plikach projektu)
import test from "node:test";
import assert from "node:assert/strict";
import { build as esbuild } from "esbuild";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import vm from "node:vm";

const repo = join(dirname(fileURLToPath(import.meta.url)), "..", "..");

async function loadTs(relPath) {
  const res = await esbuild({
    entryPoints: [join(repo, relPath)],
    bundle: true,
    write: false,
    format: "esm",
    platform: "node",
    alias: { "@": repo },
  });
  return import("data:text/javascript;base64," + Buffer.from(res.outputFiles[0].text).toString("base64"));
}

const assets = await loadTs("lib/practical/assets.ts");
const sheet = await loadTs("lib/practical/sheet.ts");
const validation = await loadTs("lib/practical/validation.ts");

const FOTO = { name: "telefon1.webp", content: "data:image/webp;base64,UklGRgAA" };
const FOTO2 = { name: "telefon2.webp", content: "data:image/webp;base64,UklGRgBB" };
const WIDOK = { name: "widok-okna.webp", content: "data:image/webp;base64,UklGRgCC" };
const HTML = { name: "index.html", content: "<p>a</p>" };

test("obraz: tylko poprawny rastrowy data URI", () => {
  assert.ok(assets.isValidImageContent(FOTO.content));
  for (const zly of [
    "",
    "https://example.com/x.webp",
    "data:image/svg+xml;base64,AAAA",
    "data:text/html;base64,AAAA",
    'data:image/webp;base64,AAAA" onerror="x',
    "data:image/webp;base64," + "A".repeat(200001),
  ]) assert.equal(assets.isValidImageContent(zly), false, zly.slice(0, 40));
});

test("obraz: validateFiles odrzuca podszywanie się pod grafikę", () => {
  assert.equal(validation.validateFiles([HTML, FOTO]).ok, true);
  assert.equal(validation.validateFiles([HTML, { name: "x.png", content: "<script>1</script>" }]).ok, false);
  assert.equal(validation.validateFiles([HTML, { name: "x.svg", content: "data:image/svg+xml;base64,AAAA" }]).ok, false);
});

test("adres pliku: ścieżki względne tak, protokoły nie", () => {
  assert.equal(assets.assetNameFromUrl("./img/telefon1.webp?v=2#a"), "telefon1.webp");
  assert.equal(assets.assetNameFromUrl("telefon1.webp"), "telefon1.webp");
  for (const obcy of ["https://x.pl/telefon1.webp", "//x.pl/telefon1.webp", "data:image/webp;base64,AA", "javascript:1", ""]) {
    assert.equal(assets.assetNameFromUrl(obcy), null, obcy);
  }
});

test("CSS: url() z nazwą obrazu zadania zamienia się na treść, reszta zostaje", () => {
  const mapa = assets.assetMap([FOTO]);
  const css = assets.rewriteCssAssetUrls("a{background:url('telefon1.webp')} b{background:url(inny.png)}", mapa);
  assert.match(css, /url\("data:image\/webp;name=telefon1\.webp;base64,UklGRgAA"\)/);
  assert.match(css, /url\(inny\.png\)/);
});

test("obrazy zadania: zawsze wersja z zadania, a do bazy nie wracają", () => {
  const podmieniony = { ...FOTO, content: "data:image/webp;base64,ZZZZ" };
  const razem = assets.withTaskAssets([HTML, podmieniony], [HTML, FOTO, FOTO2]);
  assert.deepEqual(razem, [HTML, FOTO, FOTO2]);
  assert.deepEqual(assets.withoutTaskAssets(razem, [HTML, FOTO, FOTO2]), [HTML]);
});

test("„Pokaż stronę” pokazuje tylko poprawne pliki widok*", () => {
  const zle = { name: "widok-zly.webp", content: "javascript:alert(1)" };
  assert.deepEqual(assets.previewImages([HTML, FOTO, WIDOK, zle]), [WIDOK]);
  assert.equal(assets.previewImageCaption("widok-innego-wariantu.webp"), "Widok innego wariantu");
});

test("mostek: img.src i setAttribute trafiają na obraz z zadania", () => {
  assert.equal(assets.assetRuntimeScript(new Map()), "");
  class Element {
    atr = {};
    setAttribute(n, v) { this.atr[n.toLowerCase()] = String(v); }
  }
  class HTMLImageElement extends Element {
    get src() { return this.atr.src; }
    set src(v) { this.atr.src = String(v); }
  }
  vm.runInNewContext(assets.assetRuntimeScript(assets.assetMap([FOTO, FOTO2])), { Element, HTMLImageElement });
  const img = new HTMLImageElement();
  img.src = "telefon2.webp";
  assert.match(img.src, /name=telefon2\.webp/);
  img.setAttribute("SRC", "./telefon1.webp");
  assert.match(img.src, /name=telefon1\.webp/);
  img.src = "https://x.pl/telefon2.webp";
  assert.equal(img.src, "https://x.pl/telefon2.webp");
  img.src = "constructor";
  assert.equal(img.src, "constructor");
});

test("mostek: nazwa pliku nie zamknie znacznika script", () => {
  const kod = assets.assetRuntimeScript(new Map([["</script><b>", "data:,"]]));
  assert.ok(!kod.includes("</script>"));
});

test("plansza: zwykły arkusz zostaje tekstem", () => {
  assert.equal(sheet.parseSheetBoard("# Tytuł\n- **W1.** a"), null);
});

test("plansza: części, wymagania, szkic i punkty", () => {
  const p = sheet.parseSheetBoard([
    sheet.BOARD_MARKER,
    "INF.03 | 90 minut",
    "# Witryna",
    "## Grupa",
    "- **W1.** Tytuł `x`",
    "- zwykły punkt",
    "> uwaga",
    "```uklad",
    "góra",
    "lewy | prawy",
    "```",
    "# Styl",
    "- **C12.** Tło",
    "- **C13.** Ramka",
  ].join("\r\n"));
  assert.deepEqual(p.badges, ["INF.03", "90 minut"]);
  assert.deepEqual(p.sections.map((s) => [s.title, s.points]), [["Witryna", 1], ["Styl", 2]]);
  assert.equal(p.points, 3);
  assert.deepEqual(p.sections[0].blocks.map((b) => b.kind), ["group", "item", "item", "note", "layout"]);
  assert.deepEqual(p.sections[0].blocks[4].rows, [["góra"], ["lewy", "prawy"]]);
});

test("plansza: HTML z arkusza pozostaje zwykłym tekstem", () => {
  assert.deepEqual(sheet.parseInline("a `<b>` **c** <img>"), [
    { kind: "text", text: "a " },
    { kind: "code", text: "<b>" },
    { kind: "text", text: " " },
    { kind: "bold", text: "c" },
    { kind: "text", text: " <img>" },
  ]);
});

test("odmiana punktów", () => {
  assert.deepEqual([1, 2, 5, 12, 22, 29, 73].map(sheet.pointsLabel),
    ["1 punkt", "2 punkty", "5 punktów", "12 punktów", "22 punkty", "29 punktów", "73 punkty"]);
});
