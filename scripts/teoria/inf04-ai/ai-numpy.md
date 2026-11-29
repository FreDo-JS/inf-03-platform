**W skrócie:** **NumPy** to podstawowa biblioteka obliczeń numerycznych w Pythonie. Jej sercem jest **`ndarray`** — wielowymiarowa tablica elementów **jednego typu**, przechowywana w pamięci w zwartym bloku i przetwarzana przez zoptymalizowany kod w C. Dzięki **operacjom wektorowym** (działanie na całej tablicy naraz, bez pętli) i **broadcastingowi** obliczenia są dziesiątki razy szybsze niż na listach Pythona. Na tablicach NumPy opierają się pandas, scikit-learn, OpenCV (obraz to tablica pikseli) i biblioteki sieci neuronowych.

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

**Odpowiedzi:** 1. `(3, 4)`. 2. `[4 6]` (sumy kolumn). 3. `t[(t > 10) & (t < 20)]`. 4. `A * B` mnoży odpowiadające sobie elementy, `A @ B` wykonuje mnożenie macierzowe (wiersz × kolumna). 5. Tablice mają jeden typ i zwartą pamięć, a operacje wykonuje skompilowany, zoptymalizowany kod w C na całej tablicy naraz — bez interpretowania pętli element po elemencie.
