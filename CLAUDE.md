# CLAUDE.md — INF.03: mapa nauki, testy i egzamin praktyczny

Notatka dla przyszłych sesji Claude Code. Opisuje stan projektu, zasady, których
trzymamy się w tym repo, i pułapki, na które już raz wdepnęliśmy.

## Czym to jest

Aplikacja dla nauczyciela INF.03 i klas **1a / 2a / 4e / 4d**, trzy moduły:

1. **Mapa nauki** (`/roadmap`) — kategorie → podtematy, postęp per klasa, realtime,
   materiały (linki) dodawane przez nauczyciela bez limitu.
2. **Testy teoretyczne** (`/testy`) — bez logowania, uczeń podaje imię, wchodzi na
   **PIN**, pytania typu `closed` / `multi` / `select` / `input` / `matching` / `gaps`, timer, pełny ekran,
   wyniki widoczne **tylko** w panelu.
3. **Egzamin praktyczny** (`/praktyka`) — sesja z PIN-em, IDE w przeglądarce
   (arkusz | Monaco | podgląd na żywo), autozapis, oddanie pracy, testy automatyczne
   uruchamiane w przeglądarce **nauczyciela**, kryteria ręczne, korekty, publikacja, CSV.
   **Zakres: HTML/CSS/JavaScript.** Bez SQL i PHP — tak zdecydował użytkownik.
   Typy testów `sql_*` / `php_output` dojdą dopiero z etapem PHP.
   Poza egzaminem jest **tryb ćwiczeniowy** (`/praktyka/cwiczenia`): bez PIN-u, czasu i oceny,
   uczeń sam uruchamia testy we własnej przeglądarce (szczegóły niżej).

**Żadnego oceniania przez AI.** Ocena jest deklaratywna (testy) + ręczna (nauczyciel).

Panel nauczyciela: `/admin`, Supabase Auth, wiele równorzędnych kont.

## Stack i polecenia

Next.js 15.5 (App Router) · React 19 · TypeScript strict + `noUncheckedIndexedAccess` ·
Tailwind 3.4 · Supabase (Postgres + Auth + Realtime) · Vercel.

```bash
npm run dev         # predev kopiuje Monaco do public/monaco
npm run typecheck   # tsc --noEmit
npm run lint        # eslint .
npm run test:sql    # 47 zestawów (~1560 asercji) na PGlite, offline, bez Supabase
npm run test:js     # logika bez bazy (m.in. sprawdzian.test.mjs: ponawianie, zapis, szkic testu, blokada karty)
npm run vendor      # Monaco + paczka Reacta do public/ (robi to predev/prebuild)
npm run build
```

`npm run test:sql` odpala migracje w PGlite (Postgres w pamięci) i sprawdza RLS,
CHECK-i i funkcje. **Każda zmiana w `supabase/*.sql` musi mieć pokrycie w `tests/sql/`.**

## Warstwa bazy (kolejność migracji ma znaczenie)

