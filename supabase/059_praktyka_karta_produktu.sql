-- =============================================================================
-- 059_praktyka_karta_produktu.sql — zadanie praktyczne „Karta produktu: telefon (HTML/CSS/JS)"
--
-- Uruchom po 058_praktyka_obrazy.sql (pliki graficzne i limit 80 testów).
--
-- PLIK JEST GENEROWANY — nie edytuj go ręcznie.
-- Źródło: scripts/praktyka/karta-produktu.mjs → node scripts/praktyka/karta-produktu.mjs
--
-- Część HTML/CSS/JavaScript arkusza INF.03-03-26.06-SG (czerwiec 2026).
-- Każdy myślnik = 1 test automatyczny = 1 pkt, razem 73 pkt.
-- =============================================================================

do $$
begin
  if to_regprocedure('public.practical_without_images(jsonb)') is null then
    raise exception 'Brakuje migracji 058_praktyka_obrazy.sql — uruchom ją przed 059.';
  end if;
end $$;

-- Ponowne uruchomienie aktualizuje zadanie zamiast dodawać drugie o tym samym tytule.
insert into practical_tasks (title, summary, content_md, files, is_ready)
select 'Karta produktu: telefon (HTML/CSS/JS)', '', 'w przygotowaniu', '[]'::jsonb, false
where not exists (select 1 from practical_tasks where title = 'Karta produktu: telefon (HTML/CSS/JS)');

update practical_tasks set
  summary = 'Strona produktu z galerią miniatur i oknem powiększenia, według arkusza INF.03 z czerwca 2026.',
  content_md = '[arkusz-egzaminacyjny]
INF.03-03-26.06-SG | czerwiec 2026 | HTML · CSS · JavaScript | 90 minut

# Zanim zaczniesz
Przygotuj kartę produktu sklepu z telefonami. Pracujesz na częściach **witryna**, **styl CSS** i **skrypt** z '
'arkusza egzaminacyjnego.
> Każdy wiersz z numerem to jedno wymaganie: **1 punkt**, gdy je spełniasz, albo **0**, gdy nie. Efekt końcowy'
' zobaczysz pod przyciskiem **Pokaż stronę**.
## Pliki
- `kartaProduktu.html` to strona, którą tworzysz
- `sklep.html` to druga strona, tylko z jednym napisem
- `styl.css` i `skrypt.js` to miejsce na styl i skrypt
- `telefon1.webp`, `telefon2.webp`, `telefon3.webp` to gotowe zdjęcia; w kodzie wpisz samą nazwę pliku
- `opisTelefon.txt` zawiera tekst do skopiowania

