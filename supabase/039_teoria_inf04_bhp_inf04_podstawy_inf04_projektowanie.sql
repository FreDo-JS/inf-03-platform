-- generuj: inf04-bhp,inf04-podstawy,inf04-projektowanie 039
-- =============================================================================
-- 039_teoria_inf04_bhp_inf04_podstawy_inf04_projektowanie.sql — teoria do podtematów: inf04-bhp, inf04-podstawy, inf04-projektowanie
--
-- Uruchom po 033_subtopic_notes.sql.
--
-- PLIK GENEROWANY: źródła w scripts/teoria/<dział>/*.md, generator
-- scripts/teoria/generuj.mjs. Poprawiasz treść w pliku .md i generujesz od nowa.
-- Istniejących notatek nie nadpisuje (on conflict do nothing).
--
--   inf04-bhp: inf04-bhp-przepisy, inf04-bhp-stanowisko, inf04-bhp-zagrozenia
--   inf04-podstawy: inf04-kodowanie-znakow, inf04-kolory-hex, inf04-siec-http, inf04-systemy-liczbowe
--   inf04-projektowanie: inf04-alg-heur, inf04-alg-tekst, inf04-analiza-wymagan, inf04-cykl-zycia, inf04-klient-serwer, inf04-listy-drzewa, inf04-narzedzia, inf04-paradygmaty, inf04-prawo, inf04-sortowanie, inf04-stos-kolejka, inf04-typy-danych, inf04-wyszukiwanie, inf04-wzorce, inf04-zabezpieczenia, inf04-zlozonosc
-- =============================================================================

do $$
begin
  if to_regclass('public.subtopic_notes') is null then
    raise exception 'Brakuje migracji 033_subtopic_notes.sql — uruchom ją przed 039.';
  end if;
end $$;

insert into subtopic_notes (subtopic_id, content_md)
select n.id, n.tresc
from (values
  ($t0$inf04-bhp-przepisy$t0$, $t0$**W skrócie:** w pracowni komputerowej najważniejsze zagrożenie to **prąd elektryczny**, potem **pożar** sprzętu i potknięcia o kable. Obowiązuje regulamin pracowni, zakaz samodzielnych napraw i jedzenia przy stanowisku. Przy wypadku kolejność jest zawsze ta sama: **zadbaj o własne bezpieczeństwo → odłącz źródło zagrożenia → oceń stan poszkodowanego → wezwij pomoc (112) → udzielaj pomocy do przyjazdu służb.**

## Podstawy prawne (w zarysie)

| Akt | Czego dotyczy |
|---|---|
| **Kodeks pracy**, dział X | obowiązki pracodawcy i pracownika w zakresie BHP, szkolenia, badania |
| Rozporządzenie w sprawie **BHP na stanowiskach z monitorami ekranowymi** | wymagania dla stanowiska, przerwy, okulary |
| Ogólne przepisy BHP | oświetlenie, temperatura, przestrzeń, drogi ewakuacyjne |
| Przepisy przeciwpożarowe | gaśnice, oznakowanie, ewakuacja |

**Obowiązki pracownika (ucznia w pracowni):** znać i przestrzegać przepisów BHP, uczestniczyć w szkoleniach, dbać o porządek na stanowisku, stosować się do poleceń przełożonego (nauczyciela), niezwłocznie zgłaszać zauważone zagrożenia i wypadki, poddawać się badaniom lekarskim.

**Obowiązki pracodawcy:** zapewnić bezpieczne warunki, przeszkolić (szkolenie wstępne i okresowe), zapewnić badania, wyposażyć stanowiska zgodnie z przepisami, prowadzić ocenę ryzyka zawodowego.

## Typowy regulamin pracowni komputerowej

1. Do pracowni wchodzi się tylko za zgodą nauczyciela.
2. **Zakaz jedzenia i picia** przy stanowisku komputerowym.
3. **Zakaz samodzielnego otwierania obudów**, naprawiania sprzętu, przełączania przewodów zasilających.
4. Zauważone uszkodzenia (luźne gniazdko, przetarty kabel, zapach spalenizny) — **natychmiast zgłosić** nauczycielowi.
5. Nie wolno dotykać elementów sieci elektrycznej mokrymi rękami.
6. Plecaki i torby nie mogą blokować przejść.
7. Nie instaluje się oprogramowania bez zgody, nie zmienia konfiguracji systemu.
8. Po zajęciach: wylogowanie, uporządkowanie stanowiska, wyłączenie sprzętu zgodnie z poleceniem.

## Bezpieczeństwo elektryczne

- Sprzęt zasilany jest napięciem **230 V** — groźnym dla życia.
- Przewody nie mogą być przetarte, zgniecione ani prowadzone przez przejścia.
- **Nie przeciąża się listew** (nie łączy kilku listew „w łańcuch”).
- W razie porażenia **najpierw odłącza się prąd** (wyłącznik, bezpiecznik, wyjęcie wtyczki), a dopiero potem dotyka poszkodowanego. Jeśli nie da się wyłączyć — odsuwa się go przedmiotem nieprzewodzącym (suchy drewniany kij), stojąc na suchym podłożu.

## Pożar sprzętu elektrycznego

- Urządzeń pod napięciem **nie gasi się wodą** (porażenie!).
- Do gaszenia sprzętu elektrycznego służy **gaśnica proszkowa** (ABC) lub **śniegowa (CO₂)** — CO₂ nie zostawia osadu, więc jest lepsza dla elektroniki. Koc gaśniczy — do małego pożaru.
- Kolejność: odłączyć zasilanie (jeśli bezpiecznie), ogłosić alarm, gasić tylko w początkowej fazie, w razie potrzeby ewakuować się i wezwać straż (**112** / **998**).

| Grupa pożarów | Co się pali | Przykład |
|---|---|---|
| A | ciała stałe | papier, drewno, tworzywa |
| B | ciecze | benzyna, rozpuszczalniki |
| C | gazy | propan, metan |
| D | metale | magnez, sód |
| F | tłuszcze w urządzeniach kuchennych | olej na patelni |

## Pierwsza pomoc — schemat

1. **Oceń bezpieczeństwo** miejsca (prąd, ogień) — nie stań się drugim poszkodowanym.
2. **Sprawdź przytomność**: głośno zapytaj, potrząśnij delikatnie za barki.
3. **Udrożnij drogi oddechowe** (odchylenie głowy, uniesienie żuchwy) i **oceń oddech** — patrz, słuchaj, wyczuj, do **10 sekund**.
4. **Wezwij pomoc**: numer **112** (lub 999). Podaj: co się stało, gdzie, ilu poszkodowanych, w jakim są stanie, swoje dane. Nie rozłączaj się pierwszy.
5. Jeśli **oddycha** — **pozycja boczna bezpieczna** i stała kontrola oddechu.
6. Jeśli **nie oddycha** — **resuscytacja (RKO)**: **30 uciśnięć** klatki piersiowej : **2 oddechy ratownicze**, tempo 100–120 uciśnięć/min, głębokość 5–6 cm u dorosłego. Jeśli jest **AED** — użyć go jak najszybciej i wykonywać polecenia urządzenia.

### Inne sytuacje

| Sytuacja | Postępowanie |
|---|---|
| Krwawienie | ucisk bezpośredni na ranę przez opatrunek, rękawiczki ochronne |
| Oparzenie termiczne | chłodzenie letnią wodą 10–20 min, jałowy opatrunek, nie przekłuwać pęcherzy |
| Omdlenie | ułożyć na plecach, unieść nogi, zapewnić dopływ powietrza |
| Atak padaczki | chronić głowę, odsunąć przedmioty, **nic nie wkładać do ust**, po ataku pozycja boczna |
| Porażenie prądem | odłączyć prąd, ocenić oddech, RKO w razie potrzeby, zawsze wezwać pomoc (zaburzenia rytmu serca mogą wystąpić później) |

## Wypadek przy pracy

Nagłe zdarzenie wywołane **przyczyną zewnętrzną**, powodujące uraz lub śmierć, **w związku z pracą**. Każdy wypadek zgłasza się przełożonemu; pracodawca powołuje zespół powypadkowy i sporządza protokół.

## Na egzaminie

- Sprzętu pod napięciem nie gasi się wodą — **gaśnica proszkowa lub CO₂**.
- Przy porażeniu prądem — **najpierw odłącz źródło prądu**.
- RKO: **30:2**, 100–120 uciśnięć na minutę.
- Numer alarmowy: **112**.
- Przytomny, oddychający poszkodowany → **pozycja boczna bezpieczna**.

## Sprawdź się

1. Czym ugasisz palący się zasilacz komputera?
2. Kolega leży przy listwie zasilającej i nie reaguje. Co robisz najpierw?
3. Podaj proporcję uciśnięć do oddechów w RKO osoby dorosłej.
4. Poszkodowany jest nieprzytomny, ale oddycha prawidłowo. W jakiej pozycji go układasz?
5. Wymień trzy zasady z regulaminu pracowni komputerowej.

**Odpowiedzi:** 1. Gaśnicą śniegową (CO₂) lub proszkową — nigdy wodą; najpierw, jeśli to bezpieczne, odłączyć zasilanie. 2. Odłączam źródło prądu (wyłącznik, bezpiecznik), dopiero potem podchodzę, oceniam przytomność i oddech, wzywam pomoc. 3. 30 uciśnięć : 2 oddechy. 4. W pozycji bocznej bezpiecznej, kontrolując oddech. 5. Np. zakaz jedzenia i picia przy stanowisku, zakaz otwierania obudów i samodzielnych napraw, obowiązek zgłaszania uszkodzeń nauczycielowi.$t0$),
  ($t0$inf04-bhp-stanowisko$t0$, $t0$**W skrócie:** stanowisko pracy z komputerem regulują przepisy (rozporządzenie w sprawie BHP na stanowiskach wyposażonych w monitory ekranowe). Chodzi o to, żeby ciało pracowało w **pozycji neutralnej**: plecy oparte, stopy na podłodze, przedramiona poziomo, górna krawędź ekranu na wysokości oczu lub nieco niżej, ekran ok. 40–75 cm od oczu. Dobre stanowisko to mniej bólu pleców, nadgarstków i oczu po wielu godzinach programowania.

## Pozycja neutralna — jak usiąść

| Część ciała | Prawidłowo | Typowy błąd |
|---|---|---|
| Stopy | całe na podłodze lub na podnóżku | dyndają albo są podwinięte pod krzesło |
| Kolana | zgięte ok. 90°, uda poziomo | kolana wyżej niż biodra |
| Plecy | oparte o oparcie, podparty odcinek lędźwiowy | garbienie się, siedzenie na brzegu krzesła |
| Ramiona | rozluźnione, łokcie przy tułowiu | podniesione barki |
| Łokcie | zgięte ok. 90°, przedramiona poziomo | ręce wyciągnięte daleko do klawiatury |
| Nadgarstki | proste, w linii przedramienia | wygięte w górę lub na boki |
| Głowa | prosto, wzrok lekko w dół | głowa wysunięta do przodu („szyja smartfonowa”) |

![Sylwetka osoby przy biurku z siedmioma ponumerowanymi zasadami prawidłowej pozycji i wersja z typowymi błędami](#wizualizacja-pozycja-przy-komputerze)

## Krzesło

Krzesło na stanowisku komputerowym powinno mieć:

- **regulowaną wysokość siedziska** (zwykle ok. 40–50 cm od podłogi),
- **oparcie z regulacją** wysokości i kąta pochylenia, z wyprofilowaniem podpierającym odcinek lędźwiowy,
- **podłokietniki** — najlepiej regulowane, na wysokości blatu, tak aby barki nie były uniesione,
- **stabilną podstawę** — co najmniej pięć podpór z kółkami,
- możliwość **obrotu** o 360°,
- siedzisko z zaokrągloną przednią krawędzią (nie uciska pod kolanami).

Kolejność regulacji: najpierw **wysokość siedziska** (stopy na podłodze, uda poziomo), potem **oparcie** (podparcie lędźwi), na końcu **podłokietniki** (na wysokości blatu). Jeśli przy dobrze ustawionym krześle stopy nie sięgają podłogi — stosuje się **podnóżek**.

## Monitor

- **Odległość**: 40–75 cm od oczu (praktycznie: długość wyciągniętej ręki). Przy dużych monitorach — dalej.
- **Wysokość**: górna krawędź ekranu na wysokości oczu lub trochę niżej, wzrok skierowany lekko w dół (ok. 15–20°).
- **Ustawienie względem okna**: bokiem do okna, żeby światło padało z boku. Nie tyłem do okna (odbicia na ekranie) i nie przodem (oślepia).
- **Regulacja**: ekran musi dać się pochylić i obrócić; jasność i kontrast ustawia się do warunków w pomieszczeniu.
- **Brak odbić i migotania** — matowa powłoka, odpowiednia częstotliwość odświeżania.
- Przy **dwóch monitorach**: główny na wprost, drugi obok; jeśli używa się obu tak samo — styk ekranów na wprost osi ciała.

## Klawiatura, mysz, blat

- **Klawiatura** oddzielna od monitora (w laptopie — zewnętrzna klawiatura i stojak lub stacja dokująca przy dłuższej pracy), z możliwością pochylenia, z matową powierzchnią. Przed klawiaturą ok. **10 cm wolnego blatu** na oparcie dłoni.
- **Mysz** na tej samej wysokości co klawiatura, blisko niej. Przy dolegliwościach nadgarstka — mysz pionowa, podkładka z żelową podpórką.
- **Blat**: wystarczająca powierzchnia na sprzęt i dokumenty, wysokość ok. 72–75 cm (lub biurko regulowane), wolne miejsce na nogi.
- **Uchwyt na dokumenty** — na wysokości ekranu, w tej samej odległości, żeby oko nie musiało ciągle zmieniać ostrości.

## Otoczenie stanowiska

| Czynnik | Wymaganie |
|---|---|
| Oświetlenie | ok. **500 lx** na blacie; światło rozproszone, bez olśnień; żaluzje lub rolety w oknach |
| Temperatura | ok. 20–24 °C, bez przeciągów |
| Wilgotność | ok. 40–60% — zbyt suche powietrze wysusza oczy |
| Hałas | jak najniższy; głośne urządzenia (drukarki, serwery) poza pomieszczeniem |
| Przestrzeń | odstępy między stanowiskami (min. 0,6 m między monitorem a tyłem sąsiedniego, 0,8 m między bokami monitorów) |
| Kable | prowadzone w korytkach, nie po podłodze — ryzyko potknięcia i porażenia |

## Laptop i praca zdalna

Laptop nie spełnia wymagań ergonomii przy długiej pracy: ekran jest za nisko, a klawiatura za wysoko jednocześnie. Rozwiązanie: **podstawka pod laptop** (ekran na wysokość oczu) + **zewnętrzna klawiatura i mysz**. Te same zasady obowiązują w domu przy pracy zdalnej — pracodawca ma obowiązek je zapewnić albo uzgodnić z pracownikiem.

## Na egzaminie

- Odległość oczu od monitora: **40–75 cm**.
- Górna krawędź ekranu **na wysokości oczu lub niżej**.
- Kąt w łokciach i kolanach ok. **90°**, stopy płasko na podłodze (ew. podnóżek).
- Krzesło: regulowana wysokość, oparcie z podparciem lędźwi, podłokietniki, **pięcioramienna podstawa** na kółkach.
- Monitor **bokiem do okna**, oświetlenie ok. 500 lx.

## Sprawdź się

1. W jakiej odległości od oczu powinien znajdować się monitor?
2. Jak ustawić monitor względem okna i dlaczego?
3. Uczeń po ustawieniu krzesła tak, by łokcie były na wysokości blatu, nie sięga stopami podłogi. Co należy zrobić?
4. Ile podpór powinna mieć podstawa krzesła na stanowisku komputerowym?
5. Dlaczego przy długiej pracy na laptopie stosuje się zewnętrzną klawiaturę?

**Odpowiedzi:** 1. Ok. 40–75 cm. 2. Bokiem do okna — światło nie odbija się w ekranie i nie oślepia użytkownika. 3. Zastosować podnóżek. 4. Co najmniej pięć (z kółkami). 5. Bo przy laptopie nie da się jednocześnie mieć ekranu na wysokości oczu i klawiatury na wysokości łokci — po podniesieniu laptopa na podstawkę potrzebna jest osobna klawiatura.$t0$),
  ($t0$inf04-bhp-zagrozenia$t0$, $t0$**W skrócie:** praca przy komputerze wygląda na bezpieczną, ale wielogodzinne siedzenie przed ekranem obciąża **wzrok** (zespół widzenia komputerowego), **kręgosłup** (bóle szyi, lędźwi), **nadgarstki** (zespół cieśni nadgarstka, RSI) i **psychikę** (stres, wypalenie). Podstawową ochroną są **przerwy**: przepisy dają co najmniej **5 minut przerwy po każdej godzinie** pracy przy monitorze, wliczanej do czasu pracy.

## Zagrożenia i ich skutki

| Obszar | Zagrożenie | Objawy | Jak zapobiegać |
|---|---|---|---|
| Wzrok | zespół widzenia komputerowego (CVS) | pieczenie, suchość, łzawienie, zamazany obraz, bóle głowy | zasada 20-20-20, mruganie, dobre oświetlenie, badania okulistyczne |
| Kręgosłup szyjny | głowa wysunięta do przodu | ból karku, sztywność, bóle głowy | monitor na wysokości oczu, przerwy, ćwiczenia |
| Kręgosłup lędźwiowy | długotrwałe siedzenie, garbienie | ból krzyża, drętwienie nóg | oparcie z podparciem lędźwi, wstawanie co godzinę |
| Nadgarstki i dłonie | RSI, zespół cieśni nadgarstka | mrowienie palców, ból, osłabienie chwytu | proste nadgarstki, podpórki, mysz pionowa, przerwy |
| Krążenie | zastój krwi w nogach | obrzęki, uczucie ciężkich nóg, ryzyko zakrzepicy | ruch, zmiana pozycji, nie zakładać nogi na nogę |
| Psychika | stres, presja terminów, praca w izolacji | zmęczenie, rozdrażnienie, bezsenność, wypalenie | planowanie pracy, przerwy, granica między pracą a domem |
| Elektryczność | porażenie prądem | — | sprawne przewody, nie otwierać obudów, nie przeciążać listew |

## Wzrok — zespół widzenia komputerowego

Przy patrzeniu w ekran **rzadziej mrugamy** (nawet trzykrotnie), więc oko wysycha. Do tego mięśnie oka przez wiele godzin utrzymują ostrość na jednej odległości.

- **Zasada 20-20-20**: co **20 minut** spójrz na **20 sekund** na coś oddalonego o ok. **20 stóp (6 m)**.
- Świadome mruganie, krople nawilżające przy suchości oka.
- Jasność ekranu dopasowana do otoczenia (nie świecący ekran w ciemnym pokoju).
- Wieczorem tryb nocny / ograniczenie światła niebieskiego — poprawia sen.
- Pracodawca **refunduje okulary korygujące wzrok**, jeśli lekarz medycyny pracy stwierdzi taką potrzebę przy pracy z monitorem.

## Układ ruchu

**Siedzenie samo w sobie** obciąża krążki międzykręgowe bardziej niż stanie, a bezruch męczy mięśnie posturalne. Najlepsza pozycja to **następna pozycja** — liczy się zmienianie jej, a nie idealne siedzenie bez ruchu.

Proste ćwiczenia w przerwie:
- krążenia barków i wolne skłony głowy na boki,
- wyprost pleców z rękami splecionymi nad głową,
- rozciąganie nadgarstków (dłoń w dół / w górę, druga ręka delikatnie dociska),
- kilka przysiadów lub krótki spacer, np. po wodę.

**RSI** (Repetitive Strain Injury) — urazy z powtarzalnych ruchów: klikanie, pisanie. **Zespół cieśni nadgarstka** — ucisk nerwu pośrodkowego w kanale nadgarstka; mrowienie kciuka, wskazującego i środkowego palca, szczególnie w nocy.

## Przerwy w pracy — co mówią przepisy

- Przy pracy z monitorem ekranowym co najmniej **4 godziny dziennie** pracownik ma prawo do **co najmniej 5 minut przerwy po każdej godzinie** pracy przy ekranie.
- Przerwa jest **wliczana do czasu pracy** (płatna).
- Przerw nie można „skumulować” na koniec dnia — chodzi o regularne oderwanie wzroku i zmianę pozycji.
- Zamiast przerwy można łączyć pracę przy monitorze z innymi zajęciami, niewymagającymi patrzenia w ekran (przez co najmniej 5 minut).
- Osobno obowiązuje przerwa **15 minut** przy dniu pracy co najmniej 6 godzin (Kodeks pracy).

Technika **Pomodoro** (25 min pracy, 5 min przerwy, po czterech cyklach dłuższa przerwa) dobrze łączy się z tymi wymaganiami.

## Zagrożenia psychospołeczne w IT

- **Presja terminów** i nadgodziny przed wdrożeniem („crunch”).
- **Przeciążenie informacyjne** — powiadomienia, komunikatory, przełączanie się między zadaniami.
- **Siedzący tryb życia** i praca zdalna w izolacji.
- **Wypalenie zawodowe** — wyczerpanie, cynizm, spadek efektywności.

Przeciwdziałanie: realistyczne szacowanie zadań, przerwy, wyłączanie powiadomień w czasie skupienia, sport, rozmowa z przełożonym o przeciążeniu.

## Badania lekarskie

Pracownik przy komputerze przechodzi **badania wstępne, okresowe i kontrolne** u lekarza medycyny pracy, w tym badanie okulistyczne. Ich koszt ponosi pracodawca.

## Na egzaminie

- Przerwa: **min. 5 minut po każdej godzinie** pracy przy monitorze, **wliczana do czasu pracy**.
- Zasada **20-20-20** chroni wzrok.
- Zespół cieśni nadgarstka / RSI — skutek powtarzalnych ruchów i złego ułożenia dłoni.
- Okulary korygujące: refunduje pracodawca, gdy lekarz stwierdzi potrzebę.

## Sprawdź się

1. Ile wynosi minimalna przerwa przy pracy z monitorem i jak często przysługuje?
2. Czy ta przerwa jest wliczana do czasu pracy?
3. Na czym polega zasada 20-20-20?
4. Programista skarży się na mrowienie palców prawej dłoni, nasilające się w nocy. Jakie schorzenie można podejrzewać?
5. Dlaczego przy pracy przed ekranem oczy wysychają?

**Odpowiedzi:** 1. Co najmniej 5 minut po każdej godzinie pracy przy monitorze. 2. Tak. 3. Co 20 minut patrzymy przez 20 sekund na obiekt oddalony o ok. 6 m (20 stóp). 4. Zespół cieśni nadgarstka (RSI). 5. Bo patrząc w ekran, mrugamy znacznie rzadziej.$t0$),
  ($t0$inf04-kodowanie-znakow$t0$, $t0$**W skrócie:** komputer przechowuje tylko liczby, więc każdy znak tekstu ma przypisany **kod**. **ASCII** to 7-bitowa tabela 128 znaków (litery łacińskie, cyfry, znaki sterujące) — bez polskich liter. **Unicode** to jedna wspólna lista wszystkich znaków świata (ponad 150 tys.), a **UTF-8** to najpopularniejszy sposób zapisania kodów Unicode w bajtach: znaki ASCII zajmują **1 bajt**, polskie litery **2 bajty**, emoji **4 bajty**. Błędne kodowanie daje „krzaczki” typu `Ä…` zamiast `ą`.

## ASCII

| Zakres kodów | Zawartość |
|---|---|
| 0–31, 127 | znaki sterujące: 9 = tabulator (`\t`), 10 = nowa linia LF (`\n`), 13 = powrót karetki CR (`\r`) |
| 32 | spacja |
| 48–57 | cyfry `0`–`9` |
| 65–90 | wielkie litery `A`–`Z` |
| 97–122 | małe litery `a`–`z` |

Zależności, które często wykorzystuje się w zadaniach:
- `'a'` − `'A'` = **32** — zmiana wielkości litery to dodanie lub odjęcie 32 (w binarnym: zmiana jednego bitu),
- cyfra znakowa na liczbę: `'7'` − `'0'` = 7,
- kolejne litery mają kolejne kody — na tym opiera się **szyfr Cezara**.

```csharp
char c = 'A';
int kod = (int)c;          // 65
char nast = (char)(c + 1); // 'B'
char mala = (char)(c + 32);// 'a'
int cyfra = '7' - '0';     // 7
```

**Rozszerzone ASCII** (kody 128–255) nie jest jednym standardem — różne strony kodowe przypisywały tam różne znaki: **ISO-8859-2** (Latin-2, polskie znaki na Linuksie i WWW), **Windows-1250** (Windows), **CP852** (konsola DOS). Ten sam bajt mógł znaczyć `ą` w jednym kodowaniu i coś zupełnie innego w drugim — stąd dawne „krzaczki”.

## Unicode i UTF-8

**Unicode** przypisuje każdemu znakowi **punkt kodowy** zapisywany jako `U+` i liczba HEX: `A` = U+0041, `ą` = U+0105, `€` = U+20AC, 😀 = U+1F600.

**UTF-8** zapisuje te punkty kodowe zmienną liczbą bajtów:

| Zakres punktów kodowych | Bajty | Przykład |
|---|---|---|
| U+0000 – U+007F | 1 | `A` → `41` (zgodne z ASCII) |
| U+0080 – U+07FF | 2 | `ą` → `C4 85` |
| U+0800 – U+FFFF | 3 | `€` → `E2 82 AC` |
| U+10000 – U+10FFFF | 4 | 😀 → `F0 9F 98 80` |

Zalety UTF-8: **pełna zgodność z ASCII**, brak problemów z kolejnością bajtów, oszczędność miejsca dla tekstów łacińskich. To domyślne kodowanie WWW, JSON-a, plików źródłowych, Gita.

Inne kodowania Unicode:
- **UTF-16** — 2 lub 4 bajty na znak; używa go wewnętrznie **C#/.NET, Java i JavaScript** (typ `char` to 16 bitów).
- **UTF-32** — zawsze 4 bajty; proste, ale marnuje miejsce.

**BOM** (Byte Order Mark, U+FEFF) — opcjonalny znacznik na początku pliku. W UTF-8 bywa przyczyną „dziwnych znaków” na początku strony lub błędów parsowania — lepiej zapisywać pliki jako UTF-8 bez BOM.

## Długość tekstu a liczba bajtów

```csharp
string s = "żółw";
s.Length;                                  // 4 znaki
System.Text.Encoding.UTF8.GetBytes(s).Length; // 7 bajtów (ż, ó, ł po 2 + w)
```

```javascript
"żółw".length;                         // 4
new TextEncoder().encode("żółw").length; // 7
"😀".length;                           // 2 — emoji to w UTF-16 para zastępcza!
```

## Skąd się biorą „krzaczki” (mojibake)

Tekst zapisany w jednym kodowaniu odczytano w innym. Najczęściej plik jest w UTF-8, a program czyta go jako Windows-1250 lub ISO-8859-2: `ą` (bajty `C4 85`) wyświetla się jako dwa znaki `Ä…`.

Rozwiązanie — wszędzie to samo kodowanie:
- pliki źródłowe zapisane jako UTF-8,
- w HTML: `<meta charset="utf-8">` (w kodzie), w nagłówku HTTP: `Content-Type: text/html; charset=utf-8`,
- baza danych: `utf8mb4` w MySQL (zwykłe `utf8` w MySQL obsługuje tylko 3 bajty, więc nie zapisze emoji),
- konsola C#: `Console.OutputEncoding = System.Text.Encoding.UTF8;` gdy polskie znaki wyświetlają się źle.

## Inne reprezentacje danych (dla pełnego obrazu)

| Dane | Reprezentacja |
|---|---|
| liczby całkowite | binarnie, ujemne w kodzie U2 |
| liczby rzeczywiste | zmiennoprzecinkowo (IEEE 754): znak, wykładnik, mantysa — stąd `0.1 + 0.2 != 0.3` |
| wartości logiczne | 0 / 1 (zwykle cały bajt) |
| obraz | piksele, każdy jako składowe RGB |
| dźwięk | próbki amplitudy (np. 44 100 próbek na sekundę) |

## Na egzaminie

- ASCII: 7 bitów, 128 znaków; `A` = 65, `a` = 97, `0` = 48.
- UTF-8: 1–4 bajty na znak, zgodny z ASCII; polskie litery — 2 bajty.
- C#, Java i JavaScript trzymają tekst w UTF-16.
- „Krzaczki” = niezgodność kodowania zapisu i odczytu.

## Sprawdź się

1. Jaki kod ASCII ma litera `C`, a jaki `c`?
2. Ile bajtów zajmuje w UTF-8 słowo „kot”, a ile „koń”?
3. Dlaczego UTF-8 jest zgodny z ASCII?
4. Na stronie zamiast „ł” widać „Ĺ‚”. Co jest najbardziej prawdopodobną przyczyną?
5. Jak w C# zamienić znak `'5'` na liczbę 5 bez metod konwersji?

**Odpowiedzi:** 1. `C` = 67, `c` = 99. 2. „kot” — 3 bajty, „koń” — 4 bajty (ń zajmuje 2). 3. Znaki o kodach 0–127 zapisuje jednym bajtem o tej samej wartości co w ASCII. 4. Tekst zapisany w UTF-8 jest odczytywany jako Windows-1250/ISO-8859-2 (np. brak `charset=utf-8`). 5. `'5' - '0'`.$t0$),
  ($t0$inf04-kolory-hex$t0$, $t0$**W skrócie:** kolor na ekranie powstaje z mieszania trzech świateł: **R**ed, **G**reen, **B**lue (synteza addytywna). Każda składowa ma zwykle **8 bitów**, czyli wartość **0–255**, co daje 256³ ≈ **16,7 mln** kolorów (24 bity). Zapis **HEX** `#RRGGBB` to te same trzy liczby zapisane szesnastkowo — po dwie cyfry na składową. Zadanie typu „zamień `#AA41FF` na RGB” to zwykła konwersja trzech par cyfr HEX na liczby dziesiętne.

## Jak czytać zapis HEX

`#AA41FF` dzielimy na pary:

| Para | Składowa | Obliczenie | Wartość |
|---|---|---|---|
| AA | Red | 10·16 + 10 | **170** |
| 41 | Green | 4·16 + 1 | **65** |
| FF | Blue | 15·16 + 15 | **255** |

Wynik: `rgb(170, 65, 255)` — fiolet z przewagą niebieskiego.

W drugą stronę: `rgb(18, 200, 7)`:
- 18 = 1·16 + 2 → `12`
- 200 = 12·16 + 8 → `C8`
- 7 = 0·16 + 7 → `07` (zawsze **dwie** cyfry — zero wiodące!)

Wynik: `#12C807`.

## Kolory, które warto znać

| Kolor | HEX | RGB |
|---|---|---|
| czarny | `#000000` | 0, 0, 0 |
| biały | `#FFFFFF` | 255, 255, 255 |
| czerwony | `#FF0000` | 255, 0, 0 |
| zielony (lime) | `#00FF00` | 0, 255, 0 |
| niebieski | `#0000FF` | 0, 0, 255 |
| żółty | `#FFFF00` | 255, 255, 0 |
| cyjan | `#00FFFF` | 0, 255, 255 |
| magenta | `#FF00FF` | 255, 0, 255 |
| szary 50% | `#808080` | 128, 128, 128 |

Reguły do szybkiego „czytania” koloru:
- równe trzy składowe → **odcień szarości** (`#333333` ciemny, `#CCCCCC` jasny),
- dominuje jedna para → kolor wpada w tę barwę,
- czerwony + zielony = żółty, zielony + niebieski = cyjan, czerwony + niebieski = magenta (synteza addytywna, światło).

## Zapisy skrócone i rozszerzone

| Zapis | Znaczenie |
|---|---|
| `#F80` | skrót od `#FF8800` — każda cyfra podwojona |
| `#AA41FF80` | ósma i dziewiąta cyfra to **alfa** (przezroczystość): 80₁₆ = 128 ≈ 50% krycia |
| `rgba(170, 65, 255, 0.5)` | alfa jako ułamek 0–1 (CSS) |
| `#80AA41FF` | w **WPF/XAML i Androidzie** alfa jest **na początku**: `#AARRGGBB` |

Uwaga na tę różnicę: w CSS `#RRGGBBAA`, w XAML (WPF, .NET MAUI) `#AARRGGBB`.

## Modele barw

| Model | Zastosowanie | Składowe |
|---|---|---|
| **RGB** | ekrany, grafika na WWW, aplikacje | czerwony, zielony, niebieski (addytywny) |
| **CMYK** | druk | cyjan, magenta, żółty, czarny (subtraktywny) |
| **HSL / HSV** | dobór kolorów w programach graficznych | barwa (0–360°), nasycenie, jasność/wartość |

## Kolory w kodzie

```csharp
// WinForms
button1.BackColor = Color.FromArgb(170, 65, 255);
button1.BackColor = ColorTranslator.FromHtml("#AA41FF");

// rozbicie koloru HEX na składowe
string hex = "AA41FF";
int r = Convert.ToInt32(hex.Substring(0, 2), 16);  // 170
int g = Convert.ToInt32(hex.Substring(2, 2), 16);  // 65
int b = Convert.ToInt32(hex.Substring(4, 2), 16);  // 255
```

```xml
<!-- XAML (WPF / .NET MAUI): #AARRGGBB albo #RRGGBB -->
<Button Background="#AA41FF" />
<Label TextColor="#80AA41FF" />
```

```javascript
// JavaScript: z HEX na RGB
const hex = "#AA41FF";
const r = parseInt(hex.slice(1, 3), 16);
const g = parseInt(hex.slice(3, 5), 16);
const b = parseInt(hex.slice(5, 7), 16);

// z RGB na HEX — padStart pilnuje dwóch cyfr
const naHex = (n) => n.toString(16).padStart(2, "0").toUpperCase();
"#" + naHex(18) + naHex(200) + naHex(7);   // "#12C807"
```

W React (zadania z suwakami R, G, B) kolor składa się zwykle jako `` `rgb(${r}, ${g}, ${b})` `` i przypisuje do stylu bloku.

## Głębia koloru

| Bity na piksel | Liczba kolorów |
|---|---|
| 1 | 2 (czarno-biały) |
| 8 | 256 (paleta) |
| 16 (High Color) | 65 536 |
| 24 (True Color) | ok. 16,7 mln |
| 32 | 24 bity koloru + 8 bitów kanału alfa |

## Na egzaminie

- `#RRGGBB`: po **dwie** cyfry HEX na składową, każda składowa 0–255.
- `FF` = 255, `80` = 128, `00` = 0.
- Przy zamianie na HEX pamiętaj o **zerze wiodącym** (7 → `07`).
- RGB jest addytywny (światło), CMYK — subtraktywny (druk).

## Sprawdź się

1. Zamień `#1E90FF` na zapis RGB.
2. Zapisz `rgb(255, 165, 0)` w HEX.
3. Jaki kolor ma `#999999`?
4. Ile kolorów można zapisać w 24-bitowej głębi barw?
5. Czym różni się zapis `#80FF0000` w XAML od `#FF000080` w CSS?

**Odpowiedzi:** 1. rgb(30, 144, 255). 2. `#FFA500`. 3. Szary (wszystkie składowe równe, 153). 4. 2²⁴ = 16 777 216. 5. Oba oznaczają półprzezroczysty czerwony: w XAML alfa jest na początku (`#AARRGGBB`), w CSS na końcu (`#RRGGBBAA`).$t0$),
  ($t0$inf04-siec-http$t0$, $t0$**W skrócie:** aplikacja, która pobiera dane z internetu, korzysta z warstwowego modelu **TCP/IP**: adres **IP** wskazuje komputer, **port** wskazuje program na tym komputerze, **TCP** dba o niezawodne dostarczenie danych, a **HTTP** określa, jak wygląda zapytanie i odpowiedź. Typowa wymiana: klient wysyła żądanie `GET /api/produkty`, serwer odpowiada kodem **200** i treścią w **JSON**. Programista musi rozumieć metody, kody statusu, nagłówki i to, skąd się biorą błędy typu 404, 500 czy CORS.

## Model TCP/IP

| Warstwa | Zadanie | Przykładowe protokoły |
|---|---|---|
| Aplikacji | dane konkretnych usług | HTTP/HTTPS, DNS, FTP, SMTP, SSH, WebSocket |
| Transportowa | połączenie między programami (porty), niezawodność | **TCP**, **UDP** |
| Internetowa | adresowanie i trasowanie pakietów | **IP** (IPv4, IPv6), ICMP (ping) |
| Dostępu do sieci | przesył w sieci lokalnej | Ethernet, Wi-Fi |

Model **OSI** ma 7 warstw (fizyczna, łącza danych, sieciowa, transportowa, sesji, prezentacji, aplikacji) — TCP/IP łączy górne trzy w jedną warstwę aplikacji.

## Adres IP, port, DNS

- **Adres IPv4**: cztery liczby 0–255, np. `192.168.1.10`. **IPv6**: 128 bitów zapisanych szesnastkowo, np. `2001:db8::1`.
- `127.0.0.1` / `localhost` — **pętla zwrotna**, własny komputer. Serwer deweloperski działa właśnie tam.
- Adresy prywatne (sieci lokalne): `10.x.x.x`, `172.16–31.x.x`, `192.168.x.x`.
- **Port** (0–65535) identyfikuje usługę. Para *adres IP + port* to **gniazdo (socket)**.
- **DNS** zamienia nazwę domeny (`example.com`) na adres IP.

| Port | Usługa |
|---|---|
| 80 | HTTP |
| 443 | HTTPS |
| 21 | FTP |
| 22 | SSH |
| 25 | SMTP |
| 53 | DNS |
| 3306 | MySQL |
| 3000 | serwer deweloperski Reacta (npm start) |
| 4200 | serwer deweloperski Angulara (ng serve) |
| 5000/5001, 7xxx | ASP.NET Core (Kestrel), zależnie od szablonu |

## TCP a UDP

| | TCP | UDP |
|---|---|---|
| Połączenie | nawiązywane (**three-way handshake**: SYN, SYN-ACK, ACK) | bezpołączeniowy |
| Niezawodność | potwierdzenia, retransmisja, kolejność pakietów | brak gwarancji |
| Szybkość | wolniejszy | szybszy, mniejszy narzut |
| Zastosowania | WWW, poczta, przesyłanie plików, API | gry online, VoIP, strumienie wideo, DNS |

## HTTP — zapytanie i odpowiedź

HTTP jest **bezstanowy**: każde żądanie jest niezależne, serwer sam z siebie nie pamięta poprzednich (stan utrzymuje się ciasteczkami, sesjami, tokenami).

Przykładowe żądanie:

```http
POST /api/zamowienia HTTP/1.1
Host: sklep.example.com
Content-Type: application/json
Authorization: Bearer eyJhbGciOi...

{"produktId": 12, "ilosc": 2}
```

Przykładowa odpowiedź:

```http
HTTP/1.1 201 Created
Content-Type: application/json; charset=utf-8
Location: /api/zamowienia/501

{"id": 501, "status": "nowe"}
```

### Metody

| Metoda | Znaczenie | Typowe użycie w REST |
|---|---|---|
| **GET** | pobierz zasób | lista produktów, szczegóły |
| **POST** | utwórz nowy zasób / wyślij dane | dodanie zamówienia, logowanie |
| **PUT** | zastąp cały zasób | aktualizacja całego rekordu |
| **PATCH** | zmień część zasobu | zmiana statusu |
| **DELETE** | usuń zasób | usunięcie rekordu |

GET nie powinien zmieniać danych na serwerze; parametry GET trafiają do adresu (`?kategoria=3`), więc nie przesyła się nimi haseł.

### Kody odpowiedzi

| Grupa | Znaczenie | Najważniejsze |
|---|---|---|
| 1xx | informacyjne | 101 Switching Protocols (WebSocket) |
| **2xx** | sukces | **200 OK**, **201 Created**, 204 No Content |
| **3xx** | przekierowania | 301 Moved Permanently, 302 Found, 304 Not Modified |
| **4xx** | błąd klienta | **400 Bad Request**, **401 Unauthorized** (brak logowania), **403 Forbidden** (brak uprawnień), **404 Not Found**, 405 Method Not Allowed, 409 Conflict, 429 Too Many Requests |
| **5xx** | błąd serwera | **500 Internal Server Error**, 502 Bad Gateway, 503 Service Unavailable |

### Ważne nagłówki

| Nagłówek | Rola |
|---|---|
| `Content-Type` | typ treści: `application/json`, `text/html`, `multipart/form-data` |
| `Accept` | jakiej odpowiedzi oczekuje klient |
| `Authorization` | dane uwierzytelniające, np. token `Bearer` |
| `Cookie` / `Set-Cookie` | ciasteczka (sesja) |
| `Cache-Control` | zasady przechowywania w pamięci podręcznej |
| `Access-Control-Allow-Origin` | **CORS** — z jakich domen przeglądarka pozwoli czytać odpowiedź |

## HTTPS

HTTPS = HTTP przez **TLS**. Szyfruje transmisję, zapewnia integralność i potwierdza tożsamość serwera **certyfikatem** wystawionym przez urząd certyfikacji. Port 443. Hasła, tokeny i dane osobowe przesyła się wyłącznie przez HTTPS.

## Jak aplikacja wysyła żądanie

```csharp
// C# — HttpClient (aplikacja konsolowa, desktopowa, .NET MAUI)
using var http = new HttpClient();
var odp = await http.GetAsync("https://api.example.com/produkty");
odp.EnsureSuccessStatusCode();          // wyjątek przy 4xx/5xx
string json = await odp.Content.ReadAsStringAsync();
```

```javascript
// JavaScript — fetch (React)
const odp = await fetch("/api/produkty");
if (!odp.ok) throw new Error("Błąd " + odp.status);   // fetch NIE rzuca przy 404/500
const dane = await odp.json();
```

## Typowe problemy

- **CORS** — frontend na `localhost:3000` pyta API na `localhost:5000`: to inne pochodzenie (inny port), więc serwer musi zezwolić nagłówkiem `Access-Control-Allow-Origin`.
- **Mixed content** — strona HTTPS pobiera zasób przez HTTP; przeglądarka blokuje.
- **Timeout** — serwer nie odpowiada; aplikacja powinna pokazać komunikat, a nie zawiesić się.
- **Brak sieci** w aplikacji mobilnej — trzeba obsłużyć wyjątek i ewentualnie uprawnienie `INTERNET` w Androidzie.

Narzędzia diagnostyczne: `ping`, `tracert`/`traceroute`, `nslookup`, `ipconfig`/`ip a`, zakładka **Sieć (Network)** w narzędziach deweloperskich przeglądarki, Postman.

## Na egzaminie

- IP wskazuje komputer, **port** — usługę; HTTP 80, HTTPS 443.
- TCP jest niezawodny i połączeniowy, UDP szybki i bezpołączeniowy.
- GET pobiera, POST tworzy, PUT/PATCH zmienia, DELETE usuwa.
- 2xx sukces, 4xx błąd klienta (404, 401, 403), 5xx błąd serwera (500).
- HTTP jest bezstanowy.

## Sprawdź się

1. Czym różni się kod 401 od 403?
2. Którą metodą HTTP wyślesz dane formularza rejestracji?
3. Dlaczego do transmisji rozmowy głosowej częściej używa się UDP niż TCP?
4. Co oznacza adres `127.0.0.1`?
5. Aplikacja React na porcie 3000 nie może odczytać odpowiedzi z API na porcie 5000, choć API działa. Jaka jest prawdopodobna przyczyna?

**Odpowiedzi:** 1. 401 — użytkownik nie jest uwierzytelniony (brak/nieprawidłowe logowanie); 403 — jest zalogowany, ale nie ma uprawnień. 2. POST. 3. Bo liczy się niskie opóźnienie, a pojedynczy zgubiony pakiet jest mniej szkodliwy niż czekanie na retransmisję. 4. Pętlę zwrotną — własny komputer (localhost). 5. Brak zgody CORS — serwer nie zwraca nagłówka `Access-Control-Allow-Origin` dla `http://localhost:3000`.$t0$),
  ($t0$inf04-systemy-liczbowe$t0$, $t0$**W skrócie:** system pozycyjny o podstawie *p* zapisuje liczbę cyframi od 0 do *p*−1, a każda pozycja ma wagę *p*ⁿ. Komputer liczy w **dwójkowym (BIN, p=2)**, a programista często używa **szesnastkowego (HEX, p=16)**, bo jedna cyfra HEX to dokładnie **4 bity**, oraz **ósemkowego (OCT, p=8)** — jedna cyfra to **3 bity**. Na egzaminie trzeba sprawnie zamieniać liczby między tymi systemami i wykonywać proste działania na liczbach binarnych.

## Systemy w skrócie

| System | Podstawa | Cyfry | Zapis w kodzie (C#, C++, Java, JS) |
|---|---|---|---|
| dziesiętny (DEC) | 10 | 0–9 | `255` |
| dwójkowy (BIN) | 2 | 0, 1 | `0b11111111` |
| ósemkowy (OCT) | 8 | 0–7 | `0377` w C/C++ i Javie, `0o377` w JS |
| szesnastkowy (HEX) | 16 | 0–9, A–F | `0xFF` |

W zadaniach zapisuje się podstawę w indeksie: 1011₂, 17₈, 2F₁₆, 47₁₀ — albo z literą: `1011b`, `2Fh`.

## Wartości cyfr szesnastkowych

| HEX | DEC | BIN | | HEX | DEC | BIN |
|---|---|---|---|---|---|---|
| 0 | 0 | 0000 | | 8 | 8 | 1000 |
| 1 | 1 | 0001 | | 9 | 9 | 1001 |
| 2 | 2 | 0010 | | A | 10 | 1010 |
| 3 | 3 | 0011 | | B | 11 | 1011 |
| 4 | 4 | 0100 | | C | 12 | 1100 |
| 5 | 5 | 0101 | | D | 13 | 1101 |
| 6 | 6 | 0110 | | E | 14 | 1110 |
| 7 | 7 | 0111 | | F | 15 | 1111 |

Warto znać na pamięć potęgi dwójki: 1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024.

## Zamiana na dziesiętny — suma wag

Każdą cyfrę mnożymy przez podstawę podniesioną do numeru pozycji (licząc od 0 z prawej):

- 101101₂ = 1·32 + 0·16 + 1·8 + 1·4 + 0·2 + 1·1 = **45**
- 2F₁₆ = 2·16 + 15·1 = **47**
- 175₈ = 1·64 + 7·8 + 5·1 = **125**

## Zamiana z dziesiętnego — dzielenie z resztą

Dzielimy liczbę przez podstawę, zapisujemy reszty, a wynik czytamy **od ostatniej reszty do pierwszej** (od dołu do góry).

45 → BIN:

| Dzielenie | Wynik | Reszta |
|---|---|---|
| 45 : 2 | 22 | 1 |
| 22 : 2 | 11 | 0 |
| 11 : 2 | 5 | 1 |
| 5 : 2 | 2 | 1 |
| 2 : 2 | 1 | 0 |
| 1 : 2 | 0 | 1 |

Odczyt od dołu: **101101₂**.

Szybsza metoda dla BIN: odejmuj największe mieszczące się potęgi dwójki. 45 = 32 + 8 + 4 + 1 → bity na pozycjach 5, 3, 2, 0 → 101101.

## BIN ↔ HEX i BIN ↔ OCT — grupowanie bitów

Nie trzeba przechodzić przez dziesiętny:

- **BIN → HEX**: dziel bity na grupy **po 4 od prawej**, każdą grupę zamień na cyfrę HEX.
  1011 0110₂ → B6₁₆
- **HEX → BIN**: każdą cyfrę HEX rozpisz na 4 bity. 3E₁₆ → 0011 1110₂
- **BIN → OCT**: grupy **po 3 bity od prawej**. 101 101₂ → 55₈
- **OCT → HEX**: przez dwójkowy: 755₈ → 111 101 101 → 1 1110 1101 → 1ED₁₆

## Działania na liczbach binarnych

**Dodawanie**: 0+0=0, 0+1=1, 1+1=10 (0 i przeniesienie 1), 1+1+1=11.

```text
   1011   (11)
 + 0110   ( 6)
 ------
  10001   (17)
```

**Odejmowanie**: 0−1 wymaga pożyczki z wyższej pozycji (10−1=1).

**Mnożenie**: jak pisemne dziesiętne, tylko łatwiejsze — mnożymy przez 0 lub 1 i dodajemy przesunięte wiersze. Mnożenie przez 2 to **przesunięcie bitów w lewo** (`x << 1`), dzielenie całkowite przez 2 — w prawo (`x >> 1`).

## Liczby ujemne — kod U2

Komputery zapisują liczby całkowite ze znakiem w **kodzie uzupełnień do dwóch (U2)**. Najstarszy bit ma wagę **ujemną**: w 8 bitach to −128.

Jak zapisać −5 w 8 bitach:
1. 5 = 0000 0101
2. odwróć bity (negacja): 1111 1010
3. dodaj 1: **1111 1011**

Zakres liczby *n*-bitowej w U2: od −2ⁿ⁻¹ do 2ⁿ⁻¹−1. Dla 8 bitów: −128…127, dla `int` (32 bity): ok. −2,1 mld…2,1 mld. Przekroczenie zakresu to **przepełnienie** (overflow) — np. 127 + 1 w typie `sbyte` daje −128.

## Jednostki informacji

| Jednostka | Wielkość |
|---|---|
| bit (b) | 0 lub 1 |
| bajt (B) | 8 bitów |
| kilobajt (kB) | 1000 B (SI); KiB = 1024 B |
| megabajt (MB) | 1000 kB; MiB = 1024 KiB |
| gigabajt (GB) | 1000 MB; GiB = 1024 MiB |

Bajt przechowuje 256 wartości (0–255 bez znaku), czyli dokładnie **dwie cyfry HEX** (00–FF).

## Konwersje w kodzie

```csharp
// C#
int n = Convert.ToInt32("101101", 2);     // 45
string bin = Convert.ToString(45, 2);     // "101101"
string hex = 45.ToString("X");            // "2D"
int z = Convert.ToInt32("2D", 16);        // 45
```

```javascript
// JavaScript
parseInt("101101", 2);   // 45
(45).toString(2);        // "101101"
(45).toString(16);       // "2d"
```

Na egzaminie praktycznym bywa zadanie „napisz własną funkcję konwersji” — wtedy implementuje się algorytm dzielenia z resztą w pętli, bez gotowych metod.

```csharp
static string NaSystem(int liczba, int podstawa)
{
    const string cyfry = "0123456789ABCDEF";
    if (liczba == 0) return "0";
    string wynik = "";
    while (liczba > 0)
    {
        wynik = cyfry[liczba % podstawa] + wynik;  // reszta na początek
        liczba /= podstawa;
    }
    return wynik;
}
```

## Na egzaminie

- Jedna cyfra HEX = 4 bity, jedna cyfra OCT = 3 bity.
- Zamiana DEC → inny system: dzielenie z resztą, odczyt reszt **od końca**.
- FF₁₆ = 255₁₀ = 1111 1111₂.
- Liczby ujemne: kod U2 (negacja bitów + 1).

## Sprawdź się

1. Zamień 1101 0111₂ na system szesnastkowy i dziesiętny.
2. Zamień 100₁₀ na system dwójkowy.
3. Ile wynosi 1F₁₆ + 1₁₆ w systemie dziesiętnym?
4. Zapisz liczbę 63₈ w systemie dwójkowym.
5. Jak w kodzie U2 (8 bitów) wygląda liczba −1?

**Odpowiedzi:** 1. D7₁₆ = 215₁₀. 2. 1100100₂ (64 + 32 + 4). 3. 20₁₆ = 32₁₀. 4. 110 011₂ (6 → 110, 3 → 011). 5. 1111 1111.$t0$),
  ($t0$inf04-alg-heur$t0$, $t0$**W skrócie:** **algorytm heurystyczny** szuka rozwiązania **dobrego, ale niekoniecznie najlepszego** w rozsądnym czasie. Stosuje się go, gdy dokładny algorytm byłby zbyt wolny — tak jest w **problemie komiwojażera (TSP)**: znaleźć najkrótszą trasę odwiedzającą każde miasto dokładnie raz i wracającą do startu. Sprawdzenie wszystkich tras to **(n−1)!/2** możliwości — dla 20 miast ok. 6·10¹⁶, czyli lata obliczeń. Heurystyka **najbliższego sąsiada** daje trasę w ułamku sekundy, zwykle o kilkanaście–kilkadziesiąt procent dłuższą od optymalnej.

## Algorytm dokładny a heurystyczny

| | Dokładny | Heurystyczny |
|---|---|---|
| Wynik | zawsze optymalny | przybliżony, „wystarczająco dobry” |
| Czas | może rosnąć wykładniczo lub silniowo | zwykle wielomianowy, szybki |
| Gwarancja | tak | brak (czasem znane ograniczenie błędu) |
| Kiedy | małe dane, wymagana pewność | duże dane, ograniczony czas |

Problemy, dla których nie znamy szybkich algorytmów dokładnych, nazywa się **NP-trudnymi** — należą do nich TSP, problem plecakowy (w ogólnej postaci), układanie planu lekcji, kolorowanie grafu.

## Problem komiwojażera (TSP)

Dane: miasta i odległości między każdą parą (graf pełny z wagami). Szukamy **cyklu Hamiltona** o najmniejszej sumie wag.

| Liczba miast | Liczba różnych tras (n−1)!/2 |
|---|---|
| 5 | 12 |
| 10 | 181 440 |
| 15 | ok. 4,4·10¹⁰ |
| 20 | ok. 6·10¹⁶ |

Zastosowania: trasy kurierów i śmieciarek, wiercenie otworów w płytkach PCB, kolejność odwiedzin serwisanta, planowanie produkcji.

### Brute force (dokładnie, tylko dla małych n)

Generujemy wszystkie permutacje miast (z ustalonym miastem startowym), liczymy długość każdej trasy i wybieramy najkrótszą. Złożoność **O(n!)**.

### Heurystyka najbliższego sąsiada (algorytm zachłanny)

1. Zacznij w mieście startowym.
2. Spośród **nieodwiedzonych** wybierz **najbliższe** miasto i przejdź do niego.
3. Powtarzaj, aż odwiedzisz wszystkie.
4. Wróć do miasta startowego.

Złożoność **O(n²)**.

```csharp
static (List<int> trasa, double dlugosc) NajblizszySasiad(double[,] odl, int start = 0)
{
    int n = odl.GetLength(0);
    var odwiedzone = new bool[n];
    var trasa = new List<int> { start };
    odwiedzone[start] = true;
    double suma = 0;
    int akt = start;

    for (int krok = 1; krok < n; krok++)
    {
        int najblizsze = -1;
        double min = double.MaxValue;
        for (int j = 0; j < n; j++)
        {
            if (!odwiedzone[j] && odl[akt, j] < min)
            {
                min = odl[akt, j];
                najblizsze = j;
            }
        }
        odwiedzone[najblizsze] = true;
        trasa.Add(najblizsze);
        suma += min;
        akt = najblizsze;
    }
    suma += odl[akt, start];      // powrót do startu
    trasa.Add(start);
    return (trasa, suma);
}
```

### Przykład

Odległości między miastami A, B, C, D:

| | A | B | C | D |
|---|---|---|---|---|
| A | – | 10 | 15 | 20 |
| B | 10 | – | 35 | 25 |
| C | 15 | 35 | – | 30 |
| D | 20 | 25 | 30 | – |

Najbliższy sąsiad od A: A → B (10) → D (25) → C (30) → A (15) = **80**. Optymalna trasa A → B → D → C → A też ma 80 — tu heurystyka trafiła, ale nie zawsze tak jest. Wynik zależy też od **miasta startowego**; prosta poprawa to uruchomić heurystykę z każdego miasta i wziąć najlepszy wynik.

![Animacja: na mapie siedmiu polskich miast trasa zawsze biegnie do najbliższego nieodwiedzonego miasta, a na końcu jest porównana z najkrótszą](#wizualizacja-komiwojazer)

### Ulepszanie trasy — 2-opt

Bierzemy dwie krawędzie trasy, „rozplątujemy” je (odwracamy fragment między nimi) i zostawiamy zmianę, jeśli trasa się skróciła. Powtarzamy, dopóki są poprawy. Usuwa skrzyżowania trasy.

## Inne heurystyki i metaheurystyki

| Metoda | Idea |
|---|---|
| **Algorytm zachłanny** | w każdym kroku wybór lokalnie najlepszy (najbliższy sąsiad, wydawanie reszty największymi nominałami) |
| **Wspinaczka (hill climbing)** | drobne zmiany rozwiązania, akceptowane tylko poprawy — może utknąć w optimum lokalnym |
| **Symulowane wyżarzanie** | czasem akceptuje gorsze rozwiązanie (z malejącym prawdopodobieństwem), by wyjść z optimum lokalnego |
| **Algorytm genetyczny** | populacja rozwiązań, krzyżowanie, mutacje i selekcja najlepszych — jak ewolucja |
| **Algorytm mrówkowy** | wirtualne mrówki zostawiają „feromon” na dobrych trasach — dobry dla TSP |
| **Przeszukiwanie tabu** | lista zakazanych ruchów zapobiega krążeniu wokół tych samych rozwiązań |
| **A\*** | wyszukiwanie najkrótszej ścieżki z heurystyką szacującą odległość do celu (gry, nawigacja) |

## Algorytm zachłanny — wydawanie reszty

```csharp
static Dictionary<int, int> Reszta(int kwota, int[] nominaly)   // nominały malejąco
{
    var wynik = new Dictionary<int, int>();
    foreach (int n in nominaly)
    {
        if (kwota >= n)
        {
            wynik[n] = kwota / n;
            kwota %= n;
        }
    }
    return wynik;
}
// Reszta(87, new[] { 50, 20, 10, 5, 2, 1 }) → 50×1, 20×1, 10×1, 5×1, 2×1
```

Dla polskich nominałów zachłanny daje wynik optymalny, ale dla nominałów {1, 3, 4} i kwoty 6 wybierze 4 + 1 + 1 (3 monety), a optimum to 3 + 3 (2 monety) — dowód, że heurystyka nie gwarantuje najlepszego wyniku.

## Kiedy wybrać heurystykę

- dane są duże, a dokładny algorytm ma złożoność wykładniczą lub silniową,
- wynik potrzebny „na teraz” (nawigacja, gry),
- niewielka strata jakości jest akceptowalna,
- dane wejściowe i tak są przybliżone (np. czasy przejazdu).

## Na egzaminie

- Heurystyka: szybko, dobrze, ale **bez gwarancji optimum**.
- TSP: najkrótszy cykl przez wszystkie miasta; brute force O(n!).
- Najbliższy sąsiad: zawsze idź do najbliższego nieodwiedzonego, na końcu wróć; O(n²).
- Zachłanny = lokalnie najlepszy wybór w każdym kroku.

## Sprawdź się

1. Dlaczego problemu komiwojażera dla 30 miast nie rozwiązuje się metodą sprawdzenia wszystkich tras?
2. Opisz kroki heurystyki najbliższego sąsiada.
3. Czy wynik heurystyki najbliższego sąsiada zależy od miasta startowego?
4. Podaj przykład, w którym algorytm zachłanny wydawania reszty nie daje najmniejszej liczby monet.
5. Na czym polega różnica między wspinaczką a symulowanym wyżarzaniem?

**Odpowiedzi:** 1. Liczba tras to (n−1)!/2 — dla 30 miast astronomicznie dużo (ok. 4·10³⁰), obliczenia trwałyby dłużej niż istnieje wszechświat. 2. Start w wybranym mieście; w każdym kroku przejście do najbliższego nieodwiedzonego miasta; po odwiedzeniu wszystkich powrót do startu. 3. Tak — różne miasta startowe mogą dać trasy o różnej długości. 4. Nominały {1, 3, 4}, kwota 6: zachłanny 4+1+1 (3 monety), optymalnie 3+3 (2 monety). 5. Wspinaczka akceptuje tylko poprawy (utyka w optimum lokalnym), wyżarzanie czasem akceptuje gorsze rozwiązania, by z niego wyjść.$t0$),
  ($t0$inf04-alg-tekst$t0$, $t0$**W skrócie:** algorytmy tekstowe przetwarzają napisy znak po znaku: odwracają je, sprawdzają **palindromy** i **anagramy**, zliczają znaki, wyszukują **wzorzec** w tekście. Najprostsze **szyfry** też są algorytmami tekstowymi: **szyfr Cezara** przesuwa każdą literę o stałą liczbę pozycji w alfabecie (szyfr podstawieniowy), a **szyfry przestawieniowe** nie zmieniają liter, tylko ich **kolejność**. To częsty temat zadania konsolowego na egzaminie praktycznym.

## Podstawowe operacje na napisach (C#)

| Operacja | Kod |
|---|---|
| długość | `s.Length` |
| znak o indeksie | `s[i]` (od 0) |
| fragment | `s.Substring(start, dlugosc)` |
| wielkie / małe litery | `s.ToUpper()`, `s.ToLower()` |
| czy litera / cyfra | `char.IsLetter(c)`, `char.IsDigit(c)` |
| usunięcie spacji z końców | `s.Trim()` |
| podział na słowa | `s.Split(' ', StringSplitOptions.RemoveEmptyEntries)` |
| zamiana | `s.Replace("a", "b")` |
| wyszukanie | `s.IndexOf("kot")`, `s.Contains("kot")` |
| odwrócenie | `new string(s.Reverse().ToArray())` |
| kod znaku | `(int)c`, znak z kodu `(char)65` |

Napisy w C# są **niezmienne** — przy budowaniu wyniku w pętli używaj `StringBuilder`.

## Klasyczne algorytmy

### Odwracanie napisu

```csharp
static string Odwroc(string s)
{
    char[] t = s.ToCharArray();
    for (int i = 0, j = t.Length - 1; i < j; i++, j--)
        (t[i], t[j]) = (t[j], t[i]);
    return new string(t);
}
```

### Palindrom

Słowo czytane tak samo od przodu i od tyłu (kajak, „Kobyła ma mały bok” po usunięciu spacji i wielkości liter).

```csharp
static bool Palindrom(string s)
{
    string t = new string(s.Where(char.IsLetterOrDigit).ToArray()).ToLower();
    for (int i = 0; i < t.Length / 2; i++)
        if (t[i] != t[t.Length - 1 - i]) return false;
    return true;
}
```

### Anagram

Dwa słowa składają się z tych samych liter w innej kolejności (*kot* — *tok*). Sposoby: posortować litery obu słów i porównać, albo policzyć wystąpienia liter.

```csharp
static bool Anagram(string a, string b)
{
    if (a.Length != b.Length) return false;
    var licz = new int[char.MaxValue + 1];
    foreach (char c in a.ToLower()) licz[c]++;
    foreach (char c in b.ToLower()) if (--licz[c] < 0) return false;
    return true;
}
```

### Zliczanie samogłosek, słów, częstość znaków

```csharp
int samogloski = s.ToLower().Count(c => "aąeęioóuy".Contains(c));
int slowa = s.Split(' ', StringSplitOptions.RemoveEmptyEntries).Length;

var czestosc = new Dictionary<char, int>();
foreach (char c in s) czestosc[c] = czestosc.GetValueOrDefault(c) + 1;
```

### Wyszukiwanie wzorca (naiwne)

Sprawdzamy każdą pozycję startową tekstu: czy kolejne znaki zgadzają się ze wzorcem. Złożoność O(n·m). Szybsze algorytmy: **KMP** (Knuth–Morris–Pratt) i **Boyer–Moore** — nie cofają się niepotrzebnie w tekście.

```csharp
static List<int> ZnajdzWszystkie(string tekst, string wzorzec)
{
    var wyniki = new List<int>();
    for (int i = 0; i <= tekst.Length - wzorzec.Length; i++)
    {
        int j = 0;
        while (j < wzorzec.Length && tekst[i + j] == wzorzec[j]) j++;
        if (j == wzorzec.Length) wyniki.Add(i);
    }
    return wyniki;
}
```

## Szyfr Cezara

Każdą literę zastępujemy literą przesuniętą o **k** pozycji w alfabecie (Juliusz Cezar używał k = 3). Po `Z` wracamy do `A` — stąd **modulo 26**.

| Jawny | A | B | C | X | Y | Z |
|---|---|---|---|---|---|---|
| Szyfr (k=3) | D | E | F | A | B | C |

Wzory (litery numerowane od 0): szyfrowanie `(x + k) mod 26`, deszyfrowanie `(x − k + 26) mod 26`.

```csharp
static string Cezar(string tekst, int k)
{
    k = ((k % 26) + 26) % 26;                 // obsługa ujemnego i dużego klucza
    var sb = new System.Text.StringBuilder();
    foreach (char c in tekst)
    {
        if (c >= 'A' && c <= 'Z') sb.Append((char)('A' + (c - 'A' + k) % 26));
        else if (c >= 'a' && c <= 'z') sb.Append((char)('a' + (c - 'a' + k) % 26));
        else sb.Append(c);                    // spacje, cyfry, polskie znaki bez zmian
    }
    return sb.ToString();
}
// Cezar("Ala ma kota", 3)  → "Dod pd nrwd"
// deszyfrowanie: Cezar(szyfrogram, -3)
```

**ROT13** to szyfr Cezara z k = 13 — zaszyfrowanie dwa razy przywraca tekst.

Słabość: tylko **25 kluczy** — łamie się go **atakiem brute force** (sprawdzenie wszystkich przesunięć) albo **analizą częstości** liter (najczęstsza litera szyfrogramu odpowiada najczęstszej literze języka).

![Animacja: dwa koła z alfabetem przesuniętym o klucz k pokazują, jak każda litera zamienia się na inną](#wizualizacja-szyfr-cezara)

## Szyfry przestawieniowe (transpozycyjne)

Litery zostają te same, zmienia się ich **kolejność**.

### Przestawienie par / odwrócenie

Najprostsze: zamiana sąsiednich znaków parami (`INFORMATYKA` → `NIOFMRTAKYA`) albo odwrócenie tekstu.

### Szyfr płotkowy (rail fence)

Tekst zapisujemy zygzakiem w *n* wierszach, a odczytujemy wierszami. Dla `PROGRAMISTA` i 2 wierszy:

```text
P . O . R . M . S . A
. R . G . A . I . T .
```

Szyfrogram: `PORMSA` + `RGAIT` = `PORMSARGAIT`.

### Szyfr kolumnowy

Tekst wpisujemy wierszami do tabeli o *k* kolumnach i odczytujemy **kolumnami** (często w kolejności wyznaczonej przez słowo-klucz).

```csharp
static string Kolumnowy(string tekst, int kolumny)
{
    var sb = new System.Text.StringBuilder();
    for (int k = 0; k < kolumny; k++)
        for (int i = k; i < tekst.Length; i += kolumny)
            sb.Append(tekst[i]);
    return sb.ToString();
}
// Kolumnowy("PROGRAMISTA", 3) → "PGMTRRIAOAS"
```

## Podstawienie a przestawienie

| | Podstawieniowy (Cezar, Vigenère) | Przestawieniowy (płotkowy, kolumnowy) |
|---|---|---|
| Co się zmienia | **litery** | **kolejność** liter |
| Częstość liter w szyfrogramie | inna niż w języku | taka sama jak w języku |
| Przykład | `KOT` → `NRW` | `KOT` → `TOK` |

**Szyfr Vigenère'a** — wieloalfabetowy: przesunięcie zmienia się według kolejnych liter słowa-klucza, co utrudnia analizę częstości.

Współczesne szyfrowanie (AES, RSA) ma zupełnie inną budowę; szyfry klasyczne służą dziś tylko do nauki. **Hasła** nie szyfruje się, lecz **haszuje** (bcrypt, Argon2) — funkcja skrótu jest jednokierunkowa.

## Na egzaminie

- Cezar: `(x + k) mod 26`, odszyfrowanie przesunięciem `−k`; poza literami znaki bez zmian.
- Przestawieniowy zmienia **kolejność**, nie litery.
- Palindrom: porównanie znaku `i` ze znakiem `n − 1 − i`.
- Wielkość liter i spacje — zawsze sprawdź w treści zadania, jak je traktować.

## Sprawdź się

1. Zaszyfruj słowo `ZEBRA` szyfrem Cezara z kluczem 2.
2. Dlaczego w szyfrze Cezara stosuje się operację modulo 26?
3. Ile jest sensownych kluczy szyfru Cezara dla alfabetu łacińskiego i jak to wykorzystać do złamania szyfru?
4. Czym różni się szyfr przestawieniowy od podstawieniowego?
5. Napisz warunek pętli sprawdzającej palindrom — do którego indeksu wystarczy porównywać?

**Odpowiedzi:** 1. `BGDTC`. 2. Żeby po literze Z wrócić na początek alfabetu (zawinięcie). 3. 25 (przesunięcia 1–25); wystarczy sprawdzić wszystkie i wybrać sensowny tekst (brute force). 4. Przestawieniowy zmienia kolejność liter, podstawieniowy zastępuje litery innymi. 5. Do połowy długości: `i < t.Length / 2`.$t0$),
  ($t0$inf04-analiza-wymagan$t0$, $t0$**W skrócie:** **analiza wymagań** odpowiada na pytanie, *co* system ma robić i *pod jakimi warunkami*, zanim ktokolwiek zacznie pisać kod. Wymagania dzieli się na **funkcjonalne** (co system robi: „użytkownik może dodać produkt do koszyka”) i **niefunkcjonalne** (jak dobrze: wydajność, bezpieczeństwo, dostępność, użyteczność). Na ich podstawie projektuje się **interfejs użytkownika** — od szkicu (wireframe) przez makietę (mockup) do prototypu — zgodnie z zasadami użyteczności (UX) i dostępności.

## Rodzaje wymagań

| Rodzaj | Opisuje | Przykłady |
|---|---|---|
| **Funkcjonalne** | **co** system ma robić | rejestracja i logowanie; wyszukiwanie produktów po nazwie; wygenerowanie faktury PDF; wysłanie e-maila z potwierdzeniem |
| **Niefunkcjonalne** | **jak** ma działać, jakie ma cechy | strona ładuje się w mniej niż 2 s; obsługa 1000 użytkowników jednocześnie; hasła przechowywane jako skróty; zgodność z WCAG; działa w Chrome, Firefox i Edge |
| **Ograniczenia** | narzucone warunki | technologia (.NET 8), budżet, termin, przepisy (RODO) |

Kategorie wymagań niefunkcjonalnych: **wydajność**, **skalowalność**, **bezpieczeństwo**, **niezawodność / dostępność** (np. 99,9% czasu działania), **użyteczność**, **przenośność** (systemy, urządzenia), **łatwość utrzymania**, **zgodność z prawem**.

## Jak zbierać wymagania

| Technika | Opis |
|---|---|
| **Wywiad** z klientem | rozmowa, pytania otwarte i doprecyzowujące |
| **Ankieta** | gdy przyszłych użytkowników jest wielu |
| **Warsztaty** | wspólna sesja klienta, użytkowników i zespołu |
| **Obserwacja** | jak pracownicy wykonują zadania dziś |
| **Analiza dokumentów** | formularze, regulaminy, istniejące systemy |
| **Prototyp** | klient ocenia makietę i doprecyzowuje oczekiwania |

## Jak zapisywać wymagania

**Historyjka użytkownika (user story)** — format zwinny:

> Jako **klient sklepu** chcę **filtrować produkty po cenie**, aby **szybko znaleźć coś w moim budżecie**.

Do każdej historyjki dopisuje się **kryteria akceptacji** — warunki, które muszą być spełnione:
- filtr ma pola „od” i „do”,
- puste pole oznacza brak ograniczenia,
- wynik odświeża się bez przeładowania strony.

**Przypadek użycia (use case)** — opis interakcji aktora z systemem: aktor, warunki wstępne, scenariusz główny (kroki), scenariusze alternatywne (błędy), warunki końcowe. Ilustruje się go **diagramem przypadków użycia UML** (aktorzy jako ludziki, przypadki jako elipsy).

Dobre wymaganie jest: **jednoznaczne**, **mierzalne / testowalne** („szybko” — źle; „w czasie poniżej 2 s” — dobrze), **kompletne**, **spójne** z innymi, **wykonalne**, **opatrzone priorytetem**.

### Priorytety — metoda MoSCoW

| Kategoria | Znaczenie |
|---|---|
| **M**ust have | musi być, bez tego system nie ma sensu |
| **S**hould have | ważne, ale można chwilę bez tego |
| **C**ould have | miłe dodatki, jeśli starczy czasu |
| **W**on't have (this time) | świadomie odłożone |

## Dokument specyfikacji wymagań (SRS) — typowa zawartość

1. Cel i zakres systemu.
2. Słownik pojęć.
3. Opis użytkowników i ich ról.
4. Wymagania funkcjonalne (ponumerowane, np. WF-01).
5. Wymagania niefunkcjonalne (WN-01…).
6. Ograniczenia i założenia.
7. Makiety interfejsu.

## Projektowanie interfejsu użytkownika

| Etap | Co powstaje | Narzędzia |
|---|---|---|
| **Szkic / wireframe** | układ elementów w szarych prostokątach, bez kolorów | kartka, Balsamiq, Figma |
| **Makieta (mockup)** | wygląd: kolory, czcionki, ikony | Figma, Adobe XD, Penpot |
| **Prototyp** | klikalna makieta z przejściami między ekranami | Figma, Axure |

### Zasady dobrego interfejsu (heurystyki Nielsena — wybór)

1. **Widoczność stanu systemu** — użytkownik wie, co się dzieje (wskaźnik ładowania, komunikat „Zapisano”).
2. **Zgodność ze światem rzeczywistym** — język użytkownika, nie programisty.
3. **Kontrola i swoboda** — przycisk „Cofnij”, „Anuluj”.
4. **Spójność i standardy** — te same elementy wyglądają i działają tak samo na każdym ekranie.
5. **Zapobieganie błędom** — walidacja, potwierdzenie przed usunięciem, wyłączanie niedostępnych przycisków.
6. **Rozpoznawanie zamiast przypominania** — opcje widoczne, a nie do zapamiętania.
7. **Estetyka i minimalizm** — tylko potrzebne informacje.
8. **Pomoc w naprawie błędów** — komunikat mówi, co poszło nie tak i jak to naprawić („Hasło musi mieć min. 8 znaków”, a nie „Błąd 0x80”).

### Dostępność (WCAG)

- wystarczający **kontrast** tekstu (min. 4,5 : 1),
- obsługa **klawiaturą** (Tab, Enter, widoczny fokus),
- **etykiety** pól formularza i teksty alternatywne obrazów,
- informacja nie tylko kolorem (np. błąd: czerwona ramka **i** komunikat),
- skalowalny tekst, czytelna czcionka.

### Responsywność i platformy

Interfejs projektuje się pod urządzenia docelowe: na telefonie większe elementy dotykowe (min. ok. 44–48 px), menu „hamburger”, jedna kolumna; na komputerze więcej informacji naraz. Podejście **mobile first** zaczyna od najmniejszego ekranu.

## Na egzaminie

- Funkcjonalne = **co** robi system; niefunkcjonalne = **jak** (wydajność, bezpieczeństwo, użyteczność).
- Wymaganie ma być mierzalne i testowalne.
- Historyjka: „Jako … chcę …, aby …” + kryteria akceptacji.
- Wireframe → mockup → prototyp.

## Sprawdź się

1. Czy „Aplikacja ma działać szybko” to dobrze sformułowane wymaganie? Jak je poprawić?
2. Zaklasyfikuj: a) „System wysyła SMS z kodem odbioru”, b) „Dane osobowe są szyfrowane”, c) „Użytkownik może zmienić hasło”.
3. Zapisz historyjkę użytkownika dla funkcji „przypomnienie hasła”.
4. Czym różni się wireframe od mockupu?
5. Podaj dwie zasady dostępności interfejsu.

**Odpowiedzi:** 1. Nie — nie da się go zmierzyć. Lepiej: „Lista produktów wyświetla się w czasie poniżej 2 sekund przy 500 użytkownikach jednocześnie”. 2. a) funkcjonalne, b) niefunkcjonalne (bezpieczeństwo), c) funkcjonalne. 3. Np. „Jako zarejestrowany użytkownik chcę otrzymać link do zmiany hasła na e-mail, aby odzyskać dostęp do konta, gdy zapomnę hasła”. 4. Wireframe pokazuje sam układ elementów (szare bloki), mockup — docelowy wygląd z kolorami, czcionkami i grafiką. 5. Np. odpowiedni kontrast tekstu, pełna obsługa klawiaturą, etykiety przy polach formularza.$t0$),
  ($t0$inf04-cykl-zycia$t0$, $t0$**W skrócie:** **cykl życia oprogramowania** (SDLC) to etapy od pomysłu do wycofania programu: analiza wymagań → projektowanie → implementacja → testowanie → wdrożenie → utrzymanie. **Model cyklu życia** określa, w jakiej kolejności i ile razy te etapy się przechodzi. **Kaskadowy** robi każdy etap raz, po kolei; **spiralny** powtarza je w pętlach z analizą ryzyka; **z prototypem** zaczyna od szybkiej makiety pokazanej klientowi; **zwinne** (Agile, Scrum) dostarczają działający program w krótkich iteracjach.

## Etapy cyklu życia

| Etap | Co się dzieje | Produkt |
|---|---|---|
| 1. **Analiza wymagań** | rozmowy z klientem, określenie, co program ma robić | specyfikacja wymagań |
| 2. **Projektowanie** | architektura, baza danych, interfejs, wybór technologii | dokumentacja projektowa, diagramy UML, makiety |
| 3. **Implementacja** | pisanie kodu | kod źródłowy |
| 4. **Testowanie** | wyszukiwanie błędów, sprawdzenie zgodności z wymaganiami | raporty z testów |
| 5. **Wdrożenie** | instalacja u klienta, migracja danych, szkolenia | działający system, instrukcja |
| 6. **Utrzymanie (konserwacja)** | poprawki błędów, aktualizacje, nowe funkcje | kolejne wersje |
| 7. **Wycofanie** | zastąpienie nowym systemem, archiwizacja danych | — |

Utrzymanie to zwykle **najdłuższy i najdroższy** etap — program działa latami.

## Model kaskadowy (wodospadowy, waterfall)

Etapy wykonywane **sekwencyjnie**, każdy kończy się dokumentem, następny zaczyna się dopiero po zamknięciu poprzedniego. Powrót do wcześniejszego etapu jest kosztowny.

```text
Wymagania → Projekt → Implementacja → Testy → Wdrożenie → Utrzymanie
```

| Zalety | Wady |
|---|---|
| prosty, łatwy do planowania i rozliczenia | klient widzi produkt dopiero na końcu |
| dokładna dokumentacja | trudno wprowadzać zmiany wymagań |
| dobry przy stabilnych, dobrze znanych wymaganiach | błędy z analizy wychodzą późno i drogo kosztują |

Odmiana: **model V** — każdemu etapowi tworzenia odpowiada etap testowania (wymagania ↔ testy akceptacyjne, projekt ↔ testy integracyjne, moduły ↔ testy jednostkowe).

Kiedy: systemy o niezmiennych wymaganiach, projekty regulowane prawnie, oprogramowanie urządzeń medycznych, zamówienia publiczne.

## Model spiralny

Zaproponowany przez Barry'ego Boehma. Projekt przechodzi **kolejne pętle spirali**, a każda obejmuje cztery ćwiartki:
1. **określenie celów** i alternatyw,
2. **analiza ryzyka** (często z prototypem),
3. **realizacja i testy** danej wersji,
4. **ocena przez klienta i planowanie** kolejnej pętli.

| Zalety | Wady |
|---|---|
| nacisk na **zarządzanie ryzykiem** | złożony i kosztowny |
| wczesne wykrywanie problemów | wymaga doświadczenia w ocenie ryzyka |
| elastyczny wobec zmian | nieopłacalny w małych projektach |

Kiedy: duże, drogie, ryzykowne projekty (systemy bankowe, wojskowe, nowe technologie).

![Animacja: projekt idzie po spirali od środka i w każdej pętli przechodzi przez cele, analizę ryzyka, realizację i ocenę klienta](#wizualizacja-model-spiralny)

## Model z prototypem (prototypowanie)

Najpierw powstaje **szybki prototyp** — makieta interfejsu lub uproszczona wersja programu. Klient go ogląda i zgłasza uwagi, dzięki czemu precyzują się wymagania. Potem:
- prototyp **wyrzuca się** i buduje właściwy system (prototyp jednorazowy, *throwaway*), albo
- prototyp **rozwija się** stopniowo w gotowy produkt (prototyp ewolucyjny).

| Zalety | Wady |
|---|---|
| klient szybko widzi efekt, łatwiej ustalić wymagania | klient może uznać prototyp za prawie gotowy produkt |
| mniejsze ryzyko nieporozumień | pokusa rozwijania prowizorycznego kodu |
| dobry do projektowania interfejsu | koszt prototypu |

Kiedy: klient nie potrafi dokładnie określić wymagań, nowy typ aplikacji, ważny interfejs użytkownika.

## Modele przyrostowy i iteracyjny

- **Przyrostowy** — system dostarczany w częściach (przyrostach), każda dodaje funkcje: najpierw logowanie i lista produktów, potem koszyk, potem płatności.
- **Iteracyjny** — cały system budowany w powtarzanych cyklach, każdy poprawia i rozszerza poprzednią wersję.

## Metodyki zwinne (Agile)

**Manifest Agile** (2001) stawia:
- **ludzi i interakcje** ponad procesy i narzędzia,
- **działające oprogramowanie** ponad obszerną dokumentację,
- **współpracę z klientem** ponad negocjacje umów,
- **reagowanie na zmiany** ponad realizację planu.

Praca w krótkich iteracjach (1–4 tygodnie), po każdej działająca wersja programu, ciągły kontakt z klientem, zmiany wymagań są mile widziane.

| Metodyka | Cechy |
|---|---|
| **Scrum** | sprinty, role (Product Owner, Scrum Master, zespół), backlog, daily |
| **Kanban** | tablica z kolumnami (Do zrobienia / W toku / Gotowe), limity pracy w toku, ciągły przepływ |
| **XP (Extreme Programming)** | programowanie w parach, TDD, ciągła integracja, częste wydania |

## Porównanie

| Cecha | Kaskadowy | Spiralny | Z prototypem | Zwinny |
|---|---|---|---|---|
| Zmiany wymagań | trudne | możliwe w kolejnej pętli | na etapie prototypu | stale mile widziane |
| Kontakt z klientem | na początku i końcu | po każdej pętli | przy ocenie prototypu | ciągły |
| Działająca wersja | na końcu | po każdej pętli | prototyp szybko | po każdej iteracji |
| Dokumentacja | bardzo obszerna | obszerna | średnia | minimalna, „wystarczająca” |
| Najlepszy dla | stabilnych wymagań | dużych i ryzykownych projektów | niejasnych wymagań | zmiennych wymagań, startupów |

## Na egzaminie

- Kaskadowy: etapy po kolei, raz; trudno wprowadzać zmiany.
- Spiralny: pętle z **analizą ryzyka**.
- Prototypowy: makieta dla klienta, by doprecyzować wymagania.
- Zwinny: krótkie iteracje, działający program po każdej, ciągły kontakt z klientem.
- Najdroższy etap w całym cyklu to zwykle utrzymanie.

## Sprawdź się

1. Który model wybierzesz, gdy klient nie wie dokładnie, jak ma wyglądać aplikacja?
2. Czym wyróżnia się model spiralny na tle pozostałych?
3. Wymień etapy modelu kaskadowego w kolejności.
4. Jaka jest główna wada modelu kaskadowego?
5. Podaj dwie zasady z Manifestu Agile.

**Odpowiedzi:** 1. Model z prototypem (ewentualnie zwinny). 2. Analizą ryzyka w każdej pętli spirali. 3. Analiza wymagań, projektowanie, implementacja, testowanie, wdrożenie, utrzymanie. 4. Trudność i wysoki koszt wprowadzania zmian, a klient widzi produkt dopiero na końcu. 5. Np. działające oprogramowanie ponad obszerną dokumentację; reagowanie na zmiany ponad realizację planu.$t0$),
  ($t0$inf04-klient-serwer$t0$, $t0$**W skrócie:** w architekturze **klient–serwer** **klient** (przeglądarka, aplikacja mobilna, program okienkowy) wysyła **żądania**, a **serwer** je przetwarza i zwraca **odpowiedzi**. Serwer przechowuje dane i logikę wspólną dla wszystkich użytkowników, klient odpowiada za interfejs. Typowa aplikacja ma **trzy warstwy**: **prezentacji** (frontend), **logiki biznesowej** (backend, API) i **danych** (baza danych). Kluczowa zasada: **klientowi nie wolno ufać** — każdą walidację i każdą decyzję o uprawnieniach serwer musi powtórzyć u siebie.

## Role

| | Klient | Serwer |
|---|---|---|
| Inicjuje komunikację | **tak** — wysyła żądanie | nie — czeka na żądania (nasłuchuje na porcie) |
| Liczba | wielu | jeden lub kilka (klaster) |
| Zadania | interfejs, wstępna walidacja, wyświetlanie danych | logika biznesowa, dostęp do bazy, autoryzacja, obliczenia |
| Przykłady | przeglądarka, aplikacja React, aplikacja MAUI, klient poczty | serwer WWW (Apache, nginx, IIS, Kestrel), serwer bazy danych, serwer pocztowy |

## Architektury warstwowe

### Dwuwarstwowa (2-tier)

Klient łączy się **bezpośrednio z bazą danych** (np. aplikacja okienkowa z wpisanym łańcuchem połączenia do serwera SQL).
- prosta, szybka do zrobienia,
- **niebezpieczna** — dane logowania do bazy są w aplikacji klienta, każdy użytkownik może je wydobyć,
- trudna w aktualizacji — zmiana logiki wymaga nowej wersji programu u wszystkich.

### Trójwarstwowa (3-tier) — standard

```text
[ Warstwa prezentacji ]  →  [ Warstwa logiki (API) ]  →  [ Warstwa danych ]
 React / MAUI / WPF         ASP.NET Core / PHP / Node     MySQL / SQL Server / PostgreSQL
        HTTP + JSON                  SQL
```

- klient **nie zna** bazy danych, rozmawia tylko z API,
- logika i uprawnienia w jednym miejscu (serwer),
- łatwo dodać nowego klienta (aplikację mobilną obok webowej) — korzysta z tego samego API,
- każda warstwa może być skalowana osobno.

### Wielowarstwowa i mikroserwisy

Duże systemy dzielą backend na wiele niezależnych usług (mikroserwisów): osobno konta użytkowników, płatności, katalog produktów, powiadomienia. Każda ma swoją bazę i API. Przeciwieństwo to **monolit** — jedna aplikacja zawierająca wszystko.

## Podział odpowiedzialności

| Zadanie | Gdzie | Dlaczego |
|---|---|---|
| wygląd, układ, animacje | klient | dotyczy tylko prezentacji |
| walidacja „dla wygody” (puste pole, format e-maila) | klient **i** serwer | szybka informacja dla użytkownika, ale klienta można obejść |
| **walidacja ostateczna** | **serwer** | żądanie można wysłać z pominięciem interfejsu (Postman, curl) |
| obliczenie ceny, rabatu, sumy zamówienia | **serwer** | inaczej klient mógłby wysłać własną cenę |
| sprawdzenie uprawnień | **serwer** | ukrycie przycisku w interfejsie niczego nie chroni |
| dostęp do bazy danych | **serwer** | dane logowania do bazy nie mogą trafić do klienta |
| sekrety (klucze API, hasła) | **serwer** | wszystko, co jest w kodzie klienta, jest publiczne |

## Komunikacja

| Sposób | Opis | Zastosowanie |
|---|---|---|
| **REST** (HTTP + JSON) | zasoby pod adresami, metody GET/POST/PUT/DELETE | najczęstszy wybór dla API |
| **GraphQL** | klient sam określa w zapytaniu, jakie pola chce dostać | złożone frontendy |
| **WebSocket** | stałe, dwukierunkowe połączenie | czat, powiadomienia na żywo, gry |
| **gRPC** | szybkie binarne wywołania zdalne | komunikacja między mikroserwisami |

Przykładowe API REST dla sklepu:

| Metoda i adres | Działanie |
|---|---|
| `GET /api/produkty` | lista produktów |
| `GET /api/produkty/5` | produkt o id 5 |
| `POST /api/produkty` | dodanie produktu (dane w treści żądania) |
| `PUT /api/produkty/5` | aktualizacja produktu 5 |
| `DELETE /api/produkty/5` | usunięcie produktu 5 |

## Bezstanowość i sesje

HTTP jest bezstanowy, więc serwer rozpoznaje klienta przez:
- **sesję** — identyfikator w ciasteczku, dane po stronie serwera,
- **token** (np. JWT) — przesyłany w nagłówku `Authorization: Bearer …`.

Serwer bezstanowy łatwiej **skalować**: każde żądanie może obsłużyć inny egzemplarz serwera za **load balancerem**.

## Architektura peer-to-peer (P2P) — dla porównania

Każdy węzeł jest jednocześnie klientem i serwerem (BitTorrent, część komunikatorów, blockchain). Brak centralnego punktu awarii, ale trudniejsza kontrola nad danymi i bezpieczeństwem.

| | Klient–serwer | P2P |
|---|---|---|
| Zarządzanie | centralne | rozproszone |
| Punkt awarii | serwer | brak jednego |
| Bezpieczeństwo i kontrola | łatwiejsze | trudniejsze |
| Skalowanie | trzeba rozbudować serwer | rośnie z liczbą uczestników |

## Zalety i wady klient–serwer

| Zalety | Wady |
|---|---|
| centralne dane i kopie zapasowe | serwer to pojedynczy punkt awarii |
| łatwe aktualizacje logiki (tylko serwer) | obciążenie serwera przy wielu klientach |
| kontrola dostępu w jednym miejscu | koszt utrzymania infrastruktury |
| wielu różnych klientów korzysta z jednego API | wymaga połączenia z siecią |

## Na egzaminie

- Klient wysyła żądanie, serwer odpowiada; klient inicjuje komunikację.
- Trzy warstwy: prezentacji, logiki, danych.
- Walidacja i uprawnienia — **zawsze na serwerze**, w kliencie tylko dodatkowo.
- REST: zasoby + metody HTTP, dane w JSON.

## Sprawdź się

1. Dlaczego aplikacja mobilna nie powinna łączyć się bezpośrednio z bazą danych MySQL?
2. W formularzu zamówienia pole „cena” jest ukryte, a jego wartość wysyłana do serwera. Co jest nie tak?
3. Wymień trzy warstwy typowej aplikacji i przykładową technologię dla każdej.
4. Którą metodą i pod jaki adres wyślesz żądanie usunięcia użytkownika o id 12 w API REST?
5. Czym różni się architektura P2P od klient–serwer?

**Odpowiedzi:** 1. Musiałaby zawierać dane logowania do bazy (każdy mógłby je wydobyć), a logika i uprawnienia byłyby po stronie klienta — można je obejść. 2. Klient może zmienić cenę; serwer musi sam pobrać cenę z bazy i wyliczyć kwotę. 3. Prezentacji (React/MAUI), logiki (ASP.NET Core Web API), danych (MySQL/SQL Server). 4. `DELETE /api/uzytkownicy/12`. 5. W P2P każdy węzeł jest jednocześnie klientem i serwerem, nie ma centralnego serwera.$t0$),
  ($t0$inf04-listy-drzewa$t0$, $t0$**W skrócie:** **lista wiązana** to ciąg węzłów, z których każdy przechowuje wartość i **wskaźnik (odwołanie) do następnego** węzła — w przeciwieństwie do tablicy elementy nie leżą obok siebie w pamięci. **Drzewo binarne** to struktura, w której każdy węzeł ma co najwyżej **dwoje dzieci** (lewe i prawe). Szczególnie ważne jest **drzewo BST** (binarne drzewo poszukiwań): w lewym poddrzewie są wartości mniejsze, w prawym większe, dzięki czemu wyszukiwanie trwa średnio **O(log n)**.

## Lista wiązana

```text
głowa
  │
  ▼
[ 3 | •]──►[ 7 | •]──►[ 1 | null]
```

| Rodzaj | Opis |
|---|---|
| **jednokierunkowa** | węzeł zna tylko następnika |
| **dwukierunkowa** | węzeł zna następnika i poprzednika (C#: `LinkedList<T>`, C++: `std::list`) |
| **cykliczna** | ostatni węzeł wskazuje na pierwszy |

### Lista a tablica

| Operacja | Tablica / `List<T>` | Lista wiązana |
|---|---|---|
| dostęp do i-tego elementu | **O(1)** | O(n) — trzeba przejść od głowy |
| wstawienie na początek | O(n) — przesuwanie | **O(1)** |
| wstawienie w środek (znając węzeł) | O(n) | **O(1)** |
| wyszukanie wartości | O(n) | O(n) |
| pamięć | zwarta, mały narzut | dodatkowe odwołania w każdym węźle |

W praktyce `List<T>` (tablica dynamiczna) jest najczęściej szybsza dzięki pamięci podręcznej procesora; listę wiązaną wybiera się, gdy często wstawia się i usuwa elementy w środku.

### Implementacja (C#)

```csharp
class Wezel
{
    public int Wartosc;
    public Wezel? Nastepny;
    public Wezel(int w) => Wartosc = w;
}

class ListaJednokierunkowa
{
    private Wezel? glowa;

    public void DodajNaPoczatek(int w)
    {
        var nowy = new Wezel(w) { Nastepny = glowa };
        glowa = nowy;
    }

    public void DodajNaKoniec(int w)
    {
        var nowy = new Wezel(w);
        if (glowa == null) { glowa = nowy; return; }
        var akt = glowa;
        while (akt.Nastepny != null) akt = akt.Nastepny;
        akt.Nastepny = nowy;
    }

    public bool Usun(int w)
    {
        if (glowa == null) return false;
        if (glowa.Wartosc == w) { glowa = glowa.Nastepny; return true; }
        var akt = glowa;
        while (akt.Nastepny != null && akt.Nastepny.Wartosc != w) akt = akt.Nastepny;
        if (akt.Nastepny == null) return false;
        akt.Nastepny = akt.Nastepny.Nastepny;   // „przepinamy” wskaźnik
        return true;
    }

    public void Wypisz()
    {
        for (var akt = glowa; akt != null; akt = akt.Nastepny)
            Console.Write(akt.Wartosc + " ");
    }
}
```

## Drzewa — pojęcia

| Pojęcie | Znaczenie |
|---|---|
| **korzeń** | węzeł na górze, bez rodzica |
| **rodzic / dziecko** | węzeł i węzły bezpośrednio pod nim |
| **liść** | węzeł bez dzieci |
| **poddrzewo** | węzeł wraz ze wszystkimi potomkami |
| **głębokość węzła** | liczba krawędzi od korzenia |
| **wysokość drzewa** | najdłuższa droga od korzenia do liścia |
| **drzewo pełne** | każdy węzeł ma 0 albo 2 dzieci |
| **drzewo zrównoważone** | wysokości poddrzew różnią się co najwyżej o 1 (AVL, czerwono-czarne) |

Drzewa są wszędzie: system plików (katalogi), drzewo DOM w HTML, drzewo wyrażenia arytmetycznego, struktura menu, indeksy w bazach danych (B-drzewa), kopiec w kolejce priorytetowej.

## Drzewo BST

Reguła: dla każdego węzła — **lewe poddrzewo ma wartości mniejsze, prawe większe**.

Wstawienie kolejno 8, 3, 10, 1, 6, 14, 4, 7:

```text
          8
        /   \
       3     10
      / \      \
     1   6      14
        / \
       4   7
```

| Operacja | Średnio | Pesymistycznie |
|---|---|---|
| wyszukiwanie | O(log n) | O(n) |
| wstawianie | O(log n) | O(n) |
| usuwanie | O(log n) | O(n) |

Przypadek pesymistyczny: wstawianie **posortowanych** danych (1, 2, 3, 4…) daje drzewo zdegenerowane do listy. Dlatego biblioteki używają drzew samorównoważących się (`SortedDictionary` w C#, `std::map` w C++, `TreeMap` w Javie).

```csharp
class WezelBST
{
    public int Wartosc;
    public WezelBST? Lewy, Prawy;
    public WezelBST(int w) => Wartosc = w;
}

static WezelBST Wstaw(WezelBST? korzen, int w)
{
    if (korzen == null) return new WezelBST(w);
    if (w < korzen.Wartosc) korzen.Lewy = Wstaw(korzen.Lewy, w);
    else korzen.Prawy = Wstaw(korzen.Prawy, w);
    return korzen;
}

static bool Szukaj(WezelBST? korzen, int w)
{
    while (korzen != null)
    {
        if (w == korzen.Wartosc) return true;
        korzen = w < korzen.Wartosc ? korzen.Lewy : korzen.Prawy;
    }
    return false;
}
```

Najmniejszy element BST: idź cały czas w lewo. Największy: w prawo.

## Przechodzenie drzewa binarnego

| Kolejność | Schemat | Wynik dla drzewa powyżej |
|---|---|---|
| **pre-order** (wzdłużna) | węzeł → lewe → prawe | 8 3 1 6 4 7 10 14 |
| **in-order** (poprzeczna) | lewe → węzeł → prawe | 1 3 4 6 7 8 10 14 — **posortowane!** |
| **post-order** (wsteczna) | lewe → prawe → węzeł | 1 4 7 6 3 14 10 8 |
| **poziomami** (BFS) | kolejką, poziom po poziomie | 8 3 10 1 6 14 4 7 |

```csharp
static void InOrder(WezelBST? w)
{
    if (w == null) return;
    InOrder(w.Lewy);
    Console.Write(w.Wartosc + " ");
    InOrder(w.Prawy);
}
```

Przejście in-order drzewa BST zawsze daje wartości **rosnąco** — to częste pytanie egzaminacyjne. Post-order wykorzystuje się m.in. do usuwania drzewa (najpierw dzieci, potem rodzic) i obliczania wyrażeń.

![Animacja: wstawianie liczb 8, 3, 10, 1, 6, 14, 4, 7 do drzewa BST oraz kolejność węzłów w przejściach in-order, pre-order, post-order i BFS](#wizualizacja-drzewo-bst)

## Kopiec (dla porządku)

**Kopiec** to drzewo binarne zupełne, w którym rodzic jest zawsze ≥ (kopiec max) albo ≤ (kopiec min) od dzieci. Przechowuje się go w tablicy: dzieci węzła `i` mają indeksy `2i+1` i `2i+2`. Służy do kolejek priorytetowych i sortowania przez kopcowanie (heapsort).

## Na egzaminie

- Lista wiązana: węzeł = wartość + odwołanie do następnego; dostęp O(n), wstawienie O(1).
- Drzewo binarne: max. dwoje dzieci; liść nie ma dzieci, korzeń nie ma rodzica.
- BST: lewe mniejsze, prawe większe; in-order daje posortowany ciąg.
- Posortowane dane wstawione do BST tworzą drzewo zdegenerowane (O(n)).

## Sprawdź się

1. Dlaczego dostęp do 1000. elementu listy wiązanej jest wolniejszy niż w tablicy?
2. Do pustego BST wstawiono 50, 30, 70, 20, 40, 60. Kto jest lewym dzieckiem węzła 30, a kto prawym dzieckiem 70?
3. Podaj kolejność pre-order dla drzewa z pytania 2.
4. Które przejście BST zwraca elementy posortowane rosnąco?
5. Co się stanie z wydajnością BST, jeśli wstawimy do niego liczby 1, 2, 3, …, 1000 w tej kolejności?

**Odpowiedzi:** 1. Trzeba przejść po kolei od głowy przez 999 węzłów (O(n)); w tablicy adres wylicza się od razu (O(1)). 2. Lewe dziecko 30 to 20; 70 ma tylko lewe dziecko 60, prawego brak. 3. 50 30 20 40 70 60. 4. In-order (lewe → węzeł → prawe). 5. Drzewo zdegeneruje się do listy — wyszukiwanie spadnie z O(log n) do O(n).$t0$),
  ($t0$inf04-narzedzia$t0$, $t0$**W skrócie:** narzędzia do zarządzania projektem pomagają zaplanować pracę, podzielić ją na zadania, przypisać osoby i śledzić postęp. **Jira** to rozbudowane narzędzie dla zespołów programistycznych (backlog, sprinty, zgłoszenia błędów, raporty), **Trello** — prosta tablica **Kanban** z kartami przesuwanymi między listami, a **diagram Gantta** pokazuje zadania jako paski na osi czasu wraz z zależnościami i **ścieżką krytyczną**. Do tego dochodzi repozytorium kodu (Git) i komunikator zespołu.

## Po co zarządzanie projektem

Każdy projekt ma trzy powiązane ograniczenia — **trójkąt projektu**: **zakres** (co robimy), **czas** (termin), **koszt** (budżet). Zmiana jednego wpływa na pozostałe; w środku jest **jakość**. Narzędzia pomagają te ograniczenia widzieć i kontrolować.

Podstawowe pojęcia:
- **zadanie** — konkretna praca do wykonania, z osobą odpowiedzialną i terminem,
- **kamień milowy** (milestone) — ważny punkt kontrolny o zerowym czasie trwania (np. „wersja beta gotowa”),
- **zależność** — zadanie B nie może się zacząć, zanim nie skończy się A,
- **WBS** (Work Breakdown Structure) — hierarchiczny podział projektu na coraz mniejsze części.

## Trello

Tablica (board) → listy (kolumny) → karty (zadania).

```text
| Do zrobienia      | W toku          | Do sprawdzenia | Gotowe        |
|-------------------|-----------------|----------------|---------------|
| [Formularz login] | [Baza danych]   | [Makieta UI]   | [Repozytorium]|
| [Testy API]       |                 |                |               |
```

Karta może mieć: opis, **osoby przypisane**, **etykiety** (kolory: błąd, funkcja, pilne), **termin**, **listę kontrolną** (checklistę), załączniki, komentarze. Kartę przeciąga się między listami, gdy zmienia się jej stan.

Zalety: bardzo prosty start, wizualny przegląd pracy, darmowy plan. Wady: słabe raportowanie, brak wbudowanego planowania sprintów i zależności (rozszerzenia „Power-Ups” to częściowo uzupełniają).

**Kanban** — metoda stojąca za tą tablicą:
- wizualizacja przepływu pracy,
- **limity WIP** (work in progress) — np. maks. 3 karty w kolumnie „W toku”, żeby kończyć zadania zamiast zaczynać nowe,
- ciągły przepływ bez sztywnych iteracji.

## Jira

Narzędzie firmy Atlassian, standard w firmach programistycznych.

| Element | Opis |
|---|---|
| **Projekt** | zbiór zgłoszeń jednego produktu |
| **Zgłoszenie (issue)** | jednostka pracy, ma klucz, np. `SKLEP-42` |
| Typy zgłoszeń | **Epic** (duży obszar), **Story** (historyjka użytkownika), **Task** (zadanie), **Bug** (błąd), **Sub-task** (podzadanie) |
| **Backlog** | uporządkowana lista zgłoszeń do zrobienia |
| **Sprint** | iteracja (np. 2 tygodnie) z wybranymi zgłoszeniami |
| **Tablica** | Scrum lub Kanban, kolumny odpowiadają statusom |
| **Workflow** | ścieżka statusów: To Do → In Progress → In Review → Done |
| **Story points** | szacunek pracochłonności (np. ciąg Fibonacciego 1, 2, 3, 5, 8, 13) |
| **Raporty** | burndown chart (ile pracy zostało w sprincie), velocity (tempo zespołu) |

Zgłoszenie błędu w Jirze zawiera: tytuł, kroki reprodukcji, oczekiwany i faktyczny wynik, środowisko, priorytet, zrzut ekranu, osobę przypisaną. Jira integruje się z repozytorium — commit z kluczem `SKLEP-42` w opisie podpina się pod zgłoszenie.

Inne podobne narzędzia: **Azure DevOps Boards**, **GitHub Projects / Issues**, **YouTrack**, **Asana**, **ClickUp**, **Redmine**.

## Diagram Gantta

Wykres, na którym:
- w **wierszach** są zadania,
- **oś pozioma** to czas (dni, tygodnie),
- każde zadanie to **pasek** od daty rozpoczęcia do zakończenia,
- **strzałki** pokazują zależności,
- **romby** oznaczają kamienie milowe,
- wypełnienie paska pokazuje postęp w procentach.

```text
Zadanie               | T1 | T2 | T3 | T4 | T5 | T6 |
Analiza wymagań       |████|    |    |    |    |    |
Projekt bazy danych   |    |████|    |    |    |    |
Projekt interfejsu    |    |████|████|    |    |    |
Backend (API)         |    |    |████|████|    |    |
Frontend              |    |    |    |████|████|    |
Testy                 |    |    |    |    |    |████|
Wdrożenie             |    |    |    |    |    |   ◆|
```

### Rodzaje zależności

| Zależność | Znaczenie | Przykład |
|---|---|---|
| **zakończenie–rozpoczęcie (FS)** | B zaczyna się po zakończeniu A — najczęstsza | testy po implementacji |
| rozpoczęcie–rozpoczęcie (SS) | B zaczyna się razem z A | dokumentacja razem z kodowaniem |
| zakończenie–zakończenie (FF) | B kończy się razem z A | |
| rozpoczęcie–zakończenie (SF) | rzadka | |

### Ścieżka krytyczna

Najdłuższy ciąg zależnych zadań od początku do końca projektu. Wyznacza **minimalny czas trwania projektu**. Zadania na ścieżce krytycznej **nie mają zapasu** — opóźnienie któregokolwiek opóźnia cały projekt. Zadania poza nią mają **zapas czasu (luz)**.

Przykład: A (3 dni) → B (5 dni) → D (2 dni) oraz A → C (2 dni) → D. Ścieżka A–B–D trwa 10 dni, A–C–D — 7 dni. Krytyczna jest **A–B–D**, a zadanie C ma 3 dni zapasu.

Narzędzia: **MS Project**, **GanttProject** (darmowy), **ProjectLibre**, widok osi czasu w Jirze, arkusz kalkulacyjny.

## Porównanie

| Narzędzie | Mocna strona | Dla kogo |
|---|---|---|
| Trello | prostota, szybki start, Kanban | małe zespoły, projekty szkolne |
| Jira | Scrum, śledzenie błędów, raporty, integracje | zespoły programistyczne |
| Diagram Gantta | harmonogram, zależności, terminy, ścieżka krytyczna | kierownik projektu, klient, projekty z ustalonym terminem |

## Na egzaminie

- Trello: tablica → listy → karty; metoda Kanban, limity WIP.
- Jira: zgłoszenia (Epic, Story, Task, Bug), backlog, sprinty, workflow statusów.
- Gantt: paski zadań na osi czasu, zależności, kamienie milowe.
- Ścieżka krytyczna: najdłuższy ciąg zależnych zadań; jej opóźnienie opóźnia projekt.

## Sprawdź się

1. Co oznacza romb na diagramie Gantta?
2. Projekt: A (2 dni) → B (4 dni) → D (1 dzień) oraz A → C (5 dni) → D. Która ścieżka jest krytyczna i ile trwa projekt?
3. Jakie typy zgłoszeń występują w Jirze?
4. Po co w metodzie Kanban stosuje się limity WIP?
5. Jakie informacje powinno zawierać zgłoszenie błędu?

**Odpowiedzi:** 1. Kamień milowy. 2. A–C–D, 8 dni (A–B–D trwa 7 dni, więc B ma 1 dzień zapasu). 3. Epic, Story, Task, Bug, Sub-task. 4. Żeby zespół kończył rozpoczęte zadania zamiast zaczynać nowe i żeby widać było wąskie gardła. 5. Tytuł, kroki odtworzenia, oczekiwany i faktyczny wynik, środowisko (system, przeglądarka, wersja), priorytet, zrzut ekranu.$t0$),
  ($t0$inf04-paradygmaty$t0$, $t0$**W skrócie:** **paradygmat programowania** to sposób myślenia o programie i budowania go. W **programowaniu strukturalnym (proceduralnym)** program to ciąg instrukcji podzielony na **funkcje**, które operują na danych przekazywanych jako parametry; sterowanie opiera się na trzech konstrukcjach: sekwencji, wyborze i iteracji (bez `goto`). W **programowaniu obiektowym** program składa się z **obiektów**, które łączą **dane (pola) i zachowanie (metody)** i komunikują się ze sobą. Inne ważne paradygmaty to **funkcyjny**, **deklaratywny** i **zdarzeniowy**.

## Programowanie strukturalne

Zasady:
- program budowany z **trzech struktur sterujących**: **sekwencja** (instrukcje po kolei), **selekcja** (`if`, `switch`), **iteracja** (`for`, `while`),
- podział na **procedury i funkcje** (dekompozycja zstępująca — duży problem dzielony na mniejsze),
- unikanie instrukcji skoku `goto` (twierdzenie Böhma–Jacopiniego: każdy algorytm da się zapisać trzema strukturami),
- dane i funkcje są **oddzielone**.

```c
// C — strukturalnie: dane w strukturze, funkcje osobno
struct Konto { char wlasciciel[50]; double saldo; };

void wplac(struct Konto *k, double kwota) { k->saldo += kwota; }
int wyplac(struct Konto *k, double kwota) {
    if (kwota > k->saldo) return 0;
    k->saldo -= kwota;
    return 1;
}
```

Języki: C, Pascal, wczesny BASIC; w każdym nowoczesnym języku też można pisać strukturalnie.

## Programowanie obiektowe (OOP)

Zasady:
- **klasa** — szablon (typ) opisujący dane i zachowanie,
- **obiekt** — konkretny egzemplarz klasy, ma własny stan,
- **cztery filary**: **abstrakcja**, **hermetyzacja**, **dziedziczenie**, **polimorfizm**,
- obiekty współpracują, wywołując swoje metody („wysyłając komunikaty”).

```csharp
class Konto
{
    public string Wlasciciel { get; }
    public decimal Saldo { get; private set; }      // nikt z zewnątrz nie ustawi salda wprost

    public Konto(string wlasciciel) => Wlasciciel = wlasciciel;

    public void Wplac(decimal kwota)
    {
        if (kwota <= 0) throw new ArgumentException("Kwota musi być dodatnia");
        Saldo += kwota;
    }

    public bool Wyplac(decimal kwota)
    {
        if (kwota > Saldo) return false;
        Saldo -= kwota;
        return true;
    }
}
```

Różnica w praktyce: w wersji strukturalnej każdy może napisać `k.saldo = -1000;`, w obiektowej klasa **pilnuje swoich danych** (hermetyzacja) — saldo zmienia się tylko przez metody z walidacją.

Języki: C#, Java, C++ (wieloparadygmatowy), Python, Kotlin, Swift; JavaScript — obiektowy oparty na prototypach (z klasami jako „cukrem składniowym”).

## Porównanie

| Cecha | Strukturalne | Obiektowe |
|---|---|---|
| Jednostka programu | funkcja / procedura | klasa i obiekt |
| Dane a operacje | oddzielone | połączone w obiekcie |
| Ochrona danych | słaba (dane często globalne lub przekazywane wszędzie) | hermetyzacja, modyfikatory dostępu |
| Ponowne użycie | funkcje, biblioteki | dziedziczenie, kompozycja, polimorfizm |
| Modelowanie | kroki algorytmu | obiekty świata rzeczywistego (Klient, Zamówienie) |
| Dobre do | małych programów, algorytmów, systemów wbudowanych | dużych systemów, aplikacji okienkowych i webowych, pracy zespołowej |
| Wady | trudne w utrzymaniu przy dużym kodzie | większy narzut projektowy, łatwo „przeprojektować” |

## Inne paradygmaty

| Paradygmat | Idea | Przykłady |
|---|---|---|
| **Funkcyjny** | program to złożenie **funkcji czystych** (bez efektów ubocznych), dane **niezmienne**, funkcje jako wartości | Haskell, F#, elementy w C# (LINQ, lambdy), JavaScript (`map`, `filter`, `reduce`) |
| **Deklaratywny** | opisujesz **co** chcesz uzyskać, nie **jak** | SQL, HTML, CSS, XAML |
| **Imperatywny** | opisujesz **jak** — kolejne kroki zmieniające stan | strukturalny i obiektowy to odmiany imperatywnego |
| **Zdarzeniowy** | kod reaguje na **zdarzenia** (kliknięcie, nadejście danych) | aplikacje okienkowe (WinForms, WPF, MAUI), JavaScript w przeglądarce |
| **Logiczny** | fakty i reguły, a system sam wyprowadza wnioski | Prolog |

Przykład tego samego zadania imperatywnie i funkcyjnie:

```csharp
// imperatywnie: suma kwadratów liczb parzystych
int suma = 0;
foreach (int x in liczby)
    if (x % 2 == 0) suma += x * x;

// funkcyjnie (LINQ)
int suma2 = liczby.Where(x => x % 2 == 0).Select(x => x * x).Sum();
```

```sql
-- deklaratywnie: co chcę dostać, a nie jak to znaleźć
SELECT nazwisko FROM uczniowie WHERE klasa = '3a' ORDER BY nazwisko;
```

## Języki wieloparadygmatowe

Większość współczesnych języków łączy paradygmaty: **C#** jest obiektowy, ma elementy funkcyjne (LINQ, lambdy, rekordy) i zdarzeniowe (`event`); **C++** pozwala pisać strukturalnie i obiektowo; **JavaScript** — obiektowo, funkcyjnie i zdarzeniowo. Na egzaminie INF.04 część konsolowa często jest **strukturalna** (algorytm w funkcji), a część z aplikacją — **obiektowa i zdarzeniowa**.

## Na egzaminie

- Strukturalne: funkcje + trzy struktury sterujące (sekwencja, wybór, iteracja); dane oddzielone od funkcji.
- Obiektowe: klasy i obiekty, dane + metody razem; filary: abstrakcja, hermetyzacja, dziedziczenie, polimorfizm.
- Deklaratywne: SQL, HTML — opis wyniku, nie kroków.
- Zdarzeniowe: aplikacje okienkowe i mobilne.

## Sprawdź się

1. Jakie trzy struktury sterujące wystarczą do zapisania każdego algorytmu w programowaniu strukturalnym?
2. Czym w programowaniu obiektowym różni się klasa od obiektu?
3. Do którego paradygmatu należy SQL?
4. Wskaż zaletę obiektowej wersji klasy `Konto` względem strukturalnej `struct Konto`.
5. Jaki paradygmat dominuje w aplikacji okienkowej, w której kod uruchamia się po kliknięciu przycisku?

**Odpowiedzi:** 1. Sekwencja, selekcja (wybór), iteracja (pętla). 2. Klasa to szablon/typ, obiekt to konkretny egzemplarz klasy z własnym stanem. 3. Do deklaratywnego. 4. Hermetyzacja — saldo można zmienić tylko metodami z walidacją, nie da się ustawić np. ujemnej wartości z zewnątrz. 5. Programowanie zdarzeniowe (w połączeniu z obiektowym).$t0$),
  ($t0$inf04-prawo$t0$, $t0$**W skrócie:** program komputerowy jest w Polsce chroniony jak **utwór** przez **ustawę o prawie autorskim i prawach pokrewnych**. Autor ma **prawa osobiste** (niezbywalne — np. do autorstwa) i **majątkowe** (do korzystania i zarabiania — można je przenieść lub udzielić licencji). Program napisany **w ramach obowiązków pracowniczych** należy majątkowo do **pracodawcy**. Korzystanie z cudzego oprogramowania i bibliotek wymaga **licencji** — od komercyjnych (EULA) po otwarte (MIT, Apache, GPL), które różnią się obowiązkami użytkownika.

## Co chroni prawo autorskie

- **Chroniony** jest **kod źródłowy i wynikowy**, dokumentacja projektowa, a także grafika, teksty i dźwięki w programie.
- **Nie** są chronione: **idee, algorytmy, zasady działania**, metody matematyczne, formaty danych, sama funkcjonalność. Można napisać od zera program robiący to samo, ale nie wolno skopiować cudzego kodu.
- Ochrona powstaje **automatycznie** z chwilą stworzenia utworu — bez rejestracji i bez znaku ©.
- Prawa majątkowe trwają **70 lat po śmierci autora** (dla utworów pracowniczych liczy się od rozpowszechnienia).

## Prawa autora

| Prawa osobiste | Prawa majątkowe |
|---|---|
| bezterminowe, **nie można ich zbyć** | ograniczone w czasie, **można je przenieść** lub udzielić licencji |
| prawo do autorstwa, oznaczenia nazwiskiem lub pseudonimem | prawo do korzystania z programu i rozporządzania nim |
| w przypadku programów ograniczone (nie ma np. prawa do nienaruszalności treści) | trwałe i czasowe zwielokrotnianie, tłumaczenie, przystosowanie, modyfikacja, rozpowszechnianie, najem |

## Program pracowniczy i na zlecenie

- **Umowa o pracę**: prawa majątkowe do programu stworzonego w ramach obowiązków służbowych przysługują **pracodawcy** (art. 74 ustawy), chyba że umowa stanowi inaczej.
- **Umowa o dzieło / zlecenie, B2B**: prawa zostają przy autorze, **dopóki umowa ich wyraźnie nie przeniesie** — umowa przeniesienia praw musi być **na piśmie** i wymieniać **pola eksploatacji**.
- Projekt szkolny lub własny po godzinach — prawa należą do autora.

## Dozwolony użytek przy programach

Użytkownik, który legalnie nabył program, może bez zgody autora m.in.:
- sporządzić **kopię zapasową**, jeśli jest niezbędna,
- **obserwować i badać** działanie programu, by poznać jego idee,
- **dekompilować** w zakresie niezbędnym do uzyskania **współdziałania** z innym programem (interoperacyjność).

Nie obejmuje to kopiowania dla znajomych ani „odblokowywania” licencji.

## Licencje oprogramowania

**Licencja** to umowa, w której właściciel praw określa, **jak wolno używać** programu. Kupując program, kupuje się licencję, a nie sam program.

### Licencje komercyjne (własnościowe)

| Rodzaj | Charakterystyka |
|---|---|
| **EULA** | umowa licencyjna użytkownika końcowego akceptowana przy instalacji |
| **BOX** | pudełkowa, sprzedawana detalicznie, zwykle można ją przenieść |
| **OEM** | dołączona do nowego komputera, **przypisana do tego sprzętu** |
| **Licencja grupowa / zbiorowa** | dla wielu stanowisk (firmy, szkoły), np. Open License, Enterprise Agreement |
| **Subskrypcja** | opłata okresowa (Microsoft 365, Adobe CC, JetBrains) |
| **Licencja edukacyjna** | tańsza lub darmowa dla uczniów i szkół, zakaz użycia komercyjnego |

### Modele dystrybucji

| Model | Opis |
|---|---|
| **Freeware** | darmowy, ale kod zamknięty, zwykle bez prawa modyfikacji |
| **Shareware** | do wypróbowania (ograniczenie czasowe lub funkcji), potem płatny |
| **Trial / demo** | wersja próbna z ograniczeniami |
| **Adware** | darmowy, finansowany reklamami |
| **Donationware** | darmowy, autor prosi o dobrowolne wpłaty |
| **Public domain** | autor zrzekł się praw majątkowych (np. CC0) |

### Licencje otwarte (open source / wolne oprogramowanie)

Udostępniają kod źródłowy i pozwalają go używać, modyfikować i rozpowszechniać — różnią się warunkami.

| Licencja | Typ | Najważniejsze obowiązki |
|---|---|---|
| **MIT** | permisywna | zachować informację o autorze i treść licencji; można użyć w zamkniętym, płatnym programie |
| **Apache 2.0** | permisywna | jak MIT + informacja o zmianach, wyraźna licencja patentowa |
| **BSD** | permisywna | zachować informację o prawach autorskich |
| **GPL (v2, v3)** | **copyleft** (silny) | program pochodny rozpowszechniany dalej **musi być na GPL z kodem źródłowym** |
| **LGPL** | copyleft słaby | bibliotekę można dołączyć dynamicznie do programu zamkniętego; zmiany w samej bibliotece trzeba udostępnić |
| **AGPL** | copyleft dla usług sieciowych | obowiązek udostępnienia kodu także przy udostępnianiu programu przez sieć (SaaS) |
| **MPL 2.0** | copyleft na poziomie plików | zmienione pliki objęte licencją muszą pozostać otwarte |

**Copyleft** — „wirusowość” licencji: utwór zależny dziedziczy tę samą licencję. Przy GPL w zamkniętym komercyjnym programie trzeba bardzo uważać — dołączenie biblioteki GPL zwykle oznacza obowiązek otwarcia kodu całości.

**Creative Commons** — rodzina licencji dla treści (grafik, tekstów, muzyki), nie zalecana dla kodu: **BY** (uznanie autorstwa), **SA** (na tych samych warunkach), **NC** (użycie niekomercyjne), **ND** (bez utworów zależnych). Przykład: CC BY-SA 4.0 — Wikipedia.

## Inne formy ochrony własności intelektualnej

| Forma | Co chroni | Przykład |
|---|---|---|
| **Prawo autorskie** | konkretny kod, grafika, dokumentacja | kod aplikacji |
| **Znak towarowy** | nazwa, logo, oznaczenie produktu (rejestracja w Urzędzie Patentowym, symbol ®) | logo aplikacji |
| **Patent** | wynalazek techniczny; sam program „jako taki” w Europie co do zasady nie jest patentowalny | |
| **Tajemnica przedsiębiorstwa** | poufne informacje (algorytmy, kod niepublikowany) | umowy NDA z pracownikami |
| **Ochrona baz danych** | bazy wymagające istotnego nakładu (ustawa o ochronie baz danych) | katalog produktów |

## Praktyka programisty

- Przed dodaniem biblioteki (NuGet, npm) **sprawdź licencję** i jej zgodność z licencją projektu.
- Kod skopiowany z internetu (fora, Stack Overflow — CC BY-SA) też ma licencję; dodaj informację o źródle.
- W repozytorium umieść plik **LICENSE**; brak licencji = **wszystkie prawa zastrzeżone**, nikt nie może legalnie używać kodu.
- Grafiki, ikony i czcionki w aplikacji też wymagają licencji (np. darmowe banki zdjęć z licencją komercyjną).
- Kod wygenerowany przez narzędzia AI: sprawdzaj, czy nie powiela fragmentów kodu na niezgodnej licencji, i przestrzegaj zasad pracodawcy.
- Piractwo programów jest **przestępstwem** (odpowiedzialność karna i cywilna).

## Na egzaminie

- Program = utwór chroniony prawem autorskim; idee i algorytmy nie są chronione.
- Prawa osobiste — niezbywalne; majątkowe — zbywalne, 70 lat po śmierci autora.
- Program w ramach umowy o pracę → prawa majątkowe ma **pracodawca**.
- OEM — przypisana do komputera; freeware — darmowy z zamkniętym kodem; shareware — do wypróbowania.
- GPL wymaga udostępnienia kodu dzieł zależnych, MIT pozwala na użycie w zamkniętym kodzie.

## Sprawdź się

1. Czy algorytm sortowania szybkiego jest chroniony prawem autorskim?
2. Programista na umowie o pracę napisał w godzinach pracy moduł dla firmy. Do kogo należą prawa majątkowe?
3. Czym różni się licencja MIT od GPL z punktu widzenia firmy tworzącej zamknięty program?
4. Czy licencję OEM systemu można przenieść na nowy komputer?
5. Repozytorium na GitHubie nie ma pliku LICENSE. Czy wolno skopiować z niego kod do swojego projektu?

**Odpowiedzi:** 1. Nie — chroniony jest konkretny kod, a nie idea czy algorytm. 2. Do pracodawcy (chyba że umowa stanowi inaczej); autorstwo pozostaje przy programiście. 3. MIT pozwala użyć biblioteki w zamkniętym programie (wystarczy zachować informację o licencji), GPL zobowiązuje do udostępnienia kodu programu na GPL przy jego rozpowszechnianiu. 4. Nie — jest związana ze sprzętem, z którym ją kupiono. 5. Nie — brak licencji oznacza, że wszystkie prawa są zastrzeżone.$t0$),
  ($t0$inf04-sortowanie$t0$, $t0$**W skrócie:** sortowanie ustawia elementy w określonym porządku (rosnąco, malejąco, alfabetycznie). Na egzaminie INF.04 trzeba umieć **napisać** proste algorytmy — **bąbelkowe**, **przez wybieranie**, **przez wstawianie** — i znać zasadę działania szybkich: **quicksort** i **mergesort**. Proste algorytmy mają złożoność **O(n²)**, szybkie średnio **O(n log n)**. W prawdziwych projektach używa się metod bibliotecznych (`Array.Sort`, `List.Sort`, `std::sort`), ale zadanie egzaminacyjne często zabrania ich użycia.

## Porównanie algorytmów

| Algorytm | Najlepiej | Średnio | Najgorzej | Pamięć | Stabilny |
|---|---|---|---|---|---|
| bąbelkowe | O(n)* | O(n²) | O(n²) | O(1) | tak |
| przez wybieranie | O(n²) | O(n²) | O(n²) | O(1) | nie |
| przez wstawianie | O(n) | O(n²) | O(n²) | O(1) | tak |
| **quicksort** | O(n log n) | O(n log n) | O(n²) | O(log n) | nie |
| **przez scalanie** (mergesort) | O(n log n) | O(n log n) | O(n log n) | **O(n)** | tak |
| przez kopcowanie (heapsort) | O(n log n) | O(n log n) | O(n log n) | O(1) | nie |
| przez zliczanie (counting) | O(n + k) | O(n + k) | O(n + k) | O(k) | tak |

\* bąbelkowe z flagą „czy była zamiana” kończy po jednym przebiegu, gdy tablica jest już posortowana.

**Stabilność** — elementy o równych kluczach zachowują pierwotną kolejność. Ważne np. przy sortowaniu uczniów po ocenie, gdy wcześniej byli posortowani po nazwisku.

![Animacja: słupki z liczbami porównywane i przestawiane krok po kroku w sortowaniu bąbelkowym, przez wybieranie, przez wstawianie i w quicksorcie](#wizualizacja-sortowanie-z-quicksort)

## Sortowanie bąbelkowe

Porównuje **sąsiednie** elementy i zamienia je, jeśli są w złej kolejności. Po każdym przebiegu największy element „wypływa” na koniec jak bąbelek.

```csharp
static void Babelkowe(int[] t)
{
    for (int i = 0; i < t.Length - 1; i++)
    {
        bool zamiana = false;
        for (int j = 0; j < t.Length - 1 - i; j++)   // koniec już posortowany
        {
            if (t[j] > t[j + 1])
            {
                (t[j], t[j + 1]) = (t[j + 1], t[j]);  // zamiana miejscami
                zamiana = true;
            }
        }
        if (!zamiana) break;   // nic nie zamieniono — gotowe
    }
}
```

Przebieg dla [5, 1, 4, 2]:
- przebieg 1: [1, 5, 4, 2] → [1, 4, 5, 2] → [1, 4, 2, **5**]
- przebieg 2: [1, 4, 2, 5] → [1, 2, **4**, 5]
- przebieg 3: brak zamian → koniec.

## Sortowanie przez wybieranie

W każdym kroku znajduje **najmniejszy** element w nieposortowanej części i zamienia go z pierwszym elementem tej części. Wykonuje mało zamian (n−1), ale zawsze O(n²) porównań.

```csharp
static void PrzezWybieranie(int[] t)
{
    for (int i = 0; i < t.Length - 1; i++)
    {
        int min = i;
        for (int j = i + 1; j < t.Length; j++)
            if (t[j] < t[min]) min = j;
        (t[i], t[min]) = (t[min], t[i]);
    }
}
```

## Sortowanie przez wstawianie

Jak układanie kart w ręce: bierzemy kolejny element i **wstawiamy go we właściwe miejsce** posortowanej części po lewej, przesuwając większe w prawo. Bardzo szybkie dla danych **prawie posortowanych** i małych tablic (biblioteki używają go dla małych fragmentów).

```csharp
static void PrzezWstawianie(int[] t)
{
    for (int i = 1; i < t.Length; i++)
    {
        int klucz = t[i];
        int j = i - 1;
        while (j >= 0 && t[j] > klucz)
        {
            t[j + 1] = t[j];   // przesuń większy w prawo
            j--;
        }
        t[j + 1] = klucz;
    }
}
```

## Quicksort (sortowanie szybkie)

Strategia **dziel i zwyciężaj**:
1. Wybierz **element osiowy (pivot)** — np. ostatni, środkowy albo losowy.
2. **Podziel** tablicę: na lewo elementy mniejsze od pivota, na prawo większe.
3. **Rekurencyjnie** posortuj obie części.

```csharp
static void Quicksort(int[] t, int lewy, int prawy)
{
    if (lewy >= prawy) return;
    int p = Podziel(t, lewy, prawy);
    Quicksort(t, lewy, p - 1);
    Quicksort(t, p + 1, prawy);
}

// schemat Lomuto: pivot = ostatni element
static int Podziel(int[] t, int lewy, int prawy)
{
    int pivot = t[prawy];
    int i = lewy - 1;
    for (int j = lewy; j < prawy; j++)
    {
        if (t[j] <= pivot)
        {
            i++;
            (t[i], t[j]) = (t[j], t[i]);
        }
    }
    (t[i + 1], t[prawy]) = (t[prawy], t[i + 1]);
    return i + 1;           // pivot stoi już na swoim miejscu
}
// wywołanie: Quicksort(tab, 0, tab.Length - 1);
```

Przypadek pesymistyczny O(n²): pivot zawsze najmniejszy lub największy (np. pivot = ostatni element, a tablica już posortowana). Zabezpieczenie: pivot losowy albo „mediana z trzech”.

## Sortowanie przez scalanie (mergesort)

1. Dziel tablicę na pół aż do fragmentów jednoelementowych.
2. **Scalaj** posortowane połówki: porównuj pierwsze elementy obu i bierz mniejszy.

Zawsze O(n log n), stabilne, ale potrzebuje dodatkowej tablicy O(n). Dobrze sprawdza się dla list wiązanych i bardzo dużych danych.

## Sortowanie przez zliczanie

Dla liczb całkowitych z małego zakresu (np. oceny 1–6, wiek 0–120): liczymy wystąpienia każdej wartości, a potem wypisujemy je po kolei. Nie porównuje elementów, więc może być szybsze niż O(n log n).

## Sortowanie w bibliotekach

```csharp
int[] t = { 5, 2, 9 };
Array.Sort(t);                         // rosnąco, w miejscu
Array.Reverse(t);                      // odwrócenie

var lista = new List<Osoba>();
lista.Sort((a, b) => a.Wiek.CompareTo(b.Wiek));          // własny komparator
var posort = lista.OrderBy(o => o.Nazwisko).ThenBy(o => o.Imie).ToList();  // LINQ, stabilne
```

```cpp
std::sort(v.begin(), v.end());                       // rosnąco
std::sort(v.begin(), v.end(), std::greater<int>());  // malejąco
```

```javascript
[10, 9, 1].sort();                 // ["1", "10", "9"] — domyślnie jak napisy!
[10, 9, 1].sort((a, b) => a - b);  // [1, 9, 10]
```

Pułapka JavaScriptu: `sort()` bez funkcji porównującej sortuje **tekstowo**.

## Na egzaminie

- Bąbelkowe: porównanie sąsiadów, O(n²); z flagą kończy wcześniej.
- Wstawianie: dobre dla danych prawie posortowanych.
- Quicksort: pivot + podział + rekurencja; średnio O(n log n), pesymistycznie O(n²).
- Mergesort: zawsze O(n log n), stabilny, potrzebuje O(n) pamięci.
- Gdy zadanie zabrania gotowych funkcji — napisz pętle samodzielnie.

## Sprawdź się

1. Jak wygląda tablica [4, 3, 2, 1] po pierwszym przebiegu sortowania bąbelkowego (rosnąco)?
2. Który algorytm wybrać dla tablicy, która jest już niemal posortowana?
3. Kiedy quicksort działa w czasie O(n²)?
4. Co oznacza, że algorytm sortowania jest stabilny?
5. Co zwróci w JavaScripcie `[3, 20, 100].sort()`?

**Odpowiedzi:** 1. [3, 2, 1, 4]. 2. Sortowanie przez wstawianie (wtedy działa w czasie bliskim O(n)). 3. Gdy pivot jest za każdym razem skrajną wartością, np. ostatni element w już posortowanej tablicy. 4. Elementy o równych kluczach zachowują wzajemną kolejność z danych wejściowych. 5. `[100, 20, 3]` — elementy są porównywane jako napisy.$t0$),
  ($t0$inf04-stos-kolejka$t0$, $t0$**W skrócie:** **stos** (stack) działa w kolejności **LIFO** — *Last In, First Out*: ostatni włożony element wychodzi pierwszy, jak stos talerzy. **Kolejka** (queue) działa w kolejności **FIFO** — *First In, First Out*: kto pierwszy przyszedł, ten pierwszy obsłużony, jak kolejka do kasy. Obie struktury mają bardzo małą liczbę operacji, a każda działa w czasie stałym **O(1)**. Na egzaminie bywa zadanie „zaimplementuj stos na tablicy” z metodami `push`, `pop`, `peek`, `isEmpty`.

## Operacje

| Stos | Opis | Kolejka | Opis |
|---|---|---|---|
| `push(x)` | odłóż na wierzch | `enqueue(x)` | dodaj na koniec |
| `pop()` | zdejmij i zwróć wierzchni | `dequeue()` | zdejmij i zwróć pierwszy |
| `peek()` / `top()` | podejrzyj wierzchni bez zdejmowania | `peek()` / `front()` | podejrzyj pierwszy |
| `isEmpty()` | czy pusty | `isEmpty()` | czy pusta |
| `size()` | liczba elementów | `size()` | liczba elementów |

Błędy graniczne:
- **przepełnienie** (overflow) — `push` do pełnego stosu o stałym rozmiarze,
- **niedomiar** (underflow) — `pop` / `peek` z pustego stosu. Zawsze sprawdza się `isEmpty()` przed zdjęciem.

## Przykład działania

```text
push(3) push(7) push(1)      stos: [3, 7, 1]  ← wierzch
pop()  → 1                   stos: [3, 7]
peek() → 7                   stos: [3, 7]

enqueue(3) enqueue(7) enqueue(1)  kolejka: przód → [3, 7, 1]
dequeue() → 3                     kolejka: [7, 1]
```

![Animacja: liczby 3, 7 i 1 trafiają na stos i do kolejki, ze stosu pierwsza wychodzi 1, a z kolejki 3](#wizualizacja-stos-kolejka)

## Implementacja stosu na tablicy (C#)

```csharp
class Stos
{
    private readonly int[] dane;
    private int szczyt = -1;            // indeks wierzchołka, -1 = pusty

    public Stos(int pojemnosc) => dane = new int[pojemnosc];

    public bool IsEmpty() => szczyt == -1;
    public bool IsFull() => szczyt == dane.Length - 1;
    public int Size() => szczyt + 1;

    public void Push(int x)
    {
        if (IsFull()) throw new InvalidOperationException("Stos pełny");
        dane[++szczyt] = x;
    }

    public int Pop()
    {
        if (IsEmpty()) throw new InvalidOperationException("Stos pusty");
        return dane[szczyt--];
    }

    public int Peek()
    {
        if (IsEmpty()) throw new InvalidOperationException("Stos pusty");
        return dane[szczyt];
    }
}
```

## Implementacja kolejki — bufor cykliczny

Zwykła tablica jako kolejka marnowałaby miejsce (po `dequeue` początek „ucieka” w prawo). Rozwiązaniem jest **bufor cykliczny**: indeksy zawijają się operacją modulo.

```csharp
class Kolejka
{
    private readonly int[] dane;
    private int przod = 0, ile = 0;

    public Kolejka(int pojemnosc) => dane = new int[pojemnosc];
    public bool IsEmpty() => ile == 0;

    public void Enqueue(int x)
    {
        if (ile == dane.Length) throw new InvalidOperationException("Kolejka pełna");
        dane[(przod + ile) % dane.Length] = x;
        ile++;
    }

    public int Dequeue()
    {
        if (IsEmpty()) throw new InvalidOperationException("Kolejka pusta");
        int x = dane[przod];
        przod = (przod + 1) % dane.Length;
        ile--;
        return x;
    }
}
```

## Gotowe klasy w bibliotekach

| Język | Stos | Kolejka |
|---|---|---|
| C# | `Stack<T>`: `Push`, `Pop`, `Peek`, `Count` | `Queue<T>`: `Enqueue`, `Dequeue`, `Peek`, `Count` |
| C++ | `std::stack`: `push`, `pop` (nic nie zwraca!), `top`, `empty` | `std::queue`: `push`, `pop`, `front`, `back` |
| Java | `ArrayDeque`: `push`, `pop`, `peek` | `ArrayDeque`/`LinkedList` jako `Queue`: `offer`, `poll`, `peek` |
| JavaScript | tablica: `push`, `pop`, `at(-1)` | tablica: `push`, `shift` (O(n) — przy dużych danych lepiej własna kolejka) |

W C++ `pop()` tylko usuwa — wartość odczytuje się wcześniej przez `top()`.

## Odmiany

- **Kolejka dwustronna (deque)** — dodawanie i usuwanie z obu końców.
- **Kolejka priorytetowa** — wychodzi element o najwyższym priorytecie, nie najstarszy (C#: `PriorityQueue`, C++: `priority_queue`). Zwykle zbudowana na **kopcu**.

## Zastosowania

| Stos | Kolejka |
|---|---|
| **stos wywołań** funkcji (dlatego zbyt głęboka rekurencja daje `StackOverflow`) | kolejka zadań do drukarki |
| cofanie operacji (**Ctrl+Z**) | obsługa żądań na serwerze |
| przycisk „Wstecz” w przeglądarce | kolejka zdarzeń w aplikacji okienkowej |
| sprawdzanie poprawności nawiasów | przeszukiwanie grafu **wszerz (BFS)** |
| obliczanie wyrażeń w **ONP** (odwrotna notacja polska) | buforowanie danych (strumienie, klawiatura) |
| przeszukiwanie **w głąb (DFS)** | symulacje (kolejka klientów) |

### Klasyczne zadanie: poprawność nawiasów

```csharp
static bool NawiasyOk(string s)
{
    var stos = new Stack<char>();
    foreach (char c in s)
    {
        if ("([{".Contains(c)) stos.Push(c);
        else if (")]}".Contains(c))
        {
            if (stos.Count == 0) return false;
            char o = stos.Pop();
            if ((c == ')' && o != '(') || (c == ']' && o != '[') || (c == '}' && o != '{'))
                return false;
        }
    }
    return stos.Count == 0;   // zostały niezamknięte nawiasy?
}
```

### ONP

Wyrażenie `(2 + 3) * 4` w ONP to `2 3 + 4 *`. Algorytm: liczby odkładamy na stos; po napotkaniu operatora zdejmujemy dwie liczby, liczymy i odkładamy wynik. Na końcu na stosie zostaje wynik (20).

## Na egzaminie

- Stos = **LIFO**, kolejka = **FIFO**.
- Operacje stosu: `push`, `pop`, `peek`, `isEmpty` — wszystkie O(1).
- `pop` z pustego stosu to błąd (underflow) — sprawdzaj `isEmpty`.
- Stos wywołań funkcji, Ctrl+Z, nawiasy → stos; drukarka, BFS, obsługa żądań → kolejka.

## Sprawdź się

1. Na pusty stos wykonano: push(5), push(8), pop(), push(2), push(9), pop(), peek(). Co zwróci `peek()`?
2. Do kolejki dodano kolejno A, B, C, potem wykonano dwa razy `dequeue`. Jaki element jest teraz na początku?
3. Dlaczego zbyt głęboka rekurencja kończy się błędem StackOverflow?
4. Jakiej struktury użyjesz do realizacji przycisku „Cofnij”?
5. Co zwraca metoda `pop()` w `std::stack` w C++?

**Odpowiedzi:** 1. 2 (stos po kolejnych krokach: [5], [5,8], [5], [5,2], [5,2,9], [5,2]). 2. C. 3. Każde wywołanie odkłada ramkę na stos wywołań o ograniczonym rozmiarze — przy zbyt wielu wywołaniach brakuje miejsca. 4. Stosu. 5. Nic (`void`) — tylko usuwa element; odczyt przez `top()`.$t0$),
  ($t0$inf04-typy-danych$t0$, $t0$**W skrócie:** typ danych mówi, **jakie wartości** może przechowywać zmienna, **ile zajmuje pamięci** i **jakie operacje** są na niej dozwolone. Typy **proste** przechowują jedną wartość (liczba, znak, logiczna), typy **złożone** grupują wiele wartości (tablica, struktura, klasa, napis). **Kolekcje** to złożone struktury z bibliotek (lista, słownik, zbiór, kolejka), a **iterator** to obiekt, który pozwala przejść po elementach kolekcji jeden po drugim, nie znając jej budowy — dzięki niemu działa pętla `foreach`.

## Typy proste (na przykładzie C#)

| Typ | Rozmiar | Zakres / zawartość | Uwagi |
|---|---|---|---|
| `bool` | 1 B | `true` / `false` | |
| `char` | 2 B | jeden znak UTF-16 | `'A'` w apostrofach |
| `byte` | 1 B | 0–255 | bez znaku |
| `sbyte` | 1 B | −128–127 | |
| `short` | 2 B | −32 768–32 767 | |
| `int` | 4 B | ok. ±2,1 mld | domyślny typ całkowity |
| `long` | 8 B | ok. ±9,2·10¹⁸ | literał z `L`: `5L` |
| `float` | 4 B | ~7 cyfr znaczących | literał z `f`: `1.5f` |
| `double` | 8 B | ~15–16 cyfr znaczących | domyślny typ rzeczywisty |
| `decimal` | 16 B | 28–29 cyfr, **dziesiętny** | **pieniądze**; literał `m`: `9.99m` |

Odpowiedniki: C++ ma `int`, `long long`, `float`, `double`, `char` (1 bajt), `bool`; Java — `int`, `long`, `double`, `char`, `boolean`, `byte`. JavaScript ma jeden typ liczbowy `number` (double) i `bigint`.

**Dlaczego `decimal` do pieniędzy?** `double` zapisuje liczby binarnie, więc 0,1 nie da się zapisać dokładnie (`0.1 + 0.2` daje `0.30000000000000004`). `decimal` liczy w systemie dziesiętnym i nie gubi groszy.

## Typy wartościowe i referencyjne

| | Wartościowe (value types) | Referencyjne (reference types) |
|---|---|---|
| Przykłady w C# | `int`, `double`, `bool`, `char`, `struct`, `enum` | `class`, `string`, tablice, `List`, delegaty |
| Gdzie wartość | bezpośrednio w zmiennej (zwykle stos) | zmienna trzyma **odwołanie**, obiekt jest na **stercie** |
| Przypisanie `b = a` | **kopiuje wartość** | kopiuje **odwołanie** — obie zmienne wskazują ten sam obiekt |
| Wartość domyślna | 0, `false` | `null` |

```csharp
int a = 5; int b = a; b = 10;          // a nadal 5
int[] t1 = { 1, 2 }; int[] t2 = t1;
t2[0] = 99;                            // t1[0] też 99 — ta sama tablica
```

`string` jest typem referencyjnym, ale **niezmiennym** (immutable) — każda „zmiana” tworzy nowy napis. Przy sklejaniu w pętli używa się `StringBuilder`.

## Typy złożone

| Typ | Opis | Przykład |
|---|---|---|
| **Tablica** | stała liczba elementów jednego typu, dostęp po indeksie od 0 | `int[] oceny = new int[5];` |
| **Tablica wielowymiarowa** | macierz | `int[,] plansza = new int[3, 3];` |
| **Napis** | ciąg znaków | `string imie = "Ala";` |
| **Struktura** (`struct`) | grupa pól, typ wartościowy | `struct Punkt { public int X, Y; }` |
| **Klasa** | pola + metody, typ referencyjny | `class Osoba { ... }` |
| **Wyliczenie** (`enum`) | nazwany zbiór stałych | `enum Dzien { Pon, Wt, Sr }` |
| **Rekord** (`record`) | klasa do przechowywania danych, porównywana po wartościach | `record Produkt(string Nazwa, decimal Cena);` |
| **Krotka** | szybkie grupowanie kilku wartości | `(int min, int max) = (1, 9);` |

## Kolekcje

Kolekcje mają zmienny rozmiar i gotowe operacje. W C# są w przestrzeni `System.Collections.Generic`.

| Kolekcja C# | Odpowiednik Java / C++ | Cechy | Kiedy użyć |
|---|---|---|---|
| `List<T>` | `ArrayList` / `vector` | dynamiczna tablica, dostęp po indeksie | najczęstszy wybór |
| `Dictionary<K,V>` | `HashMap` / `unordered_map` | pary klucz–wartość, szybkie wyszukiwanie po kluczu | słownik, licznik wystąpień |
| `HashSet<T>` | `HashSet` / `unordered_set` | unikalne elementy, bez kolejności | usuwanie duplikatów |
| `Queue<T>` | `Queue` / `queue` | FIFO | kolejka zadań |
| `Stack<T>` | `Stack`/`Deque` / `stack` | LIFO | cofanie operacji, nawiasy |
| `LinkedList<T>` | `LinkedList` / `list` | lista dwukierunkowa | częste wstawianie w środku |
| `SortedDictionary<K,V>` | `TreeMap` / `map` | klucze posortowane | ranking, raport alfabetyczny |

```csharp
var lista = new List<string> { "Ala", "Ola" };
lista.Add("Ela");
lista.Remove("Ala");
int ile = lista.Count;

var wiek = new Dictionary<string, int>();
wiek["Ola"] = 17;
if (wiek.TryGetValue("Ola", out int w)) Console.WriteLine(w);
```

## Iterator

**Iterator** to obiekt, który wie, **jaki jest bieżący element** i potrafi **przejść do następnego**. Kolekcja udostępnia iterator, a kod korzystający z niego nie musi wiedzieć, czy to tablica, lista wiązana czy drzewo — to wzorzec projektowy **Iterator**.

W C# kolekcja implementuje interfejs `IEnumerable<T>` (metoda `GetEnumerator()`), a iterator — `IEnumerator<T>` (`MoveNext()`, `Current`). Pętla `foreach` to skrót:

```csharp
foreach (var x in lista) Console.WriteLine(x);

// co robi kompilator — mniej więcej:
using var it = lista.GetEnumerator();
while (it.MoveNext())
{
    var x = it.Current;
    Console.WriteLine(x);
}
```

Własny iterator można napisać słowem `yield return`:

```csharp
static IEnumerable<int> Parzyste(int max)
{
    for (int i = 0; i <= max; i += 2)
        yield return i;      // zwraca element i „zawiesza” metodę do następnego kroku
}
foreach (int p in Parzyste(10)) Console.Write(p + " ");   // 0 2 4 6 8 10
```

Odpowiedniki: w Javie `Iterator` z `hasNext()` i `next()`, w C++ iteratory `begin()`/`end()` (`for (auto x : v)`), w JavaScript protokół iteracji i pętla `for...of`.

**Ważna zasada:** nie wolno modyfikować kolekcji (dodawać/usuwać) w trakcie przechodzenia jej `foreach` — C# rzuci `InvalidOperationException`. Usuwa się pętlą `for` od końca albo metodą `RemoveAll`.

## Konwersje typów

- **Niejawna** (bezpieczna, poszerzająca): `int` → `long`, `int` → `double`.
- **Jawna (rzutowanie)**: `(int)3.9` → 3 (obcina część ułamkową, nie zaokrągla).
- **Z tekstu**: `int.Parse("12")` (wyjątek przy błędzie), `int.TryParse(s, out int n)` (zwraca `false` zamiast wyjątku) — do danych od użytkownika zawsze `TryParse`.
- `Convert.ToInt32(3.5)` zaokrągla do parzystej (4), `Math.Round` — do najbliższej.

## Na egzaminie

- Typ prosty = jedna wartość; złożony = wiele (tablica, struktura, klasa).
- Typy referencyjne kopiują **odwołanie**, wartościowe — **wartość**.
- `decimal` do kwot, `double` do obliczeń naukowych.
- Iterator: bieżący element + przejście do następnego; podstawa `foreach`.
- `List` — dynamiczna tablica, `Dictionary` — klucz → wartość.

## Sprawdź się

1. Jaki typ wybierzesz do przechowywania ceny produktu w C# i dlaczego?
2. Co wypisze kod: `int[] a = {1,2}; int[] b = a; b[1] = 5; Console.Write(a[1]);`?
3. Jakiej kolekcji użyjesz, by policzyć, ile razy każde słowo występuje w tekście?
4. Do czego służy iterator i jakie dwie operacje udostępnia?
5. Ile wynosi `(int)7.8` w C#?

**Odpowiedzi:** 1. `decimal` — liczy dziesiętnie, nie ma błędów zaokrągleń typowych dla `double`. 2. 5 — tablica jest typem referencyjnym, `a` i `b` wskazują ten sam obiekt. 3. `Dictionary` (słowo → licznik). 4. Do przechodzenia po elementach kolekcji bez znajomości jej budowy; przejście do następnego elementu (`MoveNext`) i odczyt bieżącego (`Current`). 5. 7 — rzutowanie obcina część ułamkową.$t0$),
  ($t0$inf04-wyszukiwanie$t0$, $t0$**W skrócie:** **wyszukiwanie liniowe** sprawdza elementy po kolei od początku — działa na **dowolnych** danych, ale w najgorszym razie wykonuje **n** porównań (O(n)). **Wyszukiwanie binarne** działa tylko na danych **posortowanych**: porównuje szukaną wartość ze **środkowym** elementem i odrzuca połowę zakresu, więc potrzebuje najwyżej ok. **log₂ n** kroków (O(log n)). Dla miliona elementów to 20 porównań zamiast miliona.

## Wyszukiwanie liniowe (sekwencyjne)

```csharp
static int Liniowe(int[] t, int szukana)
{
    for (int i = 0; i < t.Length; i++)
        if (t[i] == szukana) return i;   // indeks pierwszego wystąpienia
    return -1;                            // brak
}
```

| Przypadek | Liczba porównań |
|---|---|
| najlepszy (element pierwszy) | 1 |
| najgorszy (ostatni lub brak) | n |
| średni | ok. n/2 |

### Wyszukiwanie z wartownikiem

Dopisujemy szukaną wartość na koniec tablicy (**wartownik**), dzięki czemu w pętli nie trzeba sprawdzać warunku końca tablicy — jedno porównanie mniej na krok. Jeśli znaleziony indeks to pozycja wartownika — elementu nie ma.

```csharp
static int ZWartownikiem(int[] dane, int szukana)
{
    int[] t = new int[dane.Length + 1];
    dane.CopyTo(t, 0);
    t[^1] = szukana;                      // wartownik
    int i = 0;
    while (t[i] != szukana) i++;
    return i < dane.Length ? i : -1;
}
```

### Odmiany liniowego

- **wszystkie wystąpienia** — zamiast `return` zapisujemy indeksy do listy,
- **minimum / maksimum** — zapamiętujemy najlepszą dotychczas wartość,
- **zliczanie** — licznik zwiększany przy każdym trafieniu.

## Wyszukiwanie binarne (połówkowe)

Warunek: **tablica posortowana**.

1. Ustaw `lewy = 0`, `prawy = n − 1`.
2. Dopóki `lewy <= prawy`: wylicz `srodek`.
3. Jeśli `t[srodek] == szukana` — znaleziono.
4. Jeśli `t[srodek]` jest mniejsze od szukanej — szukaj w prawej połowie (`lewy = srodek + 1`), w przeciwnym razie w lewej (`prawy = srodek − 1`).
5. Gdy zakres pusty — brak elementu.

```csharp
static int Binarne(int[] t, int szukana)
{
    int lewy = 0, prawy = t.Length - 1;
    while (lewy <= prawy)
    {
        int srodek = lewy + (prawy - lewy) / 2;   // bez przepełnienia
        if (t[srodek] == szukana) return srodek;
        if (t[srodek] < szukana) lewy = srodek + 1;
        else prawy = srodek - 1;
    }
    return -1;
}
```

`lewy + (prawy - lewy) / 2` zamiast `(lewy + prawy) / 2` — przy bardzo dużych indeksach suma mogłaby przekroczyć zakres `int`.

### Przykład

Szukamy 23 w [2, 5, 8, 12, 16, 23, 38, 56, 72, 91]:

| Krok | lewy | prawy | środek | t[środek] | Decyzja |
|---|---|---|---|---|---|
| 1 | 0 | 9 | 4 | 16 | 23 większe → w prawo |
| 2 | 5 | 9 | 7 | 56 | 23 mniejsze → w lewo |
| 3 | 5 | 6 | 5 | 23 | **znaleziono, indeks 5** |

![Animacja: w każdym kroku wyszukiwania binarnego odpada połowa tablicy, a znaczniki lewy i prawy zbliżają się do szukanej liczby](#wizualizacja-wyszukiwanie-binarne-10)

### Wersja rekurencyjna

```csharp
static int BinarneRek(int[] t, int x, int lewy, int prawy)
{
    if (lewy > prawy) return -1;
    int s = lewy + (prawy - lewy) / 2;
    if (t[s] == x) return s;
    return t[s] < x ? BinarneRek(t, x, s + 1, prawy)
                    : BinarneRek(t, x, lewy, s - 1);
}
```

### Ile kroków?

| Liczba elementów | Maks. porównań liniowo | Maks. porównań binarnie |
|---|---|---|
| 16 | 16 | 5 |
| 1 000 | 1 000 | 10 |
| 1 000 000 | 1 000 000 | 20 |
| 1 000 000 000 | 1 000 000 000 | 30 |

Opłaca się, gdy wyszukujemy **wiele razy** w tych samych danych — jednorazowe posortowanie (O(n log n)) zwraca się przy kolejnych wyszukiwaniach.

## Inne algorytmy wyszukiwania (pojawiają się w podstawie)

| Algorytm | Idea | Złożoność | Wymaganie |
|---|---|---|---|
| **skokowe** (jump search) | skacz co √n elementów, potem liniowo w ostatnim bloku | O(√n) | posortowane |
| **trójkowe** (ternary search) | dziel zakres na **trzy** części dwoma punktami | O(log₃ n) | posortowane |
| **wykładnicze** (exponential search) | sprawdzaj indeksy 1, 2, 4, 8… aż przekroczysz wartość, potem binarne w ostatnim przedziale | O(log n) | posortowane, przydatne dla bardzo dużych lub „nieskończonych” danych |
| **interpolacyjne** | zgaduj pozycję proporcjonalnie do wartości (jak w książce telefonicznej) | średnio O(log log n) | posortowane, równomierny rozkład |
| **haszowanie** | wylicz pozycję z klucza funkcją skrótu | średnio **O(1)** | tablica haszująca (`Dictionary`, `HashSet`) |

## Gotowe metody

```csharp
int i = Array.IndexOf(tab, 7);          // liniowe
bool jest = lista.Contains(7);          // liniowe
int j = Array.BinarySearch(posort, 7);  // binarne — tablica MUSI być posortowana
var pierwszy = lista.Find(x => x > 10); // pierwszy spełniający warunek
```

`Array.BinarySearch` na nieposortowanej tablicy zwraca wynik bez sensu, ale **nie zgłasza błędu** — częsta pułapka.

## Na egzaminie

- Liniowe: dowolne dane, O(n).
- Binarne: tylko **posortowane** dane, O(log n), co krok połowa zakresu odpada.
- Pętla binarnego: `while (lewy <= prawy)`, aktualizacja `srodek ± 1`.
- Wartownik usuwa sprawdzanie końca tablicy w pętli.

## Sprawdź się

1. Ile maksymalnie porównań wykona wyszukiwanie binarne w tablicy 1024-elementowej?
2. Dlaczego nie można użyć wyszukiwania binarnego na tablicy [7, 2, 9, 4]?
3. Jaki będzie indeks środka w pierwszym kroku dla tablicy 9-elementowej (indeksy 0–8)?
4. Czym jest wartownik w wyszukiwaniu liniowym?
5. Co się stanie, gdy w pętli binarnego zapiszesz `lewy = srodek` zamiast `lewy = srodek + 1`?

**Odpowiedzi:** 1. 11 (log₂ 1024 = 10, plus ostatnie porównanie potwierdzające brak). 2. Bo nie jest posortowana — odrzucanie połowy zakresu nie miałoby podstaw. 3. 4. 4. Szukana wartość dopisana na końcu tablicy, która gwarantuje zatrzymanie pętli bez sprawdzania granicy. 5. Pętla może się zapętlić, bo zakres przestanie się zmniejszać (np. gdy lewy i prawy sąsiadują).$t0$),
  ($t0$inf04-wzorce$t0$, $t0$**W skrócie:** **wzorzec projektowy** to sprawdzone, nazwane rozwiązanie często powtarzającego się problemu w projektowaniu obiektowym — nie gotowy kod, tylko schemat układu klas. Klasyczny katalog „Gang of Four” (GoF) dzieli wzorce na **kreacyjne** (jak tworzyć obiekty), **strukturalne** (jak łączyć klasy w większe struktury) i **behawioralne** (jak obiekty współpracują). Podstawa programowa INF.04 wymienia z nazwy **metodę szablonową**, **fasadę** i **kompozyt** — te trzeba znać dokładnie, a kilka innych warto rozpoznawać.

## Podział wzorców

| Grupa | Rozwiązuje problem | Przykłady |
|---|---|---|
| **Kreacyjne** | tworzenie obiektów | Singleton, Metoda wytwórcza (Factory Method), Budowniczy (Builder), Prototyp |
| **Strukturalne** | składanie klas i obiektów | **Fasada**, **Kompozyt**, Adapter, Dekorator, Pełnomocnik (Proxy) |
| **Behawioralne** | podział odpowiedzialności i komunikacja | **Metoda szablonowa**, Strategia, Obserwator, Iterator, Polecenie (Command) |

## Metoda szablonowa (Template Method) — behawioralny

**Problem:** kilka klas wykonuje algorytm o tym samym przebiegu, różniąc się tylko niektórymi krokami.

**Rozwiązanie:** klasa bazowa definiuje **szkielet algorytmu** w jednej metodzie (szablonowej), która wywołuje kolejne kroki. Kroki zmienne są **abstrakcyjne** lub **wirtualne** i nadpisują je klasy pochodne. Kolejności kroków podklasy nie zmieniają.

```csharp
abstract class Raport
{
    // metoda szablonowa — ustalony przebieg
    public void Generuj()
    {
        PobierzDane();
        Naglowek();
        Tresc();          // krok zmienny
        Stopka();
    }

    private void PobierzDane() => Console.WriteLine("Pobieram dane z bazy...");
    protected virtual void Naglowek() => Console.WriteLine("== RAPORT ==");
    protected abstract void Tresc();
    protected virtual void Stopka() => Console.WriteLine("-- koniec --");
}

class RaportSprzedazy : Raport
{
    protected override void Tresc() => Console.WriteLine("Sprzedaż: 12 400 zł");
}

class RaportMagazynu : Raport
{
    protected override void Tresc() => Console.WriteLine("Stan: 320 sztuk");
    protected override void Naglowek() => Console.WriteLine("== MAGAZYN ==");
}

// użycie
Raport r = new RaportSprzedazy();
r.Generuj();
```

Zalety: brak powielania kodu, wspólny przebieg w jednym miejscu, zasada „**nie dzwoń do nas, my zadzwonimy do ciebie**” (klasa bazowa wywołuje metody podklas). Przykłady z życia: cykl życia strony/okna (`OnLoad`, `OnPaint`), testy jednostkowe (przygotowanie → test → sprzątanie).

## Fasada (Facade) — strukturalny

**Problem:** podsystem składa się z wielu klas o skomplikowanym użyciu; kod kliencki musiałby znać je wszystkie.

**Rozwiązanie:** jedna klasa **fasady** udostępnia **prosty interfejs** do złożonego podsystemu i sama koordynuje wywołania. Klient rozmawia tylko z fasadą.

```csharp
class Magazyn { public bool Dostepny(int id) => true; public void Zarezerwuj(int id) { } }
class Platnosci { public bool Obciaz(string karta, decimal kwota) => true; }
class Wysylka { public string Nadaj(string adres) => "PL123456"; }
class Powiadomienia { public void Email(string adres, string tresc) { } }

class SklepFasada
{
    private readonly Magazyn magazyn = new();
    private readonly Platnosci platnosci = new();
    private readonly Wysylka wysylka = new();
    private readonly Powiadomienia powiadomienia = new();

    public bool ZlozZamowienie(int produktId, string karta, decimal kwota, string adres, string email)
    {
        if (!magazyn.Dostepny(produktId)) return false;
        if (!platnosci.Obciaz(karta, kwota)) return false;
        magazyn.Zarezerwuj(produktId);
        string numer = wysylka.Nadaj(adres);
        powiadomienia.Email(email, $"Zamówienie wysłane, numer przesyłki {numer}");
        return true;
    }
}

// klient: jedna linia zamiast czterech podsystemów
new SklepFasada().ZlozZamowienie(7, "4111...", 199m, "Kraków", "a@b.pl");
```

Zalety: prostszy kod klienta, **luźne powiązanie** (zmiany w podsystemie nie dotykają klientów), czytelny punkt wejścia. Fasada nie zabrania korzystania z podsystemu bezpośrednio, gdy ktoś potrzebuje pełnych możliwości. Przykłady: klasa serwisu w aplikacji (np. `ZamowieniaService`), `File.ReadAllText` ukrywający strumienie i bufory.

## Kompozyt (Composite) — strukturalny

**Problem:** mamy strukturę drzewiastą (część–całość), a chcemy traktować **pojedynczy element i grupę elementów tak samo**.

**Rozwiązanie:** wspólny interfejs (komponent) dla **liścia** i **kompozytu**; kompozyt przechowuje listę dzieci (komponentów) i deleguje do nich operacje.

```csharp
interface IElement
{
    string Nazwa { get; }
    long Rozmiar();
    void Wypisz(string wciecie = "");
}

class Plik : IElement                      // liść
{
    public string Nazwa { get; }
    private readonly long bajty;
    public Plik(string nazwa, long bajty) { Nazwa = nazwa; this.bajty = bajty; }
    public long Rozmiar() => bajty;
    public void Wypisz(string w = "") => Console.WriteLine($"{w}{Nazwa} ({bajty} B)");
}

class Katalog : IElement                   // kompozyt
{
    public string Nazwa { get; }
    private readonly List<IElement> dzieci = new();
    public Katalog(string nazwa) => Nazwa = nazwa;
    public void Dodaj(IElement e) => dzieci.Add(e);
    public long Rozmiar() => dzieci.Sum(d => d.Rozmiar());   // rekurencja przez drzewo
    public void Wypisz(string w = "")
    {
        Console.WriteLine($"{w}[{Nazwa}]");
        foreach (var d in dzieci) d.Wypisz(w + "  ");
    }
}

var projekt = new Katalog("projekt");
var src = new Katalog("src");
src.Dodaj(new Plik("Program.cs", 1200));
projekt.Dodaj(src);
projekt.Dodaj(new Plik("README.md", 300));
Console.WriteLine(projekt.Rozmiar());   // 1500 — ta sama metoda dla pliku i katalogu
```

Przykłady: system plików, drzewo kontrolek w oknie (panel zawiera przyciski i inne panele), menu z podmenu, drzewo DOM, elementy rysunku zgrupowane w grafice wektorowej.

## Inne wzorce, które warto rozpoznać

| Wzorzec | Idea w jednym zdaniu | Gdzie go spotkasz |
|---|---|---|
| **Singleton** | klasa ma dokładnie jedną instancję z globalnym dostępem | konfiguracja, logger, połączenie z bazą |
| **Metoda wytwórcza** | podklasa decyduje, jaki obiekt utworzyć | tworzenie dokumentów różnych typów |
| **Budowniczy** | składanie złożonego obiektu krok po kroku | `StringBuilder`, budowanie zapytań |
| **Adapter** | dopasowuje niezgodny interfejs do oczekiwanego | integracja ze starą biblioteką |
| **Dekorator** | dokłada zachowanie, opakowując obiekt | strumienie: `BufferedStream` wokół `FileStream` |
| **Strategia** | wymienny algorytm za wspólnym interfejsem | różne sposoby liczenia rabatu lub sortowania |
| **Obserwator** | obiekty subskrybują powiadomienia o zmianie | **zdarzenia** w C# (`event`), `INotifyPropertyChanged` w MAUI/WPF |
| **Iterator** | sekwencyjny dostęp do elementów kolekcji | `foreach`, `IEnumerable` |
| **MVC / MVVM** | (wzorce architektoniczne) rozdział danych, widoku i logiki | ASP.NET MVC, WPF, .NET MAUI |

### Singleton — przykład

```csharp
sealed class Konfiguracja
{
    private static readonly Konfiguracja instancja = new();
    public static Konfiguracja Instancja => instancja;
    private Konfiguracja() { }          // prywatny konstruktor — nikt nie zrobi new
    public string Jezyk { get; set; } = "pl";
}
// Konfiguracja.Instancja.Jezyk
```

## Zasady stojące za wzorcami

- **Programuj do interfejsu, nie do implementacji.**
- **Kompozycja ponad dziedziczenie** (gdy się da).
- **SOLID**: pojedyncza odpowiedzialność, otwarte/zamknięte, podstawienie Liskov, segregacja interfejsów, odwrócenie zależności.
- **DRY** (Don't Repeat Yourself) i **KISS** (Keep It Simple).

## Na egzaminie

- Metoda szablonowa: **szkielet algorytmu w klasie bazowej**, kroki nadpisywane w podklasach.
- Fasada: **uproszczony interfejs** do złożonego podsystemu.
- Kompozyt: **drzewo część–całość**, liść i grupa mają wspólny interfejs.
- Grupy: kreacyjne, strukturalne, behawioralne.

## Sprawdź się

1. Który wzorzec zastosujesz, by kod okna nie musiał znać pięciu klas obsługujących zamówienie?
2. Menu ma pozycje i podmenu, które zawierają kolejne pozycje. Jaki wzorzec opisuje tę strukturę?
3. Jaką rolę pełni metoda `Generuj()` w przykładzie metody szablonowej i czy podklasa powinna ją nadpisywać?
4. Do której grupy należy wzorzec Singleton?
5. Jaki wzorzec realizują zdarzenia (`event`) w C#?

**Odpowiedzi:** 1. Fasadę. 2. Kompozyt. 3. To metoda szablonowa — ustala kolejność kroków; podklasy nadpisują tylko pojedyncze kroki, nie samą metodę szablonową. 4. Do kreacyjnych. 5. Obserwatora.$t0$),
  ($t0$inf04-zabezpieczenia$t0$, $t0$**W skrócie:** bezpieczeństwo planuje się **od początku projektu** (*security by design*), a nie dokleja na końcu. Cele bezpieczeństwa to triada **CIA**: **poufność** (dane widzą tylko uprawnieni), **integralność** (dane nie są zmieniane bez zgody), **dostępność** (system działa, gdy jest potrzebny). Planowanie obejmuje: rozpoznanie zagrożeń (**modelowanie zagrożeń**), uwierzytelnianie i autoryzację, walidację danych, szyfrowanie, bezpieczne przechowywanie haseł, logowanie zdarzeń, kopie zapasowe i aktualizacje zależności.

## Triada CIA i pojęcia pokrewne

| Cecha | Znaczenie | Zagrożenie | Zabezpieczenie |
|---|---|---|---|
| **Poufność** | dane dostępne tylko uprawnionym | wyciek bazy, podsłuch | szyfrowanie, kontrola dostępu |
| **Integralność** | dane nie zostały nieuprawnienie zmienione | modyfikacja w transmisji, SQL injection | sumy kontrolne, podpisy, walidacja |
| **Dostępność** | system działa i odpowiada | atak DDoS, awaria serwera | kopie zapasowe, redundancja, limity żądań |
| Rozliczalność | wiadomo, kto co zrobił | — | dzienniki zdarzeń (logi) |
| Niezaprzeczalność | nadawca nie wyprze się operacji | — | podpis cyfrowy |

## Uwierzytelnianie a autoryzacja

| | Uwierzytelnianie (authentication) | Autoryzacja (authorization) |
|---|---|---|
| Pytanie | **kim jesteś?** | **co ci wolno?** |
| Mechanizmy | login + hasło, MFA, klucz sprzętowy, biometria, logowanie przez Google/Microsoft (OAuth / OpenID Connect) | role (admin, użytkownik), uprawnienia, właściciel zasobu |
| Błąd HTTP | **401** Unauthorized | **403** Forbidden |

**Uwierzytelnianie wieloskładnikowe (MFA)** łączy co najmniej dwa składniki: coś, co **wiesz** (hasło), coś, co **masz** (telefon, klucz), coś, czym **jesteś** (odcisk palca).

Zasada **najmniejszych uprawnień**: każdy użytkownik, proces i konto bazy danych dostaje tylko te uprawnienia, których naprawdę potrzebuje. Aplikacja nie łączy się z bazą jako `root`.

## Hasła

- **Nigdy** nie przechowuje się haseł jawnym tekstem ani zaszyfrowanych (szyfr da się odwrócić).
- Przechowuje się **skrót (hash)** wyliczony funkcją przeznaczoną do haseł: **bcrypt**, **Argon2**, **PBKDF2** — celowo wolną, z **solą** (losowa wartość dla każdego hasła, chroni przed tablicami tęczowymi).
- MD5 i SHA-1 (a nawet zwykłe SHA-256) **nie nadają się** do haseł — są za szybkie.
- Wymagania: minimalna długość (min. 8–12 znaków), sprawdzanie haseł z wycieków, blokada lub opóźnienie po wielu nieudanych próbach.

```csharp
// ASP.NET Core Identity robi to za nas; ręcznie np. pakietem BCrypt.Net-Next:
string hash = BCrypt.Net.BCrypt.HashPassword(haslo);
bool ok = BCrypt.Net.BCrypt.Verify(podaneHaslo, hash);
```

## Najczęstsze podatności (OWASP Top 10 — wybór)

| Podatność | Opis | Ochrona |
|---|---|---|
| **Wstrzyknięcia (SQL injection)** | dane użytkownika doklejone do zapytania | **zapytania parametryzowane**, ORM |
| **XSS** | wstrzyknięty skrypt wykonuje się w przeglądarce innego użytkownika | kodowanie wyjścia (escaping), CSP, unikanie `innerHTML` / `dangerouslySetInnerHTML` |
| **Błędna kontrola dostępu** | użytkownik zmienia `id` w adresie i widzi cudze dane | sprawdzanie uprawnień na serwerze przy **każdym** żądaniu |
| **Błędy kryptograficzne** | dane przesyłane bez HTTPS, słabe szyfrowanie | HTTPS/TLS, sprawdzone biblioteki |
| **Błędna konfiguracja** | domyślne hasła, włączony tryb debugowania na produkcji, szczegółowe komunikaty błędów | utwardzanie konfiguracji, osobne ustawienia produkcyjne |
| **Podatne zależności** | stara wersja biblioteki ze znaną luką | aktualizacje, `npm audit`, `dotnet list package --vulnerable` |
| **CSRF** | obca strona wysyła żądanie w imieniu zalogowanego | tokeny anty-CSRF, ciasteczka `SameSite` |

```csharp
// ŹLE — SQL injection
var sql = "SELECT * FROM Uzytkownicy WHERE Login = '" + login + "'";

// DOBRZE — parametr
using var cmd = new SqlCommand("SELECT * FROM Uzytkownicy WHERE Login = @login", conn);
cmd.Parameters.AddWithValue("@login", login);
```

## Walidacja danych

- **Każde wejście jest niezaufane**: formularze, parametry adresu, nagłówki, pliki, dane z API.
- Walidacja po stronie klienta jest dla wygody, **decyduje serwer**.
- **Biała lista** (dozwolone wartości i formaty) jest lepsza niż czarna lista (zakazane znaki).
- Pliki przesyłane przez użytkownika: limit rozmiaru, sprawdzenie typu, losowa nazwa, zapis poza katalogiem publicznym.

## Ochrona danych

| Stan danych | Zabezpieczenie |
|---|---|
| w transmisji | **HTTPS (TLS)** wszędzie |
| w spoczynku | szyfrowanie dysku lub kolumn z danymi wrażliwymi |
| sekrety aplikacji | zmienne środowiskowe, menedżer sekretów, **nigdy w repozytorium** (`.gitignore`) |
| dane osobowe | **RODO**: minimalizacja zakresu, cel przetwarzania, prawo do usunięcia |

## Modelowanie zagrożeń — STRIDE

| Litera | Zagrożenie | Cecha naruszona |
|---|---|---|
| **S**poofing | podszywanie się | uwierzytelnianie |
| **T**ampering | manipulacja danymi | integralność |
| **R**epudiation | wypieranie się działań | rozliczalność |
| **I**nformation disclosure | ujawnienie informacji | poufność |
| **D**enial of service | odmowa usługi | dostępność |
| **E**levation of privilege | podniesienie uprawnień | autoryzacja |

Kroki planowania: 1) zidentyfikuj zasoby (co chronimy: dane klientów, płatności), 2) narysuj przepływ danych i granice zaufania, 3) wypisz zagrożenia (STRIDE), 4) oceń ryzyko (prawdopodobieństwo × skutek), 5) dobierz zabezpieczenia, 6) przetestuj.

## Pozostałe elementy planu

- **Logowanie zdarzeń**: logowania (udane i nieudane), zmiany uprawnień, błędy — **bez** haseł i pełnych danych kart w logach.
- **Kopie zapasowe** — zasada **3-2-1**: 3 kopie, na 2 różnych nośnikach, 1 poza siedzibą; regularne testy odtwarzania.
- **Aktualizacje** systemu, frameworka i bibliotek.
- **Obsługa błędów**: użytkownik widzi ogólny komunikat, szczegóły trafiają do logu.
- **Ograniczanie liczby żądań** (rate limiting) — ochrona przed zgadywaniem haseł i przeciążeniem.
- **Testy bezpieczeństwa**: przegląd kodu, skanery (OWASP ZAP), testy penetracyjne.

## Na egzaminie

- CIA: poufność, integralność, dostępność.
- Uwierzytelnianie = kim jesteś (401), autoryzacja = co ci wolno (403).
- Hasła: skrót bcrypt/Argon2 z solą, nigdy jawnie ani MD5.
- SQL injection → zapytania parametryzowane; XSS → kodowanie wyjścia.
- Walidacja ostateczna zawsze na serwerze; zasada najmniejszych uprawnień.

## Sprawdź się

1. Czym różni się uwierzytelnianie od autoryzacji?
2. Dlaczego hasło przechowuje się jako skrót bcrypt, a nie zaszyfrowane algorytmem AES?
3. Użytkownik zmienia w adresie `/faktury/105` na `/faktury/106` i widzi cudzą fakturę. Jak nazywa się ta podatność i jak ją usunąć?
4. Jak zabezpieczyć zapytanie SQL z loginem podanym przez użytkownika?
5. Na czym polega zasada kopii 3-2-1?

**Odpowiedzi:** 1. Uwierzytelnianie potwierdza tożsamość (kim jesteś), autoryzacja decyduje o uprawnieniach (co ci wolno). 2. Szyfrowanie da się odwrócić kluczem; skrót jest jednokierunkowy, a bcrypt jest celowo wolny i używa soli. 3. Błędna kontrola dostępu (IDOR); serwer przy każdym żądaniu musi sprawdzić, czy faktura należy do zalogowanego użytkownika. 4. Zapytaniem parametryzowanym (`@login` + `Parameters.AddWithValue`) albo przez ORM. 5. Trzy kopie danych, na dwóch różnych nośnikach, w tym jedna poza siedzibą.$t0$),
  ($t0$inf04-zlozonosc$t0$, $t0$**W skrócie:** **złożoność obliczeniowa** opisuje, jak rośnie czas działania (**złożoność czasowa**) albo zużycie pamięci (**złożoność pamięciowa**) algorytmu, gdy rośnie rozmiar danych *n*. **Notacja dużego O** podaje górne ograniczenie tego wzrostu, pomijając stałe i składniki mniej istotne: algorytm wykonujący 3n² + 5n + 2 operacji ma złożoność **O(n²)**. Dzięki temu można porównać algorytmy niezależnie od szybkości komputera.

## Najważniejsze klasy złożoności

| Notacja | Nazwa | Przykład | n = 1 000 → ok. operacji |
|---|---|---|---|
| **O(1)** | stała | dostęp do `t[i]`, push/pop na stosie, odczyt z `Dictionary` | 1 |
| **O(log n)** | logarytmiczna | wyszukiwanie binarne, operacje na zrównoważonym BST | 10 |
| **O(n)** | liniowa | wyszukiwanie liniowe, suma elementów, min/max | 1 000 |
| **O(n log n)** | liniowo-logarytmiczna | quicksort (średnio), mergesort, `Array.Sort` | 10 000 |
| **O(n²)** | kwadratowa | sortowanie bąbelkowe, dwie zagnieżdżone pętle po n | 1 000 000 |
| **O(n³)** | sześcienna | trzy zagnieżdżone pętle, naiwne mnożenie macierzy | 10⁹ |
| **O(2ⁿ)** | wykładnicza | naiwny rekurencyjny Fibonacci, wszystkie podzbiory | ~10³⁰¹ |
| **O(n!)** | silniowa | wszystkie permutacje — brute force komiwojażera | ogromnie dużo |

Kolejność od najszybszej: **O(1) → O(log n) → O(n) → O(n log n) → O(n²) → O(n³) → O(2ⁿ) → O(n!)**.

## Jak wyznaczać złożoność — reguły

1. **Pomijamy stałe**: O(2n) = O(n), O(n/2) = O(n).
2. **Zostawiamy składnik dominujący**: O(n² + n) = O(n²).
3. **Instrukcje po kolei — dodajemy**: pętla O(n), potem pętla O(n) → O(n).
4. **Pętle zagnieżdżone — mnożymy**: pętla po n wewnątrz pętli po n → O(n²).
5. **Zakres dzielony na pół w każdym kroku** → O(log n).
6. Liczymy zwykle **przypadek pesymistyczny** (najgorszy).

## Przykłady

```csharp
// O(1) — niezależnie od rozmiaru tablicy
int pierwszy = t[0];

// O(n) — jedna pętla
int suma = 0;
for (int i = 0; i < n; i++) suma += t[i];

// O(n²) — pętla w pętli
for (int i = 0; i < n; i++)
    for (int j = 0; j < n; j++)
        if (t[i] + t[j] == cel) licznik++;

// też O(n²): wewnętrzna wykonuje się n-1, n-2, ..., 1 razy → n(n-1)/2
for (int i = 0; i < n; i++)
    for (int j = i + 1; j < n; j++) { /* ... */ }

