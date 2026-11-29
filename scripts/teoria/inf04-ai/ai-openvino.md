**W skrócie:** **wnioskowanie (inference)** to uruchamianie **już wytrenowanego** modelu na nowych danych — np. rozpoznawanie obiektów w obrazie z kamery. **OpenVINO** (Open Visual Inference and Neural network Optimization) to darmowy, otwartoźródłowy zestaw narzędzi firmy **Intel**, który **optymalizuje** modele (z TensorFlow, PyTorch, ONNX, PaddlePaddle) i uruchamia je szybko na sprzęcie Intela: **CPU**, zintegrowanym **GPU**, **NPU** w nowych procesorach, a w starszych wersjach także na **Intel Neural Compute Stick 2 (NCS2)** — akceleratorze USB z układem VPU Myriad X. Dzięki temu AI działa **na brzegu sieci (edge)**: lokalnie, bez chmury, z małym opóźnieniem i lepszą prywatnością.

## Trening a wnioskowanie

| | Trening | Wnioskowanie |
|---|---|---|
| cel | nauczyć model (dobrać wagi) | użyć modelu do przewidywania |
| dane | duży zbiór z etykietami | pojedyncze nowe przykłady (klatki wideo, zdjęcia) |
| obliczenia | bardzo duże, wiele epok, propagacja wsteczna | tylko przejście w przód |
| sprzęt | serwery z GPU/TPU, chmura | komputer, kamera, mini-PC, telefon, akcelerator |
| priorytet | dokładność | **szybkość (opóźnienie)**, przepustowość, zużycie energii |

## Edge AI — dlaczego lokalnie

- **małe opóźnienie** — decyzja w milisekundach (robot, linia produkcyjna, pojazd),
- **prywatność** — obraz z kamery nie opuszcza urządzenia,
- **brak zależności od internetu** i kosztów transferu,
- **niższe zużycie energii** niż przesyłanie wideo do chmury.

Przykłady: inteligentne kamery w sklepie (liczenie klientów), kontrola jakości na taśmie, monitoring ruchu, urządzenia medyczne, roboty edukacyjne.

## Jak działa OpenVINO

```text
Model z frameworka            Konwersja / optymalizacja         Uruchomienie (OpenVINO Runtime)
(TensorFlow, PyTorch,   →     → format pośredni IR          →    Core → compile_model(urządzenie)
 ONNX, PaddlePaddle)            (.xml — struktura,                 → infer → wynik
                                 .bin — wagi)
```

| Element | Rola |
|---|---|
| **konwersja modelu** | dawniej narzędzie *Model Optimizer* (`mo`), dziś funkcja `ov.convert_model` / polecenie `ovc`; usuwa zbędne operacje, łączy warstwy |
| **IR (Intermediate Representation)** | format modelu OpenVINO: `model.xml` (architektura) + `model.bin` (wagi) |
| **OpenVINO Runtime** | silnik wnioskowania z wtyczkami dla urządzeń |
| **urządzenia (device)** | `CPU`, `GPU`, `NPU`, `AUTO` (automatyczny wybór); w starszych wersjach `MYRIAD` dla NCS2 |
| **NNCF** | kompresja: **kwantyzacja** do INT8 — mniejszy i szybszy model przy niewielkiej utracie dokładności |
| **Open Model Zoo / modele OpenVINO** | zbiór gotowych, zoptymalizowanych modeli (wykrywanie osób, twarzy, pojazdów, pozy, tekstu) |
| **benchmark_app** | narzędzie do pomiaru wydajności (klatki na sekundę, opóźnienie) |
| **OpenVINO Notebooks** | gotowe notatniki Jupyter z przykładami |

## Instalacja i przykład w Pythonie

```bash
pip install openvino
```

```python
import openvino as ov
import numpy as np
import cv2

core = ov.Core()
print(core.available_devices)              # np. ['CPU', 'GPU'] (lub 'NPU')

# 1. konwersja modelu (np. z ONNX) i zapis w formacie IR
model = ov.convert_model("mobilenet_v2.onnx")
ov.save_model(model, "mobilenet_v2.xml")   # powstaje .xml + .bin

# 2. wczytanie i kompilacja na wybrane urządzenie
model = core.read_model("mobilenet_v2.xml")
skompilowany = core.compile_model(model, "AUTO")     # lub "CPU", "GPU", "NPU"
wyjscie = skompilowany.output(0)

# 3. przygotowanie obrazu do wymagań wejścia modelu
img = cv2.imread("kot.jpg")
img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
img = cv2.resize(img, (224, 224)).astype(np.float32) / 255.0
wejscie = np.expand_dims(img.transpose(2, 0, 1), 0)  # z (H, W, C) na (1, C, H, W) — jeśli model tego wymaga

# 4. wnioskowanie
wynik = skompilowany([wejscie])[wyjscie]
klasa = int(np.argmax(wynik))
print("Klasa:", klasa, "pewność:", float(np.max(wynik)))
```

Kluczowe: dane wejściowe muszą mieć **kształt, kolejność kanałów, typ i normalizację** zgodne z opisem modelu (np. `[1, 3, 224, 224]`, RGB, wartości 0–1). Najczęstsze błędy wnioskowania to właśnie złe przygotowanie danych.

## Intel Neural Compute Stick 2 (NCS2)

