**W skrócie:** **pulpit (dashboard)** to jeden ekran z najważniejszymi informacjami — **wskaźnikami (KPI)**, wykresami i filtrami — pozwalający szybko ocenić sytuację i podjąć decyzję. **Tableau Public** to darmowa wersja narzędzia Tableau do wizualizacji danych: wczytuje dane (Excel, CSV, Arkusze Google…), tworzy wykresy metodą **przeciągnij i upuść** (wymiary i miary na półki Kolumny/Wiersze), łączy je w **pulpit** z interaktywnymi filtrami i publikuje w internecie — **publicznie**, więc nie wolno tam umieszczać danych poufnych. Dobry pulpit odpowiada na konkretne pytania odbiorcy, jest czytelny i nieprzeładowany.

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

**Odpowiedzi:** 1. Wymiar to dane jakościowe/kategorie, według których dzielimy dane (np. region, kategoria produktu, data); miara to wartości liczbowe agregowane (np. sprzedaż, zysk, liczba zamówień). 2. Wykres liniowy dla zmian w czasie, słupkowy (posortowany) dla porównania kategorii. 3. Bo wszystko w Tableau Public jest dostępne publicznie (łącznie z danymi), a oceny uczniów to dane osobowe. 4. `SUM([Zysk]) / SUM([Sprzedaż])` (sformatowane jako procent). 5. Np. najważniejsze informacje u góry po lewej, ograniczona liczba wykresów i kolorów, kontekst dla liczb (porównanie z celem lub poprzednim okresem), opisy i jednostki.
