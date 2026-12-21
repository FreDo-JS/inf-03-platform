-- =============================================================================
-- 062_wizualizacje_teorii.sql — animacje i rysunki w notatkach z teorią
--
-- Uruchom po 033 i plikach z teorią (034–036, 039, 044, 050).
--
-- PLIK GENEROWANY: node scripts/teoria/wizualizacje.mjs (źródło: notatki .md).
-- Dopisuje do notatek tylko jedną linię ze znacznikiem, tuż przed podanym
-- nagłówkiem. Reszta tekstu, także zmiany nauczyciela, zostaje bez zmian.
-- Gdy nagłówka już nie ma, notatka jest pomijana. Można uruchomić wiele razy.
-- Starsza wersja aplikacji pomija znaczniki, więc kolejność z wdrożeniem
-- aplikacji jest dowolna.
-- =============================================================================

do $$
declare
  w record;
  ile int := 0;
  zmienione int;
begin
  if to_regclass('public.subtopic_notes') is null then
    raise exception 'Brakuje migracji 033_subtopic_notes.sql — uruchom ją przed 062.';
  end if;

  for w in
    select * from (values
      ('alg-sortowanie', 'sortowanie',
       '![Animacja: słupki z liczbami porównywane i przestawiane krok po kroku w sortowaniu bąbelkowym, przez wybór i przez wstawianie](#wizualizacja-sortowanie)',
       '## Sortowanie bąbelkowe'),
      ('alg-wyszukiwanie', 'wyszukiwanie-binarne',
       '![Animacja: w każdym kroku wyszukiwania binarnego odpada połowa tablicy, a znaczniki lewy i prawy zbliżają się do szukanej liczby](#wizualizacja-wyszukiwanie-binarne)',
       '## Porównanie'),
      ('cpp-wskazniki', 'wskazniki',
       '![Animacja: komórki pamięci zmiennych x i y oraz wskaźnik p, którego strzałka pokazuje, pod jaki adres prowadzi](#wizualizacja-wskazniki)',
       '## Referencja'),
      ('gfx-barwy', 'barwy-rgb-cmyk',
       '![Nachodzące na siebie koła: światło RGB daje w środku biel, farby CMY dają w środku czerń](#wizualizacja-barwy-rgb-cmyk)',
       '## Głębia kolorów'),
      ('gfx-raster-wektor', 'raster-wektor',
       '![To samo logo jako raster i jako wektor: po powiększeniu w rastrze widać piksele, a wektor zostaje ostry](#wizualizacja-raster-wektor)',
       '## Rasteryzacja i wektoryzacja'),
      ('css-selektory', 'model-pudelkowy',
       '![Pudełko z warstw: treść, padding, border i margin, z zaznaczonym tym, co obejmuje width przy content-box i border-box](#wizualizacja-model-pudelkowy)',
       '## Przydatne właściwości'),
      ('css-uklad', 'css-flexbox',
       '![Trzy pudełka w kontenerze flex, które przestawiają się po zmianie flex-direction, justify-content i align-items](#wizualizacja-css-flexbox)',
       '## Grid'),
      ('css-uklad', 'css-position',
       '![Mini-strona do przewijania z pudełkiem, które zachowuje się inaczej przy każdej wartości position](#wizualizacja-css-position)',
       '## Overflow — treść, która się nie mieści'),
      ('inf04-bhp-stanowisko', 'pozycja-przy-komputerze',
       '![Sylwetka osoby przy biurku z siedmioma ponumerowanymi zasadami prawidłowej pozycji i wersja z typowymi błędami](#wizualizacja-pozycja-przy-komputerze)',
       '## Krzesło'),
      ('inf04-sortowanie', 'sortowanie-z-quicksort',
       '![Animacja: słupki z liczbami porównywane i przestawiane krok po kroku w sortowaniu bąbelkowym, przez wybieranie, przez wstawianie i w quicksorcie](#wizualizacja-sortowanie-z-quicksort)',
       '## Sortowanie bąbelkowe'),
      ('inf04-wyszukiwanie', 'wyszukiwanie-binarne-10',
       '![Animacja: w każdym kroku wyszukiwania binarnego odpada połowa tablicy, a znaczniki lewy i prawy zbliżają się do szukanej liczby](#wizualizacja-wyszukiwanie-binarne-10)',
       '### Wersja rekurencyjna'),
      ('mm-animacje', 'animacje-css',
       '![Działające przykłady: przycisk z transition i bez, logo z @keyframes oraz porównanie funkcji czasu](#wizualizacja-animacje-css)',
       '## Co animować, żeby było płynnie'),
      ('mm-barwy', 'kolo-barw',
       '![Cztery koła barw z zaznaczoną harmonią monochromatyczną, analogiczną, dopełniającą i triadą](#wizualizacja-kolo-barw)',
       '## Zasada 60-30-10'),
      ('mm-barwy', 'kontrast-tekstu',
       '![Próbki tekstu na różnych tłach z podanym kontrastem i informacją, czy przechodzą poziom AA](#wizualizacja-kontrast-tekstu)',
       '## Zmienne CSS — jedna paleta dla całej strony'),
      ('pod-sieci', 'topologie-sieci',
       '![Schematy topologii: gwiazda, magistrala, pierścień i siatka, z pokazaniem skutków przerwania jednego kabla](#wizualizacja-topologie-sieci)',
       '## Model TCP/IP (4 warstwy)'),
      ('sql-erd', 'erd-symbole',
       '![Symbole kurzej stopki na końcach linii oraz związek klienta z zamówieniem w notacji kurzej stopki i Chena](#wizualizacja-erd-symbole)',
       '## Od diagramu do tabel'),
      ('sql-join', 'sql-join',
       '![Animacja: wiersze tabel uczniowie i klasy łączone w pary przez INNER, LEFT i RIGHT JOIN, z NULL tam, gdzie brakuje pary](#wizualizacja-sql-join)',
       '## Przykład')
    ) as v(lekcja, wizualizacja, znacznik, naglowek)
  loop
    update subtopic_notes n
       set content_md = nowa.tresc
      from (
        select s.subtopic_id,
               replace(t.tekst,
                 E'\n' || w.naglowek || E'\n',
                 E'\n' || w.znacznik || E'\n\n' || w.naglowek || E'\n') as tresc,
               t.tekst
          from subtopic_notes s
         cross join lateral (select replace(s.content_md, E'\r\n', E'\n') as tekst) t
         where s.subtopic_id = w.lekcja
      ) nowa
     where n.subtopic_id = nowa.subtopic_id
       and nowa.tresc <> nowa.tekst
       and strpos(n.content_md, '(#wizualizacja-' || w.wizualizacja || ')') = 0
       and char_length(nowa.tresc) <= 20000;
    get diagnostics zmienione = row_count;
    ile := ile + zmienione;
  end loop;

  raise notice 'Dopisane animacje i rysunki: %', ile;
end $$;
