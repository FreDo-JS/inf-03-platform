"use client";

import { KOLOR, Ramka } from "./wspolne";

type Typ = "jeden" | "zero-jeden" | "jeden-wiele" | "zero-wiele";

/** Koniec linii w notacji kurzej stopki. (x, y) to krawędź encji, kier = 1: encja po prawej, −1: po lewej. */
function Koniec({ x, y, kier, typ }: { x: number; y: number; kier: 1 | -1; typ: Typ }) {
  const p = (d: number) => x - kier * d;
  const wiele = typ === "jeden-wiele" || typ === "zero-wiele";
  const zero = typ === "zero-jeden" || typ === "zero-wiele";
  const kreska = (d: number) => <path d={`M${p(d)} ${y - 9}V${y + 9}`} />;
  return (
    <g stroke={KOLOR.zolty} strokeWidth="2.5" fill="none" strokeLinecap="round">
      {wiele ? <path d={`M${p(17)} ${y}L${x} ${y - 11}M${p(17)} ${y}L${x} ${y + 11}M${p(17)} ${y}H${x}`} /> : kreska(9)}
      {zero ? <circle cx={p(wiele ? 24 : 20)} cy={y} r="6" fill={KOLOR.tlo} /> : kreska(wiele ? 23 : 16)}
    </g>
  );
}

const SYMBOLE: { typ: Typ; nazwa: string }[] = [
  { typ: "jeden", nazwa: "dokładnie jeden" },
  { typ: "zero-jeden", nazwa: "zero albo jeden" },
  { typ: "jeden-wiele", nazwa: "jeden lub więcej" },
  { typ: "zero-wiele", nazwa: "zero lub więcej" },
];

function Encja({ x, y, nazwa, pola }: { x: number; y: number; nazwa: string; pola: string[] }) {
  return (
    <g>
      <rect x={x} y={y} width="112" height={26 + pola.length * 18} rx="6" fill={KOLOR.tlo} stroke={KOLOR.niebieski} strokeWidth="2" />
      <text x={x + 56} y={y + 18} textAnchor="middle" fontSize="13" fontWeight="700" fill={KOLOR.niebieski}>
        {nazwa}
      </text>
      <path d={`M${x} ${y + 26}h112`} stroke={KOLOR.niebieski} />
      {pola.map((p, i) => (
        <text key={p} x={x + 9} y={y + 40 + i * 18} fontSize="11.5" fill={KOLOR.tekst} fontFamily="monospace">
          {p}
        </text>
      ))}
    </g>
  );
}

export function ErdSymbole({ opis }: { opis: string }) {
  return (
    <Ramka tytul="Rysunek: jak wyglądają symbole na diagramie" opis={opis}>
      <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-4">
        {SYMBOLE.map((s) => (
          <div key={s.typ} className="rounded-lg border border-line bg-bg/60 p-2 text-center">
            <svg viewBox="0 0 120 44" className="mx-auto block w-full max-w-[9rem]" aria-hidden>
              <path d="M4 22H84" stroke={KOLOR.blady} strokeWidth="2.5" />
              <rect x="84" y="4" width="32" height="36" rx="5" fill={KOLOR.tlo} stroke={KOLOR.niebieski} strokeWidth="2" />
              <Koniec x={84} y={22} kier={1} typ={s.typ} />
            </svg>
            <div className="text-xs">{s.nazwa}</div>
          </div>
        ))}
      </div>

      <div>
        <div className="mb-1.5 text-xs font-semibold">Kurza stopka: klient składa zamówienia (1:N)</div>
        <svg viewBox="0 6 360 72" className="mx-auto block w-full max-w-xl" aria-hidden>
          <path d="M116 49H244" stroke={KOLOR.blady} strokeWidth="2.5" />
          <Encja x={4} y={10} nazwa="Klient" pola={["PK id", "nazwa"]} />
          <Encja x={244} y={10} nazwa="Zamówienie" pola={["PK id", "FK klient_id"]} />
          <Koniec x={116} y={49} kier={-1} typ="jeden" />
          <Koniec x={244} y={49} kier={1} typ="zero-wiele" />
        </svg>
        <div className="text-xs leading-snug text-muted">
          Symbol przy <strong>Zamówieniu</strong>: jeden klient może mieć zero lub więcej zamówień. Symbol przy{" "}
          <strong>Kliencie</strong>: zamówienie należy do dokładnie jednego klienta.
        </div>
      </div>

      <div>
        <div className="mb-1.5 text-xs font-semibold">Ten sam związek w notacji Chena</div>
        <svg viewBox="0 0 360 124" className="mx-auto block w-full max-w-xl" aria-hidden>
          <g stroke={KOLOR.blady} strokeWidth="2" fill="none">
            <path d="M84 88H140M220 88H262M30 34L40 70M92 34L60 70M306 34V70" />
          </g>
          {[
            { x: 4, w: 80, t: "Klient" },
            { x: 262, w: 94, t: "Zamówienie" },
          ].map((e) => (
            <g key={e.t}>
              <rect x={e.x} y="70" width={e.w} height="36" rx="3" fill={KOLOR.tlo} stroke={KOLOR.niebieski} strokeWidth="2" />
              <text x={e.x + e.w / 2} y="93" textAnchor="middle" fontSize="13" fontWeight="700" fill={KOLOR.niebieski}>
                {e.t}
              </text>
            </g>
          ))}
          <path d="M180 62L222 88L180 114L138 88z" fill={KOLOR.tlo} stroke={KOLOR.zolty} strokeWidth="2" />
          <text x="180" y="92" textAnchor="middle" fontSize="12" fill={KOLOR.zolty}>
            składa
          </text>
          {[
            { x: 30, t: "id", klucz: true },
            { x: 92, t: "nazwa", klucz: false },
            { x: 306, t: "id", klucz: true },
          ].map((a, i) => (
            <g key={i}>
              <ellipse cx={a.x} cy="20" rx="27" ry="14" fill={KOLOR.tlo} stroke={KOLOR.fiolet} strokeWidth="2" />
              <text x={a.x} y="24" textAnchor="middle" fontSize="12" fill={KOLOR.tekst} textDecoration={a.klucz ? "underline" : undefined}>
                {a.t}
              </text>
            </g>
          ))}
          <text x="112" y="82" textAnchor="middle" fontSize="13" fontWeight="700" fill={KOLOR.tekst}>
            1
          </text>
          <text x="242" y="82" textAnchor="middle" fontSize="13" fontWeight="700" fill={KOLOR.tekst}>
            N
          </text>
        </svg>
        <div className="text-xs text-muted">Prostokąt to encja, owal to atrybut (klucz podkreślony), romb to związek.</div>
      </div>
    </Ramka>
  );
}
