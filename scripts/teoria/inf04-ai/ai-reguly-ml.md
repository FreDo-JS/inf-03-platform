**W skrócie:** w podejściu **opartym na regułach** programista (lub ekspert) **ręcznie zapisuje** logikę: „jeżeli temat zawiera »wygrałeś« i nadawca jest nieznany → spam”. W **uczeniu maszynowym** programista dostarcza **przykłady z poprawnymi odpowiedziami**, a algorytm **sam znajduje** zależności i tworzy **model**. Reguły sprawdzają się, gdy logika jest prosta, stabilna i musi być w pełni wyjaśnialna; ML — gdy zależności są złożone, trudne do opisania słowami (rozpoznawanie twarzy) lub zmieniają się w czasie. Uczenie maszynowe dzieli się na **nadzorowane**, **nienadzorowane** i **ze wzmocnieniem**.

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

**Odpowiedzi:** 1. Regułowo programista wymyśla warunki (np. podejrzane słowa, nieznany nadawca); w ML algorytm uczy się na zbiorze maili oznaczonych jako spam/nie spam i sam ustala, które cechy świadczą o spamie. 2. Do uczenia nienadzorowanego. 3. Bo zależności między pikselami a tożsamością osoby są zbyt złożone i zmienne (oświetlenie, kąt, mimika), by opisać je ręcznie warunkami. 4. Np. naliczanie podatku według przepisów, walidacja numeru PESEL, sprawdzanie limitu przelewu. 5. Sytuacja, w której model dopasował się zbyt dokładnie do danych treningowych (także szumu) i słabo radzi sobie z nowymi danymi.
