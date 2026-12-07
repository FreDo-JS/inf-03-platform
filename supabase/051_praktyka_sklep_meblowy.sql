-- =============================================================================
-- 051_praktyka_sklep_meblowy.sql — zadanie praktyczne „Sklep meblowy (HTML/CSS/JS)"
--
-- Uruchom po 047_praktyka_zero_jedynkowo.sql.
--
-- PLIK JEST GENEROWANY — nie edytuj go ręcznie.
-- Źródło: scripts/praktyka/sklep-meblowy.mjs → node scripts/praktyka/sklep-meblowy.mjs
--
-- Część „Witryna internetowa" arkusza INF.03-10-24.06-SG na motywie sklepu
-- meblowego. Każdy myślnik arkusza = 1 pkt: 54 testów automatycznych
-- + 2 kryteria ręczne = 56 pkt.
-- =============================================================================

do $$
begin
  if to_regclass('public.practical_tasks') is null then
    raise exception 'Brakuje migracji 006_practical.sql — uruchom migracje po kolei przed 051.';
  end if;
  if to_regprocedure('public.practical_tasks_points_one()') is null then
    raise exception 'Brakuje migracji 047_praktyka_zero_jedynkowo.sql — uruchom ją przed 051.';
  end if;
end $$;

-- Ponowne uruchomienie aktualizuje zadanie zamiast dodawać drugie o tym samym
-- tytule. Sesje wskazują zadanie przez id, więc poprawka treści nie zrywa powiązań.
insert into practical_tasks (
  title, summary, content_md, files, reference_files, auto_tests, manual_criteria,
  default_minutes, allow_new_files, student_can_run_tests, is_ready
)
select
  'Sklep meblowy (HTML/CSS/JS)',
  'Strona „Nasz zespół” sklepu meblowego wg arkusza INF.03 z czerwca 2024: banery, trzy karty pracowników, cytaty przełączane skryptem. Każdy myślnik = 1 pkt.',
  '# Sklep meblowy — strona „Nasz zespół”

Sklep meblowy chce pokazać na stronie swoich pracowników i opinie klientów.
Zadanie odpowiada części **Witryna internetowa** arkusza INF.03 (czerwiec 2024).

| | |
|---|---|
| **Czas** | 90 minut |
| **Pliki** | `pracownicy.html`, `styl.css`, `skrypt.js` |
| **Materiały** | `tekstyNaStrone.txt` — teksty kart, cytaty i adresy obrazów |
| **Ocena** | **każdy myślnik = 1 pkt** (spełnia albo nie spełnia) |

Kod z `tekstyNaStrone.txt` kopiuj — nie przepisuj. Podgląd strony otworzysz
przyciskiem **Uruchom**.

## Układ strony (obraz poglądowy)

```
+--------------------------------+--------------------------------+
|  [logo]                        |  N a s z   z e s p ó ł         |  ← dwa banery obok siebie
+--------------------------------+--------------------------------+
| +------------+  +------------+  +------------+                  |
| |   obraz    |  |   obraz    |  |   obraz    |                  |
| | Imię (h2)  |  | Imię (h2)  |  | Imię (h2)  |                  |  ← blok główny:
| | Stan. (h3) |  | Stan. (h3) |  | Stan. (h3) |                  |    trzy karty obok siebie
| | opis       |  | opis       |  | opis       |                  |
| | telefon    |  | telefon    |  | telefon    |                  |
| | [Kontakt]  |  | [Kontakt]  |  | [Kontakt]  |                  |
| +------------+  +------------+  +------------+                  |
+-----------------------------------------------------------------+
|          „Treść cytatu…”    (kliknięcie → następny cytat)       |  ← blok cytatów
|                         Imię                                    |
+-----------------------------------------------------------------+
| Stronę wykonał: …                                               |  ← stopka
+-----------------------------------------------------------------+
```

---

## 1. Witryna internetowa — `pracownicy.html`

**Dokument**

- **W1.** Strona jest zapisana w języku HTML5 (deklaracja `<!DOCTYPE html>`).
- **W2.** Język zawartości strony ustawiony na polski.
- **W3.** Jawnie zastosowane kodowanie polskich znaków UTF-8.
- **W4.** Tytuł strony widoczny na karcie przeglądarki: **Nasz zespół**.
- **W5.** Arkusz stylów `styl.css` prawidłowo połączony z kodem strony.

**Układ bloków**

- **W6.** Podział strony **wyłącznie znacznikami semantycznymi**, bezpośrednio w `<body>`, w tej kolejności:
  `<header>` (baner 1), `<header>` (baner 2), `<main>` (blok główny), `<section>` (blok cytatów),
  `<footer>` (stopka).
- **W7.** Wygląd układu bloków jest zgodny z obrazem poglądowym (banery obok siebie, karty obok siebie,
  cytaty i stopka pod spodem). *Ocenia nauczyciel.*

**Banery**

- **W8.** Pierwszy baner: obraz logo z tekstem alternatywnym **logo sklepu**.
- **W9.** Drugi baner: nagłówek pierwszego stopnia o treści **Nasz zespół**.

**Blok główny — karty pracowników**

- **W10.** W bloku głównym są **trzy** karty pracowników — każda to znacznik `<article>`.
- **W11.** Dane kart (imiona i nazwiska) są skopiowane z `tekstyNaStrone.txt`, w kolejności jak w pliku.
- **W12.** Każda karta ma obraz z niepustym tekstem alternatywnym.
- **W13.** Każda karta ma imię i nazwisko w nagłówku **drugiego** stopnia.
- **W14.** Każda karta ma stanowisko w nagłówku **trzeciego** stopnia.
- **W15.** Każda karta ma opis i numer telefonu w **dwóch** paragrafach.
- **W16.** Każda karta ma nagłówek **piątego** stopnia z odnośnikiem pocztowym (`mailto:`) do adresu e-mail
  tej osoby.
- **W17.** Treść odnośnika pocztowego to **Kontakt**.

**Blok cytatów**

- **W18.** Trzy cytaty skopiowane z `tekstyNaStrone.txt`, każdy w znaczniku `<blockquote>`; imię w paragrafie
  wewnątrz cytatu.
- **W19.** Treść cytatu jest zapisana w cudzysłowie („…”).
- **W20.** Kliknięcie cytatu wywołuje funkcję — atrybut `onclick` przy każdym `<blockquote>`.

**Stopka**

- **W21.** Paragraf o treści **Stronę wykonał:**, a po nim Twoje imię i nazwisko.

---

## 2. Styl CSS — `styl.css`

Styl jest zdefiniowany **w całości** w pliku `styl.css`.

**Cała strona**

- **C1.** Domyślnie dla wszystkich elementów krój czcionki **Bookman Old Style**, a gdy go brak — **serif**.

**Banery** (oba bloki)

- **C2.** Kolor tła **DarkCyan**.
- **C3.** Biały kolor czcionki.
- **C4.** Szerokość **50%**.
- **C5.** Wysokość **100 px**.
- **C6.** Odstępy między literami **15 px**.

**Stopka**

- **C7.** Kolor tła **DarkCyan**.
- **C8.** Biały kolor czcionki.

**Karta pracownika**

- **C9.** Kolor tła **Azure**.
- **C10.** Szerokość **30%**.
- **C11.** Marginesy zewnętrzne **1%**.
- **C12.** Cień bloku: przesunięcie w obu osiach **4 px**, rozmycie **8 px**, kolor **DimGray**.
- **C13.** **Jedynie** obrazy w karcie pracownika mają szerokość **100%** (logo w banerze nie).

**Tekst w kartach**

- **C14.** Paragraf oraz nagłówki drugiego i trzeciego stopnia: marginesy zewnętrzne **15 px**.

**Odnośnik**

- **C15.** Biały kolor czcionki odnośnika.
- **C16.** Styl odnośnika zdefiniowany **wyłącznie selektorem znacznika** `a` (reguła `a { … }`, bez klas
  i bez selektorów potomka) — tak wymaga projekt rozbudowy witryny.

**Nagłówek piątego stopnia**

