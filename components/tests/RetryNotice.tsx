"use client";

import { useEffect, useState } from "react";
import { WifiOff } from "lucide-react";

/** Pasek „ponawiam za N s” z przyciskiem, gdy serwer nie odpowiada. */
export function RetryNotice({
  at,
  text,
  onNow,
  className = "",
}: {
  /** kiedy nastąpi kolejna próba (ms) */
  at: number;
  text: string;
  onNow: () => void;
  className?: string;
}) {
  const [left, setLeft] = useState(() => Math.max(0, Math.ceil((at - Date.now()) / 1000)));

  useEffect(() => {
    const tick = () => setLeft(Math.max(0, Math.ceil((at - Date.now()) / 1000)));
    tick();
    const id = window.setInterval(tick, 500);
    return () => window.clearInterval(id);
  }, [at]);

  return (
    <div className={`alert-error flex flex-wrap items-center justify-between gap-3 text-left ${className}`} role="alert">
      <span className="flex items-start gap-2">
        <WifiOff size={18} className="mt-0.5 shrink-0" aria-hidden />
        <span>
          {text} Ponawiam za <span className="font-mono">{left}</span> s.
        </span>
      </span>
      <button type="button" className="btn-ghost btn-sm" onClick={onNow}>
        Spróbuj teraz
      </button>
    </div>
  );
}
