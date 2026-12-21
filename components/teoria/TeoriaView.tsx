"use client";

import { useCallback, useMemo, useState } from "react";
import { BookOpen } from "lucide-react";
import { TheoryModal } from "@/components/roadmap/TheoryModal";
import type { CategoryRow, SubtopicRow } from "@/types/db";
import type { Trafienie } from "@/lib/teoria/szukaj";
import { DiagnosticLauncher } from "./DiagnosticLauncher";
import { SzukajTeorii } from "./SzukajTeorii";

type Props = {
  categories: CategoryRow[];
  subtopics: Pick<SubtopicRow, "id" | "category_id" | "position" | "title">[];
  noteIds: string[];
  /** zapytanie z adresu, np. /teoria?szukaj=join */
  szukaj: string;
};

/**
 * Zakładka Teoria: karta testu diagnostycznego INF.03 (sam test otwiera się w nowej karcie,
 * /teoria/test), pod nią wszystkie notatki z teorią pogrupowane działami. Na górze wyszukiwarka
 * w treści notatek obu kwalifikacji; dopóki jest w niej zapytanie, wyniki zastępują resztę strony.
 */
export function TeoriaView({ categories, subtopics, noteIds, szukaj }: Props) {
  const [open, setOpen] = useState<{ id: string; title: string; szukane?: string; sekcja?: string } | null>(null);

  const notes = useMemo(() => new Set(noteIds), [noteIds]);
  const groups = useMemo(
    () =>
      categories
        .map((c) => ({
          ...c,
          items: subtopics
            .filter((s) => s.category_id === c.id && notes.has(s.id))
            .sort((a, b) => a.position - b.position),
        }))
        .filter((g) => g.items.length > 0),
    [categories, subtopics, notes],
  );

  const closeTheory = useCallback(() => setOpen(null), []);
  const otworzTrafienie = useCallback(
    (t: Trafienie, szukane: string) => setOpen({ id: t.id, title: t.tytul, szukane, sekcja: t.sekcja }),
    [],
  );
  // awaryjnie, gdy serwer nie odda treści: szukamy w samych tytułach
  const tytuly = useMemo(
    () =>
      groups.flatMap((g) =>
        g.items.map((s) => ({ id: s.id, tytul: s.title, dzial: g.title, kwalifikacja: g.qualification, tresc: "" })),
      ),
    [groups],
  );

  return (
    <div className="space-y-8">
      <div className="max-w-3xl">
        <h1 className="page-title">Teoria</h1>
        <p className="mt-2 text-sm leading-relaxed text-muted">
          Sprawdź, co już umiesz z INF.03, i powtórz to, co wyjdzie słabiej.
          Notatki są te same co na mapie nauki.
        </p>
      </div>

      <SzukajTeorii poczatkowe={szukaj} tytuly={tytuly} onOtworz={otworzTrafienie}>
        <DiagnosticLauncher />

        {groups.length > 0 && (
          <section aria-labelledby="notatki" className="space-y-4">
            <h2
              id="notatki"
              className="flex items-center gap-2 text-lg font-semibold"
            >
              <BookOpen size={18} className="text-accent" aria-hidden /> Notatki
              INF.03
            </h2>
            <div className="grid gap-4 lg:grid-cols-2">
              {groups.map((g) => (
                <div key={g.id} className="card p-4">
                  <p className="font-medium">{g.title}</p>
                  <ul className="mt-3 flex flex-wrap gap-1.5">
                    {g.items.map((s) => (
                      <li key={s.id}>
                        <button
                          type="button"
                          className="chip hover:border-accent/50 hover:text-fg"
                          onClick={() => setOpen({ id: s.id, title: s.title })}
                        >
                          {s.title}
                        </button>
                      </li>
                    ))}
                  </ul>
                </div>
              ))}
            </div>
          </section>
        )}
      </SzukajTeorii>

      {open && (
        <TheoryModal
          subtopicId={open.id}
          title={open.title}
          onClose={closeTheory}
          szukane={open.szukane}
          sekcja={open.sekcja}
        />
      )}
    </div>
  );
}
