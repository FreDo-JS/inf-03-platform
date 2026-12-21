import type { Metadata } from "next";
import { TeoriaView } from "@/components/teoria/TeoriaView";
import { loadCategories, loadNoteIds } from "@/lib/supabase/compat";
import { getServerSupabase } from "@/lib/supabase/server";
import { MAX_ZNAKOW } from "@/lib/teoria/szukaj";

export const metadata: Metadata = { title: "Teoria" };
export const dynamic = "force-dynamic";

type Props = { searchParams: Promise<{ szukaj?: string | string[] }> };

export default async function TeoriaPage({ searchParams }: Props) {
  const { szukaj } = await searchParams;
  const supabase = await getServerSupabase();
  const [cats, subs, noteIds] = await Promise.all([
    loadCategories(supabase),
    supabase
      .from("subtopics")
      .select("id, category_id, position, title")
      .order("position"),
    loadNoteIds(supabase),
  ]);

  if (cats === null || subs.error) throw new Error("teoria_load_failed");

  const inf03 = cats
    .filter((c) => c.qualification === "inf03")
    .sort((a, b) => a.position - b.position);
  const ids = new Set(inf03.map((c) => c.id));

  return (
    <TeoriaView
      categories={inf03}
      subtopics={subs.data.filter((s) => ids.has(s.category_id))}
      noteIds={noteIds}
      szukaj={typeof szukaj === "string" ? szukaj.slice(0, MAX_ZNAKOW) : ""}
    />
  );
}
