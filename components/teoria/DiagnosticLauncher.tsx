"use client";

import { useEffect, useState } from "react";
import { ExternalLink, Stethoscope } from "lucide-react";
import {
  DIAGNOSTIC_DRAFT_KEY,
  parseDiagnosticTest,
  readStored,
  validDraft,
} from "@/lib/diagnostic";
import { getBrowserSupabase } from "@/lib/supabase/client";
import { pluralPytania } from "@/lib/tests";
import {
  DIAGNOSTIC_TEST_ID,
  type DiagnosticDraft,
  type DiagnosticTest,
} from "@/types/diagnostic";

type State =
  | { kind: "loading" }
  | { kind: "missing" }
  | { kind: "ready"; test: DiagnosticTest; draft: DiagnosticDraft | null };

/**
 * Karta testu diagnostycznego w zakładce Teoria. Sam test działa jak zwykły test teorii —
 * na osobnej, dużej stronie, otwieranej w nowej karcie przeglądarki.
 */
export function DiagnosticLauncher() {
  const [state, setState] = useState<State>({ kind: "loading" });

  useEffect(() => {
    let cancelled = false;
    void (async () => {
      const { data, error } = await getBrowserSupabase().rpc("diagnostic_get", {
        p_test: DIAGNOSTIC_TEST_ID,
      });
      if (cancelled) return;
      const test = error ? null : parseDiagnosticTest(data);
      if (!test) {
        setState({ kind: "missing" });
        return;
      }
      setState({
        kind: "ready",
        test,
        draft: validDraft(readStored(DIAGNOSTIC_DRAFT_KEY), test),
      });
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  if (state.kind === "loading")
    return <div className="card h-40 animate-pulse" aria-label="Wczytywanie testu" />;

  if (state.kind === "missing")
    return (
      <div className="card p-6 text-sm text-muted">
        <p className="flex items-center gap-2 font-semibold text-fg">
          <Stethoscope size={16} aria-hidden /> Test diagnostyczny
        </p>
        <p className="mt-2">Test nie jest jeszcze dostępny. Nauczyciel musi wgrać go do bazy.</p>
      </div>
    );

  const { test, draft } = state;
  const n = test.questions.length;
  return (
    <div className="card p-5 sm:p-7">
      <p className="eyebrow">{"// test diagnostyczny"}</p>
      <h2 className="mt-2 flex items-center gap-2 text-xl font-semibold">
        <Stethoscope size={20} className="text-accent" aria-hidden /> {test.title}
      </h2>
      <p className="mt-2 max-w-2xl text-sm leading-relaxed text-muted">
        {n} {pluralPytania(n)} z całej teorii INF.03 — teoria i zadania praktyczne. Test otwiera się w nowej
        karcie i działa jak zwykły test: pytania w losowej kolejności, jedno po drugim, bez cofania. Bez limitu
        czasu. Po zakończeniu zobaczysz wynik z podziałem na działy i listę tematów do powtórki.
      </p>
      <ul className="mt-4 flex flex-wrap gap-1.5">
        {test.sections.map((s) => (
          <li key={s.id} className="chip">
            {s.title} · {test.meta.filter((m) => m.dzial === s.id).length}
          </li>
        ))}
      </ul>
      <div className="mt-6 flex flex-wrap items-center gap-3">
        <a href="/teoria/test" target="_blank" rel="noopener" className="btn-primary">
          {draft ? "Wróć do testu" : "Rozpocznij test"} <ExternalLink size={16} aria-hidden />
        </a>
        {draft && (
          <span className="text-sm text-muted">
            Przerwane podejście: {draft.name} ({draft.className}), pytanie {draft.step + 1} z {n}
          </span>
        )}
      </div>
    </div>
  );
}
