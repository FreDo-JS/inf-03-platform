**W skrócie:** **Teachable Machine** to darmowe narzędzie Google działające w przeglądarce, które pozwala **wytrenować model uczenia maszynowego bez pisania kodu**: rozpoznawanie **obrazów**, **dźwięków** lub **póz ciała**. Tworzy się **klasy** (kategorie), dodaje do nich **przykłady** z kamery, mikrofonu lub plików, klika **„Trenuj model”**, testuje na żywo i **eksportuje** model (TensorFlow.js do strony WWW, TensorFlow/Keras do Pythona, TensorFlow Lite do aplikacji mobilnych i urządzeń). Pod spodem działa **uczenie transferowe** — douczanie gotowej sieci, wytrenowanej wcześniej na milionach obrazów.

## Rodzaje projektów

| Projekt | Dane wejściowe | Przykłady zastosowań |
|---|---|---|
| **Image Project** (obrazy) | zdjęcia z kamery lub pliki | rozpoznawanie gestów dłoni, owoców, odpadów do segregacji, maseczki na twarzy |
| **Audio Project** (dźwięki) | nagrania z mikrofonu (próbki ok. 1 s) | komendy głosowe, klaśnięcie, dźwięki instrumentów, „szum tła” |
| **Pose Project** (pozy) | punkty kluczowe sylwetki z kamery | ćwiczenia (przysiad / stanie), postawa przy biurku, gry ruchowe |

## Przebieg pracy

1. **Wybierz projekt** (np. Image Project → model standardowy).
2. **Utwórz klasy** — nazwij je (np. „Papier”, „Plastik”, „Szkło”, „Tło”).
3. **Zbierz przykłady** do każdej klasy:
   - nagrywaj kamerą (przytrzymaj przycisk — powstaje seria zdjęć) albo wgraj pliki,
   - zadbaj o **różnorodność**: różne kąty, odległości, oświetlenie, tła, osoby,
   - podobna **liczba przykładów** w każdej klasie (zrównoważone dane),
   - dodaj klasę **„tło / nic”** — inaczej model zawsze wskaże jedną z „właściwych” klas.
4. **Trenuj model** — przycisk „Train Model”; w ustawieniach zaawansowanych: liczba **epok**, **rozmiar partii (batch size)**, **współczynnik uczenia**.
5. **Testuj** w podglądzie — pasek pewności (**confidence**) dla każdej klasy.
6. **Popraw** — dodaj przykłady dla klas, które się mylą, i trenuj ponownie.
7. **Eksportuj** model albo zapisz projekt (np. na Dysku Google).

Ważne: dane przy trenowaniu w Teachable Machine **pozostają w przeglądarce** (trening odbywa się lokalnie), dopóki sam nie opublikujesz modelu.

## Jak to działa — uczenie transferowe

Trenowanie sieci rozpoznającej obrazy od zera wymaga milionów zdjęć i dużej mocy obliczeniowej. Teachable Machine bierze **gotową sieć** (MobileNet), wytrenowaną na ogromnym zbiorze obrazów, która już „umie widzieć” krawędzie, tekstury i kształty, i **douczana jest tylko ostatnia część** — na twoich kilkudziesięciu przykładach. Dlatego wystarczy mało danych i kilkanaście sekund treningu.

```text
[gotowa sieć MobileNet — zamrożona]  →  cechy obrazu  →  [nowa mała warstwa — trenowana na Twoich klasach]
```

## Ustawienia zaawansowane

| Parametr | Znaczenie | Wskazówka |
|---|---|---|
| **epoki** | ile razy model przejdzie przez wszystkie przykłady | za mało — niedouczenie; za dużo — przeuczenie |
| **rozmiar partii** | ile przykładów naraz | domyślny zwykle wystarcza |
| **współczynnik uczenia** | wielkość kroku zmiany wag | zmieniaj ostrożnie |
| **Under the hood** | wykres dokładności i straty dla danych treningowych i testowych (część przykładów jest odkładana do testu) | jeśli dokładność treningowa ~100%, a testowa niska — przeuczenie |

Podgląd **macierzy pomyłek** i dokładności dla każdej klasy pokazuje, które klasy model myli ze sobą.

## Eksport i użycie modelu

| Format | Gdzie |
|---|---|
| **TensorFlow.js** | strona WWW / React — model działa w przeglądarce; można też go hostować (link) |
| **TensorFlow (Keras .h5 / SavedModel)** | Python — dalsza praca, aplikacje serwerowe |
| **TensorFlow Lite** | Android, urządzenia wbudowane, mikrokontrolery |