| Cecha | Opis |
|---|---|
| co to jest | akcelerator AI w postaci **pendrive'a USB** |
| układ | **Intel Movidius Myriad X VPU** (Vision Processing Unit) |
| zalety | niski pobór mocy, dodaje przyspieszenie AI do komputerów bez mocnej karty — laptopa, **Raspberry Pi** |
| użycie | w OpenVINO urządzenie **`MYRIAD`**; modele w precyzji **FP16** |
| zastosowania | prototypy edge AI, nauka, robotyka, kamery |

```python
skompilowany = core.compile_model(model, "MYRIAD")    # NCS2 — w wersjach OpenVINO, które go obsługują
```

Uwaga: NCS2 jest produktem **wycofanym**, a obsługa urządzenia MYRIAD zakończyła się na wydaniu **OpenVINO 2022.3 LTS**. Do pracy z NCS2 instaluje się tę wersję (np. `pip install openvino==2022.3.*`, ze starszym API `openvino.runtime`). Nowe projekty korzystają z **CPU, zintegrowanego GPU i NPU** w procesorach Intel Core Ultra.

## Optymalizacja modelu do wnioskowania

| Technika | Opis | Efekt |
|---|---|---|
| **kwantyzacja** | wagi i obliczenia z FP32 na **FP16** lub **INT8** | 2–4× mniejszy i szybszy model, niewielki spadek dokładności |
| **przycinanie (pruning)** | usunięcie mało istotnych połączeń | mniejszy model |
| **destylacja wiedzy** | mały model uczy się od dużego | szybki model o zbliżonej jakości |
| **mniejsza architektura** | MobileNet, EfficientNet-Lite, YOLO-nano zamiast dużych modeli | mniej obliczeń |
| **mniejsza rozdzielczość wejścia** | np. 320×320 zamiast 640×640 | szybciej, gorzej dla małych obiektów |
| **przetwarzanie wsadowe i asynchroniczne** | wiele żądań naraz (`AsyncInferQueue`) | większa przepustowość |

Miary wydajności: **opóźnienie (latency)** — czas jednej predykcji w ms; **przepustowość (throughput)** — liczba predykcji na sekundę (FPS dla wideo).

```bash
benchmark_app -m mobilenet_v2.xml -d CPU -hint latency
```

## Inne platformy wnioskowania

| Narzędzie | Sprzęt / zastosowanie |
|---|---|
| **TensorFlow Lite / LiteRT** | telefony, mikrokontrolery |
| **ONNX Runtime** | wieloplatformowy; także w .NET (ML.NET) |
| **TensorRT** | karty NVIDIA, Jetson |
| **Core ML** | urządzenia Apple |
| **TensorFlow.js** | przeglądarka |
| **OpenCV DNN** | moduł `cv2.dnn` — wczytanie modeli ONNX/TensorFlow, może korzystać z OpenVINO jako zaplecza |

**ONNX** (Open Neural Network Exchange) — otwarty format modeli; ułatwia przenoszenie modelu między frameworkami i silnikami wnioskowania.

## Przykładowy projekt edge AI

„Licznik osób wchodzących do sali”: kamera USB + mini-PC z procesorem Intel → model wykrywania osób (z modeli OpenVINO) skompilowany na CPU/GPU → śledzenie ramek między klatkami → liczenie przekroczeń linii → wynik w aplikacji/pulpicie. Obraz nie opuszcza urządzenia — wysyłana jest tylko liczba osób.

## Na egzaminie

- Wnioskowanie = użycie wytrenowanego modelu; trening = uczenie wag.
- OpenVINO (Intel): konwersja modelu do **IR (.xml + .bin)**, Runtime, urządzenia CPU/GPU/NPU/AUTO.
- Schemat: `Core()` → `read_model` / `convert_model` → `compile_model(model, urządzenie)` → wnioskowanie.
- **NCS2** — akcelerator USB z VPU Myriad X, urządzenie `MYRIAD`, wspierany do OpenVINO 2022.3 LTS.
- Edge AI: małe opóźnienie, prywatność, praca bez chmury; kwantyzacja (FP16/INT8) przyspiesza modele.

## Sprawdź się

1. Czym różni się trening od wnioskowania?
2. Z jakich plików składa się model w formacie IR OpenVINO?
3. Podaj trzy zalety uruchamiania modeli na urządzeniu brzegowym zamiast w chmurze.
4. Co to jest Intel NCS2 i jaką nazwę urządzenia podaje się dla niego w OpenVINO?
5. Na czym polega kwantyzacja modelu i jaki daje efekt?

**Odpowiedzi:** 1. Trening dobiera wagi modelu na dużym zbiorze danych (kosztowne obliczenia), wnioskowanie używa gotowego modelu do przewidywania dla nowych danych (tylko przejście w przód, liczy się szybkość). 2. Z pliku `.xml` (architektura sieci) i `.bin` (wagi). 3. Np. małe opóźnienie, prywatność (dane nie opuszczają urządzenia), działanie bez internetu i niższe koszty transferu. 4. Akcelerator AI w formie modułu USB z układem VPU Myriad X; urządzenie `MYRIAD` (w wersjach OpenVINO do 2022.3 LTS). 5. Na zmniejszeniu precyzji liczb (np. z FP32 na FP16 lub INT8) — model jest mniejszy i szybszy kosztem niewielkiego spadku dokładności.
