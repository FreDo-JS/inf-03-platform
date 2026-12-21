"use client";

import { useState } from "react";
import { AKTYWACJE, KONCERT, liczbaPl, perceptron } from "@/lib/teoria/kroki2";
import { KOLOR, Ramka, Suwak, Wybor } from "./wspolne";

const PYTANIA = ["lubię zespół", "pogoda dobra", "idzie przyjaciel"];
const Y = [32, 92, 152];

export function Perceptron({ opis }: { opis: string }) {
  const [x, setX] = useState<number[]>([...KONCERT.x]);
  const [w, setW] = useState<number[]>([...KONCERT.w]);
  const [b, setB] = useState<number>(KONCERT.b);
  const { z, y } = perceptron(x, w, b);
  const ustaw = (t: number[], i: number, v: number) => t.map((s, j) => (j === i ? v : s));

  return (
    <Ramka tytul="Wypróbuj: perceptron decyduje, czy iść na koncert" opis={opis}>
      <div className="flex flex-wrap gap-1.5">
        {PYTANIA.map((p, i) => (
          <button
            key={p}
            type="button"
            aria-pressed={x[i] === 1}
            onClick={() => setX(ustaw(x, i, 1 - x[i]!))}
            className={`rounded-md border px-2.5 py-1.5 text-xs font-medium transition-colors focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/60 ${
              x[i] ? "border-accent/60 bg-accent/15 text-accent" : "border-line text-muted hover:border-white/20 hover:text-fg"
            }`}
          >
            {p}: {x[i] ? "tak" : "nie"}
          </button>
        ))}
      </div>
      <svg viewBox="0 0 330 184" className="mx-auto block w-full max-w-md" aria-hidden>
        {Y.map((yy, i) => (
          <g key={i} opacity={x[i] ? 1 : 0.4}>
            <line x1="40" y1={yy} x2="160" y2="92" stroke={w[i]! < 0 ? KOLOR.czerwony : KOLOR.zielony} strokeWidth={1 + Math.abs(w[i]!) * 9} />
            <circle cx="26" cy={yy} r="18" fill={x[i] ? KOLOR.zielony : KOLOR.szary} />
            <text x="26" y={yy + 5} textAnchor="middle" fontSize="15" fontWeight="700" fill={x[i] ? KOLOR.tlo : KOLOR.tekst}>{x[i]}</text>
          </g>
        ))}
        {Y.map((yy, i) => {
          const [tx, ty] = [92, yy + (92 - yy) * 0.45];
          return (
            <text key={i} x={tx} y={ty + 4} textAnchor="middle" fontSize="12" fontWeight="700" fill={KOLOR.tekst} stroke="#0d151c" strokeWidth="4" paintOrder="stroke">
              {liczbaPl(w[i]!)}
            </text>
          );
        })}
        <path d="M208 92H258" stroke={KOLOR.blady} strokeWidth="2" />
        <circle cx="178" cy="92" r="31" fill="#131e28" stroke={KOLOR.niebieski} strokeWidth="2" />
        <text x="178" y="87" textAnchor="middle" fontSize="11" fill={KOLOR.blady}>suma + b</text>
        <text x="178" y="105" textAnchor="middle" fontSize="15" fontWeight="700" fill={KOLOR.tekst}>{liczbaPl(z)}</text>
        <text x="178" y="142" textAnchor="middle" fontSize="12" fill={KOLOR.blady}>b = {liczbaPl(b)}</text>
        <rect x="246" y="62" width="78" height="60" rx="12" fill={y ? KOLOR.zielony : KOLOR.czerwony} className="transition-colors duration-300" />
        <text x="285" y="88" textAnchor="middle" fontSize="15" fontWeight="700" fill={KOLOR.tlo}>y = {y}</text>
        <text x="285" y="106" textAnchor="middle" fontSize="12" fontWeight="600" fill={KOLOR.tlo}>{y ? "idę" : "zostaję"}</text>
      </svg>
      <div className="rounded-lg border border-line bg-bg/60 px-3 py-2 font-mono text-xs leading-relaxed" aria-live="polite">
        z = {x.map((xi, i) => `${liczbaPl(w[i]!)}·${xi}`).join(" + ")} + ({liczbaPl(b)}) = <strong className="text-warn">{liczbaPl(z)}</strong>, a {liczbaPl(z)} {y ? "≥" : "<"} 0, więc y = {y}
      </div>
      <div className="grid gap-2 sm:grid-cols-2 sm:gap-x-6">
        {w.map((wi, i) => (
          <Suwak key={i} nazwa={`waga ${i + 1}`} wartosc={wi} min={-1} max={1} skok={0.1} pokaz={liczbaPl(wi)} onZmiana={(v) => setW(ustaw(w, i, v))} />
        ))}
        <Suwak nazwa="bias b" wartosc={b} min={-1} max={1} skok={0.1} pokaz={liczbaPl(b)} onZmiana={setB} />
      </div>
    </Ramka>
  );
}