// O(log n) — i podwaja się
for (int i = 1; i < n; i *= 2) { /* ... */ }

// O(n log n) — pętla po n, a w środku pętla logarytmiczna
for (int i = 0; i < n; i++)
    for (int j = 1; j < n; j *= 2) { /* ... */ }

// O(n + m) — dwie niezależne pętle po różnych danych
foreach (var a in listaA) { }
foreach (var b in listaB) { }
```

**Uwaga na ukryte pętle**: `lista.Contains(x)`, `IndexOf`, `string.Replace` czy `List.Insert(0, x)` są O(n). Wywołane w pętli dają O(n²), choć w kodzie widać jedną pętlę.

## Złożoność rekurencji

| Rekurencja | Złożoność |
|---|---|
| silnia `n * Silnia(n-1)` | O(n) czasu i O(n) pamięci stosu |
| wyszukiwanie binarne rekurencyjne | O(log n) |
| naiwny Fibonacci `F(n-1) + F(n-2)` | **O(2ⁿ)** — te same wartości liczone wielokrotnie |
| Fibonacci z zapamiętywaniem (memoizacja) lub iteracyjnie | O(n) |
| mergesort | O(n log n) |

```csharp
// O(2^n) — dla n = 45 liczy się kilka sekund
static long Fib(int n) => n < 2 ? n : Fib(n - 1) + Fib(n - 2);

