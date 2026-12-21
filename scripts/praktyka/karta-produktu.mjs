// Zadanie praktyczne „Karta produktu — telefon” — źródło migracji 059.
//
// Część HTML/CSS/JavaScript arkusza CKE INF.03-03-26.06-SG (czerwiec 2026,
// strona kartaProduktu.html). Bez bazy danych i bez obróbki grafiki. Produktem
// jest telefon ze zdjęć nauczyciela zamiast fotela, stąd inne teksty i nazwy
// plików; wymagania i klasy CSS są takie jak w arkuszu.
//
// Ocena: KAŻDY myślnik = jeden test automatyczny = 1 pkt (spełnia / nie spełnia).
// Myślniki arkusza z kilkoma właściwościami CSS są rozbite, żeby punkt zawsze
// znaczył jedno wymaganie. Numer myślnika (W1, C5, J3…) zaczyna nazwę testu.
//
// Obrazy w katalogu karta-produktu/: telefon1–3.webp (zdjęcia produktu) oraz
// widok-*.webp (zrzuty rozwiązania wzorcowego pod przyciskiem „Pokaż stronę”).
//
//   node scripts/praktyka/karta-produktu.mjs   → supabase/059_praktyka_karta_produktu.sql
import { obraz, zapiszMigracje } from "./arkusz-sql.mjs";

const OBRAZY = ["telefon1.webp", "telefon2.webp", "telefon3.webp", "widok-strony.webp", "widok-okna.webp", "widok-innego-wariantu.webp"].map((n) => obraz("karta-produktu", n));

const OPIS = [
  "Nasz czarny telefon może być przygotowany w trzech wariantach, które można obejrzeć na zdjęciach. Kliknij miniaturę, aby zobaczyć wybrany wariant w większym rozmiarze.",
  "Zorganizujemy dla Ciebie bezpłatną dostawę oraz pomożemy uruchomić telefon.",
];