- **C17.** Kolor tła **Teal**.
- **C18.** Szerokość **100%**.
- **C19.** Wyrównanie tekstu do środka.
- **C20.** Marginesy wewnętrzne: górny i dolny **10 px**, pozostałe **0**.
- **C21.** Po najechaniu kursorem kolor tła zmienia się na **LightSeaGreen**.

**Blok cytatów**

- **C22.** Wyrównanie tekstu do środka.
- **C23.** Marginesy wewnętrzne: górny i dolny **30 px**, pozostałe **0**.
- **C24.** Czcionka pochylona.
- **C25.** Drugi cytat jest usunięty (nie jest wyświetlany).
- **C26.** Trzeci cytat jest usunięty (nie jest wyświetlany).

---

## 3. Skrypt — `skrypt.js`

Podłącz plik na końcu `<body>`: `<script src="skrypt.js"></script>`. Skrypt może być jedną funkcją
z parametrem albo trzema osobnymi funkcjami.

- **J1.** Strona wczytuje się bez błędów JavaScript.
- **J2.** Cytaty są ukrywane i uwidaczniane **zmianą właściwości CSS** `display`
  (np. `element.style.display = "none"`).
- **J3.** Kliknięcie **pierwszego** cytatu: pierwszy cytat jest ukryty.
- **J4.** Kliknięcie **pierwszego** cytatu: drugi cytat jest widoczny (blokowo — `block`).
- **J5.** Kliknięcie **drugiego** cytatu: drugi cytat jest ukryty.
- **J6.** Kliknięcie **drugiego** cytatu: trzeci cytat jest widoczny (blokowo).
- **J7.** Kliknięcie **trzeciego** cytatu: trzeci cytat jest ukryty.
- **J8.** Kliknięcie **trzeciego** cytatu: pierwszy cytat jest widoczny (blokowo).
- **J9.** Znaczące nazwy wszystkich zmiennych i funkcji. *Ocenia nauczyciel.*

---

## Punktacja

| Część | Myślniki | Punkty |
|---|---|---|
| Witryna internetowa (W1–W21) | 21 | 21 |
| Styl CSS (C1–C26) | 26 | 26 |
| Skrypt (J1–J9) | 9 | 9 |
| **Razem** | **56** | **56** |

