// Druga partia animacji w teorii: liczby i kolejność zgodne z lekcjami (lib/teoria/kroki2.ts).
import test from "node:test";
import assert from "node:assert/strict";
import { build as esbuild } from "esbuild";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const repo = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const res = await esbuild({ entryPoints: [join(repo, "lib/teoria/kroki2.ts")], bundle: true, write: false, format: "esm", platform: "node" });
const K = await import("data:text/javascript;base64," + Buffer.from(res.outputFiles[0].text).toString("base64"));
const lekcja = (n) => readFileSync(join(repo, "scripts/teoria", `${n}.md`), "utf8").replace(/\r\n/g, "\n");
const bezBledow = (kroki) => kroki.forEach((k) => assert.ok(k.opis && !/undefined|NaN|null/.test(k.opis), k.opis));

test("pętle: wynik, liczba obrotów i kod", () => {
  for (const rodzaj of ["for", "while", "do"]) {
    for (const start of [1, 3, 7]) {
      const ekran = [];
      let i = start;
      if (rodzaj === "for") for (i = start; i <= K.KONIEC_PETLI; i++) ekran.push(i);
      else if (rodzaj === "while") while (i <= K.KONIEC_PETLI) ekran.push(i++);
      else do ekran.push(i++); while (i <= K.KONIEC_PETLI);
      const kroki = K.krokiPetli(rodzaj, start);
      bezBledow(kroki);
      assert.deepEqual(kroki.at(-1).ekran, ekran, `${rodzaj} od ${start}`);
      const czesci = K.kodPetli(rodzaj, start).flat().map((f) => f[1]).filter(Boolean);
      for (const k of kroki) assert.ok(czesci.includes(k.czesc), `${rodzaj}: ${k.czesc} nie ma w kodzie`);
    }
  }
  assert.deepEqual(K.krokiPetli("do", 7).at(-1).ekran, [7]);
  assert.deepEqual(K.krokiPetli("while", 7).at(-1).ekran, []);
});

test("rekurencja: silnia jak w lekcji", () => {
  const md = lekcja("cpp/cpp-funkcje");
  for (const l of K.KOD_SILNI) assert.ok(md.includes(l.trim()), l);
  for (const [n, w] of [[1, 1], [2, 2], [3, 6], [4, 24], [5, 120]]) {
    const kroki = K.krokiSilni(n);
    bezBledow(kroki);
    assert.equal(kroki.at(-1).wynik, w);
    assert.equal(kroki.at(-1).ramki.length, 0);
    assert.equal(Math.max(...kroki.map((k) => k.ramki.length)), n, "wysokość stosu");
  }
});

test("stos i kolejka: 3, 7, 1", () => {
  const s = K.krokiStruktury("stos").at(-1);
  const q = K.krokiStruktury("kolejka").at(-1);
  assert.deepEqual([s.wyszly, s.w, s.zwrot], [[1], [3, 7], 7]);
  assert.deepEqual([q.wyszly, q.w, q.zwrot], [[3], [7, 1], 7]);
});

test("BST: przejścia jak w lekcji", () => {
  const md = lekcja("inf04-projektowanie/inf04-listy-drzewa");
  const liczby = (t) => t.match(/\d+/g)?.map(Number).join() ?? "";
  const wLekcji = md.split("\n").map(liczby);
  const drzewo = K.budujBst(K.DANE_BST);
  for (const jak of ["in-order", "pre-order", "post-order", "bfs"]) {
    const wynik = K.przejdzBst(drzewo, 8, jak);
    assert.ok(wLekcji.some((l) => l.includes(wynik.join())), `${jak}: ${wynik} nie ma w lekcji`);
    assert.deepEqual(K.krokiBst(jak).at(-1).odwiedzone, wynik);
  }
  assert.deepEqual(K.przejdzBst(drzewo, 8, "in-order"), [...K.DANE_BST].sort((a, b) => a - b));
  assert.equal(new Set([...drzewo.values()].map((w) => w.kolumna)).size, K.DANE_BST.length);
});

test("asynchroniczność: animacja ma kolejność prawdziwego JavaScriptu", async () => {
  const wynik = [];
  await new Promise((gotowe) => {
    new Function("console", "setTimeout", K.KOD_ASYNC.join("\n"))({ log: (x) => wynik.push(x) }, setTimeout);
    setTimeout(gotowe, 30);
  });
  assert.deepEqual(K.KROKI_ASYNC.at(-1).ekran, wynik);
  assert.deepEqual(wynik, ["1", "4", "3", "2"]);
});

test("kopie: co widać w oryginale po zmianie kopii", () => {
  const oryginal = (r) => {
    const k = K.krokiKopii(r).at(-1);
    return [k.obiekty[0].nazwa, k.listy[k.obiekty[0].lista].join(), k.obiekty.length, k.listy.length];
  };
  assert.deepEqual(oryginal("przypisanie"), ["3b", "Ala,Ola", 1, 1]);
  assert.deepEqual(oryginal("plytka"), ["3a", "Ala,Ola", 2, 1]);
  assert.deepEqual(oryginal("gleboka"), ["3a", "Ala", 2, 2]);
  for (const r of ["przypisanie", "plytka", "gleboka"]) assert.equal(K.kodKopii(r).length, K.krokiKopii(r).length);
});

test("szyfr Cezara: szyfrowanie i odszyfrowanie", () => {
  assert.equal(K.cezar("Ala ma kota", 3), "Dod pd nrwd");
  assert.equal(K.cezar("xyz XYZ", 3), "abc ABC");
  for (const k of [-30, -3, 0, 5, 25, 26, 29]) assert.equal(K.cezar(K.cezar("Ala, ma: Kota 5!", k), -k), "Ala, ma: Kota 5!");
});

