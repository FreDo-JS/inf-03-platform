"use client";

import { useCallback, useState } from "react";
import { TheoryModal } from "@/components/roadmap/TheoryModal";
import { DiagnosticQuiz } from "./DiagnosticQuiz";

type Props = {
  subtopicTitles: Record<string, string>;
  noteIds: string[];
};

/** Strona testu diagnostycznego (/teoria/test): test + okno z teorią do listy „do powtórki”. */
export function DiagnosticPage({ subtopicTitles, noteIds }: Props) {
  const [open, setOpen] = useState<{ id: string; title: string } | null>(null);
  const openTheory = useCallback(
    (id: string, title: string) => setOpen({ id, title }),
    [],
  );
  const closeTheory = useCallback(() => setOpen(null), []);

  return (
    <>
      <DiagnosticQuiz
        subtopicTitles={subtopicTitles}
        noteIds={noteIds}
        onOpenTheory={openTheory}
      />
      {open && (
        <TheoryModal
          subtopicId={open.id}
          title={open.title}
          onClose={closeTheory}
        />
      )}
    </>
  );
}
