"use client";

import { useState } from "react";
import { KOLOR, Ramka, Wybor } from "./wspolne";

const WARSTWY = [
  { nazwa: "margin 20px", x: 0, y: 0, w: 320, h: 196, fill: "rgba(251,191,36,.16)", stroke: KOLOR.zolty, dash: "6 4" },
  { nazwa: "border 5px", x: 34, y: 30, w: 252, h: 136, fill: "#7a3344", stroke: KOLOR.czerwony },
  { nazwa: "padding 10px", x: 56, y: 52, w: 208, h: 92, fill: "#14503f", stroke: KOLOR.zielony },
  { nazwa: "", x: 88, y: 76, w: 144, h: 44, fill: "#123c52", stroke: KOLOR.niebieski },
] as const;

export function ModelPudelkowy({ opis }: { opis: string }) {
  const [tryb, setTryb] = useState<"content-box" | "border-box">("content-box");
  const zwykly = tryb === "content-box";
  const [x1, x2] = zwykly ? [88, 232] : [34, 286];
  return (
    <Ramka tytul="Rysunek: z czego składa się pudełko" opis={opis}>
      <div>
        <div className="mb-1 font-mono text-xs text-muted">box-sizing:</div>
        <Wybor
          mono
          etykieta="box-sizing"
          opcje={[
            { id: "content-box", nazwa: "content-box (domyślnie)" },
            { id: "border-box", nazwa: "border-box" },
          ]}
          wartosc={tryb}
          onZmiana={setTryb}
        />
      </div>
      <svg viewBox="-2 -2 324 236" className="mx-auto block w-full max-w-lg" aria-hidden>
        {WARSTWY.map((w) => (
          <g key={w.x}>
            <rect x={w.x} y={w.y} width={w.w} height={w.h} rx="3" fill={w.fill} stroke={w.stroke} strokeWidth="1.5" strokeDasharray={"dash" in w ? w.dash : undefined} />
            <text x="160" y={w.y + (w.x === 0 ? 20 : 16)} textAnchor="middle" fontSize="13" fontWeight="700" fill={KOLOR.tekst} fontFamily="monospace">
              {w.nazwa}
            </text>
          </g>
        ))}
        <text x="160" y="96" textAnchor="middle" fontSize="13" fontWeight="700" fill={KOLOR.tekst}>
          treść
        </text>
        <text x="160" y="112" textAnchor="middle" fontSize="12" fill={KOLOR.tekst} fontFamily="monospace">
          {zwykly ? "200px" : "170px"}
        </text>
        <g stroke={KOLOR.tekst} strokeWidth="2" style={{ transition: "all .3s" }}>
          <path d={`M${x1} 212H${x2}M${x1} 206v12M${x2} 206v12`} />
          <path d={`M${x1} ${zwykly ? 120 : 166}V206M${x2} ${zwykly ? 120 : 166}V206`} strokeDasharray="3 4" strokeWidth="1" opacity=".6" />
        </g>
        <text x="160" y="231" textAnchor="middle" fontSize="13" fontWeight="700" fill={KOLOR.tekst} fontFamily="monospace">
          width: 200px
        </text>
      </svg>
      <div className="rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug" aria-live="polite">
        {zwykly ? (
          <>
            width to sama treść. Pudełko zajmuje <span className="font-mono">200 + 2·10 + 2·5 =</span>{" "}
            <strong className="text-accent">230 px</strong> i jeszcze po 20 px odstępu od sąsiadów.
          </>
        ) : (
          <>
            width obejmuje już padding i ramkę. Pudełko ma <strong className="text-accent">200 px</strong>, a na treść zostaje{" "}
            <span className="font-mono">200 − 2·10 − 2·5 = 170 px</span>.
          </>
        )}
      </div>
      <div className="text-xs text-muted">Grubości warstw są powiększone, żeby było je widać.</div>
    </Ramka>
  );
}
