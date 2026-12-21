"use client";

import { useMniejRuchu, KOLOR, Ramka, Sterowanie, useOdtwarzacz } from "./wspolne";

type Id = "pb" | "plan" | "sb" | "sprint" | "przyrost" | "review" | "retro";
const PUDELKA: { id: Id; x: number; y: number; linie: [string, string?] }[] = [
  { id: "pb", x: 4, y: 6, linie: ["Product", "Backlog"] },
  { id: "plan", x: 118, y: 6, linie: ["Planning", "do 8 h"] },
  { id: "sb", x: 232, y: 6, linie: ["Sprint", "Backlog"] },
  { id: "przyrost", x: 232, y: 226, linie: ["Przyrost", "gotowa wersja"] },
  { id: "review", x: 118, y: 226, linie: ["Review", "do 4 h"] },
  { id: "retro", x: 4, y: 226, linie: ["Retro", "do 3 h"] },
];
const KROKI: { id: Id | null; opis: string }[] = [
  { id: null, opis: "Jeden sprint krok po kroku. Niebieskie pola to artefakty, fioletowe to spotkania." },
  { id: "pb", opis: "Product Backlog: lista wszystkiego, co może trafić do produktu. Układa ją Product Owner." },
  { id: "plan", opis: "Sprint Planning: zespół ustala cel sprintu i wybiera, co zrobi." },
  { id: "sb", opis: "Sprint Backlog: wybrane zadania i plan ich wykonania. Należy do Developerów." },
  { id: "sprint", opis: "Sprint trwa od 1 do 4 tygodni. Codziennie jest Daily Scrum, najwyżej 15 minut." },
  { id: "przyrost", opis: "Przyrost: działająca, przetestowana wersja, zgodna z Definition of Done." },
  { id: "review", opis: "Sprint Review: pokaz dla klienta i zebranie opinii o produkcie." },
  { id: "retro", opis: "Retrospektywa: zespół rozmawia o tym, jak pracował i co poprawić." },
  { id: "pb", opis: "Od razu zaczyna się następny sprint, z backlogiem poprawionym po opiniach." },
];
const ARTEFAKTY: Id[] = ["pb", "sb", "przyrost"];

export function CyklScruma({ opis }: { opis: string }) {
  const o = useOdtwarzacz(KROKI.length, 2900);
  const k = KROKI[o.krok]!;
  const mniejRuchu = useMniejRuchu();
  const sprint = k.id === "sprint";
  return (
    <Ramka tytul="Animacja: jeden sprint w Scrumie" opis={opis}>
      <svg viewBox="0 0 332 272" className="mx-auto block w-full max-w-md" aria-hidden>
        <defs>
          <marker id="scrum-grot" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="6" markerHeight="6" orient="auto">
            <path d="M0 0L8 4L0 8z" fill={KOLOR.blady} />
          </marker>
        </defs>
        <g fill="none" stroke={KOLOR.blady} strokeWidth="2" markerEnd="url(#scrum-grot)">
          <path d="M101 27H115" />
          <path d="M215 27H229" />
          <path d="M280 50C280 74 262 92 232 104" />
          <path d="M232 168C262 180 280 198 280 223" />
          <path d="M231 247H217" />
          <path d="M117 247H103" />
          <path d="M52 225V51" />
        </g>
        <text x="60" y="134" fontSize="11" fill={KOLOR.blady}>
          <tspan x="60">następny</tspan>
          <tspan x="60" dy="14">sprint</tspan>
        </text>
        <circle cx="180" cy="137" r="58" fill={sprint ? "#1c2f3a" : "#0d151c"} stroke={sprint ? KOLOR.zolty : KOLOR.zielony} strokeWidth="3" className="transition-colors duration-300" />
        <text x="180" y="122" textAnchor="middle" fontSize="15" fontWeight="700" fill={KOLOR.tekst}>SPRINT</text>
        <text x="180" y="138" textAnchor="middle" fontSize="11" fill={KOLOR.blady}>1–4 tygodnie</text>
        <text x="180" y="163" textAnchor="middle" fontSize="11" fontWeight="700" fill={KOLOR.fiolet}>Daily: 15 min</text>
        <g>
          {sprint && !mniejRuchu && <animateTransform attributeName="transform" type="rotate" from="0 180 137" to="360 180 137" dur="2.6s" repeatCount="indefinite" />}
          <circle cx="180" cy="79" r="8" fill={KOLOR.fiolet} stroke={KOLOR.tlo} strokeWidth="2" />
        </g>
        {PUDELKA.map((p) => {
          const tak = p.id === k.id;
          const kolor = ARTEFAKTY.includes(p.id) ? KOLOR.niebieski : KOLOR.fiolet;
          return (
            <g key={p.id}>
              <rect x={p.x} y={p.y} width="96" height="42" rx="9" fill={tak ? KOLOR.zolty : "#131e28"} stroke={tak ? KOLOR.zolty : kolor} strokeWidth="2" className="transition-colors duration-300" />
              <text x={p.x + 48} y={p.y + 18} textAnchor="middle" fontSize="13" fontWeight="700" fill={tak ? KOLOR.tlo : KOLOR.tekst}>{p.linie[0]}</text>
              <text x={p.x + 48} y={p.y + 33} textAnchor="middle" fontSize="11" fontWeight={ARTEFAKTY.includes(p.id) && p.id !== "przyrost" ? 700 : 400} fill={tak ? KOLOR.tlo : p.id === "pb" || p.id === "sb" ? KOLOR.tekst : KOLOR.blady}>{p.linie[1]}</text>
            </g>
          );
        })}
      </svg>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}
