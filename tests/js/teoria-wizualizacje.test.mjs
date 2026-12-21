// Animacje i rysunki w teorii: kroki zgodne z lekcjami i znaczniki w notatkach .md
// (lib/teoria/kroki.ts, lib/teoria/wizualizacje.ts, components/teoria/wizualizacje).
import test from "node:test";
import assert from "node:assert/strict";
import { build as esbuild } from "esbuild";
import { readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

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

const K = await loadTs("lib/teoria/kroki.ts");
const W = await loadTs("lib/teoria/wizualizacje.ts");

const wartosci = (krok, dane) => krok.uklad.map((i) => dane[i]);
/** układy tablicy w kolejności, bez powtórzeń pod rząd */
const uklady = (alg, dane) =>
  K.krokiSortowania(alg, dane)
    .map((k) => wartosci(k, dane).join(","))
    .filter((u, i, a) => u !== a[i - 1]);

test("każde sortowanie kończy się posortowaną tablicą", () => {
  const zestawy = [[5, 2, 4, 1], [4, 3, 1, 2], [1, 2, 3], [3, 2, 1], [7], [2, 2, 1, 2], [5, 3, 8, 1, 9, 2], [6, 6, 6]];
  for (const alg of ["babelkowe", "wybor", "wstawianie", "quicksort"]) {
    for (const dane of zestawy) {
      const kroki = K.krokiSortowania(alg, dane);
      const ostatni = kroki.at(-1);
      assert.deepEqual(wartosci(ostatni, dane), [...dane].sort((a, b) => a - b), `${alg} ${dane}`);
      assert.equal(ostatni.gotowe.length, dane.length);
      for (const k of kroki) {
        assert.equal(new Set(k.uklad).size, dane.length, `${alg}: element zgubiony w trakcie`);
        assert.ok(k.opis && !/undefined|NaN/.test(k.opis), k.opis);
        for (const p of [...k.porownywane, ...k.gotowe]) assert.ok(p >= 0 && p < dane.length, `${alg}: pozycja ${p}`);
      }
    }
  }
});

test("„gotowe” w bąbelkowym, przez wybór i w quicksorcie stoją już na ostatecznym miejscu", () => {
  const dane = [5, 3, 8, 1, 9, 2];
  const cel = [...dane].sort((a, b) => a - b);
  for (const alg of ["babelkowe", "wybor", "quicksort"]) {
    for (const k of K.krokiSortowania(alg, dane)) {
      for (const p of k.gotowe) assert.equal(wartosci(k, dane)[p], cel[p], `${alg}: ${k.opis}`);
    }
  }
});

test("kolejne stany tablicy jak w lekcjach", () => {
  const b = uklady("babelkowe", [5, 2, 4, 1]);
  for (const stan of ["2,4,1,5", "2,1,4,5", "1,2,4,5"]) assert.ok(b.includes(stan), stan);
  assert.deepEqual(uklady("wybor", [4, 3, 1, 2]), ["4,3,1,2", "1,3,4,2", "1,2,4,3", "1,2,3,4"]);
  // posortowana tablica: jedno przejście i koniec
  assert.equal(K.krokiSortowania("babelkowe", [1, 2, 3, 4]).at(-1).porownania, 3);
});

test("wyszukiwanie binarne: tablice z lekcji", () => {
  for (const dane of [[3, 8, 12, 17, 23, 31, 40], [2, 5, 8, 12, 16, 23, 38, 56, 72, 91]]) {
    for (const x of dane) {
      const k = K.krokiWyszukiwania(dane, x).at(-1);
      assert.equal(k.wynik, dane.indexOf(x));
      assert.ok(k.porownania <= Math.ceil(Math.log2(dane.length + 1)));
    }
    for (const x of [1, 20, 99]) assert.equal(K.krokiWyszukiwania(dane, x).at(-1).wynik, -1);
    assert.equal(K.krokiWyszukiwania(dane, 23).at(-1).porownania, 3);
  }
});

test("dane w animacjach wyszukiwania są posortowane i takie jak w notatkach", () => {
  const kod = readFileSync(join(repo, "components/teoria/wizualizacje/WyszukiwanieBinarne.tsx"), "utf8");
  const tablice = [...kod.matchAll(/\[((?:\d+, ){6,}\d+)\]/g)].map((m) => m[1].split(", ").map(Number));
  assert.equal(tablice.length, 2);
  const notatki = ["algorytmy/alg-wyszukiwanie", "inf04-projektowanie/inf04-wyszukiwanie"]
    .map((n) => readFileSync(join(repo, "scripts/teoria", `${n}.md`), "utf8"))
    .join("\n");
  for (const t of tablice) {
    assert.deepEqual(t, [...t].sort((a, b) => a - b));
    assert.ok(notatki.includes(t.join(", ")), `tablicy ${t} nie ma w lekcji`);
  }
});

test("wskaźniki: kod i stan pamięci", () => {
  const kroki = K.krokiWskaznikow();
  assert.deepEqual(kroki.slice(1).map((k) => k.linia), K.KOD_WSKAZNIKI.map((_, i) => i));
  const koniec = kroki.at(-1);
  assert.deepEqual([koniec.x, koniec.y, koniec.p], [100, 8, "y"]);
  assert.deepEqual(koniec.ekran, [K.ADRES_X, "42", "100"]);
});

test("kontrast według WCAG", () => {
  assert.equal(K.kontrast("#000000", "#ffffff"), 21);
  assert.equal(K.kontrast("#123456", "#123456"), 1);
  assert.equal(K.kontrast("#767676", "#ffffff").toFixed(2), "4.54");
  assert.equal(K.kontrast("#ffffff", "#767676").toFixed(2), "4.54");
});

test("znacznik: tylko znane nazwy, żadnych adresów z zewnątrz", () => {
  assert.equal(W.idWizualizacji("#wizualizacja-sortowanie"), "sortowanie");
  for (const zly of [
    undefined, null, 5, "", "sortowanie", "#wizualizacja-", "#wizualizacja-nie-ma", "#wizualizacja-__proto__", "#wizualizacja-constructor",
    "https://example.com/a.png", "https://example.com/#wizualizacja-sortowanie", "data:image/png;base64,AAAA", "javascript:alert(1)",
  ]) assert.equal(W.idWizualizacji(zly), null, String(zly));
});

test("znaczniki w notatkach: znane, z opisem, każdy rysunek użyty dokładnie raz", () => {
  const baza = join(repo, "scripts/teoria");
  const uzyte = [];
  for (const d of readdirSync(baza, { withFileTypes: true }).filter((x) => x.isDirectory())) {
    for (const f of readdirSync(join(baza, d.name)).filter((x) => x.endsWith(".md"))) {
      const md = readFileSync(join(baza, d.name, f), "utf8");
      for (const m of md.matchAll(/!\[([^\]]*)\]\((#wizualizacja-[^)]*)\)/g)) {
        assert.ok(W.idWizualizacji(m[2]), `${f}: nieznany ${m[2]}`);
        assert.ok(m[1].length >= 30, `${f}: za krótki opis dla czytnika ekranu`);
        uzyte.push(W.idWizualizacji(m[2]));
      }
    }
  }
  assert.deepEqual(uzyte.sort(), [...W.WIZUALIZACJE].sort());
});
