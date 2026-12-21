// Wyszukiwarka teorii: składanie znaków, odmiana, czyszczenie Markdownu, kolejność i fragmenty (lib/teoria/szukaj.ts).
import test from "node:test";
import assert from "node:assert/strict";
import { build as esbuild } from "esbuild";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const repo = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const res = await esbuild({ entryPoints: [join(repo, "lib/teoria/szukaj.ts")], bundle: true, write: false, format: "esm", platform: "node" });
const S = await import("data:text/javascript;base64," + Buffer.from(res.outputFiles[0].text).toString("base64"));

const nota = (id, tytul, tresc, reszta = {}) => ({ id, tytul, dzial: "Dział", kwalifikacja: "inf03", tresc, ...reszta });
const ids = (w) => w.trafienia.map((t) => t.id);
const podkreslone = (tekst, q) => S.dopasowania(tekst, q).map(([a, b]) => tekst.slice(a, b));

test("uproszczenie nie zmienia długości, więc pozycje pasują do oryginału", () => {
  for (const s of ["Zażółć gęślą jaźń", "ŁÓDŹ İstanbul ẞ ß", "emoji 👍 i\u00a0twarda\tspacja\n", "ﬁ Ǆ Σς"]) {
    assert.equal(S.uprosc(s).length, s.length, s);
  }
  assert.equal(S.uprosc("Pętla ŻÓŁĆ"), "petla zolc");
});

test("polskie znaki, wielkość liter i odmiana nie mają znaczenia", () => {
  assert.deepEqual(podkreslone("Pętle: pętla for i dwie pętli", "petla"), ["Pętle", "pętla", "pętli"]);
  assert.deepEqual(podkreslone("Pętla i PĘTLE", "PĘTLA"), ["Pętla", "PĘTLE"]);
  assert.deepEqual(podkreslone("INNER JOIN, left join", "Join"), ["JOIN", "join"]);
  // początek wyrazu, nie środek
  assert.deepEqual(podkreslone("format for before", "for"), ["for"]);
  assert.deepEqual(podkreslone("format, before", "for"), ["for"]);
});

test("symbole z kodu szukają się dosłownie", () => {
  for (const s of ["$_POST", "<br>", "z-index", "C++", "@media", "#id", "SELECT *", "&&", "::before", "http://", "margin:"]) {
    const t = `przed ${s} po`;
    assert.ok(S.dopasowania(t, s).length > 0, s);
  }
  assert.deepEqual(podkreslone("a.*b [x](y) (z", "(z"), ["(z"]);
  assert.deepEqual(S.slowa("jak działa „JOIN”?"), ["dziala", "join"]);
  assert.deepEqual(S.slowa("na"), ["na"]);
});

test("podkreślenia rosną i nie nachodzą na siebie", () => {
  const z = S.dopasowania("join joinami left join", "join joinami left join jo");
  z.forEach(([a, b], i) => assert.ok(a < b && (i === 0 || a >= z[i - 1][1])));
  assert.ok(z.length > 0);
});

test("Markdown znika, kod zostaje", () => {
  const md = [
    "Wstęp **ważny** i *kursywa* z [linkiem](https://x.pl).",
    "",
    "![Animacja](#wizualizacja-x)",
    "",
    "## Zapis `SELECT`",
    "",
    "> - punkt `SELECT * FROM a` i 2 * 3 * 4",
    "",
    "| Kol | Opis |",
    "|---|:--:|",
    "| `a \\| b` | **tak** |",
    "",
    "```sql",
    "# to nie nagłówek",
    "SELECT * FROM t WHERE a*b*c;",
    "```",
    "1. pierwszy",
  ].join("\r\n");
  const s = S.sekcjeNotatki(md);
  assert.deepEqual(s.map((x) => x.naglowek), ["", "Zapis SELECT"]);
  assert.equal(s[0].tekst, "Wstęp ważny i kursywa z linkiem.");
  assert.equal(
    s[1].tekst,
    "punkt SELECT * FROM a i 2 * 3 * 4 Kol · Opis a | b · tak # to nie nagłówek SELECT * FROM t WHERE a*b*c; pierwszy",
  );
  assert.deepEqual(S.sekcjeNotatki(""), []);
});

