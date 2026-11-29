**W skrócie:** **pandas** to biblioteka do pracy z danymi tabelarycznymi. Jej podstawą jest **`DataFrame`** — tabela z nazwanymi **kolumnami** (każda kolumna to **`Series`**) i **indeksem** wierszy, podobna do arkusza kalkulacyjnego lub tabeli SQL. pandas wczytuje dane z **CSV** (`pd.read_csv`), Excela, JSON i baz danych, pozwala je przeglądać, **filtrować**, **czyścić** (braki, duplikaty, typy), **przekształcać**, **grupować** i **łączyć**, a wyniki zapisywać lub przekazać do wizualizacji i modeli uczenia maszynowego.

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

**Odpowiedzi:** 1. `pd.read_csv("dane.csv", sep=";", decimal=",")`. 2. `df.isna().sum()`. 3. `df[(df["klasa"] == "3a") & (df["srednia"] > 4)]`. 4. `df.groupby("klasa")["wiek"].mean()`. 5. `loc` wybiera po etykietach indeksu i nazwach kolumn (zakres włącznie z końcem), `iloc` — po pozycjach liczbowych (koniec zakresu wyłącznie).
