"use client";

import { Fragment, useCallback, useMemo, useState } from "react";
import { PageViewModal } from "@/components/practical/PageViewModal";
import { parseInline, parseSheetBoard, pointsLabel, type SheetBlock, type SheetBoard } from "@/lib/practical/sheet";
import type { ProjectFile } from "@/types/practical";
import { Info, MonitorPlay } from "lucide-react";

type Props = {
  text: string;
  title?: string;
  summary?: string;
  /** zrzuty gotowej strony (pliki „widok…” z zadania) — włączają przycisk „Pokaż stronę” */
  pageViews?: ProjectFile[];
};

/**
 * Arkusz zadania. Domyślnie tekst preformatowany: spacje, wcięcia, puste linie
 * i myślniki wyświetlają się dokładnie tak, jak wpisał je nauczyciel
 * (ta sama czcionka mono co w polu edycji); pre-wrap łamie tylko linie dłuższe
 * niż panel. Arkusz zaczynający się od `[arkusz-egzaminacyjny]` wyświetla się
 * jako plansza z kartami i punktami (zob. lib/practical/sheet.ts).
 * W obu trybach treść trafia do Reacta jako zwykły tekst, więc nie da się w niej
 * wstrzyknąć HTML-a ani skryptu.
 */
export function TaskSheet({ text, title, summary, pageViews = [] }: Props) {
  const board = useMemo(() => parseSheetBoard(text), [text]);
  const [open, setOpen] = useState(false);
  const close = useCallback(() => setOpen(false), []);

  const button = pageViews.length > 0 && (
    <button type="button" className="btn-primary btn-sm shrink-0" onClick={() => setOpen(true)}>
      <MonitorPlay size={15} aria-hidden /> Pokaż stronę
    </button>
  );

  return (
    <div className="h-full overflow-y-auto">
      {board ? (
        <Board board={board} title={title} summary={summary} button={button} />
      ) : (
        <div className="p-4 sm:p-5">
          {title && <h1 className="mb-1 font-mono text-xl font-bold text-fg">{title}</h1>}
          {summary && <p className="mb-4 text-sm text-muted">{summary}</p>}
          {button && <div className="mb-4">{button}</div>}
          <pre className="whitespace-pre-wrap break-words font-mono text-sm leading-relaxed text-fg">{text}</pre>
        </div>
      )}
      {open && <PageViewModal images={pageViews} onClose={close} />}
    </div>
  );
}

function Board({ board, title, summary, button }: { board: SheetBoard; title?: string; summary?: string; button: React.ReactNode }) {
  return (
    <div>
      {/* przycisk i liczba punktów zostają pod ręką podczas przewijania */}
      <div className="sticky top-0 z-10 flex flex-wrap items-center justify-between gap-2 border-b border-white/[0.07] bg-panel/95 px-4 py-2.5 backdrop-blur sm:px-5">
        <p className="text-sm text-muted">
          Do zdobycia: <strong className="text-fg">{pointsLabel(board.points)}</strong>
        </p>
        {button}
      </div>

      <div className="space-y-5 p-4 sm:p-5">
        <header>
          {board.badges.length > 0 && (
            <div className="mb-2.5 flex flex-wrap gap-1.5">
              {board.badges.map((b) => (
                <span key={b} className="chip">
                  {b}
                </span>
              ))}
            </div>
          )}
          {title && <h1 className="text-2xl font-bold leading-snug tracking-tight text-fg">{title}</h1>}
          {summary && <p className="mt-1.5 text-[0.95rem] leading-relaxed text-muted">{summary}</p>}
        </header>

        {board.sections.map((s, i) => (
          <section key={i} className="overflow-hidden rounded-xl border border-line bg-panel/70">
            {s.title && (
              <div className="flex items-center justify-between gap-3 border-b border-line bg-panel2/80 px-4 py-3">
                <h2 className="text-base font-bold text-fg">{s.title}</h2>
                {s.points > 0 && (
                  <span className="shrink-0 rounded-full bg-accent/10 px-2.5 py-0.5 text-xs font-semibold text-accent">
                    {pointsLabel(s.points)}
                  </span>
                )}
              </div>
            )}
            <div className="py-2">
              {s.blocks.map((b, j) => (
                <Block key={j} block={b} />
              ))}
            </div>
          </section>
        ))}
      </div>
    </div>
  );
}

function Block({ block }: { block: SheetBlock }) {
  switch (block.kind) {
    case "group":
      return <h3 className="px-4 pb-1 pt-4 text-sm font-semibold text-accent first:pt-2">{block.text}</h3>;
    case "item":
      return (
        <div className="flex items-start gap-3 px-4 py-2 text-[0.95rem] leading-relaxed text-fg transition hover:bg-white/[0.025]">
          {block.id ? (
            <span className="mt-0.5 w-10 shrink-0 rounded-md border border-line bg-bg/60 py-0.5 text-center font-mono text-xs font-semibold text-accent">
              {block.id}
            </span>
          ) : (
            <span className="mt-[0.7em] h-1.5 w-1.5 shrink-0 rounded-full bg-muted" aria-hidden />
          )}
          <span className="min-w-0 flex-1 break-words">
            <Inline text={block.text} />
          </span>
          {block.id && <span className="mt-0.5 shrink-0 text-xs text-muted">1 pkt</span>}
        </div>
      );
    case "note":
      return (
        <div className="mx-4 my-2 flex items-start gap-2.5 rounded-lg border border-accent2/25 bg-accent2/5 px-3 py-2.5 text-sm leading-relaxed text-fg">
          <Info size={16} className="mt-0.5 shrink-0 text-accent2" aria-hidden />
          <span className="min-w-0 break-words">
            <Inline text={block.text} />
          </span>
        </div>
      );
    case "layout":
      return (
        <div className="mx-4 my-3 space-y-1.5 rounded-lg border border-line bg-bg/50 p-2.5" role="img" aria-label={`Szkic układu: ${block.rows.map((r) => r.join(" obok ").replaceAll(" / ", " nad ")).join(", niżej ")}`}>
          {block.rows.map((row, i) => (
            <div key={i} className="flex gap-1.5">
              {/* „a / b” = dwa bloki jeden pod drugim w tej samej kolumnie */}
              {row.map((cell, j) => (
                <div key={j} className="flex flex-1 flex-col gap-1.5">
                  {cell.split(" / ").map((part) => (
                    <div
                      key={part}
                      className={`flex flex-1 items-center justify-center rounded-md border border-dashed border-muted/40 bg-panel2/60 px-2 text-center text-sm text-muted ${row.length > 1 && part === cell ? "min-h-24" : "min-h-10"}`}
                    >
                      {part}
                    </div>
                  ))}
                </div>
              ))}
            </div>
          ))}
        </div>
      );
    case "code":
      return (
        <pre className="mx-4 my-2 whitespace-pre-wrap break-words rounded-lg border border-line bg-bg/60 px-3 py-2.5 font-mono text-[0.82rem] leading-relaxed text-fg">
          {block.text}
        </pre>
      );
    case "text":
      return (
        <p className="px-4 py-1.5 text-[0.95rem] leading-relaxed text-fg">
          <Inline text={block.text} />
        </p>
      );
  }
}

function Inline({ text }: { text: string }) {
  return parseInline(text).map((p, i) => {
    if (p.kind === "code")
      return (
        <code key={i} className="rounded bg-white/[0.07] px-1.5 py-0.5 font-mono text-[0.86em] text-fg">
          {p.text}
        </code>
      );
    if (p.kind === "bold") return <strong key={i}>{p.text}</strong>;
    return <Fragment key={i}>{p.text}</Fragment>;
  });
}