test("tytuł przed nagłówkiem, nagłówek przed treścią", () => {
  const i = S.zbudujIndeks([
    nota("tresc", "Zapytania", "O join też wspomnimy. ".repeat(30)),
    nota("naglowek", "Tabele", "## JOIN\n\nŁączenie tabel."),
    nota("tytul", "JOIN w praktyce", "Łączenie."),
    nota("nic", "CSS", "Kolory."),
  ]);
  const w = S.szukaj(i, "join");
  assert.deepEqual(ids(w).slice(0, 1), ["tytul"]);
  assert.ok(!ids(w).includes("nic"));
  assert.deepEqual(w.razem, { inf03: 3, inf04: 0 });
  assert.equal(w.czesciowe, false);
  assert.equal(w.trafienia.find((t) => t.id === "naglowek").sekcja, "JOIN");
});

test("krótkie słowo kluczowe: cały wyraz przed początkiem innego", () => {
  const i = S.zbudujIndeks([nota("formularz", "Formularze", "formularz, format"), nota("petla", "Pętle", "for (int i = 0;;)")]);
  assert.deepEqual(ids(S.szukaj(i, "for")), ["petla", "formularz"]);
});

test("wszystkie słowa naraz, a gdy się nie da, najbliższe z zaznaczeniem", () => {
  const i = S.zbudujIndeks([nota("a", "Alfa", "lewy join"), nota("b", "Beta", "lewy margines"), nota("c", "Gamma", "join")]);
  assert.deepEqual(ids(S.szukaj(i, "lewy join")), ["a"]);
  const w = S.szukaj(i, "join kwakwa");
  assert.equal(w.czesciowe, true);
  assert.deepEqual(ids(w).sort(), ["a", "c"]);
});

test("odpowiedzi z „Sprawdź się” nie trafiają do podglądu, gdy jest inne miejsce", () => {
  const i = S.zbudujIndeks([nota("a", "X", "## Teoria\n\nKlucz obcy.\n\n## Sprawdź się\n\n" + "klucz obcy ".repeat(20))]);
  assert.equal(S.szukaj(i, "klucz obcy").trafienia[0].sekcja, "Teoria");
});

test("fragment jest krótki, z całych wyrazów i zawiera szukane słowo", () => {
  const dlugi = "wyraz ".repeat(200) + "igła " + "koniec ".repeat(200);
  const f = S.fragment(dlugi, ["igla"]);
  assert.ok(f.includes("igła") && f.length <= 175 && f.startsWith("…") && f.endsWith("…"), f);
  assert.ok(!/…(?!wyraz|igła|koniec|$)/.test(f), f);
  assert.equal(S.fragment("krótki", ["x"]), "krótki");
  assert.ok(S.fragment("x".repeat(1000), ["x"]).length <= 175);
});

test("limity i dziwne zapytania", () => {
  const i = S.zbudujIndeks(
    Array.from({ length: 60 }, (_, n) => nota("n" + n, "Pętla " + n, "pętla", { kwalifikacja: n % 2 ? "inf04" : "inf03" })),
  );
  const w = S.szukaj(i, "pętla");
  assert.equal(w.trafienia.length, 40);
  assert.deepEqual(w.razem, { inf03: 30, inf04: 30 });
  for (const q of ["", " ", "a", "   x  "]) assert.equal(S.szukaj(i, q).trafienia.length, 0, JSON.stringify(q));
  for (const q of ["??", "...", "(((((", "\\", "[a-z]+", "%_%", "'; drop table", "__proto__", "constructor", "a ".repeat(500), "ż".repeat(5000)]) {
    assert.doesNotThrow(() => S.szukaj(i, q), q);
  }
  assert.ok(S.slowa("a1 b2 c3 d4 e5 f6 g7 h8").length <= 6);
});

test("strona pokazuje trafienia jako zwykły tekst", async () => {
  const { readFileSync } = await import("node:fs");
  for (const p of ["components/teoria/SzukajTeorii.tsx", "lib/hooks/usePodswietlenie.ts"]) {
    assert.ok(!/dangerouslySetInnerHTML|innerHTML/.test(readFileSync(join(repo, p), "utf8")), p);
  }
});
