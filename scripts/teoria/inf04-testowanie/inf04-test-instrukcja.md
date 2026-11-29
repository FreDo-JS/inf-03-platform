**W skrócie:** **instrukcja użytkownika** wyjaśnia osobie **bez wiedzy technicznej**, jak korzystać z programu: jak go zainstalować i uruchomić, jak wykonać typowe zadania krok po kroku, co oznaczają komunikaty i co zrobić, gdy coś nie działa. **Pomoc programu** to ta sama wiedza dostępna **wewnątrz aplikacji**: podpowiedzi przy polach, ikony „?”, okno pomocy (`F1`), samouczek przy pierwszym uruchomieniu, FAQ. Dobra dokumentacja użytkownika jest zorientowana na **zadania** („Jak dodać zamówienie”), pisana prostym językiem i ilustrowana **zrzutami ekranu**.

## Dokumentacja użytkownika a techniczna

| | Dla użytkownika | Techniczna |
|---|---|---|
| Odbiorca | klient, pracownik, uczeń | programiści, administratorzy |
| Język | prosty, bez żargonu | techniczny |
| Treść | jak **używać** | jak **działa**, jak zainstalować na serwerze, API, architektura |
| Forma | instrukcja, pomoc w programie, filmy, FAQ | dokumentacja kodu, wdrożenia, diagramy |

## Struktura instrukcji użytkownika

1. **Strona tytułowa** — nazwa programu, wersja, data, producent.
2. **Spis treści**.
3. **Wprowadzenie** — do czego służy program, dla kogo, najważniejsze funkcje.
4. **Wymagania** — system, przeglądarka, połączenie z internetem, uprawnienia.
5. **Instalacja i pierwsze uruchomienie** — krok po kroku, zrzuty.
6. **Opis interfejsu** — główne okno/ekran z oznaczonymi elementami (menu, pasek narzędzi, panele).
7. **Wykonywanie zadań** — rozdziały według czynności użytkownika:
   - „Zakładanie konta”,
   - „Dodawanie produktu do koszyka”,
   - „Zmiana hasła”…
8. **Komunikaty i błędy** — co oznaczają, jak postąpić.
9. **Rozwiązywanie problemów / FAQ**.
10. **Słowniczek pojęć**.
11. **Kontakt z pomocą techniczną**.
12. Indeks (w dłuższych instrukcjach).

## Jak pisać kroki

```text
Jak dodać nowe zadanie

1. Na ekranie głównym naciśnij przycisk „+” w prawym dolnym rogu.
   Otworzy się okno „Nowe zadanie”.
2. W polu „Tytuł” wpisz nazwę zadania, np. „Kupić bilety”.
3. (Opcjonalnie) Wybierz termin z kalendarza w polu „Termin”.
4. Naciśnij „Zapisz”.
   Zadanie pojawi się na górze listy.

Uwaga: pole „Tytuł” jest wymagane. Jeśli je pominiesz, zobaczysz komunikat
„Podaj tytuł zadania”.
```

Zasady:
- **jedna czynność w jednym kroku**, kroki ponumerowane,
- **tryb rozkazujący** lub bezosobowy („Kliknij”, „Wpisz”, „Wybierz”), spójnie w całym dokumencie,
- **dokładne nazwy** elementów interfejsu, wyróżnione (pogrubienie lub cudzysłów) — identyczne jak w programie,
- po ważnym kroku **efekt**, który użytkownik powinien zobaczyć,
- **zrzut ekranu** z zaznaczonym elementem (strzałka, ramka, numer),
- **uwagi i ostrzeżenia** wyróżnione (Uwaga / Wskazówka / Ostrzeżenie przed utratą danych),
- prosty język, krótkie zdania, bez żargonu („zapisz” zamiast „zcommituj”, „serwer nie odpowiada” zamiast „HTTP 504”),
- aktualność — instrukcja zgodna z bieżącą wersją programu.

## Opis komunikatów

| Komunikat | Znaczenie | Co zrobić |
|---|---|---|
| „Nieprawidłowy e-mail lub hasło” | dane logowania nie pasują | sprawdź Caps Lock; użyj „Nie pamiętam hasła” |
| „Brak połączenia z internetem” | aplikacja nie może pobrać danych | sprawdź Wi-Fi/dane komórkowe i spróbuj ponownie |
| „Termin jest już zajęty” | ktoś zarezerwował go wcześniej | wybierz inny termin |

## Pomoc w programie

