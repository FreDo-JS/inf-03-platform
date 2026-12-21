**W skrócie:** układ strony budujesz dziś na **Flexboksie** (elementy w jednym rzędzie lub kolumnie) albo **Gridzie** (siatka wierszy i kolumn). Starsze arkusze egzaminacyjne używają też `float`. Właściwość `position` pozwala przesunąć element lub przykleić go do okna, a `overflow` decyduje, co zrobić z treścią, która się nie mieści.

## Flexbox

```css
.kontener {
    display: flex;
    flex-direction: row;            /* row | column */
    justify-content: space-between; /* rozkład w osi głównej */
    align-items: center;            /* wyrównanie w osi poprzecznej */
    flex-wrap: wrap;                /* zawijanie do nowej linii */
    gap: 10px;                      /* odstęp między elementami */
}
.lewy  { flex: 1; }   /* zajmuje 1 część wolnego miejsca */
.prawy { flex: 3; }   /* 3 razy więcej niż lewy */
```

| Wartość `justify-content` | Efekt |
|---|---|
| `flex-start` | do początku |
| `center` | na środek |
| `space-between` | skrajne przy krawędziach, odstępy równe między |
| `space-around` | równe odstępy wokół każdego elementu |

Zapamiętaj: `justify-content` — oś główna (przy `row`: poziomo), `align-items` — oś poprzeczna (przy `row`: pionowo).

![Trzy pudełka w kontenerze flex, które przestawiają się po zmianie flex-direction, justify-content i align-items](#wizualizacja-css-flexbox)

## Grid

```css
.strona {
    display: grid;
    grid-template-columns: 200px 1fr 1fr;   /* 3 kolumny: stała + dwie równe części */
    grid-template-rows: auto 1fr auto;
    gap: 10px;
}
.baner { grid-column: 1 / 4; }             /* od linii 1 do 4 = przez trzy kolumny */
```

Jednostka `fr` to część wolnej przestrzeni. `repeat(3, 1fr)` = trzy równe kolumny.

## Float (stare arkusze)

```css
#lewy  { float: left; width: 30%; }
#prawy { float: left; width: 70%; }
#stopka { clear: both; }   /* stopka pod pływającymi blokami */
```

## Pozycjonowanie

| `position` | Zachowanie |
|---|---|
| `static` | domyślne — zwykły przepływ |
| `relative` | przesunięcie względem własnego miejsca (miejsce zostaje zajęte) |
| `absolute` | względem najbliższego przodka z `position` innym niż static; wypada z przepływu |
| `fixed` | względem okna — nie przewija się (np. menu przyklejone na górze) |
| `sticky` | zwykłe, dopóki nie dojdzie do krawędzi przy przewijaniu, potem przyklejone |

Przesunięcie ustawiasz `top`, `right`, `bottom`, `left`, a kolejność nakładania — `z-index`.

![Mini-strona do przewijania z pudełkiem, które zachowuje się inaczej przy każdej wartości position](#wizualizacja-css-position)

## Overflow — treść, która się nie mieści

```css
.panel {
    height: 300px;
    overflow: auto;   /* pasek przewijania pojawi się tylko wtedy, gdy trzeba */
}
```

| Wartość | Efekt |
|---|---|
| `visible` | domyślnie — treść wychodzi poza pudełko |
| `hidden` | nadmiar jest ucięty |
| `scroll` | pasek przewijania zawsze widoczny |
| `auto` | pasek tylko przy nadmiarze treści |

## Display

`block` (cała szerokość), `inline` (w tekście, bez `width`/`height`), `inline-block` (w linii, ale z wymiarami), `none` (element ukryty i nie zajmuje miejsca — w odróżnieniu od `visibility: hidden`).

## Na egzaminie

- Bloki obok siebie: `display: flex` na rodzicu albo `float: left` na blokach + `clear: both` w stopce.
- Szerokości paneli w procentach muszą się sumować do 100%.
- Panel z długą treścią i stałą wysokością: `overflow: auto`.

## Sprawdź się

1. Która właściwość wyrównuje elementy flex w pionie przy `flex-direction: row`?
2. Jak zrobić menu, które zostaje na górze okna przy przewijaniu?
3. Czym różni się `overflow: scroll` od `overflow: auto`?

**Odpowiedzi:** 1. `align-items`. 2. `position: fixed; top: 0;` (lub `sticky`). 3. `scroll` pokazuje pasek zawsze, `auto` — tylko gdy treść się nie mieści.
