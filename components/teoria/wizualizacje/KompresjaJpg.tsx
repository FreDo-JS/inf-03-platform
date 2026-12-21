"use client";

import { useEffect, useRef, useState } from "react";
import { Ramka, Suwak } from "./wspolne";

const [S, W] = [160, 112];

/** mały obrazek z tym, co JPG psuje najbardziej: napis i ostre krawędzie, a obok łagodne niebo */
function rysuj(c: CanvasRenderingContext2D) {
  const niebo = c.createLinearGradient(0, 0, 0, W);
  niebo.addColorStop(0, "#2f80d8");
  niebo.addColorStop(1, "#ffd9a0");
  c.fillStyle = niebo;
  c.fillRect(0, 0, S, W);
  c.fillStyle = "#fff";
  c.fillRect(0, 0, S, 48);
  c.fillStyle = "#111";
  c.font = "bold 24px sans-serif";
  c.fillText("INF.03", 8, 32);
  c.fillStyle = "#e11d62";
  c.beginPath();
  c.arc(128, 25, 15, 0, 2 * Math.PI);
  c.fill();
  c.fillStyle = "#3f5a7a";
  c.beginPath();
  c.moveTo(0, W);
  c.lineTo(48, 66);
  c.lineTo(84, 98);
  c.lineTo(120, 72);
  c.lineTo(S, W);
  c.fill();
}
const naPlik = (p: HTMLCanvasElement, typ: string, jakosc?: number) => new Promise<Blob | null>((ok) => p.toBlob(ok, typ, jakosc));
const kb = (b: number | null) => (b === null ? "…" : `${(b / 1024).toFixed(1).replace(".", ",")} kB`);

export function KompresjaJpg({ opis }: { opis: string }) {
  const [jakosc, setJakosc] = useState(10);
  const [png, setPng] = useState<number | null>(null);
  const [jpg, setJpg] = useState<number | null>(null);
  const zrodlo = useRef<HTMLCanvasElement>(null);
  const wynik = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    const p = zrodlo.current;
    const c = p?.getContext("2d");
    if (!p || !c) return;
    rysuj(c);
    void naPlik(p, "image/png").then((b) => setPng(b?.size ?? null));
  }, []);

  // prawdziwy zapis do JPG w przeglądarce, nie udawany efekt
  useEffect(() => {
    let aktualne = true;
    void (async () => {
      if (!zrodlo.current) return;
      const plik = await naPlik(zrodlo.current, "image/jpeg", jakosc / 100);
      if (!plik) return;
      const obraz = await createImageBitmap(plik);
      if (!aktualne) return;
      wynik.current?.getContext("2d")?.drawImage(obraz, 0, 0);
      setJpg(plik.size);
    })().catch(() => {});
    return () => {
      aktualne = false;
    };
  }, [jakosc]);

  const uwaga =
    jakosc <= 30 ? "Wokół liter i koła widać brudne obwódki oraz kwadraty 8×8 pikseli. To artefakty." : jakosc < 75 ? "Niebo wygląda dobrze, ale przy literach dalej widać lekki brud." : "Różnicy prawie nie widać. Dla zdjęć wystarcza jakość 75–85%.";
  return (
    <Ramka tytul="Wypróbuj: co robi suwak jakości JPG" opis={opis}>
      <Suwak nazwa="Jakość JPG" wartosc={jakosc} min={1} max={100} pokaz={`${jakosc}%`} onZmiana={setJakosc} />
      <div className="grid gap-3 text-center text-xs sm:grid-cols-2">
        {(
          [
            ["PNG (bezstratny)", png, zrodlo],
            [`JPG, jakość ${jakosc}%`, jpg, wynik],
          ] as const
        ).map(([nazwa, rozmiar, ref], i) => (
          <div key={i}>
            <canvas ref={ref} width={S} height={W} className="block w-full rounded-lg border border-line" style={{ imageRendering: "pixelated" }} />
            <div className="mt-1.5">
              <strong>{nazwa}</strong> <span className="text-muted">plik: {kb(rozmiar)}</span>
            </div>
          </div>
        ))}
      </div>
      <div className="min-h-[4.75rem] sm:min-h-[3.6rem] rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug" aria-live="polite">
        {uwaga}
      </div>
    </Ramka>
  );
}
