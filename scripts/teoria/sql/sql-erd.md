**W skrócie:** diagram E/R (*Entity–Relationship*, encja–związek) to rysunek bazy **przed** jej utworzeniem: pokazuje encje, ich atrybuty i związki między nimi wraz z **liczebnością** (1:1, 1:N, N:M). Z gotowego diagramu prawie mechanicznie powstają tabele.

## Pojęcia

| Pojęcie | Znaczenie |
|---|---|
| encja | typ obiektu: `Klient`, `Zamówienie` → przyszła tabela |
| atrybut | cecha encji → kolumna |
| identyfikator | atrybut wyróżniający wystąpienie encji → klucz główny |
| związek | powiązanie encji: klient **składa** zamówienie |
| liczebność (krotność) | ile wystąpień jednej encji łączy się z jednym wystąpieniem drugiej |
| opcjonalność | czy związek jest obowiązkowy (co najmniej 1) czy opcjonalny (0 też wolno) |

## Notacje

| Notacja | Encja | Atrybut | Związek | Liczebność |
|---|---|---|---|---|
| Chena | prostokąt | owal (klucz podkreślony) | romb między encjami | `1`, `N`, `M` przy liniach |
| kurzej stopki (*crow's foot*, Martina) | prostokąt z listą atrybutów | wiersz w prostokącie, klucz `PK`, obcy `FK` | linia | symbole na końcach linii |
| UML (diagram klas) | prostokąt | wiersz w prostokącie | linia | `1`, `0..1`, `1..*`, `0..*` |

Symbole w notacji kurzej stopki (czytamy przy encji, do której linia dochodzi):

| Koniec linii | Znaczenie |
|---|---|
| dwie kreski `‖` | dokładnie jeden |
| kółko i kreska | zero albo jeden |
| kreska i „kurza stopka” | jeden lub więcej |
| kółko i „kurza stopka” | zero lub więcej |

![Symbole kurzej stopki na końcach linii oraz związek klienta z zamówieniem w notacji kurzej stopki i Chena](#wizualizacja-erd-symbole)

## Od diagramu do tabel

```text
[Klient] 1 ──── składa ──── N [Zamówienie] N ──── zawiera ──── M [Produkt]
```

1. Każda encja → tabela: `klienci`, `zamowienia`, `produkty`.
2. Związek **1:N** → klucz obcy po stronie „N”: `zamowienia.klient_id`.
3. Związek **N:M** → tabela pośrednia z dwoma kluczami obcymi i ewentualnymi atrybutami związku (ilość!):

```sql
CREATE TABLE pozycje_zamowienia (
  zamowienie_id INT NOT NULL,
  produkt_id    INT NOT NULL,
  ilosc         INT NOT NULL DEFAULT 1,
  PRIMARY KEY (zamowienie_id, produkt_id),
  FOREIGN KEY (zamowienie_id) REFERENCES zamowienia(id),
  FOREIGN KEY (produkt_id)    REFERENCES produkty(id)
);
```

4. Związek **1:1** → klucz obcy z `UNIQUE` w jednej z tabel (albo połączenie tabel w jedną).

## Na egzaminie

- Liczebność czyta się „z obu stron”: jeden klient składa **wiele** zamówień, jedno zamówienie należy do **jednego** klienta → 1:N.
- W arkuszach diagram bazy jest zwykle narysowany jak w phpMyAdmin (zakładka **Projektant**): tabele z kolumnami, klucz główny oznaczony kluczykiem, linie między kluczem obcym a głównym.
- Związek N:M nie istnieje bezpośrednio w tabelach — zawsze jest tabela pośrednia.
- Narzędzia: phpMyAdmin (Projektant), MySQL Workbench, draw.io, Lucidchart.

## Sprawdź się

1. Lekarz przyjmuje wielu pacjentów, a pacjent może chodzić do wielu lekarzy. Jaki to związek i jak go zapiszesz w tabelach?
2. Co na diagramie Chena oznacza romb?
3. Gdzie trafia klucz obcy przy związku 1:N między `Kategoria` a `Produkt`?

**Odpowiedzi:** 1. N:M — tabela pośrednia, np. `wizyty(lekarz_id, pacjent_id, data)`. 2. Związek między encjami. 3. Do tabeli `produkty` (strona „N”), np. `kategoria_id`.
