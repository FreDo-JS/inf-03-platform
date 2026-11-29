**W skrócie:** trzy klasyczne komercyjne zastosowania uczenia maszynowego to: **systemy rekomendacyjne** (sklepy, serwisy wideo i muzyczne — „może ci się spodobać”), **konserwacja predykcyjna** (przewidywanie awarii maszyn na podstawie danych z czujników, zanim nastąpią) i **wykrywanie oszustw** (płatności kartą, wyłudzenia, fałszywe konta). Łączy je praca na dużych ilościach danych, ocena **prawdopodobieństwa** zamiast sztywnych reguł i mierzalna wartość biznesowa: większa sprzedaż, mniej przestojów, mniejsze straty. Każde ma też swoje wyzwania: **zimny start**, **niezrównoważone klasy**, koszt fałszywych alarmów, prywatność i wyjaśnialność.

## Systemy rekomendacyjne

**Cel:** zaproponować użytkownikowi produkty, filmy, muzykę, artykuły, które go zainteresują — zwiększając zaangażowanie i sprzedaż.

| Podejście | Idea | Przykład |
|---|---|---|
| **filtrowanie oparte na treści** (content-based) | polecaj elementy **podobne do tych, które użytkownik lubił** (według cech: gatunek, autor, opis) | „Oglądałeś kryminały skandynawskie → kolejny kryminał skandynawski” |
| **filtrowanie kolaboratywne** (collaborative filtering) | polecaj to, co lubili **użytkownicy o podobnym guście** | „Osoby, które kupiły ten produkt, kupiły też…” |
| **hybrydowe** | połączenie obu + popularność, kontekst (pora dnia, urządzenie, lokalizacja) | większość dużych serwisów |
| **reguły asocjacyjne** | analiza koszyka: co kupuje się razem | chleb → masło; ładowarka do telefonu |
| **głębokie uczenie** | osadzenia (embeddings) użytkowników i produktów, modele sekwencyjne | rekomendacje wideo na podstawie historii oglądania |

Dane: **jawne** (oceny, polubienia) i **niejawne** (kliknięcia, czas oglądania, zakupy, dodanie do koszyka) — niejawnych jest znacznie więcej.

Macierz **użytkownik × produkt** jest zwykle **rzadka** (każdy ocenił ułamek oferty) — model przewiduje brakujące wartości.

```python
# prosta rekomendacja „podobne produkty” — podobieństwo kosinusowe opisów
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

opisy = ["laptop 15 cali do gier", "laptop biurowy lekki 14 cali",
         "mysz bezprzewodowa do gier", "klawiatura mechaniczna do gier"]
macierz = TfidfVectorizer().fit_transform(opisy)
podob = cosine_similarity(macierz[0], macierz).flatten()
print(podob.argsort()[::-1][1:3])      # dwa produkty najbardziej podobne do pierwszego
```

**Wyzwania:**
- **zimny start** — nowy użytkownik lub nowy produkt bez historii (rozwiązanie: popularne pozycje, ankieta preferencji, cechy treści),
- **bańka filtrująca** — polecanie ciągle tego samego; potrzebna różnorodność i elementy nowe,
- **skala** — miliony użytkowników i produktów,
- **prywatność** — profilowanie wymaga przejrzystości i zgód (RODO).

**Ocena:** precyzja/czułość wśród top-N poleceń, współczynnik kliknięć (CTR), konwersja, **testy A/B** na żywych użytkownikach.

## Konserwacja predykcyjna

**Cel:** przewidzieć awarię maszyny **zanim** nastąpi i zaplanować serwis we właściwym momencie.

| Strategia | Opis | Wada |
|---|---|---|
| **reaktywna** | naprawa po awarii | nieplanowane przestoje, wysokie koszty, ryzyko |
| **prewencyjna** | serwis według kalendarza (np. co 1000 h) | wymiana sprawnych części, a awarie i tak się zdarzają |
| **predykcyjna** | serwis, gdy dane wskazują rosnące ryzyko awarii | wymaga czujników, danych i modelu |

