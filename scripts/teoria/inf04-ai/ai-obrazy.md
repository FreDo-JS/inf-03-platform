**W skrócie:** dla komputera obraz cyfrowy to **tablica liczb**: siatka **pikseli**, w której każdy piksel ma wartość jasności (obraz w **odcieniach szarości** — tablica 2D, wartości 0–255) albo trzy składowe koloru (obraz kolorowy — tablica 3D: wysokość × szerokość × 3 kanały). **OpenCV** (`cv2`) to najpopularniejsza biblioteka przetwarzania obrazów: wczytuje obrazy i wideo (także z kamery), zmienia rozmiar i kolory, filtruje (rozmycie, wyostrzanie), wykrywa **krawędzie** i **kontury**, progowanie, a także uruchamia gotowe modele sieci neuronowych. Uwaga: OpenCV przechowuje kolory w kolejności **BGR**, a nie RGB.

## Obraz jako dane

```text
Obraz szary 4x4                  Obraz kolorowy: każdy piksel = [B, G, R]
[[  0  50 100 150]               piksel[0, 0] = [255, 0, 0]  → niebieski (w OpenCV)
 [ 30  80 130 180]
 [ 60 110 160 210]               rozmiar 1920x1080 → tablica (1080, 1920, 3)
 [ 90 140 190 255]]              = ponad 6 mln liczb
```

| Pojęcie | Znaczenie |
|---|---|
| **piksel** | najmniejszy element obrazu |
| **rozdzielczość** | liczba pikseli: szerokość × wysokość |
| **kanał** | składowa koloru (R, G, B) lub przezroczystości (A) |
| **głębia** | bity na kanał — zwykle 8 (0–255, typ `uint8`) |
| **(wiersz, kolumna)** | indeksowanie tablicy: `obraz[y, x]` — najpierw **wysokość** (y), potem szerokość (x) |
| **przestrzeń barw** | RGB/BGR, skala szarości, **HSV** (barwa, nasycenie, jasność — wygodna do wykrywania kolorów) |

## Podstawy OpenCV

```bash
pip install opencv-python
```

```python
import cv2
import numpy as np

img = cv2.imread("kot.jpg")                   # wczytanie (BGR); None, gdy plik nie istnieje
print(img.shape, img.dtype)                   # np. (480, 640, 3) uint8
h, w = img.shape[:2]

cv2.imshow("Podgląd", img)                    # okno (w skrypcie)
cv2.waitKey(0)                                # czekaj na klawisz
cv2.destroyAllWindows()

cv2.imwrite("kopia.png", img)                 # zapis

szary = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)         # do skali szarości
rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)            # do RGB (np. dla matplotlib)
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
```

W Jupyterze/Colab zamiast `imshow` używa się matplotlib (`plt.imshow(rgb)`) — pamiętając o konwersji BGR → RGB, inaczej kolory czerwony i niebieski się zamienią.

## Operacje geometryczne

```python
mniejszy = cv2.resize(img, (320, 240))                  # (szerokość, wysokość)!
mniejszy2 = cv2.resize(img, None, fx=0.5, fy=0.5)
wycinek = img[100:300, 200:400]                         # kadrowanie = wycinek tablicy [y1:y2, x1:x2]
odbity = cv2.flip(img, 1)                               # lustro poziome
obrocony = cv2.rotate(img, cv2.ROTATE_90_CLOCKWISE)
M = cv2.getRotationMatrix2D((w / 2, h / 2), 30, 1.0)    # obrót o 30° wokół środka
obrot30 = cv2.warpAffine(img, M, (w, h))
```

## Rysowanie i tekst

```python
cv2.rectangle(img, (50, 50), (200, 150), (0, 255, 0), 2)        # prostokąt (zielony w BGR), grubość 2
cv2.circle(img, (300, 200), 40, (0, 0, 255), -1)                # wypełnione koło (czerwone)
cv2.line(img, (0, 0), (w, h), (255, 0, 0), 3)
cv2.putText(img, "Kot 0.97", (50, 40), cv2.FONT_HERSHEY_SIMPLEX, 1, (255, 255, 255), 2)
```

Tak rysuje się **ramki wykrytych obiektów** z etykietą i pewnością.

## Operacje na pikselach — jasność, kontrast, progowanie

```python
jasniejszy = cv2.convertScaleAbs(img, alpha=1.2, beta=30)   # kontrast ×1.2, jasność +30
negatyw = 255 - img

# progowanie — obraz binarny (czarno-biały)
_, binarny = cv2.threshold(szary, 127, 255, cv2.THRESH_BINARY)
_, otsu = cv2.threshold(szary, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)   # próg automatyczny
adapt = cv2.adaptiveThreshold(szary, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C,
                              cv2.THRESH_BINARY, 11, 2)                        # przy nierównym oświetleniu

# histogram i wyrównanie histogramu (poprawa kontrastu)
hist = cv2.calcHist([szary], [0], None, [256], [0, 256])
wyrownany = cv2.equalizeHist(szary)
```

## Filtrowanie (splot z jądrem)

Filtr przesuwa małe **jądro** (np. 3×3) po obrazie i dla każdego piksela liczy nową wartość z sąsiedztwa — to ta sama operacja (**splot, konwolucja**), na której opierają się sieci **CNN**.