| Plik | Co wnosi |
|---|---|
| `schema.sql` | progress / tests / attempts / categories / subtopics, `create_test`, `submit_attempt` |
| `002_test_pin.sql` | PIN-y (`test_keys`), `test_sessions`, `pin_failures`, `open_test`, `begin_session` |
| `003_subtopic_links.sql` | materiały per podtemat + migracja starych `theory_url`/`tasks_url` |
| `004_matching_questions.sql` | typ `matching` (klucz jako permutacja, ocena zero-jedynkowa) |
| `005_tab_switch.sql` | `tab_switch_count`, `ended_reason` (`completed｜time_up｜tab_switch`) |
| `006_practical.sql` | `practical_tasks/sessions/attempts/events`, funkcje ucznia i nauczyciela |
| `007_practical_seed.sql` | zadanie „Rowerownia": 11 testów auto (35 pkt) + 2 kryteria ręczne (10 pkt) |
| `008_security_hardening.sql` | tabela `admins` + `is_admin()`, whitelist `practical_events.details`, throttle zapisu |
| `009_server_clock.sql` | `quiz_time()` / `practical_time()` — zegar z serwera, zdarzenie `focus_lost` |
| `010_inf04.sql` | druga kwalifikacja: tabela `classes` (FK zamiast list w CHECK-ach), `qualification` w `categories` i `tests`, `create_test` z szóstym argumentem |
| `011_inf04_seed.sql` | mapa INF.04: 12 kategorii, ponad 50 podtematów, materiały do C# i Reacta |
| `012_progress_author.sql` | `progress.marked_by` stemplowane triggerem, `admins.display_name`, widok `teachers`, `set_my_display_name()`; naprawia rekurencyjną politykę odczytu `admins` z 008 |
| `048_test_diagnostyczny.sql` | test diagnostyczny w zakładce **Teoria**: `diagnostic_tests` (pytania, klucz, dział/podtemat/wyjaśnienie przy pytaniu; tylko nauczyciel) i `diagnostic_attempts` (wynik z rozbiciem na działy; nauczyciel czyta i kasuje). Uczeń tylko przez `diagnostic_get` / `diagnostic_submit`, bez PIN-u; ocena w `diagnostic_grade` (logika z `submit_attempt`) |
| `049_test_diagnostyczny_inf03.sql` | treść testu diagnostycznego INF.03 (60 pytań) — **plik generowany**: `node scripts/testy/diagnostyczny-inf03.mjs` (pisze też `docs/test-diagnostyczny-inf03.md`). Upsert — po zmianie pytań wgrywa się go ponownie |
| `050_teoria_html_css_javascript.sql` | teoria do 13 podtematów działów `html-css` i `javascript` — plik generowany: `node scripts/teoria/generuj.mjs html-css,javascript 050` |
| `052_schematy_blokowe_przyklady.sql` | dwa rysunki schematów blokowych (rozgałęzienie i pętla) w notatce `alg-schematy` — znaki ASCII w bloku ```text, bo notatki nie przyjmują plików graficznych (od 062 są rysunki wbudowane w aplikację). Źródło to ten sam `.md` co w 035 (035 wygenerowane od nowa); 052 podmienia notatkę tylko, gdy w bazie jest dokładnie stara wersja (md5). **Plik generowany**: `node scripts/teoria/schematy-przyklady.mjs` |
| `058_praktyka_obrazy.sql` | **obrazy w zadaniach praktycznych**: pliki png/jpg/gif/webp zapisane jako data URI (bez SVG), limit testów w zadaniu 60 → 80, obrazy zadania zablokowane jak `baza.sql` (uczeń ich nie odsyła i nie podmieni), poczekalnia ich nie wysyła. Po 058 **nie wgrywaj ponownie** starszych migracji z `practical_tests_valid` (026, 037, 053, 055) — cofają limit do 60; 055 sama odmówi. Szczegóły: `lib/practical/assets.ts` |
| `059_praktyka_karta_produktu.sql` | zadanie „Karta produktu: telefon (HTML/CSS/JS)” — część HTML/CSS/JS arkusza INF.03-03-26.06-SG (czerwiec 2026), 90 min. **Każdy myślnik = 1 test = 1 pkt**, razem 73 (W1–W29, C1–C35, J1–J9), bez kryteriów ręcznych. Zdjęcia i zrzuty strony (`widok-*.webp`, przycisk „Pokaż stronę”) leżą w `scripts/praktyka/karta-produktu/`. Arkusz jest planszą: pierwsza linia `[arkusz-egzaminacyjny]`, zapis opisany w `lib/practical/sheet.ts`. **Plik generowany**: `node scripts/praktyka/karta-produktu.mjs`; wzorzec 73/73, start 1/73 (sprawdzone w przeglądarce na `runnerScript`) Generator dzieli długie linie na sąsiednie literały SQL (SQL Editor łamał linie powyżej ok. 10 tys. znaków w środku zdjęcia) — nie wracaj do jednej linii na plik; na końcu migracja sprawdza sumy md5 zdjęć. |
| `060_praktyka_atlas_drzew.sql` | zadanie „Atlas drzew (HTML/CSS/JS)” — część HTML/CSS/JS arkusza INF.03-11-26.06-SG (czerwiec 2026), 90 min, 69 testów = 69 pkt (W1–W21, C1–C36, J1–J12). Skrypt jest w `<script>` na stronie, bo arkusz nie wymienia pliku .js, a zadanie dochodzi do limitu 15 plików; `iglaste.png` i `owocowe.png` celowo nie są dołączone (wystarczy odsyłacz). Zdjęcia: `scripts/praktyka/atlas-drzew/`. **Plik generowany**: `node scripts/praktyka/atlas-drzew.mjs` |
| `061_praktyka_salon_rowerowy.sql` | zadanie „Salon rowerowy (HTML/CSS/JS)” — część HTML/CSS/JS arkusza INF.03-12-26.06-SG (czerwiec 2026), 90 min, 80 testów = 80 pkt (W1–W32, C1–C38, J1–J10), czyli równo limit testów. Ilustracja 4 w arkuszu CKE pokazuje wynik niezgodny ze wzorem z treści (20 zamiast 22 cali); testy i zrzut trzymają się wzoru. **Plik generowany**: `node scripts/praktyka/salon-rowerowy.mjs`. Wspólny zapis migracji i krótkie zapisy testów dla 059–061: `scripts/praktyka/arkusz-sql.mjs`. Szkic układu na planszy: `a \| b` to bloki obok siebie, `a / b` to bloki jeden pod drugim w tej samej kolumnie |
| `062_wizualizacje_teorii.sql` | znaczniki 17 animacji i rysunków w 15 notatkach teorii (`![Opis](#wizualizacja-<id>)`). Tylko **dokłada** znacznik przed wskazanym nagłówkiem, więc poprawki nauczyciela zostają, a ponowne wgranie nic nie zmienia. Kolejność względem wdrożenia aplikacji dowolna: stara wersja pomija znacznik. Celowo bez `_teoria_` na początku nazwy (te pliki `tests/sql/teoria.mjs` odtwarza generatorem notatek). **Plik generowany**: `node scripts/teoria/wizualizacje.mjs` |
| `063_wizualizacje_teorii_2.sql` | druga paczka: 29 znaczników w 28 notatkach (INF.03 i INF.04), te same zasady co 062. **Plik generowany** tym samym poleceniem; podział na paczki: `PACZKI` w `scripts/teoria/wizualizacje.mjs` |
| `064_sprawdzian_bez_utraty_pracy.sql` | sprawdzian odporny na awarie: limit błędnych PIN-ów na **urządzenie** (10/min praktyka, 20/5 min testy) i osobno na adres (100/min, 150/5 min), `leave_limit` na sesji i teście (0 = bez limitu, domyślnie 2), `practical_reopen_attempt` („Przywróć pracę”), `practical_late_files` (dopiski po „Zakończ sesję”), odpowiedzi testu zapisywane w trakcie (`test_draft`), powrót po odświeżeniu (`test_resume`), test **wstrzymany** zamiast skończonego oraz `test_sessions_open` / `test_session_allow` / `test_session_grade` dla nauczyciela. Można uruchomić ponownie. **Po 064 nie uruchamiaj ponownie 002, 006 ani 057**: odtworzyłyby dwuargumentowe `open_test` / `practical_join` obok nowych i PostgREST nie wiedziałby, którą wybrać. Gdyby się zdarzyło, wystarczy jeszcze raz wgrać 064 |
| `051_praktyka_sklep_meblowy.sql` | zadanie „Sklep meblowy (HTML/CSS/JS)” — witryna z arkusza INF.03 z czerwca 2024 („Nasz zespół”) na motywie sklepu meblowego, 90 min. **Każdy myślnik arkusza = 1 pkt**: 54 testy + 2 kryteria (W7 układ, J9 nazewnictwo); myślniki z kilkoma właściwościami CSS rozbite na osobne. Numer myślnika (W1, C12, J3…) jest na początku nazwy testu. Selektory testów celowo nie zależą od znaczników bloków (`main h2`, `blockquote:nth-of-type(n)`, `:has(> blockquote)`), żeby `<div>` zamiast `<section>` kosztował tylko W6/W10. **Plik generowany**: `node scripts/praktyka/sklep-meblowy.mjs`; wzorzec 54/54, start 1/54 (sprawdzone w Firefoksie na `runnerScript`) |
| `047_praktyka_zero_jedynkowo.sql` | ocena zero-jedynkowa: **każdy test i kryterium = 1 pkt** (spełnia / nie spełnia). Przelicza stare oceny prac (automat i korekta: zaliczony = 1; kryterium: ≥ połowa punktów = 1), ustawia 1 pkt w zadaniach, liczy procenty od nowa; wyzwalacz `practical_tasks_points_one` ustawia 1 pkt przy każdym zapisie zadania (dlatego ponowne wgranie 007/017/027/038 z wagami się nie wywraca) |
| `046_praktyka_ocena_kolezenska.sql` | ocenianie koleżeńskie w praktyce: `practical_sessions.peer_review`, tabela `practical_peer_reviews` (tylko nauczyciel), `practical_peer_state` / `practical_peer_submit` dla ucznia (token podejścia). Ocena nie wpływa na wynik; szczegóły w sekcji „Praktyka: ocenianie koleżeńskie” |
| `045_backend_node_express.sql` | temat 6 działu `inf04-web`: backend w **Node.js + Express** zamiast ASP.NET Core (tytuł, opis działu, linki, notatka). Id podtematu zostaje `inf04-backend-aspnet` (postęp jest do niego przypięty). **Plik generowany**: `node scripts/teoria/backend-node.mjs` z tego samego `.md` co 041; podmienia notatkę tylko, gdy to wciąż wersja o ASP.NET |
| `044_teoria_sql.sql` | teoria do 12 podtematów działu `sql` (Bazy danych i SQL, INF.03.4) — plik generowany: `node scripts/teoria/generuj.mjs sql 044` |
| `039`–`043` `_teoria_inf04_*.sql` | teoria do **wszystkich 120 podtematów INF.04** (15 działów): 039 — bhp, podstawy, projektowanie; 040 — oop, cpp, java; 041 — desktop, mobile, web; 042 — testowanie, jezyk, kompetencje, zespol, egzamin; 043 — ai. Pliki generowane z `scripts/teoria/inf04-*/` |
| `038_praktyka_react_zadanie.sql` | zadanie „Lista zakupow (React)": 20 testów (53 pkt) + 3 kryteria (10 pkt); **plik generowany** z `scripts/praktyka/react-lista.mjs` |
| `037_praktyka_react.sql` | zadania reactowe: pliki `.jsx`, `practical_tasks.runtime` (`html｜react`), typ testu `source_matches`, `runtime` w obrazie zadania dla ucznia i w trybie ćwiczeń |
| `029_praktyka_cwiczenia.sql` | `practical_tasks.practice` (domyślnie `false`) + `practical_practice_list()` / `practical_practice_task(id)` dla ucznia: arkusz, pliki startowe i **definicje testów** zadań oznaczonych do ćwiczeń, nigdy rozwiązanie wzorcowe |
| `028_praktyka_komentarze.sql` | komentarz nauczyciela do kryterium (`manual_scores[].comment`, maks. 300 znaków) widoczny w `practical_result` po publikacji |
| `027_praktyka_zadania.sql` | pięć zadań praktycznych — **plik generowany** z `scripts/praktyka/zadania/*.mjs` przez `node scripts/praktyka/generuj.mjs` (formularz z walidacją, galeria RWD, cennik w tabeli, strona z trzech podstron, licznik z motywem) |
| `026_praktyka_typy_testow.sql` | siedem nowych typów testów w `practical_tests_valid`: `images_alt`, `form_labels`, `heading_structure`, `css_media`, `links_valid`, `no_js_errors`, `file_content` |
| `036_teoria_grafika_bezpieczenstwo_cms.sql` | teoria do 20 podtematów działów `grafika` (GIMP), `bezpieczenstwo`, `cms` — plik generowany: `node scripts/teoria/generuj.mjs grafika,bezpieczenstwo,cms 036` |
| `035_teoria_multimedia_algorytmy_cpp_php.sql` | teoria do 31 podtematów działów `multimedia`, `algorytmy`, `cpp`, `php` — plik generowany: `node scripts/teoria/generuj.mjs multimedia,algorytmy,cpp,php 035` |
| `034_teoria_podstawy.sql` | teoria do 10 podtematów działu `podstawy` (INF.03.2) — **plik generowany** z `scripts/teoria/podstawy/*.md` przez `node scripts/teoria/generuj.mjs podstawy 034`; nie nadpisuje notatek poprawionych w bazie |
| `033_subtopic_notes.sql` | tabela `subtopic_notes` (teoria przy podtemacie, Markdown, maks. 20 tys. znaków), odczyt publiczny, zapis nauczyciela; na mapie przycisk **Teoria** otwiera okno z treścią |
| `032_question_images.sql` | obrazek jako ilustracja pytania `closed` i `input`: pole `image` (data URI png/jpeg/webp/gif, bez SVG, maks. 600 tys. znaków) i `alt`; cały test maks. ok. 4 MB. Zmienia tylko `questions_valid` (generowane z 031) |
| `031_multi_questions.sql` | typ pytania `multi` — wielokrotny wybór; klucz to podzbiór opcji (nigdy wszystkie), ocena zero-jedynkowa. Plik generowany ze zmian nałożonych na 020 |
| `030_dzial_w_wielu_przedmiotach.sql` | tabela `category_subjects` (dział mapy może należeć do wielu przedmiotów) — **zastępuje kopiowanie działów z 025** i kasuje 18 kopii, przenosząc wcześniej ewentualny postęp na oryginały |
| `025_przedmioty_inf03.sql` | trzy kolejne przedmioty INF.03 w tabeli Nauczyciele (Tworzenie stron i aplikacji internetowych, Aplikacje desktopowe i mobilne, Programowanie strukturalne i obiektowe) zrobione jak „Programowanie aplikacji internetowych": każdy dostaje **własne kopie** jego sześciu działów (algorytmy, JS, PHP, serwer, bezpieczeństwo, C++) z podtematami i materiałami, prefiksy `i3-tsai-` / `i3-adm-` / `i3-psio-`; w mapie INF.03 działy są więc zdublowane (15 → 33). Sprząta po dawnych podejściach (przedmioty jako INF.04, kwalifikacje tsai/adm/psio) |
| `024_inf04_ai.sql` | dział `inf04-ai` — przedmiot specjalizacyjny (Python i biblioteki danych, uczenie maszynowe, wizja komputerowa, NLP); dotyczy klas 3a i 4a |
| `023_inf04_braki.sql` | mapa INF.04 doprowadzona do podstawy: wyjątki i klasy abstrakcyjne w ścieżce C#, wzorce projektowe, Jira/Trello/Gantt, prawo autorskie, dane i publikacja w aplikacjach mobilnych, sesje i logowanie, testy niefunkcjonalne |
| `022_przedmioty_nauczyciele.sql` | `subjects` (przedmioty z programu), `categories.subject_id`, `plan_teachers` i `teacher_subjects` — tabela „kto prowadzi który przedmiot” w sekcji *Nauczyciele* |
| `021_inf03_program_nauczania.sql` | mapa INF.03 zgodna z programem nauczania: działy `bhp`, `podstawy`, `multimedia`, `algorytmy`, `angielski` + 12 podtematów do istniejących działów; przenumerowanie kolejności |
| `020_gaps_questions.sql` | typ pytania `gaps` — uzupełnianie luk w kodzie; `gaps_count()`, walidacja klucza zagnieżdżonego i ocena zero-jedynkowa |
| `019_klasy_1a_3a.sql` | klasy 1a (INF.03) i 3a (INF.04) — insert do `classes` plus lustrzany wpis w `CLASS_QUALIFICATION`; `tests/sql/klasy.mjs` pilnuje, żeby tabela i TypeScript się nie rozjechały |
| `018_attempt_answers.sql` | `attempts.answers` i `attempts.results` — odpowiedzi ucznia zapisywane przy wyniku; podstawa analizy pytań w panelu |
| `017_praktyka_todo_kalkulator.sql` | dwa zadania praktyczne na 60 min: lista zadań i kalkulator napiwku; wzorce przechodzą testy w 100%, pliki startowe dają 7 pkt |
| `016_cpp_grafika_java.sql` | nowe działy mapy: C++ i grafika (GIMP) w INF.03, C++ i Java w INF.04 — same dane, pozycje kategorii 9–10 i 13–14 |
| `015_admin_invites.sql` (+ strona `/admin/haslo`) | lista `admin_invites` + trigger na `auth.users`: zaproszony adres dostaje uprawnienia przy zakładaniu konta; wpisy na listę tylko z SQL Editora |
| `014_progress_log.sql` | `progress_log`: trigger zapisuje każde zaznaczenie i odznaczenie tematu (kto, kiedy, klasa); czyta i sprząta tylko nauczyciel, uczeń nie ma dostępu |
| `013_progress_author_fix.sql` | trigger stempluje tylko przy zalogowanym użytkowniku, żeby dało się uzupełnić starych autorów z SQL Editora (ta sama treść funkcji jest w 012 — ponowne uruchomienie 012 nie może cofnąć poprawki) |

### Nienaruszalne zasady bezpieczeństwa

- **Serwer liczy wszystko**: ocenę, czas, procenty, liczniki. Klient tylko wyświetla.
- **RLS na każdej tabeli**, CHECK-i na każdej kolumnie, która ma ograniczony zbiór wartości.
- **Anon nie ma dostępu do tabel** modułu praktycznego — wyłącznie przez funkcje
  `SECURITY DEFINER` autoryzowane hashem tokenu (`sha256`).
- **Nigdy service-role key** w kodzie ani w przeglądarce. Sekretów nie commitujemy.
- Uprawnienia nadaje **lista zaproszeń** (`admin_invites`, migracja 015): dopisujesz adres
  w SQL Editorze, osoba zakłada konto i trigger wpisuje ją do `admins`. Przez API nikt nie
  zaprosi ani siebie, ani kolegi — zapis do tej tabeli mają wyłącznie właściciel bazy
  i trigger. Nie przenoś tego do panelu bez rozmowy z użytkownikiem: to jedyna rzecz,
  która dziś blokuje eskalację uprawnień między nauczycielami.
- Nauczyciel = wiersz w tabeli `admins`. Samo „zalogowany" **nie** znaczy admin
  (to była dziura H2 z audytu). `is_admin()` ma `grant execute` dla `anon`
  **i** `authenticated` — inaczej publiczne polityki wywalają się na „permission denied".
- Uczeń nie może sfałszować wyniku testu auto: przy testach strukturalnych skrypty ucznia
  są wyłączone, a wynik przed `run-test` albo drugi wynik tego samego testu = wykryta manipulacja.
- Walidacja **po obu stronach**, komunikaty błędów po polsku i bez szczegółów technicznych.

## Praktyka: rozbudowa (migracje 026–029)

- **Typy testów** żyją w czterech miejscach, które muszą się zgadzać: `AUTO_TEST_TYPES` w `types/practical.ts`,
  lista w `practical_tests_valid` (026), silnik w `lib/practical/runnerScript.ts` i formularz w
  `AutoTestsEditor.tsx`. `tests/sql/praktyka-typy-testow.mjs` porównuje pierwszą z drugą. Nowy typ = dopisz
  wszędzie i dołóż migrację z listą.
- `css_computed` i `selector_count` mają `viewport` (px): `runner.ts` ustawia szerokość ramki, więc media queries
  naprawdę się przełączają — tak sprawdzamy RWD. Typy `interaction` i `no_js_errors` uruchamiają kod ucznia,
  reszta jest sprawdzana z **wyłączonym JS** (nie da się wtedy podszyć pod wynik). `file_content` działa na
  samym tekście pliku, bez ramki.
- **Zadania** pisze się w `scripts/praktyka/zadania/*.mjs` (arkusz, start, wzorzec, testy, kryteria), a
  `generuj.mjs` robi z nich migrację 027. Test SQL pilnuje, żeby plik SQL był świeży. Wzorzec ma dawać
  100% testów; sprawdza się to w przeglądarce („Sprawdź na wzorcu" w panelu albo `generuj.mjs --cases`
  i strona testowa) — w czasie tworzenia zadań wszystkie 112 testów wzorców przeszło, a pliki startowe
  zaliczały tylko 2–4 trywialne.
- **Wymiana zadań**: `lib/practical/exchange.ts` (kopia, eksport/import JSON). Import przechodzi tę samą
  walidację co kreator i **zawsze** trafia jako szkic bez trybu ćwiczeń.
- **Ocena**: kolejka (`WorkReview` dostaje `queue`), komentarze do kryteriów, porównanie ze wzorcem
  (`ReferenceDiff`, Monaco DiffEditor — bez `key` i z `keepCurrent*Model`, inaczej Monaco rzuca „TextModel got
  disposed"), podobieństwo prac (`lib/practical/similarity.ts`: n-gramy z pominięciem kodu startowego,
  normalizacja nazw zmiennych JS). Podobieństwo to **podpowiedź**, nie dowód — zadanie narzuca wiele elementów.
- **Tryb ćwiczeniowy**: nauczyciel zaznacza „dostępne do ćwiczeń" przy zadaniu (domyślnie wyłączone).
  Uczeń widzi wtedy **pełną definicję testów** — nie włączaj tego przy zadaniu, które ma być egzaminem.
  Praca ucznia i wyniki zostają w jego przeglądarce (`localStorage`), do bazy nic nie idzie. Funkcje
  `practical_practice_*` są na liście dozwolonych dla ucznia w `tests/sql/audyt-2.mjs`.

## Praktyka: ocenianie koleżeńskie (migracja 046)

Nauczyciel włącza je przy sesji (`practical_sessions.peer_review`, checkbox przy tworzeniu albo przycisk przy
sesji). Po oddaniu pracy uczeń **nie wraca od razu do PIN-u**, tylko trafia do poczekalni (`PeerReview.tsx`),
dostaje cudzą pracę i ocenia ją listą „spełnia / nie spełnia” + komentarz. Ustalenia z użytkownikiem:

- ocena koleżeńska **nie wpływa na wynik** — osobna tabela `practical_peer_reviews`, czyta ją tylko nauczyciel
  (`PeerReviewsPanel` w `WorkReview`, z porównaniem do automatu przy testach);
- lista do oceny = **kryteria ręczne + nazwy testów** zadania (`practical_peer_checklist`), bez parametrów testów,
  wzorca, wyników automatu i oceny nauczyciela;
- **anonimowo**: sprawdzający widzi kod `P-XXXX`, nie imię autora.

Przydział robi `practical_peer_state(token)` — tym samym tokenem podejścia, którym uczeń pisał (dlatego przy
włączonym ocenianiu token zostaje w `sessionStorage` aż do „zwolnij komputer”). Reguła: najstarsza oddana praca,
której nikt nie sprawdza; gdy brak, a ktoś jeszcze pisze — `waiting` (uczeń odpytuje co 4 s, anon nie ma
Realtime); gdy nikt już nie pisze (albo sesja zakończona) — praca z najmniejszą liczbą ocen (druga opinia), żeby
ostatni oddający nie czekał w nieskończoność. Przy nieparzystej liczbie uczniów ostatnia oddana praca może więc
nie dostać żadnej oceny. Przydział jest szeregowany `pg_advisory_xact_lock` na sesję, a unikalny indeks pilnuje
„jeden oceniający = jedna praca”. `practical_peer_submit` wymaga **każdej** pozycji listy dokładnie raz i nie
nadpisuje wysłanej oceny. Funkcje pomocnicze (`practical_peer_checklist`, `practical_peer_checks_valid`) są
zabrane uczniowi; testy w `tests/sql/praktyka-ocena-kolezenska.mjs`. Bez migracji 046 panel chowa włącznik
(fallback kolumny w `PracticalSessionsTab`), a uczeń dostaje dawny ekran „Praca oddana”.

**Uczciwość oceniania** (prośba użytkownika): przed pokazaniem pracy uczeń musi potwierdzić zasady, a nad pracą
wisi ostrzeżenie `PEER_HONESTY_WARNING` (`lib/practical/peer.ts`): ocena „wszystko spełnia” albo „wszystko nie
spełnia” obniża ocenę za nieuczciwe i nieprofesjonalne podejście. Przy takiej ocenie wysyłka pyta drugi raz. Kara
**nie jest automatyczna** — nauczyciel widzi flagę (`uniformVerdict`) w karcie sesji („Kto czyją pracę ocenił”)
i w `PeerReviewsPanel`, razem ze zgodnością z własną oceną (`teacherAgreement`: testy — korekta albo automat,
kryteria — punkty nauczyciela; pozycje bez jego oceny pominięte), i sam decyduje.

**Podgląd szczegółów** robi jeden komponent `PeerReviewDetail.tsx` (plus `PeerReviewSummary` do wierszy): każda
pozycja z oceną ucznia obok oceny nauczyciela/automatu (`teacherVerdict` w `peer.ts`, rozbieżności podświetlone),
komentarz, czas przydziału, wysłania i oceniania. Używają go rozwijane wiersze „Kto czyją pracę ocenił” w karcie
sesji i `PeerReviewsPanel` (oba kierunki: kto ocenił tę pracę i jak jej autor ocenił kolegę).

## Praktyka: ocena zero-jedynkowa (migracja 047)

Jak w arkuszach CKE: **każdy test automatyczny i każde kryterium ręczne = 1 pkt**, spełnia albo nie spełnia.
Edytor zadania nie ma pola punktów, walidacja (`lib/practical/validation.ts`) wymaga 1, import pliku i otwarcie
starego zadania w edytorze same ustawiają 1, a baza pilnuje tego wyzwalaczem. Nauczyciel w `WorkReview` ocenia
kryteria przyciskami spełnia / nie spełnia (`BinaryChoice`, punkt = `points` kryterium albo 0), a korekta testu to
też wybór spełnia / nie spełnia z uzasadnieniem. Źródła zadań (`scripts/praktyka/zadania/*.mjs`,
`react-lista.mjs`) i ich migracje 027/038 **celowo zostały z wagami** — to już wgrane pliki; 047 i wyzwalacz robią
z nich 1 pkt. Dokładając zadanie w skrypcie, pisz `points: 1`.

Raport z pełnego audytu: `docs/audyt-bezpieczenstwa.md`.
Drugi audyt (25.10.2026) dodał `tests/sql/audyt-2.mjs`: pilnuje *kształtu* uprawnień. Nowa tabela bez RLS,
nowa funkcja dostępna dla ucznia albo poluzowanie nginxa wywrócą test — wtedy świadomie dopisz ją do listy
w teście, nie „naprawiaj" testu. Zaproszenia (015) dają rolę dopiero po **potwierdzeniu adresu** — nie cofaj tego.
Baza ufa nagłówkom adresu klienta (`client_ip()`), więc nginx musi je nadpisywać (zob. `deploy/nginx/tebby.conf`).

## Dwie kwalifikacje

INF.03 (klasy 1a, 2a, 4e, 4d) i INF.04 (3a, 4a, 4g) dzielą kod i bazę. Kwalifikacja jest
kolumną w `categories` i `tests`, a klasa wskazuje kwalifikację przez tabelę `classes`
(w TypeScripcie lustrzane `CLASS_QUALIFICATION` w `types/db.ts`). Dopisanie klasy = insert
do `classes` + wpis w tej mapie; CHECK-i z listą klas już nie istnieją, jest FK.

Moduł Praktyka celowo **nie** został rozciągnięty na INF.04 — jego IDE uruchamia
HTML/CSS/JS w iframe, a egzamin INF.04 wymaga kompilacji C#. Nie udawaj, że da się
to ocenić w przeglądarce; to byłaby ściema, nie funkcja.

## Mapa INF.03 a program nauczania

Źródłem jest `ProgramNaucznia/` — dwa programy nauczania zawodu technik programista
(warianty „SI" i „Projektowanie gier"). **Część INF.03 jest w obu identyczna**, różnią
się tylko przedmioty INF.04. Przedmioty INF.03 to: BHP i język angielski (teoretyczne)
oraz Przygotowanie do zawodu programisty, Bazy danych, Projektowanie stron internetowych
i Programowanie aplikacji internetowych (praktyczne), plus praktyka zawodowa.

Mapa pokrywa je działami (migracja 021 domknęła braki):

| Jednostka efektów | Dział mapy |
|---|---|
| INF.03.1 BHP, INF.03.7–8 kompetencje i praca zespołu | `bhp` |
| INF.03.2 przygotowanie do zawodu | `podstawy` |
| INF.03.3 strony internetowe | `html-css`, `multimedia`, `grafika`, `cms`, częściowo `dokumentacja` |
| INF.03.4 bazy danych | `sql` |
| INF.03.5 aplikacje internetowe | `algorytmy`, `javascript`, `php`, `serwer` |
| INF.03.6 język obcy zawodowy | `angielski` |

Dział `cpp` jest ponad program (użytkownik chciał go do części konsolowej), a
`bezpieczenstwo` to rozwinięcie wątku z INF.03.2 na aplikacje webowe. Dokładając dział,
sprawdź najpierw w programie, do której jednostki należy — mapa ma odpowiadać na pytanie
„czy przerobiliśmy podstawę", a nie być luźną listą tematów.

**Kolejność działów** (kolumna `position`) jest unikalna w obrębie kwalifikacji, więc
wstawienie działu w środek listy wymaga odsunięcia pozostałych do strefy 100+ i dopiero
potem ustawienia docelowych numerów — tak robi 021. Kategorie dodane ręcznie w panelu
migracja dopina na koniec zamiast je nadpisywać.

## Układ i wygląd

Układ jest jak w CRM: stała kolumna po lewej (`components/shell/AppShell.tsx` +
`Sidebar.tsx`), treść po prawej. W pasku bocznym siedzi nawigacja, **wybór klasy dla ucznia** (tylko na mapie),
**sekcje panelu nauczyciela** i na dole **wylogowanie** (tylko w panelu). W panelu klasę
wybiera się nad paskiem postępu, czyli przy danych, których dotyczy — wspólny komponent
`components/ClassPicker.tsx` w dwóch układach. Sekcja panelu
jest w adresie (`/admin?sekcja=links`), więc działa cofanie i da się podesłać link.

Klasę wybiera pasek boczny, a używa jej treść po prawej — to osobne komponenty, więc
`useSelectedClass` synchronizuje je zdarzeniem okna (`inf03:class-change`) i `storage`.
Nie zastępuj tego lokalnym stanem, bo pasek i treść się rozjadą.

Marka: logo `public/tebby.png` i nazwa **Tebby** w `components/shell/Brand.tsx` (jeden
komponent dla paska bocznego i górnego). Favicon to `app/icon.png` + `app/apple-icon.png` —
Next podpina je automatycznie, nie ma osobnych `<link>`. Wszystkie trzy pliki powstały
z jednego PNG z przezroczystym tłem, przycięte do zawartości i wpisane w kwadrat.

Telefon: pasek boczny chowa się za przyciskiem **po prawej** i wysuwa jako panel z tej
samej strony. Szerokie tabele panelu (wyniki, prace, monitoring sesji) mają dwie postacie:
listę kart poniżej `md` i tabelę od `md` w górę — zamiast jednej tabeli przewijanej w bok.
Dodając kolumnę, dopisz ją w obu. Przy długich etykietach pamiętaj o `min-w-0` na każdym
poziomie flexa, inaczej tekst rozpycha kontener zamiast się przyciąć.

Język wizualny: płaskie powierzchnie, **bez gradientów i poświat**, ikony z
`lucide-react` zamiast emotek (rozmiar 12–16 px, `aria-hidden`, tekst obok niesie
znaczenie). Jeden akcent `#2de2c1`, drugi `#38bdf8` tylko do odróżnienia INF.04.
Dodając ekran, trzymaj się klas z `globals.css` (`card`, `btn-*`, `chip`, `nav-link`)
zamiast wymyślać nowe warianty.

## Gotowe testy (supabase/testy/)

**Pliki SQL są generowane, nie pisane ręcznie.** Źródłem są `scripts/testy/test-N.mjs`
(treść pytań z jawnie zaznaczoną poprawną odpowiedzią) plus `scripts/testy/generator.mjs`,
który losuje kolejność opcji i wypisuje SQL. Poprawiasz pytanie w `.mjs`, uruchamiasz
`node scripts/testy/test-N.mjs` i commitujesz oba pliki.

Powód: pierwsza wersja miała **107 na 107 poprawnych odpowiedzi na pozycji A** — pisane
z ręki, zawsze „poprawna najpierw”. Generator rozkłada je równo (ziarno jest stałe, więc
plik nie zmienia się przy każdym uruchomieniu), a `testy-tresc.mjs` pilnuje, żeby żadna
pozycja nie przekroczyła 40%. Pytania mają być oparte na kodzie i typowych błędach,
nie na definicjach w stylu „Czym jest X?”.

Jeden plik = jeden test wkleptany do SQL Editora. **`create_test` tam nie przejdzie**
(`not_authorized`, bo `auth.uid()` jest puste), więc pliki wstawiają wiersze wprost do
`tests` i `test_keys`. To omija walidację kluczy z `create_test`, dlatego powtarza ją
`tests/sql/testy-tresc.mjs`: sprawdza reguły kluczy i przechodzi każdy test jako uczeń
(PIN → pytania → komplet poprawnych odpowiedzi = maksimum). Dokładając test, po prostu
wrzuć plik do tego katalogu — zestaw sam go znajdzie.

## Pytania wielokrotnego wyboru

Szósty typ (migracja 031). Kształt jak przy jednokrotnym wyborze, różnica jest
w kluczu i ocenie:

```json
{"type":"multi","text":"Które selektory wybierają klasę?","options":[".box","#box","div.box","box"]}
klucz: [".box", "div.box"]
```

- Klucz to **podzbiór opcji, od jednej do n−1**. Zaznaczenie wszystkich jako poprawnych
  jest odrzucane przez `create_test` — takie pytanie niczego nie sprawdza.
- **Ocena zero-jedynkowa**: punkt za komplet, bez punktów cząstkowych (tak samo jak
  matching i gaps — `attempts.score` to liczba całkowita). Nadmiarowe zaznaczenie liczy
  się jak brak poprawnego.
- Kolejność zaznaczeń i powtórzenia w odpowiedzi nie mają znaczenia; porównanie przez
  `normalize_answer()`.

**Pułapka w kreatorze (naprawiona 10.11.2026).** Lista „Typ pytania” w `NewTestTab` przepuszczała
tylko `closed/select/input/matching`, więc wybór „wielokrotny wybór” albo „luki” po cichu nic nie
zmieniał, a `emptyQuestion("multi")` dawało pytanie bez opcji — walidacja nie przechodziła i nie było
jak tego naprawić. Dokładając typ pytania, sprawdź **oba** miejsca (lista i przyciski „+ typ”).

**Pułapka, na którą już raz wdepnęliśmy.** Ocena porównuje różnicę symetryczną zbiorów:

```sql
(select … from given except select … from key)
union all
(select … from key except select … from given)
```

Nawiasy są **konieczne**. `EXCEPT` i `UNION` wiążą w SQL-u tak samo mocno i są
lewostronnie łączne, więc bez nich całość znaczy `((given except key) union all key)
except given` — a wtedy **zaznaczenie nadmiarowej opcji wychodzi na poprawne**. Złapał to
dopiero test `wielokrotny-wybor.mjs` („komplet poprawnych + jedna nadmiarowa → zero");
trzymaj tę asercję przy każdej zmianie oceniania.

Plik 031 jest **generowany** ze zmian nałożonych na 020, żeby niezmienione części
`questions_valid`, `create_test` i `submit_attempt` zostały co do znaku takie same.
Dokładając kolejny typ pytania, zrób tak samo — ręczne przepisywanie trzystu linii to
proszenie się o cichą różnicę w nieruszanej gałęzi.

## Obrazki w pytaniach

Pytania `closed` i `input` mogą mieć ilustrację (migracja 032). Obrazek jest **osadzony** w treści
pytania jako data URI, nie linkiem: pracownia bywa bez internetu, nie trzeba koszyka w Storage, a uczeń
dostaje obrazek razem z pytaniami dopiero po PIN-ie (kolumna `questions` jest dla anon zamknięta).
Panel zmniejsza go w przeglądarce do maks. 1200 px i zapisuje jako WebP (`lib/image.ts`). Wyrażenie
`IMAGE_DATA_URL_RE` w `lib/validation.ts` jest lustrem tego z `questions_valid` — zmieniasz jedno,
poprawiasz drugie. SVG jest odrzucane celowo (to dokument, może mieć skrypty i odwołania).

## Test diagnostyczny (zakładka Teoria, migracje 048–049)

Zakładka **Teoria** (`/teoria`, w pasku bocznym pod mapą) ma na górze kartę testu diagnostycznego INF.03 (`DiagnosticLauncher`),
a pod nią wszystkie notatki z teorią pogrupowane działami (to samo `TheoryModal` co na mapie). Sam test jest na osobnej
stronie `/teoria/test`, otwieranej **w nowej karcie** (`DiagnosticPage` + `DiagnosticQuiz`). Ustalenia z użytkownikiem:

- test jest **dostępny swobodnie** — bez PIN-u, bez limitu czasu i podejść;
- działa **jak zwykły test teorii** (zmiana z 06.12.2026): duża karta, prośba o pełny ekran przy starcie (odmowa nie blokuje),
  pytania w **losowej kolejności** wylosowanej na start podejścia (`DiagnosticDraft.order`), jedno po drugim, **bez cofania**
  (przy pustej odpowiedzi „Dalej” pyta). Odpowiedzi idą do serwera pod oryginalnymi indeksami pytań. Wersja robocza
  (`localStorage`, `validDraft` w `lib/diagnostic.ts`) pamięta kolejność i krok, więc odświeżenie wraca do tego samego
  pytania, nie wcześniej; test działa tylko w jednej karcie (`useSingleTabLock`);
- uczeń podaje imię i klasę, a **wynik z rozbiciem na działy trafia do panelu** (sekcja *Diagnoza*, `DiagnosticTab`):
  średnie działów dla klasy i lista podejść z omówieniem błędów;
- po oddaniu uczeń widzi poprawne odpowiedzi, wyjaśnienia i listę podtematów do powtórki z przyciskiem do teorii.
  Dlatego prawdziwą diagnozą jest **pierwsze podejście** — panel domyślnie pokazuje tylko je (`attemptNumbers`).

Pytania pisze się w `scripts/testy/diagnostyczny-inf03.mjs` (dział, podtemat z plikiem teorii, wyjaśnienie). **Podział ustalony
z nauczycielem**: podstawy 5, HTML i CSS 6 (3 teoria + 3 luki w kodzie), multimedia 5, GIMP 4, CMS 4, algorytmy 4,
JavaScript 4 (2 + 2, m.in. pobranie elementu do zmiennej i cała funkcja podpięta pod `onclick`), C++ 4, SQL 10 (5 teoria +
5 do wpisania), PHP 10 (7 praktycznych + 3 teoretyczne: sesje, ciasteczka, tablice superglobalne), bezpieczeństwo 4.
Pilnuj, żeby jedno pytanie nie zdradzało odpowiedzi na inne (np. pary z ograniczeniami SQL a luki w CREATE TABLE). **Błędne
odpowiedzi mają być bliskie poprawnej, ale jednoznacznie błędne** (prośba nauczyciela): typowe pomyłki i sąsiednie pojęcia,
nie odpowiedzi „z kosmosu”, i żadnej opcji, która też byłaby prawdziwa — skrypt odrzuca m.in. poprawną odpowiedź wyraźnie
dłuższą od reszty. Pytanie zamknięte może mieć `kod` (pole `code`, tylko tekst w `<pre>`). Skrypt losuje kolejność opcji
ze stałym ziarnem (poprawne równo na A–D) i pisze 049; `tests/sql/test-diagnostyczny.mjs` pilnuje świeżości pliku,
tego, że każde pytanie wskazuje podtemat z teorią, oceny każdego typu i uprawnień.

Ocena siedzi w `diagnostic_grade` — **kopii gałęzi z `submit_attempt`** (031). Zmieniasz zasady oceniania testów,
poprawiasz oba miejsca. Rozbicie na działy liczy serwer przy oddaniu i zapisuje w podejściu, więc stare wyniki zostają
poprawne po zmianie treści testu (panel pokazuje wtedy tylko, że szczegóły pytań są niedostępne). Limity: ta sama osoba
z tej samej klasy raz na minutę, 120 podejść na 10 minut z jednego adresu (pracownia wychodzi jednym IP); adres
zapisujemy tylko jako skrót.

## Szukanie w teorii

Pole na górze zakładki **Teoria** i **mapy nauki** (`components/teoria/SzukajTeorii.tsx`) szuka w treści notatek **obu**
kwalifikacji, zapytanie zostaje w adresie (`/teoria?szukaj=join`, `/roadmap?szukaj=join`). Na mapie wyniki zaczynają się od
kwalifikacji wybranej klasy (filtr można zmienić). Notatki ważą ponad 1 MB, więc nie idą do przeglądarki: `GET /teoria/szukaj?q=`
trzyma w pamięci serwera indeks odświeżany co 5 minut (nowa notatka pojawia się w wynikach po tym czasie) i odsyła same trafienia.
Indeks czyta klient bez ciasteczek (`lib/supabase/public.ts`), żeby nie zależał od czyjejś sesji. Gdy serwer nie odda treści,
strona szuka w samych tytułach INF.03 i mówi o tym.

Całe dopasowanie to czyste funkcje w `lib/teoria/szukaj.ts` (bez polskich znaków, prosta odmiana, tytuł przed nagłówkiem
i treścią, krótkie słowa jak `for` najpierw jako całe wyrazy). Okno teorii podkreśla te same słowa przez CSS Custom Highlight API
(`lib/hooks/usePodswietlenie.ts`), bez zmian w drzewie Reacta. Testy: `tests/js/teoria-szukaj.test.mjs`
i `tests/sql/teoria-szukaj.mjs` (m.in. JOIN, pętla, `$_POST` prowadzą do właściwej lekcji). Bez migracji.

## Teoria przy podtematach

Podtemat może mieć własne opracowanie zamiast (albo obok) linków: `subtopic_notes` (033). Na mapie
przy takim podtemacie jest chip **Teoria**; okno (`components/roadmap/TheoryModal.tsx`) pobiera treść
dopiero po kliknięciu — mapa ładuje same identyfikatory (`loadNoteIds` w `compat.ts`, brak tabeli = brak
teorii, strona działa dalej). Markdown bez surowego HTML-a, linki przez `safeLinkUrl`, bez plików graficznych;
rysunki i animacje są wbudowane w aplikację (niżej).

Treści pisze się w `scripts/teoria/<dział>/<id-podtematu>.md` i generuje migrację:
`node scripts/teoria/generuj.mjs <dział> <numer>`. Każda notatka ma ten sam układ: **W skrócie** →
pojęcia (tabela) → jak to rozumieć / przykład → **Na egzaminie** → **Sprawdź się** z odpowiedziami.
Pierwsza linia każdego pliku `*_teoria_*.sql` zapisuje polecenie, którym powstał (`-- generuj: …`);
`tests/sql/teoria.mjs` odtwarza z niej **wszystkie** pliki, sprawdza ich świeżość, kompletność działów,
układ notatek i brak surowego HTML-a poza blokami kodu. Gotowe działy: `podstawy` (034) oraz
`multimedia`, `algorytmy`, `cpp`, `php` (035) oraz `grafika`, `bezpieczenstwo`, `cms` (036) oraz `sql` (044) oraz `html-css`, `javascript` (050), a w INF.04
**wszystkie 15 działów** (039–043; katalogi `scripts/teoria/inf04-*`, dział AI to `inf04-ai`). Kolejne — nowym
numerem migracji, kilka działów naraz rozdzielasz przecinkiem. Nazwy plików `.md` muszą być identyfikatorami
podtematów; `node scripts/teoria/lista-inf04.mjs` wypisuje działy i podtematy INF.04 po wszystkich migracjach
(PGlite) i zaznacza, które mają już plik z teorią — przydaje się, gdy do mapy dojdą nowe podtematy. Nie zmieniaj już wgranych plików inaczej niż przez generator.

### Animacje i rysunki w teorii (062, 063)

Notatka zawiera sam znacznik w osobnym akapicie: `![Opis](#wizualizacja-<id>)`. `TheoryMarkdown` zamienia go na komponent
z `components/teoria/wizualizacje/` (nic nie jest pobierane z zewnątrz, działa bez internetu); nieznany identyfikator
i zwykły obrazek nie pokazują nic. Kroki animacji liczą czyste funkcje w `lib/teoria/kroki.ts` i `kroki2.ts` (testy: `tests/js/teoria-wizualizacje.test.mjs` i `teoria-wizualizacje2.test.mjs`).

Nowa wizualizacja: identyfikator w `lib/teoria/wizualizacje.ts` → komponent i wpis w `index.tsx` (`dynamic` z opcjami
wpisanymi wprost w każdym wywołaniu, inaczej build się wywraca) → znacznik w `.md`, tuż przed
nagłówkiem → `node scripts/teoria/wizualizacje.mjs` (sam znajduje znaczniki w `.md`; lista 062 jest zamknięta,
nowe trafiają do ostatniej paczki, a gdy ta jest już na produkcji, dodaj kolejną w `PACZKI`) → generator działu od nowa. Zasady:

- przyciski odtwórz / pauza / krok z `wspolne.tsx`; przy ograniczonym ruchu w systemie (`useMniejRuchu`) bez ruchu;
- stała wysokość między krokami, żeby tekst pod spodem nie skakał; szerokość 375 px bez przewijania w bok;
- w środku bez `<p>`, `<code>`, `<ul>` i `<table>`, bo style `prose` są silniejsze od klas Tailwinda;
- `KOMPONENTY_MD` w `TheoryModal.tsx` musi zostać stałą modułu, inaczej każde odświeżenie okna zeruje animację.

## Pytania z lukami w kodzie

Piąty typ pytania (migracja 020), odpowiednik „fill in the blanks" z Moodle —
z tą różnicą, że **nic nie uruchamiamy**: sprawdzamy wpisany tekst, nie wynik
działania kodu.

```json
{"type":"gaps","text":"Uzupełnij regułę…","code":"div {\n  display: [[1]];\n}"}
```

- Markery `[[1]]`, `[[2]]`… numerowane od 1 bez przerw, każdy dokładnie raz,
  maks. 10 luk. Liczy je `gaps_count()` w bazie i **lustrzana** `gapsInCode()`
  w `lib/validation.ts` — zmieniasz jedno, poprawiasz drugie, inaczej kreator
  przepuści pytanie, które baza odrzuci.
- Klucz jest **zagnieżdżony**: po jednej liście wariantów na lukę
  (`[["flex"], ["column","kolumna"]]`), do pięciu wariantów każdy. To jedyny
  typ pytania z takim kształtem klucza — dlatego `AnswerKey` to
  `string[] | string[][]`, a analiza ma `Klucz` z rozpoznaniem obu postaci.
- Odpowiedź ucznia to tablica napisów w kolejności luk.
- **Ocena zero-jedynkowa**, jak przy dopasowywaniu par: punkt za komplet.
  Punkty cząstkowe wymagałyby przebudowy całej punktacji (`attempts.score` to
  liczba całkowita, jeden punkt za pytanie). Zamiast tego analiza pytań pokazuje
  skuteczność każdej luki osobno — w `AnalizaPytania.pary`, tam gdzie matching
  trzyma swoje pary.
- Porównanie przez `normalize_answer()`, czyli bez wielkości liter i nadmiaru
  spacji — tak samo jak pytania otwarte. Dla kodu to świadomy kompromis
  (JavaScript rozróżnia wielkość liter); gdy to przeszkadza, nauczyciel dopisuje
  warianty.
- Kod renderujemy w `<pre>` jako **tekst**, z polami `<input>` w miejscach
  markerów (`components/tests/GapsQuestionView.tsx`). Nigdy jako HTML.

## Mapa INF.04 a program nauczania

Źródłem jest program nauczania w wersji z 2022 r. (wariant ze sztuczną inteligencją,
konsultowany z Intelem — stąd OpenVINO i NCS2 w treściach). Ma **inną strukturę** niż
pliki w `ProgramNaucznia/`: nie dzieli się na kwalifikacje, tylko na 13 przedmiotów przez
cały cykl. Jednostki efektów są te same, więc mapa odpowiada jednostkom INF.04.1–11
i tak to zostało sprawdzone (migracja 023 domknęła braki).

Dwie rzeczy, o których warto pamiętać przy kolejnych zmianach:

- **Wyjątki, metody wirtualne i klasy abstrakcyjne były w mapie tylko przy C++ i Javie**
  (migracja 016), a podstawa wymaga ich w INF.04.4 niezależnie od języka — czyli także
  w ścieżce C#, którą szkoła uczy jako główną. 023 to naprawiło; dokładając temat
  językowy, sprawdź, czy nie powinien być też w `inf04-oop`.
- **Prawo autorskie i licencje** mają w INF.04.3 cztery osobne efekty. W mapie istniały
  wcześniej tylko po stronie INF.03 (dział grafiki) — teraz są w obu kwalifikacjach.

`inf04-ai` to **przedmiot specjalizacyjny klas 3a i 4a**, nie jednostka podstawy. Mapa
trzyma działy per kwalifikacja, nie per klasa, więc widzi go też 4g (drugi wariant —
gry) i po prostu go nie odhacza. Gdyby miał znikać z jej widoku, trzeba by dołożyć
przypisanie działów do klas; dziś model tego nie ma, a informacja o klasach siedzi
w opisie działu.

## Przedmioty i przydział nauczycieli

Sekcja **Nauczyciele** w panelu to tabela z kartki: przedmioty u góry, nauczyciele po
lewej, krzyżyki w środku. Dwie decyzje, które warto znać przed zmianami:

- **`plan_teachers` nie jest powiązane z kontami (`admins`).** Plan układa się dla całego
  grona, a nie tylko dla osób logujących się do aplikacji — to zwykła lista nazwisk bez
  żadnych uprawnień. Nie podpinaj jej pod `auth.users`: wtedy w tabeli zobaczysz jedną
  osobę zamiast czterech.
- **Cały plan jest tylko dla zalogowanego** (`plan_teachers`, `teacher_subjects`
  i `category_subjects` mają wyłącznie politykę `is_admin()`). Publiczna jest sama
  lista przedmiotów — nazwa przedmiotu to nie tajemnica. Dokładając tabelę z odczytem
  publicznym, pamiętaj, że `tests/sql/audyt-2.mjs` trzyma ich zamkniętą listę i każda
  nowa musi być świadomą decyzją.

**Dział mapy należy do przedmiotów przez `category_subjects`** (migracja 030) — relacja
wiele-do-wielu, bo te same treści bywają realizowane na kilku przedmiotach. Tak jest dziś
z `javascript`, `php`, `serwer`, `algorytmy`, `bezpieczenstwo` i `cpp`: należą naraz do
„Programowania aplikacji internetowych" i do trzech pokrewnych przedmiotów z 025.

Jak do tego doszło i czego nie powtarzać: 022 dało kategorii **jedno** `subject_id`, więc
025 — chcąc przypisać te same działy do trzech przedmiotów — **skopiowało je** razem
z podtematami i materiałami. Mapa INF.03 urosła z 15 działów do 33, sześć tytułów
powtarzało się po cztery razy i uczeń widział wszystkie. Gdy następnym razem „brakuje
miejsca" w modelu, **popraw model, nie kopiuj danych mapy** — postęp klas jest przypięty
do identyfikatorów podtematów i kopie rozjeżdżają go bezpowrotnie.

Kolumna `categories.subject_id` została jako ślad po 022 (panel jej już nie czyta);
dokładając dział, wpisz powiązanie do `category_subjects`, inaczej wypadnie z zestawienia
w sekcji *Nauczyciele*.

## Analiza pytań

Zakładka **Wyniki** ma dwa widoki: listę podejść i analizę pytań. Analiza bierze
`attempts.answers` / `attempts.results` (migracja 018), dokłada treść pytań z `tests`
i klucz z `test_keys`, i liczy rozkład odpowiedzi. Rachunki siedzą w czystym module
`lib/analiza.ts` — komponent `QuestionAnalysis` tylko rysuje.

Dwie zasady, których nie ruszaj:

- **O zaliczeniu pytania decyduje `results` policzone przez serwer przy oddaniu testu**, nie
  ponowne porównanie z kluczem. Gdy nauczyciel poprawi klucz po fakcie, procenty nadal opisują
  to, co uczniowie faktycznie dostali. Klucz służy wyłącznie do pokazania poprawnej odpowiedzi.
- **Do analizy wchodzą tylko podejścia o długości tablic równej liczbie pytań.** Po dopisaniu
  pytania stare odpowiedzi trafiłyby pod cudze pytania; panel je odkłada i mówi ile.

Odpowiedzi otwarte grupujemy funkcją `normalizuj()` — lustrem `normalize_answer()` z bazy.
Gdy jedno się zmieni, drugie trzeba poprawić razem z nim, inaczej rozkład rozjedzie się z oceną.

## Praktyka w Reakcie

Zadanie ma kolumnę `runtime`: `html` (jak dotąd) albo `react`. Od niej zależy cały potok,
więc nie zgaduj jej po rozszerzeniach plików.

**Dlaczego to tak wygląda** (nie upraszczaj bez przeczytania):

- **React jest wklejany do dokumentu jako tekst.** CSP piaskownicy to `script-src
  'unsafe-inline' 'unsafe-eval' blob: data:` — **bez `'self'`** — więc żaden `<script src>`
  tam nie zadziała. Paczkę buduje `scripts/build-sandbox-react.mjs` do `public/vendor/react.js`
  (katalog w `.gitignore`, jak `public/monaco`), a panel pobiera ją fetchem z własnego origin
  (CSP aplikacji ma `connect-src 'self'`, więc pracownia bez internetu działa).
- **React 19 nie ma builda UMD** — w `node_modules` jest sam CJS. Stąd własny krok z esbuildem,
  który wystawia globale `React`, `ReactDOM` (z `react-dom/client`) i `ReactJsxRuntime`.
  Ten ostatni jest potrzebny, bo JSX kompilujemy automatycznym runtime'em — uczeń nie musi
  importować Reacta, żeby napisać komponent.
- **JSX przepisujemy w aplikacji, nie w piaskownicy.** Sucrase tylko przepisuje tekst (nie
  potrzebuje `eval`, mieści się w CSP aplikacji) i jest ładowany leniwie — zadania HTML/CSS/JS
  nie ciągną go wcale. Transpilacja leci **raz na pracę**, nie w każdej z kilkunastu ramek
  testowych.
- **`import` między plikami** obsługuje mały rejestr modułów budowany w `lib/practical/jsx.ts`:
  sucrase przepisuje ESM na CommonJS, a my dostarczamy `require`. Rozpoznaje pliki projektu
  (z rozszerzeniem i bez) oraz `react`, `react/jsx-runtime` i `react-dom/client`.
- **`</script` w kodzie ucznia** zamknęłoby znacznik, do którego ten kod wklejamy — `jsx.ts`
  escapuje ten ciąg przed wstawieniem. Dokładając własne wstrzykiwanie kodu, zrób to samo.
- **Testy strukturalne przy `runtime = react` biegną z WŁĄCZONYM skryptem ucznia** (bez niego
  strona jest pusta). To świadome ustępstwo opisane w migracji 037: dla tych zadań integralność
  spada do poziomu testów `interaction`. Nie rozciągaj tego trybu na zadania HTML/CSS/JS.
- **Czekanie na montowanie**: `createRoot().render()` nie rysuje synchronicznie, więc przy
  `runtime = react` skrypt sprawdzający czeka (do 1,2 s), aż w `#root` coś się pojawi. Limit
  czasu testu jest tam większy (8 s zamiast 5 s).
- **Ostrzeżenie o formularzach** z mostka podglądu odzywa się tylko wtedy, gdy nikt nie wywołał
  `preventDefault` — inaczej każde `onSubmit` w Reakcie zasypywałoby konsolę ucznia komunikatem
  o PHP.

Typ testu `source_matches` (`contains` / `not_contains` / `regex`) sprawdza **treść pliku**,
na oryginale, a nie na wersji przepisanej dla piaskownicy. Tryb `not_contains` porównuje
dosłownie — do wzorca użyj `regex`. To jedyny sposób, żeby sprawdzić technikę („czy jest
komponent", „czy użyto `useState`"), i trzeba mówić wprost, że dowodzi tylko obecności tekstu.

Zadanie „Lista zakupow (React)" jest **generowane**: poprawiasz `scripts/praktyka/react-lista.mjs`, uruchamiasz
`node scripts/praktyka/react-lista.mjs` i commitujesz oba pliki. Ten sam moduł zasila
weryfikację wzorca, więc treść zadania i jego testy nie mogą się rozjechać z bazą.

INF.04 ma w szkole Reacta, więc to tam te zadania trafiają — ale egzamin CKE dla INF.04
reactowy nie jest. To narzędzie do sprawdzania nauki Reacta, nie symulacja arkusza; C# dalej
zostaje poza modułem.

## Dziennik i sprzątanie bazy

Sekcja **Logi** w panelu pokazuje historię oznaczeń z `progress_log` — tabela `progress`
trzyma tylko stan bieżący, więc bez dziennika odznaczenie kasowało ślad. Wpisy tworzy
wyłącznie trigger (SECURITY DEFINER, bo tabela nie ma polityki INSERT); przez API można
je czytać i kasować, nigdy dopisywać ani zmieniać. Dziennika **nie widzi uczeń**.

W **Wynikach** nauczyciel kasuje pojedyncze wpisy i „widoczne” — czyli te po filtrze,
z liczbą w potwierdzeniu. To celowe: zawężasz filtrem, potem kasujesz. W Logach jest
analogiczne „wyczyść starsze niż 90 dni”.

## Zaproszenia i ustawianie hasła

Projekt **nie ma rejestracji** i mieć nie powinien — konta zakłada się zaproszeniem
z panelu Supabase. Link z mejla wraca na Site URL z danymi sesji po krzyżyku
(`#access_token=…`) albo jako `?code=…`. Bez obsługi trafiał na mapę nauki i token
przepadał, więc nie dało się ustawić hasła.

Odbiera go `components/shell/InviteCatcher.tsx` (wpięty w `AppShell`, działa na każdej
stronie) i przenosi na `/admin/haslo` razem z tokenem. Tam `SetPasswordForm` zakłada sesję
(`setSession` albo `exchangeCodeForSession`), **czyści token z paska adresu** i pozwala
ustawić hasło. Middleware przepuszcza tę stronę bez sesji — tak jak logowanie — bo sesja
dopiero tam powstaje.

## Rzeczy, które łatwo zepsuć

**Kod i migracje wdrażają się osobno.** Aplikacja idzie na Vercela od razu, a pliki SQL
ktoś musi wkleić w Supabase — między jednym a drugim strona pyta o kolumny, których
jeszcze nie ma. Zapytania o **nowe** kolumny idą przez `lib/supabase/compat.ts`: próbują
nowszy zestaw, a przy błędzie 42703/42P01 wracają do starego i wypisują w terminalu,
której migracji brakuje. Dodając kolumnę używaną przez Server Component, dopisz tam
fallback — inaczej brak migracji wywraca całą stronę (`roadmap_load_failed`).

**PGlite ≠ Postgres.** Testy SQL chodzą na PGlite i ono przyjmuje rzeczy, które
Supabase odrzuca — np. kolumnę **generowaną na liście kolumn publikacji**
(`question_count` w 008 wywracało migrację na produkcji: „cannot use generated
column … in publication column list”). Po każdej zmianie w publikacjach albo
w rzadszych konstrukcjach DDL dopisz asercję sprawdzającą sam katalog systemowy
(w `security.mjs` jest taka na `pg_publication_rel`), bo samo „migracja się wykonała”
niczego nie dowodzi.

**Pozycje przy wstawianiu z listy VALUES licz w CTE, nie w podzapytaniu.** Zapis
z podzapytaniem w liście SELECT, które sięga do aliasu z FROM:

```sql
select v.id, (select max(s.position) from subtopics s where s.category_id = v.cat)
         + row_number() over (partition by v.cat order by v.ord), v.title
from (values (...)) as v(id, cat, ord, title)
```

jest poprawnym Postgresem i przechodzi na PGlite, ale **SQL Editor w Supabase odrzucił go**
komunikatem „missing FROM-clause entry for table v" (migracja 023, przy pierwszym odwołaniu
do `v`). Nie udało się tego odtworzyć lokalnie, więc nie wiadomo, czy to parser edytora,
czy wersja serwera — ale to samo liczy zwykłe złączenie z CTE i tak jest czytelniej:
`with nowe (...) as (values ...), poczatek as (select ... group by ...) insert ... select
... from nowe n join poczatek p on ...`. Migracje 021, 023 i 024 używają tej postaci;
trzymaj się jej, dokładając kolejne.

**Emmet to dostawca podpowiedzi, nie skrót klawiszowy.** `emmet-monaco-es` rejestruje się
przez `registerCompletionItemProvider`, więc rozwinięcie skrótu idzie przez listę podpowiedzi,
a Tab ją tylko zatwierdza. Stąd dwie rzeczy, które łatwo zepsuć w `CodeEditor.tsx`:

- `quickSuggestions.other` **musi zostać włączone dla `html` i `css`**. Przy wyłączonym
  skróty CSS (`m10`) nigdy się nie pokażą — w HTML ratują je znaki wyzwalające (`>`, `*`),
  w CSS takich nie ma. Dla `javascript` zostaje wyłączone: Emmet nic tam nie wnosi, a
  podpowiadanie całych fragmentów kodu wyłączono świadomie.
- Rejestracja jest **globalna dla instancji Monaco**, a edytor montuje się wielokrotnie —
  stąd strażnik `emmetWlaczony` na poziomie modułu. Bez niego obsługa nakłada się przy
  każdym montowaniu.

Nie włączaj `emmetJSX`: jego trybem dla JavaScriptu jest JSX, więc w zwykłym `skrypt.js`
wpisanie `div` i Tab wstawiałoby `<div></div>`. Pakiet ładujemy leniwie (`import()`
w `wlaczEmmet`), żeby 95 kB nie leciało na mapę nauki ani do testów teoretycznych.

**CSP z nonce.** `middleware.ts` generuje nonce per request (`script-src 'self' 'nonce-…'
'strict-dynamic'`). Dlatego `app/layout.tsx` ma `export const dynamic = "force-dynamic"` —
bez tego strony statyczne trafiają do produkcji bez nonce i hydracja pada. Nie usuwaj tego.

**Monaco jest self-hostowane** z `public/monaco` (CDN blokuje CSP, a pracownia bywa bez
internetu). Kopiuje je `scripts/copy-monaco.mjs` na `predev`/`prebuild`; katalog jest w `.gitignore`.

**Kod ucznia biegnie w zagnieżdżonych iframe'ach**: aplikacja → `/sandbox.html` (własne,
luźne CSP, `connect-src 'none'`, wyłączone z `X-Frame-Options`) → wewnętrzny `srcdoc`
z `sandbox="allow-scripts allow-forms"` (bez `allow-same-origin`). Most na `postMessage`
waliduje `source` i `frameId`. Wbudowana przeglądarka **nie renderuje** sandboxowanego
iframe'a z `src` — stąd ta konstrukcja, nie upraszczaj jej „z powrotem".

