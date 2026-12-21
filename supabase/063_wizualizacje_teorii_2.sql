-- =============================================================================
-- 063_wizualizacje_teorii_2.sql — druga partia animacji i rysunków w teorii
--
-- Uruchom po 033 i plikach z teorią (034–036, 039–043, 050).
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
    raise exception 'Brakuje migracji 033_subtopic_notes.sql — uruchom ją przed 063.';
  end if;

  for w in
    select * from (values
      ('alg-schematy', 'schemat-blokowy',
       '![Rysunek: owal, prostokąt, równoległobok, romb i małe kółko z podpisami oraz schemat sumy liczb od 1 do n przechodzony krok po kroku](#wizualizacja-schemat-blokowy)',
       '## Struktury sterujące'),
      ('alg-zlozonosc', 'zlozonosc',
       '![Rysunek: wykres liczby operacji dla złożoności od O(1) do O(2ⁿ), im wyższa klasa, tym szybciej krzywa rośnie](#wizualizacja-zlozonosc)',
       '## Jak ją odczytać z kodu'),
      ('sec-https', 'https',
       '![Animacja: serwer wysyła certyfikat, przeglądarka go sprawdza, strony uzgadniają klucz sesji i dalej rozmawiają szyfrem symetrycznym](#wizualizacja-https)',
       '## Certyfikat'),
      ('sec-sqli', 'sql-injection',
       '![Animacja: wpisany w formularzu tekst staje się częścią zapytania SQL, a w zapytaniu przygotowanym zostaje zwykłą wartością](#wizualizacja-sql-injection)',
       '## Dodatkowe zabezpieczenia'),
      ('cpp-funkcje', 'rekurencja',
       '![Animacja: wywołania silnia(4), silnia(3), silnia(2) i silnia(1) odkładają się na stosie, a potem po kolei zwracają 1, 2, 6 i 24](#wizualizacja-rekurencja)',
       '## Na egzaminie'),
      ('cpp-petle', 'petle',
       '![Animacja: w pętlach for, while i do…while podświetla się właśnie wykonywana część, a obok widać wartość i, wynik warunku i ekran](#wizualizacja-petle)',
       '## break i continue'),
      ('gfx-formaty', 'kompresja-jpg',
       '![Rysunek: ten sam obrazek jako PNG i jako JPG, przy małej jakości wokół liter pojawiają się zniekształcenia](#wizualizacja-kompresja-jpg)',
       '## Jak wybrać'),
      ('gfx-przezroczystosc', 'przezroczystosc',
       '![Rysunek: to samo logo z cieniem jako PNG ma miękkie krawędzie, jako GIF postrzępione, a jako JPG biały prostokąt wokół](#wizualizacja-przezroczystosc)',
       '## Kiedy PNG, a kiedy JPG'),
      ('gfx-warstwy', 'warstwy',
       '![Rysunek: napis, półprzezroczysty pasek i zdjęcie jako trzy warstwy, które można ukrywać i mieszać różnymi trybami](#wizualizacja-warstwy)',
       '## Przykład: napis na zdjęciu'),
      ('ai-obrazy', 'filtr-obrazu',
       '![Animacja: jądro 3 na 3 przesuwa się po pikselach i z dziewięciu sąsiadów liczy jasność nowego piksela](#wizualizacja-filtr-obrazu)',
       '## Krawędzie i kontury'),
      ('ai-ocena', 'przeuczenie',
       '![Rysunek: prosta, łagodna krzywa i kręta linia przez wszystkie punkty, czyli niedouczenie, dobre dopasowanie i przeuczenie](#wizualizacja-przeuczenie)',
       '## Na egzaminie'),
      ('ai-perceptron', 'perceptron',
       '![Rysunek: trzy wejścia mnożone przez wagi, suma z biasem i decyzja 0 albo 1 na przykładzie wyjścia na koncert](#wizualizacja-perceptron)',
       '## Uczenie perceptronu'),
      ('ai-perceptron', 'funkcje-aktywacji',
       '![Rysunek: wykresy funkcji aktywacji progowej, sigmoidalnej, tanh i ReLU z punktem dla wybranej sumy z](#wizualizacja-funkcje-aktywacji)',
       '## Sieć neuronowa (perceptron wielowarstwowy, MLP)'),
      ('inf04-desktop-wpf', 'uklady-wpf',
       '![Rysunek: rozmieszczenie elementów w panelach Grid, StackPanel, WrapPanel, DockPanel, Canvas i UniformGrid przy różnej szerokości okna](#wizualizacja-uklady-wpf)',
       '## Kontrolki WPF a WinForms'),
      ('inf04-maui-layouty', 'uklady-maui',
       '![Rysunek: układy VerticalStackLayout, Grid, AbsoluteLayout i FlexLayout na telefonie ustawionym pionowo i poziomo](#wizualizacja-uklady-maui)',
       '## Inne kontenery'),
      ('inf04-konstruktory', 'kopia-obiektu',
       '![Animacja: przypisanie daje drugą nazwę tego samego obiektu, kopia płytka dzieli z oryginałem listę, a kopia głęboka jest całkiem niezależna](#wizualizacja-kopia-obiektu)',
       '## Konstruktor kopiujący w C#'),
      ('inf04-alg-heur', 'komiwojazer',
       '![Animacja: na mapie siedmiu polskich miast trasa zawsze biegnie do najbliższego nieodwiedzonego miasta, a na końcu jest porównana z najkrótszą](#wizualizacja-komiwojazer)',
       '### Ulepszanie trasy — 2-opt'),
      ('inf04-alg-tekst', 'szyfr-cezara',
       '![Animacja: dwa koła z alfabetem przesuniętym o klucz k pokazują, jak każda litera zamienia się na inną](#wizualizacja-szyfr-cezara)',
       '## Szyfry przestawieniowe (transpozycyjne)'),
      ('inf04-cykl-zycia', 'model-spiralny',
       '![Animacja: projekt idzie po spirali od środka i w każdej pętli przechodzi przez cele, analizę ryzyka, realizację i ocenę klienta](#wizualizacja-model-spiralny)',
       '## Model z prototypem (prototypowanie)'),
      ('inf04-listy-drzewa', 'drzewo-bst',
       '![Animacja: wstawianie liczb 8, 3, 10, 1, 6, 14, 4, 7 do drzewa BST oraz kolejność węzłów w przejściach in-order, pre-order, post-order i BFS](#wizualizacja-drzewo-bst)',
       '## Kopiec (dla porządku)'),
      ('inf04-stos-kolejka', 'stos-kolejka',
       '![Animacja: liczby 3, 7 i 1 trafiają na stos i do kolejki, ze stosu pierwsza wychodzi 1, a z kolejki 3](#wizualizacja-stos-kolejka)',
       '## Implementacja stosu na tablicy (C#)'),
      ('inf04-async-json', 'petla-zdarzen',
       '![Animacja: zwykły kod wypisuje 1 i 4, potem mikrozadanie z obietnicy wypisuje 3, a na końcu makrozadanie z timera wypisuje 2](#wizualizacja-petla-zdarzen)',
       '## Callback — styl dawny'),
      ('inf04-git', 'galezie-git',
       '![Animacja: gałąź feature/koszyk odchodzi od main, rośnie o kolejne commity i wraca do main przez pull request](#wizualizacja-galezie-git)',
       '### Ochrona gałęzi main'),
      ('inf04-scrum', 'cykl-scruma',
       '![Animacja: od Product Backlogu przez planowanie i sprint z codziennym Daily do przyrostu, przeglądu i retrospektywy](#wizualizacja-cykl-scruma)',
       '### Daily Scrum — trzy klasyczne pytania'),
      ('js-dom', 'drzewo-dom',
       '![Rysunek: strona HTML jako drzewo elementów, w którym podświetla się to, co zwraca wybrane polecenie, na przykład querySelector](#wizualizacja-drzewo-dom)',
       '## Zmiana treści, stylu i atrybutów'),
      ('mm-typografia', 'kroje-pisma',
       '![Rysunek: litera T ze stopkami i bez stopek oraz ten sam tekst krojem szeryfowym, bezszeryfowym, monospace i ozdobnym](#wizualizacja-kroje-pisma)',
       '## Właściwości CSS'),
      ('php-sesje', 'sesje-php',
       '![Animacja: po zalogowaniu serwer tworzy sesję, a przeglądarka dostaje tylko ciasteczko PHPSESSID i odsyła je przy każdej stronie](#wizualizacja-sesje-php)',
       '## Porównanie'),
      ('php-skladnia', 'droga-strony-php',
       '![Animacja: przeglądarka prosi o index.php, serwer wykonuje kod PHP i odsyła gotowy HTML bez kodu PHP](#wizualizacja-droga-strony-php)',
       '## Podstawy składni'),
      ('pod-adresacja', 'dns',
       '![Animacja: komputer pyta serwer DNS o www.szkola.pl, dostaje adres 185.12.34.56 i łączy się z nim bezpośrednio](#wizualizacja-dns)',
       '## Przepustowość')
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