W7 i J9 ocenia nauczyciel, pozostałe sprawdzają testy automatyczne. Za każdy myślnik jest
**1 punkt albo 0** — bez punktów cząstkowych.
',
  '[
  {
    "name": "pracownicy.html",
    "content": "<!-- Tutaj napisz stronę „Nasz zespół” sklepu meblowego -->\n"
  },
  {
    "name": "styl.css",
    "content": "/* Tutaj napisz style strony */\n"
  },
  {
    "name": "skrypt.js",
    "content": "// Tutaj napisz skrypt przełączający cytaty\n"
  },
  {
    "name": "tekstyNaStrone.txt",
    "content": "TEKSTY I OBRAZY NA STRONĘ „SKLEP MEBLOWY”\n==========================================\nSkopiuj teksty do pliku pracownicy.html. Adresy obrazów (długie napisy\nzaczynające się od data:image/svg+xml) wklej w całości do atrybutu src.\n\nLOGO (pierwszy baner)\n---------------------\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''150'' height=''100'' viewBox=''0 0 150 100''%3E %3Crect x=''15'' y=''38'' width=''120'' height=''34'' rx=''8'' fill=''%23ffffff''/%3E %3Crect x=''5'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''123'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''27'' y=''14'' width=''96'' height=''30'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''18'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3Crect x=''124'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3C/svg%3E\n\nKARTA 1\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23b2dfdb''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%2300796b''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%235d4037''/%3E %3C/svg%3E\n\nImię i nazwisko: Anna Kowalczyk\nStanowisko: Doradca klienta\nOpis: Pomoże dobrać meble do każdego wnętrza i doradzi w wyborze tkanin obiciowych.\nTelefon: tel. 501 234 567\nE-mail: anna.kowalczyk@meble.example\n\nKARTA 2\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23ffe0b2''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%23455a64''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23212121''/%3E %3C/svg%3E\n\nImię i nazwisko: Piotr Nowicki\nStanowisko: Projektant wnętrz\nOpis: Przygotuje projekt kuchni lub salonu w 3D i dopasuje meble na wymiar.\nTelefon: tel. 502 345 678\nE-mail: piotr.nowicki@meble.example\n\nKARTA 3\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23e1bee7''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%238e24aa''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23bf360c''/%3E %3C/svg%3E\n\nImię i nazwisko: Katarzyna Wiśniewska\nStanowisko: Kierownik sklepu\nOpis: Odpowiada za zamówienia, terminowe dostawy i montaż mebli u klienta.\nTelefon: tel. 503 456 789\nE-mail: katarzyna.wisniewska@meble.example\n\nCYTATY\n------\n1. „Dom to nie meble, ale to meble sprawiają, że czujemy się w nim jak w domu.”\n   Marta\n\n2. „Szafa na wymiar zmieściła się co do centymetra. Polecam każdemu!”\n   Tomasz\n\n3. „Szybka dostawa, sprawny montaż i bardzo miła obsługa.”\n   Ewa\n"
  }
]'::jsonb,
  '[
  {
    "name": "pracownicy.html",
    "content": "<!DOCTYPE html>\n<html lang=\"pl\">\n<head>\n  <meta charset=\"UTF-8\">\n  <title>Nasz zespół</title>\n  <link rel=\"stylesheet\" href=\"styl.css\">\n</head>\n<body>\n  <header>\n    <img src=\"data:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''150'' height=''100'' viewBox=''0 0 150 100''%3E %3Crect x=''15'' y=''38'' width=''120'' height=''34'' rx=''8'' fill=''%23ffffff''/%3E %3Crect x=''5'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''123'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''27'' y=''14'' width=''96'' height=''30'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''18'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3Crect x=''124'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3C/svg%3E\" alt=\"logo sklepu\">\n  </header>\n  <header>\n    <h1>Nasz zespół</h1>\n  </header>\n  <main>\n    <article>\n      <img src=\"data:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23b2dfdb''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%2300796b''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%235d4037''/%3E %3C/svg%3E\" alt=\"Anna Kowalczyk — doradca klienta\">\n      <h2>Anna Kowalczyk</h2>\n      <h3>Doradca klienta</h3>\n      <p>Pomoże dobrać meble do każdego wnętrza i doradzi w wyborze tkanin obiciowych.</p>\n      <p>tel. 501 234 567</p>\n      <h5><a href=\"mailto:anna.kowalczyk@meble.example\">Kontakt</a></h5>\n    </article>\n    <article>\n      <img src=\"data:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23ffe0b2''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%23455a64''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23212121''/%3E %3C/svg%3E\" alt=\"Piotr Nowicki — projektant wnętrz\">\n      <h2>Piotr Nowicki</h2>\n      <h3>Projektant wnętrz</h3>\n      <p>Przygotuje projekt kuchni lub salonu w 3D i dopasuje meble na wymiar.</p>\n      <p>tel. 502 345 678</p>\n      <h5><a href=\"mailto:piotr.nowicki@meble.example\">Kontakt</a></h5>\n    </article>\n    <article>\n      <img src=\"data:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23e1bee7''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%238e24aa''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23bf360c''/%3E %3C/svg%3E\" alt=\"Katarzyna Wiśniewska — kierownik sklepu\">\n      <h2>Katarzyna Wiśniewska</h2>\n      <h3>Kierownik sklepu</h3>\n      <p>Odpowiada za zamówienia, terminowe dostawy i montaż mebli u klienta.</p>\n      <p>tel. 503 456 789</p>\n      <h5><a href=\"mailto:katarzyna.wisniewska@meble.example\">Kontakt</a></h5>\n    </article>\n  </main>\n  <section>\n    <blockquote onclick=\"pokazNastepnyCytat(0)\">\n      „Dom to nie meble, ale to meble sprawiają, że czujemy się w nim jak w domu.”\n      <p>Marta</p>\n    </blockquote>\n    <blockquote onclick=\"pokazNastepnyCytat(1)\">\n      „Szafa na wymiar zmieściła się co do centymetra. Polecam każdemu!”\n      <p>Tomasz</p>\n    </blockquote>\n    <blockquote onclick=\"pokazNastepnyCytat(2)\">\n      „Szybka dostawa, sprawny montaż i bardzo miła obsługa.”\n      <p>Ewa</p>\n    </blockquote>\n  </section>\n  <footer>\n    <p>Stronę wykonał: Jan Kowalski</p>\n  </footer>\n  <script src=\"skrypt.js\"></script>\n</body>\n</html>\n"
  },
  {
    "name": "styl.css",
    "content": "* {\n  font-family: \"Bookman Old Style\", serif;\n}\n\nheader {\n  background-color: DarkCyan;\n  color: white;\n  width: 50%;\n  height: 100px;\n  letter-spacing: 15px;\n  float: left;\n}\n\nmain {\n  clear: both;\n  overflow: hidden;\n}\n\nfooter {\n  background-color: DarkCyan;\n  color: white;\n}\n\narticle {\n  background-color: Azure;\n  width: 30%;\n  margin: 1%;\n  box-shadow: 4px 4px 8px DimGray;\n  float: left;\n}\n\narticle img {\n  width: 100%;\n}\n\np, h2, h3 {\n  margin: 15px;\n}\n\na {\n  color: white;\n}\n\nh5 {\n  background-color: Teal;\n  width: 100%;\n  text-align: center;\n  padding: 10px 0;\n}\n\nh5:hover {\n  background-color: LightSeaGreen;\n}\n\nsection {\n  text-align: center;\n  padding: 30px 0;\n  font-style: italic;\n}\n\nsection blockquote:nth-of-type(2),\nsection blockquote:nth-of-type(3) {\n  display: none;\n}\n"
  },
  {
    "name": "skrypt.js",
    "content": "// Ukrywa kliknięty cytat i pokazuje następny (po trzecim wraca pierwszy).\nfunction pokazNastepnyCytat(numerCytatu) {\n  const cytaty = document.querySelectorAll(\"section blockquote\");\n  const numerNastepnego = (numerCytatu + 1) % cytaty.length;\n  cytaty[numerCytatu].style.display = \"none\";\n  cytaty[numerNastepnego].style.display = \"block\";\n}\n"
  },
  {
    "name": "tekstyNaStrone.txt",
    "content": "TEKSTY I OBRAZY NA STRONĘ „SKLEP MEBLOWY”\n==========================================\nSkopiuj teksty do pliku pracownicy.html. Adresy obrazów (długie napisy\nzaczynające się od data:image/svg+xml) wklej w całości do atrybutu src.\n\nLOGO (pierwszy baner)\n---------------------\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''150'' height=''100'' viewBox=''0 0 150 100''%3E %3Crect x=''15'' y=''38'' width=''120'' height=''34'' rx=''8'' fill=''%23ffffff''/%3E %3Crect x=''5'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''123'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''27'' y=''14'' width=''96'' height=''30'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''18'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3Crect x=''124'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3C/svg%3E\n\nKARTA 1\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23b2dfdb''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%2300796b''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%235d4037''/%3E %3C/svg%3E\n\nImię i nazwisko: Anna Kowalczyk\nStanowisko: Doradca klienta\nOpis: Pomoże dobrać meble do każdego wnętrza i doradzi w wyborze tkanin obiciowych.\nTelefon: tel. 501 234 567\nE-mail: anna.kowalczyk@meble.example\n\nKARTA 2\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23ffe0b2''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%23455a64''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23212121''/%3E %3C/svg%3E\n\nImię i nazwisko: Piotr Nowicki\nStanowisko: Projektant wnętrz\nOpis: Przygotuje projekt kuchni lub salonu w 3D i dopasuje meble na wymiar.\nTelefon: tel. 502 345 678\nE-mail: piotr.nowicki@meble.example\n\nKARTA 3\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23e1bee7''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%238e24aa''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23bf360c''/%3E %3C/svg%3E\n\nImię i nazwisko: Katarzyna Wiśniewska\nStanowisko: Kierownik sklepu\nOpis: Odpowiada za zamówienia, terminowe dostawy i montaż mebli u klienta.\nTelefon: tel. 503 456 789\nE-mail: katarzyna.wisniewska@meble.example\n\nCYTATY\n------\n1. „Dom to nie meble, ale to meble sprawiają, że czujemy się w nim jak w domu.”\n   Marta\n\n2. „Szafa na wymiar zmieściła się co do centymetra. Polecam każdemu!”\n   Tomasz\n\n3. „Szybka dostawa, sprawny montaż i bardzo miła obsługa.”\n   Ewa\n"
  }
]'::jsonb,
  '[
  {
    "id": "w1",
    "name": "W1. Deklaracja HTML5 <!DOCTYPE html>",
    "points": 1,
    "type": "file_content",
    "file": "pracownicy.html",
    "mode": "regex",
    "value": "^\\s*<!DOCTYPE\\s+html\\s*>",
    "ignoreCase": true
  },
  {
    "id": "w2",
    "name": "W2. Język strony: polski (lang=\"pl\")",
    "points": 1,
    "type": "html_lang_doctype",
    "page": "pracownicy.html",
    "lang": "pl"
  },
  {
    "id": "w3",
    "name": "W3. Kodowanie UTF-8 (meta charset)",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "meta[charset=\"utf-8\" i]",
    "min": 1,
    "max": 1
  },
  {
    "id": "w4",
    "name": "W4. Tytuł strony: Nasz zespół",
    "points": 1,
    "type": "selector_text",
    "page": "pracownicy.html",
    "selector": "title",
    "mode": "equals",
    "value": "Nasz zespół"
  },
  {
    "id": "w5",
    "name": "W5. Arkusz styl.css połączony ze stroną",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "style[data-inf03-file=\"styl.css\"]",
    "min": 1,
    "max": 1
  },
  {
    "id": "w6",
    "name": "W6. Bloki semantyczne: header, header, main, section, footer",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "body > header:first-of-type + header + main + section + footer",
    "min": 1,
    "max": 1
  },
  {
    "id": "w8",
    "name": "W8. Pierwszy baner: logo z alt „logo sklepu”",
    "points": 1,
    "type": "selector_attribute",
    "page": "pracownicy.html",
    "selector": "body > header:first-of-type img",
    "attribute": "alt",
    "mode": "equals",
    "value": "logo sklepu"
  },
  {
    "id": "w9",
    "name": "W9. Drugi baner: h1 „Nasz zespół”",
    "points": 1,
    "type": "selector_text",
    "page": "pracownicy.html",
    "selector": "body > header:nth-of-type(2) > h1",
    "mode": "equals",
    "value": "Nasz zespół"
  },
  {
    "id": "w10",
    "name": "W10. Trzy karty pracowników (article) w bloku głównym",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main > article",
    "min": 3,
    "max": 3
  },
  {
    "id": "w11",
    "name": "W11. Dane kart skopiowane z pliku (imiona w kolejności)",
    "points": 1,
    "type": "file_content",
    "file": "pracownicy.html",
    "mode": "regex",
    "value": "Anna\\s+Kowalczyk[\\s\\S]*Piotr\\s+Nowicki[\\s\\S]*Katarzyna\\s+Wiśniewska"
  },
  {
    "id": "w12",
    "name": "W12. Obraz z tekstem alternatywnym w każdej karcie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main img[alt]:not([alt=\"\"])",
    "min": 3,
    "max": 3
  },
  {
    "id": "w13",
    "name": "W13. Imię i nazwisko w h2 w każdej karcie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main h2",
    "min": 3,
    "max": 3
  },
  {
    "id": "w14",
    "name": "W14. Stanowisko w h3 w każdej karcie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main h3",
    "min": 3,
    "max": 3
  },
  {
    "id": "w15",
    "name": "W15. Opis i telefon w dwóch paragrafach w każdej karcie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main p",
    "min": 6,
    "max": 6
  },
  {
    "id": "w16",
    "name": "W16. Odnośnik mailto: w h5 w każdej karcie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main h5 > a[href^=\"mailto:\"]",
    "min": 3,
    "max": 3
  },
  {
    "id": "w17",
    "name": "W17. Treść odnośnika pocztowego: Kontakt",
    "points": 1,
    "type": "selector_text",
    "page": "pracownicy.html",
    "selector": "main h5 > a",
    "mode": "equals",
    "value": "Kontakt"
  },
  {
    "id": "w18",
    "name": "W18. Trzy cytaty w blockquote, imię w paragrafie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "blockquote > p",
    "min": 3,
    "max": 3
  },
  {
    "id": "w19",
    "name": "W19. Treść cytatu w cudzysłowie",
    "points": 1,
    "type": "selector_text",
    "page": "pracownicy.html",
    "selector": "blockquote:nth-of-type(1)",
    "mode": "regex",
    "value": "[„\"“][^„\"“”]{10,}[”\"]"
  },
  {
    "id": "w20",
    "name": "W20. Każdy cytat ma onclick",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "blockquote[onclick]",
    "min": 3,
    "max": 3
  },
  {
    "id": "w21",
    "name": "W21. Stopka: „Stronę wykonał: ” i imię",
    "points": 1,
    "type": "selector_text",
    "page": "pracownicy.html",
    "selector": "footer > p",
    "mode": "regex",
    "value": "^Stronę wykonał: \\S+"
  },
  {
    "id": "c1",
    "name": "C1. Czcionka: Bookman Old Style, serif",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main h3",
    "property": "font-family",
    "expected": "\"Bookman Old Style\", serif"
  },
  {
    "id": "c2",
    "name": "C2. Banery: tło DarkCyan",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "body > header:nth-of-type(2)",
    "property": "background-color",
    "expected": "DarkCyan"
  },
  {
    "id": "c3",
    "name": "C3. Banery: biała czcionka",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "body > header:nth-of-type(2)",
    "property": "color",
    "expected": "white"
  },
  {
    "id": "c4",
    "name": "C4. Banery: szerokość 50%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "header[^{}]*\\{[^}]*\\bwidth\\s*:\\s*50%",
    "ignoreCase": true
  },
  {
    "id": "c5",
    "name": "C5. Banery: wysokość 100 px",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "body > header:first-of-type",
    "property": "height",
    "expected": "100px"
  },
  {
    "id": "c6",
    "name": "C6. Banery: odstępy między literami 15 px",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "body > header:nth-of-type(2)",
    "property": "letter-spacing",
    "expected": "15px"
  },
  {
    "id": "c7",
    "name": "C7. Stopka: tło DarkCyan",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "footer",
    "property": "background-color",
    "expected": "DarkCyan"
  },
  {
    "id": "c8",
    "name": "C8. Stopka: biała czcionka",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "footer",
    "property": "color",
    "expected": "white"
  },
  {
    "id": "c9",
    "name": "C9. Karta: tło Azure",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main > :first-child",
    "property": "background-color",
    "expected": "Azure"
  },
  {
    "id": "c10",
    "name": "C10. Karta: szerokość 30%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "\\{[^}]*\\bwidth\\s*:\\s*30%",
    "ignoreCase": true
  },
  {
    "id": "c11",
    "name": "C11. Karta: marginesy zewnętrzne 1%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "\\{[^}]*\\bmargin\\s*:\\s*1%\\s*[;}]",
    "ignoreCase": true
  },
  {
    "id": "c12",
    "name": "C12. Karta: cień 4px 4px 8px DimGray",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main > :first-child",
    "property": "box-shadow",
    "expected": "4px 4px 8px DimGray"
  },
  {
    "id": "c13",
    "name": "C13. Tylko obrazy w karcie: szerokość 100%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "[\\w\\].#)-]\\s+img\\s*\\{[^}]*\\bwidth\\s*:\\s*100%",
    "ignoreCase": true
  },
  {
    "id": "c14",
    "name": "C14. p, h2, h3: marginesy zewnętrzne 15 px",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main h3",
    "property": "margin-left",
    "expected": "15px"
  },
  {
    "id": "c15",
    "name": "C15. Odnośnik: biała czcionka",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main a",
    "property": "color",
    "expected": "white"
  },
  {
    "id": "c16",
    "name": "C16. Styl odnośnika tylko selektorem znacznika a",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "(^|\\})\\s*a\\s*\\{[^}]*\\bcolor\\s*:",
    "ignoreCase": true
  },
  {
    "id": "c17",
    "name": "C17. h5: tło Teal",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main h5",
    "property": "background-color",
    "expected": "Teal"
  },
  {
    "id": "c18",
    "name": "C18. h5: szerokość 100%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "h5\\s*\\{[^}]*\\bwidth\\s*:\\s*100%",
    "ignoreCase": true
  },
  {
    "id": "c19",
    "name": "C19. h5: tekst wyrównany do środka",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main h5",
    "property": "text-align",
    "expected": "center"
  },
  {
    "id": "c20",
    "name": "C20. h5: marginesy wewnętrzne 10 px góra i dół",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main h5",
    "property": "padding-bottom",
    "expected": "10px"
  },
  {
    "id": "c21",
    "name": "C21. h5 po najechaniu: tło LightSeaGreen",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "h5:hover\\s*\\{[^}]*background(-color)?\\s*:\\s*(lightseagreen|#20b2aa)",
    "ignoreCase": true
  },
  {
    "id": "c22",
    "name": "C22. Cytaty: tekst wyrównany do środka",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": ":has(> blockquote)",
    "property": "text-align",
    "expected": "center"
  },
  {
    "id": "c23",
    "name": "C23. Cytaty: marginesy wewnętrzne 30 px góra i dół",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": ":has(> blockquote)",
    "property": "padding-top",
    "expected": "30px"
  },
  {
    "id": "c24",
    "name": "C24. Cytaty: czcionka pochylona",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": ":has(> blockquote)",
    "property": "font-style",
    "expected": "italic"
  },
  {
    "id": "c25",
    "name": "C25. Drugi cytat ukryty",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "blockquote:nth-of-type(2)",
    "property": "display",
    "expected": "none"
  },
  {
    "id": "c26",
    "name": "C26. Trzeci cytat ukryty",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "blockquote:nth-of-type(3)",
    "property": "display",
    "expected": "none"
  },
  {
    "id": "j1",
    "name": "J1. Strona bez błędów JavaScript",
    "points": 1,
    "type": "no_js_errors",
    "page": "pracownicy.html"
  },
  {
    "id": "j2",
    "name": "J2. Skrypt zmienia właściwość CSS display",
    "points": 1,
    "type": "file_content",
    "file": "skrypt.js",
    "mode": "regex",
    "value": "\\.style\\.display\\s*="
  },
  {
    "id": "j3",
    "name": "J3. Klik w 1. cytat: pierwszy ukryty",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(1)[style*=\"display\"][style*=\"none\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j4",
    "name": "J4. Klik w 1. cytat: drugi widoczny (block)",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(2)[style*=\"display\"][style*=\"block\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j5",
    "name": "J5. Klik w 2. cytat: drugi ukryty",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(2)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(2)[style*=\"display\"][style*=\"none\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j6",
    "name": "J6. Klik w 2. cytat: trzeci widoczny (block)",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(2)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(3)[style*=\"display\"][style*=\"block\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j7",
    "name": "J7. Klik w 3. cytat: trzeci ukryty",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(2)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(3)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(3)[style*=\"display\"][style*=\"none\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j8",
    "name": "J8. Klik w 3. cytat: pierwszy widoczny (block)",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(2)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(3)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(1)[style*=\"display\"][style*=\"block\"]",
      "mode": "exists"
    }
  }
]'::jsonb,
  '[
  {
    "id": "w7",
    "name": "W7. Układ bloków zgodny z obrazem poglądowym",
    "description": "Banery obok siebie, trzy karty obok siebie, pod nimi cytaty i stopka.",
    "points": 1
  },
  {
    "id": "j9",
    "name": "J9. Znaczące nazwy zmiennych i funkcji",
    "description": "Nazwy mówią, do czego służą (np. pokazNastepnyCytat, cytaty), a nie x, f1, a.",
    "points": 1
  }
]'::jsonb,
  90,
  false,
  false,
  true
where not exists (select 1 from practical_tasks where title = 'Sklep meblowy (HTML/CSS/JS)');

update practical_tasks set
  summary = 'Strona „Nasz zespół” sklepu meblowego wg arkusza INF.03 z czerwca 2024: banery, trzy karty pracowników, cytaty przełączane skryptem. Każdy myślnik = 1 pkt.',
  content_md = '# Sklep meblowy — strona „Nasz zespół”

Sklep meblowy chce pokazać na stronie swoich pracowników i opinie klientów.
Zadanie odpowiada części **Witryna internetowa** arkusza INF.03 (czerwiec 2024).

| | |
|---|---|
| **Czas** | 90 minut |
| **Pliki** | `pracownicy.html`, `styl.css`, `skrypt.js` |
| **Materiały** | `tekstyNaStrone.txt` — teksty kart, cytaty i adresy obrazów |
| **Ocena** | **każdy myślnik = 1 pkt** (spełnia albo nie spełnia) |

Kod z `tekstyNaStrone.txt` kopiuj — nie przepisuj. Podgląd strony otworzysz
przyciskiem **Uruchom**.

## Układ strony (obraz poglądowy)

```
+--------------------------------+--------------------------------+
|  [logo]                        |  N a s z   z e s p ó ł         |  ← dwa banery obok siebie
+--------------------------------+--------------------------------+
| +------------+  +------------+  +------------+                  |
| |   obraz    |  |   obraz    |  |   obraz    |                  |
| | Imię (h2)  |  | Imię (h2)  |  | Imię (h2)  |                  |  ← blok główny:
| | Stan. (h3) |  | Stan. (h3) |  | Stan. (h3) |                  |    trzy karty obok siebie
| | opis       |  | opis       |  | opis       |                  |
| | telefon    |  | telefon    |  | telefon    |                  |
| | [Kontakt]  |  | [Kontakt]  |  | [Kontakt]  |                  |
| +------------+  +------------+  +------------+                  |
+-----------------------------------------------------------------+
|          „Treść cytatu…”    (kliknięcie → następny cytat)       |  ← blok cytatów
|                         Imię                                    |
+-----------------------------------------------------------------+
| Stronę wykonał: …                                               |  ← stopka
+-----------------------------------------------------------------+
```

---

## 1. Witryna internetowa — `pracownicy.html`

**Dokument**

- **W1.** Strona jest zapisana w języku HTML5 (deklaracja `<!DOCTYPE html>`).
- **W2.** Język zawartości strony ustawiony na polski.
- **W3.** Jawnie zastosowane kodowanie polskich znaków UTF-8.
- **W4.** Tytuł strony widoczny na karcie przeglądarki: **Nasz zespół**.
- **W5.** Arkusz stylów `styl.css` prawidłowo połączony z kodem strony.

**Układ bloków**

- **W6.** Podział strony **wyłącznie znacznikami semantycznymi**, bezpośrednio w `<body>`, w tej kolejności:
  `<header>` (baner 1), `<header>` (baner 2), `<main>` (blok główny), `<section>` (blok cytatów),
  `<footer>` (stopka).
- **W7.** Wygląd układu bloków jest zgodny z obrazem poglądowym (banery obok siebie, karty obok siebie,
  cytaty i stopka pod spodem). *Ocenia nauczyciel.*

**Banery**

- **W8.** Pierwszy baner: obraz logo z tekstem alternatywnym **logo sklepu**.
- **W9.** Drugi baner: nagłówek pierwszego stopnia o treści **Nasz zespół**.

**Blok główny — karty pracowników**

- **W10.** W bloku głównym są **trzy** karty pracowników — każda to znacznik `<article>`.
- **W11.** Dane kart (imiona i nazwiska) są skopiowane z `tekstyNaStrone.txt`, w kolejności jak w pliku.
- **W12.** Każda karta ma obraz z niepustym tekstem alternatywnym.
- **W13.** Każda karta ma imię i nazwisko w nagłówku **drugiego** stopnia.
- **W14.** Każda karta ma stanowisko w nagłówku **trzeciego** stopnia.
- **W15.** Każda karta ma opis i numer telefonu w **dwóch** paragrafach.
- **W16.** Każda karta ma nagłówek **piątego** stopnia z odnośnikiem pocztowym (`mailto:`) do adresu e-mail
  tej osoby.
- **W17.** Treść odnośnika pocztowego to **Kontakt**.

**Blok cytatów**

- **W18.** Trzy cytaty skopiowane z `tekstyNaStrone.txt`, każdy w znaczniku `<blockquote>`; imię w paragrafie
  wewnątrz cytatu.
- **W19.** Treść cytatu jest zapisana w cudzysłowie („…”).
- **W20.** Kliknięcie cytatu wywołuje funkcję — atrybut `onclick` przy każdym `<blockquote>`.

**Stopka**

- **W21.** Paragraf o treści **Stronę wykonał:**, a po nim Twoje imię i nazwisko.

---

## 2. Styl CSS — `styl.css`

Styl jest zdefiniowany **w całości** w pliku `styl.css`.

**Cała strona**

- **C1.** Domyślnie dla wszystkich elementów krój czcionki **Bookman Old Style**, a gdy go brak — **serif**.

**Banery** (oba bloki)

- **C2.** Kolor tła **DarkCyan**.
- **C3.** Biały kolor czcionki.
- **C4.** Szerokość **50%**.
- **C5.** Wysokość **100 px**.
- **C6.** Odstępy między literami **15 px**.

**Stopka**

- **C7.** Kolor tła **DarkCyan**.
- **C8.** Biały kolor czcionki.

**Karta pracownika**

- **C9.** Kolor tła **Azure**.
- **C10.** Szerokość **30%**.
- **C11.** Marginesy zewnętrzne **1%**.
- **C12.** Cień bloku: przesunięcie w obu osiach **4 px**, rozmycie **8 px**, kolor **DimGray**.
- **C13.** **Jedynie** obrazy w karcie pracownika mają szerokość **100%** (logo w banerze nie).

**Tekst w kartach**

- **C14.** Paragraf oraz nagłówki drugiego i trzeciego stopnia: marginesy zewnętrzne **15 px**.

**Odnośnik**

- **C15.** Biały kolor czcionki odnośnika.
- **C16.** Styl odnośnika zdefiniowany **wyłącznie selektorem znacznika** `a` (reguła `a { … }`, bez klas
  i bez selektorów potomka) — tak wymaga projekt rozbudowy witryny.

**Nagłówek piątego stopnia**

- **C17.** Kolor tła **Teal**.
- **C18.** Szerokość **100%**.
- **C19.** Wyrównanie tekstu do środka.
- **C20.** Marginesy wewnętrzne: górny i dolny **10 px**, pozostałe **0**.
- **C21.** Po najechaniu kursorem kolor tła zmienia się na **LightSeaGreen**.

**Blok cytatów**

- **C22.** Wyrównanie tekstu do środka.
- **C23.** Marginesy wewnętrzne: górny i dolny **30 px**, pozostałe **0**.
- **C24.** Czcionka pochylona.
- **C25.** Drugi cytat jest usunięty (nie jest wyświetlany).
- **C26.** Trzeci cytat jest usunięty (nie jest wyświetlany).

---

## 3. Skrypt — `skrypt.js`

Podłącz plik na końcu `<body>`: `<script src="skrypt.js"></script>`. Skrypt może być jedną funkcją
z parametrem albo trzema osobnymi funkcjami.

- **J1.** Strona wczytuje się bez błędów JavaScript.
- **J2.** Cytaty są ukrywane i uwidaczniane **zmianą właściwości CSS** `display`
  (np. `element.style.display = "none"`).
- **J3.** Kliknięcie **pierwszego** cytatu: pierwszy cytat jest ukryty.
- **J4.** Kliknięcie **pierwszego** cytatu: drugi cytat jest widoczny (blokowo — `block`).
- **J5.** Kliknięcie **drugiego** cytatu: drugi cytat jest ukryty.
- **J6.** Kliknięcie **drugiego** cytatu: trzeci cytat jest widoczny (blokowo).
- **J7.** Kliknięcie **trzeciego** cytatu: trzeci cytat jest ukryty.
- **J8.** Kliknięcie **trzeciego** cytatu: pierwszy cytat jest widoczny (blokowo).
- **J9.** Znaczące nazwy wszystkich zmiennych i funkcji. *Ocenia nauczyciel.*

---

## Punktacja

| Część | Myślniki | Punkty |
|---|---|---|
| Witryna internetowa (W1–W21) | 21 | 21 |
| Styl CSS (C1–C26) | 26 | 26 |
| Skrypt (J1–J9) | 9 | 9 |
| **Razem** | **56** | **56** |

W7 i J9 ocenia nauczyciel, pozostałe sprawdzają testy automatyczne. Za każdy myślnik jest
**1 punkt albo 0** — bez punktów cząstkowych.
',
  files = '[
  {
    "name": "pracownicy.html",
    "content": "<!-- Tutaj napisz stronę „Nasz zespół” sklepu meblowego -->\n"
  },
  {
    "name": "styl.css",
    "content": "/* Tutaj napisz style strony */\n"
  },
  {
    "name": "skrypt.js",
    "content": "// Tutaj napisz skrypt przełączający cytaty\n"
  },
  {
    "name": "tekstyNaStrone.txt",
    "content": "TEKSTY I OBRAZY NA STRONĘ „SKLEP MEBLOWY”\n==========================================\nSkopiuj teksty do pliku pracownicy.html. Adresy obrazów (długie napisy\nzaczynające się od data:image/svg+xml) wklej w całości do atrybutu src.\n\nLOGO (pierwszy baner)\n---------------------\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''150'' height=''100'' viewBox=''0 0 150 100''%3E %3Crect x=''15'' y=''38'' width=''120'' height=''34'' rx=''8'' fill=''%23ffffff''/%3E %3Crect x=''5'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''123'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''27'' y=''14'' width=''96'' height=''30'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''18'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3Crect x=''124'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3C/svg%3E\n\nKARTA 1\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23b2dfdb''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%2300796b''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%235d4037''/%3E %3C/svg%3E\n\nImię i nazwisko: Anna Kowalczyk\nStanowisko: Doradca klienta\nOpis: Pomoże dobrać meble do każdego wnętrza i doradzi w wyborze tkanin obiciowych.\nTelefon: tel. 501 234 567\nE-mail: anna.kowalczyk@meble.example\n\nKARTA 2\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23ffe0b2''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%23455a64''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23212121''/%3E %3C/svg%3E\n\nImię i nazwisko: Piotr Nowicki\nStanowisko: Projektant wnętrz\nOpis: Przygotuje projekt kuchni lub salonu w 3D i dopasuje meble na wymiar.\nTelefon: tel. 502 345 678\nE-mail: piotr.nowicki@meble.example\n\nKARTA 3\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23e1bee7''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%238e24aa''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23bf360c''/%3E %3C/svg%3E\n\nImię i nazwisko: Katarzyna Wiśniewska\nStanowisko: Kierownik sklepu\nOpis: Odpowiada za zamówienia, terminowe dostawy i montaż mebli u klienta.\nTelefon: tel. 503 456 789\nE-mail: katarzyna.wisniewska@meble.example\n\nCYTATY\n------\n1. „Dom to nie meble, ale to meble sprawiają, że czujemy się w nim jak w domu.”\n   Marta\n\n2. „Szafa na wymiar zmieściła się co do centymetra. Polecam każdemu!”\n   Tomasz\n\n3. „Szybka dostawa, sprawny montaż i bardzo miła obsługa.”\n   Ewa\n"
  }
]'::jsonb,
  reference_files = '[
  {
    "name": "pracownicy.html",
    "content": "<!DOCTYPE html>\n<html lang=\"pl\">\n<head>\n  <meta charset=\"UTF-8\">\n  <title>Nasz zespół</title>\n  <link rel=\"stylesheet\" href=\"styl.css\">\n</head>\n<body>\n  <header>\n    <img src=\"data:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''150'' height=''100'' viewBox=''0 0 150 100''%3E %3Crect x=''15'' y=''38'' width=''120'' height=''34'' rx=''8'' fill=''%23ffffff''/%3E %3Crect x=''5'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''123'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''27'' y=''14'' width=''96'' height=''30'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''18'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3Crect x=''124'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3C/svg%3E\" alt=\"logo sklepu\">\n  </header>\n  <header>\n    <h1>Nasz zespół</h1>\n  </header>\n  <main>\n    <article>\n      <img src=\"data:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23b2dfdb''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%2300796b''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%235d4037''/%3E %3C/svg%3E\" alt=\"Anna Kowalczyk — doradca klienta\">\n      <h2>Anna Kowalczyk</h2>\n      <h3>Doradca klienta</h3>\n      <p>Pomoże dobrać meble do każdego wnętrza i doradzi w wyborze tkanin obiciowych.</p>\n      <p>tel. 501 234 567</p>\n      <h5><a href=\"mailto:anna.kowalczyk@meble.example\">Kontakt</a></h5>\n    </article>\n    <article>\n      <img src=\"data:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23ffe0b2''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%23455a64''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23212121''/%3E %3C/svg%3E\" alt=\"Piotr Nowicki — projektant wnętrz\">\n      <h2>Piotr Nowicki</h2>\n      <h3>Projektant wnętrz</h3>\n      <p>Przygotuje projekt kuchni lub salonu w 3D i dopasuje meble na wymiar.</p>\n      <p>tel. 502 345 678</p>\n      <h5><a href=\"mailto:piotr.nowicki@meble.example\">Kontakt</a></h5>\n    </article>\n    <article>\n      <img src=\"data:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23e1bee7''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%238e24aa''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23bf360c''/%3E %3C/svg%3E\" alt=\"Katarzyna Wiśniewska — kierownik sklepu\">\n      <h2>Katarzyna Wiśniewska</h2>\n      <h3>Kierownik sklepu</h3>\n      <p>Odpowiada za zamówienia, terminowe dostawy i montaż mebli u klienta.</p>\n      <p>tel. 503 456 789</p>\n      <h5><a href=\"mailto:katarzyna.wisniewska@meble.example\">Kontakt</a></h5>\n    </article>\n  </main>\n  <section>\n    <blockquote onclick=\"pokazNastepnyCytat(0)\">\n      „Dom to nie meble, ale to meble sprawiają, że czujemy się w nim jak w domu.”\n      <p>Marta</p>\n    </blockquote>\n    <blockquote onclick=\"pokazNastepnyCytat(1)\">\n      „Szafa na wymiar zmieściła się co do centymetra. Polecam każdemu!”\n      <p>Tomasz</p>\n    </blockquote>\n    <blockquote onclick=\"pokazNastepnyCytat(2)\">\n      „Szybka dostawa, sprawny montaż i bardzo miła obsługa.”\n      <p>Ewa</p>\n    </blockquote>\n  </section>\n  <footer>\n    <p>Stronę wykonał: Jan Kowalski</p>\n  </footer>\n  <script src=\"skrypt.js\"></script>\n</body>\n</html>\n"
  },
  {
    "name": "styl.css",
    "content": "* {\n  font-family: \"Bookman Old Style\", serif;\n}\n\nheader {\n  background-color: DarkCyan;\n  color: white;\n  width: 50%;\n  height: 100px;\n  letter-spacing: 15px;\n  float: left;\n}\n\nmain {\n  clear: both;\n  overflow: hidden;\n}\n\nfooter {\n  background-color: DarkCyan;\n  color: white;\n}\n\narticle {\n  background-color: Azure;\n  width: 30%;\n  margin: 1%;\n  box-shadow: 4px 4px 8px DimGray;\n  float: left;\n}\n\narticle img {\n  width: 100%;\n}\n\np, h2, h3 {\n  margin: 15px;\n}\n\na {\n  color: white;\n}\n\nh5 {\n  background-color: Teal;\n  width: 100%;\n  text-align: center;\n  padding: 10px 0;\n}\n\nh5:hover {\n  background-color: LightSeaGreen;\n}\n\nsection {\n  text-align: center;\n  padding: 30px 0;\n  font-style: italic;\n}\n\nsection blockquote:nth-of-type(2),\nsection blockquote:nth-of-type(3) {\n  display: none;\n}\n"
  },
  {
    "name": "skrypt.js",
    "content": "// Ukrywa kliknięty cytat i pokazuje następny (po trzecim wraca pierwszy).\nfunction pokazNastepnyCytat(numerCytatu) {\n  const cytaty = document.querySelectorAll(\"section blockquote\");\n  const numerNastepnego = (numerCytatu + 1) % cytaty.length;\n  cytaty[numerCytatu].style.display = \"none\";\n  cytaty[numerNastepnego].style.display = \"block\";\n}\n"
  },
  {
    "name": "tekstyNaStrone.txt",
    "content": "TEKSTY I OBRAZY NA STRONĘ „SKLEP MEBLOWY”\n==========================================\nSkopiuj teksty do pliku pracownicy.html. Adresy obrazów (długie napisy\nzaczynające się od data:image/svg+xml) wklej w całości do atrybutu src.\n\nLOGO (pierwszy baner)\n---------------------\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''150'' height=''100'' viewBox=''0 0 150 100''%3E %3Crect x=''15'' y=''38'' width=''120'' height=''34'' rx=''8'' fill=''%23ffffff''/%3E %3Crect x=''5'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''123'' y=''30'' width=''22'' height=''46'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''27'' y=''14'' width=''96'' height=''30'' rx=''8'' fill=''%23e0f2f1''/%3E %3Crect x=''18'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3Crect x=''124'' y=''76'' width=''8'' height=''14'' fill=''%23ffffff''/%3E %3C/svg%3E\n\nKARTA 1\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23b2dfdb''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%2300796b''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%235d4037''/%3E %3C/svg%3E\n\nImię i nazwisko: Anna Kowalczyk\nStanowisko: Doradca klienta\nOpis: Pomoże dobrać meble do każdego wnętrza i doradzi w wyborze tkanin obiciowych.\nTelefon: tel. 501 234 567\nE-mail: anna.kowalczyk@meble.example\n\nKARTA 2\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23ffe0b2''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%23455a64''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23212121''/%3E %3C/svg%3E\n\nImię i nazwisko: Piotr Nowicki\nStanowisko: Projektant wnętrz\nOpis: Przygotuje projekt kuchni lub salonu w 3D i dopasuje meble na wymiar.\nTelefon: tel. 502 345 678\nE-mail: piotr.nowicki@meble.example\n\nKARTA 3\n-------\nObraz:\ndata:image/svg+xml,%3Csvg xmlns=''http://www.w3.org/2000/svg'' width=''300'' height=''200'' viewBox=''0 0 300 200''%3E %3Crect width=''300'' height=''200'' fill=''%23e1bee7''/%3E %3Crect x=''40'' y=''150'' width=''220'' height=''12'' fill=''%238d6e63''/%3E %3Crect x=''55'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Crect x=''235'' y=''162'' width=''10'' height=''38'' fill=''%236d4c41''/%3E %3Cpath d=''M100 200 Q100 130 150 130 Q200 130 200 200 Z'' fill=''%238e24aa''/%3E %3Ccircle cx=''150'' cy=''95'' r=''32'' fill=''%23f1c9a5''/%3E %3Cpath d=''M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z'' fill=''%23bf360c''/%3E %3C/svg%3E\n\nImię i nazwisko: Katarzyna Wiśniewska\nStanowisko: Kierownik sklepu\nOpis: Odpowiada za zamówienia, terminowe dostawy i montaż mebli u klienta.\nTelefon: tel. 503 456 789\nE-mail: katarzyna.wisniewska@meble.example\n\nCYTATY\n------\n1. „Dom to nie meble, ale to meble sprawiają, że czujemy się w nim jak w domu.”\n   Marta\n\n2. „Szafa na wymiar zmieściła się co do centymetra. Polecam każdemu!”\n   Tomasz\n\n3. „Szybka dostawa, sprawny montaż i bardzo miła obsługa.”\n   Ewa\n"
  }
]'::jsonb,
  auto_tests = '[
  {
    "id": "w1",
    "name": "W1. Deklaracja HTML5 <!DOCTYPE html>",
    "points": 1,
    "type": "file_content",
    "file": "pracownicy.html",
    "mode": "regex",
    "value": "^\\s*<!DOCTYPE\\s+html\\s*>",
    "ignoreCase": true
  },
  {
    "id": "w2",
    "name": "W2. Język strony: polski (lang=\"pl\")",
    "points": 1,
    "type": "html_lang_doctype",
    "page": "pracownicy.html",
    "lang": "pl"
  },
  {
    "id": "w3",
    "name": "W3. Kodowanie UTF-8 (meta charset)",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "meta[charset=\"utf-8\" i]",
    "min": 1,
    "max": 1
  },
  {
    "id": "w4",
    "name": "W4. Tytuł strony: Nasz zespół",
    "points": 1,
    "type": "selector_text",
    "page": "pracownicy.html",
    "selector": "title",
    "mode": "equals",
    "value": "Nasz zespół"
  },
  {
    "id": "w5",
    "name": "W5. Arkusz styl.css połączony ze stroną",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "style[data-inf03-file=\"styl.css\"]",
    "min": 1,
    "max": 1
  },
  {
    "id": "w6",
    "name": "W6. Bloki semantyczne: header, header, main, section, footer",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "body > header:first-of-type + header + main + section + footer",
    "min": 1,
    "max": 1
  },
  {
    "id": "w8",
    "name": "W8. Pierwszy baner: logo z alt „logo sklepu”",
    "points": 1,
    "type": "selector_attribute",
    "page": "pracownicy.html",
    "selector": "body > header:first-of-type img",
    "attribute": "alt",
    "mode": "equals",
    "value": "logo sklepu"
  },
  {
    "id": "w9",
    "name": "W9. Drugi baner: h1 „Nasz zespół”",
    "points": 1,
    "type": "selector_text",
    "page": "pracownicy.html",
    "selector": "body > header:nth-of-type(2) > h1",
    "mode": "equals",
    "value": "Nasz zespół"
  },
  {
    "id": "w10",
    "name": "W10. Trzy karty pracowników (article) w bloku głównym",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main > article",
    "min": 3,
    "max": 3
  },
  {
    "id": "w11",
    "name": "W11. Dane kart skopiowane z pliku (imiona w kolejności)",
    "points": 1,
    "type": "file_content",
    "file": "pracownicy.html",
    "mode": "regex",
    "value": "Anna\\s+Kowalczyk[\\s\\S]*Piotr\\s+Nowicki[\\s\\S]*Katarzyna\\s+Wiśniewska"
  },
  {
    "id": "w12",
    "name": "W12. Obraz z tekstem alternatywnym w każdej karcie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main img[alt]:not([alt=\"\"])",
    "min": 3,
    "max": 3
  },
  {
    "id": "w13",
    "name": "W13. Imię i nazwisko w h2 w każdej karcie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main h2",
    "min": 3,
    "max": 3
  },
  {
    "id": "w14",
    "name": "W14. Stanowisko w h3 w każdej karcie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main h3",
    "min": 3,
    "max": 3
  },
  {
    "id": "w15",
    "name": "W15. Opis i telefon w dwóch paragrafach w każdej karcie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main p",
    "min": 6,
    "max": 6
  },
  {
    "id": "w16",
    "name": "W16. Odnośnik mailto: w h5 w każdej karcie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "main h5 > a[href^=\"mailto:\"]",
    "min": 3,
    "max": 3
  },
  {
    "id": "w17",
    "name": "W17. Treść odnośnika pocztowego: Kontakt",
    "points": 1,
    "type": "selector_text",
    "page": "pracownicy.html",
    "selector": "main h5 > a",
    "mode": "equals",
    "value": "Kontakt"
  },
  {
    "id": "w18",
    "name": "W18. Trzy cytaty w blockquote, imię w paragrafie",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "blockquote > p",
    "min": 3,
    "max": 3
  },
  {
    "id": "w19",
    "name": "W19. Treść cytatu w cudzysłowie",
    "points": 1,
    "type": "selector_text",
    "page": "pracownicy.html",
    "selector": "blockquote:nth-of-type(1)",
    "mode": "regex",
    "value": "[„\"“][^„\"“”]{10,}[”\"]"
  },
  {
    "id": "w20",
    "name": "W20. Każdy cytat ma onclick",
    "points": 1,
    "type": "selector_count",
    "page": "pracownicy.html",
    "selector": "blockquote[onclick]",
    "min": 3,
    "max": 3
  },
  {
    "id": "w21",
    "name": "W21. Stopka: „Stronę wykonał: ” i imię",
    "points": 1,
    "type": "selector_text",
    "page": "pracownicy.html",
    "selector": "footer > p",
    "mode": "regex",
    "value": "^Stronę wykonał: \\S+"
  },
  {
    "id": "c1",
    "name": "C1. Czcionka: Bookman Old Style, serif",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main h3",
    "property": "font-family",
    "expected": "\"Bookman Old Style\", serif"
  },
  {
    "id": "c2",
    "name": "C2. Banery: tło DarkCyan",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "body > header:nth-of-type(2)",
    "property": "background-color",
    "expected": "DarkCyan"
  },
  {
    "id": "c3",
    "name": "C3. Banery: biała czcionka",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "body > header:nth-of-type(2)",
    "property": "color",
    "expected": "white"
  },
  {
    "id": "c4",
    "name": "C4. Banery: szerokość 50%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "header[^{}]*\\{[^}]*\\bwidth\\s*:\\s*50%",
    "ignoreCase": true
  },
  {
    "id": "c5",
    "name": "C5. Banery: wysokość 100 px",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "body > header:first-of-type",
    "property": "height",
    "expected": "100px"
  },
  {
    "id": "c6",
    "name": "C6. Banery: odstępy między literami 15 px",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "body > header:nth-of-type(2)",
    "property": "letter-spacing",
    "expected": "15px"
  },
  {
    "id": "c7",
    "name": "C7. Stopka: tło DarkCyan",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "footer",
    "property": "background-color",
    "expected": "DarkCyan"
  },
  {
    "id": "c8",
    "name": "C8. Stopka: biała czcionka",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "footer",
    "property": "color",
    "expected": "white"
  },
  {
    "id": "c9",
    "name": "C9. Karta: tło Azure",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main > :first-child",
    "property": "background-color",
    "expected": "Azure"
  },
  {
    "id": "c10",
    "name": "C10. Karta: szerokość 30%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "\\{[^}]*\\bwidth\\s*:\\s*30%",
    "ignoreCase": true
  },
  {
    "id": "c11",
    "name": "C11. Karta: marginesy zewnętrzne 1%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "\\{[^}]*\\bmargin\\s*:\\s*1%\\s*[;}]",
    "ignoreCase": true
  },
  {
    "id": "c12",
    "name": "C12. Karta: cień 4px 4px 8px DimGray",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main > :first-child",
    "property": "box-shadow",
    "expected": "4px 4px 8px DimGray"
  },
  {
    "id": "c13",
    "name": "C13. Tylko obrazy w karcie: szerokość 100%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "[\\w\\].#)-]\\s+img\\s*\\{[^}]*\\bwidth\\s*:\\s*100%",
    "ignoreCase": true
  },
  {
    "id": "c14",
    "name": "C14. p, h2, h3: marginesy zewnętrzne 15 px",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main h3",
    "property": "margin-left",
    "expected": "15px"
  },
  {
    "id": "c15",
    "name": "C15. Odnośnik: biała czcionka",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main a",
    "property": "color",
    "expected": "white"
  },
  {
    "id": "c16",
    "name": "C16. Styl odnośnika tylko selektorem znacznika a",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "(^|\\})\\s*a\\s*\\{[^}]*\\bcolor\\s*:",
    "ignoreCase": true
  },
  {
    "id": "c17",
    "name": "C17. h5: tło Teal",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main h5",
    "property": "background-color",
    "expected": "Teal"
  },
  {
    "id": "c18",
    "name": "C18. h5: szerokość 100%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "h5\\s*\\{[^}]*\\bwidth\\s*:\\s*100%",
    "ignoreCase": true
  },
  {
    "id": "c19",
    "name": "C19. h5: tekst wyrównany do środka",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main h5",
    "property": "text-align",
    "expected": "center"
  },
  {
    "id": "c20",
    "name": "C20. h5: marginesy wewnętrzne 10 px góra i dół",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "main h5",
    "property": "padding-bottom",
    "expected": "10px"
  },
  {
    "id": "c21",
    "name": "C21. h5 po najechaniu: tło LightSeaGreen",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "h5:hover\\s*\\{[^}]*background(-color)?\\s*:\\s*(lightseagreen|#20b2aa)",
    "ignoreCase": true
  },
  {
    "id": "c22",
    "name": "C22. Cytaty: tekst wyrównany do środka",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": ":has(> blockquote)",
    "property": "text-align",
    "expected": "center"
  },
  {
    "id": "c23",
    "name": "C23. Cytaty: marginesy wewnętrzne 30 px góra i dół",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": ":has(> blockquote)",
    "property": "padding-top",
    "expected": "30px"
  },
  {
    "id": "c24",
    "name": "C24. Cytaty: czcionka pochylona",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": ":has(> blockquote)",
    "property": "font-style",
    "expected": "italic"
  },
  {
    "id": "c25",
    "name": "C25. Drugi cytat ukryty",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "blockquote:nth-of-type(2)",
    "property": "display",
    "expected": "none"
  },
  {
    "id": "c26",
    "name": "C26. Trzeci cytat ukryty",
    "points": 1,
    "type": "css_computed",
    "page": "pracownicy.html",
    "selector": "blockquote:nth-of-type(3)",
    "property": "display",
    "expected": "none"
  },
  {
    "id": "j1",
    "name": "J1. Strona bez błędów JavaScript",
    "points": 1,
    "type": "no_js_errors",
    "page": "pracownicy.html"
  },
  {
    "id": "j2",
    "name": "J2. Skrypt zmienia właściwość CSS display",
    "points": 1,
    "type": "file_content",
    "file": "skrypt.js",
    "mode": "regex",
    "value": "\\.style\\.display\\s*="
  },
  {
    "id": "j3",
    "name": "J3. Klik w 1. cytat: pierwszy ukryty",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(1)[style*=\"display\"][style*=\"none\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j4",
    "name": "J4. Klik w 1. cytat: drugi widoczny (block)",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(2)[style*=\"display\"][style*=\"block\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j5",
    "name": "J5. Klik w 2. cytat: drugi ukryty",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(2)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(2)[style*=\"display\"][style*=\"none\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j6",
    "name": "J6. Klik w 2. cytat: trzeci widoczny (block)",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(2)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(3)[style*=\"display\"][style*=\"block\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j7",
    "name": "J7. Klik w 3. cytat: trzeci ukryty",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(2)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(3)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(3)[style*=\"display\"][style*=\"none\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j8",
    "name": "J8. Klik w 3. cytat: pierwszy widoczny (block)",
    "points": 1,
    "type": "interaction",
    "page": "pracownicy.html",
    "steps": [
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(1)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(2)"
      },
      {
        "action": "click",
        "selector": "blockquote:nth-of-type(3)"
      }
    ],
    "expect": {
      "selector": "blockquote:nth-of-type(1)[style*=\"display\"][style*=\"block\"]",
      "mode": "exists"
    }
  }
]'::jsonb,
  manual_criteria = '[
  {
    "id": "w7",
    "name": "W7. Układ bloków zgodny z obrazem poglądowym",
    "description": "Banery obok siebie, trzy karty obok siebie, pod nimi cytaty i stopka.",
    "points": 1
  },
  {
    "id": "j9",
    "name": "J9. Znaczące nazwy zmiennych i funkcji",
    "description": "Nazwy mówią, do czego służą (np. pokazNastepnyCytat, cytaty), a nie x, f1, a.",
    "points": 1
  }
]'::jsonb,
  default_minutes = 90,
  allow_new_files = false,
  student_can_run_tests = false,
  is_ready = true,
  updated_at = now()
where title = 'Sklep meblowy (HTML/CSS/JS)';