**Podpis autora nie może zależeć od Realtime.** Po kliknięciu w panelu wpisujemy autora
od razu (znamy `myId`, a baza i tak stempluje wpis tożsamością z tokenu) i cofamy go,
gdy zapis padnie. Wcześniej podpis czekał na powiadomienie z Realtime, więc przy
wyłączonej replikacji pojawiał się dopiero po odświeżeniu strony. Panel mówi też wprost,
gdy brakuje migracji 012 albo gdy nauczyciel nie ustawił sobie podpisu.

**Fokus przenoszony w tym samym zdarzeniu widzi stary stan.** W `PinInput` po wpisaniu
cyfry przenosimy fokus od razu, a `onFocus` następnego pola pilnuje, żeby nie przeskoczyć
za pierwsze puste — i czytało wtedy `value` sprzed aktualizacji, więc odbijało fokus
z powrotem. Auto-przejście nie działało w ogóle. Dlatego komponent trzyma najświeższą
wartość w `useRef` i to ją sprawdza. Ten sam schemat obowiązuje wszędzie, gdzie ruszasz
fokus przed przerysowaniem.

**Okna modalne renderuj przez `components/shell/Portal.tsx`.** Nakładka `fixed inset-0`
umieszczona w drzewie treści łapie style kontenera — `space-y-8` dokłada `margin-top: 2rem`
każdemu dziecku, także pozycjonowanemu `fixed`. Tło modala zaczynało się wtedy 32 px
poniżej krawędzi okna (w oknie z PIN-em 16 px, bo tam był `space-y-4`) i nie przykrywało
góry strony. Portal przenosi warstwę do `body`, więc żaden kontener jej nie dotyka.