// --------------------------------------------------------------------------
// Arkusz (plansza — zapis opisany w lib/practical/sheet.ts).
// --------------------------------------------------------------------------
const SHEET = `[arkusz-egzaminacyjny]
INF.03-03-26.06-SG | czerwiec 2026 | HTML · CSS · JavaScript | 90 minut

# Zanim zaczniesz
Przygotuj kartę produktu sklepu z telefonami. Pracujesz na częściach **witryna**, **styl CSS** i **skrypt** z arkusza egzaminacyjnego.
> Każdy wiersz z numerem to jedno wymaganie: **1 punkt**, gdy je spełniasz, albo **0**, gdy nie. Efekt końcowy zobaczysz pod przyciskiem **Pokaż stronę**.
## Pliki
- \`kartaProduktu.html\` to strona, którą tworzysz
- \`sklep.html\` to druga strona, tylko z jednym napisem
- \`styl.css\` i \`skrypt.js\` to miejsce na styl i skrypt
- \`telefon1.webp\`, \`telefon2.webp\`, \`telefon3.webp\` to gotowe zdjęcia; w kodzie wpisz samą nazwę pliku
- \`opisTelefon.txt\` zawiera tekst do skopiowania

# Witryna internetowa
## Strona kartaProduktu.html
- **W1.** Zapisana w języku HTML5: \`<!DOCTYPE html>\`
- **W2.** Zadeklarowany polski język zawartości witryny
- **W3.** Jawnie zastosowany właściwy standard kodowania polskich znaków
- **W4.** Tytuł strony: „Telefon”
- **W5.** Arkusz stylów w pliku \`styl.css\` prawidłowo połączony z kodem strony
## Układ bloków
\`\`\`uklad
blok nagłówkowy
blok sekcji | blok artykułu
stopka
\`\`\`
- **W6.** Podział strony semantycznymi znacznikami HTML5 na blok nagłówkowy, główny i stopkę
- **W7.** Blok główny zawiera blok sekcji i blok artykułu
- **W8.** Blok sekcji i blok artykułu leżą obok siebie, jak na szkicu
## Blok nagłówkowy
- **W9.** Nagłówek pierwszego stopnia o treści: „Sklep z telefonami”
- **W10.** Linia pozioma
## Blok sekcji: obraz główny i miniatury
- **W11.** Obraz główny \`telefon1.webp\` z tekstem alternatywnym „telefon”
- **W12.** Obraz główny jest formatowany klasą o nazwie \`obraz\`
- **W13.** Poniżej trzy obrazy miniatur, kolejno: \`telefon1.webp\`, \`telefon2.webp\`, \`telefon3.webp\`
- **W14.** Każda miniatura ma tekst alternatywny „miniatura”
- **W15.** Każda miniatura jest formatowana klasą \`miniatury\`
## Blok sekcji: okno z dużym obrazem
- **W16.** Blok okna formatowany klasą o nazwie \`okno\`
- **W17.** W oknie znacznik \`<span>\` z zawartością \`&times;\`, formatowany klasą \`zamknij\`
- **W18.** W oknie obraz bez źródła, formatowany klasą \`obrazOkno\`
## Blok artykułu
- **W19.** Nagłówek drugiego stopnia o treści: „Czarny Telefon”
- **W20.** Paragraf z pierwszym tekstem z pliku \`opisTelefon.txt\`
- **W21.** Paragraf z drugim tekstem z pliku \`opisTelefon.txt\`
- **W22.** Tekst „Wybierz wariant telefonu” w znaczniku semantycznym oznaczającym tekst ważny (domyślnie pogrubiony)
- **W23.** Lista rozwijana z elementami „wariant 1”, „wariant 2”, „wariant 3”
- **W24.** Paragraf z przyciskiem „KUP TERAZ”; przycisk nie ma funkcjonalności
- **W25.** Paragraf z odnośnikiem do pliku \`sklep.html\` o treści „Do strony głównej”
## Stopka
- **W26.** Linia pozioma
- **W27.** Paragraf o treści „Autor strony: ”, dalej wstawiony numer zdającego
- **W28.** Numer zdającego w znaczniku semantycznym oznaczającym tekst uwypuklony (domyślnie pochylony)
## Strona sklep.html
- **W29.** Na stronie znajduje się jedynie napis „strona w trakcie budowy”

# Styl CSS witryny internetowej
Cały styl zapisz w pliku \`styl.css\`.
> Nie zmieniaj nazw klas: wynikają z projektu całej witryny.
## Wszystkie selektory
- **C1.** Krój czcionki „Century Gothic”, w przypadku braku \`sans-serif\`
## Ciało strony
- **C2.** Kolor tła \`Beige\`
- **C3.** Rozmiar czcionki 140%
## Blok nagłówkowy i stopka
- **C4.** Blok nagłówkowy: wyrównanie tekstu do środka
- **C5.** Blok nagłówkowy: marginesy wewnętrzne 20 px
- **C6.** Stopka: wyrównanie tekstu do środka
- **C7.** Stopka: marginesy wewnętrzne 20 px
## Blok sekcji i blok artykułu
- **C8.** Blok sekcji: szerokość 50%
- **C9.** Blok sekcji: wysokość 600 px
- **C10.** Blok artykułu: szerokość 50%
- **C11.** Blok artykułu: wysokość 600 px
## Przycisk
- **C12.** Kolor tła \`Tan\`
- **C13.** Zaokrąglenie rogów 20 px
- **C14.** Marginesy wewnętrzne 10 px
- **C15.** Rozmiar czcionki 150%
## Klasa obraz
- **C16.** Szerokość 40%
- **C17.** Marginesy wewnętrzne 20 px
- **C18.** Obramowanie linią ciągłą o szerokości 1 px i kolorze \`Tan\`
## Klasa miniatury
- **C19.** Szerokość 15%
## Klasa okno
- **C20.** Kolor tła czarny z przezroczystością 0.7
- **C21.** Szerokość 80%
- **C22.** Pozycjonowanie względem okna przeglądarki
- **C23.** Od lewej strony 0
- **C24.** Od góry 0
- **C25.** Zawsze na wierzchu
- **C26.** Element jest usunięty
## Klasa obrazOkno
- **C27.** Marginesy zewnętrzne automatycznie wyliczane przez przeglądarkę
- **C28.** Blokowy sposób wyświetlania
## Klasa zamknij
- **C29.** Pozycjonowanie względem pierwszego (pozycjonowanego) rodzica
- **C30.** Od góry 15 px
- **C31.** Od prawej strony 35 px
- **C32.** Kolor czcionki \`Beige\`
- **C33.** Czcionka pogrubiona
- **C34.** Rozmiar czcionki 40 px
- **C35.** Gdy kursor znajdzie się na elemencie z klasą \`zamknij\`, zmienia się na \`pointer\`

# Skrypt działający po stronie klienta
Skrypt zapisz w pliku \`skrypt.js\` i połącz go ze stroną.
## Wymagania ogólne
- **J1.** Zapisany w języku JavaScript, strona działa bez błędów
- **J2.** Znaczące nazwy zmiennych i funkcji w języku polskim lub angielskim
## Funkcja podmieniająca obraz główny
- **J3.** Po kliknięciu miniatury \`telefon2.webp\` obraz główny zmienia się na \`telefon2.webp\`
- **J4.** Po kliknięciu miniatury \`telefon3.webp\` obraz główny zmienia się na \`telefon3.webp\`
## Funkcja otwierająca okno
- **J5.** Po kliknięciu obrazu głównego otwiera się okno
- **J6.** Sposób wyświetlania bloku okna zmienia się na blokowy
- **J7.** Obraz w oknie dostaje źródło grafiki z obrazu głównego
- **J8.** Po podmianie obrazu głównego okno pokazuje podmieniony obraz
## Funkcja zamykająca okno
- **J9.** Po kliknięciu znaku \`&times;\` okno jest usuwane odpowiednią właściwością CSS

# Ściąga z arkusza
## Wyszukiwanie i zmiana elementów (JavaScript)
\`\`\`tekst
document.getElementById(id)
document.getElementsByClassName(klasa)
document.querySelector(selektorCSS)
document.querySelectorAll(selektorCSS)
element.nazwa_atrybutu = "wartość"
element.setAttribute(atrybut, wartość)
element.style.nazwa_właściwości = "wartość"
\`\`\`
## Właściwość CSS display
- \`inline\` wyświetla element jako liniowy, np. \`<a>\`
- \`block\` wyświetla element jako blokowy, np. \`<div>\`
- \`none\` usuwa element
## Właściwość CSS position
- \`static\` to wartość domyślna
- \`absolute\` pozycjonuje względem pierwszego pozycjonowanego przodka
- \`fixed\` pozycjonuje względem okna przeglądarki
- \`relative\` pozycjonuje względem normalnej pozycji elementu
`;

