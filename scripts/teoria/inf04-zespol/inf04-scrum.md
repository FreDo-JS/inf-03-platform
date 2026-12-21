**W skrócie:** **Scrum** to najpopularniejsze ramy pracy zwinnej (Agile). Zespół dostarcza produkt w krótkich, stałych iteracjach — **sprintach** (zwykle 1–4 tygodnie), a po każdym sprincie powstaje **działający przyrost** produktu. Są trzy **role** (Product Owner, Scrum Master, Developerzy), pięć **wydarzeń** (Sprint, Sprint Planning, **Daily Scrum** czyli daily stand-up, Sprint Review, Sprint Retrospective) i trzy **artefakty** (**Product Backlog**, Sprint Backlog, Increment). Scrum opiera się na przejrzystości, inspekcji i adaptacji.

## Role

| Rola | Odpowiedzialność |
|---|---|
| **Product Owner** (właściciel produktu) | maksymalizuje wartość produktu; zarządza **Product Backlogiem** — tworzy i porządkuje elementy według priorytetu; reprezentuje klienta i interesariuszy; decyduje, **co** robimy |
| **Scrum Master** | dba o przestrzeganie Scruma, usuwa **przeszkody** (impediments), prowadzi wydarzenia, wspiera zespół i organizację — nie jest szefem, tylko „liderem służebnym” |
| **Developerzy** (zespół deweloperski) | programiści, testerzy, projektanci — decydują, **jak** zrealizować pracę; samoorganizujący się, interdyscyplinarni, zwykle do ~10 osób |

Zespół Scrum nie ma podzespołów ani hierarchii — odpowiada wspólnie za wynik sprintu.

## Wydarzenia

| Wydarzenie | Kiedy / ile trwa (dla sprintu 1-miesięcznego, krótsze dla krótszych) | Cel |
|---|---|---|
| **Sprint** | 1–4 tygodnie, stała długość | kontener na wszystkie pozostałe wydarzenia; powstaje przyrost |
| **Sprint Planning** | na początku sprintu, do 8 h | ustalenie **celu sprintu** i wybór elementów z Product Backlogu → **Sprint Backlog** |
| **Daily Scrum** (daily stand-up) | **codziennie**, **do 15 minut**, ta sama pora i miejsce | synchronizacja zespołu, plan na najbliższy dzień, zgłoszenie przeszkód |
| **Sprint Review** | na koniec sprintu, do 4 h | **pokaz** przyrostu interesariuszom, zebranie opinii, aktualizacja backlogu |
| **Sprint Retrospective** | po Review, do 3 h | **jak** pracowaliśmy — co poprawić w procesie w następnym sprincie |

