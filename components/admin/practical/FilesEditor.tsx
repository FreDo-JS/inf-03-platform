"use client";

import { useRef, useState } from "react";
import { CodeEditor, languageForFile } from "@/components/practical/CodeEditor";
import { ImageFileView } from "@/components/practical/ImageFileView";
import { imageMimeForName, isImageFile, isImageFileName, isValidImageContent } from "@/lib/practical/assets";
import { isProjectFileName } from "@/lib/practical/validation";
import type { ProjectFile } from "@/types/practical";
import { X } from "lucide-react";
import { confirmDialog } from "@/lib/dialog";

type Props = {
  files: ProjectFile[];
  onChange: (files: ProjectFile[]) => void;
  label: string;
  hint?: string;
  height?: number;
};

export function FilesEditor({ files, onChange, label, hint, height = 260 }: Props) {
  const [active, setActive] = useState(files[0]?.name ?? "");
  const [newName, setNewName] = useState("");
  const [error, setError] = useState<string | null>(null);

  const current = files.find((f) => f.name === active) ?? files[0];

  const imageInput = useRef<HTMLInputElement>(null);

  // obraz z dysku nauczyciela: zostaje w zadaniu jako tekst (data URI)
  const addImage = (file: File) => {
    const mime = imageMimeForName(file.name);
    if (!isProjectFileName(file.name) || !mime) {
      setError("Obraz: png, jpg, gif albo webp, a w nazwie tylko litery bez polskich znaków, cyfry, _ i -.");
      return;
    }
    const reader = new FileReader();
    reader.onerror = () => setError("Nie udało się odczytać obrazu.");
    reader.onload = () => {
      const raw = String(reader.result ?? "");
      const content = `data:${mime};base64,${raw.slice(raw.indexOf(",") + 1)}`;
      if (!isValidImageContent(content)) {
        setError("Obraz jest pusty albo za duży (maks. ok. 145 KB). Zmniejsz go i spróbuj ponownie.");
        return;
      }
      onChange([...files.filter((f) => f.name !== file.name), { name: file.name, content }]);
      setActive(file.name);
      setError(null);
    };
    reader.readAsDataURL(file);
  };

  const addFile = () => {
    const name = newName.trim();
    if (isImageFileName(name)) {
      setError("Obraz dodasz przyciskiem „+ obraz” — trzeba wskazać plik z dysku.");
      return;
    }
    if (!isProjectFileName(name)) {
      setError("Nazwa: litery, cyfry, _ lub -, rozszerzenie .html, .css, .js, .jsx, .php, .sql albo .txt");
      return;
    }
    if (files.some((f) => f.name === name)) {
      setError("Plik o tej nazwie już istnieje.");
      return;
    }
    onChange([...files, { name, content: "" }]);
    setActive(name);
    setNewName("");
    setError(null);
  };

  const removeFile = async (name: string) => {
    if (!(await confirmDialog({ title: "Usunąć plik?", message: `Usunąć plik ${name}?`, confirmLabel: "Usuń", tone: "danger" }))) return;
    const next = files.filter((f) => f.name !== name);
    onChange(next);
    if (active === name) setActive(next[0]?.name ?? "");
  };

  return (
    <div className="card p-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h3 className="font-semibold">{label}</h3>
          {hint && <p className="text-xs text-muted">{hint}</p>}
        </div>
        <div className="flex gap-2">
          <input
            className="input w-44 py-1.5 font-mono text-sm"
            placeholder="index.html"
            value={newName}
            maxLength={40}
            onChange={(e) => {
              setNewName(e.target.value);
              setError(null);
            }}
            onKeyDown={(e) => {
              if (e.key === "Enter") {
                e.preventDefault();
                addFile();
              }
            }}
            aria-label={`Nazwa nowego pliku (${label})`}
          />
          <button type="button" className="btn-ghost btn-sm" onClick={addFile}>
            + plik
          </button>
          <button
            type="button"
            className="btn-ghost btn-sm"
            onClick={() => imageInput.current?.click()}
            title="Nazwa zaczynająca się od „widok” trafi pod przycisk „Pokaż stronę” w arkuszu"
          >
            + obraz
          </button>
          <input
            ref={imageInput}
            type="file"
            className="hidden"
            accept=".png,.jpg,.jpeg,.gif,.webp"
            aria-label={`Obraz z dysku (${label})`}
            onChange={(e) => {
              const file = e.target.files?.[0];
              if (file) addImage(file);
              e.target.value = "";
            }}
          />
        </div>
      </div>
      {error && <p className="field-error">{error}</p>}

      {files.length === 0 ? (
        <p className="mt-3 text-sm text-muted">Brak plików.</p>
      ) : (
        <>
          <div className="mt-3 flex flex-wrap gap-1 border-b border-white/[0.06] pb-2">
            {files.map((f) => (
              <span key={f.name} className="flex items-center">
                <button
                  type="button"
                  onClick={() => setActive(f.name)}
                  className={`rounded-l-lg px-3 py-1.5 font-mono text-xs transition ${
                    f.name === (current?.name ?? "") ? "bg-accent/15 text-accent" : "text-muted hover:text-fg"
                  }`}
                >
                  {f.name}
                </button>
                <button
                  type="button"
                  onClick={() => void removeFile(f.name)}
                  className="rounded-r-lg px-1.5 py-1.5 text-xs text-muted hover:text-danger"
                  aria-label={`Usuń ${f.name}`}
                >
                  <X size={14} aria-hidden />
                </button>
              </span>
            ))}
          </div>
          <div className="mt-2 overflow-hidden rounded-xl border border-line" style={{ height }}>
            {current && isImageFile(current) && <ImageFileView file={current} />}
            {current && !isImageFile(current) && (
              <CodeEditor
                key={current.name}
                value={current.content}
                language={languageForFile(current.name)}
                onChange={(content) => onChange(files.map((f) => (f.name === current.name ? { ...f, content } : f)))}
              />
            )}
          </div>
        </>
      )}
    </div>
  );
}
