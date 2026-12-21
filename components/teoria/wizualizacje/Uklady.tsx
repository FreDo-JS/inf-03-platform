"use client";

import { useState, type CSSProperties, type ReactNode } from "react";
import { Kod, Ramka, Suwak, Wybor } from "./wspolne";

const BARWY = ["#2de2c1", "#38bdf8", "#a78bfa", "#fbbf24", "#fb7185", "#86efac"];

/** kolorowy prostokąt udający kontrolkę */
function K({ i, children, style }: { i: number; children: ReactNode; style?: CSSProperties }) {
  return (
    <div className="flex min-w-0 items-center justify-center overflow-hidden rounded px-1.5 py-1 text-center text-[11px] font-semibold leading-tight text-bg" style={{ background: BARWY[i % BARWY.length], ...style }}>
      {children}
    </div>
  );
}

type Uklad = { nazwa: string; kod: string[]; opis: string; tresc: ReactNode };

const WPF: Record<string, Uklad> = {
  grid: {
    nazwa: "Grid",
    kod: ["Wiersze: Auto, *, 40", "Kolumny: 2*, *"],
    opis: "Siatka. Auto dopasowuje się do treści, * bierze resztę miejsca, a 40 zostaje stałe. Zwęź okno: kolumny dalej dzielą się 2 do 1.",
    tresc: (
      <div className="grid h-full gap-1" style={{ gridTemplateRows: "auto minmax(0,1fr) 40px", gridTemplateColumns: "2fr 1fr" }}>
        <K i={0} style={{ gridColumn: "span 2" }}>Lista uczniów (Auto)</K>
        <K i={1}>ListBox (2*)</K>
        <K i={2}>przyciski (*)</K>
        <K i={3} style={{ gridColumn: "span 2" }}>pasek stanu (40)</K>
      </div>
    ),
  },
  stack: {
    nazwa: "StackPanel",
    kod: ['<StackPanel Orientation="Vertical">'],
    opis: "Jeden element pod drugim. Orientation=\"Horizontal\" ustawia je obok siebie. Co się nie zmieści, zostaje ucięte.",
    tresc: <div className="flex h-full flex-col gap-1">{["Login", "Hasło", "Zaloguj", "Anuluj"].map((t, i) => <K key={t} i={i} style={{ height: 30, flex: "none" }}>{t}</K>)}</div>,
  },
  wrap: {
    nazwa: "WrapPanel",
    kod: ["<WrapPanel>"],
    opis: "Elementy idą w rzędzie, a gdy brakuje miejsca, przechodzą do następnego. Zwęź okno i patrz.",
    tresc: <div className="flex h-full flex-wrap content-start gap-1">{[1, 2, 3, 4, 5, 6].map((n) => <K key={n} i={n - 1} style={{ width: 76, height: 34 }}>Przycisk {n}</K>)}</div>,
  },
  dock: {
    nazwa: "DockPanel",
    kod: ['DockPanel.Dock="Top" / "Bottom" / "Left"'],
    opis: "Elementy przyklejają się do krawędzi w kolejności zapisu. Ostatni wypełnia to, co zostało.",
    tresc: (
      <div className="flex h-full flex-col gap-1">
        <K i={0}>menu (Top)</K>
        <div className="order-last"><K i={3}>pasek stanu (Bottom)</K></div>
        <div className="flex min-h-0 flex-1 gap-1">
          <K i={1} style={{ width: 70, flex: "none" }}>Left</K>
          <K i={2} style={{ flex: 1 }}>ostatni: reszta miejsca</K>
        </div>
      </div>
    ),
  },
  canvas: {
    nazwa: "Canvas",
    kod: ['Canvas.Left="20" Canvas.Top="15"'],
    opis: "Każdy element ma stałe współrzędne. Przy zwężaniu okna nic się nie przesuwa, więc część może zniknąć.",
    tresc: (
      <div className="relative h-full overflow-hidden">
        <K i={0} style={{ position: "absolute", left: 20, top: 15, width: 80, height: 30 }}>20, 15</K>
        <K i={1} style={{ position: "absolute", left: 70, top: 75, width: 80, height: 30 }}>70, 75</K>
        <K i={2} style={{ position: "absolute", left: 175, top: 45, width: 80, height: 30 }}>175, 45</K>
      </div>
    ),
  },
  uniform: {
    nazwa: "UniformGrid",
    kod: ['<UniformGrid Rows="4" Columns="3">'],
    opis: "Wszystkie komórki są równe. Idealny do klawiatury kalkulatora.",
    tresc: <div className="grid h-full grid-cols-3 grid-rows-4 gap-1">{[..."789456123C0="].map((t, i) => <K key={t} i={/\d/.test(t) ? 1 : 3} style={{ order: i }}>{t}</K>)}</div>,
  },
};

