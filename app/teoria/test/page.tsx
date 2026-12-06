import type { Metadata } from "next";
import { DiagnosticPage } from "@/components/teoria/DiagnosticPage";
import { loadCategories, loadNoteIds } from "@/lib/supabase/compat";
import { getServerSupabase } from "@/lib/supabase/server";

export const metadata: Metadata = { title: "Test diagnostyczny" };
export const dynamic = "force-dynamic";

/** Test diagnostyczny INF.03 — osobna strona otwierana z zakładki Teoria w nowej karcie. */
export default async function DiagnosticTestPage() {
  const supabase = await getServerSupabase();
  const [cats, subs, noteIds] = await Promise.all([
    loadCategories(supabase),
    supabase.from("subtopics").select("id, category_id, title"),
    loadNoteIds(supabase),
  ]);
  if (cats === null || subs.error) throw new Error("teoria_load_failed");

  const inf03 = new Set(
    cats.filter((c) => c.qualification === "inf03").map((c) => c.id),
  );
  const titles = Object.fromEntries(
    subs.data
      .filter((s) => inf03.has(s.category_id))
      .map((s) => [s.id, s.title]),
  );

  return <DiagnosticPage subtopicTitles={titles} noteIds={noteIds} />;
}
