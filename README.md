# INF.03 i INF.04 — mapa nauki i testy

Aplikacja dla dwóch kwalifikacji w jednej bazie i jednym wdrożeniu:

| Kwalifikacja | Klasy | Zakres |
|---|---|---|
| **INF.03** | 1a, 2a, 4e, 4d | Tworzenie i administrowanie stronami i aplikacjami internetowymi oraz bazami danych |
| **INF.04** | 3a, 4a, 4g | Projektowanie, programowanie i testowanie aplikacji (C# i React) |

Mapa tematów z postępem aktualizowanym na żywo, testy w stylu Kahoot i panel
nauczyciela. Klasa decyduje, którą kwalifikację widzi uczeń — jedna poprawka
bezpieczeństwa chroni obie, zamiast żyć w dwóch kopiach repozytorium.

Stack: Next.js 15 (App Router) · TypeScript (strict) · Tailwind CSS · Supabase (Postgres + Auth + Realtime).

## Uruchomienie

1. **Supabase** — utwórz projekt, potem w *SQL Editor* uruchom kolejno:
   - `supabase/schema.sql` — tabele, RLS, CHECK-i, funkcje, realtime
   - `supabase/002_test_pin.sql` — PIN-y testów, sesje, ocenianie po stronie serwera
   - `supabase/seed.sql` — kategorie, podtematy i 3 przykładowe testy (PIN-y są losowane — zobaczysz je w panelu)
   - `supabase/003_subtopic_links.sql` — materiały (linki) przy podtematach, zarządzane w panelu
   - `supabase/004_matching_questions.sql` — czwarty typ pytania: dopasowywanie par
   - `supabase/005_tab_switch.sql` — powód zakończenia testu i licznik zmian karty
   - `supabase/006_practical.sql` — moduł Praktyka (zadania, sesje, prace)
   - `supabase/007_practical_seed.sql` — przykładowe zadanie praktyczne „Rowerownia”
   - `supabase/008_security_hardening.sql` — **lista adminów** i poprawki po audycie bezpieczeństwa
   - `supabase/009_server_clock.sql` — zegar po stronie serwera i rejestrowanie utraty fokusa okna
   - `supabase/010_inf04.sql` — druga kwalifikacja: tabela `classes`, kolumna `qualification`
   - `supabase/011_inf04_seed.sql` — mapa nauki INF.04 (12 kategorii, ponad 50 podtematów, materiały)
   - `supabase/012_progress_author.sql` — podpis nauczyciela przy oznaczonym podtemacie
   - `supabase/013_progress_author_fix.sql` — poprawka: ręczne uzupełnienie autorów z SQL Editora
   - `supabase/014_progress_log.sql` — dziennik oznaczeń tematów (sekcja Logi w panelu)
   - `supabase/015_admin_invites.sql` — zaproszenia: nowy nauczyciel dostaje uprawnienia sam, przy zakładaniu konta
   - `supabase/016_cpp_grafika_java.sql` — działy C++ i grafika (GIMP) dla INF.03 oraz C++ i Java dla INF.04
   - `supabase/017_praktyka_todo_kalkulator.sql` — dwa zadania praktyczne na 60 minut (lista zadań, kalkulator napiwku)
   - `supabase/018_attempt_answers.sql` — odpowiedzi ucznia zapisywane przy wyniku (analiza pytań w panelu)
   - `supabase/019_klasy_1a_3a.sql` — klasy 1a (INF.03) i 3a (INF.04)
   - `supabase/020_gaps_questions.sql` — piąty typ pytania: uzupełnianie luk w kodzie
   - `supabase/021_inf03_program_nauczania.sql` — mapa INF.03 uzupełniona o braki względem programu nauczania (BHP, podstawy zawodu, multimedia, algorytmy, język zawodowy)
   - `supabase/022_przedmioty_nauczyciele.sql` — przedmioty z programu nauczania i przydział „kto co prowadzi” (sekcja *Nauczyciele*)
   - `supabase/023_inf04_braki.sql` — mapa INF.04 uzupełniona o braki z podstawy (wyjątki i klasy abstrakcyjne w C#, wzorce projektowe, prawo autorskie, dane w aplikacjach mobilnych, sesje i logowanie, testy niefunkcjonalne)
   - `supabase/030_dzial_w_wielu_przedmiotach.sql` — koniec z kopiami działów: dział mapy może należeć do wielu przedmiotów (uruchom po 025)
   - `supabase/024_inf04_ai.sql` — dział „Sztuczna inteligencja” dla klas 3a i 4a (Python, NumPy, Pandas, scikit-learn, OpenCV, OpenVINO, NLP)
   - `supabase/037_praktyka_react.sql` — zadania praktyczne w Reakcie: pliki `.jsx`, tryb zadania, test na kodzie źródłowym
   - `supabase/038_praktyka_react_zadanie.sql` — zadanie „Lista zakupow (React)" na 60 minut
   - `supabase/044_teoria_sql.sql` — teoria do wszystkich podtematów działu „Bazy danych i SQL” (przycisk **Teoria** na mapie)
   - `supabase/062_wizualizacje_teorii.sql` — animacje i rysunki w teorii (uruchom po plikach z teorią; działa z wersją aplikacji, która je zawiera)
   - `supabase/063_wizualizacje_teorii_2.sql` — druga partia animacji i rysunków (te same zasady co 062)
   - `supabase/064_sprawdzian_bez_utraty_pracy.sql` — zapis testu w trakcie, powrót po odświeżeniu, przywracanie pracy, limit PIN-ów na urządzenie

   Masz już bazę z poprzedniej wersji? Uruchom tylko **brakujące** migracje, po kolei. Ważne: gdy masz już `064`,
   nie uruchamiaj ponownie `002`, `006` ani `057` (odtworzyłyby stare wejście do testu i praktyki).
   Jeśli to się zdarzy, uruchom jeszcze raz `064`.
2. **Auth** (Authentication → Sign In / Providers):
   - załóż konta nauczycieli ręcznie: Authentication → Users → *Add user* (e-mail + hasło).
   - **nadaj im uprawnienia** — od migracji 008 samo zalogowanie nie wystarczy, konto musi być
     na liście w tabeli `admins`:

     ```sql
     insert into admins (user_id, note)
     select id, 'nauczyciel' from auth.users where email = 'adres@szkola.pl'
     on conflict (user_id) do nothing;
     ```

     Migracja 008 automatycznie dopisała konta, które istniały w chwili jej uruchomienia.
     Odebranie dostępu: `delete from admins where user_id = '…';`
   - zalecane mimo to: wyłącz „Allow new users to sign up”, żeby nie powstawały niepotrzebne konta.
3. **Zmienne środowiskowe** — skopiuj `.env.example` do `.env.local` i wpisz URL oraz
   **anon key** (Project Settings → API). Service role key nie jest potrzebny i nie może
   trafić do aplikacji.
4. `npm install` → `npm run dev` → http://localhost:3000

**Vercel:** zaimportuj repo, ustaw te same dwie zmienne w *Environment Variables*, deploy.

## PIN testu (jak w Kahoot)

1. **Nauczyciel:** Admin → *Testy i PIN-y* → „📺 Pokaż PIN klasie” (pełny ekran na rzutnik)
   albo „🔄 Nowy PIN” przed lekcją. Stary PIN przestaje działać, a rozpoczęte testy kończą się normalnie.
2. **Uczeń:** wybiera test → wpisuje 6-cyfrowy PIN → imię → test.
3. Bez poprawnego PIN-u uczeń **nie zobaczy pytań** i **nie zapisze wyniku**. Sprawdza to baza, nie
   przeglądarka: `open_test` → `begin_session` → `submit_attempt` (jednorazowa sesja).
4. Limit prób: 20 błędnych PIN-ów / 5 min z jednego IP na test (300 łącznie). Zmiana PIN-u zeruje licznik.
   W szkole cała klasa często ma jedno publiczne IP, dlatego limit ma zapas.

## Wygląd i układ

Stała kolumna nawigacji po lewej, treść po prawej — jak w panelu CRM. W pasku bocznym
są: nawigacja, wybór klasy (mapa nauki i postęp w panelu) oraz sekcje panelu
nauczyciela. Sekcja panelu jest w adresie, więc `/admin?sekcja=wyniki` otwiera się
od razu we właściwym miejscu, a przycisk „wstecz” działa.

Na telefonie kolumna chowa się za przyciskiem i wysuwa jako panel. Interfejs jest
płaski — bez gradientów i poświat — a zamiast emotek używamy ikon `lucide-react`.

## Struktura

```
app/roadmap        mapa nauki (Server Component + hook realtime)
app/testy          lista testów (live) i przebieg quizu /testy/[id]
app/admin          panel (chroniony przez middleware.ts) + /admin/login
components/        UI: roadmap/, tests/, admin/
lib/supabase/      klienci Supabase (przeglądarka, serwer) + walidacja env (tylko https)
lib/validation.ts  walidacja/sanityzacja — w formularzach i tuż przed zapytaniami
lib/hooks/         useRealtimeProgress, useSelectedClass
types/db.ts        typy tabel i funkcji RPC
supabase/          schema.sql, seed.sql
```

## Bezpieczeństwo — jak to działa

| Warstwa | Co chroni |
|---|---|
| **RLS** na wszystkich 6 tabelach | anon: tylko odczyt mapy i testów; zapis wyłącznie przez zalogowanych |
| **CHECK constraints** | długości tekstów, klasa musi istnieć w tabeli `classes` (FK), `score ≤ total`, limit 60–7200 s, poprawna struktura JSON pytań |
| **`test_keys`** (tylko admin) | poprawne odpowiedzi **nie** są w publicznej tabeli `tests` — nie da się ich podejrzeć w DevTools |
| **PIN + sesja** (`open_test`, `begin_session`) | pytania dostępne dopiero po PIN-ie; kolumna `tests.questions` zablokowana dla anon (uprawnienia kolumnowe); limit prób PIN |
| **`submit_attempt(session)`** (RPC) | ocena i pomiar czasu po stronie serwera, jeden zapis na sesję, sesja wygasa po limicie + 5 min; powód zakończenia spoza listy → `completed`, licznik zmian karty przycięty do 0–1000 |
| **`create_test()`** (RPC) | atomowy zapis testu + klucza, ponowna walidacja wszystkich pól w bazie |
| **Kod ucznia w Reakcie** (037) | React wklejany do piaskownicy jako tekst (jej CSP nie dopuszcza skryptów z adresu), JSX przepisywany poza nią; `import` sięga wyłącznie plików zadania oraz `react` i `react-dom/client` |
| **Odpowiedzi ucznia** (018) | zapisuje je wyłącznie `submit_attempt`, przycięte i o długości równej liczbie pytań (CHECK); czyta je tylko nauczyciel, klucz zostaje w `test_keys` |
| `lib/validation.ts` | ta sama walidacja w UI i przed każdym wywołaniem Supabase |
| React JSX | cały tekst użytkownika renderowany jako tekst; brak `dangerouslySetInnerHTML` (reguła ESLint `react/no-danger`) |
| Materiały (`subtopic_links`) | RLS: odczyt publiczny, zapis tylko dla zalogowanych; `href` tylko dla http(s) (CHECK w bazie + `safeLinkUrl` w UI) |
| Nagłówki (`middleware.ts` + `next.config.ts`) | **CSP z nonce na każde żądanie** (`strict-dynamic`, bez `unsafe-inline`), HSTS, `X-Frame-Options: DENY`, `nosniff`; `connect-src` tylko https/wss do Supabase |
| Kod ucznia (`public/sandbox.html`) | osobny dokument z własną, luźną CSP i `connect-src 'none'`; praca ucznia w zagnieżdżonej ramce `sandbox` (origin null) |
| `middleware.ts` | sesja weryfikowana przez `getUser()`; `/admin` bez sesji → `/admin/login` |
| Moduł Praktyka (RLS) | anon **nie ma** dostępu do żadnej tabeli modułu — tylko funkcje `SECURITY DEFINER` z tokenem podejścia (hash SHA-256 w bazie, token w `sessionStorage`) |
| Praktyka: limity | błędne PIN-y: 10 na minutę z jednego urządzenia i 100 z jednego adresu (cała szkoła wychodzi z jednego adresu, więc wspólny niski limit blokowałby klasę), nazwy plików z listy zadania, 200 KB na plik i 1 MB na projekt, limit zdarzeń na podejście |
| Uruchamianie kodu ucznia | iframe `sandbox` bez `allow-same-origin`, komunikacja tylko przez `postMessage` ze sprawdzaniem źródła; w panelu kod pokazujemy w Monaco (read-only) |
| Eksport CSV | wartości zaczynające się od `=`, `+`, `-`, `@` poprzedzone apostrofem (formula injection) |
| **Lista adminów** (008) | uprawnienia ma tylko konto wpisane do `admins`; samo zalogowanie nie wystarcza, dopisać się przez API nie można |
| **Ocena bez JS ucznia** (008) | testy strukturalne biegną z wyłączonymi skryptami ucznia; przy teście interakcyjnym dwa zgłoszenia wyniku = wykryta manipulacja i 0 pkt |
| Realtime na `tests` | publikowane tylko kolumny publiczne — treść pytań nie wychodzi w zdarzeniu realtime |
| **Zegar egzaminu** (009) | termin liczy baza (`quiz_time`, `practical_time`), klient synchronizuje się co 15–20 s; przestawienie zegara w systemie nic nie daje |
| **Nadzór** (`useProctorGuard`) | karta, **fokus okna** i pełny ekran — wspólnie dla części teoretycznej i praktycznej; obie wymagają pełnego ekranu. Limit opuszczeń ustawia nauczyciel, liczy je baza |
| **Jedna karta** (`useSingleTabLock`) | egzamin otwarty w drugiej karcie tej przeglądarki jest blokowany (pracuje pierwsza) |

### Audyt bezpieczeństwa

Pełny audyt (230 automatycznych sprawdzeń: RLS, wstrzyknięcia, podszywanie się, limity, nagłówki,
izolacja piaskownicy) opisuje [docs/audyt-bezpieczenstwa.md](docs/audyt-bezpieczenstwa.md).

**Odstępstwo od specyfikacji:** migracja 002 usuwa politykę `"anyone can submit attempt"`.
Pozwalała ona wstawić dowolny wynik bezpośrednio przez API, z pominięciem PIN-u i oceniania.

**Możliwy kolejny krok:** Supabase Edge Function z rate limitingiem per IP dla całego API
(obecnie limit dotyczy prób PIN-u, a zapis wyniku jest możliwy raz na sesję).

## Testy — zasady podejścia

- **Sześć typów pytań:** jednokrotny wybór, **wielokrotny wybór (checkboxy)**, lista rozwijana, pole tekstowe,
  **dopasowywanie par** (przeciąganie myszą albo dwa dotknięcia: element → pole)
  oraz **uzupełnianie luk w kodzie**. Pytanie z parami i pytanie z lukami zalicza
  się tylko w komplecie, bez punktów częściowych — tak samo pytanie z checkboxami.
- **Wielokrotny wybór:** poprawna może być więcej niż jedna opcja. W kreatorze
  zaznaczasz checkboxami wszystkie właściwe (przynajmniej jedną, ale nie wszystkie —
  takie pytanie niczego nie sprawdza). Uczeń dostaje punkt **za komplet**: brak jednej
  poprawnej albo jedna zbędna to zero. Kolejność zaznaczeń nie ma znaczenia. W analizie
  pytań widać, jak często zaznaczano każdą opcję — od razu wiadomo, który dystraktor działa.
- **Luki w kodzie:** w kreatorze wklejasz fragment kodu i oznaczasz luki jako
  `[[1]]`, `[[2]]`… (numery kolejno od 1, maks. 10). Każda luka ma własną listę
  akceptowanych odpowiedzi — do pięciu wariantów. Uczeń widzi kod z polami do
  wpisania w miejscach markerów; kod jest tylko tekstem, nic się nie uruchamia.
  Wielkość liter i spacje na brzegach nie mają znaczenia, tak jak w pytaniach
  otwartych. W analizie pytań widać skuteczność **każdej luki z osobna**, więc
  wiadomo, która konkretnie sypie całe pytanie.
- **Losowa kolejność pytań** przy każdym podejściu (Fisher–Yates, tylko w pamięci przeglądarki).
  Kolumna z odpowiedziami w pytaniach z parami też jest tasowana. Dane w `tests.questions` zostają bez zmian.
- **Bez cofania:** nie ma przycisku „Wstecz", a po przejściu dalej odpowiedzi nie da się zmienić.
  Cały quiz działa na jednym adresie, więc Wstecz w przeglądarce wychodzi z testu, a nie cofa pytanie.
- **Odświeżenie i awaria nie kończą testu:** odpowiedzi zapisują się w trakcie na serwerze i w przeglądarce. Po powrocie
  na tym samym komputerze uczeń widzi „Masz rozpoczęty test” i wraca do tego samego pytania. Zegar w tym czasie biegnie.
  Gdy komputer padł na dobre, nauczyciel ma w *Wynikach* listę „Niedokończone testy” i może ocenić zapisane odpowiedzi.
- **Pełny ekran:** test otwiera się na pełnym ekranie (jak część praktyczna) i musi w nim pozostać.
  Bez zgody przeglądarki na pełny ekran nie da się zacząć.
- **Nadzór:** przełączenie karty, **przejście do innego okna** (nawet gdy karta pozostaje widoczna)
  i wyjście z pełnego ekranu. Krótka utrata fokusu (do 3 s, np. powiadomienie systemu) się nie liczy, a na powrót na pełny
  ekran jest 10 s. Każde opuszczenie to ostrzeżenie blokujące odpowiadanie (zegar nie stoi). Limit ustawiasz przy teście
  (domyślnie 2, można wyłączyć). Po jego osiągnięciu test jest **wstrzymany**, a Ty decydujesz: „Wpuść z powrotem”
  albo „Oceń zapisane odpowiedzi”. Pytania bez odpowiedzi liczą się jako błędne.
  W panelu widać kolumnę „Zakończenie" i licznik opuszczeń.
- **Jedna karta:** otwarcie tego samego testu w drugiej karcie tej przeglądarki jest zablokowane —
  druga karta dostaje komunikat, pierwsza pracuje dalej.
- **Czas liczy serwer:** odliczanie startuje od terminu podanego przez bazę i jest z nią synchronizowane
  co 15 s, razem z zapisem odpowiedzi (`test_draft`). Przestawienie zegara w systemie nic nie daje.
- **Analiza pytań:** przy wyniku zapisuje się to, co uczeń odpowiedział, więc w panelu widać
  nie tylko ile klasa zdobyła punktów, ale **na czym się wykłada** (migracja 018).

  ⚠️ To wykrywa zachowanie tej przeglądarki. Nie wykryje telefonu obok ani drugiego komputera —
  traktuj to jako sygnał do sprawdzenia, nie jako dowód ściągania.

## Praktyka — symulator części praktycznej (HTML/CSS/JS)

Osobny moduł: nauczyciel uruchamia sesję z zadaniem, uczeń pracuje w webowym IDE, a ocena
powstaje w dwóch krokach — testy automatyczne, potem weryfikacja nauczyciela.

**Nauczyciel (Admin):**
1. *Zadania praktyczne* — kreator: treść arkusza w Markdown, pliki startowe, rozwiązanie wzorcowe,
   kryteria oceniane ręcznie i **deklaratywne testy automatyczne** (formularz, nie kod).
   Przycisk „Sprawdź na wzorcu" musi dać komplet zaliczonych testów, zanim zadanie da się oznaczyć jako gotowe.
2. *Sesje* — wybór zadania, klasy, czasu (domyślnie 150 min), progu zaliczenia i wklejania.
   Sesja dostaje 6-cyfrowy PIN i przechodzi: poczekalnia → trwa → zakończona. Czas startuje jednym
   kliknięciem dla całej klasy (zegar serwera). Tabela na żywo: kto dołączył, kiedy ostatnio zapisał,
   ile zmian karty i dużych wklejeń, czy oddał.
   Zakończoną sesję można **usunąć** — razem z nią znikają wszystkie jej prace, więc potwierdzenie
   podaje ich liczbę i przypomina o wcześniejszym eksporcie CSV.
3. *Prace* — podgląd plików (Monaco tylko do odczytu) i działającej strony, uruchomienie testów,
   korekta wyniku testu (z wymaganym uzasadnieniem; oryginał automatu zostaje), punkty za kryteria
   ręczne, komentarz, publikacja i eksport CSV. Każdą pracę można **usunąć** pojedynczo (kosz
   przy wierszu), gdyby w bazie miała zostać tylko część podejść.

**Technologia zadania:** w kreatorze wybierasz *HTML / CSS / JavaScript* albo *React (pliki .jsx)*.
Zadanie reactowe uruchamia się tak samo jak każde inne — uczeń nic nie instaluje:

- wejściem jest plik `.jsx` wskazany w `<script src>`, montowany przez `createRoot` w `<div id="root">`,
- komponenty można rozbić na osobne pliki i łączyć `import`-ami; poza projektem dostępne są
  `react` i `react-dom/client`,
- JSX przepisuje przeglądarka nauczyciela (podgląd ucznia robi to u siebie), a React serwujemy
  z własnego katalogu — **pracownia nie potrzebuje internetu**, ale po `git clone` trzeba raz
  uruchomić `npm run vendor` (robi to też `npm run dev` i `npm run build`),
- błąd składni JSX-a widać od razu: uczeń dostaje go w konsoli podglądu, nauczyciel —
  w komunikacie każdego testu, który tej pracy nie mógł uruchomić.

**Testowanie techniki, nie tylko efektu.** Do testów doszedł typ *Kod źródłowy zawiera /
nie zawiera*: sprawdza treść pliku (np. `useState`, `export default`, brak `innerHTML`).
Dowodzi tyle, że dany zapis jest w kodzie — nie że jest użyty poprawnie; podział
komponentów i pracę ze stanem dalej ocenia nauczyciel kryterium ręcznym.

⚠️ **Czego React kosztuje.** W zadaniach HTML/CSS/JS testy strukturalne biegną z wyłączonym
skryptem ucznia, więc nie da się ich oszukać podmianą DOM. Strona reactowa bez skryptu to
pusty `<div>`, więc tam testy muszą działać po zamontowaniu aplikacji — ich odporność spada
do poziomu testów scenariuszowych (jeden wynik na test, sprawdzanie w przeglądarce
nauczyciela, uczeń nie widzi rezultatu). Zadania HTML/CSS/JS są bez zmian.

**Uczeń:** `/praktyka` → PIN i imię → poczekalnia → tryb pełnoekranowy → IDE (arkusz | edytor | podgląd).
Kod zapisuje się sam (3 s po przerwie w pisaniu i co 30 s), odświeżenie strony wraca do pracy.
W edytorze działa **Emmet**: `ul>li*3` plus Tab rozwija się w listę, `m10` w `margin: 10px;`
— tak samo jak w VS Code. Skróty działają w plikach `.html` i `.css`; w JavaScripcie Emmet
nie ma zastosowania (jego tryb dla JS obsługuje JSX).
W pasku IDE odlicza zegar serwera (h:mm:ss) i stoi przycisk **Zakończ podejście** — uczeń może
oddać pracę przed czasem; potwierdzenie pokazuje, ile czasu jeszcze zostawało.
Kończy przyciskiem **Zakończ i oddaj**; po oddaniu ekran sam wraca do wpisywania PIN-u (po 20 s lub
od razu przyciskiem), więc przy tym komputerze może usiąść kolejny uczeń. Uczeń **nie dostaje linku do
wyniku** — praca leży w bazie, a ocenę ogłasza nauczyciel (w zakładce *Prace* jest przycisk kopiujący
link do wyniku, gdyby chciał go komuś przekazać).

**Wygoda nauczyciela:**
- *Zadania* — przy każdym zadaniu przyciski **Kopiuj** (kopia jako szkic) oraz **Eksport** do pliku JSON;
  **Importuj z pliku** wczytuje zadanie od innego nauczyciela (walidacja jak w kreatorze, zawsze jako szkic).
  Gotowa biblioteka: formularz z walidacją, galeria responsywna, cennik w tabeli, strona z trzech podstron,
  licznik z przełącznikiem motywu (migracja 027).
- *Prace* — **kolejka sprawdzania** (poprzednia / następna / następna do oceny / zapisz i następna),
  komentarz do każdego kryterium (uczeń zobaczy go po publikacji), **porównanie z rozwiązaniem wzorcowym**
  z podświetlonymi różnicami oraz znacznik **podobnej pracy** (podpowiedź, nie dowód).

**Ćwiczenia (bez PIN-u):** przy zadaniu można zaznaczyć „dostępne do ćwiczeń". Uczeń wchodzi wtedy z
`/praktyka` → *Ćwicz samodzielnie bez oceny*, pracuje bez limitu czasu, sam uruchamia testy (widzi, co
przechodzi, a co nie) i może zacząć od nowa. Praca zostaje w jego przeglądarce, nic nie trafia do bazy.
Uwaga: uczeń widzi wtedy definicję testów, więc nie włączaj tego przy zadaniu, które ma być jeszcze egzaminem.

**Jak to jest uruchamiane i oceniane**
- Podgląd i testy działają w `<iframe sandbox="allow-scripts allow-forms">` **bez** `allow-same-origin`,
  z treścią w `srcdoc`. Odwołania do `styl.css`, `skrypt.js` i linki do innych stron projektu
  podmieniamy na treść inline, bo w iframe nie ma serwera plików.
- Testy automatyczne uruchamia **przeglądarka nauczyciela** (nie uczeń — mógłby podmienić wynik;
  i nie serwer — po co uruchamiać cudzy kod na serwerze). Każdy test dostaje świeży iframe i 5 s limitu.
- Typy testów w tej wersji: `file_not_empty`, `selector_count`, `selector_text`, `selector_attribute`,
  `css_computed`, `html_lang_doctype`, `interaction` oraz `images_alt`, `form_labels`, `heading_structure`,
  `css_media`, `links_valid`, `no_js_errors`, `file_content`. Testy `css_computed` i `selector_count` można
  wykonać przy podanej szerokości okna (np. 375 px), żeby sprawdzić media queries. Typy `sql_*` i `php_output`
  dojdą z etapem PHP.
- Procent liczy baza (`practical_recalc`): punkty automatyczne po korektach + ręczne / maksimum.
- **Żadnej oceny przez AI.**

**Nadzór nad uczniem** — ten sam hook co w module Testy (`useProctorGuard`): przełączenie karty,
przejście do innego okna i wyjście z pełnego ekranu. Limit opuszczeń ustawiasz przy tworzeniu sesji (domyślnie 2, można
wyłączyć): do limitu uczeń dostaje ostrzeżenia, a po jego osiągnięciu praca jest oddawana (`ended_reason = 'tab_switch'`).
Jeśli to była pomyłka albo zepsuł się komputer, w podglądzie sesji masz **„Przywróć pracę”**: uczeń wraca do edytora z tym, co
napisał, także na innym komputerze (ten sam PIN i imię, przez 15 minut). „Zakończ sesję” dociera do uczniów w ciągu
ok. 15 s i zabiera też to, co dopisali po ostatnim zapisie. Każde zdarzenie trafia do dziennika z rodzajem (`tab_hidden`,
`focus_lost`, `fullscreen_exit`), a licznik prowadzi serwer. Duże wklejenia (≥200 znaków) zapisujemy
z długością, nazwą pliku i czasem — **bez treści**. Zegar nie zatrzymuje się na czas ostrzeżenia,
a termin końca jest odpytywany z serwera co 20 s (`practical_time`). Praca może być otwarta tylko
w jednej karcie.

⚠️ To wszystko są sygnały dla nauczyciela, nie blokada ściągania: nie wykryjemy telefonu obok ani
drugiego komputera. Pełną kontrolę daje Safe Exam Browser (tu nieintegrowany).

## Materiały przy podtematach

Każdy podtemat może mieć dowolną liczbę linków (teoria, zadania, film, arkusz…). Zarządza nimi
**Admin → Nauczyciele**: tabela „kto prowadzi który przedmiot”. Kolumny to przedmioty
z programu nauczania (BHP, język angielski zawodowy, przygotowanie do zawodu, bazy danych,
projektowanie stron, programowanie aplikacji), wiersze to nauczyciele — listę wpisujesz
ręcznie, bo plan układa się dla całego grona, także dla osób bez konta w aplikacji.
Kliknięcie w kratkę stawia lub zdejmuje krzyżyk, kliknięcie w nazwę przedmiotu pokazuje
działy mapy nauki, które się na nim realizuje (same główne tematy, bez podtematów).
Cały plan widzi wyłącznie zalogowany nauczyciel.

**Admin → Materiały**: wybierasz podtemat, dodajesz, edytujesz, usuwasz i przestawiasz kolejność
strzałkami. Zmiany widać u uczniów na żywo (Realtime na `subtopic_links`), bez redeployu.

Etykieta: 1–120 znaków. Adres: musi zaczynać się od `http://` lub `https://` — sprawdza to
formularz i `CHECK` w bazie, a `href` w widoku ucznia ustawiamy tylko dla adresów http(s),
więc `javascript:` nie ma jak trafić do DOM.

Migracja 003 przeniosła dotychczasowe `theory_url` / `tasks_url` do `subtopic_links` jako
„Teoria” i „Zadania”. Stare kolumny zostały w bazie, ale aplikacja ich już nie używa.

## Gotowe testy do wklejenia

W `supabase/testy/` leżą gotowe zestawy pytań — jeden plik to jeden test:

| Plik | Zakres | Pytań |
|---|---|---|
| `01-html-struktura-formularze-multimedia.sql` | HTML: struktura i semantyka, tabele, listy i formularze, grafika i multimedia | 40 |
| `02-css-selektory-uklad-rwd.sql` | CSS: selektory i kaskada, model pudełkowy, tła, Flexbox/Grid/pozycjonowanie, RWD | 40 |
| `03-js-zmienne-warunki-petle-funkcje.sql` | JS: zmienne i typy, napisy i ich metody, operatory logiczne, warunki, pętle, funkcje, Math | 40 |
| `04-js-tablice-obiekty-dom-walidacja.sql` | JS: tablice i ich metody, obiekty, DOM i zdarzenia, walidacja formularzy | 40 |

Pytania ułożone na podstawie materiałów podpiętych do podtematów w panelu
(w większości podsumowania „review” z freeCodeCamp v9). Każdy plik wkleja się
do SQL Editora i tworzy jeden test z wylosowanym PIN-em — zobaczysz go w panelu
w zakładce *Testy i PIN-y*.

`create_test` tutaj nie zadziała: wymaga zalogowanego admina, a w SQL Editorze
nie ma tokenu. Dlatego pliki wstawiają wiersze wprost do `tests` i `test_keys`,
a walidację kluczy, którą normalnie robi `create_test`, powtarza zestaw testów
`tests/sql/testy-tresc.mjs` — przechodzi każdy test jako uczeń i sprawdza, czy
komplet poprawnych odpowiedzi daje maksimum punktów.

## Instrukcja dla nauczycieli

[docs/Tebby-instrukcja-dla-nauczycieli.pdf](docs/Tebby-instrukcja-dla-nauczycieli.pdf) — dziewięć stron
dla osób, które mają z aplikacji korzystać, a nie ją rozwijać: czym jest, pierwsze logowanie,
mapa nauki i materiały, testy, egzamin praktyczny, wyniki i dziennik zmian, częste kłopoty
oraz ściąga „chcę… → gdzie kliknąć”.

Dokument powstaje ze skryptu `docs/generuj-instrukcje.py` (wymaga `pip install reportlab`).
Po zmianach w aplikacji popraw treść w skrypcie i uruchom go ponownie — gotowy PDF leży
w repozytorium, żeby dało się go po prostu wysłać.

## Jak dodać nauczyciela

Konto w Supabase Auth to jeszcze nie uprawnienia — nauczyciel musi mieć wiersz
w tabeli `admins`. Zamiast dopisywać go ręcznie po każdej rejestracji, użyj listy zaproszeń:

1. W SQL Editorze:

   ```sql
   insert into admin_invites (email, note)
   values ('nowy.nauczyciel@szkola.pl', 'informatyka')
   on conflict (email) do nothing;
   ```

2. Supabase → *Authentication → Users → Invite user* → ten sam adres. Osoba dostaje mejla,
   klika link, trafia na stronę **Ustaw hasło** (`/admin/haslo`) i **od razu ma dostęp
   do panelu** — trigger dopisuje ją do `admins` i zużywa zaproszenie.

   W Supabase → *Authentication → URL Configuration* **Site URL** musi wskazywać adres
   aplikacji, a lista **Redirect URLs** zawierać ten adres i `…/admin/haslo`. Link z mejla
   może wrócić na dowolną podstronę — aplikacja sama przeniesie gościa na ustawianie hasła
   razem z tokenem. Publiczna rejestracja zostaje **wyłączona**: kont nie zakłada się
   samodzielnie, tylko z zaproszenia.

Kto nie jest na liście, dostaje zwykłe konto bez dostępu do panelu. Zaproszenia dodaje się
wyłącznie z SQL Editora — dzięki temu nauczyciel nie może nadać uprawnień ani sobie, ani
komuś innemu przez aplikację. Oczekujące zaproszenia:
`select email, note, created_at from admin_invites order by created_at;`

Jeśli konto powstało wcześniej niż zaproszenie, wystarczy uruchomić migrację 015 ponownie —
nadrobi zaległości.

## Sprzątanie bazy i dziennik

- **Wyniki → Analiza pytań** — drugi widok tej samej zakładki: wybierasz test i widzisz
  procent poprawnych dla każdego pytania (domyślnie od najtrudniejszego) oraz **rozkład
  odpowiedzi**. Przy pytaniach zamkniętych — ile osób kliknęło każdą opcję, przy otwartych —
  co dokładnie wpisywali (grupowane tak, jak ocenia baza: bez wielkości liter i nadmiaru spacji),
  przy dopasowaniach — skuteczność każdej pary z osobna, bo punkt jest zero-jedynkowy i sam
  procent nie mówi, która para się sypie. To materiał na omówienie testu na lekcji.

  Analiza obejmuje podejścia napisane **po** migracji `018_attempt_answers.sql` — wcześniejsze
  nie mają zapisanych odpowiedzi i są liczone osobno. Pominięte są też podejścia do innej wersji
  testu (gdy pytania zmieniły się po napisaniu) — panel podaje, ile ich było.
- **Wyniki** — każdy wpis ma kosz, a w pasku narzędzi jest „Usuń widoczne (N)”, które
  kasuje dokładnie to, co zostało po filtrze (potwierdzenie podaje liczbę). Tak czyścisz
  bazę po serii kartkówek bez kasowania wszystkiego naraz.
- **Praktyka** — w *Sesjach* kosz przy zakończonej sesji kasuje ją wraz z pracami i zapisem
  nadzoru (kaskada w bazie), a w *Pracach* kosz przy wierszu kasuje pojedyncze podejście.
  Zadanie zostaje nienaruszone i można je wykorzystać w kolejnej sesji. Eksportuj CSV, zanim
  skasujesz — z bazy nie da się tego odzyskać.
- **Logi** — nowa sekcja z historią oznaczeń tematów: kiedy, w której klasie, jaki temat,
  zaznaczono czy odznaczono i przez kogo. Historia zostaje nawet po cofnięciu oznaczenia,
  bo zapisuje ją trigger w bazie (migracja `014_progress_log.sql`), a nie sama tabela
  postępu. Filtr po klasie i po nazwie tematu, plus „wyczyść starsze niż 90 dni”.
  Dziennik widzi wyłącznie nauczyciel.

## Kto oznaczył podtemat

Przy każdym ukończonym podtemacie — na mapie i w panelu — po prawej stronie kafelka
widnieje podpis nauczyciela, który go odhaczył.

- **Autora wpisuje trigger** z `auth.uid()`, nie przeglądarka. Cokolwiek klient przyśle
  w kolumnie `marked_by`, baza to nadpisze — nie da się podpisać cudzym nazwiskiem.
- Pokazujemy **nazwę własną**, którą nauczyciel ustawia w panelu (pole „Twój podpis przy
  tematach”, maks. 40 znaków). **E-mail ani identyfikator konta nigdy nie trafiają na stronę.**
- **Każdy odhaczony podtemat ma znacznik.** Z nazwiskiem, gdy autor jest znany i ustawił
  podpis; w pozostałych przypadkach neutralne „✓ oznaczone”. Wpisy sprzed migracji nie mają
  autora i nie zgadujemy, kto je zrobił — jeśli wiesz, że wszystkie są Twoje, na końcu
  `013_progress_author_fix.sql` jest gotowe zapytanie, które je uzupełni.
- W panelu przy własnych wpisach bez ustawionego podpisu widnieje „Ty”.
- Podpis widzą też uczniowie, bo mapa jest publiczna. Nie chcesz tego? Zostaw pole puste,
  wtedy nie pokaże się nic.

## Dwie kwalifikacje — jak to jest poukładane

Kwalifikacja jest kolumną, nie osobną instalacją:

- `classes` — lista klas i ich kwalifikacja. **Dopisanie kolejnej klasy to jeden
  insert** plus wpis w `CLASS_QUALIFICATION` w [types/db.ts](types/db.ts); nie trzeba już zmieniać CHECK-ów.
- `categories.qualification` — mapa nauki. Uczeń widzi kategorie swojej klasy.
- `tests.qualification` — nauczyciel wybiera kwalifikację przy tworzeniu testu,
  uczeń przełącza listę na `/testy`. Stare testy mają `inf03` z domyślnej wartości kolumny.
- Pozycje kategorii są unikalne **w obrębie kwalifikacji**, więc obie mogą mieć swoją „jedynkę”.

**Czego to nie obejmuje:** moduł Praktyka to nadal symulator HTML/CSS/JS. Egzamin
praktyczny INF.04 (aplikacja konsolowa w C#, aplikacja desktopowa/mobilna, dokumentacja)
wymaga kompilacji i uruchomienia kodu poza przeglądarką, czego ten IDE nie robi i nie
udaje, że robi. Sesje praktyczne można założyć dla 3a, 4a i 4g, ale sensownie wykorzystasz
je tylko do zadań webowych bez kroku budowania.

## Edycja treści mapy

Kategorie i podtematy są w tabelach `categories` / `subtopics` (edycja w Supabase Table Editor).
