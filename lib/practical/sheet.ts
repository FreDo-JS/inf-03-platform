// Arkusz zadania jako plansza. Zwykły arkusz jest tekstem wyświetlanym 1:1;
// planszę włącza pierwsza linia `[arkusz-egzaminacyjny]`. Zapis jest celowo prosty
// i czytelny także jako goły tekst:
//
//   [arkusz-egzaminacyjny]
//   INF.03-03-26.06-SG | czerwiec 2026        ← plakietki nad tytułem
//   # Witryna internetowa                     ← część arkusza (osobna karta)
//   ## Panel lewy                             ← grupa wymagań
//   - **W1.** Zastosowany język witryny …     ← jedno wymaganie = 1 punkt
//   - zwykły punkt listy                      ← bez punktów
//   > Uwaga dla zdającego                     ← ramka z uwagą
//   ```uklad                                  ← szkic układu: wiersz | kolumny; „a / b” = jeden pod drugim
//   ```tekst                                  ← treść do przepisania (czcionka mono)
//
// Wynik to dane, które komponent wyświetla jako tekst Reacta — bez surowego HTML-a.

export const BOARD_MARKER = "[arkusz-egzaminacyjny]";

export type SheetBlock =
  | { kind: "group"; text: string }
  | { kind: "item"; id: string | null; text: string }
  | { kind: "note"; text: string }
  | { kind: "text"; text: string }
  | { kind: "layout"; rows: string[][] }
  | { kind: "code"; text: string };

export type SheetSection = { title: string | null; blocks: SheetBlock[]; points: number };
export type SheetBoard = { badges: string[]; sections: SheetSection[]; points: number };

export type InlinePart = { kind: "text" | "code" | "bold"; text: string };

const ITEM_RE = /^-\s+(?:\*\*([A-Za-z]{1,3}\d{1,3})\.\*\*\s+)?(.+)$/;

/** Rozbiera arkusz na planszę albo zwraca null, gdy to zwykły tekst. */
export function parseSheetBoard(text: string): SheetBoard | null {
  const lines = text.replace(/\r\n?/g, "\n").split("\n");
  if (lines[0]?.trim() !== BOARD_MARKER) return null;

  const badges: string[] = [];
  const sections: SheetSection[] = [];
  let section: SheetSection = { title: null, blocks: [], points: 0 };
  const push = (b: SheetBlock) => {
    section.blocks.push(b);
    if (b.kind === "item" && b.id) section.points += 1;
  };
  const closeSection = () => {
    if (section.title !== null || section.blocks.length > 0) sections.push(section);
  };

  let i = 1;
  if (lines[i]?.includes("|")) {
    badges.push(...(lines[i] ?? "").split("|").map((s) => s.trim()).filter(Boolean));
    i += 1;
  }

  // zwykły tekst w kolejnych liniach skleja się w jeden akapit
  let joinable = false;
  for (; i < lines.length; i += 1) {
    const raw = lines[i] ?? "";
    const line = raw.trim();
    if (!line) {
      joinable = false;
      continue;
    }
    const fence = line.match(/^```(\w*)$/);
    if (fence) {
      const body: string[] = [];
      for (i += 1; i < lines.length && (lines[i] ?? "").trim() !== "```"; i += 1) body.push(lines[i] ?? "");
      push(
        fence[1] === "uklad"
          ? { kind: "layout", rows: body.filter((r) => r.trim()).map((r) => r.split("|").map((c) => c.trim())) }
          : { kind: "code", text: body.join("\n") },
      );
      joinable = false;
      continue;
    }
    if (line.startsWith("# ")) {
      closeSection();
      section = { title: line.slice(2).trim(), blocks: [], points: 0 };
      joinable = false;
      continue;
    }
    if (line.startsWith("## ")) {
      push({ kind: "group", text: line.slice(3).trim() });
      joinable = false;
      continue;
    }
    if (line.startsWith("> ")) {
      push({ kind: "note", text: line.slice(2).trim() });
      joinable = false;
      continue;
    }
    const item = line.match(ITEM_RE);
    if (item) {
      push({ kind: "item", id: item[1] ?? null, text: item[2] ?? "" });
      joinable = false;
      continue;
    }
    const last = section.blocks[section.blocks.length - 1];
    if (joinable && last?.kind === "text") last.text += ` ${line}`;
    else push({ kind: "text", text: line });
    joinable = true;
  }
  closeSection();
  return { badges, sections, points: sections.reduce((sum, s) => sum + s.points, 0) };
}

/** `kod` i **pogrubienie** w wierszu; reszta zostaje zwykłym tekstem. */
export function parseInline(text: string): InlinePart[] {
  const out: InlinePart[] = [];
  let last = 0;
  for (const m of text.matchAll(/`([^`]+)`|\*\*([^*]+)\*\*/g)) {
    if (m.index > last) out.push({ kind: "text", text: text.slice(last, m.index) });
    out.push(m[1] !== undefined ? { kind: "code", text: m[1] } : { kind: "bold", text: m[2] ?? "" });
    last = m.index + m[0].length;
  }
  if (last < text.length) out.push({ kind: "text", text: text.slice(last) });
  return out;
}

/** 1 punkt, 2 punkty, 5 punktów, 22 punkty. */
export function pointsLabel(n: number): string {
  if (n === 1) return "1 punkt";
  const d = n % 10;
  const h = n % 100;
  return d >= 2 && d <= 4 && (h < 12 || h > 14) ? `${n} punkty` : `${n} punktów`;
}
