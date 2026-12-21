-- generuj: inf04-ai 043
-- =============================================================================
-- 043_teoria_inf04_ai.sql — teoria do podtematów: inf04-ai
--
-- Uruchom po 033_subtopic_notes.sql.
--
-- PLIK GENEROWANY: źródła w scripts/teoria/<dział>/*.md, generator
-- scripts/teoria/generuj.mjs. Poprawiasz treść w pliku .md i generujesz od nowa.
-- Istniejących notatek nie nadpisuje (on conflict do nothing).
--
--   inf04-ai: ai-cykl, ai-czym-jest, ai-matplotlib, ai-nlp, ai-numpy, ai-obrazy, ai-ocena, ai-openvino, ai-pandas, ai-perceptron, ai-pulpit, ai-python, ai-reguly-ml, ai-sklearn, ai-teachable, ai-wizja, ai-zastosowania
-- =============================================================================

do $$
begin
  if to_regclass('public.subtopic_notes') is null then
    raise exception 'Brakuje migracji 033_subtopic_notes.sql — uruchom ją przed 043.';
  end if;
end $$;

insert into subtopic_notes (subtopic_id, content_md)
select n.id, n.tresc
from (values
  ($t0$ai-cykl$t0$, $t0$**W skrócie:** projekt AI przechodzi przez powtarzalny **cykl**: **zdefiniowanie problemu** (co przewidujemy, po co, jak zmierzymy sukces) → **pozyskanie danych** → **eksploracja i przygotowanie danych** (czyszczenie, cechy, podział na zbiory) → **wybór i trenowanie modelu** → **ocena** na danych testowych → **wdrożenie** (aplikacja, API, urządzenie) → **monitorowanie** i ponowne trenowanie. Najwięcej czasu (często większość projektu) zajmuje praca z danymi. Na każdym etapie trzeba pamiętać o **etyce, prywatności i stronniczości**.

## Etapy cyklu

```text
1. Problem → 2. Dane → 3. Przygotowanie danych → 4. Model → 5. Ocena → 6. Wdrożenie → 7. Monitorowanie
      ↑                                                                                       │
      └───────────────────────────────── poprawki, nowe dane ─────────────────────────────────┘
```

Znane modele procesu: **CRISP-DM** (zrozumienie biznesu → zrozumienie danych → przygotowanie → modelowanie → ewaluacja → wdrożenie), cykl projektowy AI w programach edukacyjnych (np. AI4Youth: zdefiniowanie problemu, pozyskanie danych, eksploracja, modelowanie, ewaluacja, wdrożenie).

## 1. Zdefiniowanie problemu

- **Czy AI jest potrzebna?** Jeśli wystarczy prosta reguła lub formuła — nie używaj ML.
- Co dokładnie przewidujemy? **Klasyfikacja** (kategoria), **regresja** (liczba), grupowanie, wykrywanie anomalii?
- Kto skorzysta i jak? Jaka jest **wartość** rozwiązania?
- **Miara sukcesu** — np. „wykryć 90% wadliwych produktów przy mniej niż 5% fałszywych alarmów”.
- Ograniczenia: czas odpowiedzi, urządzenie (telefon, kamera), prywatność, budżet.
- **Kanwa projektu AI** (problem, użytkownicy, dane, model, miary, ryzyka, wdrożenie) pomaga uporządkować pomysł.

Przykład: „Chcemy przewidywać, którzy klienci zrezygnują z abonamentu w najbliższym miesiącu (klasyfikacja), żeby zaproponować im rabat. Sukces: wykrywamy ≥ 70% rezygnujących.”

## 2. Pozyskanie danych

| Źródło | Przykład |
|---|---|
| dane własne organizacji | historia sprzedaży, logi aplikacji, zgłoszenia |
| czujniki i urządzenia | temperatura maszyn, kamery, GPS |
| ankiety i formularze | |
| otwarte zbiory danych | Kaggle, UCI Machine Learning Repository, dane.gov.pl, ImageNet, Hugging Face Datasets |
| API zewnętrznych usług | pogoda, kursy walut |
| ręczne **etykietowanie** | opisywanie zdjęć (np. „uszkodzony / sprawny”) |

Pytania kontrolne: czy danych jest **wystarczająco dużo**? czy są **reprezentatywne** (wszystkie grupy, sezony, warunki)? czy mamy **prawo** z nich korzystać (licencja, **RODO**, zgody)? czy etykiety są **poprawne**?

## 3. Eksploracja i przygotowanie danych

**Eksploracja (EDA):** statystyki (średnia, mediana, odchylenie), rozkłady (histogramy), zależności (wykresy rozrzutu, korelacje), braki i wartości odstające.

**Przygotowanie:**

| Czynność | Przykład |
|---|---|
| **czyszczenie** | usunięcie duplikatów, poprawa błędów („Warszawa”/„warszawa”), ujednolicenie formatów dat |
| **braki danych** | usunięcie wierszy, uzupełnienie średnią/medianą/najczęstszą wartością |
| **wartości odstające** | weryfikacja (błąd pomiaru czy prawdziwy przypadek?) |
| **kodowanie kategorii** | „miasto” → kolumny 0/1 (*one-hot encoding*) |
| **skalowanie** | sprowadzenie cech do podobnego zakresu (standaryzacja, normalizacja) |
| **inżynieria cech** | nowe cechy z istniejących: wiek z daty urodzenia, dzień tygodnia z daty |
| **podział danych** | treningowe / walidacyjne / **testowe** (np. 70/15/15 lub 80/20) |

```python
import pandas as pd
from sklearn.model_selection import train_test_split

df = pd.read_csv("klienci.csv")
df = df.drop_duplicates()
df["dochod"] = df["dochod"].fillna(df["dochod"].median())
df = pd.get_dummies(df, columns=["miasto"])

X = df.drop(columns=["rezygnacja"])
y = df["rezygnacja"]
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, stratify=y, random_state=42)
```

**Zbiór testowy** odkłada się na sam koniec — model nie może go „widzieć” podczas treningu ani doboru ustawień (inaczej ocena będzie zawyżona — **wyciek danych**).

## 4. Wybór i trenowanie modelu

- zacznij od **modelu bazowego** (najprostszy punkt odniesienia — np. „zawsze najczęstsza klasa”, regresja liniowa),
- wypróbuj kilka algorytmów: regresja logistyczna, drzewo decyzyjne, las losowy, k-NN, sieć neuronowa,
- dobierz **hiperparametry** (np. głębokość drzewa) na zbiorze **walidacyjnym** lub **walidacją krzyżową**,
- uważaj na **przeuczenie** (świetny wynik na treningu, słaby na walidacji).

```python
from sklearn.ensemble import RandomForestClassifier
model = RandomForestClassifier(n_estimators=200, max_depth=8, random_state=42)
model.fit(X_train, y_train)
```

## 5. Ocena

| Typ zadania | Miary |
|---|---|
| klasyfikacja | **dokładność (accuracy)**, **precyzja**, **czułość (recall)**, **F1**, macierz pomyłek |
| regresja | MAE (średni błąd bezwzględny), RMSE, R² |
| grupowanie | współczynnik sylwetki |

Ocena obejmuje też: **sprawiedliwość** (czy model działa równie dobrze dla różnych grup?), **wyjaśnialność** (które cechy decydują?), czas działania, odporność na nietypowe dane.

## 6. Wdrożenie

| Sposób | Przykład |
|---|---|
| **API** (serwer) | model w Pythonie za usługą REST (Flask, FastAPI) — aplikacja wysyła dane, dostaje przewidywanie |
| **w aplikacji** | TensorFlow Lite w aplikacji mobilnej, TensorFlow.js w przeglądarce, ONNX w .NET (ML.NET) |
| **na urządzeniu brzegowym (edge)** | kamera przemysłowa, Raspberry Pi, Intel NCS2 z **OpenVINO** — szybko i bez wysyłania danych do chmury |
| **wsadowo** | codzienne przeliczenie prognoz dla wszystkich klientów |
| **pulpit / raport** | wyniki modelu w dashboardzie (Tableau, Power BI) |

```python
import joblib
joblib.dump(model, "model.joblib")            # zapis wytrenowanego modelu
model = joblib.load("model.joblib")           # wczytanie w aplikacji
```

## 7. Monitorowanie i utrzymanie

- **dryf danych** — świat się zmienia (nowe produkty, zachowania klientów), a jakość modelu spada,
- śledzenie miar w produkcji, zbieranie nowych etykiet,
- **ponowne trenowanie** (retraining) według harmonogramu lub po spadku jakości,
- wersjonowanie modeli i danych, możliwość powrotu do poprzedniej wersji,
- **MLOps** — praktyki automatyzacji tego cyklu (jak DevOps dla modeli).

## Etyka na każdym etapie

| Etap | Pytania etyczne |
|---|---|
| problem | czy rozwiązanie może komuś zaszkodzić? kto ponosi koszty błędów? |
| dane | zgody, anonimizacja (RODO), reprezentatywność, uprzedzenia w danych |
| model | stronniczość wobec grup, wyjaśnialność decyzji |
| wdrożenie | nadzór człowieka, możliwość odwołania się od decyzji, bezpieczeństwo |

## Na egzaminie

- Cykl: **problem → dane → przygotowanie → model → ocena → wdrożenie → monitorowanie** (iteracyjnie).
- Najwięcej pracy: dane (czyszczenie, braki, kodowanie, skalowanie, podział).
- Zbiór testowy oddzielony od treningu; walidacja do doboru ustawień.
- Ocena: klasyfikacja — dokładność, precyzja, czułość, F1; regresja — MAE, RMSE.
- Wdrożenie: API, aplikacja, urządzenie brzegowe; monitorowanie dryfu i ponowne trenowanie.

## Sprawdź się

1. Wymień etapy cyklu projektowego AI w kolejności.
2. Dlaczego zbioru testowego nie używa się podczas trenowania i doboru hiperparametrów?
3. W kolumnie „wiek” brakuje 3% wartości. Podaj dwa sposoby postępowania.
4. Co to jest dryf danych i jak sobie z nim radzić?
5. Podaj przykład dobrze zdefiniowanej miary sukcesu dla modelu wykrywającego wadliwe produkty na taśmie.

**Odpowiedzi:** 1. Zdefiniowanie problemu, pozyskanie danych, eksploracja i przygotowanie danych, wybór i trenowanie modelu, ocena, wdrożenie, monitorowanie (i ponowne trenowanie). 2. Żeby ocena była uczciwa — model ma być sprawdzony na danych, których „nie widział”; inaczej wynik będzie zawyżony (wyciek danych). 3. Np. usunąć wiersze z brakami albo uzupełnić je medianą (lub średnią) wieku. 4. Zmiana charakterystyki danych w czasie powodująca spadek jakości modelu; trzeba monitorować miary i okresowo trenować model na nowych danych. 5. Np. „model wykrywa co najmniej 95% wadliwych produktów (czułość), a fałszywe alarmy dotyczą mniej niż 2% sprawnych”.$t0$),
  ($t0$ai-czym-jest$t0$, $t0$**W skrócie:** **sztuczna inteligencja (AI)** to dziedzina informatyki tworząca systemy, które wykonują zadania wymagające zwykle ludzkiej inteligencji: rozpoznawanie obrazów i mowy, rozumienie języka, przewidywanie, podejmowanie decyzji. Dzisiejsza AI to w większości **AI wąska (słaba)** — wyspecjalizowana w jednym zadaniu; **AI ogólna (silna)**, dorównująca człowiekowi we wszystkim, pozostaje celem badań. Najważniejszą gałęzią jest **uczenie maszynowe (ML)** — systemy uczą się na **danych**, zamiast działać według reguł pisanych ręcznie — a w nim **uczenie głębokie** (sieci neuronowe).

## Pojęcia — jak się mają do siebie

```text
Sztuczna inteligencja (AI)
└── Uczenie maszynowe (ML) — uczenie się z danych
    └── Uczenie głębokie (DL) — wielowarstwowe sieci neuronowe
        └── Modele generatywne — tworzą nowe treści (tekst, obraz, dźwięk)
```

| Pojęcie | Znaczenie |
|---|---|
| **AI** | ogólnie: systemy wykonujące „inteligentne” zadania (także reguły, wyszukiwanie, logika) |
| **uczenie maszynowe** | algorytmy, które poprawiają działanie na podstawie przykładów (danych) |
| **uczenie głębokie** | ML z użyciem wielowarstwowych sieci neuronowych — obrazy, mowa, tekst |
| **AI generatywna** | modele tworzące nowe treści: duże modele językowe (LLM), generatory obrazów |
| **model** | wynik uczenia — „funkcja”, która dla nowych danych zwraca przewidywanie |
| **dane treningowe** | przykłady, na których model się uczy |
| **wnioskowanie (inference)** | użycie wytrenowanego modelu do przewidywania |

## Krótka historia

| Okres | Wydarzenie |
|---|---|
| 1950 | Alan Turing — „Czy maszyny mogą myśleć?”, **test Turinga** |
| 1956 | konferencja w Dartmouth — narodziny nazwy „sztuczna inteligencja” |
| 1958 | **perceptron** Rosenblatta — pierwszy model sieci neuronowej |
| lata 70. i 80. | **systemy ekspertowe** (reguły „jeżeli… to…”), „zimy AI” — rozczarowania i spadek finansowania |
| 1997 | Deep Blue pokonuje mistrza świata w szachy |
| 2012 | przełom uczenia głębokiego w rozpoznawaniu obrazów (sieć AlexNet, konkurs ImageNet) |
| 2016 | AlphaGo pokonuje mistrza w go |
| 2017 | architektura **Transformer** — podstawa dzisiejszych modeli językowych |
| od 2022 | upowszechnienie **asystentów AI** opartych na dużych modelach językowych i generatorów obrazów |

Dlaczego teraz: **ogromne ilości danych**, **moc obliczeniowa** (karty graficzne GPU, akceleratory), **lepsze algorytmy** i otwarte biblioteki.

## Zastosowania w życiu codziennym

| Obszar | Przykład |
|---|---|
| telefon | rozpoznawanie twarzy, aparat (tryb portretowy, nocny), asystent głosowy, podpowiedzi klawiatury, tłumaczenie |
| internet | **rekomendacje** (filmy, muzyka, produkty), filtr spamu, wyszukiwarki, moderacja treści |
| komunikacja | tłumaczenie maszynowe, napisy generowane automatycznie, czatboty |
| transport | nawigacja z przewidywaniem korków, systemy wspomagania kierowcy, pojazdy autonomiczne |
| zdrowie i sport | zegarki wykrywające arytmię, analiza snu |
| dom | inteligentne głośniki, odkurzacze rozpoznające przeszkody |

## Zastosowania w branżach

| Branża | Zastosowania |
|---|---|
| **medycyna** | analiza zdjęć RTG, tomografii i dermatoskopowych, wspomaganie diagnozy, odkrywanie leków |
| **finanse** | **wykrywanie oszustw** kartowych, ocena zdolności kredytowej, handel algorytmiczny |
| **handel** | rekomendacje, prognozowanie popytu, dynamiczne ceny, analiza koszyka |
| **przemysł** | **konserwacja predykcyjna** maszyn, kontrola jakości kamerą, roboty |
| **rolnictwo** | wykrywanie chorób roślin, precyzyjne nawożenie, drony |
| **logistyka** | optymalizacja tras, sortowanie paczek, magazyny automatyczne |
| **energetyka** | prognozy zużycia i produkcji z OZE |
| **edukacja** | indywidualne ścieżki nauki, automatyczne sprawdzanie zadań |
| **IT** | asystenci programisty (podpowiadanie i wyjaśnianie kodu), wykrywanie anomalii w systemach, cyberbezpieczeństwo |

## Rodzaje zadań AI

| Zadanie | Pytanie | Przykład |
|---|---|---|
| **klasyfikacja** | do której kategorii należy? | spam / nie spam, rodzaj owocu na zdjęciu |
| **regresja** | jaka wartość liczbowa? | cena mieszkania, temperatura jutro |
| **grupowanie (klasteryzacja)** | jakie są naturalne grupy? | segmentacja klientów |
| **wykrywanie anomalii** | co odbiega od normy? | podejrzana transakcja, awaria czujnika |
| **rekomendacja** | co może się spodobać? | „klienci kupili też…” |
| **wykrywanie obiektów** | co i gdzie jest na obrazie? | pieszy na drodze |
| **przetwarzanie języka** | co znaczy tekst? | analiza sentymentu, tłumaczenie |
| **generowanie** | stwórz nową treść | tekst, obraz, kod |

## Szanse i zagrożenia

| Szanse | Zagrożenia i wyzwania |
|---|---|
| automatyzacja żmudnych zadań | **stronniczość (bias)** — model powiela uprzedzenia z danych |
| szybsza i dokładniejsza diagnostyka | **halucynacje** — przekonujące, ale nieprawdziwe odpowiedzi modeli językowych |
| personalizacja usług | **prywatność** — gromadzenie danych osobowych |
| nowe narzędzia twórcze i edukacyjne | **deepfake** i dezinformacja |
| pomoc osobom z niepełnosprawnościami (opis obrazów, mowa) | wpływ na rynek pracy |
| | **brak wyjaśnialności** — trudno powiedzieć, dlaczego model zdecydował |
| | zużycie energii przy trenowaniu dużych modeli |

**Odpowiedzialna AI**: sprawiedliwość, przejrzystość, prywatność, bezpieczeństwo, nadzór człowieka. W Unii Europejskiej obowiązuje **AI Act** — regulacja dzieląca systemy AI według **poziomu ryzyka** (niedopuszczalne, wysokie, ograniczone, minimalne) z odpowiednimi obowiązkami. Dane osobowe w projektach AI chroni też **RODO**.

## AI w pracy programisty — dobre praktyki

- traktuj odpowiedzi asystentów AI jak **propozycję**, którą trzeba **sprawdzić** (testy, dokumentacja),
- nie wklejaj do zewnętrznych narzędzi **danych poufnych** i kodu firmy bez zgody,
- rozumiej kod, który wstawiasz do projektu — odpowiadasz za niego ty,
- zwracaj uwagę na licencje i zasady pracodawcy/szkoły.

## Na egzaminie

- AI ⊃ uczenie maszynowe ⊃ uczenie głębokie; AI generatywna tworzy nowe treści.
- AI wąska (dzisiejsza) a ogólna (hipotetyczna).
- Zadania: klasyfikacja, regresja, grupowanie, wykrywanie anomalii, rekomendacje.
- Zastosowania: rekomendacje, wykrywanie oszustw, konserwacja predykcyjna, medycyna, rozpoznawanie obrazów i mowy.
- Zagrożenia: stronniczość, halucynacje, prywatność, deepfake; regulacje: AI Act, RODO.

## Sprawdź się

1. Czym różni się uczenie maszynowe od klasycznego programowania opartego na regułach?
2. Podaj po jednym przykładzie zadania klasyfikacji i regresji.
3. Czym jest stronniczość (bias) modelu i skąd się bierze?
4. Wymień trzy zastosowania AI w handlu internetowym.
5. Co oznacza, że dzisiejsza AI jest „wąska”?

**Odpowiedzi:** 1. W klasycznym programowaniu człowiek pisze reguły, a w uczeniu maszynowym algorytm sam wyznacza zależności na podstawie przykładów (danych). 2. Klasyfikacja: rozpoznanie, czy e-mail to spam; regresja: przewidywanie ceny mieszkania. 3. To systematyczne błędy lub niesprawiedliwe decyzje modelu wobec pewnych grup — zwykle wynikają z niereprezentatywnych lub uprzedzonych danych treningowych. 4. Np. rekomendacje produktów, wykrywanie oszustw płatniczych, prognozowanie popytu (także czatbot obsługi klienta, dynamiczne ceny). 5. Że systemy są wyspecjalizowane w konkretnych zadaniach i nie mają ogólnej, ludzkiej inteligencji przenoszącej się na dowolne problemy.$t0$),
  ($t0$ai-matplotlib$t0$, $t0$**W skrócie:** **matplotlib** to podstawowa biblioteka wykresów w Pythonie (moduł `matplotlib.pyplot`, alias `plt`). Tworzy wykresy **liniowe**, **słupkowe**, **punktowe (rozrzutu)**, **histogramy**, **kołowe**, **pudełkowe** i wiele innych, z tytułami, opisami osi, legendą i siatką, a wynik można wyświetlić lub zapisać do pliku (PNG, SVG, PDF). Wizualizacja to kluczowy etap **eksploracji danych** — pozwala zobaczyć rozkłady, trendy, zależności, wartości odstające i ocenić wyniki modelu (np. krzywe uczenia, macierz pomyłek).

```python
import matplotlib.pyplot as plt
```

## Pierwszy wykres

```python
miesiace = ["sty", "lut", "mar", "kwi", "maj", "cze"]
sprzedaz = [120, 135, 160, 150, 190, 210]

plt.figure(figsize=(8, 4))                         # rozmiar w calach
plt.plot(miesiace, sprzedaz, marker="o", color="tab:blue", linestyle="-", label="2026")
plt.title("Sprzedaż w pierwszym półroczu")
plt.xlabel("Miesiąc")
plt.ylabel("Liczba sztuk")
plt.grid(True, alpha=0.3)
plt.legend()
plt.tight_layout()                                 # dopasowanie marginesów
plt.savefig("sprzedaz.png", dpi=150)               # zapis — PRZED show()
plt.show()
```

W Jupyterze wykres wyświetla się pod komórką; w skrypcie — w oknie po `plt.show()`.

## Rodzaje wykresów — kiedy który

| Wykres | Funkcja | Kiedy używać |
|---|---|---|
| **liniowy** | `plt.plot(x, y)` | zmiany w czasie, trendy, krzywe uczenia |
| **słupkowy** | `plt.bar(kategorie, wartosci)`, poziomy `plt.barh` | porównanie kategorii |
| **punktowy (rozrzutu)** | `plt.scatter(x, y)` | zależność dwóch zmiennych, skupiska, klasy |
| **histogram** | `plt.hist(dane, bins=20)` | **rozkład** jednej zmiennej liczbowej |
| **kołowy** | `plt.pie(wartosci, labels=...)` | udział części w całości (mało kategorii) |
| **pudełkowy** | `plt.boxplot(dane)` | mediana, kwartyle, wartości odstające, porównanie grup |
| **obraz / mapa ciepła** | `plt.imshow(macierz)` | obrazy, macierz pomyłek, korelacje |
| **warstwowy / skumulowany** | `plt.stackplot`, `bar(..., bottom=...)` | składowe w czasie |

### Przykłady

```python
import numpy as np

# słupkowy
klasy = ["3a", "3b", "4a"]
srednie = [4.2, 3.9, 4.5]
plt.bar(klasy, srednie, color=["#4C72B0", "#55A868", "#C44E52"])
for i, v in enumerate(srednie):
    plt.text(i, v + 0.05, f"{v:.1f}", ha="center")      # etykiety nad słupkami
plt.ylim(0, 5)
plt.title("Średnia ocen w klasach")
plt.show()

# histogram
wzrost = np.random.default_rng(1).normal(172, 8, 500)
plt.hist(wzrost, bins=25, edgecolor="black")
plt.axvline(wzrost.mean(), color="red", linestyle="--", label="średnia")
plt.legend(); plt.show()

# punktowy z kolorem według klasy
x = np.random.default_rng(2).normal(size=100)
y = 2 * x + np.random.default_rng(3).normal(size=100)
klasa = (y > 0).astype(int)
plt.scatter(x, y, c=klasa, cmap="coolwarm", alpha=0.7)
plt.colorbar(label="klasa")
plt.show()

# kołowy
plt.pie([45, 30, 25], labels=["Android", "iOS", "inne"], autopct="%1.0f%%", startangle=90)
plt.axis("equal"); plt.show()

# pudełkowy — porównanie grup
plt.boxplot([oceny_3a, oceny_4a], tick_labels=["3a", "4a"])   # w starszych wersjach: labels=
plt.show()
```

## Kilka wykresów — subplots (styl obiektowy)

Zalecany sposób przy bardziej złożonych rysunkach: obiekty **Figure** (cały rysunek) i **Axes** (pojedynczy wykres).

```python
fig, axs = plt.subplots(1, 2, figsize=(10, 4))     # 1 wiersz, 2 kolumny

axs[0].plot(epoki, strata_trening, label="trening")
axs[0].plot(epoki, strata_walidacja, label="walidacja")
axs[0].set_title("Strata")
axs[0].set_xlabel("epoka")
axs[0].legend()

axs[1].plot(epoki, dokladnosc)
axs[1].set_title("Dokładność")
axs[1].set_ylim(0, 1)

fig.suptitle("Krzywe uczenia modelu")
fig.tight_layout()
fig.savefig("krzywe.png")
plt.show()
```

W stylu obiektowym metody mają przedrostek `set_`: `ax.set_title`, `ax.set_xlabel`, `ax.set_ylim`.

**Krzywe uczenia** pokazują przeuczenie: strata treningowa maleje, a walidacyjna zaczyna rosnąć.

## Formatowanie

| Element | Kod |
|---|---|
| kolor | `color="red"`, `"#1f77b4"`, `"tab:orange"` |
| styl linii | `linestyle="--"` (przerywana), `":"`, `"-."` |
| znaczniki | `marker="o"`, `"s"`, `"^"`, `"x"` |
| przezroczystość | `alpha=0.5` |
| zakres osi | `plt.xlim(0, 10)`, `plt.ylim(...)` |
| skala logarytmiczna | `plt.yscale("log")` |
| obrót etykiet | `plt.xticks(rotation=45)` |
| adnotacja | `plt.annotate("maksimum", xy=(5, 210), xytext=(3, 220), arrowprops=dict(arrowstyle="->"))` |
| styl globalny | `plt.style.use("ggplot")`, `"seaborn-v0_8"` |

Polskie znaki działają w tytułach i etykietach (UTF-8); przy problemach — zmiana czcionki `plt.rcParams["font.family"] = "DejaVu Sans"`.

## Wykresy z pandas

```python
df.groupby("klasa")["srednia"].mean().plot(kind="bar", title="Średnie w klasach")
df["wiek"].plot(kind="hist", bins=10)
df.plot(x="data", y="sprzedaz", kind="line")
plt.show()
```

**seaborn** (`import seaborn as sns`) — nakładka na matplotlib z ładniejszymi domyślnymi stylami i wykresami statystycznymi: `sns.histplot`, `sns.boxplot`, `sns.scatterplot(hue=...)`, `sns.heatmap(df.corr(), annot=True)`, `sns.pairplot`.

## Wizualizacja w uczeniu maszynowym

```python
# macierz pomyłek
from sklearn.metrics import ConfusionMatrixDisplay
ConfusionMatrixDisplay.from_predictions(y_test, y_pred, display_labels=["zdrowy", "chory"])
plt.show()

# obraz z danych (np. cyfra 8x8)
plt.imshow(obraz_cyfry, cmap="gray")
plt.axis("off")
plt.title(f"Etykieta: {etykieta}")
plt.show()

# mapa korelacji cech
plt.imshow(df.corr(numeric_only=True), cmap="coolwarm", vmin=-1, vmax=1)
plt.colorbar()
```

## Dobre praktyki wizualizacji

- **tytuł** i **opisy osi z jednostkami** („Cena [zł]”),
- **legenda**, gdy jest kilka serii,
- dobór typu wykresu do pytania (trend → liniowy, porównanie → słupkowy, rozkład → histogram, zależność → punktowy),
- oś Y słupków **od zera** (inaczej różnice wyglądają na większe),
- ograniczona liczba kolorów; palety przyjazne osobom z zaburzeniami widzenia barw,
- unikaj wykresów 3D i przeładowanych wykresów kołowych (wiele małych wycinków).

## Na egzaminie

- `import matplotlib.pyplot as plt`; `plot` (linia), `bar` (słupki), `scatter` (punkty), `hist` (rozkład), `pie`, `boxplot`, `imshow`.
- Opis: `title`, `xlabel`, `ylabel`, `legend` (z `label=`), `grid`.
- `savefig` przed `show`; `figsize`, `dpi`.
- Wiele wykresów: `fig, axs = plt.subplots(w, k)`, metody `ax.set_...`.
- Dobór wykresu do danych; krzywe uczenia i macierz pomyłek w ocenie modeli.

## Sprawdź się

1. Jaki wykres wybierzesz, by pokazać rozkład wzrostu 500 uczniów?
2. Jak dodać legendę do wykresu z dwiema liniami?
3. Dlaczego `plt.savefig()` wywołuje się przed `plt.show()`?
4. Zapisz kod tworzący rysunek z dwoma wykresami jeden pod drugim.
5. Co mogą pokazać krzywe straty treningowej i walidacyjnej?

**Odpowiedzi:** 1. Histogram (`plt.hist`). 2. Podać `label="..."` w każdym `plt.plot(...)` i wywołać `plt.legend()`. 3. Bo po `show()` rysunek bywa zamykany/czyszczony i zapis dałby pusty plik. 4. `fig, axs = plt.subplots(2, 1)` i rysowanie na `axs[0]` oraz `axs[1]`. 5. Przebieg uczenia: czy model się uczy (strata maleje) i czy dochodzi do przeuczenia (strata walidacyjna rośnie, gdy treningowa dalej spada).$t0$),
  ($t0$ai-nlp$t0$, $t0$**W skrócie:** **przetwarzanie języka naturalnego (NLP, Natural Language Processing)** to dziedzina AI, w której komputery analizują, rozumieją i generują ludzki język — tekst i mowę. Typowy przebieg: **przygotowanie tekstu** (tokenizacja, małe litery, usuwanie słów nieistotnych, lematyzacja) → **reprezentacja liczbowa** (worek słów, **TF-IDF**, **osadzenia słów / embeddings**) → **model** (klasyfikator, sieć neuronowa, **transformer**). Zadania NLP to m.in. **analiza sentymentu**, klasyfikacja tekstu (spam), rozpoznawanie nazw własnych, **tłumaczenie maszynowe**, streszczanie, odpowiadanie na pytania, **czatboty**, rozpoznawanie i synteza mowy. Dzisiejsze **duże modele językowe (LLM)** to transformery trenowane na ogromnych zbiorach tekstów.

## Zadania NLP

| Zadanie | Przykład |
|---|---|
| **klasyfikacja tekstu** | spam / nie spam, kategoria zgłoszenia, temat artykułu |
| **analiza sentymentu** | czy opinia jest pozytywna, negatywna, neutralna |
| **rozpoznawanie nazw własnych (NER)** | wyszukanie osób, firm, miejsc, dat w tekście |
| **tłumaczenie maszynowe** | polski → angielski |
| **streszczanie** | skrócenie długiego dokumentu |
| **odpowiadanie na pytania** | odpowiedź na podstawie dokumentu |
| **czatboty i asystenci** | obsługa klienta, pomoc techniczna |
| **wyszukiwanie semantyczne** | wyniki według znaczenia, a nie tylko słów kluczowych |
| **rozpoznawanie mowy (ASR)** | mowa → tekst (napisy, dyktowanie) |
| **synteza mowy (TTS)** | tekst → mowa (czytniki, asystenci głosowi) |
| **generowanie tekstu** | podpowiedzi, odpowiedzi, kod |

## Dlaczego język jest trudny

- **wieloznaczność**: „zamek” (budowla, w drzwiach, błyskawiczny), „Widziałem człowieka z lornetką”,
- **odmiana** — w polskim jedno słowo ma wiele form (kot, kota, kotu, kotem, kotów…),
- **kontekst, ironia, sarkazm** („No świetnie, znowu nie działa”),
- literówki, skróty, emotikony, język potoczny,
- zmienność języka w czasie i między dziedzinami.

## Przygotowanie tekstu

| Krok | Opis | Przykład |
|---|---|---|
| **normalizacja** | małe litery, usunięcie znaków specjalnych, ujednolicenie | „Super!!!” → „super” |
| **tokenizacja** | podział na jednostki (słowa, zdania, części słów) | „Ala ma kota.” → [„Ala”, „ma”, „kota”, „.”] |
| **usuwanie stop words** | pominięcie częstych, mało znaczących słów | „i”, „w”, „na”, „jest”, „się” |
| **stemming** | obcięcie końcówek do rdzenia (prosto, mechanicznie) | „programowanie”, „programista” → „program” |
| **lematyzacja** | sprowadzenie do formy słownikowej (z analizą gramatyczną) | „kotami” → „kot”, „byłem” → „być” |
| **n-gramy** | ciągi n kolejnych słów | „nie polecam” (2-gram) — ważne dla sentymentu |

W językach fleksyjnych jak polski **lematyzacja** jest szczególnie ważna (narzędzia: spaCy z modelem polskim, Morfeusz, Stanza).

```python
import re
tekst = "Produkt jest ŚWIETNY, ale dostawa trwała 5 dni!!!"
tekst = tekst.lower()
tekst = re.sub(r"[^a-ząćęłńóśźż\s]", "", tekst)
tokeny = tekst.split()
stop = {"jest", "ale", "i", "w", "na", "się"}
tokeny = [t for t in tokeny if t not in stop]
print(tokeny)          # ['produkt', 'świetny', 'dostawa', 'trwała', 'dni']
```

## Reprezentacja tekstu liczbami

Modele operują na liczbach, więc tekst trzeba **zwektoryzować**.

### Worek słów (Bag of Words)

Słownik wszystkich słów; dokument = wektor liczby wystąpień każdego słowa. Pomija kolejność słów.

| | dobry | zły | produkt | polecam | nie |
|---|---|---|---|---|---|
| „dobry produkt polecam” | 1 | 0 | 1 | 1 | 0 |
| „zły produkt nie polecam” | 0 | 1 | 1 | 1 | 1 |

### TF-IDF

Waży słowa: **TF** (jak często słowo występuje w dokumencie) × **IDF** (jak rzadkie jest w całym zbiorze). Słowa częste wszędzie („produkt”) dostają niską wagę, charakterystyczne („rewelacyjny”) — wysoką.

### Osadzenia słów (word embeddings)

Każde słowo (lub fragment tekstu) to **gęsty wektor** (np. 300 liczb) wyuczony tak, że **słowa o podobnym znaczeniu mają podobne wektory**: „król” − „mężczyzna” + „kobieta” ≈ „królowa”. Metody: Word2Vec, GloVe, fastText, a współcześnie **osadzenia kontekstowe** z transformerów — ten sam wyraz („zamek”) ma inny wektor zależnie od zdania. Osadzenia całych zdań służą do **wyszukiwania semantycznego** (podobieństwo kosinusowe wektorów).

## Klasyfikacja tekstu — przykład (analiza sentymentu)

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report

opinie = ["Świetny produkt, polecam", "Fatalna jakość, nie polecam",
          "Szybka dostawa i dobra cena", "Zepsuł się po tygodniu", ...]
etykiety = [1, 0, 1, 0, ...]          # 1 = pozytywna, 0 = negatywna

X_tr, X_te, y_tr, y_te = train_test_split(opinie, etykiety, test_size=0.2, random_state=42)
model = make_pipeline(TfidfVectorizer(ngram_range=(1, 2), lowercase=True),
                      LogisticRegression(max_iter=1000))
model.fit(X_tr, y_tr)
print(classification_report(y_te, model.predict(X_te)))
print(model.predict(["Bardzo dobry, ale drogi"]))
```

`ngram_range=(1, 2)` uwzględnia pary słów — dzięki temu „nie polecam” różni się od „polecam”.

## Modele językowe i transformery

| Etap rozwoju | Idea |
|---|---|
| reguły, słowniki | ręcznie zapisane wzorce gramatyczne |
| modele statystyczne (n-gramy) | prawdopodobieństwo następnego słowa na podstawie poprzednich |
| sieci rekurencyjne (RNN, LSTM) | przetwarzanie tekstu słowo po słowie z „pamięcią” |
| **transformer** (2017) | mechanizm **uwagi (attention)** — każde słowo „patrzy” na wszystkie inne w zdaniu; równoległe przetwarzanie |
| **duże modele językowe (LLM)** | transformery z miliardami parametrów trenowane na ogromnych zbiorach tekstów; generują tekst, odpowiadają, tłumaczą, piszą kod |

Dwa główne typy transformerów: **koder** (rozumienie tekstu — klasyfikacja, NER; np. BERT, a dla polskiego HerBERT) i **dekoder** (generowanie tekstu — modele generatywne). Model generatywny przewiduje **następny token** (fragment słowa) na podstawie dotychczasowego tekstu.

```python
# Hugging Face Transformers — gotowy model sentymentu
from transformers import pipeline
analiza = pipeline("sentiment-analysis",
                   model="nlptown/bert-base-multilingual-uncased-sentiment")
print(analiza("Obsługa była bardzo miła, polecam!"))
```

**Ograniczenia LLM**: **halucynacje** (pewne siebie, nieprawdziwe odpowiedzi), wiedza ograniczona datą danych treningowych, stronniczość, wrażliwość na sformułowanie polecenia (**prompt**). Techniki: **RAG** (dołączanie do zapytania fragmentów z własnej bazy dokumentów), weryfikacja źródeł, nadzór człowieka.

## Narzędzia NLP w Pythonie

| Biblioteka | Zastosowanie |
|---|---|
| **NLTK** | nauka i klasyczne NLP: tokenizacja, stemming, korpusy |
| **spaCy** | szybkie przetwarzanie produkcyjne: tokenizacja, lematyzacja, NER, modele dla języka polskiego |
| **scikit-learn** | wektoryzacja (CountVectorizer, TF-IDF) i klasyfikatory |
| **Hugging Face Transformers** | tysiące gotowych modeli transformerowych |
| **gensim** | Word2Vec, modele tematów |
| **OpenVINO** | szybkie wnioskowanie modeli językowych na sprzęcie Intela |

## Mowa

- **ASR (automatyczne rozpoznawanie mowy)**: dźwięk → spektrogram → model → tekst (np. Whisper),
- **TTS (synteza mowy)**: tekst → mowa,
- asystent głosowy = ASR + NLP (zrozumienie intencji) + odpowiedź + TTS.

## Etyka

- teksty mogą zawierać **dane osobowe** — anonimizacja (NER pomaga wykryć nazwiska, adresy),
- modele przejmują **stereotypy** z danych treningowych,
- generowane treści mogą wprowadzać w błąd — oznaczanie treści generowanych, weryfikacja faktów,
- prawa autorskie do tekstów użytych w treningu.

## Na egzaminie

- NLP: analiza i generowanie języka naturalnego (tekst, mowa).
- Przygotowanie: tokenizacja, małe litery, stop words, stemming/lematyzacja, n-gramy.
- Reprezentacja: worek słów, **TF-IDF**, **osadzenia (embeddings)** — podobne znaczenie = podobne wektory.
- Zadania: sentyment, klasyfikacja, NER, tłumaczenie, streszczanie, czatboty, ASR/TTS.
- Transformer (mechanizm uwagi) → duże modele językowe; ryzyko halucynacji.

## Sprawdź się

1. Czym różni się stemming od lematyzacji?
2. Dlaczego w analizie sentymentu warto uwzględniać 2-gramy?
3. Jaką wagę w TF-IDF dostanie słowo występujące we wszystkich dokumentach zbioru i dlaczego?
4. Co oznacza, że osadzenia słów „król” i „królowa” są do siebie podobne?
5. Czym są halucynacje modeli językowych i jak ograniczać ich skutki?

**Odpowiedzi:** 1. Stemming mechanicznie obcina końcówki do rdzenia (może dać formę nieistniejącą), lematyzacja sprowadza słowo do poprawnej formy słownikowej na podstawie analizy gramatycznej. 2. Bo pary słów zmieniają znaczenie — „nie polecam” ma przeciwny sentyment niż samo „polecam”. 3. Niską — IDF jest bliski zeru, bo słowo nie odróżnia dokumentów od siebie. 4. Że ich wektory leżą blisko siebie w przestrzeni osadzeń (duże podobieństwo kosinusowe), bo słowa występują w podobnych kontekstach i mają zbliżone znaczenie. 5. To przekonująco brzmiące, ale nieprawdziwe odpowiedzi; ogranicza się je weryfikacją źródeł, dostarczaniem modelowi wiarygodnych dokumentów (RAG) i nadzorem człowieka.$t0$),
  ($t0$ai-numpy$t0$, $t0$**W skrócie:** **NumPy** to podstawowa biblioteka obliczeń numerycznych w Pythonie. Jej sercem jest **`ndarray`** — wielowymiarowa tablica elementów **jednego typu**, przechowywana w pamięci w zwartym bloku i przetwarzana przez zoptymalizowany kod w C. Dzięki **operacjom wektorowym** (działanie na całej tablicy naraz, bez pętli) i **broadcastingowi** obliczenia są dziesiątki razy szybsze niż na listach Pythona. Na tablicach NumPy opierają się pandas, scikit-learn, OpenCV (obraz to tablica pikseli) i biblioteki sieci neuronowych.

```python
import numpy as np            # konwencjonalny alias
```

## Tworzenie tablic

```python
a = np.array([1, 2, 3, 4])                 # z listy
m = np.array([[1, 2, 3], [4, 5, 6]])       # 2D: 2 wiersze, 3 kolumny

np.zeros((3, 4))                           # same zera
np.ones(5)                                 # same jedynki
np.full((2, 2), 7)                         # wypełniona wartością
np.eye(3)                                  # macierz jednostkowa
np.arange(0, 10, 2)                        # [0 2 4 6 8] — jak range
np.linspace(0, 1, 5)                       # [0. 0.25 0.5 0.75 1.] — 5 równych kroków
np.random.default_rng(42).integers(1, 7, size=10)   # 10 rzutów kostką
np.random.default_rng(42).normal(0, 1, size=(3, 3))  # rozkład normalny
```

## Właściwości tablicy

| Atrybut | Znaczenie | Dla `m` powyżej |
|---|---|---|
| `ndim` | liczba wymiarów | 2 |
| `shape` | kształt (wymiary) | `(2, 3)` |
| `size` | liczba elementów | 6 |
| `dtype` | typ elementów | `int64` |

Typy: `int32`, `int64`, `float32`, `float64`, `bool`, `uint8` (obrazy: 0–255). Zmiana typu: `a.astype(np.float32)`.

## Indeksowanie i wycinki

```python
a = np.array([10, 20, 30, 40, 50])
a[0], a[-1]              # 10, 50
a[1:4]                   # [20 30 40]
a[::-1]                  # odwrócenie

m = np.arange(1, 13).reshape(3, 4)
# [[ 1  2  3  4]
#  [ 5  6  7  8]
#  [ 9 10 11 12]]
m[1, 2]                  # 7 — wiersz 1, kolumna 2
m[0]                     # pierwszy wiersz
m[:, 1]                  # druga kolumna: [ 2  6 10]
m[0:2, 1:3]              # fragment 2x2: [[2 3] [6 7]]
```

**Indeksowanie logiczne (maska)** — filtrowanie bez pętli:

```python
oceny = np.array([5, 2, 4, 1, 6, 3])
oceny[oceny >= 4]                  # [5 4 6]
oceny[(oceny > 1) & (oceny < 5)]   # [2 4 3] — & | ~ zamiast and or not, nawiasy obowiązkowe
oceny[oceny == 1] = 0              # podmiana wartości
np.where(oceny >= 3, "zal", "niezal")
```

Uwaga: wycinek to **widok** (view) na te same dane — zmiana wycinka zmienia oryginał. Niezależna kopia: `a[1:3].copy()`.

## Operacje wektorowe

```python
a = np.array([1, 2, 3])
b = np.array([10, 20, 30])

a + b        # [11 22 33] — element po elemencie
a * b        # [10 40 90]
a ** 2       # [1 4 9]
a * 10       # [10 20 30]
np.sqrt(a), np.exp(a), np.log(b), np.sin(a)
a > 1        # [False  True  True]
```

Porównanie z listą Pythona:

```python
lista = [1, 2, 3]
lista * 2            # [1, 2, 3, 1, 2, 3] — powielenie listy!
np.array(lista) * 2  # [2 4 6] — mnożenie elementów
```

Szybkość: dla miliona elementów operacja wektorowa NumPy jest zwykle **kilkadziesiąt razy szybsza** niż pętla `for` w Pythonie.

## Broadcasting

Operacje na tablicach o **różnych kształtach**: mniejsza tablica jest „rozciągana” do kształtu większej, jeśli wymiary są zgodne (równe albo jeden z nich wynosi 1).

```python
m = np.array([[1, 2, 3],
              [4, 5, 6]])
m + 10                         # 10 dodane do każdego elementu
m + np.array([100, 200, 300])  # wektor dodany do każdego wiersza
m - m.mean(axis=0)             # wyśrodkowanie kolumn (odjęcie średniej kolumny)
```

## Agregacje i osie

```python
m = np.array([[1, 2, 3],
              [4, 5, 6]])
m.sum()            # 21 — wszystko
m.sum(axis=0)      # [5 7 9] — wzdłuż wierszy (wynik dla każdej KOLUMNY)
m.sum(axis=1)      # [ 6 15] — wzdłuż kolumn (wynik dla każdego WIERSZA)
m.mean(), m.std(), m.min(), m.max()
m.argmax()         # indeks największego (w spłaszczonej tablicy)
np.median(m), np.percentile(m, 90)
np.unique(np.array([3, 1, 3, 2]), return_counts=True)   # wartości i liczności
np.sort(a), np.argsort(a)                                # posortowane / indeksy sortowania
np.cumsum(a)                                             # sumy skumulowane
```

`axis=0` — operacja „w dół” (po wierszach, wynik na kolumnę), `axis=1` — „w poprzek” (po kolumnach, wynik na wiersz).

## Zmiana kształtu i łączenie

```python
a = np.arange(12)
a.reshape(3, 4)          # 3x4 (liczba elementów musi się zgadzać)
a.reshape(-1, 2)         # -1 = wylicz automatycznie → 6x2
m.T                      # transpozycja
m.flatten()              # spłaszczenie do 1D
np.concatenate([a, b])   # łączenie
np.vstack([w1, w2])      # pionowo (wiersze)
np.hstack([k1, k2])      # poziomo
x[:, np.newaxis]         # dodanie wymiaru (wektor → kolumna)
```

## Algebra liniowa

```python
A = np.array([[1, 2], [3, 4]])
B = np.array([[5, 6], [7, 8]])
A @ B                    # mnożenie macierzy (to samo: np.dot(A, B))
A * B                    # mnożenie ELEMENT PO ELEMENCIE — to co innego!
np.linalg.inv(A)         # odwrotność
np.linalg.det(A)         # wyznacznik
np.linalg.solve(A, np.array([5, 11]))   # układ równań Ax = b
```

Mnożenie macierzy to podstawowa operacja sieci neuronowych: wyjście warstwy = f(**X @ W + b**).

## NumPy w AI — przykłady

```python
# obraz w odcieniach szarości = tablica 2D, kolorowy = 3D (wysokość, szerokość, kanały)
obraz = np.zeros((100, 200, 3), dtype=np.uint8)
obraz[:, :100] = [255, 0, 0]          # lewa połowa czerwona (w OpenCV kolejność BGR!)

# normalizacja danych do zakresu 0–1 (min–max)
X = np.array([[150, 50], [180, 80], [165, 65]], dtype=float)
X_norm = (X - X.min(axis=0)) / (X.max(axis=0) - X.min(axis=0))

# standaryzacja (średnia 0, odchylenie 1)
X_std = (X - X.mean(axis=0)) / X.std(axis=0)

# perceptron dla wielu przykładów naraz
w = np.array([0.4, -0.2]); b = 0.1
y = (X_std @ w + b >= 0).astype(int)

# dokładność klasyfikacji
y_true = np.array([1, 0, 1, 1]); y_pred = np.array([1, 0, 0, 1])
dokladnosc = (y_true == y_pred).mean()    # 0.75
```

## Zapis i odczyt

```python
np.save("dane.npy", m);  m2 = np.load("dane.npy")
np.savetxt("dane.csv", m, delimiter=",", fmt="%d")
np.loadtxt("dane.csv", delimiter=",")
```

## Na egzaminie

- `ndarray` — tablica jednego typu; `shape`, `ndim`, `dtype`, `size`.
- Tworzenie: `np.array`, `zeros`, `ones`, `arange`, `linspace`, `reshape`.
- Operacje wektorowe bez pętli; maski logiczne `a[a > 0]` (operatory `&`, `|`).
- `axis=0` — wynik dla każdej kolumny, `axis=1` — dla każdego wiersza.
- `@` — mnożenie macierzy, `*` — element po elemencie; broadcasting.

## Sprawdź się

1. Jaki kształt ma `np.arange(12).reshape(3, -1)`?
2. Co zwróci `np.array([[1, 2], [3, 4]]).sum(axis=0)`?
3. Jak wybrać z tablicy `t` wszystkie wartości większe od 10 i mniejsze od 20?
4. Czym różni się `A * B` od `A @ B` dla macierzy 2×2?
5. Dlaczego operacje NumPy są szybsze od pętli po liście Pythona?

**Odpowiedzi:** 1. `(3, 4)`. 2. `[4 6]` (sumy kolumn). 3. `t[(t > 10) & (t < 20)]`. 4. `A * B` mnoży odpowiadające sobie elementy, `A @ B` wykonuje mnożenie macierzowe (wiersz × kolumna). 5. Tablice mają jeden typ i zwartą pamięć, a operacje wykonuje skompilowany, zoptymalizowany kod w C na całej tablicy naraz — bez interpretowania pętli element po elemencie.$t0$),
  ($t0$ai-obrazy$t0$, $t0$**W skrócie:** dla komputera obraz cyfrowy to **tablica liczb**: siatka **pikseli**, w której każdy piksel ma wartość jasności (obraz w **odcieniach szarości** — tablica 2D, wartości 0–255) albo trzy składowe koloru (obraz kolorowy — tablica 3D: wysokość × szerokość × 3 kanały). **OpenCV** (`cv2`) to najpopularniejsza biblioteka przetwarzania obrazów: wczytuje obrazy i wideo (także z kamery), zmienia rozmiar i kolory, filtruje (rozmycie, wyostrzanie), wykrywa **krawędzie** i **kontury**, progowanie, a także uruchamia gotowe modele sieci neuronowych. Uwaga: OpenCV przechowuje kolory w kolejności **BGR**, a nie RGB.

## Obraz jako dane

```text
Obraz szary 4x4                  Obraz kolorowy: każdy piksel = [B, G, R]
[[  0  50 100 150]               piksel[0, 0] = [255, 0, 0]  → niebieski (w OpenCV)
 [ 30  80 130 180]
 [ 60 110 160 210]               rozmiar 1920x1080 → tablica (1080, 1920, 3)
 [ 90 140 190 255]]              = ponad 6 mln liczb
```

| Pojęcie | Znaczenie |
|---|---|
| **piksel** | najmniejszy element obrazu |
| **rozdzielczość** | liczba pikseli: szerokość × wysokość |
| **kanał** | składowa koloru (R, G, B) lub przezroczystości (A) |
| **głębia** | bity na kanał — zwykle 8 (0–255, typ `uint8`) |
| **(wiersz, kolumna)** | indeksowanie tablicy: `obraz[y, x]` — najpierw **wysokość** (y), potem szerokość (x) |
| **przestrzeń barw** | RGB/BGR, skala szarości, **HSV** (barwa, nasycenie, jasność — wygodna do wykrywania kolorów) |

## Podstawy OpenCV

```bash
pip install opencv-python
```

```python
import cv2
import numpy as np

img = cv2.imread("kot.jpg")                   # wczytanie (BGR); None, gdy plik nie istnieje
print(img.shape, img.dtype)                   # np. (480, 640, 3) uint8
h, w = img.shape[:2]

cv2.imshow("Podgląd", img)                    # okno (w skrypcie)
cv2.waitKey(0)                                # czekaj na klawisz
cv2.destroyAllWindows()

cv2.imwrite("kopia.png", img)                 # zapis

szary = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)         # do skali szarości
rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)            # do RGB (np. dla matplotlib)
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
```

W Jupyterze/Colab zamiast `imshow` używa się matplotlib (`plt.imshow(rgb)`) — pamiętając o konwersji BGR → RGB, inaczej kolory czerwony i niebieski się zamienią.

## Operacje geometryczne

```python
mniejszy = cv2.resize(img, (320, 240))                  # (szerokość, wysokość)!
mniejszy2 = cv2.resize(img, None, fx=0.5, fy=0.5)
wycinek = img[100:300, 200:400]                         # kadrowanie = wycinek tablicy [y1:y2, x1:x2]
odbity = cv2.flip(img, 1)                               # lustro poziome
obrocony = cv2.rotate(img, cv2.ROTATE_90_CLOCKWISE)
M = cv2.getRotationMatrix2D((w / 2, h / 2), 30, 1.0)    # obrót o 30° wokół środka
obrot30 = cv2.warpAffine(img, M, (w, h))
```

## Rysowanie i tekst

```python
cv2.rectangle(img, (50, 50), (200, 150), (0, 255, 0), 2)        # prostokąt (zielony w BGR), grubość 2
cv2.circle(img, (300, 200), 40, (0, 0, 255), -1)                # wypełnione koło (czerwone)
cv2.line(img, (0, 0), (w, h), (255, 0, 0), 3)
cv2.putText(img, "Kot 0.97", (50, 40), cv2.FONT_HERSHEY_SIMPLEX, 1, (255, 255, 255), 2)
```

Tak rysuje się **ramki wykrytych obiektów** z etykietą i pewnością.

## Operacje na pikselach — jasność, kontrast, progowanie

```python
jasniejszy = cv2.convertScaleAbs(img, alpha=1.2, beta=30)   # kontrast ×1.2, jasność +30
negatyw = 255 - img

# progowanie — obraz binarny (czarno-biały)
_, binarny = cv2.threshold(szary, 127, 255, cv2.THRESH_BINARY)
_, otsu = cv2.threshold(szary, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)   # próg automatyczny
adapt = cv2.adaptiveThreshold(szary, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C,
                              cv2.THRESH_BINARY, 11, 2)                        # przy nierównym oświetleniu

# histogram i wyrównanie histogramu (poprawa kontrastu)
hist = cv2.calcHist([szary], [0], None, [256], [0, 256])
wyrownany = cv2.equalizeHist(szary)
```

## Filtrowanie (splot z jądrem)

Filtr przesuwa małe **jądro** (np. 3×3) po obrazie i dla każdego piksela liczy nową wartość z sąsiedztwa — to ta sama operacja (**splot, konwolucja**), na której opierają się sieci **CNN**.

| Filtr | Funkcja | Efekt |
|---|---|---|
| uśredniający | `cv2.blur(img, (5, 5))` | rozmycie |
| **Gaussa** | `cv2.GaussianBlur(img, (5, 5), 0)` | łagodne rozmycie, redukcja szumu |
| **medianowy** | `cv2.medianBlur(img, 5)` | usuwa szum typu „sól i pieprz” |
| bilateralny | `cv2.bilateralFilter(img, 9, 75, 75)` | wygładza, zachowując krawędzie |
| wyostrzający | `cv2.filter2D(img, -1, jadro)` | wyostrzenie |

```python
jadro_wyostrz = np.array([[0, -1, 0],
                          [-1, 5, -1],
                          [0, -1, 0]])
ostry = cv2.filter2D(img, -1, jadro_wyostrz)
```

![Animacja: jądro 3 na 3 przesuwa się po pikselach i z dziewięciu sąsiadów liczy jasność nowego piksela](#wizualizacja-filtr-obrazu)

## Krawędzie i kontury

```python
rozmyty = cv2.GaussianBlur(szary, (5, 5), 0)
krawedzie = cv2.Canny(rozmyty, 50, 150)          # detektor Canny'ego: dwa progi

kontury, _ = cv2.findContours(binarny, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
print("Liczba obiektów:", len(kontury))
for k in kontury:
    if cv2.contourArea(k) < 100:                 # pomiń drobne zakłócenia
        continue
    x, y, w_, h_ = cv2.boundingRect(k)
    cv2.rectangle(img, (x, y), (x + w_, y + h_), (0, 255, 0), 2)
```

Zastosowania: liczenie monet lub tabletek, pomiar elementów na taśmie, wykrywanie dokumentu na zdjęciu.

**Operacje morfologiczne** na obrazach binarnych: **erozja** (zmniejsza obiekty, usuwa drobne plamki), **dylatacja** (powiększa, wypełnia dziury), otwarcie i zamknięcie — `cv2.erode`, `cv2.dilate`, `cv2.morphologyEx`.

## Wykrywanie koloru w HSV

```python
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
dolny = np.array([100, 120, 70])      # zakres niebieskiego (H w OpenCV: 0–179)
gorny = np.array([130, 255, 255])
maska = cv2.inRange(hsv, dolny, gorny)
tylko_niebieskie = cv2.bitwise_and(img, img, mask=maska)
```

## Wideo i kamera

```python
kamera = cv2.VideoCapture(0)              # 0 = domyślna kamera; lub ścieżka do pliku wideo
while True:
    ok, klatka = kamera.read()
    if not ok:
        break
    szara = cv2.cvtColor(klatka, cv2.COLOR_BGR2GRAY)
    cv2.imshow("Kamera", szara)
    if cv2.waitKey(1) & 0xFF == ord("q"):  # zakończ klawiszem q
        break
kamera.release()
cv2.destroyAllWindows()
```

Wideo to ciąg klatek (np. 30 na sekundę) — każdą przetwarza się jak pojedynczy obraz.

## Klasyczne przetwarzanie a uczenie głębokie

| Klasyczne (OpenCV) | Uczenie głębokie (CNN) |
|---|---|
| ręcznie dobrane operacje: progi, filtry, kontury | sieć **sama uczy się** cech z danych |
| działa dobrze w kontrolowanych warunkach (stałe tło, oświetlenie) | odporne na zmiany oświetlenia, tła, kąta |
| szybkie, nie wymaga danych treningowych | wymaga danych (lub gotowego modelu) |
| łatwe do wyjaśnienia | trudniejsze do wyjaśnienia |

W praktyce OpenCV służy też do **przygotowania obrazów** dla sieci: zmiana rozmiaru do wymiarów wejścia modelu (np. 224×224), normalizacja, zamiana BGR → RGB, a funkcja `cv2.dnn.blobFromImage` przygotowuje dane dla modułu **DNN** OpenCV.

## Na egzaminie

- Obraz = tablica NumPy: szary `(h, w)`, kolorowy `(h, w, 3)`, wartości 0–255 (`uint8`).
- OpenCV: `imread`, `imshow`, `imwrite`, `cvtColor`, `resize` (szerokość, wysokość), wycinek `img[y1:y2, x1:x2]`.
- Kolejność kolorów w OpenCV: **BGR**.
- Filtry (Gauss, medianowy), progowanie (`threshold`, Otsu), krawędzie (`Canny`), kontury (`findContours`).
- Kamera: `VideoCapture(0)` i pętla po klatkach.

## Sprawdź się

1. Jaki kształt ma tablica kolorowego obrazu Full HD wczytanego przez OpenCV?
2. Dlaczego obraz wczytany przez `cv2.imread` i wyświetlony przez `plt.imshow` ma zamienione kolory?
3. Jak wyciąć z obrazu fragment od x = 100 do 300 i od y = 50 do 150?
4. Który filtr najlepiej usuwa szum typu „sól i pieprz”?
5. Do czego służy algorytm Canny'ego?

**Odpowiedzi:** 1. `(1080, 1920, 3)`. 2. OpenCV używa kolejności BGR, a matplotlib oczekuje RGB — trzeba skonwertować `cv2.cvtColor(img, cv2.COLOR_BGR2RGB)`. 3. `img[50:150, 100:300]` (najpierw wiersze y, potem kolumny x). 4. Filtr medianowy (`cv2.medianBlur`). 5. Do wykrywania krawędzi na obrazie.$t0$),
  ($t0$ai-ocena$t0$, $t0$**W skrócie:** dobry model wymaga **dobrych cech** i **właściwej oceny**. **Selekcja cech** polega na wyborze zmiennych, które naprawdę pomagają przewidywać (mniej szumu, szybszy i prostszy model, mniejsze ryzyko przeuczenia). Ocena klasyfikatora opiera się na **macierzy pomyłek** (TP, FP, TN, FN), z której liczy się: **dokładność** (ile wszystkich odpowiedzi trafnych), **precyzję** (ile z przewidzianych pozytywnych jest naprawdę pozytywnych), **czułość / recall** (ile prawdziwych pozytywnych model wykrył) i **F1** (średnia harmoniczna precyzji i czułości). Przy **niezrównoważonych klasach** sama dokładność wprowadza w błąd.

## Macierz pomyłek (klasyfikacja binarna)

Przykład: model wykrywa chorobę na 100 pacjentach (10 chorych, 90 zdrowych).

| | Przewidziano: chory (1) | Przewidziano: zdrowy (0) |
|---|---|---|
| **Naprawdę chory (1)** | **TP = 8** (prawdziwie pozytywne) | **FN = 2** (fałszywie negatywne — przeoczeni chorzy) |
| **Naprawdę zdrowy (0)** | **FP = 5** (fałszywie pozytywne — fałszywe alarmy) | **TN = 85** (prawdziwie negatywne) |

- **FP** — błąd I rodzaju (fałszywy alarm),
- **FN** — błąd II rodzaju (przeoczenie).

## Miary

| Miara | Wzór | Pytanie | Wynik w przykładzie |
|---|---|---|---|
| **dokładność (accuracy)** | (TP + TN) / wszystkie | jaki odsetek wszystkich przewidywań jest trafny? | (8 + 85) / 100 = **0,93** |
| **precyzja (precision)** | TP / (TP + FP) | z tych, których model uznał za chorych, ilu jest chorych? | 8 / 13 ≈ **0,62** |
| **czułość (recall, sensitivity, TPR)** | TP / (TP + FN) | ilu z naprawdę chorych model wykrył? | 8 / 10 = **0,80** |
| **swoistość (specificity, TNR)** | TN / (TN + FP) | ilu zdrowych model poprawnie uznał za zdrowych? | 85 / 90 ≈ **0,94** |
| **F1** | 2 · P · R / (P + R) | kompromis precyzji i czułości | 2·0,62·0,8 / 1,42 ≈ **0,70** |

### Pułapka dokładności

Model, który **zawsze** mówi „zdrowy”, ma w tym zbiorze dokładność **90%** — a nie wykrywa ani jednego chorego (czułość 0). Przy niezrównoważonych klasach (oszustwa, choroby rzadkie, awarie) patrzy się na **precyzję, czułość, F1**.

### Precyzja czy czułość — co ważniejsze?

| Sytuacja | Ważniejsza | Dlaczego |
|---|---|---|
| wykrywanie choroby (badanie przesiewowe) | **czułość** | przeoczony chory (FN) jest groźniejszy niż dodatkowe badanie |
| wykrywanie oszustw bankowych | **czułość** (przy akceptowalnej precyzji) | przeoczone oszustwo kosztuje |
| filtr spamu | **precyzja** | ważny e-mail w spamie (FP) jest gorszy niż przepuszczony spam |
| rekomendacja produktów | **precyzja** | trafne polecenia budują zaufanie |
| system zatrzymujący linię produkcyjną | zależnie od kosztów | każdy fałszywy alarm to przestój |

**Kompromis**: przesunięcie **progu decyzji** (np. z 0,5 na 0,3 prawdopodobieństwa) zwiększa czułość kosztem precyzji — i odwrotnie.

```python
proba = model.predict_proba(X_test)[:, 1]      # prawdopodobieństwo klasy 1
y_pred_03 = (proba >= 0.3).astype(int)          # niższy próg → więcej wykrytych, więcej alarmów
```

## Miary w scikit-learn

```python
from sklearn.metrics import (accuracy_score, precision_score, recall_score,
                             f1_score, confusion_matrix, classification_report,
                             roc_auc_score, ConfusionMatrixDisplay)

print(confusion_matrix(y_test, y_pred))           # [[TN FP] [FN TP]] dla etykiet 0/1
print(accuracy_score(y_test, y_pred))
print(precision_score(y_test, y_pred))
print(recall_score(y_test, y_pred))
print(f1_score(y_test, y_pred))
print(classification_report(y_test, y_pred))      # wszystko dla każdej klasy
ConfusionMatrixDisplay.from_predictions(y_test, y_pred)
```

Uwaga na układ: w sklearn **wiersze = klasy prawdziwe, kolumny = przewidziane**, a dla etykiet 0/1 pierwszy wiersz to klasa 0: `[[TN, FP], [FN, TP]]`.

Dla wielu klas miary liczy się dla każdej klasy osobno i uśrednia: `average="macro"` (zwykła średnia klas) lub `"weighted"` (ważona liczebnością).

### Krzywa ROC i AUC

**Krzywa ROC** pokazuje czułość (TPR) względem odsetka fałszywych alarmów (FPR = 1 − swoistość) dla wszystkich progów. **AUC** (pole pod krzywą): 0,5 — zgadywanie, 1,0 — model idealny. Dobra miara niezależna od wyboru progu.

## Miary regresji (dla porównania)

| Miara | Znaczenie |
|---|---|
| **MAE** | średni błąd bezwzględny (w jednostkach wyniku, np. zł) |
| **MSE / RMSE** | średni błąd kwadratowy / jego pierwiastek — mocniej karze duże błędy |
| **R²** | jaka część zmienności wyjaśniona przez model (1 — idealnie, 0 — jak średnia) |

## Selekcja cech

### Po co

- usunięcie **szumu** i cech nieistotnych → lepsza **generalizacja** (mniej przeuczenia),
- **szybszy** trening i predykcja,
- **prostszy, łatwiejszy do wyjaśnienia** model,
- mniej danych do zbierania w produkcji,
- usunięcie cech, które **nie powinny** wpływać na decyzję (dane wrażliwe — płeć, pochodzenie — ryzyko dyskryminacji) i cech „przyszłości” (wyciek danych).

### Metody

| Grupa | Opis | Przykład w sklearn |
|---|---|---|
| **filtrowe** | ocena każdej cechy niezależnie od modelu (korelacja, testy statystyczne, wariancja) | `VarianceThreshold`, `SelectKBest(f_classif / chi2 / mutual_info_classif, k=5)` |
| **opakowujące (wrapper)** | próbowanie podzbiorów cech z modelem | `RFE` (rekurencyjna eliminacja cech), `SequentialFeatureSelector` |
| **wbudowane (embedded)** | model sam ocenia ważność cech | ważność cech w lesie losowym (`feature_importances_`), regularyzacja L1 (Lasso) |

```python
from sklearn.feature_selection import SelectKBest, f_classif, RFE
from sklearn.ensemble import RandomForestClassifier
import pandas as pd

# filtrowa — 5 najlepszych cech według testu F
sel = SelectKBest(f_classif, k=5).fit(X_train, y_train)
print(X_train.columns[sel.get_support()])

# wbudowana — ważność cech w lesie losowym
las = RandomForestClassifier(random_state=42).fit(X_train, y_train)
waznosc = pd.Series(las.feature_importances_, index=X_train.columns).sort_values(ascending=False)
print(waznosc.head(10))

# opakowująca — RFE
rfe = RFE(RandomForestClassifier(random_state=42), n_features_to_select=5).fit(X_train, y_train)
print(X_train.columns[rfe.support_])
```

Dodatkowo:
- usuwa się cechy **silnie skorelowane ze sobą** (niosą tę samą informację),
- cechy o **stałej lub prawie stałej** wartości,
- **inżynieria cech** często daje więcej niż wybór modelu (np. „liczba zakupów w ostatnim miesiącu” zamiast surowej listy transakcji).

Selekcję cech wykonuje się na danych **treningowych** (najlepiej w Pipeline z walidacją krzyżową) — wybór na całości danych to wyciek informacji.

## Przeuczenie i niedouczenie

| | Wynik na treningu | Wynik na teście | Co robić |
|---|---|---|---|
| **niedouczenie** | słaby | słaby | bardziej złożony model, lepsze cechy, dłuższy trening |
| **dobre dopasowanie** | dobry | dobry (podobny) | — |
| **przeuczenie** | bardzo dobry | wyraźnie gorszy | prostszy model, mniej cech, więcej danych, regularyzacja, wczesne zatrzymanie |

![Rysunek: prosta, łagodna krzywa i kręta linia przez wszystkie punkty, czyli niedouczenie, dobre dopasowanie i przeuczenie](#wizualizacja-przeuczenie)

## Na egzaminie

- Macierz pomyłek: TP, FP (fałszywy alarm), FN (przeoczenie), TN.
- Dokładność = (TP+TN)/wszystkie; precyzja = TP/(TP+FP); czułość = TP/(TP+FN); F1 — kompromis.
- Przy niezrównoważonych klasach dokładność myli — patrz precyzja i czułość.
- Medycyna, oszustwa → czułość; spam → precyzja; próg decyzji przesuwa kompromis.
- Selekcja cech: filtrowe, opakowujące, wbudowane; na danych treningowych.

## Sprawdź się

1. Model oznaczył 50 transakcji jako oszustwa; 40 z nich to faktycznie oszustwa. Wszystkich oszustw w danych było 80. Oblicz precyzję i czułość.
2. Dlaczego model wykrywający rzadką chorobę z dokładnością 98% może być bezużyteczny?
3. W filtrze spamu ważniejsza jest precyzja czy czułość? Uzasadnij.
4. Wymień trzy korzyści z selekcji cech.
5. Model ma dokładność 99% na danych treningowych i 70% na testowych. Co się dzieje i co zrobić?

**Odpowiedzi:** 1. Precyzja = 40/50 = 0,8; czułość = 40/80 = 0,5. 2. Jeśli choroba występuje u 2% osób, model mówiący zawsze „zdrowy” ma 98% dokładności, ale czułość 0 — nie wykrywa żadnego chorego. 3. Zwykle precyzja — wrzucenie ważnej wiadomości do spamu (fałszywy alarm) jest bardziej szkodliwe niż przepuszczenie pojedynczego spamu. 4. Np. mniejsze ryzyko przeuczenia, szybszy trening i działanie, prostszy i łatwiejszy do wyjaśnienia model (także mniej danych do zbierania, usunięcie cech wrażliwych). 5. Przeuczenie; uprościć model (np. ograniczyć głębokość drzewa), zmniejszyć liczbę cech, zdobyć więcej danych, zastosować regularyzację/walidację krzyżową.$t0$),
  ($t0$ai-openvino$t0$, $t0$**W skrócie:** **wnioskowanie (inference)** to uruchamianie **już wytrenowanego** modelu na nowych danych — np. rozpoznawanie obiektów w obrazie z kamery. **OpenVINO** (Open Visual Inference and Neural network Optimization) to darmowy, otwartoźródłowy zestaw narzędzi firmy **Intel**, który **optymalizuje** modele (z TensorFlow, PyTorch, ONNX, PaddlePaddle) i uruchamia je szybko na sprzęcie Intela: **CPU**, zintegrowanym **GPU**, **NPU** w nowych procesorach, a w starszych wersjach także na **Intel Neural Compute Stick 2 (NCS2)** — akceleratorze USB z układem VPU Myriad X. Dzięki temu AI działa **na brzegu sieci (edge)**: lokalnie, bez chmury, z małym opóźnieniem i lepszą prywatnością.

## Trening a wnioskowanie

| | Trening | Wnioskowanie |
|---|---|---|
| cel | nauczyć model (dobrać wagi) | użyć modelu do przewidywania |
| dane | duży zbiór z etykietami | pojedyncze nowe przykłady (klatki wideo, zdjęcia) |
| obliczenia | bardzo duże, wiele epok, propagacja wsteczna | tylko przejście w przód |
| sprzęt | serwery z GPU/TPU, chmura | komputer, kamera, mini-PC, telefon, akcelerator |
| priorytet | dokładność | **szybkość (opóźnienie)**, przepustowość, zużycie energii |

## Edge AI — dlaczego lokalnie

- **małe opóźnienie** — decyzja w milisekundach (robot, linia produkcyjna, pojazd),
- **prywatność** — obraz z kamery nie opuszcza urządzenia,
- **brak zależności od internetu** i kosztów transferu,
- **niższe zużycie energii** niż przesyłanie wideo do chmury.

Przykłady: inteligentne kamery w sklepie (liczenie klientów), kontrola jakości na taśmie, monitoring ruchu, urządzenia medyczne, roboty edukacyjne.

## Jak działa OpenVINO

```text
Model z frameworka            Konwersja / optymalizacja         Uruchomienie (OpenVINO Runtime)
(TensorFlow, PyTorch,   →     → format pośredni IR          →    Core → compile_model(urządzenie)
 ONNX, PaddlePaddle)            (.xml — struktura,                 → infer → wynik
                                 .bin — wagi)
```

| Element | Rola |
|---|---|
| **konwersja modelu** | dawniej narzędzie *Model Optimizer* (`mo`), dziś funkcja `ov.convert_model` / polecenie `ovc`; usuwa zbędne operacje, łączy warstwy |
| **IR (Intermediate Representation)** | format modelu OpenVINO: `model.xml` (architektura) + `model.bin` (wagi) |
| **OpenVINO Runtime** | silnik wnioskowania z wtyczkami dla urządzeń |
| **urządzenia (device)** | `CPU`, `GPU`, `NPU`, `AUTO` (automatyczny wybór); w starszych wersjach `MYRIAD` dla NCS2 |
| **NNCF** | kompresja: **kwantyzacja** do INT8 — mniejszy i szybszy model przy niewielkiej utracie dokładności |
| **Open Model Zoo / modele OpenVINO** | zbiór gotowych, zoptymalizowanych modeli (wykrywanie osób, twarzy, pojazdów, pozy, tekstu) |
| **benchmark_app** | narzędzie do pomiaru wydajności (klatki na sekundę, opóźnienie) |
| **OpenVINO Notebooks** | gotowe notatniki Jupyter z przykładami |

## Instalacja i przykład w Pythonie

```bash
pip install openvino
```

```python
import openvino as ov
import numpy as np
import cv2

core = ov.Core()
print(core.available_devices)              # np. ['CPU', 'GPU'] (lub 'NPU')

# 1. konwersja modelu (np. z ONNX) i zapis w formacie IR
model = ov.convert_model("mobilenet_v2.onnx")
ov.save_model(model, "mobilenet_v2.xml")   # powstaje .xml + .bin

# 2. wczytanie i kompilacja na wybrane urządzenie
model = core.read_model("mobilenet_v2.xml")
skompilowany = core.compile_model(model, "AUTO")     # lub "CPU", "GPU", "NPU"
wyjscie = skompilowany.output(0)

# 3. przygotowanie obrazu do wymagań wejścia modelu
img = cv2.imread("kot.jpg")
img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
img = cv2.resize(img, (224, 224)).astype(np.float32) / 255.0
wejscie = np.expand_dims(img.transpose(2, 0, 1), 0)  # z (H, W, C) na (1, C, H, W) — jeśli model tego wymaga

# 4. wnioskowanie
wynik = skompilowany([wejscie])[wyjscie]
klasa = int(np.argmax(wynik))
print("Klasa:", klasa, "pewność:", float(np.max(wynik)))
```

Kluczowe: dane wejściowe muszą mieć **kształt, kolejność kanałów, typ i normalizację** zgodne z opisem modelu (np. `[1, 3, 224, 224]`, RGB, wartości 0–1). Najczęstsze błędy wnioskowania to właśnie złe przygotowanie danych.

## Intel Neural Compute Stick 2 (NCS2)

| Cecha | Opis |
|---|---|
| co to jest | akcelerator AI w postaci **pendrive'a USB** |
| układ | **Intel Movidius Myriad X VPU** (Vision Processing Unit) |
| zalety | niski pobór mocy, dodaje przyspieszenie AI do komputerów bez mocnej karty — laptopa, **Raspberry Pi** |
| użycie | w OpenVINO urządzenie **`MYRIAD`**; modele w precyzji **FP16** |
| zastosowania | prototypy edge AI, nauka, robotyka, kamery |

```python
skompilowany = core.compile_model(model, "MYRIAD")    # NCS2 — w wersjach OpenVINO, które go obsługują
```

Uwaga: NCS2 jest produktem **wycofanym**, a obsługa urządzenia MYRIAD zakończyła się na wydaniu **OpenVINO 2022.3 LTS**. Do pracy z NCS2 instaluje się tę wersję (np. `pip install openvino==2022.3.*`, ze starszym API `openvino.runtime`). Nowe projekty korzystają z **CPU, zintegrowanego GPU i NPU** w procesorach Intel Core Ultra.

## Optymalizacja modelu do wnioskowania

| Technika | Opis | Efekt |
|---|---|---|
| **kwantyzacja** | wagi i obliczenia z FP32 na **FP16** lub **INT8** | 2–4× mniejszy i szybszy model, niewielki spadek dokładności |
| **przycinanie (pruning)** | usunięcie mało istotnych połączeń | mniejszy model |
| **destylacja wiedzy** | mały model uczy się od dużego | szybki model o zbliżonej jakości |
| **mniejsza architektura** | MobileNet, EfficientNet-Lite, YOLO-nano zamiast dużych modeli | mniej obliczeń |
| **mniejsza rozdzielczość wejścia** | np. 320×320 zamiast 640×640 | szybciej, gorzej dla małych obiektów |
| **przetwarzanie wsadowe i asynchroniczne** | wiele żądań naraz (`AsyncInferQueue`) | większa przepustowość |

Miary wydajności: **opóźnienie (latency)** — czas jednej predykcji w ms; **przepustowość (throughput)** — liczba predykcji na sekundę (FPS dla wideo).

```bash
benchmark_app -m mobilenet_v2.xml -d CPU -hint latency
```

## Inne platformy wnioskowania

| Narzędzie | Sprzęt / zastosowanie |
|---|---|
| **TensorFlow Lite / LiteRT** | telefony, mikrokontrolery |
| **ONNX Runtime** | wieloplatformowy; także w .NET (ML.NET) |
| **TensorRT** | karty NVIDIA, Jetson |
| **Core ML** | urządzenia Apple |
| **TensorFlow.js** | przeglądarka |
| **OpenCV DNN** | moduł `cv2.dnn` — wczytanie modeli ONNX/TensorFlow, może korzystać z OpenVINO jako zaplecza |

**ONNX** (Open Neural Network Exchange) — otwarty format modeli; ułatwia przenoszenie modelu między frameworkami i silnikami wnioskowania.

## Przykładowy projekt edge AI

„Licznik osób wchodzących do sali”: kamera USB + mini-PC z procesorem Intel → model wykrywania osób (z modeli OpenVINO) skompilowany na CPU/GPU → śledzenie ramek między klatkami → liczenie przekroczeń linii → wynik w aplikacji/pulpicie. Obraz nie opuszcza urządzenia — wysyłana jest tylko liczba osób.

## Na egzaminie

- Wnioskowanie = użycie wytrenowanego modelu; trening = uczenie wag.
- OpenVINO (Intel): konwersja modelu do **IR (.xml + .bin)**, Runtime, urządzenia CPU/GPU/NPU/AUTO.
- Schemat: `Core()` → `read_model` / `convert_model` → `compile_model(model, urządzenie)` → wnioskowanie.
- **NCS2** — akcelerator USB z VPU Myriad X, urządzenie `MYRIAD`, wspierany do OpenVINO 2022.3 LTS.
- Edge AI: małe opóźnienie, prywatność, praca bez chmury; kwantyzacja (FP16/INT8) przyspiesza modele.

## Sprawdź się

1. Czym różni się trening od wnioskowania?
2. Z jakich plików składa się model w formacie IR OpenVINO?
3. Podaj trzy zalety uruchamiania modeli na urządzeniu brzegowym zamiast w chmurze.
4. Co to jest Intel NCS2 i jaką nazwę urządzenia podaje się dla niego w OpenVINO?
5. Na czym polega kwantyzacja modelu i jaki daje efekt?

**Odpowiedzi:** 1. Trening dobiera wagi modelu na dużym zbiorze danych (kosztowne obliczenia), wnioskowanie używa gotowego modelu do przewidywania dla nowych danych (tylko przejście w przód, liczy się szybkość). 2. Z pliku `.xml` (architektura sieci) i `.bin` (wagi). 3. Np. małe opóźnienie, prywatność (dane nie opuszczają urządzenia), działanie bez internetu i niższe koszty transferu. 4. Akcelerator AI w formie modułu USB z układem VPU Myriad X; urządzenie `MYRIAD` (w wersjach OpenVINO do 2022.3 LTS). 5. Na zmniejszeniu precyzji liczb (np. z FP32 na FP16 lub INT8) — model jest mniejszy i szybszy kosztem niewielkiego spadku dokładności.$t0$),
  ($t0$ai-pandas$t0$, $t0$**W skrócie:** **pandas** to biblioteka do pracy z danymi tabelarycznymi. Jej podstawą jest **`DataFrame`** — tabela z nazwanymi **kolumnami** (każda kolumna to **`Series`**) i **indeksem** wierszy, podobna do arkusza kalkulacyjnego lub tabeli SQL. pandas wczytuje dane z **CSV** (`pd.read_csv`), Excela, JSON i baz danych, pozwala je przeglądać, **filtrować**, **czyścić** (braki, duplikaty, typy), **przekształcać**, **grupować** i **łączyć**, a wyniki zapisywać lub przekazać do wizualizacji i modeli uczenia maszynowego.

```python
import pandas as pd
```

## Series i DataFrame

```python
s = pd.Series([4.5, 3.8, 5.0], index=["Ola", "Jan", "Ala"], name="srednia")

df = pd.DataFrame({
    "imie": ["Ola", "Jan", "Ala", "Piotr"],
    "klasa": ["3a", "3a", "4a", "4a"],
    "wiek": [17, 18, 18, 19],
    "srednia": [4.5, 3.8, 5.0, None],
})
```

## Wczytywanie i zapis

```python
df = pd.read_csv("uczniowie.csv")                           # przecinek jako separator
df = pd.read_csv("dane.csv", sep=";", decimal=",", encoding="utf-8")   # polskie CSV z Excela
df = pd.read_excel("oceny.xlsx", sheet_name="Arkusz1")     # wymaga openpyxl
df = pd.read_json("dane.json")
df = pd.read_sql("SELECT * FROM uczniowie", polaczenie)

df.to_csv("wynik.csv", index=False)                         # bez kolumny indeksu
df.to_excel("wynik.xlsx", index=False)
```

Parametry `read_csv`: `sep` (separator), `decimal`, `encoding`, `header` (wiersz nagłówka), `names` (własne nazwy kolumn), `usecols`, `parse_dates`, `na_values` (co traktować jako brak), `nrows`.

## Pierwsze spojrzenie na dane

```python
df.head()            # pierwsze 5 wierszy (head(10) — 10)
df.tail()            # ostatnie
df.shape             # (liczba wierszy, liczba kolumn)
df.columns           # nazwy kolumn
df.dtypes            # typy kolumn
df.info()            # typy, liczba niepustych wartości, pamięć
df.describe()        # statystyki kolumn liczbowych: count, mean, std, min, kwartyle, max
df["klasa"].value_counts()   # liczności wartości
df["klasa"].unique(), df["klasa"].nunique()
df.isna().sum()      # liczba braków w każdej kolumnie
```

## Wybieranie danych

```python
df["imie"]                         # jedna kolumna → Series
df[["imie", "srednia"]]            # kilka kolumn → DataFrame

df.loc[0]                          # wiersz o ETYKIECIE indeksu 0
df.loc[0:2, ["imie", "wiek"]]      # etykiety (koniec WŁĄCZNIE)
df.iloc[0]                         # wiersz o POZYCJI 0
df.iloc[0:2, 0:2]                  # pozycje (koniec wyłącznie)

# filtrowanie warunkiem (maska logiczna)
df[df["wiek"] >= 18]
df[(df["klasa"] == "4a") & (df["srednia"] > 4)]     # & | ~, nawiasy obowiązkowe
df[df["klasa"].isin(["3a", "4a"])]
df[df["imie"].str.startswith("A")]
df.query("wiek >= 18 and klasa == '4a'")
```

## Sortowanie, nowe kolumny, zmiany

```python
df.sort_values("srednia", ascending=False)
df.sort_values(["klasa", "imie"])
df.nlargest(3, "srednia")

df["dorosly"] = df["wiek"] >= 18                    # nowa kolumna z warunku
df["srednia_proc"] = df["srednia"] / 6 * 100
df["imie"] = df["imie"].str.upper()                  # metody napisów: .str
df["kategoria"] = df["srednia"].apply(lambda s: "wyróżnienie" if s >= 4.75 else "brak")
df["klasa"] = df["klasa"].map({"3a": "trzecia", "4a": "czwarta"})
df = df.rename(columns={"srednia": "sr_ocen"})
df = df.drop(columns=["dorosly"])
```

## Czyszczenie danych

```python
df.isna().sum()                                    # braki
df = df.dropna(subset=["srednia"])                 # usuń wiersze z brakiem w kolumnie
df["srednia"] = df["srednia"].fillna(df["srednia"].median())   # lub uzupełnij
df = df.drop_duplicates()                          # usuń duplikaty
df["wiek"] = pd.to_numeric(df["wiek"], errors="coerce")        # tekst → liczba (błędy → NaN)
df["data"] = pd.to_datetime(df["data"], format="%d.%m.%Y")
df["miasto"] = df["miasto"].str.strip().str.title()            # „ kraków ” → „Kraków”
df = df[df["wiek"].between(10, 100)]               # usunięcie nierealnych wartości
df["plec"] = df["plec"].astype("category")
```

Brak wartości w pandas to **`NaN`** (lub `None`/`NaT` dla dat). Operacje statystyczne domyślnie **pomijają** braki.

## Grupowanie i agregacja

```python
df.groupby("klasa")["srednia"].mean()                       # średnia w każdej klasie
df.groupby("klasa").agg(liczba=("imie", "count"),
                        srednia=("srednia", "mean"),
                        najstarszy=("wiek", "max"))
df.groupby(["klasa", "plec"]).size()                         # liczność kombinacji
pd.pivot_table(df, values="srednia", index="klasa", columns="plec", aggfunc="mean")
pd.crosstab(df["klasa"], df["plec"])                         # tabela krzyżowa
```

Wzorzec **podziel – zastosuj – połącz** (split-apply-combine) — odpowiednik `GROUP BY` w SQL.

## Łączenie tabel

```python
oceny = pd.DataFrame({"imie": ["Ola", "Jan"], "matematyka": [5, 3]})
pd.merge(df, oceny, on="imie", how="left")    # jak JOIN: inner, left, right, outer
pd.concat([df_2024, df_2025], ignore_index=True)   # sklejenie wierszy
```

## Daty i szeregi czasowe

```python
df["data"] = pd.to_datetime(df["data"])
df["miesiac"] = df["data"].dt.month
df["dzien_tyg"] = df["data"].dt.day_name()
sprzedaz_mies = df.set_index("data")["kwota"].resample("ME").sum()   # suma w miesiącach
df["srednia_7d"] = df["kwota"].rolling(7).mean()                     # średnia krocząca
```

## Szybkie wykresy

```python
df["srednia"].plot(kind="hist", bins=10, title="Rozkład średnich")
df.groupby("klasa")["srednia"].mean().plot(kind="bar")
df.plot(x="wiek", y="srednia", kind="scatter")
```

(pandas korzysta z matplotlib.)

## pandas a uczenie maszynowe

```python
df = pd.read_csv("mieszkania.csv")
df = df.dropna()
df = pd.get_dummies(df, columns=["dzielnica"], drop_first=True)   # kodowanie kategorii (one-hot)
X = df.drop(columns=["cena"])          # cechy
y = df["cena"]                         # etykieta (target)
X.to_numpy()                           # konwersja do tablicy NumPy
```

scikit-learn przyjmuje DataFrame bezpośrednio jako `X` i `Series` jako `y`.

## pandas a SQL — odpowiedniki

| SQL | pandas |
|---|---|
| `SELECT imie, wiek` | `df[["imie", "wiek"]]` |
| `WHERE wiek >= 18` | `df[df["wiek"] >= 18]` |
| `ORDER BY srednia DESC` | `df.sort_values("srednia", ascending=False)` |
| `GROUP BY klasa` + `AVG` | `df.groupby("klasa")["srednia"].mean()` |
| `JOIN` | `pd.merge(...)` |
| `COUNT(*)` | `len(df)`, `df.shape[0]` |
| `LIMIT 5` | `df.head(5)` |

## Na egzaminie

- `DataFrame` (tabela) i `Series` (kolumna); `pd.read_csv` / `to_csv`.
- Przegląd: `head`, `info`, `describe`, `shape`, `value_counts`, `isna().sum()`.
- Wybór: `df["kol"]`, `df[["a", "b"]]`, `loc` (etykiety), `iloc` (pozycje), filtr `df[df["x"] > 5]`.
- Czyszczenie: `dropna`, `fillna`, `drop_duplicates`, `to_numeric`, `to_datetime`.
- Grupowanie: `groupby(...).agg(...)`, `pivot_table`; łączenie: `merge`, `concat`.

## Sprawdź się

1. Jak wczytać plik `dane.csv`, w którym separatorem jest średnik, a liczby mają przecinek dziesiętny?
2. Jak wyświetlić liczbę brakujących wartości w każdej kolumnie?
3. Zapisz wyrażenie wybierające uczniów z klasy „3a” ze średnią powyżej 4.
4. Jak obliczyć średni wiek w każdej klasie?
5. Czym różni się `loc` od `iloc`?

**Odpowiedzi:** 1. `pd.read_csv("dane.csv", sep=";", decimal=",")`. 2. `df.isna().sum()`. 3. `df[(df["klasa"] == "3a") & (df["srednia"] > 4)]`. 4. `df.groupby("klasa")["wiek"].mean()`. 5. `loc` wybiera po etykietach indeksu i nazwach kolumn (zakres włącznie z końcem), `iloc` — po pozycjach liczbowych (koniec zakresu wyłącznie).$t0$),
  ($t0$ai-perceptron$t0$, $t0$**W skrócie:** **perceptron** to najprostszy model sztucznego neuronu: mnoży każde wejście przez **wagę**, sumuje wyniki, dodaje **obciążenie (bias)** i przepuszcza sumę przez **funkcję aktywacji** — w klasycznej wersji progową, zwracającą 0 lub 1. Uczy się, **korygując wagi** po każdym błędzie. Pojedynczy perceptron potrafi rozdzielić tylko klasy **liniowo separowalne** (nie rozwiąże XOR). **Sieć neuronowa** łączy wiele neuronów w **warstwy** (wejściowa, ukryte, wyjściowa) z nieliniowymi funkcjami aktywacji; uczy się algorytmem **propagacji wstecznej** i **spadku gradientu**, minimalizując **funkcję straty**.

## Neuron biologiczny a sztuczny

| Neuron biologiczny | Neuron sztuczny |
|---|---|
| dendryty — odbierają sygnały | **wejścia** x₁, x₂, …, xₙ |
| siła połączeń synaptycznych | **wagi** w₁, w₂, …, wₙ |
| ciało komórki — sumuje sygnały | **suma ważona** z = w₁x₁ + w₂x₂ + … + wₙxₙ + b |
| próg pobudzenia | **funkcja aktywacji** f(z) |
| akson — przekazuje impuls | **wyjście** y |

## Jak perceptron podejmuje decyzję

```text
x₁ ──w₁──┐
x₂ ──w₂──┼──► Σ (+ b) ──► f(z) ──► y
x₃ ──w₃──┘
```

Przykład — „Czy pójść na koncert?”:

| Wejście | Wartość | Waga |
|---|---|---|
| x₁: lubię zespół | 1 | 0,6 |
| x₂: pogoda dobra | 0 | 0,2 |
| x₃: idzie przyjaciel | 1 | 0,4 |
| bias b | | −0,7 |

z = 0,6·1 + 0,2·0 + 0,4·1 − 0,7 = **0,3**; funkcja progowa: z ≥ 0 → **y = 1 (idę)**.

Wagi wyrażają **ważność** wejścia, bias przesuwa **próg** decyzji (łatwiej lub trudniej „aktywować” neuron).

![Rysunek: trzy wejścia mnożone przez wagi, suma z biasem i decyzja 0 albo 1 na przykładzie wyjścia na koncert](#wizualizacja-perceptron)

## Uczenie perceptronu

Reguła uczenia (Rosenblatt):
1. Zainicjuj wagi małymi wartościami (np. losowo lub zerami).
2. Dla każdego przykładu policz wyjście y.
3. Policz błąd: **e = t − y** (t — poprawna etykieta).
4. Popraw wagi: **wᵢ = wᵢ + η · e · xᵢ**, bias: **b = b + η · e** (η — **współczynnik uczenia**, np. 0,1).
5. Powtarzaj przez wiele **epok** (przejść przez cały zbiór), aż błędów nie będzie lub osiągniesz limit.

```python
import numpy as np

def trenuj_perceptron(X, t, eta=0.1, epoki=20):
    w = np.zeros(X.shape[1])
    b = 0.0
    for _ in range(epoki):
        for xi, ti in zip(X, t):
            y = 1 if np.dot(w, xi) + b >= 0 else 0
            e = ti - y
            w += eta * e * xi
            b += eta * e
    return w, b

# bramka AND — liniowo separowalna, perceptron się jej nauczy
X = np.array([[0, 0], [0, 1], [1, 0], [1, 1]])
t = np.array([0, 0, 0, 1])
w, b = trenuj_perceptron(X, t)
print([1 if np.dot(w, x) + b >= 0 else 0 for x in X])   # [0, 0, 0, 1]
```

### Ograniczenie — problem XOR

Perceptron wyznacza **jedną prostą** (w ogólności hiperpłaszczyznę) dzielącą przestrzeń na dwie części. AND i OR da się tak rozdzielić, **XOR — nie** (punkty (0,1) i (1,0) z jednej strony, (0,0) i (1,1) z drugiej). Rozwiązaniem są **warstwy ukryte** — sieć wielowarstwowa (Minsky i Papert, 1969, wykazali ograniczenie; w latach 80. upowszechniła się propagacja wsteczna).

## Funkcje aktywacji

| Funkcja | Wzór / zachowanie | Zastosowanie |
|---|---|---|
| **progowa (skokowa)** | 0 lub 1 | klasyczny perceptron |
| **sigmoidalna** | 1 / (1 + e⁻ᶻ), wynik 0–1 | wyjście jako prawdopodobieństwo (klasyfikacja binarna) |
| **tanh** | wynik −1…1 | warstwy ukryte (starsze sieci) |
| **ReLU** | max(0, z) | **najczęściej w warstwach ukrytych** — proste i skuteczne |
| **softmax** | zamienia wektor wyników na prawdopodobieństwa sumujące się do 1 | wyjście klasyfikacji wieloklasowej |

Bez **nieliniowych** funkcji aktywacji wiele warstw działałoby jak jedna — sieć nie nauczyłaby się złożonych zależności.

![Rysunek: wykresy funkcji aktywacji progowej, sigmoidalnej, tanh i ReLU z punktem dla wybranej sumy z](#wizualizacja-funkcje-aktywacji)

## Sieć neuronowa (perceptron wielowarstwowy, MLP)

```text
 warstwa wejściowa    warstwy ukryte         warstwa wyjściowa
     x₁ ─┐          ┌─ h₁ ─┐  ┌─ h₄ ─┐
     x₂ ─┼─(wagi)──►├─ h₂ ─┼─►├─ h₅ ─┼──► y₁ (kot)  0,92
     x₃ ─┤          └─ h₃ ─┘  └─ h₆ ─┘    y₂ (pies) 0,08
     ...
```

- **warstwa wejściowa** — cechy (np. piksele obrazu),
- **warstwy ukryte** — uczą się coraz bardziej złożonych cech (krawędzie → kształty → obiekty),
- **warstwa wyjściowa** — decyzja (klasa, liczba),
- sieć z wieloma warstwami ukrytymi = **głęboka** (deep learning).

### Jak sieć się uczy

1. **Propagacja w przód** — dane przechodzą przez sieć, powstaje przewidywanie.
2. **Funkcja straty (loss)** mierzy błąd: np. błąd średniokwadratowy (regresja), entropia krzyżowa (klasyfikacja).
3. **Propagacja wsteczna (backpropagation)** — obliczenie, jak każda waga wpłynęła na błąd (gradient).
4. **Spadek gradientu** — niewielka zmiana wag w kierunku zmniejszającym błąd (krok = współczynnik uczenia).
5. Powtarzanie na **partiach (batch)** danych przez wiele **epok**.

| Pojęcie | Znaczenie |
|---|---|
| **epoka** | jedno przejście przez cały zbiór treningowy |
| **batch** | porcja przykładów przetwarzana naraz |
| **współczynnik uczenia** (learning rate) | wielkość kroku zmiany wag; za duży — uczenie „skacze”, za mały — trwa bardzo długo |
| **przeuczenie** | ochrona: więcej danych, *dropout*, wczesne zatrzymanie, regularyzacja |

### Przykład w Pythonie (scikit-learn)

```python
from sklearn.neural_network import MLPClassifier
from sklearn.datasets import load_digits
from sklearn.model_selection import train_test_split

X, y = load_digits(return_X_y=True)          # obrazy cyfr 8x8 → 64 cechy
X_tr, X_te, y_tr, y_te = train_test_split(X, y, test_size=0.2, random_state=42)

siec = MLPClassifier(hidden_layer_sizes=(64, 32), activation="relu", max_iter=500)
siec.fit(X_tr, y_tr)
print("Dokładność:", siec.score(X_te, y_te))   # zwykle ok. 0,95–0,98
```

## Rodzaje sieci

| Sieć | Zastosowanie |
|---|---|
| **MLP** (gęsta, w pełni połączona) | dane tabelaryczne, proste zadania |
| **CNN** (konwolucyjna) | **obrazy** — filtry wykrywają lokalne wzorce |
| **RNN / LSTM** (rekurencyjna) | sekwencje: tekst, mowa, szeregi czasowe |
| **Transformer** | tekst (modele językowe), także obrazy i dźwięk — mechanizm **uwagi (attention)** |
| **autoenkoder**, **GAN**, modele dyfuzyjne | kompresja, wykrywanie anomalii, generowanie obrazów |

## Na egzaminie

- Perceptron: suma ważona wejść + bias → funkcja aktywacji → wyjście.
- Uczenie: korekta wag o η·(t − y)·x po błędzie, przez wiele epok.
- Pojedynczy perceptron — tylko problemy liniowo separowalne (nie XOR).
- Sieć: warstwy wejściowa, ukryte, wyjściowa; aktywacje ReLU, sigmoid, softmax.
- Uczenie sieci: propagacja w przód, funkcja straty, propagacja wsteczna, spadek gradientu.

## Sprawdź się

1. Oblicz wyjście perceptronu z funkcją progową (próg z ≥ 0) dla x = (1, 1), w = (0,5; −0,3), b = −0,1.
2. Jaką rolę pełnią wagi, a jaką bias?
3. Dlaczego pojedynczy perceptron nie nauczy się funkcji XOR?
4. Do czego służy funkcja softmax na wyjściu sieci?
5. Co to jest epoka i co się stanie przy zbyt dużym współczynniku uczenia?

**Odpowiedzi:** 1. z = 0,5 − 0,3 − 0,1 = 0,1 ≥ 0 → y = 1. 2. Wagi określają, jak ważne jest każde wejście; bias przesuwa próg aktywacji (decyzji). 3. Bo XOR nie jest liniowo separowalny — nie da się oddzielić klas jedną prostą, a perceptron wyznacza tylko granicę liniową. 4. Zamienia wyniki sieci na prawdopodobieństwa poszczególnych klas, sumujące się do 1. 5. Epoka to jedno przejście przez cały zbiór treningowy; zbyt duży współczynnik uczenia powoduje, że wagi „przeskakują” minimum i błąd nie maleje (uczenie jest niestabilne).$t0$),
  ($t0$ai-pulpit$t0$, $t0$**W skrócie:** **pulpit (dashboard)** to jeden ekran z najważniejszymi informacjami — **wskaźnikami (KPI)**, wykresami i filtrami — pozwalający szybko ocenić sytuację i podjąć decyzję. **Tableau Public** to darmowa wersja narzędzia Tableau do wizualizacji danych: wczytuje dane (Excel, CSV, Arkusze Google…), tworzy wykresy metodą **przeciągnij i upuść** (wymiary i miary na półki Kolumny/Wiersze), łączy je w **pulpit** z interaktywnymi filtrami i publikuje w internecie — **publicznie**, więc nie wolno tam umieszczać danych poufnych. Dobry pulpit odpowiada na konkretne pytania odbiorcy, jest czytelny i nieprzeładowany.

## Po co pulpit

| Rodzaj | Cel | Przykład |
|---|---|---|
| **operacyjny** | bieżące monitorowanie | zamówienia dzisiaj, stan serwerów, ruch na stronie |
| **analityczny** | szukanie przyczyn i zależności | sprzedaż według regionów i kategorii, z filtrami |
| **strategiczny** | ogólny obraz dla kierownictwa | przychody kwartalne, trend roczny, realizacja celów |

W projektach AI pulpit pokazuje m.in. **wyniki modelu** (prognozy sprzedaży, wykryte anomalie, ryzyko odejścia klientów), **jakość modelu** w czasie (dokładność, dryf danych) i dane wejściowe.

## Tableau Public — pojęcia

| Pojęcie | Znaczenie |
|---|---|
| **źródło danych** | plik Excel/CSV/tekstowy, Arkusze Google, statystyki itp. (w wersji Public — głównie pliki i niektóre usługi online) |
| **arkusz (worksheet)** | pojedyncza wizualizacja |
| **pulpit (dashboard)** | kilka arkuszy na jednym ekranie + filtry, legendy, teksty |
| **historia (story)** | sekwencja pulpitów/arkuszy prowadząca odbiorcę przez analizę |
| **wymiar (dimension)** | dane jakościowe, kategorie — niebieskie pola: region, kategoria, data |
| **miara (measure)** | dane liczbowe, które się agreguje — zielone pola: sprzedaż, zysk, liczba |
| **agregacja** | SUMA, ŚREDNIA, LICZBA, MIN, MAX — jak miara jest liczona w podziale na wymiary |
| **półki** | Kolumny, Wiersze, Filtry, Strony oraz karta **Znaczniki** (kolor, rozmiar, etykieta, szczegóły, podpowiedź) |
| **Pokaż mi (Show Me)** | podpowiedź typu wykresu dla wybranych pól |
| **pole obliczeniowe** | nowa kolumna z formuły |
| **parametr** | wartość, którą użytkownik może zmienić (np. próg, liczba elementów „Top N”) |

## Tworzenie pulpitu — krok po kroku

1. **Połącz z danymi** — Plik → Microsoft Excel / Plik tekstowy (CSV); sprawdź typy pól (data, liczba, tekst, dane geograficzne), popraw nazwy kolumn.
2. **Arkusz 1** — np. sprzedaż w czasie: przeciągnij **Data zamówienia** (wymiar) na Kolumny, **Sprzedaż** (miara, SUMA) na Wiersze → wykres liniowy; ustaw poziom daty (miesiąc).
3. **Arkusz 2** — sprzedaż według kategorii: Kategoria na Wiersze, Sprzedaż na Kolumny → wykres słupkowy; posortuj malejąco; Zysk na **Kolor**.
4. **Arkusz 3** — mapa: pole Województwo/Kraj (rola geograficzna) → mapa wypełniona; Sprzedaż na Kolor.
5. **Arkusz z KPI** — duże liczby: łączna sprzedaż, zysk, liczba zamówień (typ znacznika: Tekst).
6. **Nowy pulpit** — przeciągnij arkusze na obszar pulpitu; ustaw **rozmiar** (stały, np. 1200×800, lub automatyczny), układ kontenerów poziomych/pionowych.
7. **Filtry** — np. rok, region; „Zastosuj do arkuszy → wszystkie korzystające z tego źródła”.
8. **Interakcje** — **akcje pulpitu**: kliknięcie słupka kategorii filtruje mapę i wykres czasu; podświetlanie.
9. **Tytuły i opisy** — tytuł pulpitu, opisy osi, jednostki, źródło danych i data aktualizacji.
10. **Publikacja** — Plik → Zapisz w Tableau Public (wymaga konta); pulpit dostaje publiczny adres i kod do osadzenia na stronie.

## Pola obliczeniowe — przykłady

```text
Marża %         =  SUM([Zysk]) / SUM([Sprzedaż])
Kategoria zysku =  IF SUM([Zysk]) > 0 THEN "zysk" ELSE "strata" END
Rok             =  YEAR([Data zamówienia])
Średnia wartość zamówienia = SUM([Sprzedaż]) / COUNTD([ID zamówienia])
```

**Szybkie obliczenia tabeli**: suma bieżąca, różnica procentowa względem poprzedniego okresu (rok do roku), ranking, udział w całości.

## Dobór wykresu

| Pytanie | Wykres |
|---|---|
| jak zmienia się w czasie? | **liniowy** |
| która kategoria jest największa? | **słupkowy** (posortowany) |
| jaki jest udział części w całości? | słupkowy skumulowany, ewentualnie kołowy (2–4 części) |
| gdzie (geografia)? | **mapa** |
| czy dwie miary są powiązane? | **punktowy** |
| jaki jest rozkład? | **histogram**, pudełkowy |
| jedna kluczowa liczba | **karta KPI** z porównaniem do celu lub poprzedniego okresu |
| dużo kategorii z hierarchią | mapa drzewa (treemap), tabela z wyróżnieniem kolorem (heatmap) |

## Zasady dobrego pulpitu

- **cel i odbiorca** — na jakie pytania ma odpowiadać, kto z niego korzysta (dyrektor, magazyn, nauczyciel),
- **najważniejsze u góry po lewej** (ludzie czytają od lewego górnego rogu) — KPI na górze, szczegóły niżej,
- **mało, ale istotnie** — zwykle 3–6 wizualizacji; usuń zbędne elementy (cienie, 3D, nadmiar siatki),
- **spójne kolory**: jeden kolor dla jednej kategorii we wszystkich wykresach; kolor ostrzegawczy (czerwony) tylko dla problemów; palety przyjazne daltonistom,
- **kontekst dla liczb**: porównanie z celem, poprzednim okresem, średnią („+12% r/r”),
- **czytelne etykiety**, jednostki, formatowanie liczb (tys., mln, %),
- **interaktywność z umiarem**: filtry, które naprawdę są potrzebne; podpowiedzi (tooltip) ze szczegółami,
- **aktualność**: data danych widoczna na pulpicie,
- **dostępność**: kontrast, rozmiar czcionki, opisy alternatywne.

## Typowe błędy

| Błąd | Skutek |
|---|---|
| oś Y słupków nie od zera | przesadzone różnice |
| wykres kołowy z 12 wycinkami | nieczytelny |
| za dużo kolorów | chaos, brak hierarchii |
| brak jednostek i opisów | niejasne, co pokazują liczby |
| zbyt wiele filtrów i wykresów | odbiorca nie wie, gdzie patrzeć |
| mieszanie agregacji (suma vs średnia) bez opisu | błędne wnioski |

## Prywatność i Tableau Public

Wszystko opublikowane w **Tableau Public** jest **publicznie dostępne** w internecie (wraz z danymi, które można pobrać). Nie publikuj tam **danych osobowych**, poufnych danych firmy ani wyników uczniów. Dla danych wewnętrznych używa się płatnych wersji (Tableau Desktop/Cloud/Server) lub innych narzędzi.

## Inne narzędzia

| Narzędzie | Uwagi |
|---|---|
| **Microsoft Power BI** | popularny w firmach; Power BI Desktop (darmowy do tworzenia), język formuł DAX |
| **Looker Studio** (Google) | darmowy, dane z Arkuszy Google, Google Analytics |
| **Excel** | wykresy przestawne, fragmentatory — prosty pulpit |
| **Grafana** | monitoring systemów i danych w czasie rzeczywistym |
| **Python: Streamlit, Plotly Dash** | pulpity programowane — można wstawić model ML (np. formularz → prognoza na żywo) |

```python
# Streamlit — prosty pulpit z wynikami modelu (uruchomienie: streamlit run app.py)
import streamlit as st
import pandas as pd

df = pd.read_csv("prognozy.csv")
st.title("Prognoza sprzedaży")
region = st.selectbox("Region", sorted(df["region"].unique()))
widok = df[df["region"] == region]
st.metric("Prognoza na przyszły miesiąc", f"{widok['prognoza'].iloc[-1]:,.0f} zł")
st.line_chart(widok.set_index("miesiac")[["sprzedaz", "prognoza"]])
```

## Na egzaminie

- Pulpit = najważniejsze wskaźniki (KPI) i wykresy na jednym ekranie, z filtrami.
- Tableau: **wymiary** (kategorie, niebieskie) i **miary** (liczby, zielone, agregowane); półki Kolumny/Wiersze, karta Znaczniki.
- Przebieg: dane → arkusze (wizualizacje) → pulpit → filtry i akcje → publikacja.
- Tableau Public publikuje **publicznie** — bez danych osobowych i poufnych.
- Dobór wykresu do pytania; kontekst liczb, spójne kolory, mało elementów.

## Sprawdź się

1. Czym różni się wymiar od miary w Tableau? Podaj po dwa przykłady.
2. Jaki wykres wybierzesz do pokazania zmian liczby zamówień w ciągu roku, a jaki do porównania sprzedaży w pięciu kategoriach?
3. Dlaczego nie wolno publikować w Tableau Public pliku z ocenami uczniów?
4. Zapisz pole obliczeniowe liczące marżę procentową jako zysk podzielony przez sprzedaż.
5. Wymień trzy zasady projektowania czytelnego pulpitu.

**Odpowiedzi:** 1. Wymiar to dane jakościowe/kategorie, według których dzielimy dane (np. region, kategoria produktu, data); miara to wartości liczbowe agregowane (np. sprzedaż, zysk, liczba zamówień). 2. Wykres liniowy dla zmian w czasie, słupkowy (posortowany) dla porównania kategorii. 3. Bo wszystko w Tableau Public jest dostępne publicznie (łącznie z danymi), a oceny uczniów to dane osobowe. 4. `SUM([Zysk]) / SUM([Sprzedaż])` (sformatowane jako procent). 5. Np. najważniejsze informacje u góry po lewej, ograniczona liczba wykresów i kolorów, kontekst dla liczb (porównanie z celem lub poprzednim okresem), opisy i jednostki.$t0$),
  ($t0$ai-python$t0$, $t0$**W skrócie:** **Python** to najpopularniejszy język w AI i analizie danych: prosta, czytelna składnia, **dynamiczne typowanie**, bloki wyznaczane **wcięciami**, ogromny ekosystem bibliotek (NumPy, pandas, matplotlib, scikit-learn, TensorFlow, PyTorch, OpenCV). Kod dzieli się na **moduły** (pliki `.py`) i **pakiety** (katalogi modułów), dołączane instrukcją **`import`**. Zewnętrzne pakiety instaluje **pip** (`pip install numpy`), najlepiej w **środowisku wirtualnym** (`venv`) lub w środowisku **Anaconda**; do eksperymentów służą **notatniki Jupyter**.

## Uruchamianie

```bash
python --version                 # wersja (Windows: także py --version)
python skrypt.py                 # uruchomienie pliku
python                           # tryb interaktywny (REPL)
```

Środowiska pracy: **Jupyter Notebook / JupyterLab** (komórki z kodem i wynikami — idealne do analizy danych), **Google Colab** (Jupyter w chmurze, z GPU), **VS Code** z rozszerzeniem Python, **PyCharm**, **Anaconda** (dystrybucja z gotowymi bibliotekami naukowymi).

## Składnia — najważniejsze zasady

```python
# komentarz
imie = "Ola"                      # zmienne bez deklaracji typu
wiek = 17
srednia = 4.75
aktywny = True                    # True / False wielką literą
nic = None                        # odpowiednik null

print(f"{imie} ma {wiek} lat")    # f-string — interpolacja
wiek_tekst = input("Podaj wiek: ")    # input zawsze zwraca str
wiek = int(wiek_tekst)            # konwersja: int(), float(), str()

if wiek >= 18:                    # dwukropek + WCIĘCIE (4 spacje) zamiast klamer
    print("dorosły")
elif wiek >= 13:
    print("nastolatek")
else:
    print("dziecko")

for i in range(5):                # 0, 1, 2, 3, 4
    print(i)
for i in range(1, 11, 2):         # 1, 3, 5, 7, 9
    print(i)

n = 10
while n > 0:
    n -= 3                        # brak operatora ++

# operatory: + - * / (zawsze float)  // (dzielenie całkowite)  % (reszta)  ** (potęga)
print(7 / 2, 7 // 2, 7 % 2, 2 ** 10)      # 3.5 3 1 1024
# logiczne: and, or, not;  porównania łańcuchowe: 0 < x < 10
```

**Wcięcia są częścią składni** — złe wcięcie to błąd `IndentationError`. Konwencja (PEP 8): 4 spacje, nazwy zmiennych i funkcji w `snake_case`, klas w `PascalCase`.

## Typy złożone

| Typ | Zapis | Cechy | Przykład użycia |
|---|---|---|---|
| **lista** `list` | `[1, 2, 3]` | zmienna, uporządkowana, indeksy od 0 | `oceny.append(5)`, `oceny[-1]` (ostatni) |
| **krotka** `tuple` | `(1, 2)` | **niezmienna** | współrzędne, zwracanie kilku wartości |
| **słownik** `dict` | `{"imie": "Ola", "wiek": 17}` | klucz → wartość | `osoba["imie"]`, `osoba.get("klasa", "brak")` |
| **zbiór** `set` | `{1, 2, 3}` | unikalne elementy | usuwanie duplikatów |
| **napis** `str` | `"tekst"` | niezmienny | `s.upper()`, `s.split()`, `s[::-1]` (odwrócenie) |

```python
oceny = [5, 3, 4, 6]
oceny[1:3]              # wycinek (slicing): [3, 4]
len(oceny), sum(oceny), max(oceny), sorted(oceny)
kwadraty = [x ** 2 for x in range(1, 6)]          # list comprehension: [1, 4, 9, 16, 25]
parzyste = [x for x in oceny if x % 2 == 0]       # z warunkiem

osoba = {"imie": "Ola", "wiek": 17}
for klucz, wartosc in osoba.items():
    print(klucz, wartosc)
```

## Funkcje

```python
def bmi(waga, wzrost_cm=170):                 # parametr z wartością domyślną
    """Oblicza wskaźnik BMI (docstring — dokumentacja funkcji)."""
    return waga / (wzrost_cm / 100) ** 2

print(round(bmi(70, 180), 2))
print(bmi(wzrost_cm=165, waga=60))            # argumenty nazwane

kwadrat = lambda x: x * x                     # funkcja anonimowa
sorted(uczniowie, key=lambda u: u["srednia"], reverse=True)

def statystyki(liczby):
    return min(liczby), max(liczby)           # zwraca krotkę
mn, mx = statystyki([4, 8, 1])                # rozpakowanie
```

## Klasy

```python
class Uczen:
    def __init__(self, imie, oceny=None):     # konstruktor
        self.imie = imie                      # self = bieżący obiekt (jak this)
        self.oceny = oceny or []

    def srednia(self):
        return sum(self.oceny) / len(self.oceny) if self.oceny else 0

    def __str__(self):                        # odpowiednik ToString()
        return f"{self.imie}: {self.srednia():.2f}"

u = Uczen("Jan", [5, 4])
print(u)
```

## Wyjątki i pliki

```python
try:
    liczba = int(input("Liczba: "))
    print(10 / liczba)
except ValueError:
    print("To nie jest liczba")
except ZeroDivisionError:
    print("Nie dziel przez zero")
finally:
    print("Koniec")

with open("dane.txt", encoding="utf-8") as plik:    # with — automatyczne zamknięcie
    for linia in plik:
        print(linia.strip())
```

## Moduły i pakiety

**Moduł** = plik `.py` z kodem. **Pakiet** = katalog z modułami (i zwykle plikiem `__init__.py`). **Biblioteka standardowa** to moduły dostępne od razu, bez instalacji.

```python
import math                          # cały moduł
print(math.sqrt(16), math.pi)

from random import randint, choice   # wybrane nazwy
print(randint(1, 6))                 # 1..6 — OBIE granice włącznie

import numpy as np                   # alias — konwencja w AI
import pandas as pd
import matplotlib.pyplot as plt
```

Własny moduł:

```python
# narzedzia.py
def czy_pierwsza(n):
    return n > 1 and all(n % d for d in range(2, int(n ** 0.5) + 1))

# main.py
from narzedzia import czy_pierwsza
print(czy_pierwsza(17))

if __name__ == "__main__":           # kod wykonywany tylko przy bezpośrednim uruchomieniu pliku
    print("Uruchomiono jako program")
```

Przydatne moduły standardowe: `math`, `random`, `statistics`, `datetime`, `os`, `pathlib`, `json`, `csv`, `re`, `collections` (`Counter`, `defaultdict`), `time`.

## Pakiety zewnętrzne — pip i środowiska wirtualne

```bash
python -m venv .venv                 # utworzenie środowiska wirtualnego
.venv\Scripts\activate               # aktywacja (Windows); Linux/macOS: source .venv/bin/activate
pip install numpy pandas matplotlib scikit-learn
pip list                             # zainstalowane pakiety
pip freeze > requirements.txt        # zapis zależności
pip install -r requirements.txt      # odtworzenie na innym komputerze
```

Środowisko wirtualne izoluje pakiety projektu — różne projekty mogą mieć różne wersje bibliotek. W **Anacondzie**: `conda create -n ai python=3.12`, `conda activate ai`, `conda install numpy`.

W Jupyter/Colab instalacja w komórce: `!pip install opencv-python` lub `%pip install ...`.

## Biblioteki AI i danych

| Biblioteka | Do czego |
|---|---|
| **NumPy** | szybkie tablice i obliczenia numeryczne |
| **pandas** | tabele danych (DataFrame), CSV, czyszczenie, grupowanie |
| **matplotlib**, seaborn | wykresy |
| **scikit-learn** | klasyczne uczenie maszynowe |
| **TensorFlow / Keras**, **PyTorch** | sieci neuronowe, uczenie głębokie |
| **OpenCV** | przetwarzanie obrazów i wideo |
| **NLTK**, spaCy, Hugging Face Transformers | przetwarzanie języka naturalnego |
| **OpenVINO** | optymalizacja i uruchamianie modeli na sprzęcie Intela |

## Python a C# — różnice

| | Python | C# |
|---|---|---|
| typowanie | dynamiczne (opcjonalne podpowiedzi typów `x: int`) | statyczne |
| bloki | wcięcia | klamry |
| koniec instrukcji | nowa linia | `;` |
| wykonanie | interpreter (bytecode) | kompilacja do IL + JIT |
| `this` | `self` (jawnie w parametrach metod) | `this` |
| null | `None` | `null` |
| logiczne | `True`, `False`, `and`, `or`, `not` | `true`, `false`, `&&`, `\|\|`, `!` |
| losowanie 1–6 | `random.randint(1, 6)` (włącznie) | `rnd.Next(1, 7)` |

## Na egzaminie

- Bloki przez **wcięcia** (4 spacje), dwukropek po `if`, `for`, `def`, `class`.
- `/` daje float, `//` dzielenie całkowite, `**` potęga; `input()` zwraca tekst.
- Listy, krotki, słowniki, zbiory; list comprehension.
- **Moduł** = plik `.py`, **pakiet** = katalog modułów; `import`, `from ... import`, aliasy `np`, `pd`, `plt`.
- `pip install`, środowisko wirtualne `venv`, `requirements.txt`; Jupyter do analizy danych.

## Sprawdź się

1. Co wypisze `print(17 // 5, 17 % 5, 17 / 5)`?
2. Czym różni się moduł od pakietu w Pythonie?
3. Jak zainstalować bibliotekę pandas i zapisać listę zależności projektu do pliku?
4. Zapisz list comprehension tworzące listę sześcianów liczb od 1 do 5.
5. Po co stosuje się środowisko wirtualne?

**Odpowiedzi:** 1. `3 2 3.4`. 2. Moduł to pojedynczy plik `.py`, pakiet to katalog grupujący moduły (zwykle z `__init__.py`). 3. `pip install pandas`, potem `pip freeze > requirements.txt`. 4. `[x ** 3 for x in range(1, 6)]`. 5. Żeby odizolować pakiety i ich wersje dla danego projektu — różne projekty nie wchodzą sobie w drogę, a środowisko da się odtworzyć na innym komputerze.$t0$),
  ($t0$ai-reguly-ml$t0$, $t0$**W skrócie:** w podejściu **opartym na regułach** programista (lub ekspert) **ręcznie zapisuje** logikę: „jeżeli temat zawiera »wygrałeś« i nadawca jest nieznany → spam”. W **uczeniu maszynowym** programista dostarcza **przykłady z poprawnymi odpowiedziami**, a algorytm **sam znajduje** zależności i tworzy **model**. Reguły sprawdzają się, gdy logika jest prosta, stabilna i musi być w pełni wyjaśnialna; ML — gdy zależności są złożone, trudne do opisania słowami (rozpoznawanie twarzy) lub zmieniają się w czasie. Uczenie maszynowe dzieli się na **nadzorowane**, **nienadzorowane** i **ze wzmocnieniem**.

## Dwa podejścia

```text
Programowanie klasyczne:    DANE + REGUŁY  →  [program]  →  ODPOWIEDZI
Uczenie maszynowe:          DANE + ODPOWIEDZI  →  [uczenie]  →  REGUŁY (model)
```

### Przykład — filtr spamu

**Reguły:**

```python
def czy_spam(mail):
    slowa = ["wygrałeś", "darmowe", "kliknij teraz", "pilne"]
    punkty = sum(1 for s in slowa if s in mail["temat"].lower())
    if mail["nadawca"] not in kontakty:
        punkty += 1
    return punkty >= 2
```

Problemy: spamerzy piszą „wygr@łeś”; reguł przybywa i zaczynają sobie przeczyć; trudno ustalić progi.

**Uczenie maszynowe:**

```python
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.naive_bayes import MultinomialNB

maile = ["Wygrałeś nagrodę, kliknij teraz", "Spotkanie zespołu jutro o 10", ...]
etykiety = [1, 0, ...]                        # 1 = spam, 0 = nie spam

wektoryzator = CountVectorizer()
X = wektoryzator.fit_transform(maile)         # tekst → liczby (częstości słów)
model = MultinomialNB().fit(X, etykiety)      # uczenie na przykładach

model.predict(wektoryzator.transform(["Darmowe bilety, kliknij"]))   # → [1]
```

Model sam ustala, które słowa i kombinacje świadczą o spamie, i można go **douczać** nowymi przykładami.

## Porównanie

| Cecha | Reguły (systemy ekspertowe) | Uczenie maszynowe |
|---|---|---|
| źródło wiedzy | ekspert i programista | **dane** (przykłady) |
| przejrzystość | pełna — każdą decyzję da się prześledzić | różna; złożone modele działają jak „czarna skrzynka” |
| złożone wzorce (obraz, mowa) | praktycznie niemożliwe do opisania | dobrze sobie radzi |
| zmiany w czasie | ręczna aktualizacja reguł | ponowne uczenie na nowych danych |
| potrzebne dane | niewiele | dużo dobrej jakości danych z etykietami (w uczeniu nadzorowanym) |
| błędy | przewidywalne, wynikają z luk w regułach | statystyczne — model czasem się myli, nawet na „łatwych” przypadkach |
| koszt | czas ekspertów | zbieranie i opisywanie danych, moc obliczeniowa |
| przykłady | walidacja formularza, podatki, systemy ekspertowe w medycynie (lata 80.), automaty w grach | rozpoznawanie obrazów, mowy, rekomendacje, wykrywanie oszustw |

**Kiedy reguły:** przepisy prawa, obliczenia według wzoru, walidacja danych, sytuacje wymagające pełnej wyjaśnialności i braku danych.
**Kiedy ML:** wzorce trudne do opisania, dużo danych, zjawisko się zmienia, akceptowalny jest niewielki odsetek błędów.

W praktyce często łączy się oba: **reguły biznesowe** + **model ML** (np. model ocenia ryzyko transakcji, a reguła blokuje przelewy powyżej limitu niezależnie od modelu).

## Systemy ekspertowe

Klasyczna AI oparta na regułach: **baza wiedzy** (fakty i reguły „JEŻELI … TO …”), **mechanizm wnioskujący** (stosuje reguły do faktów), **interfejs** (pytania do użytkownika, wyjaśnienie wniosku). Zaleta — potrafi wyjaśnić, *dlaczego* doszedł do wniosku; wada — trudne pozyskanie wiedzy od ekspertów i utrzymanie tysięcy reguł.

## Rodzaje uczenia maszynowego

| Rodzaj | Dane | Cel | Przykłady algorytmów | Przykład |
|---|---|---|---|---|
| **nadzorowane** (supervised) | przykłady **z etykietami** (poprawnymi odpowiedziami) | przewidywanie etykiety dla nowych danych | regresja liniowa i logistyczna, drzewa decyzyjne, las losowy, k-NN, SVM, sieci neuronowe | klasyfikacja zdjęć, prognoza cen |
| **nienadzorowane** (unsupervised) | dane **bez etykiet** | znalezienie struktury | k-średnich (k-means), DBSCAN, PCA | grupowanie klientów, wykrywanie anomalii |
| **ze wzmocnieniem** (reinforcement) | **agent** działa w środowisku i dostaje **nagrody/kary** | strategia maksymalizująca nagrodę | Q-learning, metody gradientu polityki | gry, sterowanie robotem |
| **półnadzorowane / samonadzorowane** | mało etykiet + dużo danych bez etykiet | | | trenowanie dużych modeli językowych |

W uczeniu nadzorowanym:
- **klasyfikacja** — etykieta to kategoria (kot/pies, spam/nie spam),
- **regresja** — etykieta to liczba (cena, temperatura).

## Słownictwo uczenia maszynowego

| Pojęcie | Znaczenie |
|---|---|
| **cecha (feature)** | wejściowa właściwość przykładu: wiek, cena, liczba słów, piksel |
| **etykieta (label, target)** | poprawna odpowiedź w danych treningowych |
| **przykład (sample)** | jeden wiersz danych |
| **zbiór treningowy / testowy** | dane do uczenia / do sprawdzenia modelu na nieznanych przykładach |
| **trening (fit)** | dopasowanie parametrów modelu do danych |
| **predykcja (predict)** | przewidywanie dla nowych danych |
| **przeuczenie (overfitting)** | model „zapamiętał” dane treningowe i źle radzi sobie z nowymi |
| **niedouczenie (underfitting)** | model zbyt prosty, słaby nawet na danych treningowych |
| **hiperparametr** | ustawienie algorytmu wybierane przed treningiem (np. głębokość drzewa, liczba sąsiadów k) |

## Przykład — reguła a drzewo decyzyjne

Decyzja kredytowa regułą:

```text
JEŻELI dochód > 5000 I brak zaległości → przyznaj
W PRZECIWNYM RAZIE → odmów
```

**Drzewo decyzyjne** wytrenowane na historii kredytów samo wybiera progi i kolejność pytań (np. „dochód > 4300?”, „staż pracy > 2 lata?”) — a wynik nadal da się przedstawić jako czytelne reguły. To przykład modelu ML o dobrej **wyjaśnialności**.

```python
from sklearn.tree import DecisionTreeClassifier, export_text
model = DecisionTreeClassifier(max_depth=3).fit(X_train, y_train)
print(export_text(model, feature_names=["dochod", "staz", "zaleglosci"]))
```

## Na egzaminie

- Reguły: człowiek pisze logikę („jeżeli… to…”); ML: algorytm uczy się z przykładów.
- Klasycznie: dane + reguły → odpowiedzi; ML: dane + odpowiedzi → model.
- Nadzorowane (z etykietami: klasyfikacja, regresja), nienadzorowane (grupowanie), ze wzmocnieniem (nagrody).
- Reguły — przejrzyste, dobre dla prostej i stabilnej logiki; ML — złożone wzorce, wymaga danych.
- Przeuczenie = świetnie na treningu, słabo na nowych danych.

## Sprawdź się

1. Wyjaśnij różnicę między podejściem opartym na regułach a uczeniem maszynowym na przykładzie rozpoznawania spamu.
2. Do jakiego rodzaju uczenia należy grupowanie klientów sklepu bez wcześniejszych kategorii?
3. Dlaczego rozpoznawania twarzy na zdjęciach nie da się praktycznie zrealizować regułami?
4. Podaj przykład zadania, w którym lepsze będą reguły niż ML.
5. Czym jest przeuczenie modelu?

**Odpowiedzi:** 1. Regułowo programista wymyśla warunki (np. podejrzane słowa, nieznany nadawca); w ML algorytm uczy się na zbiorze maili oznaczonych jako spam/nie spam i sam ustala, które cechy świadczą o spamie. 2. Do uczenia nienadzorowanego. 3. Bo zależności między pikselami a tożsamością osoby są zbyt złożone i zmienne (oświetlenie, kąt, mimika), by opisać je ręcznie warunkami. 4. Np. naliczanie podatku według przepisów, walidacja numeru PESEL, sprawdzanie limitu przelewu. 5. Sytuacja, w której model dopasował się zbyt dokładnie do danych treningowych (także szumu) i słabo radzi sobie z nowymi danymi.$t0$),
  ($t0$ai-sklearn$t0$, $t0$**W skrócie:** **scikit-learn** (`sklearn`) to najpopularniejsza biblioteka klasycznego uczenia maszynowego w Pythonie. Wszystkie modele mają ten sam interfejs: tworzysz obiekt (`model = DecisionTreeClassifier()`), uczysz go metodą **`fit(X_train, y_train)`**, przewidujesz metodą **`predict(X_test)`** i oceniasz (`score`, funkcje z `sklearn.metrics`). Typowy przebieg **klasyfikacji**: wczytanie danych → podział na zbiór **treningowy i testowy** (`train_test_split`) → ewentualne **skalowanie** cech → trening → predykcja → ocena (dokładność, macierz pomyłek, precyzja, czułość).

## Instalacja i pojęcia

```bash
pip install scikit-learn
```

| Oznaczenie | Znaczenie |
|---|---|
| **X** | macierz cech: wiersze = przykłady, kolumny = cechy (DataFrame lub tablica NumPy, kształt `(n_próbek, n_cech)`) |
| **y** | wektor etykiet (klas) — to, co przewidujemy |
| **estimator** | model z metodami `fit` / `predict` |
| **transformer** | obiekt przekształcający dane: `fit` / `transform` (np. skalowanie) |
| **klasyfikacja** | y to kategoria (gatunek kwiatu, spam/nie spam) |

## Pełny przykład — klasyfikacja kwiatów irysa

```python
from sklearn.datasets import load_iris
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.neighbors import KNeighborsClassifier
from sklearn.metrics import accuracy_score, confusion_matrix, classification_report

# 1. dane: 150 kwiatów, 4 cechy (długość i szerokość działki kielicha i płatka), 3 gatunki
X, y = load_iris(return_X_y=True)

# 2. podział: 80% trening, 20% test; stratify — zachowanie proporcji klas
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y)

# 3. skalowanie — fit TYLKO na danych treningowych!
skaler = StandardScaler()
X_train = skaler.fit_transform(X_train)
X_test = skaler.transform(X_test)

# 4. trening
model = KNeighborsClassifier(n_neighbors=5)
model.fit(X_train, y_train)

# 5. predykcja
y_pred = model.predict(X_test)

# 6. ocena
print("Dokładność:", accuracy_score(y_test, y_pred))     # zwykle ok. 0,93–1,0
print(confusion_matrix(y_test, y_pred))
print(classification_report(y_test, y_pred, target_names=load_iris().target_names))

# 7. przewidywanie dla nowego kwiatu
nowy = skaler.transform([[5.1, 3.5, 1.4, 0.2]])
print(model.predict(nowy), model.predict_proba(nowy))     # klasa i prawdopodobieństwa
```

`random_state` ustala ziarno losowości — wyniki są **powtarzalne**.

## Popularne klasyfikatory

| Model | Klasa w sklearn | Idea | Uwagi |
|---|---|---|---|
| **k najbliższych sąsiadów (k-NN)** | `KNeighborsClassifier` | klasa większości spośród k najbliższych przykładów | wymaga skalowania; prosty; wolny przy dużych danych |
| **regresja logistyczna** | `LogisticRegression` | liniowa granica, wynik jako prawdopodobieństwo | szybki punkt odniesienia, interpretowalny |
| **drzewo decyzyjne** | `DecisionTreeClassifier` | ciąg pytań „czy cecha > próg?” | czytelne reguły; łatwo się przeucza (ogranicz `max_depth`) |
| **las losowy** | `RandomForestClassifier` | wiele drzew na losowych podzbiorach, głosowanie | bardzo dobry „domyślny” wybór, ważność cech |
| **gradient boosting** | `GradientBoostingClassifier`, `HistGradientBoostingClassifier` | kolejne drzewa poprawiają błędy poprzednich | często najlepsze wyniki na danych tabelarycznych |
| **SVM** | `SVC` | granica z maksymalnym marginesem, jądra nieliniowe | dobre przy średnich zbiorach; wymaga skalowania |
| **naiwny Bayes** | `GaussianNB`, `MultinomialNB` | prawdopodobieństwa z założeniem niezależności cech | szybki, dobry do tekstu (spam) |
| **sieć neuronowa** | `MLPClassifier` | perceptron wielowarstwowy | wymaga skalowania i doboru parametrów |

Wszystkie używa się tak samo — zmiana modelu to zmiana jednej linii:

```python
from sklearn.ensemble import RandomForestClassifier
model = RandomForestClassifier(n_estimators=200, max_depth=6, random_state=42)
model.fit(X_train, y_train)
print(model.score(X_test, y_test))           # score = dokładność dla klasyfikatorów
print(model.feature_importances_)            # ważność cech (dla drzew)
```

## Przygotowanie danych

| Narzędzie | Zastosowanie |
|---|---|
| `StandardScaler` | standaryzacja: średnia 0, odchylenie 1 |
| `MinMaxScaler` | skalowanie do 0–1 |
| `OneHotEncoder` | kategorie → kolumny 0/1 |
| `LabelEncoder` | etykiety tekstowe → liczby |
| `SimpleImputer` | uzupełnianie braków (średnia, mediana, najczęstsza) |
| `ColumnTransformer` | różne przekształcenia dla różnych kolumn |

**Zasada:** `fit` transformatora wykonuje się **tylko na danych treningowych**, a potem `transform` na treningowych i testowych. Dopasowanie skalera do całości danych to **wyciek informacji** ze zbioru testowego.

### Pipeline — wszystko w jednym obiekcie

```python
from sklearn.pipeline import Pipeline
from sklearn.impute import SimpleImputer
from sklearn.svm import SVC

pipe = Pipeline([
    ("braki", SimpleImputer(strategy="median")),
    ("skala", StandardScaler()),
    ("model", SVC(kernel="rbf", C=1.0)),
])
pipe.fit(X_train, y_train)
print(pipe.score(X_test, y_test))
```

Pipeline gwarantuje, że wszystkie kroki uczą się tylko na danych treningowych, i ułatwia zapis całego rozwiązania.

## Walidacja krzyżowa i dobór hiperparametrów

**Walidacja krzyżowa (k-fold)** — dane treningowe dzielone na k części; model trenuje się k razy, za każdym razem testując na innej części. Daje stabilniejszą ocenę niż jeden podział.

```python
from sklearn.model_selection import cross_val_score, GridSearchCV

wyniki = cross_val_score(RandomForestClassifier(random_state=42), X_train, y_train, cv=5)
print(wyniki.mean(), wyniki.std())

siatka = GridSearchCV(
    KNeighborsClassifier(),
    param_grid={"n_neighbors": [3, 5, 7, 9], "weights": ["uniform", "distance"]},
    cv=5, scoring="accuracy")
siatka.fit(X_train, y_train)
print(siatka.best_params_, siatka.best_score_)
najlepszy = siatka.best_estimator_
print("Test:", najlepszy.score(X_test, y_test))      # zbiór testowy — dopiero na końcu
```

## Inne zadania w scikit-learn

| Zadanie | Przykładowe klasy |
|---|---|
| regresja | `LinearRegression`, `Ridge`, `RandomForestRegressor`; miary: `mean_absolute_error`, `r2_score` |
| grupowanie | `KMeans`, `DBSCAN` |
| redukcja wymiarów | `PCA` |
| wykrywanie anomalii | `IsolationForest` |
| tekst | `CountVectorizer`, `TfidfVectorizer` |

## Zapis modelu

```python
import joblib
joblib.dump(pipe, "model_irysy.joblib")
model = joblib.load("model_irysy.joblib")
model.predict([[6.0, 2.9, 4.5, 1.5]])
```

## Typowe błędy

| Błąd | Skutek |
|---|---|
| ocena na danych treningowych | zawyżony wynik — nie wiadomo, jak model radzi sobie z nowymi danymi |
| skalowanie przed podziałem (`fit` na całości) | wyciek danych, zawyżona ocena |
| brak `stratify` przy niezrównoważonych klasach | zbiór testowy może mieć inne proporcje klas |
| brak skalowania dla k-NN/SVM | cechy o dużych wartościach dominują odległości |
| `X` jako wektor 1D zamiast macierzy 2D | błąd „Expected 2D array” — użyj `[[...]]` lub `reshape(-1, 1)` |
| ślepa wiara w dokładność przy niezrównoważonych klasach | model „zawsze zdrowy” ma 95% dokładności, a nie wykrywa chorych — patrz precyzja i czułość |

## Na egzaminie

- Schemat: `train_test_split` → (skalowanie) → `model.fit(X_train, y_train)` → `model.predict(X_test)` → ocena.
- Wspólny interfejs: `fit`, `predict`, `predict_proba`, `score`; transformatory: `fit_transform`, `transform`.
- Klasyfikatory: k-NN, regresja logistyczna, drzewo decyzyjne, las losowy, SVM, naiwny Bayes.
- Transformator dopasowuje się tylko do danych treningowych; Pipeline porządkuje kroki.
- Walidacja krzyżowa i `GridSearchCV` do doboru hiperparametrów; test na końcu.

## Sprawdź się

1. Jakimi metodami trenuje się model i wykonuje przewidywanie w scikit-learn?
2. Po co dzieli się dane na zbiór treningowy i testowy?
3. Dlaczego `StandardScaler` dopasowuje się (`fit`) tylko do danych treningowych?
4. Jak zmienić model k-NN na las losowy w przykładzie z irysami?
5. Co oznacza parametr `n_neighbors=5` w `KNeighborsClassifier`?

**Odpowiedzi:** 1. `fit(X_train, y_train)` i `predict(X_test)`. 2. Żeby ocenić model na danych, których nie widział podczas uczenia — to pokazuje, jak poradzi sobie z nowymi przypadkami. 3. Żeby informacje ze zbioru testowego (średnia, odchylenie) nie „przeciekły” do treningu — inaczej ocena byłaby zawyżona. 4. Zaimportować `RandomForestClassifier` i zastąpić linię tworzenia modelu `model = RandomForestClassifier(random_state=42)` — reszta kodu bez zmian. 5. Że klasa nowego przykładu jest ustalana na podstawie 5 najbliższych przykładów treningowych (głosowanie większościowe).$t0$),
  ($t0$ai-teachable$t0$, $t0$**W skrócie:** **Teachable Machine** to darmowe narzędzie Google działające w przeglądarce, które pozwala **wytrenować model uczenia maszynowego bez pisania kodu**: rozpoznawanie **obrazów**, **dźwięków** lub **póz ciała**. Tworzy się **klasy** (kategorie), dodaje do nich **przykłady** z kamery, mikrofonu lub plików, klika **„Trenuj model”**, testuje na żywo i **eksportuje** model (TensorFlow.js do strony WWW, TensorFlow/Keras do Pythona, TensorFlow Lite do aplikacji mobilnych i urządzeń). Pod spodem działa **uczenie transferowe** — douczanie gotowej sieci, wytrenowanej wcześniej na milionach obrazów.

## Rodzaje projektów

| Projekt | Dane wejściowe | Przykłady zastosowań |
|---|---|---|
| **Image Project** (obrazy) | zdjęcia z kamery lub pliki | rozpoznawanie gestów dłoni, owoców, odpadów do segregacji, maseczki na twarzy |
| **Audio Project** (dźwięki) | nagrania z mikrofonu (próbki ok. 1 s) | komendy głosowe, klaśnięcie, dźwięki instrumentów, „szum tła” |
| **Pose Project** (pozy) | punkty kluczowe sylwetki z kamery | ćwiczenia (przysiad / stanie), postawa przy biurku, gry ruchowe |

## Przebieg pracy

1. **Wybierz projekt** (np. Image Project → model standardowy).
2. **Utwórz klasy** — nazwij je (np. „Papier”, „Plastik”, „Szkło”, „Tło”).
3. **Zbierz przykłady** do każdej klasy:
   - nagrywaj kamerą (przytrzymaj przycisk — powstaje seria zdjęć) albo wgraj pliki,
   - zadbaj o **różnorodność**: różne kąty, odległości, oświetlenie, tła, osoby,
   - podobna **liczba przykładów** w każdej klasie (zrównoważone dane),
   - dodaj klasę **„tło / nic”** — inaczej model zawsze wskaże jedną z „właściwych” klas.
4. **Trenuj model** — przycisk „Train Model”; w ustawieniach zaawansowanych: liczba **epok**, **rozmiar partii (batch size)**, **współczynnik uczenia**.
5. **Testuj** w podglądzie — pasek pewności (**confidence**) dla każdej klasy.
6. **Popraw** — dodaj przykłady dla klas, które się mylą, i trenuj ponownie.
7. **Eksportuj** model albo zapisz projekt (np. na Dysku Google).

Ważne: dane przy trenowaniu w Teachable Machine **pozostają w przeglądarce** (trening odbywa się lokalnie), dopóki sam nie opublikujesz modelu.

## Jak to działa — uczenie transferowe

Trenowanie sieci rozpoznającej obrazy od zera wymaga milionów zdjęć i dużej mocy obliczeniowej. Teachable Machine bierze **gotową sieć** (MobileNet), wytrenowaną na ogromnym zbiorze obrazów, która już „umie widzieć” krawędzie, tekstury i kształty, i **douczana jest tylko ostatnia część** — na twoich kilkudziesięciu przykładach. Dlatego wystarczy mało danych i kilkanaście sekund treningu.

```text
[gotowa sieć MobileNet — zamrożona]  →  cechy obrazu  →  [nowa mała warstwa — trenowana na Twoich klasach]
```

## Ustawienia zaawansowane

| Parametr | Znaczenie | Wskazówka |
|---|---|---|
| **epoki** | ile razy model przejdzie przez wszystkie przykłady | za mało — niedouczenie; za dużo — przeuczenie |
| **rozmiar partii** | ile przykładów naraz | domyślny zwykle wystarcza |
| **współczynnik uczenia** | wielkość kroku zmiany wag | zmieniaj ostrożnie |
| **Under the hood** | wykres dokładności i straty dla danych treningowych i testowych (część przykładów jest odkładana do testu) | jeśli dokładność treningowa ~100%, a testowa niska — przeuczenie |

Podgląd **macierzy pomyłek** i dokładności dla każdej klasy pokazuje, które klasy model myli ze sobą.

## Eksport i użycie modelu

| Format | Gdzie |
|---|---|
| **TensorFlow.js** | strona WWW / React — model działa w przeglądarce; można też go hostować (link) |
| **TensorFlow (Keras .h5 / SavedModel)** | Python — dalsza praca, aplikacje serwerowe |
| **TensorFlow Lite** | Android, urządzenia wbudowane, mikrokontrolery |

Przykład użycia w JavaScripcie (biblioteka `@teachablemachine/image`):

```javascript
import * as tmImage from "@teachablemachine/image";

const URL = "https://teachablemachine.withgoogle.com/models/XXXXXXX/";
const model = await tmImage.load(URL + "model.json", URL + "metadata.json");

const wynik = await model.predict(document.getElementById("kamera"));   // element img/video/canvas
// [{ className: "Papier", probability: 0.91 }, { className: "Plastik", probability: 0.06 }, ...]
const najlepszy = wynik.reduce((a, b) => (a.probability > b.probability ? a : b));
console.log(`${najlepszy.className}: ${(najlepszy.probability * 100).toFixed(1)}%`);
```

W Pythonie (Keras):

```python
from tensorflow.keras.models import load_model
from PIL import Image, ImageOps
import numpy as np

model = load_model("keras_model.h5", compile=False)
klasy = open("labels.txt").read().splitlines()

obraz = ImageOps.fit(Image.open("test.jpg").convert("RGB"), (224, 224))
dane = (np.asarray(obraz, dtype=np.float32) / 127.5) - 1      # normalizacja do -1…1
pred = model.predict(dane[np.newaxis, ...])
print(klasy[np.argmax(pred)], pred.max())
```

## Typowe problemy i jak je rozwiązać

| Problem | Przyczyna | Rozwiązanie |
|---|---|---|
| model rozpoznaje **tło**, a nie obiekt | wszystkie zdjęcia klasy A na tym samym tle | różne tła w każdej klasie; klasa „tło” |
| jedna klasa wygrywa prawie zawsze | dużo więcej przykładów tej klasy | wyrównaj liczbę przykładów |
| działa u mnie, nie działa u kolegi | dane tylko z jednej osoby / jednego oświetlenia | zbierz dane od różnych osób, w różnych warunkach |
| niska pewność przy wszystkich klasach | klasy podobne do siebie lub za mało przykładów | więcej i bardziej zróżnicowanych przykładów, połączenie zbyt podobnych klas |
| świetnie na treningu, słabo na nowych danych | przeuczenie | mniej epok, więcej danych |

To doskonała lekcja ogólnej zasady: **jakość modelu zależy przede wszystkim od jakości danych** („garbage in, garbage out”).

## Etyka i prywatność

- zbierając zdjęcia lub nagrania innych osób — **zgoda** (wizerunek i głos to dane osobowe),
- nie publikuj modelu wytrenowanego na danych osób bez ich wiedzy,
- pamiętaj o **stronniczości** — model wytrenowany na jednej grupie osób może gorzej działać dla innych.

## Na egzaminie

- Teachable Machine: model ML w przeglądarce **bez kodu** — obrazy, dźwięki, pozy.
- Kroki: klasy → przykłady → trening → test → eksport.
- Dane zróżnicowane i zrównoważone; klasa „tło”.
- Działa dzięki **uczeniu transferowemu** (douczanie gotowej sieci, np. MobileNet).
- Eksport: TensorFlow.js (web), Keras (Python), TensorFlow Lite (mobile).

## Sprawdź się

1. Jakie trzy rodzaje projektów można utworzyć w Teachable Machine?
2. Dlaczego warto dodać klasę „tło” w modelu rozpoznającym gesty?
3. Model rozpoznaje „jabłko” tylko na białym blacie. Co jest przyczyną i jak to poprawić?
4. Czym jest uczenie transferowe i dlaczego pozwala trenować na małej liczbie zdjęć?
5. W jakim formacie wyeksportujesz model do aplikacji webowej?

**Odpowiedzi:** 1. Obrazy (Image), dźwięki (Audio), pozy ciała (Pose). 2. Żeby model miał możliwość odpowiedzieć „brak gestu” — bez niej zawsze przypisze obraz do któregoś z gestów. 3. Wszystkie przykłady miały to samo tło, więc model nauczył się tła zamiast obiektu; trzeba dodać zdjęcia jabłek na różnych tłach i w różnych warunkach. 4. Douczanie gotowej sieci wytrenowanej wcześniej na ogromnym zbiorze danych — sieć już rozpoznaje ogólne cechy obrazów, więc wystarczy dopasować ostatnią warstwę do nowych klas. 5. TensorFlow.js.$t0$),
  ($t0$ai-wizja$t0$, $t0$**W skrócie:** wizja komputerowa obejmuje trzy podstawowe zadania o rosnącej szczegółowości. **Klasyfikacja obrazu** odpowiada na pytanie „**co** jest na obrazie?” — jedna etykieta dla całego zdjęcia. **Wykrywanie obiektów** (detekcja) — „**co i gdzie**?”: ramki (bounding box) wokół każdego obiektu z klasą i pewnością. **Segmentacja** — „**który piksel** należy do czego?”: maska na poziomie pikseli (semantyczna — klasy, instancji — każdy obiekt osobno). Współcześnie realizują je **konwolucyjne sieci neuronowe (CNN)** i transformery wizyjne, zwykle wykorzystywane jako **gotowe, wytrenowane modele** douczane do własnego zadania.

## Trzy zadania — porównanie

| Zadanie | Wynik | Przykład | Popularne modele |
|---|---|---|---|
| **klasyfikacja** | etykieta (+ prawdopodobieństwa) dla całego obrazu | „kot: 0,94” | ResNet, MobileNet, EfficientNet, ViT |
| **wykrywanie obiektów** | lista: klasa + ramka (x, y, szerokość, wysokość) + pewność | „pies [120, 40, 200, 180] 0,88; rower […] 0,91” | YOLO, SSD, Faster R-CNN |
| **segmentacja semantyczna** | maska: każdemu pikselowi przypisana klasa (np. droga, chodnik, niebo) | pojazdy autonomiczne, zdjęcia satelitarne | U-Net, DeepLab |
| **segmentacja instancji** | osobna maska dla każdego obiektu | rozróżnienie poszczególnych osób | Mask R-CNN, YOLO-seg |
| **segmentacja panoptyczna** | połączenie obu | | |

Inne zadania: **estymacja pozy** (punkty kluczowe ciała), **rozpoznawanie twarzy**, **OCR** (rozpoznawanie tekstu), **śledzenie obiektów** w wideo, **wykrywanie anomalii** (wady produktów).

## Konwolucyjne sieci neuronowe (CNN)

```text
obraz → [konwolucja + ReLU] → [pooling] → [konwolucja + ReLU] → [pooling] → ... → [warstwy gęste] → klasy
          wykrywa krawędzie     zmniejsza     wykrywa kształty                         decyzja
```

| Warstwa | Rola |
|---|---|
| **konwolucyjna** | filtry (małe jądra, np. 3×3) przesuwane po obrazie; **sieć sama uczy się ich wartości** — pierwsze warstwy wykrywają krawędzie, kolejne tekstury, części obiektów, całe obiekty |
| **aktywacja ReLU** | nieliniowość |
| **pooling** (np. max pooling 2×2) | zmniejszenie rozdzielczości, odporność na drobne przesunięcia |
| **gęsta (w pełni połączona)** | końcowa klasyfikacja |
| **softmax** | prawdopodobieństwa klas |

Dlaczego nie zwykła sieć gęsta? Obraz 224×224×3 to ~150 tys. wejść — połączenie każdego z każdym neuronem dałoby ogromną liczbę parametrów. Konwolucja **współdzieli** wagi filtra w całym obrazie i wykorzystuje **lokalność** pikseli.

## Uczenie transferowe

Zamiast trenować od zera (miliony zdjęć, dni obliczeń), bierze się sieć **wytrenowaną wcześniej** (np. na zbiorze ImageNet: ~1,2 mln zdjęć, 1000 klas) i:
- używa jej **bez zmian**, jeśli klasy pasują,
- albo zamraża warstwy konwolucyjne i **trenuje nową końcową warstwę** na własnych klasach (setki zdjęć zamiast milionów),
- albo **dostraja (fine-tuning)** całą sieć z małym współczynnikiem uczenia.

```python
# Keras — klasyfikator własnych klas na bazie MobileNetV2
import tensorflow as tf
baza = tf.keras.applications.MobileNetV2(input_shape=(224, 224, 3), include_top=False, weights="imagenet")
baza.trainable = False                               # zamrożenie
model = tf.keras.Sequential([
    baza,
    tf.keras.layers.GlobalAveragePooling2D(),
    tf.keras.layers.Dropout(0.2),
    tf.keras.layers.Dense(3, activation="softmax"),  # 3 własne klasy
])
model.compile(optimizer="adam", loss="sparse_categorical_crossentropy", metrics=["accuracy"])
model.fit(dane_treningowe, validation_data=dane_walidacyjne, epochs=10)
```

Tak samo działa Teachable Machine.

## Wykrywanie obiektów

Wynik detektora dla jednego obiektu: **klasa**, **pewność (confidence)** i **ramka**. Typowe pojęcia:

| Pojęcie | Znaczenie |
|---|---|
| **bounding box** | prostokąt otaczający obiekt |
| **IoU** (Intersection over Union) | miara pokrycia ramki przewidzianej z prawdziwą: część wspólna / suma; IoU ≥ 0,5 często uznaje się za trafienie |
| **próg pewności** | odrzucenie detekcji o niskiej pewności (np. poniżej 0,5) |
| **NMS** (Non-Maximum Suppression) | usunięcie zdublowanych ramek tego samego obiektu |
| **mAP** | średnia precyzja — podstawowa miara jakości detektorów |
| detektory **jednoetapowe** (YOLO, SSD) | szybkie — wideo w czasie rzeczywistym |
| detektory **dwuetapowe** (Faster R-CNN) | dokładniejsze, wolniejsze |

```python
# YOLO (pakiet ultralytics) — gotowy model wykrywający 80 klas (COCO: osoba, samochód, pies...)
from ultralytics import YOLO
model = YOLO("yolov8n.pt")                       # mały, szybki model
wyniki = model("ulica.jpg")
for r in wyniki:
    for box in r.boxes:
        klasa = model.names[int(box.cls)]
        pewnosc = float(box.conf)
        x1, y1, x2, y2 = box.xyxy[0].tolist()
        print(f"{klasa}: {pewnosc:.2f} [{x1:.0f}, {y1:.0f}, {x2:.0f}, {y2:.0f}]")
```

Własny detektor trenuje się na zdjęciach z **adnotacjami** (ramki z etykietami), przygotowanymi w narzędziach typu Label Studio, CVAT, Roboflow.

## Segmentacja

```text
Obraz:              Maska segmentacji semantycznej:
[ulica z autem]  →  piksele: 0 = tło, 1 = droga, 2 = samochód, 3 = pieszy
```

- **semantyczna** — wszystkie samochody mają tę samą klasę „samochód”,
- **instancji** — każdy samochód ma własną maskę (samochód 1, samochód 2),
- miary: **IoU** dla masek, **Dice**.

Zastosowania: obrazowanie medyczne (granice guza, narządów), pojazdy autonomiczne (droga, pasy, piesi), rolnictwo (pola, chwasty), usuwanie tła na zdjęciach i w wideorozmowach, analiza zdjęć satelitarnych.

## Dane w wizji komputerowej

- **zbiory publiczne**: ImageNet (klasyfikacja), COCO (detekcja i segmentacja, 80 klas), Pascal VOC, MNIST (cyfry), CIFAR-10,
- **augmentacja danych** — sztuczne powiększenie zbioru: obroty, odbicia, przycięcia, zmiany jasności i kontrastu, szum — model staje się odporniejszy,
- **reprezentatywność**: różne warunki oświetlenia, tła, kąty, urządzenia; obiekty różnej wielkości,
- **jakość adnotacji** ma bezpośredni wpływ na jakość modelu.

## Wdrożenie na urządzeniach

Modele wizyjne często działają **na brzegu sieci (edge)** — na kamerze, telefonie, mini-komputerze — bo przesyłanie wideo do chmury jest wolne, drogie i ryzykowne dla prywatności. Narzędzia optymalizacji: **OpenVINO** (Intel: CPU, zintegrowane GPU, NPU, dawniej Neural Compute Stick 2), TensorFlow Lite, ONNX Runtime, TensorRT (NVIDIA). Mniejsze modele (MobileNet, YOLO-nano) i **kwantyzacja** (np. INT8) przyspieszają działanie.

## Etyka

- **rozpoznawanie twarzy** w przestrzeni publicznej budzi poważne wątpliwości — **AI Act** w UE mocno je ogranicza,
- **stronniczość** — model może gorzej działać dla grup słabiej reprezentowanych w danych,
- wizerunek to **dane osobowe** (RODO): zgody, anonimizacja (rozmywanie twarzy, tablic rejestracyjnych),
- przejrzystość wobec osób nagrywanych.

## Na egzaminie

- Klasyfikacja: **co** jest na obrazie (etykieta); detekcja: **co i gdzie** (ramki + pewność); segmentacja: **każdy piksel** (maska).
- CNN: warstwy konwolucyjne (filtry uczone z danych), pooling, warstwy gęste, softmax.
- Uczenie transferowe: gotowa sieć (np. MobileNet, ResNet) douczana na własnych klasach.
- Detekcja: YOLO/SSD (szybkie), IoU, próg pewności, NMS; segmentacja: semantyczna a instancji.
- Augmentacja danych zwiększa odporność modelu.

## Sprawdź się

1. Czym różni się klasyfikacja obrazu od wykrywania obiektów?
2. Jaką informację zwraca detektor dla każdego wykrytego obiektu?
3. Czym różni się segmentacja semantyczna od segmentacji instancji?
4. Ramka przewidziana i prawdziwa mają część wspólną 40 px², a ich suma (pole łączne) wynosi 100 px². Ile wynosi IoU?
5. Dlaczego przy małym zbiorze zdjęć stosuje się uczenie transferowe?

**Odpowiedzi:** 1. Klasyfikacja przypisuje jedną etykietę całemu obrazowi, wykrywanie obiektów znajduje wiele obiektów i podaje dla każdego klasę oraz położenie (ramkę). 2. Klasę, pewność (prawdopodobieństwo) i współrzędne ramki. 3. Semantyczna przypisuje każdemu pikselowi klasę (wszystkie obiekty tej samej klasy razem), instancji rozróżnia poszczególne obiekty tej samej klasy osobnymi maskami. 4. IoU = 40 / 100 = 0,4. 5. Bo gotowa sieć już umie rozpoznawać ogólne cechy obrazów (krawędzie, tekstury, kształty), więc do nauczenia nowych klas wystarczy niewiele przykładów i krótki trening.$t0$),
  ($t0$ai-zastosowania$t0$, $t0$**W skrócie:** trzy klasyczne komercyjne zastosowania uczenia maszynowego to: **systemy rekomendacyjne** (sklepy, serwisy wideo i muzyczne — „może ci się spodobać”), **konserwacja predykcyjna** (przewidywanie awarii maszyn na podstawie danych z czujników, zanim nastąpią) i **wykrywanie oszustw** (płatności kartą, wyłudzenia, fałszywe konta). Łączy je praca na dużych ilościach danych, ocena **prawdopodobieństwa** zamiast sztywnych reguł i mierzalna wartość biznesowa: większa sprzedaż, mniej przestojów, mniejsze straty. Każde ma też swoje wyzwania: **zimny start**, **niezrównoważone klasy**, koszt fałszywych alarmów, prywatność i wyjaśnialność.

## Systemy rekomendacyjne

**Cel:** zaproponować użytkownikowi produkty, filmy, muzykę, artykuły, które go zainteresują — zwiększając zaangażowanie i sprzedaż.

| Podejście | Idea | Przykład |
|---|---|---|
| **filtrowanie oparte na treści** (content-based) | polecaj elementy **podobne do tych, które użytkownik lubił** (według cech: gatunek, autor, opis) | „Oglądałeś kryminały skandynawskie → kolejny kryminał skandynawski” |
| **filtrowanie kolaboratywne** (collaborative filtering) | polecaj to, co lubili **użytkownicy o podobnym guście** | „Osoby, które kupiły ten produkt, kupiły też…” |
| **hybrydowe** | połączenie obu + popularność, kontekst (pora dnia, urządzenie, lokalizacja) | większość dużych serwisów |
| **reguły asocjacyjne** | analiza koszyka: co kupuje się razem | chleb → masło; ładowarka do telefonu |
| **głębokie uczenie** | osadzenia (embeddings) użytkowników i produktów, modele sekwencyjne | rekomendacje wideo na podstawie historii oglądania |

Dane: **jawne** (oceny, polubienia) i **niejawne** (kliknięcia, czas oglądania, zakupy, dodanie do koszyka) — niejawnych jest znacznie więcej.

Macierz **użytkownik × produkt** jest zwykle **rzadka** (każdy ocenił ułamek oferty) — model przewiduje brakujące wartości.

```python
# prosta rekomendacja „podobne produkty” — podobieństwo kosinusowe opisów
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

opisy = ["laptop 15 cali do gier", "laptop biurowy lekki 14 cali",
         "mysz bezprzewodowa do gier", "klawiatura mechaniczna do gier"]
macierz = TfidfVectorizer().fit_transform(opisy)
podob = cosine_similarity(macierz[0], macierz).flatten()
print(podob.argsort()[::-1][1:3])      # dwa produkty najbardziej podobne do pierwszego
```

**Wyzwania:**
- **zimny start** — nowy użytkownik lub nowy produkt bez historii (rozwiązanie: popularne pozycje, ankieta preferencji, cechy treści),
- **bańka filtrująca** — polecanie ciągle tego samego; potrzebna różnorodność i elementy nowe,
- **skala** — miliony użytkowników i produktów,
- **prywatność** — profilowanie wymaga przejrzystości i zgód (RODO).

**Ocena:** precyzja/czułość wśród top-N poleceń, współczynnik kliknięć (CTR), konwersja, **testy A/B** na żywych użytkownikach.

## Konserwacja predykcyjna

**Cel:** przewidzieć awarię maszyny **zanim** nastąpi i zaplanować serwis we właściwym momencie.

| Strategia | Opis | Wada |
|---|---|---|
| **reaktywna** | naprawa po awarii | nieplanowane przestoje, wysokie koszty, ryzyko |
| **prewencyjna** | serwis według kalendarza (np. co 1000 h) | wymiana sprawnych części, a awarie i tak się zdarzają |
| **predykcyjna** | serwis, gdy dane wskazują rosnące ryzyko awarii | wymaga czujników, danych i modelu |

Dane: czujniki **IoT** — drgania, temperatura, ciśnienie, prąd, obroty, dźwięk; historia awarii i napraw; warunki pracy.

Podejścia:
- **klasyfikacja**: „czy maszyna ulegnie awarii w ciągu najbliższych N dni?” (tak/nie),
- **regresja**: przewidywanie **pozostałego czasu życia (RUL)** części,
- **wykrywanie anomalii**: model uczy się „normalnej” pracy i alarmuje przy odchyleniach (przydatne, gdy awarii w danych jest bardzo mało).

```python
# cechy z okna czasowego czujnika drgań i model klasyfikacji
df["drgania_sr_24h"] = df["drgania"].rolling(24).mean()
df["drgania_max_24h"] = df["drgania"].rolling(24).max()
df["temp_trend"] = df["temperatura"].diff(24)

from sklearn.ensemble import RandomForestClassifier
X = df[["drgania_sr_24h", "drgania_max_24h", "temp_trend", "godziny_pracy"]].dropna()
y = df.loc[X.index, "awaria_w_7_dni"]
model = RandomForestClassifier(class_weight="balanced", random_state=42).fit(X, y)
```

Korzyści: mniej nieplanowanych przestojów, dłuższa żywotność urządzeń, mniejsze zapasy części, bezpieczeństwo. Zastosowania: fabryki, energetyka (turbiny wiatrowe), kolej, lotnictwo, windy, serwerownie.

**Wyzwania:** mało przykładów awarii (niezrównoważone klasy), jakość i kalibracja czujników, różne typy maszyn, koszt fałszywych alarmów (niepotrzebne zatrzymania) a koszt przeoczeń (awaria).

## Wykrywanie oszustw

**Cel:** wychwycić podejrzane transakcje, wnioski kredytowe, rejestracje kont, roszczenia ubezpieczeniowe — w czasie rzeczywistym, zanim powstanie strata.

Cechy (przykłady dla transakcji kartą):
- kwota w porównaniu z typowymi wydatkami klienta,
- **lokalizacja** i odległość od poprzedniej transakcji (płatność w dwóch krajach w ciągu godziny),
- pora dnia, kategoria sklepu, nowe urządzenie lub przeglądarka,
- **częstotliwość** — wiele drobnych transakcji w krótkim czasie (testowanie skradzionej karty),
- historia sprzedawcy.

Podejścia:
- **reguły** (np. blokada powyżej limitu, kraje wysokiego ryzyka) — proste, ale łatwe do obejścia,
- **klasyfikacja nadzorowana** na historycznych oszustwach (las losowy, gradient boosting, sieci neuronowe),
- **wykrywanie anomalii** (Isolation Forest, autoenkodery) — wykrywa nowe schematy oszustw,
- **analiza grafów** — powiązania kont, urządzeń, adresów (siatki wyłudzeń),
- połączenie: model wylicza **wynik ryzyka**, a reguły decydują o akcji (przepuść / dodatkowa weryfikacja SMS / blokada / analityk).

```python
from sklearn.ensemble import IsolationForest
iso = IsolationForest(contamination=0.01, random_state=42)    # ok. 1% anomalii
df["anomalia"] = iso.fit_predict(df[["kwota", "odleglosc_km", "transakcje_1h"]])   # -1 = podejrzana
```

**Wyzwania:**
- **skrajnie niezrównoważone klasy** (oszustwa to ułamek procenta) — dokładność jest bezużyteczna; liczy się **czułość, precyzja, AUC**, a także koszt finansowy błędów,
- **koszt fałszywych alarmów** — zablokowana karta uczciwego klienta to utracona sprzedaż i frustracja,
- **zmienność** — oszuści dostosowują się, model trzeba ciągle aktualizować (dryf),
- **czas** — decyzja w milisekundach,
- **wyjaśnialność** — klient i regulator mogą pytać, dlaczego transakcję zablokowano.

## Porównanie

| | Rekomendacje | Konserwacja predykcyjna | Wykrywanie oszustw |
|---|---|---|---|
| typ zadania | ranking, przewidywanie oceny | klasyfikacja, regresja (RUL), anomalie | klasyfikacja, anomalie |
| dane | historia zachowań użytkowników | czujniki IoT, historia awarii | transakcje, urządzenia, lokalizacje |
| główne wyzwanie | zimny start, różnorodność | mało przykładów awarii | skrajnie niezrównoważone klasy, zmienność |
| koszt błędu | nietrafione polecenie | przestój albo zbędny serwis | strata finansowa albo zablokowany klient |
| miary biznesowe | CTR, konwersja, przychód | dostępność maszyn, koszt serwisu | wykryte straty, odsetek fałszywych alarmów |

## Inne zastosowania komercyjne (dla szerszego obrazu)

- **prognozowanie popytu** — zapasy w sklepach i magazynach,
- **dynamiczne ceny** — bilety lotnicze, hotele,
- **przewidywanie odejść klientów (churn)** — oferta utrzymaniowa,
- **ocena ryzyka kredytowego**,
- **czatboty** obsługi klienta,
- **kontrola jakości** wizyjna na liniach produkcyjnych,
- **optymalizacja tras** w logistyce,
- **analiza dokumentów** (OCR + NLP: faktury, umowy).

## Odpowiedzialne wdrożenie

- **AI Act** — część systemów (np. ocena zdolności kredytowej osób) to systemy **wysokiego ryzyka** z obowiązkami przejrzystości i nadzoru,
- **RODO** — profilowanie, prawo do informacji i do sprzeciwu, decyzje automatyczne,
- **sprawiedliwość** — sprawdzanie, czy model nie dyskryminuje grup klientów,
- **nadzór człowieka** przy decyzjach o istotnych skutkach (blokada konta, odmowa kredytu).

## Na egzaminie

- Rekomendacje: filtrowanie **oparte na treści** (podobne elementy) i **kolaboratywne** (podobni użytkownicy); problem zimnego startu.
- Konserwacja predykcyjna: dane z czujników → przewidywanie awarii / pozostałego czasu życia → serwis przed awarią.
- Wykrywanie oszustw: klasyfikacja i wykrywanie anomalii, wynik ryzyka, decyzja w czasie rzeczywistym.
- Niezrównoważone klasy → czułość, precyzja, AUC zamiast dokładności; koszt fałszywych alarmów.
- Etyka i prawo: RODO, AI Act, nadzór człowieka.

## Sprawdź się

1. Czym różni się filtrowanie oparte na treści od kolaboratywnego?
2. Na czym polega problem zimnego startu i jak go łagodzić?
3. Jakie dane wykorzystuje konserwacja predykcyjna i czym różni się od prewencyjnej?
4. Dlaczego przy wykrywaniu oszustw dokładność modelu nie jest dobrą miarą?
5. Podaj trzy cechy transakcji, które mogą wskazywać na oszustwo.

**Odpowiedzi:** 1. Oparte na treści poleca elementy podobne (według cech) do tych, które użytkownik lubił; kolaboratywne poleca to, co lubili użytkownicy o podobnych preferencjach. 2. Brak historii dla nowego użytkownika lub produktu; łagodzi się go poleceniami popularnych pozycji, ankietą preferencji i wykorzystaniem cech treści. 3. Dane z czujników (drgania, temperatura, ciśnienie, prąd) i historię awarii; prewencyjna serwisuje według stałego harmonogramu, predykcyjna — gdy dane wskazują rosnące ryzyko awarii. 4. Oszustw jest bardzo mało (np. 0,1%), więc model uznający wszystko za uczciwe ma ~99,9% dokładności, a nie wykrywa żadnego oszustwa — ważne są czułość, precyzja i AUC. 5. Np. nietypowo wysoka kwota, transakcja w odległym kraju krótko po poprzedniej, wiele transakcji w krótkim czasie, nowe urządzenie, nietypowa pora.$t0$)
) as n(id, tresc)
join subtopics s on s.id = n.id
on conflict (subtopic_id) do nothing;
