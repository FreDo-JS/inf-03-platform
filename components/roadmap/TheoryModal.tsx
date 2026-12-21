"use client";

import { useEffect, useRef, useState } from "react";
import ReactMarkdown from "react-markdown";
import type { Options as MarkdownOptions } from "react-markdown";
import remarkGfm from "remark-gfm";
import { Portal } from "@/components/shell/Portal";
import { getBrowserSupabase } from "@/lib/supabase/client";
import { safeLinkUrl } from "@/lib/validation";
import { idWizualizacji } from "@/lib/teoria/wizualizacje";
import { Wizualizacja } from "@/components/teoria/wizualizacje";
import { usePodswietlenie } from "@/lib/hooks/usePodswietlenie";
import { BookOpen, ChevronDown, ChevronUp, X } from "lucide-react";

type Props = {
  subtopicId: string;
  title: string;
  onClose: () => void;
  /** otwarte z wyszukiwarki: podkreśl te słowa i przewiń do podanej sekcji */
  szukane?: string;
  sekcja?: string;
};

/**
 * Teoria podtematu w oknie nad mapą. Treść pobieramy dopiero po kliknięciu —
 * mapa ładuje tylko listę podtematów, które mają notatkę.
 * Markdown bez rehype-raw: surowy HTML z notatki się nie wyrenderuje, a linki
 * przechodzą przez safeLinkUrl (tylko http/https).
 */
export function TheoryModal({ subtopicId, title, onClose, szukane, sekcja }: Props) {
  const [content, setContent] = useState<string | null>(null);
  const [error, setError] = useState(false);
  const closeRef = useRef<HTMLButtonElement>(null);
  const trescRef = useRef<HTMLDivElement>(null);
  const znalezione = usePodswietlenie(trescRef, content === null ? null : (szukane ?? null), sekcja);

  useEffect(() => {
    let cancelled = false;
    void (async () => {
      const { data, error: dbError } = await getBrowserSupabase()
        .from("subtopic_notes")
        .select("content_md")
        .eq("subtopic_id", subtopicId)
        .maybeSingle();
      if (cancelled) return;
      if (dbError || !data) setError(true);
      else setContent(data.content_md);
    })();
    return () => {
      cancelled = true;
    };
  }, [subtopicId]);

  useEffect(() => {
    closeRef.current?.focus();
    // Faza przechwytywania na window: Escape zamyka tylko to okno, a nie leżące
    // pod nim okno działu (ono nasłuchuje na document, czyli później).
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.stopPropagation();
        onClose();
      }
    };
    window.addEventListener("keydown", onKey, true);
    return () => window.removeEventListener("keydown", onKey, true);
  }, [onClose]);

  return (
    <Portal>
      <div
        className="fixed inset-0 z-50 flex items-end justify-center bg-black/70 backdrop-blur-sm sm:items-center sm:p-4"
        onClick={onClose}
      >
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby="theory-title"
          className="card flex max-h-[92vh] w-full max-w-3xl flex-col rounded-b-none shadow-card sm:rounded-xl"
          onClick={(e) => e.stopPropagation()}
        >
          <div className="flex items-start justify-between gap-4 border-b border-white/[0.06] p-5 sm:px-6">
            <div className="min-w-0">
              <p className="eyebrow flex items-center gap-1.5">
                <BookOpen size={13} aria-hidden /> teoria
              </p>
              <h2 id="theory-title" className="mt-1.5 text-xl font-bold leading-snug tracking-tight">
                {title}
              </h2>
            </div>
            <button ref={closeRef} type="button" onClick={onClose} className="btn-ghost btn-sm shrink-0" aria-label="Zamknij teorię">
              <X size={16} aria-hidden />
            </button>
          </div>

          {szukane && znalezione.ile > 0 && (
            <div className="flex items-center gap-2 border-b border-white/[0.06] px-5 py-2 text-xs text-muted sm:px-6">
              <span className="min-w-0 flex-1 truncate">
                Szukane: <strong className="font-semibold text-fg">{szukane}</strong>
              </span>
              <span className="shrink-0 tabular-nums" aria-live="polite">
                {znalezione.nr + 1} z {znalezione.ile}
              </span>
              <button type="button" className="btn-ghost btn-sm" onClick={() => znalezione.idz(-1)} aria-label="Poprzednie miejsce">
                <ChevronUp size={14} aria-hidden />
              </button>
              <button type="button" className="btn-ghost btn-sm" onClick={() => znalezione.idz(1)} aria-label="Następne miejsce">
                <ChevronDown size={14} aria-hidden />
              </button>
            </div>
          )}

          <div ref={trescRef} className="min-h-0 flex-1 overflow-y-auto px-5 pb-6 sm:px-6">
            {error ? (
              <p className="pt-5 text-sm text-muted">Nie udało się wczytać teorii. Spróbuj ponownie za chwilę.</p>
            ) : content === null ? (
              <p className="pt-5 text-sm text-muted">Wczytywanie…</p>
            ) : (
              <TheoryMarkdown content={content} />
            )}
          </div>
        </div>
      </div>
    </Portal>
  );
}