export function UkladyWpf({ opis }: { opis: string }) {
  const [id, setId] = useState("grid");
  const [szer, setSzer] = useState(100);
  const u = WPF[id]!;
  return (
    <Ramka tytul="Wypróbuj: panele WPF" opis={opis}>
      <Wybor mono etykieta="Panel" opcje={Object.entries(WPF).map(([k, v]) => ({ id: k, nazwa: v.nazwa }))} wartosc={id} onZmiana={setId} />
      <Suwak nazwa="Szerokość okna" wartosc={szer} min={50} max={100} pokaz={`${szer}%`} onZmiana={setSzer} />
      <div className="mx-auto max-w-md">
        <div className="overflow-hidden rounded-lg border border-line bg-bg" style={{ width: `${szer}%` }}>
          <div className="flex items-center justify-between border-b border-line bg-panel2 px-2.5 py-1 text-[11px] text-muted">
            <span>MainWindow</span>
            <span aria-hidden>– ☐ ✕</span>
          </div>
          <div className="p-2" style={{ height: 176 }}>{u.tresc}</div>
        </div>
      </div>
      <Kod linie={u.kod} />
      <div className="min-h-[4.75rem] rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug" aria-live="polite">{u.opis}</div>
    </Ramka>
  );
}

const MAUI: Record<string, Uklad> = {
  stos: {
    nazwa: "VerticalStackLayout",
    kod: ['<VerticalStackLayout Spacing="10">'],
    opis: "Jeden element pod drugim. W środku na dole jest HorizontalStackLayout, czyli dwa przyciski obok siebie.",
    tresc: (
      <div className="flex h-full flex-col gap-2">
        <K i={0}>Logowanie</K>
        <K i={1}>Login</K>
        <K i={1}>Hasło</K>
        <div className="flex justify-end gap-2"><K i={3}>Anuluj</K><K i={2}>Zaloguj</K></div>
      </div>
    ),
  },
  grid: {
    nazwa: "Grid",
    kod: ['RowDefinitions="Auto, *, 60"', 'ColumnDefinitions="*, 2*"'],
    opis: "Siatka. Środkowy wiersz (*) zabiera całą wolną wysokość, a druga kolumna (2*) jest dwa razy szersza od pierwszej.",
    tresc: (
      <div className="grid h-full gap-1.5" style={{ gridTemplateRows: "auto minmax(0,1fr) 40px", gridTemplateColumns: "1fr 2fr" }}>
        <K i={0} style={{ gridColumn: "span 2" }}>Nagłówek (Auto)</K>
        <K i={1}>lista (*)</K>
        <K i={2}>zdjęcie (2*)</K>
        <K i={3} style={{ gridColumn: "span 2" }}>Zapisz (60)</K>
      </div>
    ),
  },
  absolute: {
    nazwa: "AbsoluteLayout",
    kod: ['LayoutBounds="0,0,1,0.3"  (All)', 'LayoutBounds="0.95,0.95,60,60"'],
    opis: "Pozycje liczone względem rodzica: baner ma zawsze 30% wysokości, a okrągły przycisk trzyma się rogu, także po obrocie telefonu.",
    tresc: (
      <div className="relative h-full">
        <K i={1} style={{ position: "absolute", inset: "0 0 auto 0", height: "30%" }}>baner: 30% wysokości</K>
        <K i={3} style={{ position: "absolute", left: "95%", top: "95%", transform: "translate(-95%, -95%)", width: 40, height: 40, borderRadius: 20, fontSize: 18 }}>+</K>
      </div>
    ),
  },
  flex: {
    nazwa: "FlexLayout",
    kod: ['<FlexLayout Wrap="Wrap"', '            JustifyContent="SpaceAround">'],
    opis: "Kafelki zawijają się jak w CSS Flexbox. Obróć telefon: w poziomie mieści się ich więcej w rzędzie.",
    tresc: <div className="flex h-full flex-wrap content-start justify-around gap-1.5">{[1, 2, 3, 4].map((n) => <K key={n} i={n - 1} style={{ width: 62, height: 50 }}>Kafelek {n}</K>)}</div>,
  },
};

export function UkladyMaui({ opis }: { opis: string }) {
  const [id, setId] = useState("stos");
  const [poziomo, setPoziomo] = useState(false);
  const u = MAUI[id]!;
  return (
    <Ramka tytul="Wypróbuj: układy MAUI na ekranie telefonu" opis={opis}>
      <Wybor mono etykieta="Układ" opcje={Object.entries(MAUI).map(([k, v]) => ({ id: k, nazwa: v.nazwa }))} wartosc={id} onZmiana={setId} />
      <Wybor
        etykieta="Ustawienie telefonu"
        opcje={[{ id: "pion", nazwa: "pionowo" }, { id: "poziom", nazwa: "poziomo" }]}
        wartosc={poziomo ? "poziom" : "pion"}
        onZmiana={(x) => setPoziomo(x === "poziom")}
      />
      <div className="flex items-center justify-center" style={{ height: 270 }}>
        <div
          className="max-w-full rounded-[1.4rem] border-4 border-[#3a4b59] bg-bg p-2.5 transition-all duration-500 motion-reduce:transition-none"
          style={poziomo ? { width: 290, height: 180 } : { width: 176, height: 262 }}
        >
          {u.tresc}
        </div>
      </div>
      <Kod linie={u.kod} />
      <div className="min-h-[4.75rem] rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug" aria-live="polite">{u.opis}</div>
    </Ramka>
  );
}