// --------------------------------------------------------------------------
// Pliki startowe i rozwiązanie wzorcowe.
// --------------------------------------------------------------------------
const OPIS_TXT = { name: "opisTelefon.txt", content: OPIS.join("\n\n") + "\n" };
const FILES = [
  { name: "kartaProduktu.html", content: "<!-- Tutaj napisz stronę kartaProduktu.html -->\n" },
  { name: "sklep.html", content: "<!-- Tutaj napisz stronę sklep.html -->\n" },
  { name: "styl.css", content: "/* Tutaj napisz styl witryny */\n" },
  { name: "skrypt.js", content: "// Tutaj napisz skrypt: podmiana obrazu, otwieranie i zamykanie okna\n" },
  OPIS_TXT,
  ...OBRAZY,
];

const REF_HTML = `<!DOCTYPE html>
<html lang="pl">
<head>
  <meta charset="UTF-8">
  <title>Telefon</title>
  <link rel="stylesheet" href="styl.css">
</head>
<body>
  <header>
    <h1>Sklep z telefonami</h1>
    <hr>
  </header>
  <main>
    <section>
      <img src="telefon1.webp" alt="telefon" class="obraz" onclick="otworzOkno()">
      <div>
        <img src="telefon1.webp" alt="miniatura" class="miniatury" onclick="podmienObraz(this)">
        <img src="telefon2.webp" alt="miniatura" class="miniatury" onclick="podmienObraz(this)">
        <img src="telefon3.webp" alt="miniatura" class="miniatury" onclick="podmienObraz(this)">
      </div>
      <div class="okno">
        <span class="zamknij" onclick="zamknijOkno()">&times;</span>
        <img class="obrazOkno" alt="powiększony telefon">
      </div>
    </section>
    <article>
      <h2>Czarny Telefon</h2>
      <p>${OPIS[0]}</p>
      <p>${OPIS[1]}</p>
      <strong>Wybierz wariant telefonu</strong>
      <select>
        <option>wariant 1</option>
        <option>wariant 2</option>
        <option>wariant 3</option>
      </select>
      <p><button>KUP TERAZ</button></p>
      <p><a href="sklep.html">Do strony głównej</a></p>
    </article>
  </main>
  <footer>
    <hr>
    <p>Autor strony: <em>00000000000</em></p>
  </footer>
  <script src="skrypt.js"></script>
</body>
</html>
`;