/**
 * Kolorowanie składni (highlight.js przez rehype-highlight, kolory TokyoNight
 * w globals.css). Ładowane leniwie, żeby nie obciążać mapy nauki — do czasu
 * wczytania kod wyświetla się bez kolorów. Wynik to drzewo elementów Reacta
 * (span z klasami), nie surowy HTML, więc nic nie omija zabezpieczeń Markdownu.
 * Bloki bez języka zostają bez kolorów (detect: false), a języki spoza
 * zestawu highlight.js wymieniamy w plainText, żeby nie sypały ostrzeżeniami.
 */
type PluggableList = NonNullable<MarkdownOptions["rehypePlugins"]>;
let highlightPlugins: PluggableList | null = null;

function useHighlightPlugins(): PluggableList {
  const [plugins, setPlugins] = useState<PluggableList>(highlightPlugins ?? []);
  useEffect(() => {
    if (highlightPlugins) return;
    let cancelled = false;
    void import("rehype-highlight")
      .then((m) => {
        highlightPlugins = [[m.default, { detect: false, plainText: ["text", "txt", "http", "gherkin"] }]];
        if (!cancelled) setPlugins(highlightPlugins);
      })
      .catch(() => {
        // brak kolorów to nie błąd — treść jest czytelna i bez nich
      });
    return () => {
      cancelled = true;
    };
  }, []);
  return plugins;
}

// Poza komponentem, żeby ponowne odrysowanie okna nie zaczynało animacji od nowa.
const KOMPONENTY_MD: NonNullable<MarkdownOptions["components"]> = {
  a: ({ href, children }) => {
    const safe = safeLinkUrl(href);
    if (!safe) return <span>{children}</span>;
    return (
      <a href={safe} target="_blank" rel="noopener noreferrer nofollow">
        {children}
      </a>
    );
  },
  // zwykłych obrazków nie ładujemy; znany znacznik zamienia się na wbudowany rysunek
  img: ({ src, alt }) => {
    const id = idWizualizacji(src);
    return id ? <Wizualizacja id={id} opis={alt ?? ""} /> : null;
  },
  // znacznik rysunku stoi sam w akapicie, a <figure> nie może leżeć w <p>
  p: ({ node, children }) => {
    const [pierwszy, ...reszta] = node?.children ?? [];
    const sam = reszta.length === 0 && pierwszy?.type === "element" && pierwszy.tagName === "img";
    return sam ? <>{children}</> : <p>{children}</p>;
  },
  // szerokie tabele przewijają się w poziomie, zamiast rozpychać okno na telefonie
  table: ({ children }) => (
    <div className="overflow-x-auto">
      <table>{children}</table>
    </div>
  ),
};

/**
 * Treść teorii: Markdown bez surowego HTML-a, linki tylko http/https, bez obrazków z zewnątrz.
 * Wyjątek to znaczniki `![opis](#wizualizacja-…)`: pokazują animację lub rysunek wbudowany w aplikację.
 */
export function TheoryMarkdown({ content }: { content: string }) {
  const rehypePlugins = useHighlightPlugins();
  return (
    <div className="prose-inf03 prose-teoria">
      <ReactMarkdown
        remarkPlugins={[remarkGfm]}
        rehypePlugins={rehypePlugins}
        components={KOMPONENTY_MD}
      >
        {content}
      </ReactMarkdown>
    </div>
  );
}
