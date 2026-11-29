**W skrócie:** **przetwarzanie języka naturalnego (NLP, Natural Language Processing)** to dziedzina AI, w której komputery analizują, rozumieją i generują ludzki język — tekst i mowę. Typowy przebieg: **przygotowanie tekstu** (tokenizacja, małe litery, usuwanie słów nieistotnych, lematyzacja) → **reprezentacja liczbowa** (worek słów, **TF-IDF**, **osadzenia słów / embeddings**) → **model** (klasyfikator, sieć neuronowa, **transformer**). Zadania NLP to m.in. **analiza sentymentu**, klasyfikacja tekstu (spam), rozpoznawanie nazw własnych, **tłumaczenie maszynowe**, streszczanie, odpowiadanie na pytania, **czatboty**, rozpoznawanie i synteza mowy. Dzisiejsze **duże modele językowe (LLM)** to transformery trenowane na ogromnych zbiorach tekstów.

## Zadania NLP

| Zadanie | Przykład |
|---|---|
| **klasyfikacja tekstu** | spam / nie spam, kategoria zgłoszenia, temat artykułu |
| **analiza sentymentu** | czy opinia jest pozytywna, negatywna, neutralna |
| **rozpoznawanie nazw własnych (NER)** | wyszukanie osób, firm, miejsc, dat w tekście |
| **tłumaczenie maszynowe** | polski → angielski |
| **streszczanie** | skrócenie długiego dokumentu |
| **odpowiadanie na pytania** | odpowiedź na podstawie dokumentu |
| **czatboty i asystenci** | obsługa klienta, pomoc techniczna |
| **wyszukiwanie semantyczne** | wyniki według znaczenia, a nie tylko słów kluczowych |
| **rozpoznawanie mowy (ASR)** | mowa → tekst (napisy, dyktowanie) |
| **synteza mowy (TTS)** | tekst → mowa (czytniki, asystenci głosowi) |
| **generowanie tekstu** | podpowiedzi, odpowiedzi, kod |

## Dlaczego język jest trudny

- **wieloznaczność**: „zamek” (budowla, w drzwiach, błyskawiczny), „Widziałem człowieka z lornetką”,
- **odmiana** — w polskim jedno słowo ma wiele form (kot, kota, kotu, kotem, kotów…),
- **kontekst, ironia, sarkazm** („No świetnie, znowu nie działa”),
- literówki, skróty, emotikony, język potoczny,
- zmienność języka w czasie i między dziedzinami.

## Przygotowanie tekstu

| Krok | Opis | Przykład |
|---|---|---|
| **normalizacja** | małe litery, usunięcie znaków specjalnych, ujednolicenie | „Super!!!” → „super” |
| **tokenizacja** | podział na jednostki (słowa, zdania, części słów) | „Ala ma kota.” → [„Ala”, „ma”, „kota”, „.”] |
| **usuwanie stop words** | pominięcie częstych, mało znaczących słów | „i”, „w”, „na”, „jest”, „się” |
| **stemming** | obcięcie końcówek do rdzenia (prosto, mechanicznie) | „programowanie”, „programista” → „program” |
| **lematyzacja** | sprowadzenie do formy słownikowej (z analizą gramatyczną) | „kotami” → „kot”, „byłem” → „być” |
| **n-gramy** | ciągi n kolejnych słów | „nie polecam” (2-gram) — ważne dla sentymentu |

W językach fleksyjnych jak polski **lematyzacja** jest szczególnie ważna (narzędzia: spaCy z modelem polskim, Morfeusz, Stanza).

```python
import re
tekst = "Produkt jest ŚWIETNY, ale dostawa trwała 5 dni!!!"
tekst = tekst.lower()
tekst = re.sub(r"[^a-ząćęłńóśźż\s]", "", tekst)
tokeny = tekst.split()
stop = {"jest", "ale", "i", "w", "na", "się"}
tokeny = [t for t in tokeny if t not in stop]
print(tokeny)          # ['produkt', 'świetny', 'dostawa', 'trwała', 'dni']
```

## Reprezentacja tekstu liczbami

Modele operują na liczbach, więc tekst trzeba **zwektoryzować**.

### Worek słów (Bag of Words)

Słownik wszystkich słów; dokument = wektor liczby wystąpień każdego słowa. Pomija kolejność słów.

| | dobry | zły | produkt | polecam | nie |
|---|---|---|---|---|---|
| „dobry produkt polecam” | 1 | 0 | 1 | 1 | 0 |
| „zły produkt nie polecam” | 0 | 1 | 1 | 1 | 1 |

### TF-IDF

Waży słowa: **TF** (jak często słowo występuje w dokumencie) × **IDF** (jak rzadkie jest w całym zbiorze). Słowa częste wszędzie („produkt”) dostają niską wagę, charakterystyczne („rewelacyjny”) — wysoką.

### Osadzenia słów (word embeddings)

Każde słowo (lub fragment tekstu) to **gęsty wektor** (np. 300 liczb) wyuczony tak, że **słowa o podobnym znaczeniu mają podobne wektory**: „król” − „mężczyzna” + „kobieta” ≈ „królowa”. Metody: Word2Vec, GloVe, fastText, a współcześnie **osadzenia kontekstowe** z transformerów — ten sam wyraz („zamek”) ma inny wektor zależnie od zdania. Osadzenia całych zdań służą do **wyszukiwania semantycznego** (podobieństwo kosinusowe wektorów).

## Klasyfikacja tekstu — przykład (analiza sentymentu)

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report

opinie = ["Świetny produkt, polecam", "Fatalna jakość, nie polecam",
          "Szybka dostawa i dobra cena", "Zepsuł się po tygodniu", ...]
