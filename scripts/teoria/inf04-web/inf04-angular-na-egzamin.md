**W skrócie:** **Angular** to pełny framework firmy Google do aplikacji webowych, pisany w **TypeScript**. Na egzaminie INF.04 można wybrać React albo Angular — warto rozpoznawać oba. Projekt tworzy się narzędziem **Angular CLI** (`ng new`), a serwer deweloperski uruchamia **`ng serve`** na porcie **4200** (`http://localhost:4200`). Komponent to **klasa TypeScript z dekoratorem `@Component`**, szablonem HTML i stylami; dane łączy się z widokiem **interpolacją** `{{ }}`, **wiązaniem właściwości** `[ ]`, **zdarzeń** `( )` i **dwukierunkowym** `[( )]`.

## Instalacja i projekt

```bash
npm install -g @angular/cli         # globalnie narzędzie ng
ng new sklep                        # nowy projekt (pytania: CSS/SCSS, SSR)
cd sklep
ng serve                            # http://localhost:4200 (ng serve --open — otwiera przeglądarkę)
ng generate component produkt       # skrót: ng g c produkt
ng generate service dane            # ng g s dane
ng build                            # wersja produkcyjna w dist/
ng test                             # testy jednostkowe
```

Struktura:

```text
src/
├── index.html              — znacznik app-root
├── main.ts                 — uruchomienie aplikacji
├── styles.css              — style globalne
└── app/
    ├── app.component.ts    — główny komponent (klasa)
    ├── app.component.html  — szablon
    ├── app.component.css   — style komponentu
    ├── app.config.ts       — konfiguracja (router, HttpClient)
    └── app.routes.ts       — trasy
```

## Komponent

```typescript
// licznik.component.ts
import { Component } from "@angular/core";
import { FormsModule } from "@angular/forms";

@Component({
  selector: "app-licznik",                  // nazwa znacznika w HTML
  standalone: true,                          // komponent samodzielny (nowe wersje — domyślnie)
  imports: [FormsModule],
  templateUrl: "./licznik.component.html",
  styleUrl: "./licznik.component.css",
})
export class LicznikComponent {
  licznik = 0;                               // pole klasy = stan komponentu
  imie = "";

  zwieksz(): void {
    this.licznik++;                          // zwykłe przypisanie — Angular sam odświeży widok
  }
}
```

```html
<!-- licznik.component.html -->
<h2>Witaj, {{ imie || "gościu" }}!</h2>
<input [(ngModel)]="imie" placeholder="Imię" />
<p>Kliknięto {{ licznik }} razy</p>
<button (click)="zwieksz()" [disabled]="licznik >= 10">+1</button>
```

Użycie w innym szablonie: `<app-licznik></app-licznik>` (z dodaniem `LicznikComponent` do `imports` rodzica).

## Wiązanie danych — cztery rodzaje

| Składnia | Kierunek | Przykład |
|---|---|---|
| `{{ wyrażenie }}` | klasa → widok (tekst) | `<p>{{ cena * ilosc }}</p>` |
| `[właściwość]="wyr"` | klasa → widok (atrybut/właściwość) | `<img [src]="adres">`, `[disabled]="!ok"`, `[class.aktywny]="wybrany"`, `[style.color]="kolor"` |
| `(zdarzenie)="metoda()"` | widok → klasa | `(click)="zapisz()"`, `(input)="szukaj($event)"`, `(keyup.enter)="dodaj()"` |
| `[(ngModel)]="pole"` | dwukierunkowe | `<input [(ngModel)]="imie">` (wymaga `FormsModule`) |

`$event` — obiekt zdarzenia, np. `(input)="tekst = $any($event.target).value"`.

## Sterowanie w szablonie

Nowa składnia (Angular 17+):

```html
@if (produkty.length > 0) {
  <ul>
    @for (p of produkty; track p.id) {
      <li [class.promocja]="p.promocja">{{ p.nazwa }} – {{ p.cena | currency:'PLN' }}</li>
    } @empty {
      <li>Brak produktów</li>
    }
  </ul>
} @else {
  <p>Ładowanie...</p>
}
```

Starsza składnia (dyrektywy strukturalne), wciąż bardzo częsta w materiałach:

```html
<ul *ngIf="produkty.length > 0; else pusto">
  <li *ngFor="let p of produkty; let i = index">{{ i + 1 }}. {{ p.nazwa }}</li>
</ul>
<ng-template #pusto><p>Brak produktów</p></ng-template>
```

**Potoki (pipes)** formatują wartości w szablonie: `{{ data | date:'dd.MM.yyyy' }}`, `{{ tekst | uppercase }}`, `{{ cena | currency:'PLN' }}`, `{{ 0.25 | percent }}`, `{{ obiekt | json }}`.

## Komunikacja między komponentami

```typescript
import { Component, EventEmitter, Input, Output } from "@angular/core";

@Component({
  selector: "app-zadanie",
  standalone: true,
  template: `
    <span>{{ tekst }}</span>
    <button (click)="usun.emit(id)">Usuń</button>`,
})
export class ZadanieComponent {
  @Input() tekst = "";                       // dane od rodzica (jak props)
  @Input() id = 0;
  @Output() usun = new EventEmitter<number>(); // zdarzenie do rodzica
}
```