Dane: czujniki **IoT** — drgania, temperatura, ciśnienie, prąd, obroty, dźwięk; historia awarii i napraw; warunki pracy.

Podejścia:
- **klasyfikacja**: „czy maszyna ulegnie awarii w ciągu najbliższych N dni?” (tak/nie),
- **regresja**: przewidywanie **pozostałego czasu życia (RUL)** części,
- **wykrywanie anomalii**: model uczy się „normalnej” pracy i alarmuje przy odchyleniach (przydatne, gdy awarii w danych jest bardzo mało).

```python
# cechy z okna czasowego czujnika drgań i model klasyfikacji
df["drgania_sr_24h"] = df["drgania"].rolling(24).mean()
df["drgania_max_24h"] = df["drgania"].rolling(24).max()
df["temp_trend"] = df["temperatura"].diff(24)

from sklearn.ensemble import RandomForestClassifier
X = df[["drgania_sr_24h", "drgania_max_24h", "temp_trend", "godziny_pracy"]].dropna()
y = df.loc[X.index, "awaria_w_7_dni"]
model = RandomForestClassifier(class_weight="balanced", random_state=42).fit(X, y)
```

Korzyści: mniej nieplanowanych przestojów, dłuższa żywotność urządzeń, mniejsze zapasy części, bezpieczeństwo. Zastosowania: fabryki, energetyka (turbiny wiatrowe), kolej, lotnictwo, windy, serwerownie.

**Wyzwania:** mało przykładów awarii (niezrównoważone klasy), jakość i kalibracja czujników, różne typy maszyn, koszt fałszywych alarmów (niepotrzebne zatrzymania) a koszt przeoczeń (awaria).

## Wykrywanie oszustw

**Cel:** wychwycić podejrzane transakcje, wnioski kredytowe, rejestracje kont, roszczenia ubezpieczeniowe — w czasie rzeczywistym, zanim powstanie strata.

Cechy (przykłady dla transakcji kartą):
- kwota w porównaniu z typowymi wydatkami klienta,
- **lokalizacja** i odległość od poprzedniej transakcji (płatność w dwóch krajach w ciągu godziny),
- pora dnia, kategoria sklepu, nowe urządzenie lub przeglądarka,
- **częstotliwość** — wiele drobnych transakcji w krótkim czasie (testowanie skradzionej karty),
- historia sprzedawcy.

Podejścia:
- **reguły** (np. blokada powyżej limitu, kraje wysokiego ryzyka) — proste, ale łatwe do obejścia,
- **klasyfikacja nadzorowana** na historycznych oszustwach (las losowy, gradient boosting, sieci neuronowe),
- **wykrywanie anomalii** (Isolation Forest, autoenkodery) — wykrywa nowe schematy oszustw,
- **analiza grafów** — powiązania kont, urządzeń, adresów (siatki wyłudzeń),
- połączenie: model wylicza **wynik ryzyka**, a reguły decydują o akcji (przepuść / dodatkowa weryfikacja SMS / blokada / analityk).

```python
from sklearn.ensemble import IsolationForest
iso = IsolationForest(contamination=0.01, random_state=42)    # ok. 1% anomalii
df["anomalia"] = iso.fit_predict(df[["kwota", "odleglosc_km", "transakcje_1h"]])   # -1 = podejrzana
```

**Wyzwania:**
- **skrajnie niezrównoważone klasy** (oszustwa to ułamek procenta) — dokładność jest bezużyteczna; liczy się **czułość, precyzja, AUC**, a także koszt finansowy błędów,
- **koszt fałszywych alarmów** — zablokowana karta uczciwego klienta to utracona sprzedaż i frustracja,
- **zmienność** — oszuści dostosowują się, model trzeba ciągle aktualizować (dryf),
- **czas** — decyzja w milisekundach,
- **wyjaśnialność** — klient i regulator mogą pytać, dlaczego transakcję zablokowano.

## Porównanie