etykiety = [1, 0, 1, 0, ...]          # 1 = pozytywna, 0 = negatywna

X_tr, X_te, y_tr, y_te = train_test_split(opinie, etykiety, test_size=0.2, random_state=42)
model = make_pipeline(TfidfVectorizer(ngram_range=(1, 2), lowercase=True),
                      LogisticRegression(max_iter=1000))
model.fit(X_tr, y_tr)
print(classification_report(y_te, model.predict(X_te)))
print(model.predict(["Bardzo dobry, ale drogi"]))
```

`ngram_range=(1, 2)` uwzględnia pary słów — dzięki temu „nie polecam” różni się od „polecam”.

## Modele językowe i transformery

| Etap rozwoju | Idea |
|---|---|
| reguły, słowniki | ręcznie zapisane wzorce gramatyczne |
| modele statystyczne (n-gramy) | prawdopodobieństwo następnego słowa na podstawie poprzednich |
| sieci rekurencyjne (RNN, LSTM) | przetwarzanie tekstu słowo po słowie z „pamięcią” |
| **transformer** (2017) | mechanizm **uwagi (attention)** — każde słowo „patrzy” na wszystkie inne w zdaniu; równoległe przetwarzanie |
| **duże modele językowe (LLM)** | transformery z miliardami parametrów trenowane na ogromnych zbiorach tekstów; generują tekst, odpowiadają, tłumaczą, piszą kod |

Dwa główne typy transformerów: **koder** (rozumienie tekstu — klasyfikacja, NER; np. BERT, a dla polskiego HerBERT) i **dekoder** (generowanie tekstu — modele generatywne). Model generatywny przewiduje **następny token** (fragment słowa) na podstawie dotychczasowego tekstu.

```python
# Hugging Face Transformers — gotowy model sentymentu
from transformers import pipeline
analiza = pipeline("sentiment-analysis",
                   model="nlptown/bert-base-multilingual-uncased-sentiment")
print(analiza("Obsługa była bardzo miła, polecam!"))
```

**Ograniczenia LLM**: **halucynacje** (pewne siebie, nieprawdziwe odpowiedzi), wiedza ograniczona datą danych treningowych, stronniczość, wrażliwość na sformułowanie polecenia (**prompt**). Techniki: **RAG** (dołączanie do zapytania fragmentów z własnej bazy dokumentów), weryfikacja źródeł, nadzór człowieka.

## Narzędzia NLP w Pythonie

| Biblioteka | Zastosowanie |
|---|---|
| **NLTK** | nauka i klasyczne NLP: tokenizacja, stemming, korpusy |
| **spaCy** | szybkie przetwarzanie produkcyjne: tokenizacja, lematyzacja, NER, modele dla języka polskiego |
| **scikit-learn** | wektoryzacja (CountVectorizer, TF-IDF) i klasyfikatory |
| **Hugging Face Transformers** | tysiące gotowych modeli transformerowych |
| **gensim** | Word2Vec, modele tematów |
| **OpenVINO** | szybkie wnioskowanie modeli językowych na sprzęcie Intela |

## Mowa

- **ASR (automatyczne rozpoznawanie mowy)**: dźwięk → spektrogram → model → tekst (np. Whisper),
- **TTS (synteza mowy)**: tekst → mowa,
- asystent głosowy = ASR + NLP (zrozumienie intencji) + odpowiedź + TTS.

## Etyka

- teksty mogą zawierać **dane osobowe** — anonimizacja (NER pomaga wykryć nazwiska, adresy),
- modele przejmują **stereotypy** z danych treningowych,
- generowane treści mogą wprowadzać w błąd — oznaczanie treści generowanych, weryfikacja faktów,
- prawa autorskie do tekstów użytych w treningu.

## Na egzaminie

- NLP: analiza i generowanie języka naturalnego (tekst, mowa).
- Przygotowanie: tokenizacja, małe litery, stop words, stemming/lematyzacja, n-gramy.
- Reprezentacja: worek słów, **TF-IDF**, **osadzenia (embeddings)** — podobne znaczenie = podobne wektory.
- Zadania: sentyment, klasyfikacja, NER, tłumaczenie, streszczanie, czatboty, ASR/TTS.
- Transformer (mechanizm uwagi) → duże modele językowe; ryzyko halucynacji.

## Sprawdź się

1. Czym różni się stemming od lematyzacji?
2. Dlaczego w analizie sentymentu warto uwzględniać 2-gramy?
3. Jaką wagę w TF-IDF dostanie słowo występujące we wszystkich dokumentach zbioru i dlaczego?
4. Co oznacza, że osadzenia słów „król” i „królowa” są do siebie podobne?
5. Czym są halucynacje modeli językowych i jak ograniczać ich skutki?

**Odpowiedzi:** 1. Stemming mechanicznie obcina końcówki do rdzenia (może dać formę nieistniejącą), lematyzacja sprowadza słowo do poprawnej formy słownikowej na podstawie analizy gramatycznej. 2. Bo pary słów zmieniają znaczenie — „nie polecam” ma przeciwny sentyment niż samo „polecam”. 3. Niską — IDF jest bliski zeru, bo słowo nie odróżnia dokumentów od siebie. 4. Że ich wektory leżą blisko siebie w przestrzeni osadzeń (duże podobieństwo kosinusowe), bo słowa występują w podobnych kontekstach i mają zbliżone znaczenie. 5. To przekonująco brzmiące, ale nieprawdziwe odpowiedzi; ogranicza się je weryfikacją źródeł, dostarczaniem modelowi wiarygodnych dokumentów (RAG) i nadzorem człowieka.
