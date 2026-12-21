"use client";

import { useEffect, useRef, useState } from "react";
import { Portal } from "@/components/shell/Portal";
import { previewImageCaption } from "@/lib/practical/assets";
import type { ProjectFile } from "@/types/practical";
import { MonitorPlay, X } from "lucide-react";

/**
 * „Pokaż stronę”: zrzuty gotowej witryny, odpowiednik ilustracji z arkusza.
 * To same obrazy z zadania (data URI), bez kodu rozwiązania.
 */
export function PageViewModal({ images, onClose }: { images: ProjectFile[]; onClose: () => void }) {
  const [active, setActive] = useState(0);
  const closeRef = useRef<HTMLButtonElement>(null);
  const current = images[active] ?? images[0];
  const count = images.length;

  useEffect(() => {
    closeRef.current?.focus();
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.stopPropagation();
        onClose();
      } else if (e.key === "ArrowRight") setActive((i) => (i + 1) % count);
      else if (e.key === "ArrowLeft") setActive((i) => (i - 1 + count) % count);
    };
    window.addEventListener("keydown", onKey, true);
    return () => window.removeEventListener("keydown", onKey, true);
  }, [onClose, count]);

  if (!current) return null;

  return (
    <Portal>
      <div
        className="fixed inset-0 z-50 flex items-end justify-center bg-black/75 backdrop-blur-sm sm:items-center sm:p-4"
        onClick={onClose}
      >
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby="page-view-title"
          className="card flex max-h-[96vh] w-full max-w-6xl flex-col rounded-b-none shadow-card sm:rounded-xl"
          onClick={(e) => e.stopPropagation()}
        >
          <div className="flex flex-wrap items-center gap-3 border-b border-white/[0.06] px-4 py-3">
            <h2 id="page-view-title" className="flex items-center gap-2 font-semibold">
              <MonitorPlay size={17} className="text-accent" aria-hidden /> Tak ma wyglądać strona
            </h2>
            {count > 1 && (
              <div role="tablist" aria-label="Widoki strony" className="flex flex-wrap gap-1">
                {images.map((img, i) => (
                  <button
                    key={img.name}
                    type="button"
                    role="tab"
                    aria-selected={i === active}
                    onClick={() => setActive(i)}
                    className={`rounded-lg px-3 py-1.5 text-sm transition ${
                      i === active ? "bg-accent/15 text-accent" : "text-muted hover:bg-white/[0.04] hover:text-fg"
                    }`}
                  >
                    {previewImageCaption(img.name)}
                  </button>
                ))}
              </div>
            )}
            <button ref={closeRef} type="button" onClick={onClose} className="btn-ghost btn-sm ml-auto" aria-label="Zamknij widok strony">
              <X size={16} aria-hidden /> Zamknij
            </button>
          </div>
          <div className="min-h-0 flex-1 overflow-auto bg-black/30 p-3 sm:p-4">
            {/* eslint-disable-next-line @next/next/no-img-element -- obraz z data URI, nie z serwera */}
            <img
              src={current.content}
              alt={`Zrzut ekranu: ${previewImageCaption(current.name)}`}
              className="mx-auto h-auto w-full rounded-lg border border-white/10"
            />
          </div>
        </div>
      </div>
    </Portal>
  );
}
