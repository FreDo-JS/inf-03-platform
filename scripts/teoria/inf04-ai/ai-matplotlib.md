**W skrócie:** **matplotlib** to podstawowa biblioteka wykresów w Pythonie (moduł `matplotlib.pyplot`, alias `plt`). Tworzy wykresy **liniowe**, **słupkowe**, **punktowe (rozrzutu)**, **histogramy**, **kołowe**, **pudełkowe** i wiele innych, z tytułami, opisami osi, legendą i siatką, a wynik można wyświetlić lub zapisać do pliku (PNG, SVG, PDF). Wizualizacja to kluczowy etap **eksploracji danych** — pozwala zobaczyć rozkłady, trendy, zależności, wartości odstające i ocenić wyniki modelu (np. krzywe uczenia, macierz pomyłek).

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

**Odpowiedzi:** 1. Histogram (`plt.hist`). 2. Podać `label="..."` w każdym `plt.plot(...)` i wywołać `plt.legend()`. 3. Bo po `show()` rysunek bywa zamykany/czyszczony i zapis dałby pusty plik. 4. `fig, axs = plt.subplots(2, 1)` i rysowanie na `axs[0]` oraz `axs[1]`. 5. Przebieg uczenia: czy model się uczy (strata maleje) i czy dochodzi do przeuczenia (strata walidacyjna rośnie, gdy treningowa dalej spada).
