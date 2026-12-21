"use client";

import { kontrast } from "@/lib/teoria/kroki";
import { KOLOR, Ramka } from "./wspolne";

function Kola({ tlo, barwy, mieszanie, podpisy, srodek }: {
  tlo: string;
  barwy: [string, string, string];
  mieszanie: "screen" | "multiply";
  podpisy: { x: number; y: number; t: string }[];
  srodek: string;
}) {
  return (
    <svg viewBox="0 0 200 190" className="block w-full" role="img" aria-label={podpisy.map((p) => p.t).join(", ") + `, w środku ${srodek}`}>
      <g style={{ isolation: "isolate" }}>
        <rect width="200" height="190" rx="10" fill={tlo} />
        {[
          [100, 68],
          [72, 116],
          [128, 116],
        ].map(([cx, cy], i) => (
          <circle key={i} cx={cx} cy={cy} r="52" fill={barwy[i]} style={{ mixBlendMode: mieszanie }} />
        ))}
      </g>
      {podpisy.map((p) => (
        // biały tekst z czarnym obrysem jest czytelny na każdej z tych barw
        <text key={p.t} x={p.x} y={p.y} textAnchor="middle" fontSize="10.5" fontWeight="700" fill="#fff" stroke="#000" strokeWidth="3" strokeLinejoin="round" paintOrder="stroke">
          {p.t}
        </text>
      ))}
    </svg>
  );
}

export function BarwyRgbCmyk({ opis }: { opis: string }) {
  return (
    <Ramka tytul="Rysunek: mieszanie światła i farby" opis={opis}>
      <div className="grid gap-4 sm:grid-cols-2">
        <div>
          <div className="mb-1.5 font-semibold">RGB: światło na ekranie</div>
          <Kola
            tlo="#000000"
            barwy={["#ff0000", "#00ff00", "#0000ff"]}
            mieszanie="screen"
            srodek="biały"
            podpisy={[
              { x: 100, y: 42, t: "czerwony" },
              { x: 47, y: 138, t: "zielony" },
              { x: 153, y: 138, t: "niebieski" },
              { x: 71, y: 88, t: "żółty" },
              { x: 130, y: 88, t: "magenta" },
              { x: 100, y: 145, t: "cyjan" },
              { x: 100, y: 104, t: "biały" },
            ]}
          />
          <div className="mt-1.5 text-xs text-muted">Addytywne: dodajesz światło, więc robi się jaśniej. Bez światła zostaje czerń.</div>
        </div>
        <div>
          <div className="mb-1.5 font-semibold">CMYK: farba na papierze</div>
          <Kola
            tlo="#ffffff"
            barwy={["#00ffff", "#ff00ff", "#ffff00"]}
            mieszanie="multiply"
            srodek="czarny"
            podpisy={[
              { x: 100, y: 42, t: "cyjan" },
              { x: 47, y: 138, t: "magenta" },
              { x: 153, y: 138, t: "żółty" },
              { x: 70, y: 88, t: "niebieski" },
              { x: 130, y: 88, t: "zielony" },
              { x: 100, y: 145, t: "czerwony" },
              { x: 100, y: 104, t: "czarny" },
            ]}
          />
          <div className="mt-1.5 text-xs text-muted">
            Subtraktywne: farba zabiera światło, więc robi się ciemniej. Prawdziwe farby dają brudny brąz, dlatego dochodzi czarna (K).
          </div>
        </div>
      </div>
    </Ramka>
  );
}

const HARMONIE = [
  { nazwa: "Monochromatyczna", opis: "jeden odcień, różne jasności", katy: [210] },
  { nazwa: "Analogiczna", opis: "sąsiedzi na kole", katy: [210, 180, 150] },
  { nazwa: "Dopełniająca", opis: "naprzeciw siebie", katy: [210, 30] },
  { nazwa: "Triada", opis: "co 120°", katy: [210, 330, 90] },
] as const;