**Bez `window.confirm` / `window.alert`.** Pytania o decyzję idą przez `confirmDialog({ title, message,
confirmLabel, tone })` z `lib/dialog.ts` (`if (!(await confirmDialog(…))) return;`), komunikaty przez `alertDialog`.
Okno rysuje jeden `DialogHost` w `app/layout.tsx` (Portal, `z-50`: nad IDE, pod ostrzeżeniem nadzoru `z-[60]`).
`tone: "danger"` przy usuwaniu i operacjach nieodwracalnych — czerwony przycisk, fokus na „Anuluj”. Natywne okno
dodatkowo może zabierać fokus stronie, a na egzaminie nadzór liczy utratę fokusu jako opuszczenie okna.

**Realtime**: każdy hook musi mieć unikalną nazwę kanału (`useId()`), inaczej leci
„cannot add postgres_changes callbacks after subscribe()".

**Moduły `"use client"` nie eksportują stałych** używanych przez Server Components —
tak powstał błąd `.split is not a function` na `/roadmap`. Wspólne dane trzymaj
w czystym module (np. `lib/links.ts`).

**Pełny ekran przed `await`.** `requestFullscreen()` musi pójść w tym samym geście
użytkownika, **przed** wywołaniem `begin_session`. Odwrotna kolejność = gest wygasa,
fullscreen odrzucony, sesja już spalona, uczeń w pętli PIN-u. Zegar ma lokalny fallback,
gdyby `quiz_time` nie odpowiedział.

