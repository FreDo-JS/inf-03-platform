**W skrócie:** **layout (układ)** to kontener, który rozmieszcza widoki dzieci. W .NET MAUI układy **liniowe** to **`StackLayout`** oraz szybsze **`VerticalStackLayout`** i **`HorizontalStackLayout`** — elementy jeden pod drugim lub obok siebie (odpowiednik `LinearLayout` z Androida). Układy **względne / siatkowe** to **`Grid`** (wiersze i kolumny, najbardziej uniwersalny), **`AbsoluteLayout`** (pozycje i proporcje względem rodzica) oraz **`FlexLayout`** (zawijanie jak CSS Flexbox). `RelativeLayout` z Xamarin.Forms w MAUI jest przestarzały — zastępuje go `Grid`. Dobry układ działa na ekranach różnej wielkości i w obu orientacjach.

## Układy liniowe

```xml
<VerticalStackLayout Padding="20" Spacing="10">
    <Label Text="Logowanie" FontSize="24"/>
    <Entry Placeholder="Login"/>
    <Entry Placeholder="Hasło" IsPassword="True"/>
    <HorizontalStackLayout Spacing="10" HorizontalOptions="End">
        <Button Text="Anuluj"/>
        <Button Text="Zaloguj"/>
    </HorizontalStackLayout>
</VerticalStackLayout>
```

| Układ | Kierunek | Uwagi |
|---|---|---|
| `VerticalStackLayout` | pionowo | zalecany, wydajny |
| `HorizontalStackLayout` | poziomo | zalecany |
| `StackLayout` | `Orientation="Vertical"` / `"Horizontal"` | ogólny, wolniejszy, zgodność z Xamarin |

- `Spacing` — odstęp między dziećmi,
- `Padding` — odstęp wewnętrzny kontenera, `Margin` — zewnętrzny odstęp elementu (`"10"`, `"10,5"`, `"lewo,góra,prawo,dół"`),
- stos **nie przewija** zawartości — długi formularz opakowuje się w `ScrollView`,
- w stosie pionowym elementy dostają tyle wysokości, ile potrzebują; „rozciągnięcie” na resztę ekranu wymaga `Grid`.

## Grid — siatka

```xml
<Grid RowDefinitions="Auto, *, 60"
      ColumnDefinitions="*, 2*"
      RowSpacing="10" ColumnSpacing="10" Padding="15">

    <Label Text="Nagłówek" Grid.Row="0" Grid.ColumnSpan="2"
           FontSize="22" HorizontalOptions="Center"/>

    <CollectionView Grid.Row="1" Grid.Column="0" x:Name="lista"/>
    <Image Grid.Row="1" Grid.Column="1" Source="podglad.png" Aspect="AspectFit"/>

    <Button Grid.Row="2" Grid.Column="0" Grid.ColumnSpan="2" Text="Zapisz"/>
</Grid>
```

| Rozmiar wiersza/kolumny | Znaczenie |
|---|---|
| `Auto` | dopasowanie do zawartości |
| `*` | proporcjonalny udział w pozostałym miejscu |
| `2*` | dwa razy więcej niż `*` |
| liczba (np. `60`) | stały rozmiar w jednostkach niezależnych od urządzenia |

Umieszczenie elementu: `Grid.Row`, `Grid.Column` (domyślnie 0), rozciągnięcie: `Grid.RowSpan`, `Grid.ColumnSpan`. Kilka elementów w tej samej komórce nakłada się (ostatni na wierzchu) — tak robi się np. napis na obrazku.

Klasyczny przykład — kalkulator 4×5:

```xml
<Grid RowDefinitions="2*,*,*,*,*" ColumnDefinitions="*,*,*,*" Padding="10" RowSpacing="5" ColumnSpacing="5">
    <Label x:Name="lblEkran" Grid.ColumnSpan="4" FontSize="40"
           HorizontalTextAlignment="End" VerticalTextAlignment="End"/>
    <Button Text="7" Grid.Row="1" Grid.Column="0" Clicked="Cyfra"/>
    <Button Text="8" Grid.Row="1" Grid.Column="1" Clicked="Cyfra"/>
    <!-- ... -->
</Grid>
```

## AbsoluteLayout — pozycje i proporcje

```xml
<AbsoluteLayout>
    <!-- LayoutBounds = x, y, szerokość, wysokość; LayoutFlags określa, które są proporcjonalne (0–1) -->
    <BoxView Color="LightBlue"
             AbsoluteLayout.LayoutBounds="0,0,1,0.3"
             AbsoluteLayout.LayoutFlags="All"/>                 <!-- górne 30% ekranu -->
    <Button Text="+"
            AbsoluteLayout.LayoutBounds="0.95,0.95,60,60"
            AbsoluteLayout.LayoutFlags="PositionProportional"/> <!-- pływający przycisk w rogu -->
</AbsoluteLayout>
```

