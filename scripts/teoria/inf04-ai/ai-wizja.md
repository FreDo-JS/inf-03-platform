**W skrócie:** wizja komputerowa obejmuje trzy podstawowe zadania o rosnącej szczegółowości. **Klasyfikacja obrazu** odpowiada na pytanie „**co** jest na obrazie?” — jedna etykieta dla całego zdjęcia. **Wykrywanie obiektów** (detekcja) — „**co i gdzie**?”: ramki (bounding box) wokół każdego obiektu z klasą i pewnością. **Segmentacja** — „**który piksel** należy do czego?”: maska na poziomie pikseli (semantyczna — klasy, instancji — każdy obiekt osobno). Współcześnie realizują je **konwolucyjne sieci neuronowe (CNN)** i transformery wizyjne, zwykle wykorzystywane jako **gotowe, wytrenowane modele** douczane do własnego zadania.

## Trzy zadania — porównanie

| Zadanie | Wynik | Przykład | Popularne modele |
|---|---|---|---|
| **klasyfikacja** | etykieta (+ prawdopodobieństwa) dla całego obrazu | „kot: 0,94” | ResNet, MobileNet, EfficientNet, ViT |
| **wykrywanie obiektów** | lista: klasa + ramka (x, y, szerokość, wysokość) + pewność | „pies [120, 40, 200, 180] 0,88; rower […] 0,91” | YOLO, SSD, Faster R-CNN |
| **segmentacja semantyczna** | maska: każdemu pikselowi przypisana klasa (np. droga, chodnik, niebo) | pojazdy autonomiczne, zdjęcia satelitarne | U-Net, DeepLab |
| **segmentacja instancji** | osobna maska dla każdego obiektu | rozróżnienie poszczególnych osób | Mask R-CNN, YOLO-seg |
| **segmentacja panoptyczna** | połączenie obu | | |

Inne zadania: **estymacja pozy** (punkty kluczowe ciała), **rozpoznawanie twarzy**, **OCR** (rozpoznawanie tekstu), **śledzenie obiektów** w wideo, **wykrywanie anomalii** (wady produktów).

## Konwolucyjne sieci neuronowe (CNN)

```text
obraz → [konwolucja + ReLU] → [pooling] → [konwolucja + ReLU] → [pooling] → ... → [warstwy gęste] → klasy
          wykrywa krawędzie     zmniejsza     wykrywa kształty                         decyzja
```

| Warstwa | Rola |
|---|---|
| **konwolucyjna** | filtry (małe jądra, np. 3×3) przesuwane po obrazie; **sieć sama uczy się ich wartości** — pierwsze warstwy wykrywają krawędzie, kolejne tekstury, części obiektów, całe obiekty |
| **aktywacja ReLU** | nieliniowość |
| **pooling** (np. max pooling 2×2) | zmniejszenie rozdzielczości, odporność na drobne przesunięcia |
| **gęsta (w pełni połączona)** | końcowa klasyfikacja |
| **softmax** | prawdopodobieństwa klas |

Dlaczego nie zwykła sieć gęsta? Obraz 224×224×3 to ~150 tys. wejść — połączenie każdego z każdym neuronem dałoby ogromną liczbę parametrów. Konwolucja **współdzieli** wagi filtra w całym obrazie i wykorzystuje **lokalność** pikseli.

## Uczenie transferowe

Zamiast trenować od zera (miliony zdjęć, dni obliczeń), bierze się sieć **wytrenowaną wcześniej** (np. na zbiorze ImageNet: ~1,2 mln zdjęć, 1000 klas) i:
- używa jej **bez zmian**, jeśli klasy pasują,
- albo zamraża warstwy konwolucyjne i **trenuje nową końcową warstwę** na własnych klasach (setki zdjęć zamiast milionów),
- albo **dostraja (fine-tuning)** całą sieć z małym współczynnikiem uczenia.

```python
# Keras — klasyfikator własnych klas na bazie MobileNetV2
import tensorflow as tf
baza = tf.keras.applications.MobileNetV2(input_shape=(224, 224, 3), include_top=False, weights="imagenet")
baza.trainable = False                               # zamrożenie
model = tf.keras.Sequential([
    baza,
    tf.keras.layers.GlobalAveragePooling2D(),
    tf.keras.layers.Dropout(0.2),
    tf.keras.layers.Dense(3, activation="softmax"),  # 3 własne klasy
])
model.compile(optimizer="adam", loss="sparse_categorical_crossentropy", metrics=["accuracy"])
model.fit(dane_treningowe, validation_data=dane_walidacyjne, epochs=10)
```

Tak samo działa Teachable Machine.

## Wykrywanie obiektów

Wynik detektora dla jednego obiektu: **klasa**, **pewność (confidence)** i **ramka**. Typowe pojęcia:

| Pojęcie | Znaczenie |
|---|---|
| **bounding box** | prostokąt otaczający obiekt |
| **IoU** (Intersection over Union) | miara pokrycia ramki przewidzianej z prawdziwą: część wspólna / suma; IoU ≥ 0,5 często uznaje się za trafienie |
| **próg pewności** | odrzucenie detekcji o niskiej pewności (np. poniżej 0,5) |
| **NMS** (Non-Maximum Suppression) | usunięcie zdublowanych ramek tego samego obiektu |
| **mAP** | średnia precyzja — podstawowa miara jakości detektorów |
| detektory **jednoetapowe** (YOLO, SSD) | szybkie — wideo w czasie rzeczywistym |
| detektory **dwuetapowe** (Faster R-CNN) | dokładniejsze, wolniejsze |