| Forma | Opis | Przykład |
|---|---|---|
| **etykiety i teksty zastępcze** | pole mówi, co wpisać | `Placeholder="np. jan@poczta.pl"` |
| **podpowiedzi (tooltip)** | po najechaniu / przytrzymaniu | WinForms `ToolTip`, HTML `title`, MAUI `ToolTipProperties.Text` |
| **ikona „?” / „i”** | krótkie wyjaśnienie przy złożonej funkcji | |
| **komunikaty walidacji** | mówią, jak poprawić błąd | „Hasło musi mieć min. 8 znaków” |
| **okno pomocy / F1** | pełna pomoc kontekstowa — dotyczy bieżącego ekranu | WinForms `HelpProvider`, `HelpRequested` |
| **samouczek (onboarding)** | przewodnik przy pierwszym uruchomieniu | kilka ekranów z opisem funkcji |
| **stan pusty** | wskazówka, gdy lista jest pusta | „Nie masz jeszcze zadań. Naciśnij +, aby dodać pierwsze.” |
| **FAQ, baza wiedzy, czat** | odpowiedzi na częste pytania | strona pomocy online |
| **filmy instruktażowe** | | |

```csharp
// WinForms — podpowiedzi i pomoc kontekstowa
var tip = new ToolTip();
tip.SetToolTip(btnEksport, "Zapisz listę uczniów do pliku CSV");

helpProvider1.SetHelpString(txtPesel, "Wpisz 11 cyfr numeru PESEL.");   // pokazuje się po F1
```

```xml
<!-- .NET MAUI -->
<Button Text="Eksport" ToolTipProperties.Text="Zapisz listę do pliku CSV"
        SemanticProperties.Hint="Zapisuje listę uczniów do pliku CSV"/>
```

```html
<!-- HTML / React -->
<button title="Zapisz listę do pliku CSV" aria-describedby="pomoc-eksport">Eksport</button>
<p id="pomoc-eksport" class="pomoc">Plik otworzysz w Excelu lub LibreOffice.</p>
```

`SemanticProperties` / `aria-*` pomagają też użytkownikom **czytników ekranu** — pomoc musi być dostępna dla wszystkich.

## Formy publikacji

- **PDF** — do wydruku i wysłania (generowany np. z Worda, Markdown, LaTeX),
- **pomoc online** (strona WWW, wiki, baza wiedzy) — łatwa aktualizacja, wyszukiwanie,
- **pomoc wbudowana** w aplikację,
- **README** — dla projektów otwartoźródłowych,
- **filmy** i **interaktywne przewodniki**.

Narzędzia: Word/LibreOffice, Markdown + generator (MkDocs, Docusaurus), Help & Manual, dokumentacja w Confluence.

## Sprawdzenie instrukcji

Najlepszy test: **osoba spoza projektu** wykonuje zadania wyłącznie na podstawie instrukcji. Każde miejsce, w którym się zatrzymała lub dopytała, trzeba poprawić. Instrukcję aktualizuje się przy każdej zmianie interfejsu.

## Na egzaminie

- Instrukcja: wprowadzenie, wymagania, instalacja/uruchomienie, opis interfejsu, **zadania krok po kroku**, komunikaty, FAQ, kontakt.
- Kroki numerowane, jedna czynność na krok, nazwy elementów jak w programie, zrzuty ekranu.
- Prosty język bez żargonu, ukierunkowanie na zadania użytkownika.
- Pomoc w programie: etykiety, podpowiedzi (tooltip), komunikaty walidacji, F1, samouczek, stany puste.
- Komunikat błędu mówi, **co się stało i jak to naprawić**.

## Sprawdź się

1. Czym różni się instrukcja użytkownika od dokumentacji technicznej?
2. Popraw krok instrukcji: „Teraz trzeba zrobić submit formularza i wtedy zrobi się request do API”.
3. Wymień cztery formy pomocy dostępnej wewnątrz aplikacji.
4. Jak w WinForms dodać podpowiedź wyświetlaną po najechaniu na przycisk?
5. Jak sprawdzić, czy instrukcja użytkownika jest zrozumiała?

**Odpowiedzi:** 1. Instrukcja jest dla użytkownika końcowego — prostym językiem opisuje, jak korzystać z programu; dokumentacja techniczna jest dla programistów i administratorów i opisuje budowę, instalację serwerową, API. 2. Np. „Kliknij przycisk »Wyślij«. Po chwili pojawi się komunikat »Dziękujemy, wiadomość została wysłana«”. 3. Np. podpowiedzi (tooltip), teksty zastępcze w polach, komunikaty walidacji, okno pomocy pod F1, samouczek przy pierwszym uruchomieniu. 4. Kontrolką `ToolTip`: `tip.SetToolTip(przycisk, "Opis");`. 5. Dać ją osobie spoza projektu i poprosić o wykonanie zadań tylko na jej podstawie, notując miejsca, w których miała trudności.