const REF_SKLEP = `<!DOCTYPE html>
<html lang="pl">
<head>
  <meta charset="UTF-8">
  <title>Sklep z telefonami</title>
</head>
<body>
  strona w trakcie budowy
</body>
</html>
`;

const REF_CSS = `* {
  font-family: "Century Gothic", sans-serif;
}

body {
  background-color: Beige;
  font-size: 140%;
}

header, footer {
  text-align: center;
  padding: 20px;
}

main {
  display: flex;
}

section, article {
  width: 50%;
  height: 600px;
}

button {
  background-color: Tan;
  border-radius: 20px;
  padding: 10px;
  font-size: 150%;
}

.obraz {
  width: 40%;
  padding: 20px;
  border: 1px solid Tan;
}

.miniatury {
  width: 15%;
}

.okno {
  background-color: rgba(0, 0, 0, 0.7);
  width: 80%;
  position: fixed;
  left: 0;
  top: 0;
  z-index: 1;
  display: none;
}

.obrazOkno {
  margin: auto;
  display: block;
}

.zamknij {
  position: absolute;
  top: 15px;
  right: 35px;
  color: Beige;
  font-weight: bold;
  font-size: 40px;
}

.zamknij:hover {
  cursor: pointer;
}
`;

const REF_JS = `const obrazGlowny = document.querySelector(".obraz");
const okno = document.querySelector(".okno");
const obrazOkna = document.querySelector(".obrazOkno");

// obraz główny przejmuje źródło klikniętej miniatury
function podmienObraz(miniatura) {
  obrazGlowny.src = miniatura.src;
}

function otworzOkno() {
  okno.style.display = "block";
  obrazOkna.src = obrazGlowny.src;
}

function zamknijOkno() {
  okno.style.display = "none";
}
`;

const REFERENCE = [
  { name: "kartaProduktu.html", content: REF_HTML },
  { name: "sklep.html", content: REF_SKLEP },
  { name: "styl.css", content: REF_CSS },
  { name: "skrypt.js", content: REF_JS },
  OPIS_TXT,
];

// --------------------------------------------------------------------------
// Testy automatyczne — po jednym na myślnik, każdy za 1 pkt.
// --------------------------------------------------------------------------
const P = "kartaProduktu.html";
const css = (id, name, selector, property, expected) => ({ id, name, points: 1, type: "css_computed", page: P, selector, property, expected });
const ileJest = (id, name, selector, min, max = min) => ({ id, name, points: 1, type: "selector_count", page: P, selector, min, max });
const tekst = (id, name, selector, value, mode = "equals", page = P) => ({ id, name, points: 1, type: "selector_text", page, selector, mode, value });
const wPliku = (id, name, file, value) => ({ id, name, points: 1, type: "file_content", file, mode: "regex", value, ignoreCase: true });
// Szerokości i rozmiary w % sprawdzamy w pliku: przeglądarka oblicza je na piksele.
const wStylu = (id, name, selektor, deklaracja) => wPliku(id, name, "styl.css", `${selektor}[^{}]*\\{([^}]*[;\\s])?${deklaracja}`);
const interakcja = (id, name, klikniecia, selector) => ({
  id, name, points: 1, type: "interaction", page: P,
  steps: klikniecia.map((s) => ({ action: "click", selector: s })),
  expect: { selector, mode: "exists" },
});
const akapit = (t) => `<p[^>]*>\\s*${t.replace(/[.*+?^${}()|[\]\\]/g, "\\$&").replace(/ /g, "\\s+")}\\s*</p>`;