```python
# YOLO (pakiet ultralytics) — gotowy model wykrywający 80 klas (COCO: osoba, samochód, pies...)
from ultralytics import YOLO
model = YOLO("yolov8n.pt")                       # mały, szybki model
wyniki = model("ulica.jpg")
for r in wyniki:
    for box in r.boxes:
        klasa = model.names[int(box.cls)]
        pewnosc = float(box.conf)
        x1, y1, x2, y2 = box.xyxy[0].tolist()
        print(f"{klasa}: {pewnosc:.2f} [{x1:.0f}, {y1:.0f}, {x2:.0f}, {y2:.0f}]")
```

Własny detektor trenuje się na zdjęciach z **adnotacjami** (ramki z etykietami), przygotowanymi w narzędziach typu Label Studio, CVAT, Roboflow.

## Segmentacja

```text
Obraz:              Maska segmentacji semantycznej:
[ulica z autem]  →  piksele: 0 = tło, 1 = droga, 2 = samochód, 3 = pieszy
```

- **semantyczna** — wszystkie samochody mają tę samą klasę „samochód”,
- **instancji** — każdy samochód ma własną maskę (samochód 1, samochód 2),
- miary: **IoU** dla masek, **Dice**.

Zastosowania: obrazowanie medyczne (granice guza, narządów), pojazdy autonomiczne (droga, pasy, piesi), rolnictwo (pola, chwasty), usuwanie tła na zdjęciach i w wideorozmowach, analiza zdjęć satelitarnych.

## Dane w wizji komputerowej

- **zbiory publiczne**: ImageNet (klasyfikacja), COCO (detekcja i segmentacja, 80 klas), Pascal VOC, MNIST (cyfry), CIFAR-10,
- **augmentacja danych** — sztuczne powiększenie zbioru: obroty, odbicia, przycięcia, zmiany jasności i kontrastu, szum — model staje się odporniejszy,
- **reprezentatywność**: różne warunki oświetlenia, tła, kąty, urządzenia; obiekty różnej wielkości,
- **jakość adnotacji** ma bezpośredni wpływ na jakość modelu.

## Wdrożenie na urządzeniach

Modele wizyjne często działają **na brzegu sieci (edge)** — na kamerze, telefonie, mini-komputerze — bo przesyłanie wideo do chmury jest wolne, drogie i ryzykowne dla prywatności. Narzędzia optymalizacji: **OpenVINO** (Intel: CPU, zintegrowane GPU, NPU, dawniej Neural Compute Stick 2), TensorFlow Lite, ONNX Runtime, TensorRT (NVIDIA). Mniejsze modele (MobileNet, YOLO-nano) i **kwantyzacja** (np. INT8) przyspieszają działanie.

## Etyka

- **rozpoznawanie twarzy** w przestrzeni publicznej budzi poważne wątpliwości — **AI Act** w UE mocno je ogranicza,
- **stronniczość** — model może gorzej działać dla grup słabiej reprezentowanych w danych,
- wizerunek to **dane osobowe** (RODO): zgody, anonimizacja (rozmywanie twarzy, tablic rejestracyjnych),
- przejrzystość wobec osób nagrywanych.

## Na egzaminie

- Klasyfikacja: **co** jest na obrazie (etykieta); detekcja: **co i gdzie** (ramki + pewność); segmentacja: **każdy piksel** (maska).
- CNN: warstwy konwolucyjne (filtry uczone z danych), pooling, warstwy gęste, softmax.
- Uczenie transferowe: gotowa sieć (np. MobileNet, ResNet) douczana na własnych klasach.
- Detekcja: YOLO/SSD (szybkie), IoU, próg pewności, NMS; segmentacja: semantyczna a instancji.
- Augmentacja danych zwiększa odporność modelu.

## Sprawdź się

1. Czym różni się klasyfikacja obrazu od wykrywania obiektów?
2. Jaką informację zwraca detektor dla każdego wykrytego obiektu?
3. Czym różni się segmentacja semantyczna od segmentacji instancji?
4. Ramka przewidziana i prawdziwa mają część wspólną 40 px², a ich suma (pole łączne) wynosi 100 px². Ile wynosi IoU?
5. Dlaczego przy małym zbiorze zdjęć stosuje się uczenie transferowe?

**Odpowiedzi:** 1. Klasyfikacja przypisuje jedną etykietę całemu obrazowi, wykrywanie obiektów znajduje wiele obiektów i podaje dla każdego klasę oraz położenie (ramkę). 2. Klasę, pewność (prawdopodobieństwo) i współrzędne ramki. 3. Semantyczna przypisuje każdemu pikselowi klasę (wszystkie obiekty tej samej klasy razem), instancji rozróżnia poszczególne obiekty tej samej klasy osobnymi maskami. 4. IoU = 40 / 100 = 0,4. 5. Bo gotowa sieć już umie rozpoznawać ogólne cechy obrazów (krawędzie, tekstury, kształty), więc do nauczenia nowych klas wystarczy niewiele przykładów i krótki trening.