```html
<!-- rodzic -->
<app-zadanie *ngFor="let z of zadania" [id]="z.id" [tekst]="z.tekst" (usun)="usunZadanie($event)"></app-zadanie>
```

Nowsze wersje: funkcje `input()` i `output()` oraz **sygnały** (`signal()`, `computed()`) do stanu reaktywnego.

## Serwisy, wstrzykiwanie zależności, HttpClient

```typescript
import { Injectable, inject } from "@angular/core";
import { HttpClient } from "@angular/common/http";
import { Observable } from "rxjs";

export interface Produkt { id: number; nazwa: string; cena: number; }

@Injectable({ providedIn: "root" })          // jeden obiekt na całą aplikację
export class ProduktyService {
  private http = inject(HttpClient);
  pobierz(): Observable<Produkt[]> {
    return this.http.get<Produkt[]>("/api/produkty");
  }
}

// w komponencie
export class ListaComponent implements OnInit {
  produkty: Produkt[] = [];
  private serwis = inject(ProduktyService);
  ngOnInit(): void {                         // hook cyklu życia — po utworzeniu
    this.serwis.pobierz().subscribe({
      next: (d) => (this.produkty = d),
      error: () => alert("Błąd pobierania"),
    });
  }
}
```

`HttpClient` zwraca **Observable** (biblioteka RxJS) — strumień, na który trzeba się **zasubskrybować** (`subscribe`) albo użyć potoku `| async` w szablonie. W `app.config.ts`: `provideHttpClient()`.

## Routing

```typescript
// app.routes.ts
export const routes: Routes = [
  { path: "", component: StartComponent },
  { path: "produkty/:id", component: ProduktComponent },
  { path: "**", component: NieZnalezionoComponent },
];
```

```html
<a routerLink="/produkty/5" routerLinkActive="aktywny">Produkt</a>
<router-outlet></router-outlet>
```

## Formularze i walidacja

- **szablonowe** (`ngModel`, atrybuty `required`, `minlength`, `#pole="ngModel"`, `pole.invalid && pole.touched`),
- **reaktywne** (`FormGroup`, `FormControl`, `Validators.required`, `Validators.email`) — logika w klasie, łatwiejsze testowanie.

```html
<input name="email" [(ngModel)]="email" required email #e="ngModel" />
@if (e.invalid && e.touched) { <p class="blad">Podaj poprawny e-mail</p> }
```

## Angular a React — najważniejsze różnice

| | Angular | React |
|---|---|---|
| Rodzaj | pełny **framework** (router, HTTP, formularze, testy w zestawie) | **biblioteka** widoku (router, HTTP — osobne pakiety) |
| Język | **TypeScript** (obowiązkowo) | JavaScript lub TypeScript |
| Uruchomienie | `ng serve`, port **4200** | `npm start`, port **3000** (CRA) / `npm run dev` 5173 (Vite) |
| Komponent | klasa + dekorator `@Component` + szablon HTML | funkcja zwracająca JSX |
| Szablon | HTML z dyrektywami (`@if`, `*ngFor`) | JSX (`&&`, `?:`, `map`) |
| Stan | pola klasy / sygnały, zwykłe przypisanie | `useState`, zmiana przez `setX` |
| Dwukierunkowe wiązanie | `[(ngModel)]` | ręcznie: `value` + `onChange` |
| Dane do dziecka | `@Input()` | props |
| Zdarzenie do rodzica | `@Output()` + `EventEmitter` | funkcja w props |
| Klasa CSS | `class`, `[class.x]` | `className` |
| HTTP | `HttpClient` (Observable) | `fetch` / axios (Promise) |
| Wstrzykiwanie zależności | wbudowane | brak (kontekst, biblioteki) |

## Na egzaminie

- `ng new nazwa`, **`ng serve` → port 4200**, `ng g c nazwa` — nowy komponent.
- Komponent: `@Component({ selector, templateUrl, styleUrl })` + klasa.
- Wiązania: `{{ }}`, `[właściwość]`, `(zdarzenie)`, `[(ngModel)]`.
- Pętla i warunek: `@for` / `@if` (lub `*ngFor` / `*ngIf`).
- Rodzic → dziecko `@Input()`, dziecko → rodzic `@Output()`.

## Sprawdź się

1. Na jakim porcie domyślnie działa serwer deweloperski Angulara, a na jakim Reacta (Create React App)?
2. Jak w szablonie Angulara wywołać metodę `zapisz()` po kliknięciu przycisku?
3. Jaki zapis zapewnia dwukierunkowe wiązanie pola tekstowego z polem klasy `nazwisko`?
4. Zapisz pętlę wyświetlającą elementy tablicy `uczniowie` (pole `imie`) jako `li` w starej składni dyrektyw.
5. Czym różni się `[disabled]="x"` od `disabled="x"`?

**Odpowiedzi:** 1. Angular — 4200, React (CRA) — 3000. 2. `<button (click)="zapisz()">`. 3. `<input [(ngModel)]="nazwisko">` (z zaimportowanym `FormsModule`). 4. `<li *ngFor="let u of uczniowie">{{ u.imie }}</li>`. 5. `[disabled]="x"` wiąże właściwość z wartością wyrażenia `x` z klasy; `disabled="x"` to zwykły atrybut z tekstem „x” (zawsze wyłączony).
