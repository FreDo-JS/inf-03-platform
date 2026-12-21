**W skrócie:** **Git** to rozproszony **system kontroli wersji**: zapisuje historię zmian w projekcie jako ciąg **commitów** (migawek kodu z opisem), pozwala wrócić do dowolnej wersji, pracować równolegle na **gałęziach** (branch) i **scalać** (merge) zmiany wielu osób. Zdalne repozytorium (GitHub, GitLab, Azure DevOps, Bitbucket) służy do wymiany kodu w zespole: `git push` wysyła zmiany, `git pull` pobiera cudze. W zespole pracuje się zwykle na **gałęziach funkcji** i łączy zmiany przez **pull request** z przeglądem kodu.

## Podstawowe pojęcia

| Pojęcie | Znaczenie |
|---|---|
| **repozytorium** (repo) | katalog projektu z pełną historią (ukryty folder `.git`) |
| **commit** | zapisana migawka zmian z autorem, datą, opisem i identyfikatorem (hash SHA) |
| **katalog roboczy** (working directory) | pliki, nad którymi pracujesz |
| **poczekalnia** (staging area, index) | zmiany wybrane do następnego commita (`git add`) |
| **gałąź** (branch) | niezależna linia rozwoju; domyślnie `main` (dawniej `master`) |
| **HEAD** | wskaźnik na bieżący commit/gałąź |
| **merge** | scalenie zmian z jednej gałęzi do drugiej |
| **konflikt** | ta sama część pliku zmieniona różnie w dwóch gałęziach — trzeba rozstrzygnąć ręcznie |
| **remote** (`origin`) | zdalne repozytorium |
| **clone** | pobranie kopii zdalnego repozytorium |
| **push / pull / fetch** | wysłanie / pobranie i scalenie / samo pobranie zmian |
| **pull request** (merge request) | prośba o scalenie gałęzi, miejsce na przegląd kodu |
| **tag** | etykieta wersji, np. `v1.0.0` |

## Trzy stany pliku

```text
katalog roboczy  --git add-->  poczekalnia  --git commit-->  repozytorium (historia)
   (zmieniony)                 (przygotowany)                 (zatwierdzony)
```

## Najważniejsze polecenia

```bash
# konfiguracja (raz)
git config --global user.name "Jan Kowalski"
git config --global user.email "jan@example.com"

# początek
git init                          # nowe repozytorium w bieżącym katalogu
git clone https://github.com/firma/projekt.git

# codzienna praca
git status                        # co się zmieniło
git diff                          # szczegóły zmian (niedodanych)
git add Program.cs                # dodaj plik do poczekalni
git add .                         # dodaj wszystkie zmiany
git commit -m "Dodaj walidację formularza rejestracji"
git log --oneline --graph         # historia

# zdalne repozytorium
git remote add origin https://github.com/jan/projekt.git
git push -u origin main           # pierwsze wysłanie gałęzi
git push                          # kolejne wysyłki
git pull                          # pobierz i scal zmiany innych

# gałęzie
git branch                        # lista gałęzi
git switch -c feature/koszyk      # utwórz i przełącz (starsze: git checkout -b)
git switch main                   # przełącz
git merge feature/koszyk          # scal do bieżącej gałęzi
git branch -d feature/koszyk      # usuń scaloną gałąź

# cofanie
git restore plik.cs               # odrzuć niezatwierdzone zmiany w pliku
git restore --staged plik.cs      # wycofaj z poczekalni
git revert a1b2c3d                # nowy commit odwracający wskazany (bezpieczne)
git reset --hard HEAD~1           # usuń ostatni commit i zmiany (NIEBEZPIECZNE)
git stash / git stash pop         # odłóż zmiany na bok / przywróć
```

## Plik .gitignore

Lista plików, których **nie** śledzi się w repozytorium:

```text
# .NET
bin/
obj/
*.user
.vs/

# Node / React
node_modules/
dist/
build/

# sekrety i lokalne ustawienia
.env
appsettings.Development.json

# system
.DS_Store
Thumbs.db
```

Do repozytorium **nie** trafiają: pliki wynikowe kompilacji, pobrane zależności (odtwarza się je `npm install` / `dotnet restore`), **hasła i klucze**, pliki prywatnych ustawień IDE.

## Dobre commity

- **małe i spójne** — jedna logiczna zmiana na commit,
- **opisowy komunikat** w trybie rozkazującym: „Dodaj eksport do CSV”, „Napraw błąd sumy w koszyku”,
- pierwsza linia krótka (do ~50 znaków), w razie potrzeby pusta linia i dłuższy opis *dlaczego*,
- commit zawiera **działający** kod (kompiluje się, testy przechodzą),
- odwołanie do zadania: „SKLEP-42: Dodaj filtr ceny”.

Źle: `poprawki`, `asdf`, `wszystko`, `działa!!!`.

**Conventional Commits** (popularna konwencja): `feat: dodaj logowanie przez Google`, `fix: popraw zaokrąglanie ceny`, `docs: uzupełnij README`, `refactor:`, `test:`.