**Nadzór**: `useProctorGuard` tylko **zgłasza** opuszczenia: ukrycie karty od razu, utrata fokusu po 3 s
(powiadomienie systemu nie może nikogo ukarać), wyjście z pełnego ekranu po 10 s odliczania; jedna nieobecność =
jedno zdarzenie, odświeżenie strony się nie liczy. **Limit i licznik są w bazie** (`leave_limit`, 064), a po jego
osiągnięciu nic nie ginie: praktyka jest oddana i nauczyciel ma „Przywróć pracę”, test jest wstrzymany i nauczyciel
ma „Wpuść z powrotem” / „Oceń zapisane odpowiedzi”. `leave_base` daruje dotychczasowe opuszczenia bez kasowania historii.
`useSingleTabLock` + `lib/tabLock.ts`: heartbeat w localStorage co 2 s, pracuje karta, która zaczęła pierwsza.

**Sprawdzian nie może zgubić pracy (064).** Zasady, których nie wolno cofnąć:
- `lib/exam.ts` rozstrzyga, czy błąd jest ostateczny. **Token ucznia i szkic testu kasujemy wyłącznie po odpowiedzi serwera,
  że podejścia nie ma** — nigdy po błędzie sieci, 5xx albo limicie zapytań. Reszta błędów = ponawiamy z `retryDelayMs`
  (1, 2, 4, 8, 15 s, losowo ±50%), bo cała klasa ponawiająca w tej samej sekundzie znów kładzie serwer.