test("komiwojażer: macierz z lekcji daje 80, mapa Polski ma sens", () => {
  const md = lekcja("inf04-projektowanie/inf04-alg-heur");
  const odl = [[0, 10, 15, 20], [10, 0, 35, 25], [15, 35, 0, 30], [20, 25, 30, 0]];
  assert.ok(md.includes("80"));
  assert.equal(K.dlugoscTrasy(odl, K.najblizszySasiad(odl, 0)), 80);
  const mapa = K.macierz(K.MIASTA);
  const naj = K.dlugoscTrasy(mapa, K.najlepszaTrasa(mapa));
  let gorsze = 0;
  for (let s = 0; s < K.MIASTA.length; s++) {
    const trasa = K.najblizszySasiad(mapa, s);
    assert.equal(new Set(trasa).size, K.MIASTA.length);
    assert.equal(trasa[0], trasa.at(-1));
    const d = K.dlugoscTrasy(mapa, trasa);
    assert.ok(d >= naj);
    if (d > naj) gorsze++;
  }
  assert.ok(gorsze > 0, "żadna trasa zachłanna nie jest gorsza, więc animacja niczego nie pokazuje");
});

test("filtr: wynik w zakresie 0–255, uśrednianie i krawędzie", () => {
  assert.equal(K.OBRAZ.length, K.BOK_OBRAZU ** 2);
  for (const f of Object.keys(K.FILTRY)) {
    for (let w = 1; w < 7; w++) for (let k = 1; k < 7; k++) {
      const { okno, wynik } = K.splot(w, k, f);
      assert.equal(okno.length, 9);
      assert.ok(wynik >= 0 && wynik <= 255);
      const plaskie = new Set(okno).size === 1;
      if (plaskie) assert.equal(wynik, f === "krawedzie" ? 0 : okno[0]);
    }
  }
  assert.equal(K.przytnij(-5), 0);
  assert.equal(K.przytnij(300), 255);
});

test("schemat sumy od 1 do n", () => {
  for (const [n, s] of [[0, 0], [1, 1], [4, 10], [5, 15]]) {
    const kroki = K.krokiSumy(n);
    bezBledow(kroki);
    assert.equal(kroki.at(-1).suma, s);
    assert.equal(kroki.filter((k) => k.blok === "warunek").length, n + 1);
  }
});

test("złożoność: klasy ułożone od najwolniej rosnącej", () => {
  const w = K.KLASY.map((k) => k.f(16));
  assert.deepEqual(w, [1, 4, 16, 64, 256, 65536]);
});

test("perceptron i funkcje aktywacji", () => {
  const md = lekcja("inf04-ai/ai-perceptron");
  const { z, y } = K.perceptron(K.KONCERT.x, K.KONCERT.w, K.KONCERT.b);
  assert.deepEqual([z, y], [0.3, 1]);
  assert.ok(/0[,.]3/.test(md));
  assert.equal(K.perceptron([1, 1], [0.1, 0.2], -0.3).y, 1, "ułamki dwójkowe nie psują progu");
  const w = Object.fromEntries(K.AKTYWACJE.map((a) => [a.id, a.f]));
  assert.deepEqual([w.progowa(-0.1), w.progowa(0), w.sigmoidalna(0), w.tanh(0), w.relu(-3), w.relu(2)], [0, 1, 0.5, 0, 0, 2]);
});

test("przeuczenie: na nowych danych wygrywa łagodna krzywa", () => {
  const bledy = [1, 2, 7].map((st) => {
    const c = K.dopasuj(K.TRENING, st);
    return [K.sredniBlad(c, K.TRENING), K.sredniBlad(c, K.TEST)];
  });
  assert.ok(bledy[0][0] > bledy[1][0] && bledy[1][0] > bledy[2][0], "błąd treningowy maleje ze stopniem");
  assert.ok(bledy[2][0] < 1e-6, "stopień 7 przechodzi przez wszystkie punkty");
  assert.ok(bledy[1][1] < bledy[0][1] && bledy[1][1] < bledy[2][1], "test: stopień 2 najlepszy");
});

test("rozmowy: nadawca i odbiorca istnieją, stan ma tyle części, ilu aktorów", () => {
  for (const [rozmowa, aktorzy] of [[K.ROZMOWA_PHP, 2], [K.ROZMOWA_SESJA, 2], [K.ROZMOWA_HTTPS, 2], [K.ROZMOWA_DNS, 3]]) {
    bezBledow(rozmowa);
    for (const k of rozmowa) {
      assert.equal(k.stan.length, aktorzy);
      assert.equal(k.od === undefined, k.wiadomosc === undefined);
      for (const a of [k.od, k.do, k.pracuje]) if (a !== undefined) assert.ok(a >= 0 && a < aktorzy);
    }
  }
  assert.ok(lekcja("podstawy/pod-adresacja").includes("185.12.34.56"));
});

test("spirala zaczyna po lewej i idzie zgodnie z ruchem wskazówek zegara", () => {
  assert.equal(K.CWIARTKI.length, 4);
  const [x0, y0] = K.punktSpirali(0, 6);
  const [x1, y1] = K.punktSpirali(1, 6);
  assert.ok(x0 < 0 && Math.abs(y0) < 1e-9);
  assert.ok(Math.abs(x1) < 1e-9 && y1 < 0, "po pierwszej ćwiartce punkt jest u góry");
});