Wartości proporcjonalne pozwalają układać elementy **względem rozmiaru rodzica** — to w MAUI zastępuje dawny `RelativeLayout`.

## FlexLayout — zawijanie

```xml
<FlexLayout Wrap="Wrap" JustifyContent="SpaceAround" AlignItems="Center" Direction="Row">
    <Border WidthRequest="150" HeightRequest="150"><Label Text="Kafelek 1"/></Border>
    <Border WidthRequest="150" HeightRequest="150"><Label Text="Kafelek 2"/></Border>
    <Border WidthRequest="150" HeightRequest="150"><Label Text="Kafelek 3"/></Border>
</FlexLayout>
```

Właściwości jak w CSS Flexbox: `Direction` (`Row`, `Column`), `Wrap`, `JustifyContent` (`Start`, `Center`, `SpaceBetween`, `SpaceAround`, `SpaceEvenly`), `AlignItems`. Dobry do galerii i kafelków, które mają się przelewać przy obrocie ekranu.

![Rysunek: układy VerticalStackLayout, Grid, AbsoluteLayout i FlexLayout na telefonie ustawionym pionowo i poziomo](#wizualizacja-uklady-maui)

## Inne kontenery

| Kontener | Rola |
|---|---|
| `ScrollView` | przewijanie zawartości (jedno dziecko, zwykle stos) |
| `Border` | ramka, zaokrąglenie (`StrokeShape="RoundRectangle 10"`), cień |
| `Frame` | starsza ramka z cieniem (zastępowana przez `Border`) |
| `ContentView` | własny komponent wielokrotnego użytku |
| `CollectionView` | przewijana lista danych z szablonem elementu (`ItemsLayout` — lista lub siatka) |

## Wyrównanie

- `HorizontalOptions` / `VerticalOptions`: `Start`, `Center`, `End`, `Fill` — położenie elementu w przydzielonym miejscu,
- `HorizontalTextAlignment` / `VerticalTextAlignment` — wyrównanie **tekstu** wewnątrz `Label`/`Entry`.

## Układ responsywny i orientacja

```xml
<Grid ColumnDefinitions="{OnIdiom Phone='*', Tablet='*,*', Desktop='*,*,*'}"/>
<Label FontSize="{OnIdiom Phone=16, Tablet=22}"/>
```

```csharp
protected override void OnSizeAllocated(double width, double height)
{
    base.OnSizeAllocated(width, height);
    bool poziomo = width > height;
    // np. przełączenie Grid z jednej kolumny na dwie
}
```

Zasady na urządzenia mobilne:
- **unikaj stałych rozmiarów** w pikselach dla całych ekranów — `*` i `Auto`,
- elementy dotykowe min. ok. **44–48** jednostek wysokości,
- uwzględnij **bezpieczny obszar** (wycięcia ekranu) — `ios:Page.UseSafeArea`,
- formularze w `ScrollView`, by klawiatura nie zasłaniała pól.

## Wydajność

- Nie zagnieżdżaj wielu `StackLayout` — jedna `Grid` jest szybsza niż kilka zagnieżdżonych stosów.
- `VerticalStackLayout` / `HorizontalStackLayout` są wydajniejsze niż `StackLayout`.
- Do długich list — `CollectionView` (wirtualizacja), nie stos z setkami elementów.

## Na egzaminie

- Liniowy: `VerticalStackLayout`, `HorizontalStackLayout`, `StackLayout` z `Orientation`.
- Siatka: `Grid` z `RowDefinitions`/`ColumnDefinitions` (`Auto`, `*`, liczba), `Grid.Row`, `Grid.Column`, `Grid.ColumnSpan`.
- Względny/proporcjonalny: `AbsoluteLayout` z `LayoutFlags`; `RelativeLayout` — przestarzały.
- `Padding` — wewnątrz, `Margin` — na zewnątrz, `Spacing` — między dziećmi.
- Długa zawartość — `ScrollView`.

## Sprawdź się

1. Jaki układ wybierzesz do ułożenia etykiety, pola i przycisku jeden pod drugim?
2. Zapisz `Grid` z trzema wierszami: nagłówek dopasowany do treści, środek wypełniający resztę, stopka o wysokości 50.
3. Jak przycisk umieszczony w `Grid` rozciągnąć na dwie kolumny?
4. Czym różni się `Margin` od `Padding`?
5. Formularz jest dłuższy niż ekran telefonu i dolnych pól nie widać. Co trzeba zrobić?

**Odpowiedzi:** 1. `VerticalStackLayout` (lub `StackLayout`). 2. `<Grid RowDefinitions="Auto,*,50">`. 3. `Grid.ColumnSpan="2"`. 4. `Margin` to odstęp elementu od otoczenia (na zewnątrz), `Padding` — odstęp zawartości od krawędzi kontenera (wewnątrz). 5. Opakować układ w `ScrollView`.