| Filtr | Funkcja | Efekt |
|---|---|---|
| uśredniający | `cv2.blur(img, (5, 5))` | rozmycie |
| **Gaussa** | `cv2.GaussianBlur(img, (5, 5), 0)` | łagodne rozmycie, redukcja szumu |
| **medianowy** | `cv2.medianBlur(img, 5)` | usuwa szum typu „sól i pieprz” |
| bilateralny | `cv2.bilateralFilter(img, 9, 75, 75)` | wygładza, zachowując krawędzie |
| wyostrzający | `cv2.filter2D(img, -1, jadro)` | wyostrzenie |

```python
jadro_wyostrz = np.array([[0, -1, 0],
                          [-1, 5, -1],
                          [0, -1, 0]])
ostry = cv2.filter2D(img, -1, jadro_wyostrz)
```

![Animacja: jądro 3 na 3 przesuwa się po pikselach i z dziewięciu sąsiadów liczy jasność nowego piksela](#wizualizacja-filtr-obrazu)

## Krawędzie i kontury

```python
rozmyty = cv2.GaussianBlur(szary, (5, 5), 0)
krawedzie = cv2.Canny(rozmyty, 50, 150)          # detektor Canny'ego: dwa progi

kontury, _ = cv2.findContours(binarny, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
print("Liczba obiektów:", len(kontury))
for k in kontury:
    if cv2.contourArea(k) < 100:                 # pomiń drobne zakłócenia
        continue
    x, y, w_, h_ = cv2.boundingRect(k)
    cv2.rectangle(img, (x, y), (x + w_, y + h_), (0, 255, 0), 2)
```

Zastosowania: liczenie monet lub tabletek, pomiar elementów na taśmie, wykrywanie dokumentu na zdjęciu.

**Operacje morfologiczne** na obrazach binarnych: **erozja** (zmniejsza obiekty, usuwa drobne plamki), **dylatacja** (powiększa, wypełnia dziury), otwarcie i zamknięcie — `cv2.erode`, `cv2.dilate`, `cv2.morphologyEx`.

## Wykrywanie koloru w HSV

```python
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
dolny = np.array([100, 120, 70])      # zakres niebieskiego (H w OpenCV: 0–179)
gorny = np.array([130, 255, 255])
maska = cv2.inRange(hsv, dolny, gorny)
tylko_niebieskie = cv2.bitwise_and(img, img, mask=maska)
```

## Wideo i kamera

```python
kamera = cv2.VideoCapture(0)              # 0 = domyślna kamera; lub ścieżka do pliku wideo
while True:
    ok, klatka = kamera.read()
    if not ok:
        break
    szara = cv2.cvtColor(klatka, cv2.COLOR_BGR2GRAY)
    cv2.imshow("Kamera", szara)
    if cv2.waitKey(1) & 0xFF == ord("q"):  # zakończ klawiszem q
        break
kamera.release()
cv2.destroyAllWindows()
```

Wideo to ciąg klatek (np. 30 na sekundę) — każdą przetwarza się jak pojedynczy obraz.

## Klasyczne przetwarzanie a uczenie głębokie

| Klasyczne (OpenCV) | Uczenie głębokie (CNN) |
|---|---|
| ręcznie dobrane operacje: progi, filtry, kontury | sieć **sama uczy się** cech z danych |
| działa dobrze w kontrolowanych warunkach (stałe tło, oświetlenie) | odporne na zmiany oświetlenia, tła, kąta |
| szybkie, nie wymaga danych treningowych | wymaga danych (lub gotowego modelu) |
| łatwe do wyjaśnienia | trudniejsze do wyjaśnienia |

W praktyce OpenCV służy też do **przygotowania obrazów** dla sieci: zmiana rozmiaru do wymiarów wejścia modelu (np. 224×224), normalizacja, zamiana BGR → RGB, a funkcja `cv2.dnn.blobFromImage` przygotowuje dane dla modułu **DNN** OpenCV.

## Na egzaminie

- Obraz = tablica NumPy: szary `(h, w)`, kolorowy `(h, w, 3)`, wartości 0–255 (`uint8`).
- OpenCV: `imread`, `imshow`, `imwrite`, `cvtColor`, `resize` (szerokość, wysokość), wycinek `img[y1:y2, x1:x2]`.
- Kolejność kolorów w OpenCV: **BGR**.
- Filtry (Gauss, medianowy), progowanie (`threshold`, Otsu), krawędzie (`Canny`), kontury (`findContours`).
- Kamera: `VideoCapture(0)` i pętla po klatkach.

## Sprawdź się

1. Jaki kształt ma tablica kolorowego obrazu Full HD wczytanego przez OpenCV?
2. Dlaczego obraz wczytany przez `cv2.imread` i wyświetlony przez `plt.imshow` ma zamienione kolory?
3. Jak wyciąć z obrazu fragment od x = 100 do 300 i od y = 50 do 150?
4. Który filtr najlepiej usuwa szum typu „sól i pieprz”?
5. Do czego służy algorytm Canny'ego?

**Odpowiedzi:** 1. `(1080, 1920, 3)`. 2. OpenCV używa kolejności BGR, a matplotlib oczekuje RGB — trzeba skonwertować `cv2.cvtColor(img, cv2.COLOR_BGR2RGB)`. 3. `img[50:150, 100:300]` (najpierw wiersze y, potem kolumny x). 4. Filtr medianowy (`cv2.medianBlur`). 5. Do wykrywania krawędzi na obrazie.
