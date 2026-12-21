**W skrócie:** **warstwy** są jak przezroczyste folie położone jedna na drugiej — każdą można edytować osobno, przesuwać i ukrywać, nie psując reszty. **Krycie** ustala, jak bardzo warstwa przesłania te pod nią, a **tryb mieszania** — w jaki sposób jej kolory łączą się z niższymi.

## Okno warstw (Ctrl+L)

- Warstwa **na górze listy** jest **na wierzchu** obrazu.
- Ikona oka — pokaż/ukryj warstwę.
- Ikona łańcucha — powiąż warstwy, żeby przesuwały się razem.
- Kłódki — zablokuj piksele / pozycję / kanał alfa.
- Przyciski na dole: nowa warstwa, duplikuj, w górę/w dół, usuń.

## Najważniejsze polecenia (menu Warstwa)

| Polecenie | Działanie |
|---|---|
| **Nowa warstwa** (Shift+Ctrl+N) | pusta warstwa (przezroczysta lub z wypełnieniem) |
| **Duplikuj warstwę** | kopia — dobra praktyka przed retuszem |
| **Scal w dół** | łączy warstwę z tą poniżej |
| **Spłaszcz obraz** (Obraz → Spłaszcz) | łączy wszystkie warstwy w jedną i usuwa przezroczystość |
| **Warstwa do rozmiaru obrazu** | dopasowuje granice warstwy do płótna |

Zapisz plik roboczy jako **XCF**, żeby warstwy zostały. Eksport do JPG/PNG spłaszcza obraz w pliku wynikowym.

## Krycie (Opacity)

Suwak 0–100% w oknie warstw. 50% — warstwa jest półprzezroczysta; przydaje się do znaków wodnych i delikatnych nakładek.

## Tryby mieszania

| Tryb | Efekt | Przykład użycia |
|---|---|---|
| **Normalny** | zwykłe przykrycie | domyślny |
| **Pomnóż** (Multiply) | przyciemnia, biały znika | cienie, rysunek tuszem na kolorze |
| **Ekran** (Screen) | rozjaśnia, czarny znika | światło, poświata |
| **Nakładka** (Overlay) | zwiększa kontrast: ciemne ciemniej, jasne jaśniej | podbicie kontrastu, tekstury |
| **Różnica** | odejmuje kolory | porównanie dwóch wersji obrazu |

![Rysunek: napis, półprzezroczysty pasek i zdjęcie jako trzy warstwy, które można ukrywać i mieszać różnymi trybami](#wizualizacja-warstwy)

## Przykład: napis na zdjęciu

1. Zdjęcie jako warstwa tła.
2. Nowa warstwa z czarnym prostokątem, krycie 50% — półprzezroczysty pasek.
3. Narzędzie tekstu tworzy własną warstwę tekstową — tekst da się później poprawić.
4. Zapis jako XCF, eksport jako JPG na stronę.

## Na egzaminie

- Kolejność warstw: górna na liście przykrywa dolne.
- XCF zachowuje warstwy, JPG/PNG — nie.
- „Pomnóż” przyciemnia, „Ekran” rozjaśnia.

## Sprawdź się

1. Której warstwy nie widać, jeśli dwie nieprzezroczyste warstwy się pokrywają?
2. Jak zapisać pracę, żeby jutro móc dalej edytować warstwy?
3. Jaki tryb mieszania usunie białe tło skanu rysunku?

**Odpowiedzi:** 1. Tej niżej na liście warstw. 2. Jako XCF (Plik → Zapisz). 3. Pomnóż (Multiply).
