"use client";

import { useEffect, useRef, useState } from "react";
import { Portal } from "@/components/shell/Portal";
import { settleDialog, subscribeDialogs, type DialogRequest } from "@/lib/dialog";
import { Info, TriangleAlert } from "lucide-react";

/**
 * Rysuje okna z `confirmDialog` / `alertDialog` (lib/dialog.ts) — jedno naraz, kolejne czekają.
 * Wpięty raz w app/layout.tsx. Escape i kliknięcie w tło = anuluj; fokus zostaje w oknie
 * i wraca na element, z którego okno otwarto. `z-50`: nad IDE (`z-40`), pod ostrzeżeniem
 * nadzoru egzaminu (`z-[60]`), które ma pierwszeństwo.
 */
export function DialogHost() {
  const [queue, setQueue] = useState<readonly DialogRequest[]>([]);
  useEffect(() => subscribeDialogs(setQueue), []);
  const current = queue[0];
  if (!current) return null;
  return <DialogWindow key={current.id} req={current} />;
}

function DialogWindow({ req }: { req: DialogRequest }) {
  const confirmRef = useRef<HTMLButtonElement>(null);
  const cancelRef = useRef<HTMLButtonElement>(null);
  const boxRef = useRef<HTMLDivElement>(null);
  const danger = req.tone === "danger";
  const isConfirm = req.kind === "confirm";
  const close = (ok: boolean) => settleDialog(req.id, ok);

  useEffect(() => {
    const before = document.activeElement instanceof HTMLElement ? document.activeElement : null;
    (danger && isConfirm ? cancelRef.current : confirmRef.current)?.focus();
    return () => before?.focus();
  }, [danger, isConfirm]);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.preventDefault();
        settleDialog(req.id, false);
      } else if (e.key === "Tab" && boxRef.current) {
        const buttons = [...boxRef.current.querySelectorAll<HTMLButtonElement>("button")];
        const first = buttons[0];
        const last = buttons[buttons.length - 1];
        if (!first || !last) return;
        if (e.shiftKey && document.activeElement === first) {
          e.preventDefault();
          last.focus();
        } else if (!e.shiftKey && document.activeElement === last) {
          e.preventDefault();
          first.focus();
        }
      }
    };
    window.addEventListener("keydown", onKey, true);
    return () => window.removeEventListener("keydown", onKey, true);
  }, [req.id]);

  const title = req.title ?? (isConfirm ? "Potwierdź" : "Informacja");
  const Icon = danger ? TriangleAlert : Info;

  return (
    <Portal>
      <div
        className="fixed inset-0 z-50 flex items-center justify-center bg-black/70 p-4 backdrop-blur-sm"
        onClick={() => close(false)}
      >
        <div
          ref={boxRef}
          role={isConfirm ? "alertdialog" : "dialog"}
          aria-modal="true"
          aria-labelledby={`dialog-title-${req.id}`}
          aria-describedby={`dialog-message-${req.id}`}
          className={`card w-full max-w-md animate-fade-up p-5 sm:p-6 ${danger ? "border-danger/40" : ""}`}
          onClick={(e) => e.stopPropagation()}
        >
          <div className="flex items-start gap-3">
            <Icon size={22} className={`mt-0.5 shrink-0 ${danger ? "text-danger" : "text-accent"}`} aria-hidden />
            <div className="min-w-0 flex-1">
              <h2 id={`dialog-title-${req.id}`} className="text-lg font-semibold">
                {title}
              </h2>
              <p id={`dialog-message-${req.id}`} className="mt-2 whitespace-pre-line break-words text-sm leading-relaxed text-muted">
                {req.message}
              </p>
            </div>
          </div>
          <div className="mt-6 flex flex-col-reverse gap-2 sm:flex-row sm:justify-end">
            {isConfirm && (
              <button ref={cancelRef} type="button" className="btn-ghost" onClick={() => close(false)}>
                {req.cancelLabel ?? "Anuluj"}
              </button>
            )}
            <button
              ref={confirmRef}
              type="button"
              className={danger ? "btn-danger" : "btn-primary"}
              onClick={() => close(true)}
            >
              {req.confirmLabel ?? (isConfirm ? "Potwierdź" : "OK")}
            </button>
          </div>
        </div>
      </div>
    </Portal>
  );
}
