**W skrócie:** **sztuczna inteligencja (AI)** to dziedzina informatyki tworząca systemy, które wykonują zadania wymagające zwykle ludzkiej inteligencji: rozpoznawanie obrazów i mowy, rozumienie języka, przewidywanie, podejmowanie decyzji. Dzisiejsza AI to w większości **AI wąska (słaba)** — wyspecjalizowana w jednym zadaniu; **AI ogólna (silna)**, dorównująca człowiekowi we wszystkim, pozostaje celem badań. Najważniejszą gałęzią jest **uczenie maszynowe (ML)** — systemy uczą się na **danych**, zamiast działać według reguł pisanych ręcznie — a w nim **uczenie głębokie** (sieci neuronowe).

## Pojęcia — jak się mają do siebie

```text
Sztuczna inteligencja (AI)
└── Uczenie maszynowe (ML) — uczenie się z danych
    └── Uczenie głębokie (DL) — wielowarstwowe sieci neuronowe
        └── Modele generatywne — tworzą nowe treści (tekst, obraz, dźwięk)
```

| Pojęcie | Znaczenie |
|---|---|
| **AI** | ogólnie: systemy wykonujące „inteligentne” zadania (także reguły, wyszukiwanie, logika) |
| **uczenie maszynowe** | algorytmy, które poprawiają działanie na podstawie przykładów (danych) |
| **uczenie głębokie** | ML z użyciem wielowarstwowych sieci neuronowych — obrazy, mowa, tekst |
| **AI generatywna** | modele tworzące nowe treści: duże modele językowe (LLM), generatory obrazów |
| **model** | wynik uczenia — „funkcja”, która dla nowych danych zwraca przewidywanie |
| **dane treningowe** | przykłady, na których model się uczy |
| **wnioskowanie (inference)** | użycie wytrenowanego modelu do przewidywania |

## Krótka historia

| Okres | Wydarzenie |
|---|---|
| 1950 | Alan Turing — „Czy maszyny mogą myśleć?”, **test Turinga** |
| 1956 | konferencja w Dartmouth — narodziny nazwy „sztuczna inteligencja” |
| 1958 | **perceptron** Rosenblatta — pierwszy model sieci neuronowej |
| lata 70. i 80. | **systemy ekspertowe** (reguły „jeżeli… to…”), „zimy AI” — rozczarowania i spadek finansowania |
| 1997 | Deep Blue pokonuje mistrza świata w szachy |
| 2012 | przełom uczenia głębokiego w rozpoznawaniu obrazów (sieć AlexNet, konkurs ImageNet) |
| 2016 | AlphaGo pokonuje mistrza w go |
| 2017 | architektura **Transformer** — podstawa dzisiejszych modeli językowych |
| od 2022 | upowszechnienie **asystentów AI** opartych na dużych modelach językowych i generatorów obrazów |

Dlaczego teraz: **ogromne ilości danych**, **moc obliczeniowa** (karty graficzne GPU, akceleratory), **lepsze algorytmy** i otwarte biblioteki.

## Zastosowania w życiu codziennym

| Obszar | Przykład |
|---|---|
| telefon | rozpoznawanie twarzy, aparat (tryb portretowy, nocny), asystent głosowy, podpowiedzi klawiatury, tłumaczenie |
| internet | **rekomendacje** (filmy, muzyka, produkty), filtr spamu, wyszukiwarki, moderacja treści |
| komunikacja | tłumaczenie maszynowe, napisy generowane automatycznie, czatboty |
| transport | nawigacja z przewidywaniem korków, systemy wspomagania kierowcy, pojazdy autonomiczne |
| zdrowie i sport | zegarki wykrywające arytmię, analiza snu |
| dom | inteligentne głośniki, odkurzacze rozpoznające przeszkody |

## Zastosowania w branżach

| Branża | Zastosowania |
|---|---|
| **medycyna** | analiza zdjęć RTG, tomografii i dermatoskopowych, wspomaganie diagnozy, odkrywanie leków |
| **finanse** | **wykrywanie oszustw** kartowych, ocena zdolności kredytowej, handel algorytmiczny |
| **handel** | rekomendacje, prognozowanie popytu, dynamiczne ceny, analiza koszyka |
| **przemysł** | **konserwacja predykcyjna** maszyn, kontrola jakości kamerą, roboty |
| **rolnictwo** | wykrywanie chorób roślin, precyzyjne nawożenie, drony |
| **logistyka** | optymalizacja tras, sortowanie paczek, magazyny automatyczne |
| **energetyka** | prognozy zużycia i produkcji z OZE |
| **edukacja** | indywidualne ścieżki nauki, automatyczne sprawdzanie zadań |
| **IT** | asystenci programisty (podpowiadanie i wyjaśnianie kodu), wykrywanie anomalii w systemach, cyberbezpieczeństwo |