| | Rekomendacje | Konserwacja predykcyjna | Wykrywanie oszustw |
|---|---|---|---|
| typ zadania | ranking, przewidywanie oceny | klasyfikacja, regresja (RUL), anomalie | klasyfikacja, anomalie |
| dane | historia zachowań użytkowników | czujniki IoT, historia awarii | transakcje, urządzenia, lokalizacje |
| główne wyzwanie | zimny start, różnorodność | mało przykładów awarii | skrajnie niezrównoważone klasy, zmienność |
| koszt błędu | nietrafione polecenie | przestój albo zbędny serwis | strata finansowa albo zablokowany klient |
| miary biznesowe | CTR, konwersja, przychód | dostępność maszyn, koszt serwisu | wykryte straty, odsetek fałszywych alarmów |

## Inne zastosowania komercyjne (dla szerszego obrazu)

- **prognozowanie popytu** — zapasy w sklepach i magazynach,
- **dynamiczne ceny** — bilety lotnicze, hotele,
- **przewidywanie odejść klientów (churn)** — oferta utrzymaniowa,
- **ocena ryzyka kredytowego**,
- **czatboty** obsługi klienta,
- **kontrola jakości** wizyjna na liniach produkcyjnych,
- **optymalizacja tras** w logistyce,
- **analiza dokumentów** (OCR + NLP: faktury, umowy).

## Odpowiedzialne wdrożenie

- **AI Act** — część systemów (np. ocena zdolności kredytowej osób) to systemy **wysokiego ryzyka** z obowiązkami przejrzystości i nadzoru,
- **RODO** — profilowanie, prawo do informacji i do sprzeciwu, decyzje automatyczne,
- **sprawiedliwość** — sprawdzanie, czy model nie dyskryminuje grup klientów,
- **nadzór człowieka** przy decyzjach o istotnych skutkach (blokada konta, odmowa kredytu).

## Na egzaminie

- Rekomendacje: filtrowanie **oparte na treści** (podobne elementy) i **kolaboratywne** (podobni użytkownicy); problem zimnego startu.
- Konserwacja predykcyjna: dane z czujników → przewidywanie awarii / pozostałego czasu życia → serwis przed awarią.
- Wykrywanie oszustw: klasyfikacja i wykrywanie anomalii, wynik ryzyka, decyzja w czasie rzeczywistym.
- Niezrównoważone klasy → czułość, precyzja, AUC zamiast dokładności; koszt fałszywych alarmów.
- Etyka i prawo: RODO, AI Act, nadzór człowieka.

## Sprawdź się

1. Czym różni się filtrowanie oparte na treści od kolaboratywnego?
2. Na czym polega problem zimnego startu i jak go łagodzić?
3. Jakie dane wykorzystuje konserwacja predykcyjna i czym różni się od prewencyjnej?
4. Dlaczego przy wykrywaniu oszustw dokładność modelu nie jest dobrą miarą?
5. Podaj trzy cechy transakcji, które mogą wskazywać na oszustwo.

**Odpowiedzi:** 1. Oparte na treści poleca elementy podobne (według cech) do tych, które użytkownik lubił; kolaboratywne poleca to, co lubili użytkownicy o podobnych preferencjach. 2. Brak historii dla nowego użytkownika lub produktu; łagodzi się go poleceniami popularnych pozycji, ankietą preferencji i wykorzystaniem cech treści. 3. Dane z czujników (drgania, temperatura, ciśnienie, prąd) i historię awarii; prewencyjna serwisuje według stałego harmonogramu, predykcyjna — gdy dane wskazują rosnące ryzyko awarii. 4. Oszustw jest bardzo mało (np. 0,1%), więc model uznający wszystko za uczciwe ma ~99,9% dokładności, a nie wykrywa żadnego oszustwa — ważne są czułość, precyzja i AUC. 5. Np. nietypowo wysoka kwota, transakcja w odległym kraju krótko po poprzedniej, wiele transakcji w krótkim czasie, nowe urządzenie, nietypowa pora.
