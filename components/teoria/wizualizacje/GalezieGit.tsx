"use client";

import { KOLOR, Ramka, Sterowanie, useOdtwarzacz } from "./wspolne";

// x, y commitów: main na górze, gałąź funkcji pod spodem
const MAIN = 46;
const FUN = 118;
const COMMITY = [
  { x: 28, y: MAIN, od: 0, rodzice: [] },
  { x: 78, y: MAIN, od: 0, rodzice: [0] },
  { x: 128, y: FUN, od: 2, rodzice: [1] },
  { x: 178, y: FUN, od: 3, rodzice: [2] },
  { x: 203, y: MAIN, od: 4, rodzice: [1] },
  { x: 228, y: FUN, od: 6, rodzice: [3] },
  { x: 290, y: MAIN, od: 7, rodzice: [4, 5] },
] as const;
const KROKI: { polecenie: string; opis: string; main: number; fun: number | null }[] = [
  { polecenie: "git switch main && git pull", opis: "Zaczynamy od aktualnej gałęzi main. Każda kropka to jeden commit.", main: 1, fun: null },
  { polecenie: "git switch -c feature/koszyk", opis: "Powstaje gałąź. Na razie to tylko druga etykieta na tym samym commicie.", main: 1, fun: 1 },
  { polecenie: 'git commit -m "Dodaj koszyk"', opis: "Commit trafia na gałąź funkcji. Main się nie zmienia i dalej działa.", main: 1, fun: 2 },
  { polecenie: 'git commit -m "Licz sumę koszyka"', opis: "Kolejny commit na gałęzi. Małe kroki łatwiej potem sprawdzić.", main: 1, fun: 3 },
  { polecenie: "(ktoś inny scala swoją gałąź)", opis: "W tym czasie do main trafia praca innej osoby. Gałęzie rosną obok siebie.", main: 4, fun: 3 },
  { polecenie: "git push -u origin feature/koszyk", opis: "Wysyłasz gałąź i otwierasz pull request, czyli prośbę o scalenie do main.", main: 4, fun: 3 },
  { polecenie: 'git commit -m "Poprawki po uwagach"', opis: "Code review i testy (CI). Poprawki to po prostu następne commity w tym samym pull requeście.", main: 4, fun: 5 },
  { polecenie: "Merge pull request", opis: "Scalenie: nowy commit w main ma dwóch rodziców i zawiera pracę z obu gałęzi.", main: 6, fun: 5 },
  { polecenie: "git branch -d feature/koszyk", opis: "Gałąź można usunąć. Znika tylko etykieta, commity zostają w historii.", main: 6, fun: null },
];

function Etykieta({ x, y, nazwa, kolor, widac }: { x: number; y: number; nazwa: string; kolor: string; widac: boolean }) {
  const szer = nazwa.length * 6.4 + 14;
  return (
    <g className="transition-all duration-700 ease-in-out motion-reduce:transition-none" style={{ transform: `translate(${x - szer / 2}px, ${y}px)`, opacity: widac ? 1 : 0 }}>
      <rect width={szer} height="19" rx="9.5" fill={kolor} />
      <text x={szer / 2} y="13.5" textAnchor="middle" fontSize="11" fontWeight="700" fill={KOLOR.tlo}>
        {nazwa}
      </text>
    </g>
  );
}

export function GalezieGit({ opis }: { opis: string }) {
  const o = useOdtwarzacz(KROKI.length, 2800);
  const k = KROKI[o.krok]!;
  const fun = COMMITY[k.fun ?? 5]!;
  const pr = o.krok === 5 || o.krok === 6;
  return (
    <Ramka tytul="Animacja: gałąź funkcji i pull request" opis={opis}>
      <div className="rounded-lg bg-[#1a1b26] px-3 py-2 font-mono text-xs">
        <span className="text-muted">$ </span>
        <span className="text-accent">{k.polecenie}</span>
      </div>
      <svg viewBox="0 0 330 160" className="mx-auto block w-full max-w-lg" aria-hidden>
        {COMMITY.flatMap((c, i) =>
          c.rodzice.map((r) => {
            const p = COMMITY[r]!;
            const kolor = c.y === FUN || p.y === FUN ? KOLOR.fiolet : KOLOR.zielony;
            return (
              <path
                key={`${r}-${i}`}
                d={`M${p.x} ${p.y}C${(p.x + c.x) / 2} ${p.y} ${(p.x + c.x) / 2} ${c.y} ${c.x} ${c.y}`}
                fill="none"
                stroke={kolor}
                strokeWidth="3"
                className="transition-opacity duration-500"
                style={{ opacity: o.krok >= c.od ? 1 : 0 }}
              />
            );
          }),
        )}
        {COMMITY.map((c, i) => (
          <circle
            key={i}
            cx={c.x}
            cy={c.y}
            r="9"
            fill={c.y === FUN ? KOLOR.fiolet : KOLOR.zielony}
            stroke={o.krok === c.od && c.od > 0 ? KOLOR.zolty : KOLOR.tlo}
            strokeWidth="3"
            className="transition-opacity duration-500"
            style={{ opacity: o.krok >= c.od ? 1 : 0 }}
          />
        ))}
        <Etykieta x={COMMITY[k.main]!.x} y={MAIN - 38} nazwa="main" kolor={KOLOR.zielony} widac />
        <Etykieta x={Math.max(58, fun.x)} y={fun.y + 18} nazwa="feature/koszyk" kolor={KOLOR.fiolet} widac={k.fun !== null} />
        <g className="transition-opacity duration-500" style={{ opacity: pr ? 1 : 0 }}>
          <path d="M240 105C262 92 272 74 280 60" fill="none" stroke={KOLOR.zolty} strokeWidth="2" strokeDasharray="5 5" />
          <text x="322" y="92" textAnchor="end" fontSize="11" fontWeight="700" fill={KOLOR.zolty}>pull</text>
          <text x="322" y="105" textAnchor="end" fontSize="11" fontWeight="700" fill={KOLOR.zolty}>request</text>
        </g>
      </svg>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}