# Witryna internetowa
## Strona kartaProduktu.html
- **W1.** Zapisana w języku HTML5: `<!DOCTYPE html>`
- **W2.** Zadeklarowany polski język zawartości witryny
- **W3.** Jawnie zastosowany właściwy standard kodowania polskich znaków
- **W4.** Tytuł strony: „Telefon”
- **W5.** Arkusz stylów w pliku `styl.css` prawidłowo połączony z kodem strony
## Układ bloków
```uklad
blok nagłówkowy
blok sekcji | blok artykułu
stopka
```
- **W6.** Podział strony semantycznymi znacznikami HTML5 na blok nagłówkowy, główny i stopkę
- **W7.** Blok główny zawiera blok sekcji i blok artykułu
- **W8.** Blok sekcji i blok artykułu leżą obok siebie, jak na szkicu
## Blok nagłówkowy
- **W9.** Nagłówek pierwszego stopnia o treści: „Sklep z telefonami”
- **W10.** Linia pozioma
## Blok sekcji: obraz główny i miniatury
- **W11.** Obraz główny `telefon1.webp` z tekstem alternatywnym „telefon”
- **W12.** Obraz główny jest formatowany klasą o nazwie `obraz`
- **W13.** Poniżej trzy obrazy miniatur, kolejno: `telefon1.webp`, `telefon2.webp`, `telefon3.webp`
- **W14.** Każda miniatura ma tekst alternatywny „miniatura”
- **W15.** Każda miniatura jest formatowana klasą `miniatury`
## Blok sekcji: okno z dużym obrazem
- **W16.** Blok okna formatowany klasą o nazwie `okno`
- **W17.** W oknie znacznik `<span>` z zawartością `&times;`, formatowany klasą `zamknij`
- **W18.** W oknie obraz bez źródła, formatowany klasą `obrazOkno`
## Blok artykułu
- **W19.** Nagłówek drugiego stopnia o treści: „Czarny Telefon”
- **W20.** Paragraf z pierwszym tekstem z pliku `opisTelefon.txt`
- **W21.** Paragraf z drugim tekstem z pliku `opisTelefon.txt`
- **W22.** Tekst „Wybierz wariant telefonu” w znaczniku semantycznym oznaczającym tekst ważny (domyślnie pogru'
'biony)
- **W23.** Lista rozwijana z elementami „wariant 1”, „wariant 2”, „wariant 3”
- **W24.** Paragraf z przyciskiem „KUP TERAZ”; przycisk nie ma funkcjonalności
- **W25.** Paragraf z odnośnikiem do pliku `sklep.html` o treści „Do strony głównej”
## Stopka
- **W26.** Linia pozioma
- **W27.** Paragraf o treści „Autor strony: ”, dalej wstawiony numer zdającego
- **W28.** Numer zdającego w znaczniku semantycznym oznaczającym tekst uwypuklony (domyślnie pochylony)
## Strona sklep.html
- **W29.** Na stronie znajduje się jedynie napis „strona w trakcie budowy”

# Styl CSS witryny internetowej
Cały styl zapisz w pliku `styl.css`.
> Nie zmieniaj nazw klas: wynikają z projektu całej witryny.
## Wszystkie selektory
- **C1.** Krój czcionki „Century Gothic”, w przypadku braku `sans-serif`
## Ciało strony
- **C2.** Kolor tła `Beige`
- **C3.** Rozmiar czcionki 140%
## Blok nagłówkowy i stopka
- **C4.** Blok nagłówkowy: wyrównanie tekstu do środka
- **C5.** Blok nagłówkowy: marginesy wewnętrzne 20 px
- **C6.** Stopka: wyrównanie tekstu do środka
- **C7.** Stopka: marginesy wewnętrzne 20 px
## Blok sekcji i blok artykułu
- **C8.** Blok sekcji: szerokość 50%
- **C9.** Blok sekcji: wysokość 600 px
- **C10.** Blok artykułu: szerokość 50%
- **C11.** Blok artykułu: wysokość 600 px
## Przycisk
- **C12.** Kolor tła `Tan`
- **C13.** Zaokrąglenie rogów 20 px
- **C14.** Marginesy wewnętrzne 10 px
- **C15.** Rozmiar czcionki 150%
## Klasa obraz
- **C16.** Szerokość 40%
- **C17.** Marginesy wewnętrzne 20 px
- **C18.** Obramowanie linią ciągłą o szerokości 1 px i kolorze `Tan`
## Klasa miniatury
- **C19.** Szerokość 15%
## Klasa okno
- **C20.** Kolor tła czarny z przezroczystością 0.7
- **C21.** Szerokość 80%
- **C22.** Pozycjonowanie względem okna przeglądarki
- **C23.** Od lewej strony 0
- **C24.** Od góry 0
- **C25.** Zawsze na wierzchu
- **C26.** Element jest usunięty
## Klasa obrazOkno
- **C27.** Marginesy zewnętrzne automatycznie wyliczane przez przeglądarkę
- **C28.** Blokowy sposób wyświetlania
## Klasa zamknij
- **C29.** Pozycjonowanie względem pierwszego (pozycjonowanego) rodzica
- **C30.** Od góry 15 px
- **C31.** Od prawej strony 35 px
- **C32.** Kolor czcionki `Beige`
- **C33.** Czcionka pogrubiona
- **C34.** Rozmiar czcionki 40 px
- **C35.** Gdy kursor znajdzie się na elemencie z klasą `zamknij`, zmienia się na `pointer`

# Skrypt działający po stronie klienta
Skrypt zapisz w pliku `skrypt.js` i połącz go ze stroną.
## Wymagania ogólne
- **J1.** Zapisany w języku JavaScript, strona działa bez błędów
- **J2.** Znaczące nazwy zmiennych i funkcji w języku polskim lub angielskim
## Funkcja podmieniająca obraz główny
- **J3.** Po kliknięciu miniatury `telefon2.webp` obraz główny zmienia się na `telefon2.webp`
- **J4.** Po kliknięciu miniatury `telefon3.webp` obraz główny zmienia się na `telefon3.webp`
## Funkcja otwierająca okno
- **J5.** Po kliknięciu obrazu głównego otwiera się okno
- **J6.** Sposób wyświetlania bloku okna zmienia się na blokowy
- **J7.** Obraz w oknie dostaje źródło grafiki z obrazu głównego
- **J8.** Po podmianie obrazu głównego okno pokazuje podmieniony obraz
## Funkcja zamykająca okno
- **J9.** Po kliknięciu znaku `&times;` okno jest usuwane odpowiednią właściwością CSS

# Ściąga z arkusza
## Wyszukiwanie i zmiana elementów (JavaScript)
```tekst
document.getElementById(id)
document.getElementsByClassName(klasa)
document.querySelector(selektorCSS)
document.querySelectorAll(selektorCSS)
element.nazwa_atrybutu = "wartość"
element.setAttribute(atrybut, wartość)
element.style.nazwa_właściwości = "wartość"
```
## Właściwość CSS display
- `inline` wyświetla element jako liniowy, np. `<a>`
- `block` wyświetla element jako blokowy, np. `<div>`
- `none` usuwa element
## Właściwość CSS position
- `static` to wartość domyślna
- `absolute` pozycjonuje względem pierwszego pozycjonowanego przodka
- `fixed` pozycjonuje względem okna przeglądarki
- `relative` pozycjonuje względem normalnej pozycji elementu
',
  files = '[
  {
    "name": "kartaProduktu.html",
    "content": "<!-- Tutaj napisz stronę kartaProduktu.html -->\n"
  },
  {
    "name": "sklep.html",
    "content": "<!-- Tutaj napisz stronę sklep.html -->\n"
  },
  {
    "name": "styl.css",
    "content": "/* Tutaj napisz styl witryny */\n"
  },
  {
    "name": "skrypt.js",
    "content": "// Tutaj napisz skrypt: podmiana obrazu, otwieranie i zamykanie okna\n"
  },
  {
    "name": "opisTelefon.txt",
    "content": "Nasz czarny telefon może być przygotowany w trzech wariantach, które można obejrzeć na zdjęcia'
'ch. Kliknij miniaturę, aby zobaczyć wybrany wariant w większym rozmiarze.\n\nZorganizujemy dla Ciebie bezpłatn'
'ą dostawę oraz pomożemy uruchomić telefon.\n"
  },
  {
    "name": "telefon1.webp",
    "content": "data:image/webp;base64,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'
'AAAAAAAAAAAA="
  },
  {
    "name": "telefon2.webp",
    "content": "data:image/webp;base64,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"
  },
  {
    "name": "telefon3.webp",
    "content": "data:image/webp;base64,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'
'Hn6iQC4Whgi2Hg4Xxe2QxAAAAAAAAAA=="
  },
  {
    "name": "widok-strony.webp",
    "content": "data:image/webp;base64,UklGRraGAABXRUJQVlA4IKqGAADQ3gKdASpWBYQDPpVKn0ylpCatofK5UbASiWlu5JnZrn0'
'y8XFvtU37OJYUs8Tvm/K3f/9RX+L9QD9I/W96oPMl/MP6v+x3u8fjl75P7j6gH9I/snrL+tB/Uf997AH6l+tF/4/2R+IT9sP2q+BT9dP/prK/w'
'n+p/0/+5fsf5mv1H+6/3j/B/6n/Jeof4x8+/g/7f/lP9L/hv2s+Lj++/v/mH9I/oP+J/nvVL+O/Zv8r/a/81/x/8T7nf5b/CfuH51/I7+s/v/5'
'K/IL+S/zb/E/3T/H/9f/H+q3/rf4LvHdX/33/I/13sC+w3z3/Vf4L/E/+j/ae5N7d/sP8h/gf+9/afhD85/vP+3/wn+I/Yj7AP5R/WP91/jfya'
'+g/9B+xvlM/lP9X/3/9/8AX8t/uP/K/yf+0/cv6W/5n/w/6D/TfuV7dPzH/M/+L/O/7H5Cv5f/Xf+p/iv9T+f///+9z///+T4E/vV///+78Mgo'
'7rjrSqY+OtKpj460qmPjrSqY+OtKpj460qmPjrSqY+OtKpj460qmPjrSqY+OtKpj460qmPjrSqY+OtKpj460qmPjrSqY+OtKpj460qmPjrSqY+'
'OtKpj460qmPjrSqY+OtKpj460qmPjrSqY+OtKpj460qmPjrSqY+OtKpj460qmPjrSqY+OtHyN9+HZkzfMp9xZSOKfSzlFXDa10CkA2pOGfAzi4'
'Z8DOLhnwM4uGfAzi4Z8DOLhnwM4uGe/+saQXctMEbYkNOBWa/jX4lFIYs44/blYByHSvpiIBMPk2/OvwNPGxSqslee45qeXj+mqmma9AyAMzYU'
'szSAZky4kdyDVFmoobq5CH9Y7WCpB7f5/llXKM0dyu02+MacA/0VMIVhLYXXOl0QQci7FepimRaxcUo/mQrpsND/vHs05voRPWkr0g8siwOgmB'
'nwM4uGfAzi4Z8DOLhnwM4uGfAzi4Z8DOLhnwA+Q2fuqoAlnu0c8HrkqOOgSqanmBrKlqhfPnrF8QUwIr3wCIUebj+rtcjXe7ruFCTvVeq+VRcS'
'xQaxTCyX0R/Y+2/XQhVrvpN6X3oSSVkDiV8TD/eCIcRR/53o5rzgWUjpIaZ4/fcaW7GwI+6s9CT3t3O/f5OaBBJH5k8QcnZdUBHRQDKIApdApK'
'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"
  },
  {
    "name": "widok-okna.webp",
    "content": "data:image/webp;base64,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"
  },
  {
    "name": "widok-innego-wariantu.webp",
    "content": "data:image/webp;base64,UklGRtCHAABXRUJQVlA4IMSHAAAQ5gKdASpWBYQDPpVKn0ylpCalofK5WNASiWlu5LdPgE1'
'z6ZeDC32qb93EpqT+J3zvlWv/+ov/FeoB+kfre9UHmS/mH9X/Y73d/xy98n9x9QD+kf2T1lvWf/qn++9gD9S/Wi/8f7I/EJ+2H7VfAp+un/01m'
'z4R/Qf6b+RPvt+Ofpf90/t/+O/2P+O9Q/xf55/Ef3H9p/8V+3XxZf3X+O8t3oP9L/wv8x6o/x77Q/lf7d/mv+P/hPcj/J/5n9tP9F6X/Jr+t/y'
'H5PfIL+S/zb/E/3H92v8Z6qf+7/lP9H4H2uf7r/mf7H2BfYn6B/qP8F/hv/L/uPRS/of8d/lv/D/bf//8rfn394/3H+A/xP7P/YD/Jv6z/uf8Z'
'+SX0T/ofCn/H/63/wf8P4A/5Z/cP+N/jf9h+430tfzX/g/0H+r/cL26fmH+Z/8X+c/2XyFfy/+u/9T/Ff6r33f///5PgX+9X///7vwxCmfg1GG'
'Xj5C4ZePkLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4ZeP'
'kLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4OI4bTCOuiQMfce8I9pWX5bvvsZVEA3VKTC4ZePkLhl4+Q'
'uGXj5C4ZePkLhl4+QuGXj5C4ZaNDEaZLu+WaB2hyC7m6A3iJjwkUWjkTNfKKl4tdvlvMFRvWOvNMoewlBBazBNjC42b35E9ddQ3kRNcIH7yOwM'
'b+zaOy8e0Q1mc+NC5Mew7Mte53elytjKo+6wVWJ0wkRQo95N3/lT5Nwn0LgCdafs0H2ukOsnVapQNGR8D/6v4IO7dpVN26vSDzOtc6CcG58hcM'
'vHyFwy8fIXDLx8hcMvHyFwy8fIXDLx7zZDZ+6qgCWe7RzweuSo46BKpqeYGxtq8Fc+esXxBTAivfAIhR5uP6u1yNd7uu4UJPncRSN+dCKT2acf'
'9det6cyKPMmB80z+MQzejyB2bEcACZiztiKZAPyLnu9dkv0j/PRXHTcX9o/OGFrKQDFErNrl94YbI0IO7mOsyktqZXrQte6GgWYXnLx8hcMvHy'
'Fwy8fIXDLx8hcMvHyFwy8fIXDLv4DT86Y6P3i5eQU7ftv/IRm607xWf6Je+Os9fIriC0ZnB0dxaelCElmzhTLCRqlZ6RbDoIVRAOghVEA6CFUQ'
'DoIVRAOghVEA6CFUQDoIVnjXQ3uJ3scvHyFwy8fIXDLx8hcMvHyFwy8fHdq47dUJK92EeQlrJkle7CPIS1kySvdhHkJayZJXuwjyEtZMkr3YR5'
'CWsmSV7sI8hLWTJK92EeQlrJkle7CPIS1kySvdhHkJayZJXuwjyEtZMkr3YR5CWsmQoalVEFNWsmSV7sI8hLWTJK92EeQlrJkle7CPIS1kySvd'
'hHkJayZJXuwjyEtZMkr3YR5CWsmSV7sI8hLWTJK92EeQlrJkle7CPIS1kySvdhHkJayZJXuwjyEtZMkr0q2gfjm5LXiJvj3BS8RN8e4KXiBo5e'
'PkLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4ZePkLg8p1guigxZzqUle7CPIS1kySvdhHkJax6MmbHeQuGXj5C4ZePkLhl4+QuGXj5C4ZePkLhl4+Q'
'uGXj9B4UJPTmo6sFFyWvETfHtxV/X9cd5C4ZePkLhl4+O+/fnMTeFF4Lu2yF89+iPvC5MfIXDLx8hcMvHyIrBk//EV0DSO/9d+FcyM5GhCMU5E'
'hQwSI20nPZJuEdM7gyRt6JqmgDoIVRAOghVCc6XKFLR6uPh6gEsDWoPY/8h514uS79OdmZkwRJokgezQSGtF1EvRppt9x+tyeOqjNxMgLtg/gk'
'qn0F2WD32NuH56kT5ZXzZiZ8EPFGTXYgXaqTrWLuPvPfcDT06CFUQDoIVRAOghVEXtF/PCJVXaR1swBYnmBcGpWP31xVHIKZ3jLFKhRhx8XLX3'
'BGLTzO6xsPO4TfA2ynuM1EA6CFUQDoIVLkb1dP/uYxR1btIQXGn9lWHKPoYZFPlc5jyg9UDp3B/RxZVQDz9pUbC0K5zdKkAqFA+O7G/cmdJmXi'
'R4CqIB0EKogHQQqiAdTJ1S7vwA/7vohqY6+LM9SIqUXEbRIdttoQwRQRFJco9UtGw4ID+518dFOAltONcd5C4ZePkLhl4+QuGXqBWb4IcUWOXj'
'5C4ZePkLhl4+Qvy+3srKUtlcvBz4b6QaPCdWfUuIxjQjH9ZlLuL4abu+p036D6eso7yDGuPkLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4ZePkLhl8'
'INX5VGqUT7RWMb98u8/qJt4OWuYB55IrffiiyNLfMCoG221CYLTsq2NqgSapE38Nh0CNz5C4ZePkLhlqb8wPFkST/p6s7PBlSN1+bdecfMrEL6'
'6lLGYlYnThDHVgZqVYxXlJWL2/jWuXvmMRkpx5kTRCoxOWGacLiuRfAERx/sLP2+uts8RZ8PScIzzFseX8v9YCxW+LK08QPmHiurisCUVe3Sh+'
'6F1XCd+HnJvvjhZ2bDah8C6jM+Q47DTafer/lvFKT2PdkuKgEA4HGeZDheqeXT4KCzc0MqfitSzcyKHO1MSVLn8GT8nWvtlZY2lJ8h8y7oo3g0'
'JIGcSyptRy9Wle7NXwrBjfVZhpELhl8INX6OP5mmvjQ9NMsxlgmkQzKixUDEQFw4PMZLbWeYL0jvNdsIX5dz/5kbDoEbnyFwy8fIXDLV6oBBQJ'
'if7Y9X/qXuz892qh4s8PSIguouiNwx4R6nxAc7ibQQK8bvMpa+KHVBvoc8MQHv/taT4DLAdA9MAi2E2rkAsNQu3XAw+FGv1DF6HON3NxPy9YU2'
'eSrDlMHZazmrjwnNko5hclgIYMAuMU5kJm6BEw7ZEtkWZAK8N0zys9IjH0xL4SNq1frftomuBVNdOA0HdEnN1pCtESDVoGdDCiTzlHeQY1x8hc'
'MvHyFwy79hh0kSTGb356ORDwseZ89vEJnvBtqCbnq4SCjGdrBfG/TS92nieI9Ik5XbqNzU9c80gjV6sjCe304aVfPA4IQp/TdE7AnyMt9cVN4s'
'soOn1kH90fKJE0HQK6482u4RDLHsDTx9rRmVKMkWgxxB+FqXEgyWB5Yy8+dg8m79GG75XTDLPL0FodWMY8NkbSUPGvSx3OrY10yAIf3FcCEHXa'
'shcIl4SG7+aHxPeCfgmLDCheZW8xCKNMUFvKjfq3JG2IjE3uit3l7h6kCb2FLKd4lSf6WQeTrYdpKD7broQSKXmHK0dBe1o7mDkY3nLlUsYiBF'
'Ie4N3osQHvNISSRriUbZNOWerlTxZNQWGVyUQKVMKyrPgOfX9oOvllfbK7KftSeVg1e11fY/bJhDfuC6WjZAGwS3UlEA6CFUQDoID5w8K9kR2e'
'xi9aQmqWtTLysscOHLjHHwpUs7g6p2fBdRFfk02sputadogKEkmqbINt17Os85Dt7hTF/kh2GjvSQAyv31gUEwx3x2+UznUiCNZdCxCz8iwxvl'
'4K8aVOL8zf+b0uC6Fl2OYP2BTaTqzKxmIKjMY+II3Nj5wmjWImjpJ7vrUr1na/8K8NxXBX04FAm8aCHzlGlzhGqmAdcie6t5I+RFYS7tW09Qms'
'0MPUpKJGnpGPA/AKqjqBJ2jeJ1mfauBSsk8X1Yga4MqIYkq/OXj5C4ZePkLg6oLVN8AaADj5sB2fu6yC57tVdBdas89u8q+KTVY6ukUSYPTfWo'
'7A4pT3IsKz9HYgBO9zMne4tPePAPz3H11fJg4CgnIrB0z6Mi2zJpB/q8QieCH0Z4qgtubvUl8ksYpVsg3llTEoevM00SLf1q6TR8a2KTTW4GEV'
'f8Rrg9y9mFUZ64mP+HZJgU2mGXZLWky0Gpq3jBda5TfghY4AYZMxbO8WBCRrDZupx+J/OG1kEI2t6+S3+EkTdYJItrF2IhzPFIn5C/L7exWUUi'
'uJ4wjbImudFRBptIuuhZIvrRXpWM1j5TteAZCN8i3gDoIVRAOghVD5GmdOVbXkXkQ5bldxf1YskoXJcqX2RDTdHTUhgNCDoCOKi8b77RcfwtZA'
'6o0muGhfN2idg1GOYO8dgCvz09Rs1ZZ/gVjYximnXsy9TjXHeQuGXj5C4ZePeaenhFmk12wHTxeD6c2ss6k1QBEcZMvHyFwy8fIXDLx8hcMvHy'
'F+X29hep16PLXWe5xhmlvCOJfeE1gSr85ePkLhl4+QuGY3fH2sg5ePkLhl4+QuGXj5C4ZePkL8vt7DiCKs/wt+7VzkJLC/NECqO3ljKogHQQqi'
'AdBCg6ZQIESkDpGEZmhyCVxQtJt1jMKDqpbFCcfs/T25HaSHnW3Vj/F7ZILUiC9c8l+YkzZVJg2kGPKcRAD8PVDp92mffVSKX6iuG4enM67met'
'3PH8c9SNWcZ/GaMZO6znxqSECcSJzXDknrKNlYZWi9djimCNC7vQlM1KU5wcYVsn+xVTEBUxasvqik3JCSvCduw2cYO4OKgMoQfi2HGYUvdpPp'
'YUmSqecqUvMiHtdNiCwaSo5yh6ldkNG+cIdIHWfKggnME8N/guRPaRYn6RnxlQyrkXc2QjBlOTX8qNQwcrNTHAl98XTPkjyztobivuwV6DAi//'
'7fBgCBwFRpHRpaXVEwOvnlPjJlflP0fw5esubu+5C4ZePkLhl45lHtfQI3Z8tTzzy/M1sQqalHqEZqOVivP1Tk+gT/2xXS/PfQSVxzbEgLIzgT'
'xgxQ5Akc5LpXazJvtuTXzPfrMlDEgOg95A6fcLmKuPPtzGK7nfzysttJFyqNnOqBBjyF82UTjSCqArLDEFWOyl0uQbJDc8v/f54L7WF1gXDjHO'
'G5lwmck/CtEOMbEvzhCaiUexgn9bVBo4VPhzpfkmekl34vrMqWJvUBFS++DbzvI2ZGSamHBRl1by6IWjkJEl9DVyALeAOghVEA6CFUPlAmL/mU'
'xyVSe+X/dOfxAQdiXnaDw8Mg4Szj8krXuECRpl5HkmXPKIgw7FICeGRJhubyn2vl+34EnUJSnZgwBydUC71g81l6vGe86preYGOF3k5aXUcSvq'
'5c7xJqCKU+X0NYbr4u3fdsiWXiJuiJXevM7LtFvczEFQvbrjdQHPj1Ac+GoqGzTUbyWDHEK0sXZRCB2FoKsCHmU9tBEYInwdrZz2uWCTpOznUI'
'Jcr6nXHyFwy8fIXDLyK294ilW7orW8fBHyFwy8fIXDLx8hcMvH58dsEka4Udgc09HLNO+P37Hzxp2lPzr0zG0OXQ9VhQ3IDm+gC32O/RdS0sGd'
'i+3nYWopOFnzs4+DkJT0FyTFdsOcOB7Q91q/1nAQaOXj5C4ZePkLhl4+QuGXj5C4ZePkLhl4+QuGXj5C4boJfLvOq+M/JnRIR/tQl/WYdTW+K3'
'D3tE4RrFbhiOT0Aqr1tYL5T7Vri44pa7U3kipAOghVEA6CFUQBX/NcTY4cBwkedG+aZJoy2PlKntQ7ivQFc4StVGH4ArUp3VzbO94s2785fCxR'
'nLv/vKZSPzwno5Dtv8guqx1mgTurwwvjlI4OYMpNQPU9TqU91D9vELd8/VBzP+51hkRN0zVk4KK/Utj3Nj0QNS8lhvLQ+KGy4o7gRRrwCWVBoE'
'KogHQQqiAdRo+0qFb7n9VnRyzCic/Wjk8uywXuRCNyQZhp26LGqFwuVZaYw4U5/swpYIVRAOghVEA6BNT5zw2j1RRRyX0bus2glDYdQlZripBn'
'3GCKjl5oxo52G5qAB1esaH31dpvsyxaIn7wFbzwdZ1XQLuVMjgC0cex0ueS1q90K/ogtKpAd3FoqXv5aSiAdBCqIB0Ehgod1BMDQD+Q8qgurmD'
'SyQ5KvpG2FowdjhlXZF2tCZMvHyFwy8fIXDLTzBrB/DESM6QSkXxa2D4Fn39grzaQUvEPsAdBCqIB0EKoiu1sFkgAMKNaYY/hfr/xYpKFNR9ZN'
'XOCAIJywFK+2cdYT2LeMsbte1g0g20BDTbRkLhl4+QuGXj47/dEI8LQ4aCyzBXopGIlNyWi8ov3kfEO/AXhVAGeaEpdbtxNlWV8orx4+QuGXj5'
'C4ZePkLhl4+bSwQxiX6iTNivdSI53iMHo0QDoIVRAOghVCdpewkRIU+Va1NVohva4RmAA1sHomHFIqCgu6nyU7XeJQdMkEWwv7XSoZP5EcguCf'
'FDPvi2TWkqF6NyJg5PvC5MfIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLv4lE5pDAvgLBE7Hbp8k3ro8UIAgQyVeKscWd4WgWezCbFpOt4'
'iwB0EKogHQQqiAdBCqIB0EKogHQQqiAdBCqIB0EKogHQQqXWx5N6mPEJpQhNnSCETAjOiiSLGejeP3gIjajDLx8hcMvHyFwy8fIXDLx8hcMvHy'
'Fwy8fIXDLx8hcMvH/5FVH57gpeIYLcIVRAOghVEA6CFUQDoIVRAOghVEA6CFUQDoIVRAOghVEA3UqJpgZfAtr6V9nKg6jLZa9g0ekm8jCmcmAF'
'q5DJtCNlErAlXaC1VrLlChp0EKogHQQqiAdBCqIB0EKogHQQqiAdBCqIB0EKogHQQqhF/3epAm5Hal/lV7BWMoD/Eu1DGkRR0pP0aO77dUJ+YU'
'tWlSifELwL92yG84FhHvsy8NmYrkZxCi25/piXz+ejXhzUCJc6X3b6RUYSV+/0JpUqfxaJzJQOXj5C4ZePkLhl4+QuGXj5C4ZePkLhl4+QuGXj'
'5C4ZePkLu0tbz/YK0kJSYGowy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy'
'8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8'
'hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFw'
'y8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx'
'8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hMMeTKc6lJXuwjyEtZMkr3YR'
'5CWsmSV7sI8hLWTJK92EeQlrJkle7CPIS1kySvdhHkJayZJXuwjyEtZMkr3YR5CWsmSV7sI8hLWTJK92EeQlrJkle7CPIS1kyHeDCEDPwajDLx'
'8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fYrkLhl4+QuGXj5C4ZePkLhloz5OW4sxWLpckbEJD6CUNXpEnYpSVrug3oQrJMWCe'
'7upiofMbjVEWLIZWfvB4jPK5MjvOUZBdzh17CcH+AkCiuyI7Zhv00ShjVnwsDpab7DIZlVoTLsY/ZneBF4TiHT3a09Jij8AzlWvd9JxAOC0cvH'
'yFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy1nqmk5hCnqTGdjnIAenkrVa0b0m6N4SQq/dkFghGgiPaWN0Foex88DRqUP/06kWkiPvC5MfI'
'XDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXLliM8CFfoLQHjAghbx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvH'
'yFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyFwy8fIXDLx8hcMvHyEoAAD+/qxX/H7Utpzvb0AAAAAAAAAAAAAAAAAAAVl'
'cXVl3X3sIrVJ9TyQwf4Bxvayb9QVqtMvvumm5e/hmpisRM0iiRLOgpLu+WmPkMjbzpuKNcTYZQP2cIyHOAcZ/bnVqGRd4u7O0gJd57TvVk750P'
'JY/BUy12HWp/NOYVQgZayEhG+WF9k9FgSBDSQftkP2BQAACassw4JK/PlTE69HE+fnYRDYvAV4paQ+Hul7BU9yC1rBxa6bbKjh8o+On+ukxCaA'
'1h6B+z1vxjo4P5LEvdwP+wuY9qPe3XACUP2wVmAjB9suJpS6VGDU1PhMfQRX/W5x2J6USernbtGrHZpCrUNt2r8PxcSLPqiLVV5uajglZj0SWP'
'vJBKbrAFIu7SI2y04j3wvU6wk0LlLi3oTiKJVivtxK+3HuYUR+uMVOfQPusHSHz9D1ZflgnAg+nCiCD7qNMljYJmNgt/mzipFejMMA+/D1JaaH'
'x/Alu5+ZaUZFN4y6/bM/YVtGfbHWGRQNinaT/63Rsnj/K3rF91fVjPl/xjkcPJO7shlrhVxiw5OU6Z/QvTvZ/arFRGQwHQwyjsL7HpRQLIH2+a'
'3h/HRJYJhD1IyPaHDMJgQ59cl1cCWCODiLbFm8y8QlvmSlQbNXwVK2K0QpHrfLtF+Op/zq/J6bFVpSN3Bm1NrWH8IPtjwIUzLgdJ+QYVs+wfNJ'
'oORY0U4ar67Q5oQN2NwkZanGGoVGf20O3V6xpMeliGIEflrk430yMM72DajvwxoTSOrU3BXGoIXiIc5qy1apkSfiOkV0I5H4Uj70glVj+Mqayt'
'fuxSOKl1n3OjomTebrXka7M0DxAyXOpoe+3sSK/TxME4PlbBwzbq4omay0q1QzqV56yNORg3Q9Z2Wr6YxsT5xtSN6PjuKeljQxpTisDTRscvVZ'
'ZkEvXje/6+H6YgokomcjlNx4TfLwrQh1X8tVUX05USkSOu/at76u89nBudGTSbvfwCiEW7RGgxj/hvfWYI9qG6VOR5mlqXB/XdGXD7xsWR5QEm'
'od+58YITUqucMGvbEmc7eqTQLUOe/KtJS5iqcM7H0iBNzyLZrOPZf4+a4gwUr3WCylYELNmpFk30+/B1kG58yqWoTEWFfnYL1F1aceJKrYE0bI'
'2MwGrdaqpVUWdbBo1odDlI0fjyIlyr9bQhieO5xorb4Vf9gfZMKx2wc1AB+ctVSw5DjpRrcZgMnhc7LCw77MtIrMu9lU/p/NZxTWNFsTLSMkzU'
'FJ1ZpZJzz2UTgpYxTxRxcOCPi2VdB47eWxZVtw1Qu0jXEkrFC5aJrrmAuTO1kGtWAF8Yxio3BDxw4FrQlkTdtyElHFvm6wuvfUvEQ/jox69xnq'
'3B+l3j8MKblQKSg66nPOH1X5DO3sW5Z5g45ppFYIHtJAuF2tefMoXw3iDurxgEDbe4VEKprghLodjafAyPjh6l3PWJQT11kbBAYx95J8cl4MYm'
'p4I+XXxYGn6cbq7HC6UoEWDcPSc+LPzMXEz/xfQZqHP1QAORf2s6Ijxgzi8PlB5sBMUe+M2bbA9V2soqqfOaHD5gkGzYcRtFn7QzPIajXELuGL'
'tApNWEVm6LmcD/8eW3WeQ+s6VlEeE98whbxjfy6Vn3WvrWPcQYS/KkXAfuxxK4yX+ggrUuLxGTYJfg/v/CvuNHDMl68xi2ceq510RuZmcS6XSu'
'y0Aalv0ygAAA60pYrHJ5hx2tC/7v6Zx7AhsndCRsiv22pA6PsgTZRcWFk/rBkBiX27zZpddxPs980KkDoUYzfmAAEy+QT89ov4HEZpXmWiqY+N'
'/a7Q5ll6Ri3NohL5xwAlL4NYFglD3PNoy/mu5PnrlJCbKlaP6qoU0WxyVHrQuLRAFycTV6i99GILyScjw1Fn0L4Ndi5yVzTPT1Qil5NvPUWQAn'
'TFyiQbykx9LxMvl4SJ1W9wNfCGrp2Z0u2xudhQbsPp1Wyg69Y/vOnL8CVymSjEHIzma9coqf+ja4dxZqi5RYkfHrD6heEW0I3iWgHZXz3O/bmK'
'k1tVSHI63u8MdR2N59hgobFxTX6xJwBVET1hZhLat7ryC7aaMR7ndWFsrs+JL4K0fKGELn2bFno5n1cXr3LS5kvCqEYgP02OblabaURQu5TUh3'
'gwtFPuh++LuD9iTMKnABKuZN1U5ANcszWTz3yuRx+i/k6QsP3jBaH9SI+Hkm3WUwiogvE5EF3zg/NckuYIYra5oef7IEn8I1JAlSIO1TpPC+Yi'
'XgOAqM6Pc7Bzdh56kvD7na9FIPGSgO9bmD+AaG823vj8CDAKj+7c54vPHehrsY4zjg0EYne5stTstsY5hyrTo97zZ++6YlbIrVO0IasDVixfZ6'
'JWXWW1AzB2ldoq4RuG5y2oJt1y0cc2rLCAsBaTHfy1wst2gotwb9fHE2LObNHxi2vo6stDuEKecZG5CSCBn37ZqbVBd9hRRZN5pPRWUiWS/2PZ'
'MxYRGBfMN4IEjlnmdmhJcKmfRQJqxFhF1+jxPTJtA5Mg19gf/PAbL70ICq/ILBLDCWWUjAEk2l31hjt/CDbOtxINPOQxGvrKTm7ahVhslTqEH7'
'7PbeqLn8J2cdYxa58xUeKCdiPiuu4aQwuEgU3TEILjKcuhKUdp6HlD2IH3EQM3GwYBBBybCxbu2fM9dvRVcPwRb3xSfayGzxFMwfY4qVjexdjJ'
'ZY8kLBFOzDPqimxIRpkzVloqA24yeAMePVGl43Uidhl1rnqpb/aLZDfDCIKyK/0DQ3y47l9sd+R+jG1cyrc908AwAgHSM7psNSKL6y7PayGHpZ'
'efeVNFRrNzu2RC4Wvu2GRog0NeB5SedGIEhAyqSAhEAswVsgiILfhjFbMPzywrMBUjON+WJBU5BbtVRGQqv0vuf9siHiSUiKWPmxfyAIeIsqZu'
'nZIxHlgetfDheOTeNRIaXEn+8KxJ1/00wud5YJ9FjVYYEIYhD0J7KRXNwUrVC+dNZpcouNOGXJg96SQ/P0Khwtwu5LI6cPud9irm14gAACWro5'
'FIu2Urc2OYQRsHEpmGQOWZVTRndJB3ZQTO9XKCVqih9Trd5svETxR3iCfy9wTCSiWPsb+1KEz7WBhRv7QsBvCw6M3T7nqHAo9RL2QcfB0nP+n5'
'6Ns4g9RldXZ2AAink/iaA8xbvwveCAAdOCGSSDTgU5BdgureMYcv6g4AAAAAAAAAEJop1VEQc19DELAAAAAW3xXR/8yVLbUzAAAAAAoVfH0v9y'
'QhIkHaJvFVMp4dpxEFPDtOIgp4dpxEFPDtOIgp4dpxEFPBwAAASe1rmule562Nwi4trwaDTEljETAPq17zA/PtlkHyQ2dt8CL3mB+fbLIPvrlu'
'6baKz0yceAAAG+WzWLaElyT70z5ZecrjLxRbmqRVDYjQUeVtxlOzcUv1JkHAZPWoZCT8VtF+AyesZ4KHw/NmUqObAOyx8EAwPR3UtqFoZxpGVC'
'1KuN+q1STV75QQPe8yaaSgeg8JVaFti+11kE3BX9glEVLqaw9D2KraX8WTIGm3LW+zXLIArw8yDKSo/g2VcvjuM8/mYgAA28ts7LDmL9yxJVvw'
'bRdaJ35RimhhBz+nbfKWEMbZiN1u8Ym0Axled0wwkxvDb14cmEBAjAuNGJsttGh8mOWLyApGZHolBouJ9N0IV5YdcoWBV1SQYW2HY7GJ3yLyvu'
'xEHk5h8mPHeVkkvOmBWdsgJ/TC4CSAMpQg3tHBQlToS+O0BcUrnxYNiSC0L0RM8V95kg+ql3x3WUkmbYO48FwyxXy0pCrl11h70np72UUh//Zw'
'Pt0rBOuM6SVBeYgQAJ2kp0/EB9/bNXVK2xsZK+CvW8UQMr6hQCO3A627gq55ifr57PSuCQ42xTojcUUIv8W8iOW+H/yebI57DQzjVUU4dg1jPf'
'3XF6/xZ9gSnUbaiuLqf4qVLdo7c0n8KNDX/uQ5mTXA8ZvJI/Bc2XMSYVm14BrUsMAMHnijPZjG/SdJIxFjzK479hOPUO27O1LGVAAqJaGeCt3v'
'AEo+1wD8FrHnyJ3coyRmYScROzyJYU7MIc/xjvogtQSil01UoCBgKj8bwNlwcHWMIbC4GEcUohGno/2kobFnTcbgtgXpAVI0lJ7leeUxGL5RFO'
'YOVnmpkFFSikOAIR1KL18lk3YyLz5zjIdCJ06ytpJguQ4F+BMWoulNYcD+7On/wFg0Fw9ZlZ7k3FJInNJh3S2ckcsVs80QDyn/9m+B6fBRftGO'
'OchuNXCs1pH6J5dMQ7jSZdx694IXQpi5AeZ8lEFbx/gqZxRj94Uo6f2LgjzQkt4/0RRMaIZSfO9ISvDD+zEQWcRMv4fElt9j97rdgSEM6t4YSj'
'xHIwlnrN5a7GU3JhcoK1pMeVqyhwVw/YXt8EJIuYiHYqczkAn6TuuzK9JdYZLvrNbw25JKBn8D+8mkLC/75GXmsabyDhDC5VLtxyTlc0gnkSYg'
'jvt6xfuZnGx39GWM0SkSPox/wpX64r0RYGZeWntEa6MmhatnbmwmC+hg+iBdewARLV7jPdFgnr0t+SFXqW3TVfhrl0DyQ4D55b+un46WBYZpcg'
'MAv3kQVmLNVuOshQbtcYXymoUP1ENhRcjeb91EZxsyxTd5BrAlB4H6ORYmsnwHk6IegcPcYtkLBgWfxCu8UK1LHYXUrfJP3w0hxm89exB3Uy6B'
'sQ2DnK0Y2EIa+9/6G7YXudZHcTP8y2mJwA0nhBOiD3gJDFR7nl9Th+x1yXaTjchaqmQMLRnUbgmquEGB4OXKWjONIkaWNDZp3XfKvoKaWp9wEY'
'pAoLzdD8F8aCUW+uQoVbK6fOy/Or+jb7pM5UqhvnT8JyTl4zk2W0C1Exr+hDeLRvgmilQsoUR20hAO34ZkHo0IxNaTNwEdQdZ0ozbLLgPeVoph'
'lTG/SgwELy03IFma+jjSz7cQwrd+qu5A3G8pJ+BWgrQDewbpmo3OFrIiMVjDCdNuJnvOGpiG1kmA1ZSA72jXLSoY8fnCgaHA++9IbYxMLjq35x'
'NJHa20TsHpQYWepK6HwEtJdFscQAbfjFDhn2L8hxTWkIyAaOyHTPn+AEc6W4UaK/bAOxfxSCfBrCMGU7CQBzZO1HApHKV0vd+gdQk3OVU49qv7'
'eULOPUhdUnd4dT8FN8b/mY3Y0FBePmDLvN0aedhuvjMKVTFEbLs6iMWJNkugiRDZBoI8LK0mF8t2ahG33vb5RqSyOKPY0h0dPmjAI0eeUgDIsT'
'vThHBvvCOos6GdSU1Ry+JCugkqFanillGJiDIQ31piw4CkZ9TIfMJ+sX9j4JU/lZL5mzsGNHbdnNDHlCgPVehiOH+EUqcsZKzot4nFS6xKx0FV'
'4HsRakJRYIfulJXMETN7IeZmPKfp5F6m03ZpZ7iCSxdbmgEeY8KFj1bd0tJw3KrGDCJvucm+S+KxmAVssic1icWINu10V2jurUqIaWBXxgTtEL'
'lx6QhrQvM8/yx4iXHCXJUbJ/3Twaa5xOMz7EfZnXMMDkfgg5zcZXcmznzX/lqzAEvkQSZ4keJBGgh5LNi5ZI9sWLIsP4hiLjVJwxGpF0YRSYVO'
'R+L62aWJyaRHmum727LurDS/PfcrDNh3V9eyfhvQWlg2uZ8mSbkEEvGLoyI8TGdAhxxJ/wFAXWu+KwS5824oluj7Q9T2vA7/7EdQ2iPVIdcqB9'
'vN9XwusJ+fRH+XYrvy5HIa8woFMhyZLCv3GDFcTi0lWn9mlk12wY+sNcHsppYTNTLzQlYkX2/kT7Z2c2d1QrJCbPwzO1hT5THCkU2BMeJQgzWa'
'Im6JVP1/ynTGlhR6bMSCxnjXZfhLWiniSo6X8zF4edSLT+UjwbWpgJhINMg4hV1Qxe0AfPMOQvRB99YrNZGscAj1jOrpiGFvmioGZZAJK107VJ'
'4upJxhhc3EsqOzawKPDX+MbCKncctNuE/bL4MzyOBjz06TMG/NsDlFUKFXJ7sV16ZkSSKZSLc0G4JGvGGASy8Fvsp6twdgyLsZqNk9DeZoPOzp'
'FRh+vkzyZ9rkX/tXX3QwRtnZYVDkOGbhkxH/wK2JD4DOrJ2kGJgnOnYv1y+BPs8r93PNPu2spgd+YqLMaRQeQYdg5pAiqfgc2h7RJytKiYK/HQ'
'J0K2wkq14JpO2HqNYHPcLb/J1Db7XE2E0mA2lk1ZnF0V4+BZafBQRiDl6FTKBC4OaAQG4lUStAjrYLgjz7hLLg3fnhc/RMbLDdDrow8w9QdUAA'
'AAAH9UbhlLpm3q0rmoOZlt7k5Rf3C8m1k9bmY/ASz7hfGE3ETQ2DbFRQFsDBsDR6lsQLUj8TV/aKHsD7ZQded/zE2Kwd7A5r+Cu+miJaxX4Ijm'
'zYoIT6AVNlAKpll+9+fPZ2INnbvfqIj0WATMEEnJ5WtYC6GlFS60aa6u8v2k88Lj6ANizI/3u411o3nKAhx+uAAAA5muJa/HjN/Fg7VfMeOwW0'
'9nNhclU6JIRipFJpbP1NzyYC7VdaWaAulDtvDqZleo9UnuM6ilyKKi7C6vnq8fx2sIpTbQ9BvO1Er05DXG46huiwGpR8aPb5oaf/6PN8Q1rU6t'
'4RWY4BfBoUFkN9GsslpvAtT616UZY8jRjEx2E/jF3AITWVdREhng+cJzDtxj45M8RGYl6xs6CX8RjlzVgmsWRCbfI6L6Er2Z2UOYVbZwKm7r2u'
'Oapp/PMoytLoEnt7cnufgWWOcSB9CdY9paQPwQwn76Ew3kUTMRb/zbdDNC3zOLG+1JPy4o+19I81H1cEwTGdAQAoGQIUhXXcQ/ZeiF8g0Fmjoh'
'B8ryjz+8aSsg19tJQkqWKwge3aT3aeNFsQ1sJWILSj3Go89rtmC9Hf7aMskjboeLucggJfmoQZ8nR0ZvoSRtVIcDhMOTTWoccgvlWwtBuldHai'
'ni++esvRkSZkcb410BD3jknOeepvNbfCFN/yhAnkr6/tYOSwzlVIORBquOwuZoVcWSql5sb17z8oqINBIBx+Wxr7my3ebOb+0tEtrR12ZejuyP'
'JFkxv3cEEqDO41Q9dQ3V9IACWtWETSYBwe/LyIWAOei8gQV9cE5ybS1H4VLmrK8vI2t7puA2wcb6dvMcFGM09w6a6GnX0zcmgn9AhQyaoTbCWB'
'Kxsg0PTfU8z8KdNQLf5DfkeCGAGHCzR0Qg+V5Zj7878F4BK6aJUsVhA9u0nu08aLYhrYSsQv2ZzPviuPclJsgfAAnVYo0inLLkutlmIqGQ4vPX'
'Gb/JdZJu+focIAEttgt843c7M0uOuEgK9+3+gWTLmwW6o3AMOjKemXre8wlYG2YIiWVKBlb9+BC7NRDrpLmu2mOwdOK5u2ivgaCrI885glrv50'
'BUJuS1EoZasdIRB6KKqVh2r8E3VBYRLGQiElXIR7Rp40d21es0yQj7xwrHBHdPEjJBJqG5Y3LU3kzzGorS4sv9aJnNvnr3ff/foaZNYCo8zFnW'
'N0t4CEbV4a3sB2QbP8vdLyeotv/8SeZyBuVQ+lWmVX+S0OSWdyk5/TW2pYKgz9pyaMqNmwpAInbp5COzSWz7KqouuGu/vKJSuarVaLg36nB2hj'
'a16tpr/c8VeFVVpo8hEzBH/6Dry5zeWmK6URCm5zIufztNbmPiA60n7sjrwwegkvD1whPj4kFTqpkbFwjEidZig96l7DtMbPVmKMPeYIb4YcvP'
'3NbMq2dvLsjgn/ryCNQZ2r5zgkjRByWtFJQ//UKeyUgqaWwi9+a0yb3Kavz8Uo/GmipUXCx2sgwHGelz5BqshQhkKrsBpGwmndBN7QqrF0pxP8'
'4TZDF0v/+GiFro2PP8sIP8I6CbuajRnwww/Fsd9Mm4MV2hvEucNdQ1cadr7cQof5Q18Q4voj+trlOqqtX535OfMMVQdPQXxhiGHxwzRPrUdYDT'
'tj+UI3IdqhjqPru22euBHogkeRTidCcvStnUiPLHT3geUf+hR6r3GCHIE42wf7Xh1dejZKwiqslFcGRS5MzhCuOl5og23YDpdoJosze1EZiKEl'
'gzmcct5V8zzLVQLYR+uIMsPnKnooQVzfLCwLTmFxvqCupPOIOpbkTkrR9gz6olB79lVf3xiJKUBo0i4Tiq08HsO6GzIgwNvq3oe1Hg/PVbcygO'
'ZJDuJSBSWnCqlT0DjYHiNGvEfJq76TDCVf0OTJlOqEPo7rTk/MtXbt8/d1h0PYNQ8zmo8uT9fYBUTGA85Gp2Gdy0e2inw1lkAyFO49RDg39Wlb'
'ozd2pn5Egya7tJuLrZCka960W53XLvAG3QtwUGUVsRUZFwuhbSD6iQJB4EjLTI5p8SI7eCJMoBRoJcgSbPyvITBqgg3HGBhRi+xemmetKAY0Mm'
'63TGOZx1ar8INP2+kO/RE+D/IHtl1gY9zdRCChuMQprOOD4TLkZ12YNjCTxp/WTN17hC18Svt57iYjXjZlQnge/en6uRteuTV8PljTh+B9a1c3'
'lHZNLAmgVR6+CHHsYdYMsHeMGbViiJg5akGBSzDCMzb55zbM47ttkPcYD0s2En/YkYBtpWj/JpGedkt3Ie18ppi9K8pFs6BqU+8P5YMp59s7RO'
'RS0DrUHE/d+ioqajXj3IAsKPJRcXdHqI+L5TyCVrwsQYdhSsyT7ptbYeOjuG+WvG32QkmBu79RQLL6LqVUlWjvpq4+INsqV2AglZWu9dBovDiC'
'SFyfFI3YqBxc0ghRy4LY6BGwZ1HnPjSMI5Y5jMQ7LTLFx1mgXynmp3VxhW4lrbmmvaF0r5kzAXpIZAZ6DM1HdKJ3f3y5ivXmF0Bo6UqTXovUd4'
'FqP/dA9mUSnFBEwVcX3bdOIy1x9oComtkEKJcQuWsYXExrPywuPjIbTX48++ZccXGba/ICqotrkYxdCdhEECs/ELQF5ia/g5OsJBNt4G99V9qU'
'UOKfYjFEEirh+sALxi5cw9/0b35lB/G9QfsRk5xTswxE6BgkInVcMJqKvkS4HGHqP1uh6HX4csJNePvmu3OlzJNN4BwSLy4CmY9rnigP1LEo78'
'R0cuw6Ibx33kUzcP4JPIptljlx9HMDnF8mMF1M9z4JyOB3zcVCywTapE1DHUvAZXgGhg4eewleTPTKTWr5fNEZGtDmPzFPzG4V1veJnm9RF3fd'
'o12orB/F+Shj0T27G/pWV0yXIT9H34M4ziz2rQblYNbSc3h70Dxd83FUzPCuW9FrjQr3W51hHAGpDj5kIi4iS0YbpRhjO6IHmVrFWRK0FGXSiq'
'KlVKtL3pCazoB+R6NIX7MFZ5j20wOw7RhMy8egdb4zT3KvoJmM7cCijIJd2gfEN/3QjC07JuQDODEs2fspeqW0v2LWBbvGhDC/w6R2lcnnhKDs'
'jZxQURDqA2309Pt84k1i2vXRYiYidERl5aU3/YWc6y2kCBx84OvQbTQShHzdiTcdorigSKRNQ0kBnV5TXKKzT602Bey9og2jt9ckEvTlteHicN'
'T8YZyjjvPd4WDnVJAmo20E7179YWcUd9GdMTENkFvTJ+fm8HwpZG9/LP78CJnZTCa9H7UWs4jo3z6jm/Ik0LQwwvdd1/baOHVt0Dhx++HvZSst'
'huzrMHEPd5CazXpi6RhkskLfTtbjkLoJQU9GIsXstygFAmh12p07x8EjINcOY9Nej5kd/spAxV6rdMHt4L80yRlsRkZymP8qwfFN5thfD94ENO'
'4aFTPBa5b/FZ2sCyBuH2ZO24kfqVAqCB7eADpryTrpPYpG/dmGb6nltMSTV+pFTrPhMnfN04ij22FSYsuf/WgdtuBnylQ53EWum5W3+Fp+vBLt'
'KG8rDssE77p2NQpp3FhqPWWxM95EWXd+hflraIxmktYFvMn0mwVoMpTEaJMqnllnv0wBRRECWvbfZshf68VAwPMLmk4gEBR7jzgSO28cqREH5r'
'kLZBx/vd94fqjy3lwRwabTNH+MYQNvc/aQxLugR7H13zHi/+fRwaRVNVEvKhLoAFfDEeN0HkwC20g9FsR/5ZOKMnuqHMInlgCys2yp4nQNwFCd'
'd64zX2gEkvPifJwVUXe8gaYEw7VO7kFzJumRjiq8REAPlHicWjo7vq+oXuBZUELMFk/GFXK/kVt2sVGb8eolOyTj+elqBEjzlX+1ZLRdfT3DUN'
'i2nRY0TpHf1nrpvwjB3BYJ7XqB3Qq/+z2tVguz7xBLLPhvaD0GQUZKF2ZcYzftv01ZVlYnE2X/u/IHtOGbCD+89rkj0290cJ19p3OT6gBSBvS9'
'MQMGdahsFt41AqQ7rHlGT5AnVe9TdFwA9fRdV+HtBgN5G7d9LJRVGlncdy87QX1aPuTJcPu1ENy1d1JJWgC2C4cDA4sNRkKObk0Zv2S4EYG0xr'
'b6vOpLVLSKC035sASQgYH2jZT1kL7B/lQ3nrlvsqVu2FsltZyDbWG6u5ooqALfoSyc3BNFEnKABpt0bK3P/6YX18SLMDqFprqqGkSOXxr0YW/u'
'0x8V8xEeqGjhNO+CQ5+SK0DEaOzuJwaX2O2a3V3NFFQBkTQhu+SEw0L5FwL0CoAzJryxMFr66hQlxorcAZ1Yt2rMfKSRq9nqCufd11RNwMZIJQ'
'ks1AFdrDsK9AoKR2lxWQByiad0MgaLNLpnNLWPYs9UST6vDGAjeB2WHxqlTNwf8+qgoxgJJFxVBNsDZlWyhDLDWRSh3KXooyCdrP8f/8BcnHOJ'
'jle91VeB9ehHjxGRJWY6jeKpu1df1Y5emPfd55KTlEGcl2ph3hQKLcUJXZCiPhX65R2JG6bnzm0GgQMWGhV2p9EIWTOuIgUZmkrQ8MDJX3xZ9T'
'Q1GZbdmn2F9ABdhjA0vB3Yn6dF1hKDSIGkE7x/G00OIB1MvWDxPQyS5dVf805VVIsyirO199eUoKD8kVoGIYbLQfWodKAwH8AB7fYu2jPV6bA5'
'z+mrjHJ9vQgaZ60imSU+lbP/PwOOxmPxb2vy4VmR4XvvXtNFW706MRrGmgzBCKAJMVzkz8YgDIfTFDko646kPkCGt4DKNDGyDIavIxuaAeiq2X'
'EDakqbv5rqY/VoQ3hEgiOF8D2gccQrdpSqm/aW2c8R7Di7DPaHA1aSHjZF/5+ab0i0nWl2TrsndE62bmQGNv/pNm50oaNWSgbjOYu8pJWEdfBN'
'tw1xfxgQBX5H/O+seT5izrrY5x7Val3TsNKaK6AlmgLgAtn2oukTuGlUij4hZoEkxcDkI7u5YksZW9tFlqkgb/BpLoMYdbyD8FDxdsRpET/FyP'
'At8G9cL/21YriYM6ylz4oBT3wQSp0G3fghDSMklnvu0MTxLP7GAFKiPC+FDOv36+yX5by+oXIbw9N2yeXYz80PTX2qHlxlPKPp+QE5AFhfu+w1'
'E/Braaq+VxO3CK1Kgg2HLRPvp8gZIy7pp/XSHb78sK8Fil1olxWLCeO8iUsO69xay+1l8P0/j3lzDC4P0sU9LFm6eIhYDGZJZOzdFd5gc4aIXn'
'FqQw8SULu64jhdpf4BLbhdvVKARX1Wvt79+d9YRNiYgZVuwAR+5mnC9xVsESkP5uCZT/NBp32Vm6h4dLbKIS3iwGUcF9sea5SxehIhYPlKXV1u'
'ViYxhPGSfPIpJGLChlzWVPzT603kumK+l0lVGBzuAYn1x57Klz140jmKCtMXWD5X+POraWc8sY0WP/Hvrwu3GAdYO5UnGlO7yetjD/i/MIIOLV'
'e3oXztEVhwVFKtgDDWTDUWH31B4GektAOlBVzNnm/S04wTPGaet1ziEFOHd+v4yw+of+VMOyfJzVKAlljZ0+j3TtbXtWENvEtv461j61hBnj4i'
'0gUcGmv8P2JcPfuDHbOBY8t8gvxxFIGwtPOtwiHRFM6lFiSbm8uy8oOxeqkJFs0fNXBm1LrBloFGiA+KgrzPBi6hU6z/QD3sp5zYkygfxT1Zjc'
'mYDrkzu5gM0RuqsUfQurSEJfYvQyqod+cuzr7ChSReoTHGJRb54mnUO3MA4BhCYRdyIjbNr6IiiDWOzuLL3Y8WrMaHdjb+LyclYIH4qiq9LP8H'
'zuOfp8GirOqbm1azUO2boqX/dFKPXQv88VOd5DGzaIwoV24i0/5MbwmKcf7wc+CJ8LxURTrkwuW00eg3HQf60hyydsCoH4XXy4srTnCu4Gq2C7'
'v6kO5O69oPT5xgsV1uAXDF4Sap7TbLx2aT9iRvpxncjHE22rVCTicRlNCgxaxIgfSBew2/89h9yLK2KKf/YVHRIbg/7rBPP74Qyv6LHnKHpruK'
'kYTbQiHg0Q963cYktV7GwXOtOipgb7g6AHzIeY1+BmsmNPQRN+xgFZjEJdxxG0hARmMZFjvo5lfwjInKG8X8uihdUO9Cb9ccYPSJ2KpMURmiHQ'
'PKjVNcdtQJR9u3Hca/W11MHe0PEy/r4bWMst3/0e2SSKLAynEvMeKWMTUaAQsfmgf7MzEPIkq55Tw8YATnpXjLiR6tV/AS5CDhrWYC6EBCc7Yk'
'306zbkZeAnV/RnV8wl0v5qj7MMa4pc0QZ3sgTLTbes1pdLcn3HpCgxu/q/Usio9QirDCicwBzTBX3pEUkhzSIk4fgQhDuBYhPOtUS1YVa0e788'
'k/rH3HibS/+RvrPAiDlPauG1uhvr+0qEE7FfwnFk5AYplUmImcLUdjQAqTM6Z/DUpaq0RVt9BDQeZXIq3TBOTHw/WKxd1f5VwH5MCJK2VI6Ad5'
'5loRmZlhiXgM6Y6Fh5W9VomNmieB9UO8l0Zuw4uHRhJ9fntUH2smzIN/GH/kBJPzBtYij5IWapG7m3+c+cTNJT7QcJtwrNYStXZKuuJJpuTpfM'
'z1QKubAJn5vB850POAkY5XS+xkYaXVp60YcCx37R7R6vR+mADMQpsS0xPbmNnMhc53MBPB/CXXSj+Y/Wqd3rmj3WAU3nObuCPZ7OVuc28XtGJp'
'WWzlbQ2JtD1bfx/ndFJBurYq9gpKLtS1PdPpSTF2mU6nC/gTX3hqc+06qfzxV/krHLv8gq3a4+pF5VIg6qqct4RWXQfee7Ncoi4RAJWBu5xkrn'
'b6q2BGpsEn9i5Cqin3atpwnAWlFK0LN+roEp8pCpqNxphIjl411YQEE31xnHiRMQ9PybP33jndH6ih6NqebFk/dw83P+59f/C7MXbLqYCZqRnD'
'DT0M1dUMzqZKi4cvaBVBZ4azCj4tCH3LepLBrxPFTGMQWQ+T8NbUiorEKyPNN9nep3g9ybOQWJ/CSJzDg11DTVPM7J9MGGpD9v3iOYoc+7d1gy'
'NiBV/tobd9nsGHIxsrWIisg6YxxxmMWcbNUDQ32UvlsL8X17rhs3DIEQEO/3XAOK3fVxC4PBOvfyaD+b1wKhq28nIEpm6tpM80TSvvu96i6CGZ'
'sSIM38buBaoSgHFN+AUz8Z1lE+v/VfV+Fw/7oLH2BdcAZp6UpvlUtVtxoMiI92uQqIJ5f7eXjK32GWlVGW+Pt/+Xg/9XbomxubetlcPEzAeWOT'
'NLEW9Ye/NmoA1p/JeTlcDfDKfyl9MQok3tEfuCTsRjG+a+pEv0T29rNHaO6ks1DFO2kx9QLl4OVre1zP15sh02QbEYUcg2if3uC+QWLe1ykZj+'
'Ps57+7OyreMIwqdoVvJvl584itxOZlTDKmojj2dAjke8pgezE/sY70HQ47Z9gY++nHmni8sTtlE0Hx7W5IJIuSCS4KCbFAlYUXegscd/7LkTGS'
'8GDmRlpukEHioSL/sE9z7l3NOrOeVln+UYJGs5khexV0Px3kDhdIpmgcv1PqmPY2vpaSCbmpMnbFdckiTe5Pc9PAMvIrnzdQrAiK1js5NWtXBh'
'E4Afb98EwDtmJ+ZXcuAJE8m9vc3M6FPlr9aFnt5VfhtZKW3EzL6taiAmOyDB/qKbeGVgyk/1YraRwSJwU6yiwclclXG1bilQngPRU8dgjn0/T/'
'sR7/GJv0DdDGtmFTTLmusLsZM4TlQRdbANzy6SbUlaeab2g0t2N48TDrlYaiQtuYCEx47QadDEcXS0+Eyx3griMTQk2B47/gYlDlC805owJFX+'
'xAUtV+Tjh2bPdeSKIctHGItD4gWfQsTayzndSKHUiMT/M9fDMEOvcZdNy8ZWqmTnKl1U+FTdm7fADTqgLEM2I++y9f0eMAV9Y2k6MkbTRiSPgl'
'PFVVybOvGDuh3aLsuKC0cHlf8kRZ/Fil9UPQNbb/mlJAAky559Y5oA516zaBladbO340I7ULtOyQyoyOAq1is1dUZuQAa+VuD9ZhyXZpQoVUC2'
'4J0OGBZxwHzuhN25PLg2ltRkNSs+sb7dP+xOEPDwE5znl20625U9KFfpeZAG4sYKetlSWmSKhCSSHpWtP6xiBtAu9V6GlElM/Nntjl51iQPeB+'
'FOm6YRoqX9QZguNtnz61bFYmO7fjfVpyCW8wl7oEWp7v6PCFGLUS2YpkUHmF9CpqiN1noeXXFpP71605JRi33ND6Kgm21psngRSE6UP8bRI2fa'
'Aw23Kt0yyrgUOyTdV3R5VIR/l2y4MMCfC7SSVcuS6qLTAbodKKoxN6phzMAijH8EbgwvNEiPTQrPUI/71X74DBw0pcMIpgh9uYd9pn/alZwx9C'
'2HcMEjH/cbkfI4h9I0fP9Wf/Q5/MZqLJHm8prGdMfPOoz28bJm9dWUFl1elpuId8W7qFYGwTar7Ttebve9KD1rAxFz3gH6/BMA7ZifmaKBghkO'
'UdICyAk8NUdp/lRCITxmNtgMbQgGBrGbMEqgdeA2Z9Envw8WIRSkx02CQMEcocInZuvHUqixhGwyPDaTuS+8IFYxywoLqrQ3zOnwO2HY9NyBv4'
'0/pIZIfWQc2qIZfrS4Yi0q9hETZ/0bNjPI0MIWqKwm4PZ9i2NrqSK7iMmEjlbUjDYw5KhI4FrUXeFCtZT0+YhXXS9vdaLEeQni++85YWXMWqRj'
'yoix0twN3ccAwiGnCCksQKhm5Jhhq8p55aueL78U7fCaVOw1YUQkwPyEMpDP4ayDvXTOpfJHDufoJ7+LLDD4LzrKNtS0noI9z8M7Y3PGY8VmX+'
'0GtJta7a0HZP3ajpeXNMBk0u70Y9NDMuHDALrboKACOQgTkhwFfx4lnQDVWepRKujjlcspnuWpDXFnAiP3DJlp+gh0CnYsbJ4jq/I1tz1yieEw'
'C4jxdMn61AAa5vDXkmlBUFqFiZ4WbiL1FNcH54ydtrm8xB48vUvdhqGpTi6tNQybs4w2rX+RWmgcgWuMUDAkNvYxyj89V1OqnLm48kU3GRGg0o'
'FbRBvPyK/GZhpnShElBX3TSdT/fKc+k27DNB6H9iC37jREc6aTOztuOCGLPmEUXfuNtMzyZdQ8bxtv6Fz2GDuDFr8VClNTImjP4tt+PUl7fGii'
'RBuu5dPxKVuzgmsu1e9CJY7n4pCy7CzY0Xz9Vxzm74QjurnnZjFfVQ6ptQgW3w+bQyAcyceLPsVv4rOfgXikEq7/wLU/WDEFSUaPBAt6gV9ETN'
'bwSS3Q9Uk7VSAjbwf+rt0TYxmTWU2WxDIbLZtL4grYX1N6PZIpxkUjxYq9BOEsV/wBHERrPvDIaXaPvz15T7GHT5AcDaHSZWowcgOLv6E/uFL1'
'44rBPbmtJbBg2Uu+3zjEvBBAVROCrpX3PuQlrXgQh8bmX5GC0LUibJzVqbGqE+YMuICVHOyga71IlXlcfA/yc6M5unXhP+fF+N2ibWzOCimVQE'
'rtGXpHEvCglUsRIYdTxtkwrcSGMPRmKbCbbJ/V1ERK3xbHxv6+P2quAvjH5NAHKDw8MAayaMGqhDVVegBQAr9MU0+lgsSz/7J6NKtp7z2L9FCs'
'XGKDl7egmn63lGrF1m6nVX+1xKFb1EQKrTL91gHPs6RYUaAozY90faVeuc3++zm1peTGuOyJr8vTGy4fx0PrXJbodFJgn27cBrc3OFS9dk0DkP'
'q+MP8VxeoyryN7XTfTLHDzcYRWWt6Hd/Sz1URcGXxsUqtWfpxA9Onne/HUy7PiLnkdMskkAX0KWZiRVtEV8HO4nXMHqSOfN6CYMDHGGNMEnZd1'
'Was7GtBju9ntbEIbwWwjFJzE7EkNBE9zGEM0YgN7aRoQyhG+Ug95VPbrXsiecUsbi1pdIO57m9od+ZdGpkCXz5SzSfzLikMchslrXuxvU7CGzZ'
'tw9WEsp5l40qioL0Bx0HFCobWPz9MykYsfcNgXwS9wA0RRVtWrxS8lfPT0m+HIrs93kRA825vcx5RMScKA+MyaRHA6JphYbPoHjYHBbRKVRhFy'
'GoBlBowXayLns6p3X1rALRquBxLAb0jO69RWkYHyGy8CpQgKvHvdXaNG9l4h/Iq9OxBLkV3AM5fRYCrhgWWtZ4+O6vjsOdsfZtjp8/JnSY5p4e'
'RgxoEMMcJ43rms1AyCYJqg1+hTiVcGMrWEXzMNMl5syrVcPTD9hOc+X4sQXmEzQxMjjSZsOUWwaVwobktEJmuhJa6ovyy07MGoRn1XwPeBL0bS'
'N4DRVmlWcCDxkSberPO+1N3oyLRlvdb27kk10AHAAnf4WvuCF8qYDXuL4/rdF9H0ilVpqxZrbSN8T1tmYCWM6W3Hwb6K8xWpp/SM6ADm1Stz3i'
'U+rA3nXoZk+ex5Y/CQPLP6AJmF2PfIb3lVy3Vjjp6jq+XNynquZ7PrgKJ3RFYSwwqxBN3A7hx/MuhYjMEnWnOOaD0UIrsoUTsrJjrGRh6XhgLz'
'yU+mDvqSlH5ld4uFG6wmD7aj6rVNcjxOoj8TzfShqqTO22oXefOqVN9PMne0ave2/Oa6Yhw7rKJ6im68ElvELRxtwPxG3YqUVME052jPct4FAv'
'Cifm503w2fgLoJXI8nHBkQPR1CNNtQMBMPT3tBT8DkwWhCr3gQUK2SxQU3ccKBRM2nrGQWgQd13N5158vMyCiNcB8jnhWkuxeqAvCxy90BNgs7'
'zipJoGs4dC/IUeqJ3hVWi3i0ss/aafojMiG1F9xb8xwoxGMu2GEdWVueCUWKxTgr5YjzIcvFvtfBsTlh7Qgph/eAfiwBy11HNhjlTpSsHChIhW'
'VoX8WussCz9LMKCnm+JkmFegmBCqPV1Q+LXoS3Xrni1sVIiNo7vq/LpO/NaDYlHw+7CsyNwe1AwgtojSqrGB1/+THqT4G7GnUnkZB4zxymOExN'
'YlNJTok41yM7st/lGnkWxe+VzR3ai+B6pn+8tXfbu79nbmRcidlROsRUum3SxT++zygD8LOI1jTbKtMYj5uHpDX9kQwQudL9Z5vegi2xJIkX0m'
'3uFMW3NHrudX7hkkmtDz0ZlR1Hex5jeTYrYhHK3lUs0otOBHbyBybV/jmOH6yPEOooFS0baeK7uapzAo4MTyvAKvj9qrgL4x+VxdgxlXvFY9Bl'
'YTPTr8+gBZCSnuUOtRK/kYqDhFstqiXlLgmkL+w6T8BW8qhoUhk677W2Vdh57jqjfWcn80sxdxzUGQfzZ71MWYIfqLnzjTEB7axLYg6rRfQN60'
'FuM24+FaXenrSjiysDsMlaw3NILBPLYUGdVOfPv3dOqRLfdfqeipcWmdNDzm4d44J6BzXIKSMzVw6KV/xskfdVjKXa20liqxnmpfqf8bq4zEWx'
'aY51QyF8VVoz543W3xD/q+uGic9NIZEtQypnrRFWGxrbD3t91ce/JZS3JhUEMX24HRLwcni87ZHDvCIOcIuIoVXm37fLLTbdBWPBPcQWvXBe0T'
'YHf8nvexB1MdYwKpNThsW93Xm34KS/HhH/ztOWBUev4s/u/6F+FaJQveCVUIM/PGKxRr2ClDiZzHE6JjCFQd0zDrJwzQohoQG0QFgBHJYp4Mqn'
'DFtweUe8GUCaRxyzaonE1a1M7IvHxLpSN17YIoXjWh5CDXES/LtiLnJhXu1maVOF6XOp3sTgUUyy90bW0FlX56PChlZeF5JKk56HIbTsutR5oj'
'sA6fY3FmOdYQIRmKuLVW5qGjKaGcG2XZVrmlRhBUdNzUfM0XQ1U+2ZdJCcMS9zxKHkqFU+4gWd+DnRxAw21beEnsTDSDxCKaGuQzvGoCklaaiA'
'2r3EoJFVe2+ME4jHivN3BO/lGHl3mnVvVjQgw2P9Ro5kYWjBB8WYt8uPXqaRzBcnEBhrmnXPzCsmPOqHhk5MFNdlUoU6hUCIZFoyJEQYejkoov'
'gHvjtrmMx8968//ZNwXMZUfBeeXcDE74iyx0yfzwv7oW+ToWxXW+D3PENdlBJXjnuQn4Qf0duHT/PI+DZiQgJOIJqGIWWBuqEcA2vywChaFw7V'
'eV0lekyzM1ZSah0ff/Y5hrSBuksKNWwkhWF7v7CF1trMcTsePul7TYZtLdF0o9NAkFSw4ZMvnW6zkgIqN5YDiQ57JBg1A1aTC+cODSaqjYDu6D'
'J1kcxkiMQXLoQ5DJG0S7OVyL7FHCdjxjZiyqwa/KcBJBNfqoa2k8e/7fo+WZLjRZW41XzWZUSwUFeJ1ZY1Axkrn2rlWqdUAwZlQqznDBpWPGEa'
'EgOQg8hDgMvKTwFdIMJUIVe5cGa7Uh2ZFWdrlldfUfaEADXMl4AlD+gM68wSydp/EbMHW2PoXVS9sG753jWygRG6wlhUmr8UPZchrRk/j5y9ab'
'8TD86QbIFxGPcf6sdFBUEVVHynYkYg5ZmS39hNMkN39XslPBRvbD+1hGGhQynr0rcA8JpXxZxZhGZomQvBi2vYflq6NtaxrtoUR7NV5O186rDk'
'/N1w+LzeVBzCaF0rOLK9hnHzi3YgffFEdWqSD/KuYOO5PUjeFGrS/Dz0wMvp7uuo1ugAAXQPFW4RANfQ6Iyvf7ltu2IRKVB4csiPRoxCIiZEid'
'AsfalnkGIuZfy4fYfumZsvzVPxZ/EKfCOG98gq3tX3mgz4xrakbTomAz/RU48LPdCjkSNqOBZNyDoI6t/BraB72OaVjt3dvTr9TrNaMPb6bVyY'
'PktaInY6cv8EoVfb4rRbpD2ChQ6KHZZsXAIpzQgd8tuoQuxx4adR5puq/DT0wx1Fn2DXWFKMEnr+WzIGOQb0XVNzrwwnZfjRa/OYPRldA6RB7v'
'Cvk64Da4nY9oIWAq1ZXaXHIrS0UQGgkb721Emq2mFN5NjjDH0tsG6i+zrJnCU8zJt1DkiNtzmddPt/p1+Wg0RDiT73u+sFEyF65PtWC++/53w2'
'cq1FLdO4KnhfJ8OGeqDuhDdFOuWMHJk5mYa4zmGMRLyzG9tpd8P97tzutinni3WG3LYVBizJltTQ2nFqg4+GYI67M33O6AQzMSl0zPavR4nuYU'
'op1XSBjSlDpzIUkjJNe4x3h1+gNytq1CTLU5+Tc/uU/6vfgvDlExJ3BkGtwfDTN3iUUjK5Iu/HnJym0rTM1jjHqlxwtU/3RgZBqQx38sX5q5yx'
'+H9VARQpgfk9OAhE4UkcxmA6kR6Hf8awB0rSAaLdKIsGc7QQoq0xNvlmx/RxFbD7GZz0caK6rpUVG52mOIyb8nUfRRYO3F51SL4xjpQalI3yUo'
'Xcyj7BW5PVBASr/S3nKl9kIvI3k07oS8c1lTtD7l7QrQd3TEw8HCUf9G9QoHaLhd6RaoZpLvvWe+gDIYqnEKqvujIGI6pR8UHDN2DUQ/i7xUfe'
'sbNFe1sudj6kJGWW7BZ4/QVmrkfj4ypCUeElPWdw04FDYobZF8KPH9TQ2l02HORUXS3bXO3ffRdGyhHXMZoM7evaQCe6oa1RTHTUyooQmnUFPp'
'Q9Qq1cyRwxOVzUuvXFIbRpoC3dL11AF2AdHlhzc/cjUysSBEPLYtJ9tVSlrB4W6niDdo4061G5Nwrn1UWIxyMpsei/EAxxHAg9q+vfW0a9LYh2'
'8yEgJ06LrQmJ+r0htXRXEoxKafq9LfDk6NXZmE69JZz8XNYa6PFCWtilv9J2FBvxkcBYj87PEk/BIRJt4PInYtfm/02bbT7gr2SXGulYjPsLtx'
'kzroFb8slPeW9xLaf/Y5PtzvIQ3dAt3ouvA1TfO4F6C7jSH9HVth89NO0Mgq+l8nQrtGBlbEWY6NzCnx5g4eBBLWWVX4IL0hnL6ehaJkf03O7D'
'ShZhzc/wzc0V6Ws4p3lSU5+qtWM9go/BGAHdScpagR82Ie3pvUoP5RypI4CE9YdGpusQmOp5QV9g2W4ogdq4VrX1b+UNytsMH1ig83xUxhFOgJ'
'LQ5vvOgZzrrGsSJtu8IoiW/0cnTjgaUvUnOJzOFAfZTsKP6JrpJhvXgjUHB4SRpIsSyDrEBKivtauEJVmfLf5Pwt2fT/Yg4VFQQ5JP77rPyn6y'
'M/TiFI0CUw2ZoQngko5g4ysmj1s5NVkmBIc3DFW5TLL2QJ5hjXzcB+IlIO3v1XieGu8V8ja76ZwblnCDryAWTJRIA/c01wGOHsY4ZlfuzroLCt'
'PttbuZwctK9jFKHU/5tfa1imzRX9B/AaMbf8rfOaiNl7w6gPhKHl+IiaDhzCMIlaMV6UeSI+64N8Z4uF8bUw5N1vWwOq1fdN+OFYMVUiKUZe+b'
'/kl+H7w26RXoqury3MpCgMRRHwtQCaOxsAdjDAkV3MveuLwbdNnGwWyWnEU1CIdEXdl9lFC5WYbHUK5i61Y+giL5TGTQCFm2TnVvNXep7RH+TV'
'FJwqRNOnltymkc8CLOVd/Q4tR1VDv4cTWBWXZ9vR2SvKNR2X6pVixEF4Pf7fIPx9aa/JHOQf9OoEZs2VEDyNUfDAR9hcw4K/Cwnjm5psP9hwWq'
'lIle3zAUZzKH5w6BY7Ln0PkGrFprwztrnX/fq/Fq6Eyzf8481BJUOBLTRUErURUmaV44tGmGhxwGdPMEhD32yQrej3NZ9ViOVOCV8SDNHuQn7D'
'9zx0EG7K4d5SEKelNlfd3gAAAVxZy0g08jaOuAXAB07uUTZwJPnCrtn5VNHjTv9Bav/WXxj+/TIUuSIEl+qLTobDQT3Pj6puCQqLuBVK67TTBD'
'NyP/sa2X0psm1uA9CJ5wcL78dsq3eA5DqBYsbrPHq+B1yR1SSbhUjB9sU0CpdfFG1v0QfpcNuV02gXHojhze9rrXGCV7gr+O53/MKELaugdH+H'
'ux73y22bFFxTFw+pRa10E1Tz7ApesKludeRY+X9pYZ0NZK7622ZqD5n75zdrCTpmdixkAAFPXiWZj+Mz+d5sktnySB4puj+zyRNAFE21cAAAAH'
'9UbHe8RDAICCLkdrmU/NqGer6npEBXYXfEqqm26BkNnAra61OvqSDfL7zrq1aZ3EdoFPQGzoAztKJdS+fhmFofkgP5JnBHPGVCo4J1Fj5bSvpd'
'RoIAdMJTLIpddug2mWPM/RZIVRiyjo2PbdnpjghfGvgmvVIVzsE3dqczmfOiCk7K7jqRK9fB6yRrJlsEXEQKH3YW6QgbpmhBGXEv3ZtBhmgM+E'
'm/lyHSX5uIorkFwghUHL+74lg565KQ7zCvMn9wchv3P/FqwJj5vZAToghF6XNe02GqYSDSj29nppvjMf7dYOpwmBN2ErhX3XTYmzDpwnBmBEu5'
'BmUZL8NVhftAMMsWZO/Hhg3W3ycNXKw0j08uGQtpjlr8B2eiofQWvBSaN1duV9j+i+q7DYXkgKyvyoWsJ+1OYIUIywIiJynJyRz/THCZXb0RKo'
'NOPO8H+i0xdmPY80yPKrE/t3X1SDpnxF1KNlAqAYHLOttjLDUzpm9ZTK/thzgvYp2BEpZhrJNv8ti97K4a2x4tl22uBVazzWggthz7FXTuVzKn'
'LB55aBTMoeKVlJhymTAnP843XnBVR0c9Hi42aZsTBnIEB19FV9GYzqTSFbD+S4K76V5+GqR6UlST1etf5MkoShQM/SZSJdoXCd4GEQt30sP4SR'
'6TcykkIeEtnSmAw85ADUWNgOu3i+fzAouAl11Vc3PO4X4BKpxqklGldRmApIVhxwMc9SU0UiCBx8silA5Fx6a1FivdLKdPAiMBfJfVdtis4Z7K'
'5bnnYat1bAKEhukrgi8IxU90Tpe9AtOyGydYXWSuUab0v8/+SzEO0YoRiBHFM4mCTgRO9zsc9hgQf3y+Sf4XRdfRfZiqHqcchrd+V7N3S8Z6G4'
'QR9w7ZS2kRQtSBbX+QCO+0Yb44Cy0D3cW8W5jmgiVnMFKKTu7i7dnRPbhEBtl86h2KQU9yuzDTnfQj4+x0ruI28ewI31nKQufMxUEzc7GhASqE'
'q6//SE+9FahR6sJZTmijBLbnRxtKfZw/yPztQlNKmqaHjmEbXHc3uBVJarbcSLqtssHHyQge4Hbf0IYHH8p6LNg6vgrQIL5IqTHrV4tQW1CRyG'
'hnyTAoT3kHp7xDEt5PDC3jfmnAERV0hW4shOjelO3R41+aS6xwhdn1+Ls7XKTCf2Nrct7A1F1kz3X4YLBg7XUgs29OrYpI/BSLTiT3d7in2yl9'
'YzHyUB5evkaFIIrUaa0l1Xv9L7o5UiJKD7ZzIdixFLGC+FVII8dh1VPuD6B1l6Ey2rPsKS71DM7DzYrMHP3YoaitA4ahby8I0g897ooiY13NhQ'
'o+Nuu3Ni2YvlQcUkmpHZBeqBPw2El+NVmhE36qvQ+Y1oA9z25nuklS2lEbW6QbU6wUQp+GYTtxmG7xsDXsjbuz9fz6V4gdQUEI9budETnvd4gO'
'm5ZQlP8Sn9KvUnN3eBhELi+jqthdrBnPd8LVXVUbQReU2XugghyvScLd9lDsyIo+hozK8+xVx/n3lXJoI/LgwRVKqNFKqvJBdIeQKpiNV1Jfym'
'1Y9x1GtLRMlTTcfpB4SEqs2ueB52FOq7G3tyVXQ/qwe3HYJxA/T0AtVw8VQQXiX8vMtd25hO/ansT9RDcfe6Vbgz5UCsPGxFFZBDlek4XJj+Sq'
'Rm2tRb4JP9sbAEO5eljk4Ov5vQ+sspSldkqh9OTRhbr+Q3rkrsJXnoBmfOqcFHvxN/zZLGPgiV+n8iDrE7Brvlll4/j7TtSj0e0upfdVHwwv5J'
'EGMDIHd0vhq5z9YrctBLDoQ8vkfENYH0biO+jc3fXnFCVNm3hGkyGnRg5A9aBQ7ZBFpeZkHOgw8Dyz2DjC+VAAYFn6WbGCnm+Jkn+VIOqFRHn4'
'y98e+xgpuxjFljb+IIFe55RME5xxp5dF2G/YoPK/fLuX6I5vtQlKuBeCGb+v7XA/4fvt3PXSTsV8qG8bRQaIKm1p+HlsLUjx8Suu9frmYnihHN'
'LChVFJhq67jgy8yynt2RNnUzqCemWfUJBRaNjW8SCIjaaE+7jGc4kW0lkRJMm9hPlB/eJUx6VCGH1dRQHl78biyJbQcyPN+OC6bvjjh7NqJaRh'
'H6CBjNfH4QsAujrmxrDskLZ6PDKWYqCXyai111y4OZCtbWg5hk65J95LVZ1Ohg+iBdedjWHtnjPjr5erOtHB5BXEv8cNIwJqpNPC/dnVcpjajG'
'8oFa5uDR0MKZXoLHqYmBSM/e1BeanI/vZDSyV6uUWQkyrQkxkbCM7CdH0FGQPoiPtrwbT+m4IFLR8fxnKvv1ES6mbeAXz4w5TuwP4SEqUyOOFh'
'/+oQ5UHZm9Nll3rRjU0LzYQekht5An08mGA9gduhTpP2S9DfFfPaYZPdGdSaSGYYBuSHBm+INKOewIpUtmRulncDAZrVT2Qx7Dbinhrz8ubAPs'
'b01zAbFeKm6g20oqUXxYKCF7IhKFZzT5BxfjTiS1vZDBRsrkSW2LVd1TohpowvVxGojXgxcgkiqxtL5phRLVJhkZ+p49Iw+SgjLFIjGm8aTVEL'
'ViLARWJGfT4LPva1kOeoZe/1F0S/Lww+v8dD9bvlx+VnfTkT8sPszPIHIR8rPu0QD5iY7cHIRwr9G4XfJ88Nn4+l9lW46AycLgyhH1w4Y35/q9'
'TusKIb0aZP8zolLWuuVtLc0tdCg8HoG+mFBnv7GYX7dsek+1kvcuAKN08NJxK99MZIpUL8jPL7sxM7KevTwg2A/clNpgmpWSU7+mnI/NHzqU/U'
'Qi/AUutNqin0J6wfotbGx+QuoRRI41VYsGSkdZvvKDMiRChO7d2TIBOhVJarbbaBZS7Cdq0PfqBgH42lPs4f5Is1vqfAWdCz5DyHeAiQd0ffe3'
'r+AVxbNVs33+7PyaxDwvUaJkWR8+t+dqtcfhDjCKwQGKlp8cQCtNUNSuMJylavyz1xcxVh9SBUU6IFy/FOzZYlR9ecyL12cfW0Sdx1Q6MHiLYu'
'KFOzE34e7aYI6MaQGYlbDRzXECD9clbVMHobXRnewUN6E/jofWuS4zqWf3XDhjfn2Z2gBf2dM0l9UZd6RGyasq/ZEXWrgyFE3BH+HkgCi8Vk6s'
'M1h+Ittja+PlYdaWJ9GbrNc9wrM9y3jSA/1S8ZWKyYF2C4O6Hpg6NEaTjxomWWP2HSKdJP8MiF5IpJThJ9Y/qFPvcr2mw196beKCqfe9Edk7oe'
'yhNf+7Azh1FU37l7UBIBKI/sLlBJyF0Lk5mTIMp67KjwYneiNvx3zi+6fbuo1xbP1udbuUZqXbvzpDYovYTavaEFZnK2iTUD1TGeIXpWnNmHbR'
'JBaqPfXlMoVo4sUrhYBuizHEetQt+vF/XcUI0Uc2DlXiG62gzechfv89hsGAKNW+2qT0YV5o9204T8S0qW1LlZYSpl3eNxDbQojk+GawjmUWj0'
'v3maoV78ACEq6mHmSTfGD8ecGTqm+YU5rB7pcqhfwuzLGtQqd5sa6eVIWBgALZvVQ/VS0oTDH5xxOKybmNb0mMOa86wMIHdlY2t8f/gSk3lBWx'
'/HPsVdO5Uyjj0McBk+zk1WR9esCYoIbMBRwp62NK0cVtQWSiGHD0SM2KLI/wljdOjMBQ2KYxIltUtQYbUJ9LDJuKNf6ylMgD/RnWlk/0XHqehT'
'f82nzQgrysynKpSMKvE6BWc0UXGqjiBcpbYgoBdHwdmi+m8aLQREYQkGlR1Lp4Nv5nJU/pb1W5nTSTA8f6zG3QXbP90g6Y/1k0YXAQyU2Wf6oD'
'W3vnU7uVZt2oo1oQ5WtjV3DUgeGx+dxMm1Htr8aRaXmsl7JIxSW3yCYOdaOuFU8uvW8/8yJQ2uCAsCpaUWHJuv/1OCxl5zuNbI+DDYq35VJF/2'
'H78A0hFYOW5h8oL5B0SC+V/X3/GSHebXuWh4WdaynYbrt8G4tZwVQkLFVSHrLhlEyKpXReHr2t9fAZG6tnIAVhRH4NBj4fxBvXdoaLi5/FAuh0'
'e4sTWDc1FpMWWBjoEhFjnSk2l/zZdn0tINaCSEgVdUu26GUIGFP+rr5hhcCGzYL1YBdU9r8vAAhasFnS37gx7Viu+xxLpNvVI7fKaJVR+rLxW/'
'72P0ejPoYipBp9z6A1KiuUAwmkEje2cdvH1ER0Em2L5evbEX5azWvb1lONaT/E9vt3ZwVYAUMcT5apm0egN56IC4LRAovzlSx2IH9LLoIp2Cnc'
'W5Bz0mPK5vPM7Adau0ZoHry7+EDrg48rhTJpGWJslDjx7mUy16+elnIoJiRYEuzgDLu1fWaNJ9fahKyDJoW41aYqn5GUqGy3JmeqjPVXCUfw64'
'g7NM/vXQymd3hQIpOBhFoYAajE83yE4b2drMtkNI6PHOWOHPk5vTwkVmQWlsnAiZFw5CG+S1IorKwJgSKnzLDV7vB+Y9sbGQnttm32zbOrNT81'
'WiWTDqaNGvTis4Vwp3QUJnLYQPhaNMQGFP+j1Gpsq0+4xDvNw4nviH+WmSk/TKPTm/2ZGDmu2FarY7NUW3DrPBACvqTph2EffXD92bhJ8iAFQI'
'7nCvPvD8tlQigsLr+O/tH1lzRZy6LU+6A3vbqP0rs1mEkUepccLVP92S1rtm1PVkgZbxAlbwzQAd+/MdxBd0Y8fwV8YKS/07IqmFkvVfDnCZrV'
'yj1FucAn8Qs9o07Gx/sMIgSxTOkByt6oYpHajGM+Pd8FkckDiPd70fQa5U/HlT9D+ZOE3i7VLOUMYC+xIfIt8InnAoLcCxj7j72zjn0GVx21hv'
'bh5VNhcNn54JTx7TJUzcJVSv3TaiBGXpzvMwPlDPlDc5lBqKUikjf8q9h+acgphS/NbqaUkzkwCPBP4BJvpjUxdSBFuE8VzRwDsWxGQJ1Id+u9'
'PmCRTIl6N6wY9IfsAdX0JkOyz0j48KKw2gpYQ/X5dG0tlG5sS57cpBMP1ZSniElOQbE1Mtb8e7UdU6cor35Jn8nT61RPuURWt+2i4IjneKghJd'
'mePWD/sNtGYAdSFtbEKqg1JpIEQeMgZuhCvWYiciP8UJnJR1Mb5Km0LqQPexc/ZfYJ821emScTycR/qppIuxSPN3hKOvDzitQtlzW2IYwy3ArL'
'UPf2jxXjulhomsOpm0T55c9WGw0GK4R6pz8eVT2Vsh2F3kISertEyNCwtTLsBxSJvNhthY7Ed+sHOymjiWppmS3VcYkqCchgOIbX05SBi/MLtq'
'fIZ5r+Q/vkq2Xjj1VL/CDqKbUI9+wCNc1raE408pbViDdzirY5L3BIV3+MuJmu5Hij8oZM0jhMO5MxpQyZpHCYaGm4dgjQtI3tJ1lnHpDRM0Rb'
'TDuTq23nn7bzs5UsZUMEGbZM5QoFf1PpBzxTK51y3lM7VOFCfIp43V67BaAZrZzUqArSF3pg/3E0L134aQdYPqqEjm1ApDyDTQrXLdlL8ymLDE'
'kQgkvLnVQ0OiVl/4lSVhyS8rl1irmtPx7ZcruJXbXH2skd9CtZbMRhfvskN4FlEND8guKE56I3LR3B8DOZ/y8mvrq82P1d40g7xclKQk3s6tmh'
'p75nNwj+95IGTkwGYMlBwIduzi5CZk90cuD7d0E1AzDflZ+EUAHTaNyaJeQbfV96qS6WxPkC2WqulNBZmqNIqTJmrefdcORPJco0H5tXqtwRhF'
'Fdm7i6YQ5ih4QHm55anjeUgUR64blnmrDeyli37n8W3ucDZtS2fhD0g3LBy1NUNTMf8F1xzsWsC0AywTZ1CATJKOffwMn0H1at6NCHroB60w49'
'hfNQtDpzrQ+2MU6EYokx9SQ/+36WNPQRDetLgPIOU4NYg+/liXsCbWCf+JLAeUyJWni7FtlXj/L3HP2Sxju78fk8sRQv53DO87PUQPcdxzpWt8'
'beyjzGzQKyNioj1fi0uP6uHtMsClcKLjAYZ5MyQTsnxn6C9QC0rYTWCMCGVWzzvJ4P7g2gbHPrk2AvDsupFE2mdnkTHyTjmNrn7x0qQVJOYHgF'
'CLvn9h1G92mBiwMhP3k0U4YX+gPFISSjMYN2AKezpfEnWM5gsrR6/MNM5ODf/f1QxSy/nGcc8ZyRMeW2q7h5VFodUK7ZZw2oLjrgGKuFxeaDtc'
'Q7XA23NjN50H89wKeeun9PKdtbvpjt+QQeWTRf1Rdovpp9EMOGZ94vIWfvm5EPuR0PvFu8T/GYGYpyze3f9vWc2t96wpLERYj7Cbbdmu9CMmc+'
'vI8qhA9iMVRJkUryo2U51ueSpWwSMjqzZkbOMRHMJ8aSWOCqelw1EbEWyZzZFNmIWwza4ZgPSntQ3oDAAv+4Cv93AIOAL2u0sEppFHR6BXfkPv'
'klUYIevUpfiXZmi64xME8rUzxSgG9siFgINPS73TOzCUZ8b5UTDwIWkZiemhsZoJSRcLCR4AaOzUm94KuRW/XjFPHtDmMRD6HUVufIC9/qZ5/R'
'aM7nferS2p3n5DKTAbKQLopIyZHDW8VH8iUuaVoGoEb2YE+TT/dCGd7nPQqK6hLmL//3DS2d95yCvI3j9qurcvflfQhp9XwStS3Q0fV9NSpsbk'
'Oxz/3AXNtoH3n5VsMmIp2QF75CCZAkm6KGZUavglpiDOJ/p0JJGIqghhvfW3GV7cH7FAH3sG/4xD+aXaaDIKDM66nNvr07sH8KI0q94kfkrmHt'
'ROBjwUVL8Ea7kPZ4DtQiGPXT0FgGi13ICsXTnjzD5xOBi45eOrWv5VlNaVLT+xzDPa4vjdZZA9F+hwAAAEdpIzFwgWNB0fcqQ8PoDtBRAAFUM/'
'PMG/0bY+QzYFzeCPlAbTNukmK+clndslDtWkOvFuXwaMNPWeY9/oYHuh7vIjXAjMvyckuufse3tKKiS3tHB6M+Z7Qac0Q3ZsUlE3VltiRqB3wk'
'rtrMAl8oO1CDPlj4YVx4qbmX3YeVY3Q6TuR9+zr/QjGXIuUBIEAAAAAAAAN8rUWR2znhOQyeFis6kTiSaFez5qShLbtIscI1qaIYXxPP12GaaC'
'd5tJweIAgQK1ZQYy6wSb8e0vq3gb/ms9YCwO2qbg5JWDkbjsSv5oobhy5+SkXO9aierthGJcMUh8TEekRlcCmHKRKe8uG2crGaFqXhBNNwTmeU'
'yKeh+lgth5jln1CAxKKGb3+KleFjIhpPRy+3OYzE6AkcCiaRqa3Q90jVlsDADmScwLAZon2dCu9cgw2z7+zYMf+bwrSJKzN6QY0n5yCGQJluSF'
'92qN1D+9yrhPCRnxSGEUm1Qsi2etFCawSubusyRpOvEeYoEK6Cq1eLBCI/1fKrJP5gThMotGKcTH/Gn1r5+6zaVm/wXtj+u0TzGLo+h0s8ow+C'
'RsVqYys7SQCtVJlYyWvWv/SkONj0svauEL9j9WC8JSkRcb/OyKz5H8wpTYyAxJmcfDSSGbL8rQUKy5okAYc8M++btkAG9JNdseAlESp6q6r78m'
'W8sf3Ce7SGXHaVvdT9xG/C1iuwvEhkrK4YzgrZ+eknz2I4Ys8474ywDtQAAAEZ5Wmyw6vBrb8lEVflXeILEF2yNfOn9ETwFskvVUA0t4sQ9Vy+'
'E/o9YTJ8GcvRmDG0lt804lHGMKJkV8ID/rd5OpQ73FUWqs2Za/0xmfxE1N3/Y8LTnhE4nb1pS57Oh/KWzaYfbt/DYfcSXfJQhrSYLyEOi9bLWI'
'XLQq/VI+GmzoD//pg7ksrrRaYBY+L8PT74zL5Co8XfppKgbZwmtOe8oqlIhbrCHsF6LiQ9s23iQW8bcBnkCfgqsjZx/DSlfSnpC/koXwXtUC2C'
'XGqlwdE+0Tt6hSF7CSmVDbVAyOAQijC4CgSnfkVRrmP2BrbWJBjPPwn83S+Kgk179FsOpXik8RymdylKL2iw3vM1piLNl2d+hqXOhIBlmcrO3F'
'anKvq5oIzzujwRva8gm6PbT6UgED7VCegCU0CBRaRjbAGdRYKoATwfFGLx0yg9JbMCYs3Sjk47JC1/POVCWZyOrqg7Sw8+0FsmYDWkDpepHirP'
'y31GA1xLe5Mes71lAcPkpf631yGahftWEHWI7hlWhPT54qhCMs3VhxsU3GVAN/P+tvYNc+dKoeCOPFfOt2LsXwDAkVC0PmcDrVLfnR1spvXkh7'
'ESpODXMRsLQMW56Pfo7QC7OLmSEHuoln2TtNlfbAm8Pb9DCb7W9jVkQ16rRjXHLV4KIgHdH1u/IHhnvMYa8gzmN3Eh1ZkdBreq+CrW+BoAuWDb'
'gUH6SmSLSaB8hsnQ/JqMZKvPkM08oHsPhWLrUMQ/7grUuXw15weSpwHIE6YEE6mBGCD/Z5SIJ76uiE3vlPFIczMQ4JD+zLHQtc8cm2Jfey0NGA'
'8NrCS4KuOJnjRBOT2vk8lOZ6QOedc+xNVLXbygOU/0R6uyCTnYIkmww21hauE5SlxVheZkToHLPnAvP7Hzg5RlZXu5+7LrdXapnILxvB6W5w5y'
'Oj4fGnGdzzZmh/jx54oUGgm+vCMi4k9H0ZGDrGVaUcqJXjuyhNrZg7RPEfvYJfR5jbdLnuNaR3/Mq4sKG7MoR4XzKYPjmlK1QNPhPbNfJQpW6x'
'IwyEk8W8s30zqivifVAQ4cF0hF33bzG81irlbCSX2U3vt40aZuY+F+YVfopwg6HykWYvDofZAxE7c0pGl1isN3fEdcSd8lDYxeJNrUvOuf5Tt4'
'cWGkTGrAPtuCzUw94/rX4zkkpYqdDp04OWqJXPidWqSs28NEvvOqNNpqI1Rn6Lrit33lhlLx6rvoMoUeu7k9v4Cbh/kbDxSJUjIojdjk9Uaa8h'
'Q4CD5LcudtFFuuXglY+9HjEXYd5xkwULyybNBo3NT3rWy0hGJ/y5iNEhOfFlmpWXh7CjPlbIL445tjFZIfZQjST0s+F4jzhOoaY2N4v4u9VWtY'
'p7VhIT09zxA4MThS49/h76ij+cAtkygJP+y629HuKP0LNZ6MawzVkvL6gDMOZywqLrGCC3+dGdf2sBcm9x6vVQVTPsfhW/WNWaml42a8Ug+eNI'
'qIYOLI/mGJ7FEJjtChjXWh9KHgehxwhYoPDHB9JkrRMHUPz8CbATawENXuGKORGk5YHW0vpg2jxww+m2Fz5n+frvkzaTMxCDxUodFE/G1x2Bnl'
'926N3wm1Jtfp/++Ds4+WLvG+EjN/MXjotuWuyAV6sfbs6TDpuTOUUTEfKT+Su8WKd6CHs3RuXFtkGtIBf73uYe2Is6FW561B/2oemSrnratVDb'
'B27XWPRMMizuALd4frxiLrcdzmFmSiMG/6pKajsCclnWMnQKD5j3qvog7ApuLh0ls4fmxQBrBdQi45RjrtQysF0U+irI7RdH7fpri5PwNb4RhF'
'EaO5uuIqe+fX9B7elubBpS6GFo3KPs9FFnxLTtkea7E8tMRl/JbCbm5qqDnNQ2t0K0GFtmQsssojpPSas9a7JBigaIlI7MWMevWHTYRC9X+SyS'
'bx24kpc8q/4o4RWBLjt/395X2ecdg8/14LU9V5vrm4K7QcVW+fcndYt8VwSWASsaLFkcPcwmwr0AO6d0SpVD+YmBOYHLrL97OLOCK7xoG4Fj+Z'
'xu+TeEClsy4mL/oWG+6YoJzxSM7XqZgmdO38ZaFxWxD63tpY5DnptjiO6tVGIJPKiqbhc2NxtVidOd63ghneMTcVS6mt8t3ZiE9Gip7t0zBRIU'
'v/zXxSYOLh5UXO/NjzH8zNAVJj26XxM//iHLuuEQSbmgTwpleIr6WHz4LQ9t5PN/QnCYOLul25j/A3Z0Xo5yFaRwVvhNm5Z+XLaS4W8lGwBqwA'
'ofgA7YaJfQm2bswSezubjNJ1p3fd1+5ehahikutfAZBtIL6YZ6sIVS21Sk9HqpVSrUeIWcZuCiUHF1dubl0DL+f7d6XBellc074BljXqqsKWwE'
'W8lznfnrGJ60hdOJb1/KW4BmMNyCerkhkZsC20/DpzRBk6yCgxhYfOn9/Yj+Lgt5CLpdxUzp6kqzlbHolkyuLWG/7JT+ozlBo2xKXaAuD3+Qta'
'MpwXI6O5d2Ax8F4iCufXzlpf+1W28Y8pAHz2h71EA6hdyTBP4GciA02d4e6yWrbQPpOykNcbUEfFRaIwXgOQYrT5Nxa5m8iMlYx0nSP0ahn8Aw'
'8v+G2l/Yu+WATuxWnN368ExjJIOJdH0tJcMo9/qgVt87geBgBOFsf0AmjNlvQwlM4LxkQJ1sfXp54guN+SJ9gX27cCrNHtpFV0B0La0nuuAx9p'
'wfhn70pIGBJfIAfq4IpaayRr2uoK3Lz+2vn1O0GvF+obdDY5CjEObc5ujEiKBduwiio5AV27yMXzQay4eD68PmNHQm2uZIoSZXc2OXHEb5nFqq'
'xSr/UCSzc/i2a9g2W14nUJ9D7iLqEWZzilt2Sq4BK9H7BSzRziyLKPOqWn9VHlu3ZoEMPtVeBnOcVha/bUu/yDEurkSD4njPlUssB+D5+ay3fz'
'z1vL8LmesPOA4Pygtkm38IxgrTlVr0yW/jqGK3UXFeOdER8gnmt2EXXuVKbuO/FcTLNekEmZsjJ0H8KHBSAwaoZLaZCjO+V88Wr42Ai6DF2T/G'
'8MegHuM/72OU7ok0BuoFMlYc1ICNTqJBqN6w8UxMd3HRAbDPNB0225bhodTKM6mvldOIqruQWH40+IE/joNdKvpMUpgG0U5r/uy1JGZBEJdIMV'
'XoSQYWgq/1B/ZX6Yfw28wAHe6ujFgdIP1xPCnItyWydskK0Hw/tdixNdhg+veW75DK6mKJofRqkOuNHBJ0o+x69VFraPLP0CZ1VkhBrvb50+pN'
'/YBH1tXoUUuSOb6F3Mo/GFTrxNqhgjMabB0cUvvVQlSanAWcWUxqk3zpwJr3jXRRTK8qvPS6GBntaurq6uq943jOAALPUxbmxGYyaNgGtA9ZjV'
'imFvlpCJwW1yBYfDOfUY2P0uvsim9Emy9YDP5KOAH5xx7o3kTq3BKeBnSkCOggJHTNyts604fTjpvWcnRFm5+FuOuI1J+WGy5ec/oIJyrvaQhN'
'06jd/xXV3Y38Btk33LXb7Gsln/nVivSY1stPKeKePE3NG46hwN9dT+YXaHM8uBhBJV8hrNhQpEf0kZWiGqgCP0Gk5tTQJ0twHGiBOKxdRpom+K'
'EydxNPqFoddvfq+NXrI0HTcgKN24DpZS2O1nu6m0WfEWE3g/jG1T1UOCRkprf/003i0zwDa5dr6LVcgDEHcD56v6is320lNGuV8Rl3ZuMIsaYi'
'ZTtYAAHbgswH1pQkjAXJF0lR6WcUGae+C1fKkV7gwd96FmGwrf6y8EbumtI4YzG5ZcDBqfJ8uPFpgN+o/3UY4jh52HDQz7boXNU+4ArSi0RkWR'
'uA/lwN6wmaMDP209uCTfozrJ3Dg0X9807uHN+W9k8s5hQTet9a1aq5SThnvx63byVC9LmrX41GIkWNR8ugcxbbzVY9TKfNWZ2m3aTDGh+ZFfao'
'Qt9lD7ENei6MQSvZKA8vEU++mkSpAk6wV4A3/UH+zo6FQAAAAFEekIiREsc74hHnPvIUGPrh1WrvY2bnX06pGeTVu3nAPeu3s7Q6vrzHg5qFTz'
'J7jP7brmgUq5cQpKXHrs7G4iPklB9gWOR+xQ1qwHZiDrXyenEghZEGPFf3oWwVup4zd+SOluGxQCoQgv/bf9XSlkfn1Lnq38E4EZQugmP1m+hJ'
'2+RbX94kpWAyAv8yNj+zZE809Fj38WPcVfTdrMJek2lRveaM90ixMi7CPLBVj3bCKTDz7/UVdt9JqNjqBllxubdMxREGIXlZI3nbtuhUbHb01F'
'FqCvnYxJhkcbZ7x2B76ybbTrW4iiupRjeqlBTvFbEMt15esbE0v29Rk37Z3myuvFIXQ9eOHs1lFEMEBGM8saQVPPdkJX6jQ/a53myxqzn047kN'
'utwARQYQs1ymgAHz/oGfvrryJ9hybx2I8G3VF4SENmJU26UYCz72Wd3HPRiYngysRs5cjP4qSMJohUwaiEO8duUJzBG4o0HU4uRyI9/HLMwYa3'
'EZgFHBeC0CjC7kDzIipb0zCP0pyWT5MXImdcBgckx0spbmHCD4UNoN+4LSPvisD2IAW2H+YQCJTXgIrwWfleXdPGtbcQ/Epm2a/SjNtmSIEp6h'
'EsO9k/oHxRRACjksZVQRKbRfW2n61IYJzCAEUF9jlL1tgAerVOjyKIFlrcmpTEZrIOIoG7ma3ywIk3QAAAAWT2wsm/nP2qNhUbuRDRtrxTXDVc'
'RHm3D5I+Kx+EACvXwpBgsmZJYDpdRB1baqvWVPDZKiqYZTAByzXwj/ItYBtYn3azowvS/zbYkvq85nADKYs937I4IuM5U7OFsCehRt+S+LNQb/'
'rg4MFEmPafqOykX0pCEXxvtomTrSqwlRgndfGlP1JOzZu18APjlr4M+0ltC+22kpSJ6mnwJy3jzIWDwYpn12A3RGcFbUottjZIKh9xuD71aSgR'
'83/ubwwMRurVYLWPGiTEASRUZdwbN4w9qh56oQ770UtKo5qHebDusBCThxixRLK+pbyFgT3fO8u/91DCKt2ThKRgzm3F99c+lbiWkbzwR/qNH1'
'7j2iiw+rBlgzRRP3LmQbINz1YdCo8kkr0UzJ2f431XrrkPAw1h349D92VeY4/NHDU9s7pp4Y/raRvFbasScOLAAAAAAW+0XXXVIP8Q5znaE/gz'
'7z/CH8Lf8bw0s8edIoLw4TaWgfFFQnVfdW7IYIQrFYAptL1c1nsAP4sbLdA5in7AoHt0gENIQYgu+GDiILfLdlt8Ak9US7aivmyZ5J3PBqMI9c'
'mydYXjgCHvNsfddhdLQR27dVqIA8jdLRII4jur4xDDkrG/2iUvwAAAAAAAAAAAAUFLeehyTi7kJFIq//7X9BhpZ5Zq1V46/hDP82E3kzRhGWzL'
'A5pi3mmlkhdoZal48n4pHjuAmurL8xF8WvS2N7khwi55QZwLYBiTvqLqU1fs8objuYFMtG3W5b3aflrP+g5/wMx2y+j0mS2tzXx0D5paYuiJYS'
'uFRV6Zn2YV8DOQVqZuQuywGAtui2NwpTEUrD3f2bDeH8kJ7LU5JC3V0DEOHMTbFPzO446+RDMahaOxDXQ8hwQJLCVqSeAK7m8rbDGNRPOJ86tl'
'elNoEWOYzwjeORA/lMRCQ/K9pScJPRD1TrZXuVIQIFtkgZUwcG+kYMqPWBcBpihG1yJfC+VR/x0pnJUPBNJIHNWmjV36Ecpf4+Qs8fdMlgeHSd'
'3qePzTwS/GLFKQQunDyg7vOpY8QINVJXsELrHvXMvksA6xP99l23pVpHQ7tz4UfyTmwHL/dmqN/J3J9K4kBc9oC9bQKyUO9uznXq1LugZN7ien'
'F5EGoO9RhMq9dOl8Cdfm89H5NVZtdzPtRZev3pJ/KGF2BvwGLyLWLzwhDgVtl4DtjMs0FHa3F1375eCD8Ir6Ck9ptoFnqDQYOhaU5SgXUapskp'
'LLXLRV1dYfTCG218ngivuwtr+l3/z15pVkuzEO+0KCmPIsjyM9EPnJYIJmTvj12/4Z9SMfmhW/31CYtpMHmAwp5dQmgSUJBIWvnOY7K2v91+Ms'
'D+CBJRp3v+RPaEWq3krDgwX2lbvD45fxAiaQBl86ZMha+TX8VTtSlNbaQ7B7Nt8/TEm2n1+YMuPMt/kHvzz4crpGsaXAAAAAMtxoZ+0/c+xV07'
'lcyvPFmeFhmqiTjCUaRDnCfdOhT9Jg38Ur1n6tJ7j7DdsShsdqghpHGXBmsGawMdJEySNiq5+vq8i4AwbRo59UrHl4KKzWECUd5bv/rHmca0qU'
'gEBNowXiqXzD3rPSsac+Jz6Ksb3spxdBvz6LsuxP0KePbOg7m9uiM1g6JzT5Y6+wbUCCeF64cP9IhcP+KtqePMM0TbHf7/ZXHfSrb7YapTEthQ'
'5EQe1H9n1zDZam7s/gSrZpNfMdy6eNCRpXQS184fynv6eq/rtwn9OfwAR6DRc6PW1S03x/RNfwblhUKPrP9dXRkteqXYOl7nNp2sdFHced7Pv7'
'/tbgSx33GCw3WuW+PSAeqwMz5cL9YQrBinSYQbowbVZq0dRik7DJxJBRRADII6JL/cVkp1aoK7Z3XdR90JU6lF3XgT5/PargI0zq6R8Difa4/k'
'xCxL7s5hq28pGckUi+kACxtXnwF3gRaXWEcQyL4872BA7mCVQ8/v74uPNZ/X1nqvJXCupdxNrmVggvjIF9zUL73FXvfpTE6l8/iGu+PlvzvN/4'
'RnKguRlyG8bizYh6e79phqRO7WLi/RFjeSc30PLWFtHTo6OUr/pyUSv/ohb4Vtt+lBqiXqDTJ7GaTwCAqzmtkuDXma/mZNkemL1VFJkk3lUJy8'
'AkFRW7aWF1xssN4B3Hia9rpdA6vO+XwshlWmHIf0gyqy9Qveqp/aAhMwkLnAHbkvb6Hw6ktUOfZHVJBmUVa/YxpmxYW49w4n0QYWvBJLPz7Fzh'
'v8P6GZdBYv+1WlKoBkwYV6+YC5vPwU9QH8HjuwR1Fb8QnjaVLHWASZkj06hxKqySuypoG/a/M71pfFnSButHfM6HLWtFryPJf0aVKMCX5ZbU/d'
'LNTC69Dow3SEgpBLzx8MkPptuFRjPiNO6DuayeQsnGa9r2zGd0Xydu4y1fAb4cJdGv0sKKU7tapNpXvclrnZckkNw1KmN8MqGXi0zhpVkBfW7l'
'at4LFMIN8QnekXTrKJlCIOFu8kkMLRS/AKCUzfqZS04ERwXXUR8l5u3JtrXRD6K3vAFJc1HZDWeOTJXXkw56txW9oMbvP07fWU79OxygXUiaTV'
'D50DJIoPIoA211rtgpjhQxlwus86T8z2wVr0mA9qfZybR2gs4SuxDP+KrAkFZnReCBxmfV+EH7AmPdSzp4nRc9jBRICK7jkhix7bAlKuO7S1Js'
'+CatB8wtz802yEQemDeuX2uWkeCbf22ewUPeUCxkeuIWalHU4T4GYqsHU7xriyOS9lQ2CEpnOvyWO/w8O7/+ftLu4LPoltIaYHLCKk88F4UbIH'
'+kvhJZNQvRmQu3ZGQ67zJMvay0LHv7Y6K5LzwYGRCDtc1u70U1tLPrabGcFPvE+x7nmnZLREhF+Js/Mf9AhDXvy/a8sXKm1Zx6UfOQag4AAAAA'
'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFm3hLWur5qOvebgAAAAG7Oj2Y/ekBQ1TMAAAAAAAJaUq6uZpTzuRf'
'zS/c/cT58Sc7wjvNg7mzq3CQxm5jx5ciY35MrYxPEFm/wBlN9THrtD97OT6BYfYCiT7N+ywMJO99qWLmHJbYpS77tDNT0yBAZFhD/aMRicvg2m'
'nNjoiFWoc7XjxwTF//+C84fBLGwLX7D1H2sNx/YbPmIkCduygVGsSAWXvruY+BVDVqdA9O9QAsSpi6uHrLGy4FycV997smdeXCTgPKHaDrlFua'
'U+GvLLlK2Z+LNph3pLTAq07F+LbBz/if6VRr9N/lcuiFylQY6Snm/hRdsoI6u8HFoPCKSCAmvjZk/cTVqwVZz7Ze4qzqVG9qfTXFZDnschBRkm'
'rn0CMgnnxG4C/r6fQ9oPHOcRKEI2+5BMMvKbCL/Xobke9ymDfOnU9WAgjEmDqW2avcDDaBMJ/q9ZoJYliWn2bEO9TvzfKPA4pNyvSO6NVylulv'
'HnDaTZWi7qqtkXbil3U+eRG5n1G90qTj0fVBsXTqcCvXqAfI2u3wxHjdKaCey+RUbMie/C1Fi72EFXmeR0q6M8l5drbqaN7hw9EdiSzchYDNPg'
'cqR8RErPXHv6zZQq75U/XhURRPpWkuxrEh1Qx3sX3CmitqUEOotMBuh48W99RDKMmFi6qYAC04BQsabRMuLw4xGVjsfP87zhJO1PDQf/BUsAyh'
'DU3HSfPooGs/ud7SaKBpZpH8FzQ1fnePliiKAJKe1XZQ/kIHyu9rBTsS/5GSatEbq3TCL9uJnufjhhnfvaOYuw5a6tKS775Avy+jV3YIQcFPJz'
'Q2IOYf+w1Jk0byyxbnU0ctNsU3TzNrjYUdQomt9goDMdjiyFn0MqOIxH8nUgPi7wxn6OPeSMTklIIB7VUIp17o7UAghMgrplt2q4Qfd7UeHhgd'
'je9GZTc+MjTdgum+4BCKL5wFqGy9HE3X10aHqeTLXU/Y3Fy48diM41M5fokrNeEB1KY/oPDpXMpC10vS7Pb5R4727E7YqVZIMngjXOMeKI+tSz'
'C9OWnjpHk/LsG5We8iLLvrex5zj5+lakVBqtStGPExT3nXlTAEAKPB4/r7gFUD+svhe/H3Mfa4C8obLM+pt9NRaE7lzkF2x/fcNp6Q+dDaMjZN'
'oM/wzHMBxtDTi6AnDlKs73P/wDfERotz6UAlvrk2l1NwX60imh1jbdkutvJeuc9OaEz77nNfVIHE1Gz46JF+6FHngjPb5HGsSVnNR2+UJEq8Eg'
'OPgk0ANJ2n2ytTOnFvmY33gfFaCUMhx5hVVNSbBjT7FEsWontgfRn1xHib4kdB/5hRafUWxdngAP1T5Z5CA4nKBvlUGWnNFV9b1adU5VDVRvBz'
'5Xoigcw9t7nvW3AA6dvtZDhppnccHRGBp39M6XyF1CALSCmDY7/cVYQ5nbvuvJf6xkjjcH1dDhqbG7uw2RUS3udZgCBMd4tND3O6fhiX/k/PXn'
'7C3/5MBpqttzDG0qVDNU1TJ/QtFwUhDmvCsB1XWICOtl3vUDq6TFW5nJpM04fyVgtVZTRV2sAh/0jBltM6C9TuyU3N5FKwodUZXmEsXMAK+m3S'
'nDaX62R+tPhQPUCd7tuaf7Lqr9+X3R9QQFox5bb1VmV7bTYnMn4f9zhL8keQJjuW3zZnSKNvDN2rbRkcYeJIL5LbUodIQHZsOnLQO/BqKGCYEr'
'y2QsWUprCkKcwSgiUZTOt2RezEyGL0sk+rYwFHictiC6Q/zDr+Fh4UyGNr0OeQ+SRDfzRPeiQhcuP9fx/Lxxt+F8AJxfgTIpt88azy8qOsl0uH'
'mTpVDbHzsyVPUoVXZ8IhzBAIHjTyu8a+C6oAAAXr+Q/AZywLySGAxB1wHFyNh7RHDCn6xoXiy+amDNtotuIKMOMK/kbS8UEp+OaORzRYRIZVVf'
'IxPz+llD8U2VjhT0FLBCzaVjG8OBU4WlipW51LYeO6t2HSI6RjF0RRHX86PR249Zt9Iibxgt2LM9vWJqOOiIcKeWpL2Osna8QESuZS32bSXV/e'
'sMetP5sy3fUs+uJZdyUjedji/bYupLg4O/uFGGbkLJnQnQo+rGXPM9D3DohSK/tkYm+T43edpH4Vh7eLA0q5MUmX10mLSkFEEGJLDpnoUFDdJw'
'YQBbvF9mnD3tk4eHye/B4QQ+zzLV0X109pm3xfPK1cqoArwnM9pywzAxFHUIcjBgAK53mdiXPDt5skdp7hbAYAW37XH6wc2X/40wUCly0PYOmJ'
'elYd6Ba5sXTARFChmUlHLYps3dRp9wPQeTg3IaIFODvhqg4s+EzL3Zi7q8XyG2HG9jmiuv4OhbM7jEL3il6CTH623HrCGXzWEufA79l4ioL9m1'
'AckG6mzGQ1o55dQJUYtTNeA7V5T3tnBKrIkRPj+pmbQcHSEDcJKHZ1JogfNl+yhcdYe7j+cGjYAAAAAAAAAAAAAAAAAAAAAAA"
  }
]'::jsonb,
  reference_files = '[
  {
    "name": "kartaProduktu.html",
    "content": "<!DOCTYPE html>\n<html lang=\"pl\">\n<head>\n  <meta charset=\"UTF-8\">\n  <title>Telefon</tit'
'le>\n  <link rel=\"stylesheet\" href=\"styl.css\">\n</head>\n<body>\n  <header>\n    <h1>Sklep z telefonami</h'
'1>\n    <hr>\n  </header>\n  <main>\n    <section>\n      <img src=\"telefon1.webp\" alt=\"telefon\" class=\"o'
'braz\" onclick=\"otworzOkno()\">\n      <div>\n        <img src=\"telefon1.webp\" alt=\"miniatura\" class=\"mi'
'niatury\" onclick=\"podmienObraz(this)\">\n        <img src=\"telefon2.webp\" alt=\"miniatura\" class=\"miniat'
'ury\" onclick=\"podmienObraz(this)\">\n        <img src=\"telefon3.webp\" alt=\"miniatura\" class=\"miniatury\'
'" onclick=\"podmienObraz(this)\">\n      </div>\n      <div class=\"okno\">\n        <span class=\"zamknij\" o'
'nclick=\"zamknijOkno()\">&times;</span>\n        <img class=\"obrazOkno\" alt=\"powiększony telefon\">\n      '
'</div>\n    </section>\n    <article>\n      <h2>Czarny Telefon</h2>\n      <p>Nasz czarny telefon może być pr'
'zygotowany w trzech wariantach, które można obejrzeć na zdjęciach. Kliknij miniaturę, aby zobaczyć wybrany war'
'iant w większym rozmiarze.</p>\n      <p>Zorganizujemy dla Ciebie bezpłatną dostawę oraz pomożemy uruchomić te'
'lefon.</p>\n      <strong>Wybierz wariant telefonu</strong>\n      <select>\n        <option>wariant 1</option'
'>\n        <option>wariant 2</option>\n        <option>wariant 3</option>\n      </select>\n      <p><button>K'
'UP TERAZ</button></p>\n      <p><a href=\"sklep.html\">Do strony głównej</a></p>\n    </article>\n  </main>\n '
' <footer>\n    <hr>\n    <p>Autor strony: <em>00000000000</em></p>\n  </footer>\n  <script src=\"skrypt.js\"><'
'/script>\n</body>\n</html>\n"
  },
  {
    "name": "sklep.html",
    "content": "<!DOCTYPE html>\n<html lang=\"pl\">\n<head>\n  <meta charset=\"UTF-8\">\n  <title>Sklep z tele'
'fonami</title>\n</head>\n<body>\n  strona w trakcie budowy\n</body>\n</html>\n"
  },
  {
    "name": "styl.css",
    "content": "* {\n  font-family: \"Century Gothic\", sans-serif;\n}\n\nbody {\n  background-color: Beige;\n'
'  font-size: 140%;\n}\n\nheader, footer {\n  text-align: center;\n  padding: 20px;\n}\n\nmain {\n  display: fl'
'ex;\n}\n\nsection, article {\n  width: 50%;\n  height: 600px;\n}\n\nbutton {\n  background-color: Tan;\n  bord'
'er-radius: 20px;\n  padding: 10px;\n  font-size: 150%;\n}\n\n.obraz {\n  width: 40%;\n  padding: 20px;\n  bord'
'er: 1px solid Tan;\n}\n\n.miniatury {\n  width: 15%;\n}\n\n.okno {\n  background-color: rgba(0, 0, 0, 0.7);\n '
' width: 80%;\n  position: fixed;\n  left: 0;\n  top: 0;\n  z-index: 1;\n  display: none;\n}\n\n.obrazOkno {\n '
' margin: auto;\n  display: block;\n}\n\n.zamknij {\n  position: absolute;\n  top: 15px;\n  right: 35px;\n  col'
'or: Beige;\n  font-weight: bold;\n  font-size: 40px;\n}\n\n.zamknij:hover {\n  cursor: pointer;\n}\n"
  },
  {
    "name": "skrypt.js",
    "content": "const obrazGlowny = document.querySelector(\".obraz\");\nconst okno = document.querySelector(\'
'".okno\");\nconst obrazOkna = document.querySelector(\".obrazOkno\");\n\n// obraz główny przejmuje źródło klik'
'niętej miniatury\nfunction podmienObraz(miniatura) {\n  obrazGlowny.src = miniatura.src;\n}\n\nfunction otworz'
'Okno() {\n  okno.style.display = \"block\";\n  obrazOkna.src = obrazGlowny.src;\n}\n\nfunction zamknijOkno() {'
'\n  okno.style.display = \"none\";\n}\n"
  },
  {
    "name": "opisTelefon.txt",
    "content": "Nasz czarny telefon może być przygotowany w trzech wariantach, które można obejrzeć na zdjęcia'
'ch. Kliknij miniaturę, aby zobaczyć wybrany wariant w większym rozmiarze.\n\nZorganizujemy dla Ciebie bezpłatn'
'ą dostawę oraz pomożemy uruchomić telefon.\n"
  }
]'::jsonb,
  auto_tests = '[
  {
    "id": "w1",
    "name": "W1. Deklaracja HTML5 <!DOCTYPE html>",
    "points": 1,
    "type": "file_content",
    "file": "kartaProduktu.html",
    "mode": "regex",
    "value": "^\\s*(<!--[\\s\\S]*?-->\\s*)*<!DOCTYPE\\s+html\\s*>",
    "ignoreCase": true
  },
  {
    "id": "w2",
    "name": "W2. Polski język witryny (lang=\"pl\")",
    "points": 1,
    "type": "selector_attribute",
    "page": "kartaProduktu.html",
    "selector": "html",
    "attribute": "lang",
    "mode": "regex",
    "value": "^pl(-PL)?$",
    "ignoreCase": true
  },
  {
    "id": "w3",
    "name": "W3. Kodowanie UTF-8 (meta charset)",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": "meta[charset=\"utf-8\" i], meta[http-equiv=\"content-type\" i][content*=\"utf-8\" i]",
    "min": 1,
    "max": 1
  },
  {
    "id": "w4",
    "name": "W4. Tytuł strony: Telefon",
    "points": 1,
    "type": "selector_text",
    "page": "kartaProduktu.html",
    "selector": "title",
    "mode": "equals",
    "value": "Telefon"
  },
  {
    "id": "w5",
    "name": "W5. Arkusz styl.css połączony ze stroną",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": "style[data-inf03-file=\"styl.css\"]",
    "min": 1,
    "max": 1
  },
  {
    "id": "w6",
    "name": "W6. Bloki semantyczne: header, main, footer",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": "body > header ~ main ~ footer",
    "min": 1,
    "max": 1
  },
  {
    "id": "w7",
    "name": "W7. Blok główny zawiera sekcję i artykuł",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": "main > section ~ article",
    "min": 1,
    "max": 1
  },
  {
    "id": "w8",
    "name": "W8. Sekcja i artykuł obok siebie (flex, grid, float lub inline-block)",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "float\\s*:\\s*(left|right)|display\\s*:\\s*(inline-)?(flex|grid)|display\\s*:\\s*inline-block",
    "ignoreCase": true
  },
  {
    "id": "w9",
    "name": "W9. Nagłówek h1: Sklep z telefonami",
    "points": 1,
    "type": "selector_text",
    "page": "kartaProduktu.html",
    "selector": "h1",
    "mode": "equals",
    "value": "Sklep z telefonami"
  },
  {
    "id": "w10",
    "name": "W10. Linia pozioma w bloku nagłówkowym",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": "h1 ~ hr",
    "min": 1,
    "max": 1
  },
  {
    "id": "w11",
    "name": "W11. Obraz główny telefon1.webp z alt „telefon”",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": "img[src*=\"name=telefon1.webp\"][alt=\"telefon\"]",
    "min": 1,
    "max": 1
  },
  {
    "id": "w12",
    "name": "W12. Obraz główny ma klasę obraz",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": "img.obraz",
    "min": 1,
    "max": 1
  },
  {
    "id": "w13",
    "name": "W13. Trzy miniatury w kolejności: telefon1, telefon2, telefon3",
    "points": 1,
    "type": "file_content",
    "file": "kartaProduktu.html",
    "mode": "regex",
    "value": "<img[^>]*src\\s*=\\s*[\"'']?(\\./)?telefon1\\.webp[\\s\\S]*<img[^>]*src\\s*=\\s*[\"'']?(\\./)?tele'
'fon1\\.webp[\\s\\S]*<img[^>]*src\\s*=\\s*[\"'']?(\\./)?telefon2\\.webp[\\s\\S]*<img[^>]*src\\s*=\\s*[\"'']?(\\./'
')?telefon3\\.webp",
    "ignoreCase": true
  },
  {
    "id": "w14",
    "name": "W14. Każda miniatura ma alt „miniatura”",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": "img[alt=\"miniatura\"]",
    "min": 3,
    "max": 3
  },
  {
    "id": "w15",
    "name": "W15. Każda miniatura ma klasę miniatury",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": "img.miniatury",
    "min": 3,
    "max": 3
  },
  {
    "id": "w16",
    "name": "W16. Blok okna z klasą okno",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": ".okno",
    "min": 1,
    "max": 1
  },
  {
    "id": "w17",
    "name": "W17. W oknie span z klasą zamknij i znakiem ×",
    "points": 1,
    "type": "selector_text",
    "page": "kartaProduktu.html",
    "selector": ".okno span.zamknij",
    "mode": "equals",
    "value": "×"
  },
  {
    "id": "w18",
    "name": "W18. W oknie obraz bez źródła z klasą obrazOkno",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": ".okno img.obrazOkno:not([src]), .okno img.obrazOkno[src=\"\"]",
    "min": 1,
    "max": 1
  },
  {
    "id": "w19",
    "name": "W19. Nagłówek h2: Czarny Telefon",
    "points": 1,
    "type": "selector_text",
    "page": "kartaProduktu.html",
    "selector": "h2",
    "mode": "equals",
    "value": "Czarny Telefon"
  },
  {
    "id": "w20",
    "name": "W20. Paragraf z pierwszym tekstem z opisTelefon.txt",
    "points": 1,
    "type": "file_content",
    "file": "kartaProduktu.html",
    "mode": "regex",
    "value": "<p[^>]*>\\s*Nasz\\s+czarny\\s+telefon\\s+może\\s+być\\s+przygotowany\\s+w\\s+trzech\\s+wariantac'
'h,\\s+które\\s+można\\s+obejrzeć\\s+na\\s+zdjęciach\\.\\s+Kliknij\\s+miniaturę,\\s+aby\\s+zobaczyć\\s+wybrany\'
'\s+wariant\\s+w\\s+większym\\s+rozmiarze\\.\\s*</p>",
    "ignoreCase": true
  },
  {
    "id": "w21",
    "name": "W21. Paragraf z drugim tekstem z opisTelefon.txt",
    "points": 1,
    "type": "file_content",
    "file": "kartaProduktu.html",
    "mode": "regex",
    "value": "<p[^>]*>\\s*Zorganizujemy\\s+dla\\s+Ciebie\\s+bezpłatną\\s+dostawę\\s+oraz\\s+pomożemy\\s+urucho'
'mić\\s+telefon\\.\\s*</p>",
    "ignoreCase": true
  },
  {
    "id": "w22",
    "name": "W22. Tekst ważny (strong): Wybierz wariant telefonu",
    "points": 1,
    "type": "selector_text",
    "page": "kartaProduktu.html",
    "selector": "strong",
    "mode": "regex",
    "value": "^Wybierz wariant telefonu:?$"
  },
  {
    "id": "w23",
    "name": "W23. Lista rozwijana: wariant 1, wariant 2, wariant 3",
    "points": 1,
    "type": "selector_text",
    "page": "kartaProduktu.html",
    "selector": "select",
    "mode": "regex",
    "value": "^wariant 1\\s*wariant 2\\s*wariant 3$"
  },
  {
    "id": "w24",
    "name": "W24. Paragraf z przyciskiem KUP TERAZ",
    "points": 1,
    "type": "selector_text",
    "page": "kartaProduktu.html",
    "selector": "p button",
    "mode": "equals",
    "value": "KUP TERAZ"
  },
  {
    "id": "w25",
    "name": "W25. Paragraf z odnośnikiem do sklep.html: Do strony głównej",
    "points": 1,
    "type": "selector_text",
    "page": "kartaProduktu.html",
    "selector": "p a[data-inf03-page=\"sklep.html\"]",
    "mode": "equals",
    "value": "Do strony głównej"
  },
  {
    "id": "w26",
    "name": "W26. Linia pozioma w stopce",
    "points": 1,
    "type": "selector_count",
    "page": "kartaProduktu.html",
    "selector": "footer hr, main ~ div hr",
    "min": 1,
    "max": 1
  },
  {
    "id": "w27",
    "name": "W27. Paragraf „Autor strony: ” z numerem zdającego",
    "points": 1,
    "type": "selector_text",
    "page": "kartaProduktu.html",
    "selector": "footer p, main ~ div p",
    "mode": "regex",
    "value": "^Autor strony: ?\\S+"
  },
  {
    "id": "w28",
    "name": "W28. Numer zdającego w znaczniku em",
    "points": 1,
    "type": "selector_text",
    "page": "kartaProduktu.html",
    "selector": "footer em, main ~ div em",
    "mode": "regex",
    "value": "^\\d+$"
  },
  {
    "id": "w29",
    "name": "W29. Strona sklep.html: strona w trakcie budowy",
    "points": 1,
    "type": "selector_text",
    "page": "sklep.html",
    "selector": "body",
    "mode": "regex",
    "value": "^strona w trakcie budowy\\.?$"
  },
  {
    "id": "c1",
    "name": "C1. Wszystkie selektory: Century Gothic, sans-serif",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "(^|[^/*])\\*(?=\\s*[,{])[^{}]*\\{([^}]*[;\\s])?font-family\\s*:\\s*[\"'']?Century Gothic[\"'']?\\s'
'*,\\s*sans-serif",
    "ignoreCase": true
  },
  {
    "id": "c2",
    "name": "C2. Ciało strony: tło Beige",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "body",
    "property": "background-color",
    "expected": "Beige"
  },
  {
    "id": "c3",
    "name": "C3. Ciało strony: rozmiar czcionki 140%",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "body",
    "property": "font-size",
    "expected": "140%"
  },
  {
    "id": "c4",
    "name": "C4. Blok nagłówkowy: tekst do środka",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "header",
    "property": "text-align",
    "expected": "center"
  },
  {
    "id": "c5",
    "name": "C5. Blok nagłówkowy: marginesy wewnętrzne 20 px",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "header",
    "property": "padding-left",
    "expected": "20px"
  },
  {
    "id": "c6",
    "name": "C6. Stopka: tekst do środka",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "footer",
    "property": "text-align",
    "expected": "center"
  },
  {
    "id": "c7",
    "name": "C7. Stopka: marginesy wewnętrzne 20 px",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "footer",
    "property": "padding-left",
    "expected": "20px"
  },
  {
    "id": "c8",
    "name": "C8. Blok sekcji: szerokość 50%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "section[^{}]*\\{([^}]*[;\\s])?width\\s*:\\s*50%",
    "ignoreCase": true
  },
  {
    "id": "c9",
    "name": "C9. Blok sekcji: wysokość 600 px",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "section",
    "property": "height",
    "expected": "600px"
  },
  {
    "id": "c10",
    "name": "C10. Blok artykułu: szerokość 50%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "article[^{}]*\\{([^}]*[;\\s])?width\\s*:\\s*50%",
    "ignoreCase": true
  },
  {
    "id": "c11",
    "name": "C11. Blok artykułu: wysokość 600 px",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "article",
    "property": "height",
    "expected": "600px"
  },
  {
    "id": "c12",
    "name": "C12. Przycisk: tło Tan",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "button",
    "property": "background-color",
    "expected": "Tan"
  },
  {
    "id": "c13",
    "name": "C13. Przycisk: zaokrąglenie rogów 20 px",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "button",
    "property": "border-top-left-radius",
    "expected": "20px"
  },
  {
    "id": "c14",
    "name": "C14. Przycisk: marginesy wewnętrzne 10 px",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": "button",
    "property": "padding-left",
    "expected": "10px"
  },
  {
    "id": "c15",
    "name": "C15. Przycisk: rozmiar czcionki 150%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "button[^{}]*\\{([^}]*[;\\s])?font-size\\s*:\\s*150%",
    "ignoreCase": true
  },
  {
    "id": "c16",
    "name": "C16. Klasa obraz: szerokość 40%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "\\.obraz(?![\\w-])[^{}]*\\{([^}]*[;\\s])?width\\s*:\\s*40%",
    "ignoreCase": true
  },
  {
    "id": "c17",
    "name": "C17. Klasa obraz: marginesy wewnętrzne 20 px",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".obraz",
    "property": "padding-left",
    "expected": "20px"
  },
  {
    "id": "c18",
    "name": "C18. Klasa obraz: obramowanie 1 px, linia ciągła, Tan",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".obraz",
    "property": "border-top",
    "expected": "1px solid Tan"
  },
  {
    "id": "c19",
    "name": "C19. Klasa miniatury: szerokość 15%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "\\.miniatury[^{}]*\\{([^}]*[;\\s])?width\\s*:\\s*15%",
    "ignoreCase": true
  },
  {
    "id": "c20",
    "name": "C20. Klasa okno: tło czarne z przezroczystością 0.7",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".okno",
    "property": "background-color",
    "expected": "rgba(0, 0, 0, 0.7)"
  },
  {
    "id": "c21",
    "name": "C21. Klasa okno: szerokość 80%",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "\\.okno[^{}]*\\{([^}]*[;\\s])?width\\s*:\\s*80%",
    "ignoreCase": true
  },
  {
    "id": "c22",
    "name": "C22. Klasa okno: pozycja względem okna przeglądarki (fixed)",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".okno",
    "property": "position",
    "expected": "fixed"
  },
  {
    "id": "c23",
    "name": "C23. Klasa okno: od lewej strony 0",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".okno",
    "property": "left",
    "expected": "0px"
  },
  {
    "id": "c24",
    "name": "C24. Klasa okno: od góry 0",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".okno",
    "property": "top",
    "expected": "0px"
  },
  {
    "id": "c25",
    "name": "C25. Klasa okno: zawsze na wierzchu (z-index)",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "\\.okno[^{}]*\\{([^}]*[;\\s])?z-index\\s*:\\s*[1-9]",
    "ignoreCase": true
  },
  {
    "id": "c26",
    "name": "C26. Klasa okno: element usunięty (display: none)",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".okno",
    "property": "display",
    "expected": "none"
  },
  {
    "id": "c27",
    "name": "C27. Klasa obrazOkno: marginesy zewnętrzne automatyczne",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "\\.obrazOkno[^{}]*\\{([^}]*[;\\s])?margin(-left|-right|-inline)?\\s*:\\s*([\\d.]+(px|%|em)?\\s+)'
'?auto",
    "ignoreCase": true
  },
  {
    "id": "c28",
    "name": "C28. Klasa obrazOkno: wyświetlanie blokowe",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".obrazOkno",
    "property": "display",
    "expected": "block"
  },
  {
    "id": "c29",
    "name": "C29. Klasa zamknij: pozycja względem rodzica (absolute)",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".zamknij",
    "property": "position",
    "expected": "absolute"
  },
  {
    "id": "c30",
    "name": "C30. Klasa zamknij: od góry 15 px",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".zamknij",
    "property": "top",
    "expected": "15px"
  },
  {
    "id": "c31",
    "name": "C31. Klasa zamknij: od prawej strony 35 px",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".zamknij",
    "property": "right",
    "expected": "35px"
  },
  {
    "id": "c32",
    "name": "C32. Klasa zamknij: czcionka Beige",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".zamknij",
    "property": "color",
    "expected": "Beige"
  },
  {
    "id": "c33",
    "name": "C33. Klasa zamknij: czcionka pogrubiona",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".zamknij",
    "property": "font-weight",
    "expected": "bold"
  },
  {
    "id": "c34",
    "name": "C34. Klasa zamknij: rozmiar czcionki 40 px",
    "points": 1,
    "type": "css_computed",
    "page": "kartaProduktu.html",
    "selector": ".zamknij",
    "property": "font-size",
    "expected": "40px"
  },
  {
    "id": "c35",
    "name": "C35. Kursor pointer na elemencie z klasą zamknij",
    "points": 1,
    "type": "file_content",
    "file": "styl.css",
    "mode": "regex",
    "value": "\\.zamknij(:hover)?\\s*\\{([^}]*[;\\s])?cursor\\s*:\\s*pointer",
    "ignoreCase": true
  },
  {
    "id": "j1",
    "name": "J1. Skrypt JavaScript, strona bez błędów",
    "points": 1,
    "type": "no_js_errors",
    "page": "kartaProduktu.html"
  },
  {
    "id": "j2",
    "name": "J2. Znaczące nazwy zmiennych i funkcji",
    "points": 1,
    "type": "file_content",
    "file": "skrypt.js",
    "mode": "regex",
    "value": "^(?![\\s\\S]*\\b(function|const|let|var)\\s+((?![ije]\\b)[a-z_$][\\w$]?|(funkcja|function|zmienn'
'a|variable|test|func|fun|abc|foo|bar)_?\\d*)\\s*[=(;,])[\\s\\S]*\\b(function|const|let|var)\\s+[a-z_$][\\w$]{3'
',}",
    "ignoreCase": true
  },
  {
    "id": "j3",
    "name": "J3. Klik w miniaturę telefon2 podmienia obraz główny",
    "points": 1,
    "type": "interaction",
    "page": "kartaProduktu.html",
    "steps": [
      {
        "action": "click",
        "selector": ":is(.miniatury, [alt=\"miniatura\"])[src*=\"name=telefon2.webp\"]"
      }
    ],
    "expect": {
      "selector": "img:not(.miniatury, [alt=\"miniatura\"], .obrazOkno, .okno img)[src*=\"name=telefon2.webp\"'
']",
      "mode": "exists"
    }
  },
  {
    "id": "j4",
    "name": "J4. Klik w miniaturę telefon3 podmienia obraz główny",
    "points": 1,
    "type": "interaction",
    "page": "kartaProduktu.html",
    "steps": [
      {
        "action": "click",
        "selector": ":is(.miniatury, [alt=\"miniatura\"])[src*=\"name=telefon3.webp\"]"
      }
    ],
    "expect": {
      "selector": "img:not(.miniatury, [alt=\"miniatura\"], .obrazOkno, .okno img)[src*=\"name=telefon3.webp\"'
']",
      "mode": "exists"
    }
  },
  {
    "id": "j5",
    "name": "J5. Klik w obraz główny otwiera okno",
    "points": 1,
    "type": "interaction",
    "page": "kartaProduktu.html",
    "steps": [
      {
        "action": "click",
        "selector": "img:not(.miniatury, [alt=\"miniatura\"], .obrazOkno, .okno img)"
      }
    ],
    "expect": {
      "selector": ".okno[style*=\"display\"]:not([style*=\"none\"])",
      "mode": "exists"
    }
  },
  {
    "id": "j6",
    "name": "J6. Okno dostaje blokowy sposób wyświetlania",
    "points": 1,
    "type": "interaction",
    "page": "kartaProduktu.html",
    "steps": [
      {
        "action": "click",
        "selector": "img:not(.miniatury, [alt=\"miniatura\"], .obrazOkno, .okno img)"
      }
    ],
    "expect": {
      "selector": ".okno[style*=\"display: block\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j7",
    "name": "J7. Obraz w oknie ma źródło obrazu głównego",
    "points": 1,
    "type": "interaction",
    "page": "kartaProduktu.html",
    "steps": [
      {
        "action": "click",
        "selector": "img:not(.miniatury, [alt=\"miniatura\"], .obrazOkno, .okno img)"
      }
    ],
    "expect": {
      "selector": ".okno img[src*=\"name=telefon1.webp\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j8",
    "name": "J8. Po podmianie okno pokazuje podmieniony obraz",
    "points": 1,
    "type": "interaction",
    "page": "kartaProduktu.html",
    "steps": [
      {
        "action": "click",
        "selector": ":is(.miniatury, [alt=\"miniatura\"])[src*=\"name=telefon3.webp\"]"
      },
      {
        "action": "click",
        "selector": "img:not(.miniatury, [alt=\"miniatura\"], .obrazOkno, .okno img)"
      }
    ],
    "expect": {
      "selector": ".okno img[src*=\"name=telefon3.webp\"]",
      "mode": "exists"
    }
  },
  {
    "id": "j9",
    "name": "J9. Klik w × usuwa okno (display: none)",
    "points": 1,
    "type": "interaction",
    "page": "kartaProduktu.html",
    "steps": [
      {
        "action": "click",
        "selector": "img:not(.miniatury, [alt=\"miniatura\"], .obrazOkno, .okno img)"
      },
      {
        "action": "click",
        "selector": ".zamknij"
      }
    ],
    "expect": {
      "selector": ".okno[style*=\"display: none\"]",
      "mode": "exists"
    }
  }
]'::jsonb,
  manual_criteria = '[]'::jsonb,
  default_minutes = 90,
  allow_new_files = false,
  student_can_run_tests = false,
  runtime = 'html',
  is_ready = true,
  updated_at = now()
where title = 'Karta produktu: telefon (HTML/CSS/JS)';

-- Kontrola po wklejeniu: czy zdjęcia dotarły w całości. Błąd cofa cały skrypt.
do $$
declare
  v_zle text;
begin
  select string_agg(w.nazwa, ', ') into v_zle
  from (values
    ('telefon1.webp', 'ba2973cf4fb795b1f95f987f333d1df9'),
    ('telefon2.webp', 'f47dd6f65a45a48f4004687d5eb8f2f8'),
    ('telefon3.webp', 'dc4d43b7b8753affd4f5f8b83bb64fd2'),
    ('widok-strony.webp', '3272215cba88a43dfd81249f5e17630a'),
    ('widok-okna.webp', 'd2df8806810fad264096bcf243b64983'),
    ('widok-innego-wariantu.webp', 'c11762328a72eec6584e14dcd3a9e9f8')
  ) as w(nazwa, suma)
  where not exists (
    select 1 from practical_tasks t, jsonb_array_elements(t.files) f
    where t.title = 'Karta produktu: telefon (HTML/CSS/JS)'
      and f->>'name' = w.nazwa and md5(f->>'content') = w.suma
  );
  if v_zle is not null then
    raise exception 'Plik SQL został uszkodzony przy kopiowaniu (%). Skopiuj całość jeszcze raz.', v_zle;
  end if;
end $$;
