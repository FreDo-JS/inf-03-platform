**W skrócie:** projekt AI przechodzi przez powtarzalny **cykl**: **zdefiniowanie problemu** (co przewidujemy, po co, jak zmierzymy sukces) → **pozyskanie danych** → **eksploracja i przygotowanie danych** (czyszczenie, cechy, podział na zbiory) → **wybór i trenowanie modelu** → **ocena** na danych testowych → **wdrożenie** (aplikacja, API, urządzenie) → **monitorowanie** i ponowne trenowanie. Najwięcej czasu (często większość projektu) zajmuje praca z danymi. Na każdym etapie trzeba pamiętać o **etyce, prywatności i stronniczości**.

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

**Odpowiedzi:** 1. Zdefiniowanie problemu, pozyskanie danych, eksploracja i przygotowanie danych, wybór i trenowanie modelu, ocena, wdrożenie, monitorowanie (i ponowne trenowanie). 2. Żeby ocena była uczciwa — model ma być sprawdzony na danych, których „nie widział”; inaczej wynik będzie zawyżony (wyciek danych). 3. Np. usunąć wiersze z brakami albo uzupełnić je medianą (lub średnią) wieku. 4. Zmiana charakterystyki danych w czasie powodująca spadek jakości modelu; trzeba monitorować miary i okresowo trenować model na nowych danych. 5. Np. „model wykrywa co najmniej 95% wadliwych produktów (czułość), a fałszywe alarmy dotyczą mniej niż 2% sprawnych”.
