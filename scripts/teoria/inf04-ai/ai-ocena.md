**W skrócie:** dobry model wymaga **dobrych cech** i **właściwej oceny**. **Selekcja cech** polega na wyborze zmiennych, które naprawdę pomagają przewidywać (mniej szumu, szybszy i prostszy model, mniejsze ryzyko przeuczenia). Ocena klasyfikatora opiera się na **macierzy pomyłek** (TP, FP, TN, FN), z której liczy się: **dokładność** (ile wszystkich odpowiedzi trafnych), **precyzję** (ile z przewidzianych pozytywnych jest naprawdę pozytywnych), **czułość / recall** (ile prawdziwych pozytywnych model wykrył) i **F1** (średnia harmoniczna precyzji i czułości). Przy **niezrównoważonych klasach** sama dokładność wprowadza w błąd.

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

**Odpowiedzi:** 1. Precyzja = 40/50 = 0,8; czułość = 40/80 = 0,5. 2. Jeśli choroba występuje u 2% osób, model mówiący zawsze „zdrowy” ma 98% dokładności, ale czułość 0 — nie wykrywa żadnego chorego. 3. Zwykle precyzja — wrzucenie ważnej wiadomości do spamu (fałszywy alarm) jest bardziej szkodliwe niż przepuszczenie pojedynczego spamu. 4. Np. mniejsze ryzyko przeuczenia, szybszy trening i działanie, prostszy i łatwiejszy do wyjaśnienia model (także mniej danych do zbierania, usunięcie cech wrażliwych). 5. Przeuczenie; uprościć model (np. ograniczyć głębokość drzewa), zmniejszyć liczbę cech, zdobyć więcej danych, zastosować regularyzację/walidację krzyżową.