// O(n) — iteracyjnie
static long FibIt(int n)
{
    long a = 0, b = 1;
    for (int i = 0; i < n; i++) (a, b) = (b, a + b);
    return a;
}
```

## Złożoność pamięciowa

Mierzy **dodatkową** pamięć zużytą przez algorytm (bez danych wejściowych):
- sortowanie bąbelkowe — O(1) (sortuje w miejscu),
- mergesort — O(n) (tablica pomocnicza),
- rekurencja o głębokości n — O(n) na stosie wywołań,
- tworzenie kopii tablicy — O(n).

Często wymienia się czas na pamięć: słownik (`Dictionary`) zużywa dodatkową pamięć O(n), ale pozwala wyszukiwać w O(1) zamiast O(n).

## Przypadki: optymistyczny, średni, pesymistyczny

| Algorytm | Optymistyczny | Średni | Pesymistyczny |
|---|---|---|---|
| wyszukiwanie liniowe | O(1) | O(n) | O(n) |
| quicksort | O(n log n) | O(n log n) | O(n²) |
| sortowanie przez wstawianie | O(n) | O(n²) | O(n²) |

Formalnie: **O** — ograniczenie z góry, **Ω (omega)** — z dołu, **Θ (theta)** — dokładne tempo wzrostu. W praktyce i na egzaminie mówi się zwykle o O dla przypadku pesymistycznego.

## Dlaczego to ma znaczenie

Komputer wykonuje ok. 10⁸–10⁹ prostych operacji na sekundę. Dla n = 100 000:
- O(n log n) ≈ 1,7 mln operacji — ułamek sekundy,
- O(n²) = 10¹⁰ operacji — kilkadziesiąt sekund,
- O(2ⁿ) — nigdy się nie skończy.

Szybszy komputer przyspiesza program kilka razy; lepszy algorytm — tysiące razy.

## Na egzaminie

- Pętla po n → O(n); dwie zagnieżdżone → O(n²); dzielenie na pół → O(log n).
- Stałe i mniejsze składniki pomijamy: O(3n² + n) = O(n²).
- Binarne O(log n), bąbelkowe O(n²), quicksort średnio O(n log n).
- Naiwny rekurencyjny Fibonacci — O(2ⁿ).

## Sprawdź się

1. Jaka jest złożoność kodu: `for (i = 0; i < n; i++) for (j = 0; j < 5; j++) x++;`?
2. Uprość: O(4n³ + 100n² + 7).
3. Ile razy wykona się ciało pętli `for (int i = n; i > 1; i /= 2)` dla n = 64 i jaka to złożoność?
4. W pętli po n elementach wywołujesz `lista.Contains(x)` na liście n-elementowej. Jaka jest łączna złożoność i jak ją poprawić?
5. Uporządkuj od najszybszej: O(n²), O(1), O(n log n), O(log n), O(2ⁿ), O(n).

**Odpowiedzi:** 1. O(n) — wewnętrzna pętla wykonuje stałą liczbę (5) obrotów. 2. O(n³). 3. 6 razy (64, 32, 16, 8, 4, 2) — O(log n). 4. O(n²); zamienić listę na `HashSet`, wtedy `Contains` działa w O(1) i całość w O(n). 5. O(1), O(log n), O(n), O(n log n), O(n²), O(2ⁿ).$t0$)
) as n(id, tresc)
join subtopics s on s.id = n.id
on conflict (subtopic_id) do nothing;