const PX = (z: number) => 165 + z * 34;
export function FunkcjeAktywacji({ opis }: { opis: string }) {
  const [id, setId] = useState<(typeof AKTYWACJE)[number]["id"]>("progowa");
  const [z, setZ] = useState(1);
  const f = AKTYWACJE.find((a) => a.id === id)!.f;
  const [gora, dol] = id === "relu" ? [4.5, -1] : [1.25, -1.25];
  const PY = (v: number) => 10 + ((gora - v) / (gora - dol)) * 160;
  const punkty = Array.from({ length: 161 }, (_, i) => -4 + i * 0.05);
  // skok rysujemy jako dwie osobne kreski, bez ukośnego odcinka
  const linie = id === "progowa" ? [punkty.filter((p) => p < -0.001), punkty.filter((p) => p >= -0.001)] : [punkty];
  const podpis = {
    progowa: "Daje tylko 0 albo 1. Tak działa klasyczny perceptron.",
    sigmoidalna: "Zawsze między 0 a 1, więc wynik można czytać jak prawdopodobieństwo.",
    tanh: "Podobna do sigmoidalnej, ale od −1 do 1.",
    relu: "Ujemne zamienia na 0, dodatnie przepuszcza bez zmian. Najczęstsza w warstwach ukrytych.",
  }[id];
  return (
    <Ramka tytul="Wypróbuj: funkcje aktywacji" opis={opis}>
      <Wybor etykieta="Funkcja aktywacji" opcje={AKTYWACJE} wartosc={id} onZmiana={setId} />
      <svg viewBox="0 0 330 186" className="mx-auto block w-full max-w-md" aria-hidden>
        <path d={`M20 ${PY(0)}H310M165 10V170`} stroke={KOLOR.szary} strokeWidth="1.5" />
        {[-4, -2, 2, 4].map((v) => (
          <text key={v} x={PX(v)} y={PY(0) + 14} textAnchor="middle" fontSize="11" fill={KOLOR.blady}>{liczbaPl(v)}</text>
        ))}
        {(id === "relu" ? [2, 4] : id === "tanh" ? [-1, 1] : [1]).map((v) => (
          <g key={v}>
            <line x1="20" x2="310" y1={PY(v)} y2={PY(v)} stroke={KOLOR.linia} strokeDasharray="4 4" />
            <text x="160" y={PY(v) - 4} textAnchor="end" fontSize="11" fill={KOLOR.blady}>{liczbaPl(v)}</text>
          </g>
        ))}
        {linie.map((l, i) => (
          <polyline key={i} points={l.map((p) => `${PX(p).toFixed(1)},${PY(f(p)).toFixed(1)}`).join(" ")} fill="none" stroke={KOLOR.zielony} strokeWidth="3" strokeLinejoin="round" />
        ))}
        <line x1={PX(z)} x2={PX(z)} y1={PY(0)} y2={PY(f(z))} stroke={KOLOR.zolty} strokeWidth="2" strokeDasharray="3 3" />
        <circle cx={PX(z)} cy={PY(f(z))} r="6" fill={KOLOR.zolty} stroke={KOLOR.tlo} strokeWidth="2" />
      </svg>
      <Suwak nazwa="Suma z" wartosc={z} min={-4} max={4} skok={0.1} pokaz={liczbaPl(z)} onZmiana={setZ} />
      <div className="min-h-[4.75rem] sm:min-h-[3.6rem] rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug">
        f({liczbaPl(z)}) = <strong className="font-mono text-warn">{liczbaPl(f(z))}</strong>. {podpis}
      </div>
    </Ramka>
  );
}