## Praca zespołowa — gałęzie

### Gałąź funkcji (feature branch) + pull request

```text
main     ──●──────────●───────────●──  (zawsze stabilna)
             \       / \         /
feature/      ●──●──●   \       /
logowanie                ●──●──●  feature/koszyk
```

1. Pobierz aktualny `main`: `git switch main && git pull`.
2. Utwórz gałąź: `git switch -c feature/koszyk`.
3. Pracuj, commituj, wysyłaj: `git push -u origin feature/koszyk`.
4. Otwórz **pull request** do `main` w GitHubie/GitLabie.
5. **Przegląd kodu (code review)** przez członka zespołu + automatyczne testy (CI).
6. Poprawki po uwagach, zatwierdzenie, **scalenie** (merge / squash / rebase).
7. Usunięcie gałęzi.

Popularne strategie: **GitHub Flow** (main + krótkie gałęzie funkcji), **Git Flow** (main, develop, feature, release, hotfix), **trunk-based development** (bardzo krótkie gałęzie, częste scalanie).

![Animacja: gałąź feature/koszyk odchodzi od main, rośnie o kolejne commity i wraca do main przez pull request](#wizualizacja-galezie-git)

### Ochrona gałęzi main

Zablokowanie bezpośredniego `push` do `main`, wymagany pull request z co najmniej jednym zatwierdzeniem i przechodzącymi testami.

## Konflikty

Gdy dwie osoby zmienią **te same linie** pliku, Git nie wie, którą wersję wybrać:

```text
<<<<<<< HEAD
decimal vat = 0.23m;
=======
decimal vat = Stawki.Podstawowa;
>>>>>>> feature/stawki
```

Rozwiązanie:
1. Otwórz plik (VS Code / Visual Studio pokazują przyciski „Accept Current / Incoming / Both”).
2. Zostaw właściwą wersję (lub połączenie obu), **usuń znaczniki** `<<<<<<<`, `=======`, `>>>>>>>`.
3. Skompiluj i przetestuj.
4. `git add plik` → `git commit`.

Jak ograniczać konflikty: częsty `pull`, małe gałęzie i krótkie życie gałęzi, podział pracy na różne pliki/moduły, rozmowa w zespole.

## Narzędzia graficzne

- **Visual Studio**: okno *Zmiany Git* (commit, push, pull), *Repozytorium Git* (historia, gałęzie), rozwiązywanie konfliktów,
- **VS Code**: panel *Source Control* (`Ctrl+Shift+G`), rozszerzenie GitLens,
- **GitHub Desktop**, GitKraken, Sourcetree,
- przeglądarka: GitHub/GitLab — pull requesty, przegląd kodu, Issues, Actions (CI).

## GitHub — elementy współpracy

| Element | Rola |
|---|---|
| **Issues** | zgłoszenia błędów i zadań |
| **Pull requests** | przegląd i scalanie zmian |
| **Actions** | automatyczne budowanie i testy (CI/CD) |
| **Projects** | tablica Kanban z zadaniami |
| **Fork** | własna kopia cudzego repozytorium (wkład w open source) |
| **README, LICENSE** | opis projektu i licencja |
| **Releases** | wydania z tagami i plikami do pobrania |

## Na egzaminie

- `git init` / `clone` → `add` → `commit -m` → `push`; `pull` pobiera cudze zmiany.
- Gałęzie: `git switch -c nazwa`, `git merge`; praca zespołowa przez **pull request** i code review.
- Konflikt: ręczne rozstrzygnięcie, usunięcie znaczników, `add` + `commit`.
- `.gitignore`: `bin/`, `obj/`, `node_modules/`, `.env` — bez plików wynikowych i sekretów.
- Commity małe, z opisowym komunikatem.

## Sprawdź się

1. Jaka jest kolejność poleceń, by zapisać zmienione pliki w historii i wysłać je na GitHuba?
2. Czym różni się `git pull` od `git fetch`?
3. Dlaczego katalogu `node_modules` nie dodaje się do repozytorium?
4. Dwie osoby zmieniły tę samą linię pliku i Git zgłosił konflikt. Co robisz?
5. Do czego służy pull request?

**Odpowiedzi:** 1. `git add .` → `git commit -m "opis"` → `git push`. 2. `fetch` tylko pobiera zmiany ze zdalnego repozytorium, `pull` pobiera i od razu scala je z bieżącą gałęzią. 3. Zawiera pobrane zależności (ogromną liczbę plików), które odtwarza się poleceniem `npm install` na podstawie `package.json`. 4. Otwieram plik, wybieram właściwą wersję lub łączę obie, usuwam znaczniki konfliktu, sprawdzam, czy kod działa, potem `git add` i `git commit`. 5. Do zaproponowania scalenia gałęzi z inną (np. `main`), przeglądu kodu przez zespół i uruchomienia testów przed scaleniem.
