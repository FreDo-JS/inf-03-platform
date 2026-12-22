"use client";

import type { MonitorRow } from "@/lib/practical/monitor";
import { RotateCcw } from "lucide-react";

const time = (iso: string) => new Date(iso).toLocaleTimeString("pl-PL");
const canReturn = (a: MonitorRow) =>
  a.status === "in_progress" && typeof a.rejoin_until === "string" && Date.parse(a.rejoin_until) > Date.now();

const REASON_SUFFIX: Partial<Record<NonNullable<MonitorRow["ended_reason"]>, string>> = {
  tab_switch: " (opuszczenia okna)",
  time_up: " (czas)",
  teacher_ended: " (zakończone przez nauczyciela)",
};

function statusLabel(a: MonitorRow): string {
  if (a.status !== "in_progress") return "oddane";
  return canReturn(a) ? "może wrócić" : "pracuje";
}

/** Uczniowie jednej sesji: karty na telefonie, tabela na komputerze. */
export function SessionStudents({
  rows,
  onRestore,
  busy,
}: {
  rows: readonly MonitorRow[];
  /** brak = sesja zakończona albo baza bez migracji 064 */
  onRestore?: (row: MonitorRow) => void;
  busy: boolean;
}) {
  const restoreButton = (a: MonitorRow) =>
    onRestore &&
    (a.status === "in_progress" || a.status === "submitted" || a.status === "auto_checked") && (
      <button
        type="button"
        className="btn-ghost btn-sm"
        onClick={() => onRestore(a)}
        disabled={busy}
        aria-label={`${a.status === "in_progress" ? "Wpuść ponownie" : "Przywróć pracę"}: ${a.student_name}`}
      >
        <RotateCcw size={13} aria-hidden /> {a.status === "in_progress" ? "Wpuść ponownie" : "Przywróć pracę"}
      </button>
    );

  return (
    <>
      <ul className="mt-3 space-y-2 md:hidden">
        {rows.map((a) => (
          <li key={a.id} className="surface p-2.5">
            <div className="flex items-start justify-between gap-2">
              <p className="min-w-0 flex-1 break-words text-sm font-medium">{a.student_name}</p>
              <span className="chip shrink-0">{statusLabel(a)}</span>
            </div>
            <div className="mt-1.5 flex flex-wrap items-center gap-1.5">
              <span className="chip">zapis {a.last_saved_at ? time(a.last_saved_at) : "—"}</span>
              {a.tab_switch_count > 0 && (
                <span className="chip border-danger/40 text-danger">opuszczenia okna: {a.tab_switch_count}</span>
              )}
              {a.large_paste_count > 0 && (
                <span className="chip border-warn/40 text-warn">wklejenia: {a.large_paste_count}</span>
              )}
              {a.submitted_at && (
                <span
                  className={`chip ${a.ended_reason === "tab_switch" ? "border-danger/40 text-danger" : "border-accent/40 text-accent"}`}
                >
                  oddane {time(a.submitted_at)}
                  {a.ended_reason ? REASON_SUFFIX[a.ended_reason] : ""}
                </span>
              )}
              {restoreButton(a)}
            </div>
          </li>
        ))}
      </ul>

      <div className="mt-3 hidden overflow-x-auto md:block">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-white/[0.06] font-mono text-[11px] uppercase tracking-wider text-muted">
            <tr>
              <th className="px-2 py-2">Imię</th>
              <th className="px-2 py-2">Status</th>
              <th className="px-2 py-2">Ostatni zapis</th>
              <th className="px-2 py-2 text-right">Opuszczenia okna</th>
              <th className="px-2 py-2 text-right">Duże wklejenia</th>
              <th className="px-2 py-2">Oddane</th>
              {onRestore && <th className="px-2 py-2 text-right">Pomoc</th>}
            </tr>
          </thead>
          <tbody className="divide-y divide-white/[0.05]">
            {rows.map((a) => (
              <tr key={a.id}>
                <td className="px-2 py-2 font-medium">{a.student_name}</td>
                <td className="px-2 py-2 text-muted">{statusLabel(a)}</td>
                <td className="px-2 py-2 font-mono text-xs text-muted">{a.last_saved_at ? time(a.last_saved_at) : "—"}</td>
                <td className={`px-2 py-2 text-right font-mono ${a.tab_switch_count > 0 ? "text-danger" : "text-muted"}`}>
                  {a.tab_switch_count}
                </td>
                <td className={`px-2 py-2 text-right font-mono ${a.large_paste_count > 0 ? "text-warn" : "text-muted"}`}>
                  {a.large_paste_count}
                </td>
                <td className="px-2 py-2 text-xs">
                  {a.submitted_at ? (
                    <span className={a.ended_reason === "tab_switch" ? "text-danger" : "text-accent"}>
                      {time(a.submitted_at)}
                      {a.ended_reason ? REASON_SUFFIX[a.ended_reason] : ""}
                    </span>
                  ) : (
                    <span className="text-muted">—</span>
                  )}
                </td>
                {onRestore && <td className="px-2 py-1.5 text-right">{restoreButton(a)}</td>}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  );
}
