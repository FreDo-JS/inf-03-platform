"use client";

import { useEffect, useState } from "react";
import { isValidImageContent } from "@/lib/practical/assets";
import type { ProjectFile } from "@/types/practical";

/**
 * Podgląd pliku graficznego zadania w miejscu edytora kodu. Obraz jest tylko do
 * odczytu — uczeń używa go w kodzie samą nazwą pliku (`src="telefon1.webp"`).
 */
export function ImageFileView({ file }: { file: ProjectFile }) {
  const [size, setSize] = useState<{ w: number; h: number } | null>(null);
  const valid = isValidImageContent(file.content);

  useEffect(() => setSize(null), [file.name, file.content]);

  return (
    <div className="flex h-full min-h-0 flex-col bg-bg">
      <div className="flex shrink-0 flex-wrap items-center gap-x-4 gap-y-1 border-b border-white/[0.07] px-3 py-2 text-xs text-muted">
        <span className="font-mono text-fg">{file.name}</span>
        {size && (
          <span>
            {size.w} × {size.h} px
          </span>
        )}
        <span>
          Plik tylko do odczytu. W kodzie użyj nazwy: <code className="text-accent">{file.name}</code>
        </span>
      </div>
      <div
        className="flex min-h-0 flex-1 items-center justify-center overflow-auto p-4"
        style={{
          backgroundColor: "#f4f4f5",
          backgroundImage:
            "linear-gradient(45deg,#e4e4e7 25%,transparent 25%),linear-gradient(-45deg,#e4e4e7 25%,transparent 25%),linear-gradient(45deg,transparent 75%,#e4e4e7 75%),linear-gradient(-45deg,transparent 75%,#e4e4e7 75%)",
          backgroundSize: "20px 20px",
          backgroundPosition: "0 0,0 10px,10px -10px,-10px 0",
        }}
      >
        {valid ? (
          // eslint-disable-next-line @next/next/no-img-element -- obraz z data URI, nie z serwera
          <img
            src={file.content}
            alt={`Plik ${file.name}`}
            className="max-h-full max-w-full object-contain shadow-lg"
            onLoad={(e) => setSize({ w: e.currentTarget.naturalWidth, h: e.currentTarget.naturalHeight })}
          />
        ) : (
          <p className="text-sm text-danger">Plik {file.name} nie zawiera poprawnego obrazu.</p>
        )}
      </div>
    </div>
  );
}