const punkt = (kat: number, r: number): [number, number] => {
  const a = ((kat - 90) * Math.PI) / 180;
  // zaokrąglenie: ten sam zapis na serwerze i w przeglądarce
  return [Math.round((60 + r * Math.cos(a)) * 100) / 100, Math.round((60 + r * Math.sin(a)) * 100) / 100];
};

export function KoloBarw({ opis }: { opis: string }) {
  return (
    <Ramka tytul="Rysunek: harmonie na kole barw" opis={opis}>
      <div className="grid grid-cols-2 gap-4 sm:grid-cols-4">
        {HARMONIE.map((h) => {
          const probki =
            h.katy.length === 1 ? [30, 45, 60, 75].map((l) => `hsl(210 85% ${l}%)`) : h.katy.map((k) => `hsl(${k} 85% 50%)`);
          return (
            <div key={h.nazwa} className="text-center">
              <svg viewBox="0 0 120 120" className="mx-auto block w-full max-w-[9rem]" aria-hidden>
                {Array.from({ length: 12 }, (_, i) => {
                  const kat = i * 30;
                  const wybrany = (h.katy as readonly number[]).includes(kat);
                  const [a, b] = [kat - 15, kat + 15];
                  const r = wybrany ? 58 : 50;
                  const [x1, y1] = punkt(a, r);
                  const [x2, y2] = punkt(b, r);
                  const [x3, y3] = punkt(b, 28);
                  const [x4, y4] = punkt(a, 28);
                  return (
                    <path
                      key={kat}
                      d={`M${x1} ${y1} A${r} ${r} 0 0 1 ${x2} ${y2} L${x3} ${y3} A28 28 0 0 0 ${x4} ${y4} Z`}
                      fill={`hsl(${kat} 85% 50%)`}
                      opacity={wybrany ? 1 : 0.28}
                    />
                  );
                })}
                {h.katy.length > 1 && (
                  <polygon points={h.katy.map((k) => punkt(k, 26).join(",")).join(" ")} fill="none" stroke={KOLOR.tekst} strokeWidth="1.5" />
                )}
                <circle cx="60" cy="60" r="2" fill={KOLOR.tekst} />
              </svg>
              <div className="mx-auto mt-1.5 flex h-4 max-w-[9rem] overflow-hidden rounded" aria-hidden>
                {probki.map((p) => (
                  <span key={p} className="flex-1" style={{ background: p }} />
                ))}
              </div>
              <div className="mt-1.5 text-xs font-semibold">{h.nazwa}</div>
              <div className="text-xs text-muted">{h.opis}</div>
            </div>
          );
        })}
      </div>
    </Ramka>
  );
}

const PROBKI = [
  { tlo: "#ffffff", tekst: "#1f2937" },
  { tlo: "#ffffff", tekst: "#6b7280" },
  { tlo: "#ffffff", tekst: "#9ca3af" },
  { tlo: "#9ca3af", tekst: "#6b7280" },
  { tlo: "#1565c0", tekst: "#ffffff" },
  { tlo: "#ff8f00", tekst: "#ffffff" },
] as const;

export function KontrastTekstu({ opis }: { opis: string }) {
  return (
    <Ramka tytul="Rysunek: jak wygląda dobry i zły kontrast" opis={opis}>
      <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-3">
        {PROBKI.map((p) => {
          // w dół do jednego miejsca, żeby 4,49 nie wyglądało na zaliczone 4,5
          const k = Math.floor(kontrast(p.tlo, p.tekst) * 10) / 10;
          const ok = k >= 4.5;
          return (
            <div key={p.tlo + p.tekst} className="overflow-hidden rounded-lg border border-line">
              <div className="px-3 py-3 text-sm" style={{ background: p.tlo, color: p.tekst }}>
                Czy łatwo to przeczytać?
              </div>
              <div className="px-3 py-1.5 text-xs">
                <strong className="font-mono">{String(k).replace(".", ",")} : 1</strong>{" "}
                <span className={ok ? "text-accent" : "text-danger"}>{ok ? "✓ przechodzi AA" : "✗ za mało"}</span>
              </div>
            </div>
          );
        })}
      </div>
    </Ramka>
  );
}
