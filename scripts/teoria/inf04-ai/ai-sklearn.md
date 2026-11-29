**W skrócie:** **scikit-learn** (`sklearn`) to najpopularniejsza biblioteka klasycznego uczenia maszynowego w Pythonie. Wszystkie modele mają ten sam interfejs: tworzysz obiekt (`model = DecisionTreeClassifier()`), uczysz go metodą **`fit(X_train, y_train)`**, przewidujesz metodą **`predict(X_test)`** i oceniasz (`score`, funkcje z `sklearn.metrics`). Typowy przebieg **klasyfikacji**: wczytanie danych → podział na zbiór **treningowy i testowy** (`train_test_split`) → ewentualne **skalowanie** cech → trening → predykcja → ocena (dokładność, macierz pomyłek, precyzja, czułość).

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

**Odpowiedzi:** 1. `fit(X_train, y_train)` i `predict(X_test)`. 2. Żeby ocenić model na danych, których nie widział podczas uczenia — to pokazuje, jak poradzi sobie z nowymi przypadkami. 3. Żeby informacje ze zbioru testowego (średnia, odchylenie) nie „przeciekły” do treningu — inaczej ocena byłaby zawyżona. 4. Zaimportować `RandomForestClassifier` i zastąpić linię tworzenia modelu `model = RandomForestClassifier(random_state=42)` — reszta kodu bez zmian. 5. Że klasa nowego przykładu jest ustalana na podstawie 5 najbliższych przykładów treningowych (głosowanie większościowe).
