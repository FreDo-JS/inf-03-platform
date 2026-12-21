"use client";

import { useEffect, useRef, useState } from "react";
import { Eye, EyeOff } from "lucide-react";
import { Ramka, Suwak, Wybor } from "./wspolne";

const TRYBY = [
  { id: "normal", nazwa: "Normalny" },
  { id: "multiply", nazwa: "Pomnóż" },
  { id: "screen", nazwa: "Ekran" },
  { id: "overlay", nazwa: "Nakładka" },
  { id: "difference", nazwa: "Różnica" },
] as const;
const KOLORY = [
  { id: "#000000", nazwa: "czarny" },
  { id: "#ffffff", nazwa: "biały" },
  { id: "#ff8a00", nazwa: "pomarańczowy" },
] as const;

function Krajobraz() {
  return (
    <svg viewBox="0 0 320 180" className="block h-full w-full" preserveAspectRatio="xMidYMid slice" aria-hidden>
      <defs>
        <linearGradient id="warstwy-niebo" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#2f80d8" />
          <stop offset="1" stopColor="#ffd9a0" />
        </linearGradient>
      </defs>
      <rect width="320" height="180" fill="url(#warstwy-niebo)" />
      <circle cx="248" cy="58" r="20" fill="#fff3c4" />
      <path d="M0 128L70 52L128 112L182 66L250 128L320 88V180H0z" fill="#51688a" />
      <path d="M70 52L52 72L68 68L80 74L89 72z" fill="#fff" />
      <path d="M0 140C80 118 180 160 320 126V180H0z" fill="#3f8f4f" />
    </svg>
  );
}

type Nazwa = "Napis" | "Pasek" | "Zdjęcie";

export function Warstwy({ opis }: { opis: string }) {
  const [widac, setWidac] = useState<Record<Nazwa, boolean>>({ Napis: true, Pasek: true, Zdjęcie: true });
  const [krycie, setKrycie] = useState(50);
  const [tryb, setTryb] = useState<(typeof TRYBY)[number]["id"]>("normal");
  const [kolor, setKolor] = useState<(typeof KOLORY)[number]["id"]>("#000000");
  const napis = <span className="text-[clamp(1rem,5.5vw,1.6rem)] font-bold text-white">Wakacje w górach</span>;

  return (
    <Ramka tytul="Wypróbuj: warstwy, krycie i tryby mieszania" opis={opis}>
      <div className="grid gap-4 sm:grid-cols-[1.5fr_1fr]">
        <div className="relative aspect-video overflow-hidden rounded-lg border border-line" style={{ isolation: "isolate", ...SZACHOWNICA }}>
          {widac.Zdjęcie && <div className="absolute inset-0"><Krajobraz /></div>}
          {widac.Pasek && <div className="absolute inset-x-0 bottom-[14%] h-[34%]" style={{ background: kolor, opacity: krycie / 100, mixBlendMode: tryb }} />}
          {widac.Napis && <div className="absolute inset-x-0 bottom-[14%] flex h-[34%] items-center justify-center">{napis}</div>}
        </div>
        <div className="space-y-1.5 text-xs">
          <div className="text-muted">Okno warstw (góra listy jest na wierzchu)</div>
          {(["Napis", "Pasek", "Zdjęcie"] as const).map((w) => (
            <button
              key={w}
              type="button"
              aria-pressed={widac[w]}
              aria-label={`Warstwa ${w}: ${widac[w] ? "widoczna" : "ukryta"}`}
              onClick={() => setWidac({ ...widac, [w]: !widac[w] })}
              className="flex w-full items-center gap-2.5 rounded-lg border border-line bg-bg/60 px-2 py-1.5 text-left transition-colors hover:border-white/20 focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/60"
            >
              {widac[w] ? <Eye size={16} className="text-accent" aria-hidden /> : <EyeOff size={16} className="text-muted" aria-hidden />}
              <span className="flex h-7 w-12 shrink-0 items-center justify-center overflow-hidden rounded border border-line" style={SZACHOWNICA}>
                {w === "Zdjęcie" && <Krajobraz />}
                {w === "Pasek" && <span className="h-2.5 w-full" style={{ background: kolor, opacity: krycie / 100 }} />}
                {w === "Napis" && <strong className="text-bg">T</strong>}
              </span>
              <span className={widac[w] ? "" : "text-muted line-through"}>{w}</span>
            </button>
          ))}
        </div>
      </div>
      <Suwak nazwa="Krycie paska" wartosc={krycie} min={0} max={100} pokaz={`${krycie}%`} onZmiana={setKrycie} />
      <div className="grid gap-2.5 text-xs">
        <div>
          <div className="mb-1 text-muted">Tryb mieszania paska:</div>
          <Wybor etykieta="Tryb mieszania" opcje={TRYBY} wartosc={tryb} onZmiana={setTryb} />
        </div>
        <div>
          <div className="mb-1 text-muted">Kolor paska:</div>
          <Wybor etykieta="Kolor paska" opcje={KOLORY} wartosc={kolor} onZmiana={setKolor} />
        </div>
      </div>
      <div className="text-xs leading-snug text-muted">
        Sprawdź: <strong className="text-fg">Pomnóż</strong> z białym i <strong className="text-fg">Ekran</strong> z czarnym. W obu przypadkach pasek znika.
      </div>
    </Ramka>
  );
}

