**W skrócie:** **perceptron** to najprostszy model sztucznego neuronu: mnoży każde wejście przez **wagę**, sumuje wyniki, dodaje **obciążenie (bias)** i przepuszcza sumę przez **funkcję aktywacji** — w klasycznej wersji progową, zwracającą 0 lub 1. Uczy się, **korygując wagi** po każdym błędzie. Pojedynczy perceptron potrafi rozdzielić tylko klasy **liniowo separowalne** (nie rozwiąże XOR). **Sieć neuronowa** łączy wiele neuronów w **warstwy** (wejściowa, ukryte, wyjściowa) z nieliniowymi funkcjami aktywacji; uczy się algorytmem **propagacji wstecznej** i **spadku gradientu**, minimalizując **funkcję straty**.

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

**Odpowiedzi:** 1. z = 0,5 − 0,3 − 0,1 = 0,1 ≥ 0 → y = 1. 2. Wagi określają, jak ważne jest każde wejście; bias przesuwa próg aktywacji (decyzji). 3. Bo XOR nie jest liniowo separowalny — nie da się oddzielić klas jedną prostą, a perceptron wyznacza tylko granicę liniową. 4. Zamienia wyniki sieci na prawdopodobieństwa poszczególnych klas, sumujące się do 1. 5. Epoka to jedno przejście przez cały zbiór treningowy; zbyt duży współczynnik uczenia powoduje, że wagi „przeskakują” minimum i błąd nie maleje (uczenie jest niestabilne).