// Selektory nie zależą od sąsiednich wymagań: zła klasa kosztuje jeden punkt,
// a nie także wszystkie testy skryptu.
const GLOWNY = 'img:not(.miniatury, [alt="miniatura"], .obrazOkno, .okno img)';
const miniatura = (n) => `:is(.miniatury, [alt="miniatura"])[src*="name=telefon${n}.webp"]`;
const zObrazem = (sel, n) => `${sel}[src*="name=telefon${n}.webp"]`;

const TESTS = [
  // ---- Witryna ----
  wPliku("w1", "W1. Deklaracja HTML5 <!DOCTYPE html>", P, "^\\s*(<!--[\\s\\S]*?-->\\s*)*<!DOCTYPE\\s+html\\s*>"),
  { id: "w2", name: "W2. Polski język witryny (lang=\"pl\")", points: 1, type: "selector_attribute", page: P, selector: "html", attribute: "lang", mode: "regex", value: "^pl(-PL)?$", ignoreCase: true },
  ileJest("w3", "W3. Kodowanie UTF-8 (meta charset)", 'meta[charset="utf-8" i], meta[http-equiv="content-type" i][content*="utf-8" i]', 1),
  tekst("w4", "W4. Tytuł strony: Telefon", "title", "Telefon"),
  // Silnik podmienia <link> na <style data-inf03-file> tylko przy poprawnym połączeniu.
  ileJest("w5", "W5. Arkusz styl.css połączony ze stroną", 'style[data-inf03-file="styl.css"]', 1),
  ileJest("w6", "W6. Bloki semantyczne: header, main, footer", "body > header ~ main ~ footer", 1),
  ileJest("w7", "W7. Blok główny zawiera sekcję i artykuł", "main > section ~ article", 1),
  wPliku("w8", "W8. Sekcja i artykuł obok siebie (flex, grid, float lub inline-block)", "styl.css", "float\\s*:\\s*(left|right)|display\\s*:\\s*(inline-)?(flex|grid)|display\\s*:\\s*inline-block"),
  tekst("w9", "W9. Nagłówek h1: Sklep z telefonami", "h1", "Sklep z telefonami"),
  ileJest("w10", "W10. Linia pozioma w bloku nagłówkowym", "h1 ~ hr", 1),
  ileJest("w11", "W11. Obraz główny telefon1.webp z alt „telefon”", 'img[src*="name=telefon1.webp"][alt="telefon"]', 1),
  ileJest("w12", "W12. Obraz główny ma klasę obraz", "img.obraz", 1),
  wPliku("w13", "W13. Trzy miniatury w kolejności: telefon1, telefon2, telefon3", P, [1, 1, 2, 3].map((n) => `<img[^>]*src\\s*=\\s*["']?(\\./)?telefon${n}\\.webp`).join("[\\s\\S]*")),
  ileJest("w14", "W14. Każda miniatura ma alt „miniatura”", 'img[alt="miniatura"]', 3),
  ileJest("w15", "W15. Każda miniatura ma klasę miniatury", "img.miniatury", 3),
  ileJest("w16", "W16. Blok okna z klasą okno", ".okno", 1),
  tekst("w17", "W17. W oknie span z klasą zamknij i znakiem ×", ".okno span.zamknij", "×"),
  ileJest("w18", "W18. W oknie obraz bez źródła z klasą obrazOkno", '.okno img.obrazOkno:not([src]), .okno img.obrazOkno[src=""]', 1),
  tekst("w19", "W19. Nagłówek h2: Czarny Telefon", "h2", "Czarny Telefon"),
  wPliku("w20", "W20. Paragraf z pierwszym tekstem z opisTelefon.txt", P, akapit(OPIS[0])),
  wPliku("w21", "W21. Paragraf z drugim tekstem z opisTelefon.txt", P, akapit(OPIS[1])),
  tekst("w22", "W22. Tekst ważny (strong): Wybierz wariant telefonu", "strong", "^Wybierz wariant telefonu:?$", "regex"),
  tekst("w23", "W23. Lista rozwijana: wariant 1, wariant 2, wariant 3", "select", "^wariant 1\\s*wariant 2\\s*wariant 3$", "regex"),
  tekst("w24", "W24. Paragraf z przyciskiem KUP TERAZ", "p button", "KUP TERAZ"),
  tekst("w25", "W25. Paragraf z odnośnikiem do sklep.html: Do strony głównej", 'p a[data-inf03-page="sklep.html"]', "Do strony głównej"),
  ileJest("w26", "W26. Linia pozioma w stopce", "footer hr, main ~ div hr", 1),
  tekst("w27", "W27. Paragraf „Autor strony: ” z numerem zdającego", "footer p, main ~ div p", "^Autor strony: ?\\S+", "regex"),
  tekst("w28", "W28. Numer zdającego w znaczniku em", "footer em, main ~ div em", "^\\d+$", "regex"),
  tekst("w29", "W29. Strona sklep.html: strona w trakcie budowy", "body", "^strona w trakcie budowy\\.?$", "regex", "sklep.html"),

  // ---- CSS ----
  // Gwiazdka z komentarza /* … */ to nie selektor uniwersalny.
  wStylu("c1", "C1. Wszystkie selektory: Century Gothic, sans-serif", "(^|[^/*])\\*(?=\\s*[,{])", "font-family\\s*:\\s*[\"']?Century Gothic[\"']?\\s*,\\s*sans-serif"),
  css("c2", "C2. Ciało strony: tło Beige", "body", "background-color", "Beige"),
  css("c3", "C3. Ciało strony: rozmiar czcionki 140%", "body", "font-size", "140%"),
  css("c4", "C4. Blok nagłówkowy: tekst do środka", "header", "text-align", "center"),
  css("c5", "C5. Blok nagłówkowy: marginesy wewnętrzne 20 px", "header", "padding-left", "20px"),
  css("c6", "C6. Stopka: tekst do środka", "footer", "text-align", "center"),
  css("c7", "C7. Stopka: marginesy wewnętrzne 20 px", "footer", "padding-left", "20px"),
  wStylu("c8", "C8. Blok sekcji: szerokość 50%", "section", "width\\s*:\\s*50%"),
  css("c9", "C9. Blok sekcji: wysokość 600 px", "section", "height", "600px"),
  wStylu("c10", "C10. Blok artykułu: szerokość 50%", "article", "width\\s*:\\s*50%"),
  css("c11", "C11. Blok artykułu: wysokość 600 px", "article", "height", "600px"),
  css("c12", "C12. Przycisk: tło Tan", "button", "background-color", "Tan"),
  css("c13", "C13. Przycisk: zaokrąglenie rogów 20 px", "button", "border-top-left-radius", "20px"),
  css("c14", "C14. Przycisk: marginesy wewnętrzne 10 px", "button", "padding-left", "10px"),
  wStylu("c15", "C15. Przycisk: rozmiar czcionki 150%", "button", "font-size\\s*:\\s*150%"),
  wStylu("c16", "C16. Klasa obraz: szerokość 40%", "\\.obraz(?![\\w-])", "width\\s*:\\s*40%"),
  css("c17", "C17. Klasa obraz: marginesy wewnętrzne 20 px", ".obraz", "padding-left", "20px"),
  css("c18", "C18. Klasa obraz: obramowanie 1 px, linia ciągła, Tan", ".obraz", "border-top", "1px solid Tan"),
  wStylu("c19", "C19. Klasa miniatury: szerokość 15%", "\\.miniatury", "width\\s*:\\s*15%"),
  css("c20", "C20. Klasa okno: tło czarne z przezroczystością 0.7", ".okno", "background-color", "rgba(0, 0, 0, 0.7)"),
  wStylu("c21", "C21. Klasa okno: szerokość 80%", "\\.okno", "width\\s*:\\s*80%"),
  css("c22", "C22. Klasa okno: pozycja względem okna przeglądarki (fixed)", ".okno", "position", "fixed"),
  css("c23", "C23. Klasa okno: od lewej strony 0", ".okno", "left", "0px"),
  css("c24", "C24. Klasa okno: od góry 0", ".okno", "top", "0px"),
  wStylu("c25", "C25. Klasa okno: zawsze na wierzchu (z-index)", "\\.okno", "z-index\\s*:\\s*[1-9]"),
  css("c26", "C26. Klasa okno: element usunięty (display: none)", ".okno", "display", "none"),
  wStylu("c27", "C27. Klasa obrazOkno: marginesy zewnętrzne automatyczne", "\\.obrazOkno", "margin(-left|-right|-inline)?\\s*:\\s*([\\d.]+(px|%|em)?\\s+)?auto"),
  css("c28", "C28. Klasa obrazOkno: wyświetlanie blokowe", ".obrazOkno", "display", "block"),
  css("c29", "C29. Klasa zamknij: pozycja względem rodzica (absolute)", ".zamknij", "position", "absolute"),
  css("c30", "C30. Klasa zamknij: od góry 15 px", ".zamknij", "top", "15px"),
  css("c31", "C31. Klasa zamknij: od prawej strony 35 px", ".zamknij", "right", "35px"),
  css("c32", "C32. Klasa zamknij: czcionka Beige", ".zamknij", "color", "Beige"),
  css("c33", "C33. Klasa zamknij: czcionka pogrubiona", ".zamknij", "font-weight", "bold"),
  css("c34", "C34. Klasa zamknij: rozmiar czcionki 40 px", ".zamknij", "font-size", "40px"),
  wPliku("c35", "C35. Kursor pointer na elemencie z klasą zamknij", "styl.css", "\\.zamknij(:hover)?\\s*\\{([^}]*[;\\s])?cursor\\s*:\\s*pointer"),

  // ---- Skrypt ----
  { id: "j1", name: "J1. Skrypt JavaScript, strona bez błędów", points: 1, type: "no_js_errors", page: P },
  // Przynajmniej jedna funkcja lub zmienna, a wśród nazw żadnej 1–2-literowej (poza i, j, e) ani typu funkcja1.
  wPliku("j2", "J2. Znaczące nazwy zmiennych i funkcji", "skrypt.js",
    "^(?![\\s\\S]*\\b(function|const|let|var)\\s+((?![ije]\\b)[a-z_$][\\w$]?|(funkcja|function|zmienna|variable|test|func|fun|abc|foo|bar)_?\\d*)\\s*[=(;,])[\\s\\S]*\\b(function|const|let|var)\\s+[a-z_$][\\w$]{3,}"),
  interakcja("j3", "J3. Klik w miniaturę telefon2 podmienia obraz główny", [miniatura(2)], zObrazem(GLOWNY, 2)),
  interakcja("j4", "J4. Klik w miniaturę telefon3 podmienia obraz główny", [miniatura(3)], zObrazem(GLOWNY, 3)),
  // Właściwość ustawiona skryptem trafia do atrybutu style ("display: block;").
  interakcja("j5", "J5. Klik w obraz główny otwiera okno", [GLOWNY], '.okno[style*="display"]:not([style*="none"])'),
  interakcja("j6", "J6. Okno dostaje blokowy sposób wyświetlania", [GLOWNY], '.okno[style*="display: block"]'),
  interakcja("j7", "J7. Obraz w oknie ma źródło obrazu głównego", [GLOWNY], zObrazem(".okno img", 1)),
  interakcja("j8", "J8. Po podmianie okno pokazuje podmieniony obraz", [miniatura(3), GLOWNY], zObrazem(".okno img", 3)),
  interakcja("j9", "J9. Klik w × usuwa okno (display: none)", [GLOWNY, ".zamknij"], '.okno[style*="display: none"]'),
];

export const TASK = {
  title: "Karta produktu: telefon (HTML/CSS/JS)",
  summary: "Strona produktu z galerią miniatur i oknem powiększenia, według arkusza INF.03 z czerwca 2026.",
  content_md: SHEET,
  files: FILES,
  reference_files: REFERENCE,
  auto_tests: TESTS,
  manual_criteria: [],
  default_minutes: 90,
  allow_new_files: false,
  student_can_run_tests: false,
};

zapiszMigracje(import.meta, {
  plik: "059_praktyka_karta_produktu.sql",
  zrodlo: "karta-produktu",
  arkusz: "INF.03-03-26.06-SG",
  TASK,
});