const SZACHOWNICA = { background: "repeating-conic-gradient(#b9c0c7 0 25%, #f1f3f5 0 50%) 0 0 / 16px 16px" } as const;

// --- przezroczystość w formatach -------------------------------------------------------------

const FORMATY = [
  { id: "png", nazwa: "PNG / WebP" },
  { id: "gif", nazwa: "GIF" },
  { id: "jpg", nazwa: "JPG" },
] as const;
const TLA = [
  { id: "szachownica", nazwa: "w GIMP-ie (szachownica)" },
  { id: "kolor", nazwa: "na kolorowej stronie" },
  { id: "biale", nazwa: "na białej stronie" },
] as const;
const PX = 72;

export function Przezroczystosc({ opis }: { opis: string }) {
  const [format, setFormat] = useState<(typeof FORMATY)[number]["id"]>("png");
  const [tlo, setTlo] = useState<(typeof TLA)[number]["id"]>("szachownica");
  const plotno = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    const c = plotno.current?.getContext("2d", { willReadFrequently: true });
    if (!c) return;
    c.clearRect(0, 0, PX, PX);
    c.shadowColor = "rgba(0,0,0,0.75)";
    c.shadowBlur = 9;
    c.shadowOffsetY = 4;
    c.fillStyle = "#e11d62";
    c.beginPath();
    c.arc(PX / 2, PX / 2 - 3, 23, 0, 2 * Math.PI);
    c.fill();
    c.shadowColor = "transparent";
    c.fillStyle = "#fff";
    c.font = "bold 24px sans-serif";
    c.textAlign = "center";
    c.fillText("T", PX / 2, PX / 2 + 6);
    const obraz = c.getImageData(0, 0, PX, PX);
    const d = obraz.data;
    for (let i = 0; i < d.length; i += 4) {
      const a = d[i + 3]! / 255;
      if (format === "gif") d[i + 3] = a >= 0.5 ? 255 : 0; // tylko „tak” albo „nie”
      if (format === "jpg") {
        for (const j of [0, 1, 2]) d[i + j] = d[i + j]! * a + 255 * (1 - a); // brak alfy: podkład z białego
        d[i + 3] = 255;
      }
    }
    c.putImageData(obraz, 0, 0);
  }, [format]);

  const wynik = {
    png: "Każdy piksel ma 256 poziomów krycia, więc cień i krawędzie są miękkie na każdym tle.",
    gif: "Piksel jest widoczny albo nie. Krawędź robi się postrzępiona, a miękki cień zamienia się w twardą plamę.",
    jpg: "Nie ma kanału alfa. Przezroczyste miejsca zostały wypełnione na biało i widać prostokąt.",
  }[format];
  return (
    <Ramka tytul="Wypróbuj: to samo logo w trzech formatach" opis={opis}>
      <Wybor etykieta="Format pliku" opcje={FORMATY} wartosc={format} onZmiana={setFormat} />
      <Wybor etykieta="Tło" opcje={TLA} wartosc={tlo} onZmiana={setTlo} />
      <div
        className="flex h-52 items-center justify-center rounded-lg border border-line transition-colors"
        style={tlo === "szachownica" ? SZACHOWNICA : { background: tlo === "kolor" ? "#ffb703" : "#fff" }}
      >
        <canvas ref={plotno} width={PX} height={PX} className="h-44 w-44" style={{ imageRendering: "pixelated" }} />
      </div>
      <div className="min-h-[4.75rem] sm:min-h-[3.6rem] rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug" aria-live="polite">
        {wynik}
      </div>
    </Ramka>
  );
}
