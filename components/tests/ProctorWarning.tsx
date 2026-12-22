"use client";

import { useEffect, useRef, type ReactNode } from "react";
import { PROCTOR_LABEL, type ProctorKind } from "@/lib/hooks/useProctorGuard";
import { Maximize, TriangleAlert } from "lucide-react";
import { Portal } from "@/components/shell/Portal";

/** Co stanie się po kolejnych opuszczeniach okna. `limit` 0 = nic, nauczyciel tylko je widzi. */
export function leaveConsequence(used: number, limit: number, effect: string): string {
  if (limit <= 0) return "Nauczyciel widzi każde opuszczenie okna.";
  const left = limit - used;
  return left <= 1
    ? `Kolejne opuszczenie ${effect}.`
    : `Zostało ostrzeżeń: ${left - 1}. Potem kolejne opuszczenie ${effect}.`;
}

function Overlay({
  label,
  icon,
  title,
  button,
  onClick,
  children,
}: {
  label: string;
  icon: ReactNode;
  title: string;
  button: string;
  onClick: () => void;
  children: ReactNode;
}) {
  const buttonRef = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    buttonRef.current?.focus();
  }, []);

  return (
    <Portal>
      <div
        role="alertdialog"
        aria-modal="true"
        aria-labelledby={label}
        className="fixed inset-0 z-[60] flex items-center justify-center bg-black/85 p-4 backdrop-blur-sm"
      >
        <div className="card w-full max-w-md animate-fade-up border-warn/50 p-6 text-center sm:p-8">
          {icon}
          <h2 id={label} className="mt-4 text-xl font-bold">
            {title}
          </h2>
          {children}
          <button ref={buttonRef} type="button" className="btn-primary mt-6 w-full py-3" onClick={onClick}>
            {button}
          </button>
        </div>
      </div>
    </Portal>
  );
}

/**
 * Ostrzeżenie po opuszczeniu egzaminu (zmiana karty, przejście do innego okna albo
 * wyjście z pełnego ekranu). Blokuje dalszą pracę do potwierdzenia, ale NIE
 * zatrzymuje zegara — czas płynie dalej.
 */
export function ProctorWarning({
  kind,
  consequence,
  onConfirm,
  onReturnFullscreen,
}: {
  kind: ProctorKind;
  /** zdanie z leaveConsequence() */
  consequence: string;
  onConfirm: () => void;
  /** gdy podejście wymaga pełnego ekranu — przycisk wraca do niego */
  onReturnFullscreen?: () => void;
}) {
  return (
    <Overlay
      label="proctor-warning-title"
      icon={<TriangleAlert size={40} className="mx-auto text-warn" aria-hidden />}
      title={`Wykryto ${PROCTOR_LABEL[kind]}`}
      button={onReturnFullscreen ? "Wracam na pełny ekran" : "Rozumiem, wracam do pracy"}
      onClick={() => {
        onReturnFullscreen?.();
        onConfirm();
      }}
    >
      <p className="mt-3 leading-relaxed text-muted">
        Egzamin wymaga pracy w jednym oknie, na pełnym ekranie.{" "}
        <span className="font-semibold text-warn">{consequence}</span>
      </p>
      <p className="mt-2 text-sm text-muted">Czas przez ten moment płynął dalej.</p>
    </Overlay>
  );
}

/** Pełny ekran zniknął (np. przypadkowy Esc): chwila na powrót, zanim policzy się opuszczenie. */
export function FullscreenReturn({ secondsLeft, onReturn }: { secondsLeft: number; onReturn: () => void }) {
  return (
    <Overlay
      label="fullscreen-return-title"
      icon={<Maximize size={40} className="mx-auto text-warn" aria-hidden />}
      title="Pełny ekran został wyłączony"
      button={`Wracam na pełny ekran (${secondsLeft} s)`}
      onClick={onReturn}
    >
      <p className="mt-3 leading-relaxed text-muted">
        Nic się jeszcze nie stało. Bez powrotu w ciągu {secondsLeft} s zapisze się to jako opuszczenie okna.
      </p>
    </Overlay>
  );
}