- `lib/practical/saver.ts`: „zapisano” pokazujemy tylko wtedy, gdy serwer potwierdził **dokładnie tę** wersję plików;
  `throttled` to nie jest zapis. Zapis 3 s po ostatniej zmianie, a przy ciągłym pisaniu najdalej co 15 s.
- `lib/practical/localWork.ts` i `lib/testDraft.ts` trzymają kopię w `localStorage` tego komputera (praca do 12 h, test do 5 min
  po czasie). Kopia jest zapasem: czas, licznik opuszczeń i ocenę zawsze podaje serwer.
- Koniec czasu: oddanie rozłożone losowo na 3 s, żeby 30 osób nie wysłało kompletu plików naraz.
- `lib/practical/monitor.ts`: podgląd sesji pobiera wiersze **stronami po 1000, w stałej kolejności**. Zapytanie bez
  stronicowania oddaje 1000 najstarszych prac i trwająca sesja wygląda na pustą.
- Nowa wersja strony ma działać także przed wgraniem 064 (`isMissingFunction`, `isMissingColumn`) — wtedy po prostu bez
  nowych przycisków. Pilnuj tego przy kolejnych zmianach: strona i baza prawie nigdy nie aktualizują się w tej samej chwili.

**Praktyka — pasek IDE**: panel ma `z-40`, bo `SiteNav` jest `sticky z-30` i zasłaniał zegar
oraz przycisk oddania. Dodatkowo `body.ide-open` chowa nawigację, żeby nie dało się do niej dojść
Tabem i wyjść z egzaminu. Czas pokazuje `formatClock` (h:mm:ss) — `formatDuration` zrobiłby z
150 minut „150:00”. Gdy serwer nie poda `ends_at`, `startWork` ustawia termin lokalnie z
`session.minutes`, żeby zegar nie stał na 0:00.

