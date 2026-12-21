"use client";

import { useEffect, useRef, useState } from "react";
import { Ramka } from "./wspolne";

// To samo logo dwa razy: raz zamienione na 120 × 120 pikseli (canvas), raz opisane kształtami (SVG).
const PX = 120;
const KSZTALTY = [
  { d: "M50 6a44 44 0 1 0 0 88a44 44 0 1 0 0-88z", fill: "#2de2c1" },
  { d: "M28 30H72V43H57V76H43V43H28z", fill: "#0d151c" },
  { d: "M66 58L88 20L84 62z", fill: "#a78bfa" },
] as const;
// punkt, w który celuje powiększenie (czubek i krawędź koła)
const FX = 86;
const FY = 23;

export function RasterWektor({ opis }: { opis: string }) {
  const [zoom, setZoom] = useState(1);
  const plotno = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    const c = plotno.current?.getContext("2d");
    if (!c) return;
    c.setTransform(PX / 100, 0, 0, PX / 100, 0, 0);
    c.clearRect(0, 0, 100, 100);
    for (const k of KSZTALTY) {
      c.fillStyle = k.fill;
      c.fill(new Path2D(k.d));
    }
  }, []);

  const okno = "relative aspect-square w-full max-w-[15rem] mx-auto overflow-hidden rounded-lg border border-line bg-bg";
  return (
    <Ramka tytul="Wypróbuj: powiększ to samo logo" opis={opis}>
      <label className="flex items-center gap-3 text-xs">
        <span className="shrink-0 text-muted">Powiększenie</span>
        <input
          type="range"
          min={1}
          max={12}
          step={0.5}
          value={zoom}
          onChange={(e) => setZoom(Number(e.target.value))}
          className="min-w-0 flex-1 accent-[#2de2c1]"
        />
        <span className="w-12 text-right font-mono tabular-nums">{String(zoom).replace(".", ",")}×</span>
      </label>
      <div className="grid grid-cols-2 gap-3">
        <div>
          <div className={okno}>
            <canvas
              ref={plotno}
              width={PX}
              height={PX}
              className="block h-full w-full"
              style={{ imageRendering: "pixelated", transformOrigin: `${FX}% ${FY}%`, transform: `scale(${zoom})` }}
            />
          </div>
          <div className="mt-1.5 text-center text-xs">
            <strong>Raster</strong> <span className="text-muted">(PNG, JPG): widać piksele</span>
          </div>
        </div>
        <div>
          <div className={okno}>
            <svg
              aria-hidden
              className="block h-full w-full"
              viewBox={`${FX * (1 - 1 / zoom)} ${FY * (1 - 1 / zoom)} ${100 / zoom} ${100 / zoom}`}
            >
              {KSZTALTY.map((k) => (
                <path key={k.d} d={k.d} fill={k.fill} />
              ))}
            </svg>
          </div>
          <div className="mt-1.5 text-center text-xs">
            <strong>Wektor</strong> <span className="text-muted">(SVG): krawędź zawsze ostra</span>
          </div>
        </div>
      </div>
    </Ramka>
  );
}
