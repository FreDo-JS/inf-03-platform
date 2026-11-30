"use client";

/**
 * Arkusz zadania jako tekst preformatowany: spacje, wcięcia, puste linie
 * i myślniki wyświetlają się dokładnie tak, jak wpisał je nauczyciel
 * (ta sama czcionka mono co w polu edycji). Treść trafia do Reacta jako
 * zwykły tekst, więc nie da się w niej wstrzyknąć HTML-a ani skryptu.
 * pre-wrap łamie tylko linie dłuższe niż panel, nie zmienia układu.
 */
export function TaskSheet({ text, title, summary }: { text: string; title?: string; summary?: string }) {
  return (
    <div className="h-full overflow-y-auto p-4 sm:p-5">
      {title && <h1 className="mb-1 font-mono text-xl font-bold text-fg">{title}</h1>}
      {summary && <p className="mb-4 text-sm text-muted">{summary}</p>}
      <pre className="whitespace-pre-wrap break-words font-mono text-sm leading-relaxed text-fg">{text}</pre>
    </div>
  );
}
