/**
 * Animacje i rysunki w teorii. W notatce (Markdown) stoi znacznik w postaci obrazka:
 *
 *   ![Opis dla czytnika ekranu](#wizualizacja-sortowanie)
 *
 * TheoryMarkdown zamienia go na gotowy komponent z components/teoria/wizualizacje.
 * Nic nie ładuje się z zewnątrz, a zwykłe obrazki dalej są pomijane. Starsza wersja
 * aplikacji też pominie taki znacznik, więc kolejność „SQL / wdrożenie” jest dowolna.
 */
export const WIZUALIZACJE = [
  "sortowanie",
  "sortowanie-z-quicksort",
  "wyszukiwanie-binarne",
  "wyszukiwanie-binarne-10",
  "css-flexbox",
  "css-position",
  "animacje-css",
  "sql-join",
  "wskazniki",
  "barwy-rgb-cmyk",
  "kolo-barw",
  "kontrast-tekstu",
  "raster-wektor",
  "topologie-sieci",
  "erd-symbole",
  "model-pudelkowy",
  "pozycja-przy-komputerze",
  // druga partia (migracja 063)
  "petle",
  "rekurencja",
  "droga-strony-php",
  "sesje-php",
  "sql-injection",
  "https",
  "dns",
  "stos-kolejka",
  "drzewo-bst",
  "petla-zdarzen",
  "kopia-obiektu",
  "galezie-git",
  "szyfr-cezara",
  "komiwojazer",
  "filtr-obrazu",
  "schemat-blokowy",
  "warstwy",
  "przezroczystosc",
  "kompresja-jpg",
  "kroje-pisma",
  "drzewo-dom",
  "zlozonosc",
  "perceptron",
  "funkcje-aktywacji",
  "przeuczenie",
  "model-spiralny",
  "cykl-scruma",
  "uklady-wpf",
  "uklady-maui",
] as const;

export type WizualizacjaId = (typeof WIZUALIZACJE)[number];

export const PREFIKS_WIZUALIZACJI = "#wizualizacja-";

/** Identyfikator z adresu znacznika albo null, gdy to zwykły obrazek lub nieznana nazwa. */
export function idWizualizacji(src: unknown): WizualizacjaId | null {
  if (typeof src !== "string" || !src.startsWith(PREFIKS_WIZUALIZACJI)) return null;
  const id = src.slice(PREFIKS_WIZUALIZACJI.length);
  return WIZUALIZACJE.find((w) => w === id) ?? null;
}
