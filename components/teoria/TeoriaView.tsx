"use client";

import { useCallback, useMemo, useState } from "react";
import { BookOpen } from "lucide-react";
import { TheoryModal } from "@/components/roadmap/TheoryModal";
import type { CategoryRow, SubtopicRow } from "@/types/db";
import { DiagnosticQuiz } from "./DiagnosticQuiz";

type Props = {
  categories: CategoryRow[];
  subtopics: Pick<SubtopicRow, "id" | "category_id" | "position" | "title">[];
  noteIds: string[];
};

/**
 * Zakładka Teoria: test diagnostyczny INF.03 na górze, pod nim wszystkie notatki z teorią
 * pogrupowane działami. W trakcie testu lista notatek znika, żeby nie podpowiadała.
 */
export function TeoriaView({ categories, subtopics, noteIds }: Props) {
  const [open, setOpen] = useState<{ id: string; title: string } | null>(null);
  const [quizActive, setQuizActive] = useState(false);

  const notes = useMemo(() => new Set(noteIds), [noteIds]);
  const titles = useMemo(
    () => Object.fromEntries(subtopics.map((s) => [s.id, s.title])),
    [subtopics],
  );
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

  const openTheory = useCallback(
    (id: string, title: string) => setOpen({ id, title }),
    [],
  );
  const closeTheory = useCallback(() => setOpen(null), []);

  return (
    <div className="space-y-8">
      <div className="max-w-3xl">
        <h1 className="page-title">Teoria</h1>
        <p className="mt-2 text-sm leading-relaxed text-muted">
          Sprawdź, co już umiesz z INF.03, i powtórz to, co wyjdzie słabiej.
          Notatki są te same co na mapie nauki.
        </p>
      </div>

      <DiagnosticQuiz
        subtopicTitles={titles}
        noteIds={noteIds}
        onOpenTheory={openTheory}
        onActiveChange={setQuizActive}
      />

      {!quizActive && groups.length > 0 && (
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
                        onClick={() => openTheory(s.id, s.title)}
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

      {open && (
        <TheoryModal
          subtopicId={open.id}
          title={open.title}
          onClose={closeTheory}
        />
      )}
    </div>
  );
}
