**W skrócie:** **Python** to najpopularniejszy język w AI i analizie danych: prosta, czytelna składnia, **dynamiczne typowanie**, bloki wyznaczane **wcięciami**, ogromny ekosystem bibliotek (NumPy, pandas, matplotlib, scikit-learn, TensorFlow, PyTorch, OpenCV). Kod dzieli się na **moduły** (pliki `.py`) i **pakiety** (katalogi modułów), dołączane instrukcją **`import`**. Zewnętrzne pakiety instaluje **pip** (`pip install numpy`), najlepiej w **środowisku wirtualnym** (`venv`) lub w środowisku **Anaconda**; do eksperymentów służą **notatniki Jupyter**.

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

**Odpowiedzi:** 1. `3 2 3.4`. 2. Moduł to pojedynczy plik `.py`, pakiet to katalog grupujący moduły (zwykle z `__init__.py`). 3. `pip install pandas`, potem `pip freeze > requirements.txt`. 4. `[x ** 3 for x in range(1, 6)]`. 5. Żeby odizolować pakiety i ich wersje dla danego projektu — różne projekty nie wchodzą sobie w drogę, a środowisko da się odtworzyć na innym komputerze.