![Animacja: od Product Backlogu przez planowanie i sprint z codziennym Daily do przyrostu, przeglądu i retrospektywy](#wizualizacja-cykl-scruma)

### Daily Scrum — trzy klasyczne pytania

1. Co zrobiłem wczoraj, by przybliżyć zespół do celu sprintu?
2. Co zrobię dziś?
3. Czy coś mi **przeszkadza** (blokery)?

Zasady: krótko (stojąc — stąd „stand-up”), bez rozwiązywania problemów na spotkaniu (szczegóły po daily w mniejszym gronie), skupienie na **celu sprintu**, a nie raportowaniu szefowi.

### Retrospektywa — przykładowa forma

- **Co poszło dobrze?** (kontynuujemy)
- **Co poszło źle?** (zmieniamy)
- **Co spróbujemy w następnym sprincie?** (1–2 konkretne działania z osobą odpowiedzialną)

## Artefakty

### Product Backlog

Uporządkowana lista **wszystkiego, co może trafić do produktu**: funkcje (historyjki użytkownika), poprawki błędów, zadania techniczne, ulepszenia. Zarządza nim **Product Owner**. Elementy na górze są małe i dobrze opisane, na dole — ogólne. Lista żyje — ciągle się zmienia (**refinement** / pielęgnacja backlogu: doprecyzowanie, szacowanie, dzielenie dużych elementów).

Element backlogu to często **historyjka użytkownika**:

> Jako **klient** chcę **zapisać koszyk na później**, aby **dokończyć zakupy na innym urządzeniu**.
>
> Kryteria akceptacji: koszyk zalogowanego użytkownika jest zapisywany na serwerze; po zalogowaniu na innym urządzeniu widać te same produkty i ilości.

### Sprint Backlog

**Cel sprintu** + elementy wybrane z Product Backlogu na dany sprint + **plan** ich wykonania (zadania). Należy do Developerów, aktualizowany codziennie.

### Increment (przyrost)

Działająca, przetestowana wersja produktu po sprincie, spełniająca **Definition of Done** — mogłaby zostać wydana.

### Definition of Done (DoD)

Wspólna lista warunków, kiedy element uznaje się za **ukończony**, np.:
- kod przejrzany przez drugą osobę (code review),
- testy jednostkowe napisane i przechodzą,
- scalony z gałęzią główną, CI na zielono,
- przetestowany na środowisku testowym,
- dokumentacja zaktualizowana.

## Szacowanie i planowanie

- **Story points** — względna miara pracochłonności i złożoności (często ciąg Fibonacciego: 1, 2, 3, 5, 8, 13, 21), a nie godziny.
- **Planning poker** — każdy członek zespołu wybiera kartę z oszacowaniem jednocześnie; przy dużych różnicach dyskusja i ponowne głosowanie.
- **Velocity (prędkość)** — ile punktów zespół realizuje średnio w sprincie; pomaga planować kolejne sprinty.
- **Burndown chart** — wykres pozostałej pracy w sprincie; pokazuje, czy zespół zdąży.

```text
punkty
 40 |●
 30 |   ●  ●
 20 |         ●
 10 |            ●  ●
  0 |__________________●___ dni sprintu
      linia idealna ↘
```

## Tablica zadań (Scrum board)

```text
| Sprint Backlog | Do zrobienia | W toku | Do przeglądu | Gotowe |
|----------------|--------------|--------|--------------|--------|
```

Prowadzona w Jirze, Azure DevOps, GitHub Projects, Trello lub na fizycznej tablicy z karteczkami.

## Wartości i filary

**Filary empiryzmu**: **przejrzystość** (wszyscy widzą stan pracy), **inspekcja** (regularne sprawdzanie postępu), **adaptacja** (zmiana planu na podstawie wniosków).

**Wartości Scruma**: zaangażowanie, skupienie, otwartość, szacunek, odwaga.

## Scrum a inne podejścia

| | Scrum | Kanban | Kaskadowy |
|---|---|---|---|
| Iteracje | stałe sprinty | ciągły przepływ | brak (etapy po kolei) |
| Role | PO, SM, Developerzy | brak wymaganych ról | kierownik projektu, analitycy, programiści, testerzy |
| Zmiany | między sprintami (cel sprintu stały) | w dowolnym momencie | trudne |
| Metryka | velocity, burndown | czas przepływu, limity WIP | harmonogram, kamienie milowe |
| Działająca wersja | po każdym sprincie | ciągle | na końcu projektu |

## Typowe błędy

- daily jako długie spotkanie sprawozdawcze dla szefa,
- dokładanie nowych zadań w trakcie sprintu z pominięciem PO i zespołu,
- brak retrospektywy („nie mamy czasu”),
- Scrum Master jako kierownik wydający polecenia,
- „gotowe”, ale nieprzetestowane — brak Definition of Done.

## Na egzaminie

- Role: **Product Owner** (co i priorytety, backlog), **Scrum Master** (proces, przeszkody), **Developerzy** (jak).
- Sprint 1–4 tygodnie; po sprincie działający **przyrost**.
- **Daily** — codziennie, do 15 min: co zrobiłem, co zrobię, co mi przeszkadza.
- **Product Backlog** — uporządkowana lista wymagań (PO); **Sprint Backlog** — cel i zadania sprintu.
- Review (produkt, z interesariuszami) a Retrospektywa (proces, zespół).

## Sprawdź się

1. Kto w Scrumie ustala kolejność elementów w Product Backlogu?
2. Ile trwa Daily Scrum i jakie trzy pytania się na nim omawia?
3. Czym różni się Sprint Review od Sprint Retrospective?
4. Co to jest Definition of Done?
5. Zespół w trzech ostatnich sprintach zrealizował 21, 24 i 27 punktów. Ile punktów warto zaplanować na kolejny sprint?

**Odpowiedzi:** 1. Product Owner. 2. Do 15 minut; co zrobiłem wczoraj, co zrobię dziś, co mi przeszkadza. 3. Review dotyczy **produktu** — pokaz przyrostu interesariuszom i zebranie opinii; Retrospektywa dotyczy **sposobu pracy** zespołu i jego usprawnień. 4. Wspólnie ustalona lista warunków, które musi spełnić element, by uznać go za ukończony (np. przegląd kodu, testy, wdrożenie na środowisko testowe). 5. Ok. 24 punktów (średnia prędkość zespołu).