**Praktyka — sprzątanie**: zakończoną sesję i pojedyncze prace kasuje nauczyciel wprost z tabel
(`practical_sessions` / `practical_attempts`), bez funkcji RPC — polityki `admin all practical_*`
już na to pozwalają, a `on delete cascade` zabiera prace i zdarzenia. Przycisk przy sesji pokazuje
się dopiero przy statusie `finished`, żeby nikt nie skasował trwającego egzaminu klasie spod rąk.

**Praktyka — koniec pracy**: uczeń **nie dostaje linku do wyniku**. Po „Zakończ i oddaj"
ekran wraca do wpisywania PIN-u (20 s albo od razu przyciskiem), czyszcząc token, pliki
i zegar, żeby usiadł kolejny uczeń. Po osiągnięciu limitu opuszczeń albo gdy ostatnie zmiany nie dotarły na serwer, ekran
czeka 120 s i co 10 s pyta serwer, czy nauczyciel nie przywrócił pracy — wtedy uczeń wraca do edytora sam. Link do wyniku kopiuje nauczyciel w zakładce *Prace*.

## Zasady pracy w tym repo (ustalone z użytkownikiem)

- **Nie dotykaj `.env.local`.** Dwa razy nadpisałem ten plik i skasowałem anon key
  użytkownika — nie do odzyskania. Własnym serwerom dev podawaj zmienne inline
  i na osobnym porcie.
- **Nie uruchamiaj `next build` przy działającym serwerze użytkownika** — wspólny katalog
  `.next` ubija jego `npm run dev` na porcie 3000.
- **Pliki twórz narzędziami Write/Edit albo skryptem w Node**, nie heredokiem w bashu:
  cudzysłowy i backticki gubiły `\s+` i wypłukiwały template literale.
- Interfejs, komunikaty, komentarze i commity — **po polsku**. Commity bez polskich znaków.
- Zadania z kilku specyfikacji robimy **po kolei**, nie równolegle.

## Po stronie użytkownika (wciąż otwarte)

1. Wkleić `NEXT_PUBLIC_SUPABASE_ANON_KEY` do `.env.local` (przeze mnie skasowany).
2. Wykonać brakujące migracje (najnowsza: **064**) w Supabase SQL Editor — nic z nich nie było testowane
   na prawdziwej bazie, tylko na PGlite.
3. Dopisać konta nauczycieli do tabeli `admins` i wyłączyć publiczną rejestrację.

Drobiazg: w korzeniu repo leży pusty, przypadkowo zacommitowany plik `0` (commit b6b2337).