Przykład użycia w JavaScripcie (biblioteka `@teachablemachine/image`):

```javascript
import * as tmImage from "@teachablemachine/image";

const URL = "https://teachablemachine.withgoogle.com/models/XXXXXXX/";
const model = await tmImage.load(URL + "model.json", URL + "metadata.json");

const wynik = await model.predict(document.getElementById("kamera"));   // element img/video/canvas
// [{ className: "Papier", probability: 0.91 }, { className: "Plastik", probability: 0.06 }, ...]
const najlepszy = wynik.reduce((a, b) => (a.probability > b.probability ? a : b));
console.log(`${najlepszy.className}: ${(najlepszy.probability * 100).toFixed(1)}%`);
```

W Pythonie (Keras):

```python
from tensorflow.keras.models import load_model
from PIL import Image, ImageOps
import numpy as np

model = load_model("keras_model.h5", compile=False)
klasy = open("labels.txt").read().splitlines()

obraz = ImageOps.fit(Image.open("test.jpg").convert("RGB"), (224, 224))
dane = (np.asarray(obraz, dtype=np.float32) / 127.5) - 1      # normalizacja do -1…1
pred = model.predict(dane[np.newaxis, ...])
print(klasy[np.argmax(pred)], pred.max())
```

## Typowe problemy i jak je rozwiązać

| Problem | Przyczyna | Rozwiązanie |
|---|---|---|
| model rozpoznaje **tło**, a nie obiekt | wszystkie zdjęcia klasy A na tym samym tle | różne tła w każdej klasie; klasa „tło” |
| jedna klasa wygrywa prawie zawsze | dużo więcej przykładów tej klasy | wyrównaj liczbę przykładów |
| działa u mnie, nie działa u kolegi | dane tylko z jednej osoby / jednego oświetlenia | zbierz dane od różnych osób, w różnych warunkach |
| niska pewność przy wszystkich klasach | klasy podobne do siebie lub za mało przykładów | więcej i bardziej zróżnicowanych przykładów, połączenie zbyt podobnych klas |
| świetnie na treningu, słabo na nowych danych | przeuczenie | mniej epok, więcej danych |

To doskonała lekcja ogólnej zasady: **jakość modelu zależy przede wszystkim od jakości danych** („garbage in, garbage out”).

## Etyka i prywatność

- zbierając zdjęcia lub nagrania innych osób — **zgoda** (wizerunek i głos to dane osobowe),
- nie publikuj modelu wytrenowanego na danych osób bez ich wiedzy,
- pamiętaj o **stronniczości** — model wytrenowany na jednej grupie osób może gorzej działać dla innych.

## Na egzaminie

- Teachable Machine: model ML w przeglądarce **bez kodu** — obrazy, dźwięki, pozy.
- Kroki: klasy → przykłady → trening → test → eksport.
- Dane zróżnicowane i zrównoważone; klasa „tło”.
- Działa dzięki **uczeniu transferowemu** (douczanie gotowej sieci, np. MobileNet).
- Eksport: TensorFlow.js (web), Keras (Python), TensorFlow Lite (mobile).

## Sprawdź się

1. Jakie trzy rodzaje projektów można utworzyć w Teachable Machine?
2. Dlaczego warto dodać klasę „tło” w modelu rozpoznającym gesty?
3. Model rozpoznaje „jabłko” tylko na białym blacie. Co jest przyczyną i jak to poprawić?
4. Czym jest uczenie transferowe i dlaczego pozwala trenować na małej liczbie zdjęć?
5. W jakim formacie wyeksportujesz model do aplikacji webowej?

**Odpowiedzi:** 1. Obrazy (Image), dźwięki (Audio), pozy ciała (Pose). 2. Żeby model miał możliwość odpowiedzieć „brak gestu” — bez niej zawsze przypisze obraz do któregoś z gestów. 3. Wszystkie przykłady miały to samo tło, więc model nauczył się tła zamiast obiektu; trzeba dodać zdjęcia jabłek na różnych tłach i w różnych warunkach. 4. Douczanie gotowej sieci wytrenowanej wcześniej na ogromnym zbiorze danych — sieć już rozpoznaje ogólne cechy obrazów, więc wystarczy dopasować ostatnią warstwę do nowych klas. 5. TensorFlow.js.