## Rodzaje zadań AI

| Zadanie | Pytanie | Przykład |
|---|---|---|
| **klasyfikacja** | do której kategorii należy? | spam / nie spam, rodzaj owocu na zdjęciu |
| **regresja** | jaka wartość liczbowa? | cena mieszkania, temperatura jutro |
| **grupowanie (klasteryzacja)** | jakie są naturalne grupy? | segmentacja klientów |
| **wykrywanie anomalii** | co odbiega od normy? | podejrzana transakcja, awaria czujnika |
| **rekomendacja** | co może się spodobać? | „klienci kupili też…” |
| **wykrywanie obiektów** | co i gdzie jest na obrazie? | pieszy na drodze |
| **przetwarzanie języka** | co znaczy tekst? | analiza sentymentu, tłumaczenie |
| **generowanie** | stwórz nową treść | tekst, obraz, kod |

## Szanse i zagrożenia

| Szanse | Zagrożenia i wyzwania |
|---|---|
| automatyzacja żmudnych zadań | **stronniczość (bias)** — model powiela uprzedzenia z danych |
| szybsza i dokładniejsza diagnostyka | **halucynacje** — przekonujące, ale nieprawdziwe odpowiedzi modeli językowych |
| personalizacja usług | **prywatność** — gromadzenie danych osobowych |
| nowe narzędzia twórcze i edukacyjne | **deepfake** i dezinformacja |
| pomoc osobom z niepełnosprawnościami (opis obrazów, mowa) | wpływ na rynek pracy |
| | **brak wyjaśnialności** — trudno powiedzieć, dlaczego model zdecydował |
| | zużycie energii przy trenowaniu dużych modeli |

**Odpowiedzialna AI**: sprawiedliwość, przejrzystość, prywatność, bezpieczeństwo, nadzór człowieka. W Unii Europejskiej obowiązuje **AI Act** — regulacja dzieląca systemy AI według **poziomu ryzyka** (niedopuszczalne, wysokie, ograniczone, minimalne) z odpowiednimi obowiązkami. Dane osobowe w projektach AI chroni też **RODO**.

## AI w pracy programisty — dobre praktyki

- traktuj odpowiedzi asystentów AI jak **propozycję**, którą trzeba **sprawdzić** (testy, dokumentacja),
- nie wklejaj do zewnętrznych narzędzi **danych poufnych** i kodu firmy bez zgody,
- rozumiej kod, który wstawiasz do projektu — odpowiadasz za niego ty,
- zwracaj uwagę na licencje i zasady pracodawcy/szkoły.

## Na egzaminie

- AI ⊃ uczenie maszynowe ⊃ uczenie głębokie; AI generatywna tworzy nowe treści.
- AI wąska (dzisiejsza) a ogólna (hipotetyczna).
- Zadania: klasyfikacja, regresja, grupowanie, wykrywanie anomalii, rekomendacje.
- Zastosowania: rekomendacje, wykrywanie oszustw, konserwacja predykcyjna, medycyna, rozpoznawanie obrazów i mowy.
- Zagrożenia: stronniczość, halucynacje, prywatność, deepfake; regulacje: AI Act, RODO.

## Sprawdź się

1. Czym różni się uczenie maszynowe od klasycznego programowania opartego na regułach?
2. Podaj po jednym przykładzie zadania klasyfikacji i regresji.
3. Czym jest stronniczość (bias) modelu i skąd się bierze?
4. Wymień trzy zastosowania AI w handlu internetowym.
5. Co oznacza, że dzisiejsza AI jest „wąska”?

**Odpowiedzi:** 1. W klasycznym programowaniu człowiek pisze reguły, a w uczeniu maszynowym algorytm sam wyznacza zależności na podstawie przykładów (danych). 2. Klasyfikacja: rozpoznanie, czy e-mail to spam; regresja: przewidywanie ceny mieszkania. 3. To systematyczne błędy lub niesprawiedliwe decyzje modelu wobec pewnych grup — zwykle wynikają z niereprezentatywnych lub uprzedzonych danych treningowych. 4. Np. rekomendacje produktów, wykrywanie oszustw płatniczych, prognozowanie popytu (także czatbot obsługi klienta, dynamiczne ceny). 5. Że systemy są wyspecjalizowane w konkretnych zadaniach i nie mają ogólnej, ludzkiej inteligencji przenoszącej się na dowolne problemy.
