// Pliki graficzne zadania (np. telefon1.webp, widok-strony.webp).
//
// Pliki projektu są tekstowe, więc obraz trzymamy jako adres data URI
// (`data:image/webp;base64,…`). Uczeń pisze w kodzie zwykłą nazwę pliku
// (`<img src="telefon1.webp">`), a podgląd i testy podmieniają ją na treść
// obrazu — piaskownica nie ma serwera, z którego mogłaby go pobrać, a jej CSP
// dopuszcza wyłącznie obrazy `data:` i `blob:`.
//
// Do podmienionego adresu dopisujemy parametr `name=<plik>`
// (`data:image/webp;name=telefon1.webp;base64,…`). Przeglądarka go ignoruje,
// a testy mogą sprawdzić, KTÓRY obraz jest wyświetlany: `img[src*="name=telefon3.webp"]`.
//
// Obrazy są zablokowane jak baza.sql: uczeń ich nie zmienia (pilnuje tego też baza,
// migracja 058), a podgląd i testy zawsze biorą wersję z zadania.

import type { ProjectFile } from "@/types/practical";

/** Rozszerzenia obrazów, które przyjmujemy (bez SVG — może zawierać skrypt). */
export const IMAGE_FILE_RE = /\.(png|jpe?g|gif|webp)$/i;

/** Pełny, poprawny adres data URI obrazu rastrowego zakodowanego base64. */
export const IMAGE_DATA_URI_RE = /^data:image\/(png|jpeg|gif|webp);base64,[A-Za-z0-9+/]+={0,2}$/;

/** Maksymalny rozmiar treści obrazu (data URI) — ten sam limit co plik projektu. */
export const IMAGE_MAX_BYTES = 200000;

export function isImageFileName(name: string): boolean {
  return IMAGE_FILE_RE.test(name);
}

export function isImageFile(file: Pick<ProjectFile, "name">): boolean {
  return isImageFileName(file.name);
}

/**
 * Obrazy „widok…” (np. widok-strony.webp) to zrzuty gotowej strony pokazywane
 * przyciskiem „Pokaż stronę” — odpowiednik ilustracji w arkuszu egzaminu.
 */
export function isPreviewImageName(name: string): boolean {
  return /^widok[A-Za-z0-9_-]*\.(png|jpe?g|gif|webp)$/i.test(name);
}

/** Czytelny podpis zrzutu: „widok-okna.webp” → „Widok okna”. */
export function previewImageCaption(name: string): string {
  const base = name.replace(IMAGE_FILE_RE, "").replace(/[-_]+/g, " ").trim();
  return base ? base.charAt(0).toUpperCase() + base.slice(1) : name;
}

/** MIME z rozszerzenia (dla wgrywania plików w panelu nauczyciela). */
export function imageMimeForName(name: string): string | null {
  const ext = name.toLowerCase().match(IMAGE_FILE_RE)?.[1];
  if (!ext) return null;
  return ext === "jpg" || ext === "jpeg" ? "image/jpeg" : `image/${ext}`;
}

/** Sprawdza, czy treść pliku graficznego jest poprawnym obrazem data URI. */
export function isValidImageContent(content: string): boolean {
  return content.length <= IMAGE_MAX_BYTES && IMAGE_DATA_URI_RE.test(content);
}

/** `data:image/webp;base64,…` → `data:image/webp;name=telefon1.webp;base64,…` */
export function namedDataUri(name: string, content: string): string | null {
  if (!isValidImageContent(content)) return null;
  const comma = content.indexOf(";base64,");
  return `${content.slice(0, comma)};name=${name}${content.slice(comma)}`;
}

/** Mapa „nazwa pliku → adres z parametrem name” dla wszystkich poprawnych obrazów. */
export function assetMap(files: readonly ProjectFile[]): Map<string, string> {
  const map = new Map<string, string>();
  for (const f of files) {
    if (!isImageFile(f)) continue;
    const uri = namedDataUri(f.name, f.content);
    if (uri) map.set(f.name, uri);
  }
  return map;
}

/**
 * Nazwa pliku z adresu napisanego przez ucznia: "./img/telefon1.webp?v=2" → "telefon1.webp".
 * Adresy z protokołem (http:, data:, blob:…) nie wskazują plików projektu.
 */
export function assetNameFromUrl(url: string): string | null {
  const trimmed = url.trim();
  if (!trimmed || /^[a-z][a-z0-9+.-]*:/i.test(trimmed) || trimmed.startsWith("//")) return null;
  const path = trimmed.split("#")[0]?.split("?")[0] ?? "";
  const parts = path.split("/");
  const last = parts[parts.length - 1] ?? "";
  try {
    return decodeURIComponent(last);
  } catch {
    return last;
  }
}

/** Podmienia `url(telefon1.webp)` w CSS na treść obrazu. */
export function rewriteCssAssetUrls(css: string, assets: ReadonlyMap<string, string>): string {
  if (assets.size === 0 || !css.includes("url(")) return css;
  return css.replace(/url\(\s*(['"]?)([^'")]+)\1\s*\)/gi, (whole, _q: string, url: string) => {
    const name = assetNameFromUrl(url);
    const uri = name ? assets.get(name) : undefined;
    return uri ? `url("${uri}")` : whole;
  });
}

/**
 * Pliki do uruchomienia: obrazy zawsze w wersji z zadania (uczeń nie podmieni
 * ich w zapisanej pracy), brakujące obrazy zadania są dokładane.
 */
export function withTaskAssets(files: readonly ProjectFile[], taskFiles?: readonly ProjectFile[]): ProjectFile[] {
  if (!taskFiles || taskFiles.length === 0) return [...files];
  const taskImages = new Map(taskFiles.filter(isImageFile).map((f) => [f.name, f]));
  if (taskImages.size === 0) return [...files];
  const out = files.map((f) => (isImageFile(f) ? (taskImages.get(f.name) ?? f) : f));
  for (const [name, f] of taskImages) {
    if (!out.some((x) => x.name === name)) out.push(f);
  }
  return out;
}

/**
 * Pliki wysyłane do bazy przy zapisie i oddaniu pracy: bez obrazów z zadania.
 * Serwer i tak ma ich wzorzec, a autozapis całej klasy nie przesyła ich co chwilę.
 */
export function withoutTaskAssets(files: readonly ProjectFile[], taskFiles?: readonly ProjectFile[]): ProjectFile[] {
  const taskImages = new Set((taskFiles ?? []).filter(isImageFile).map((f) => f.name));
  return files.filter((f) => !taskImages.has(f.name));
}

/** Zrzuty gotowej strony („widok…”) do przycisku „Pokaż stronę” w arkuszu. */
export function previewImages(files: readonly ProjectFile[] | undefined): ProjectFile[] {
  return (files ?? []).filter((f) => isPreviewImageName(f.name) && isValidImageContent(f.content));
}

/**
 * Kod wstrzykiwany do mostka piaskownicy: przypisanie `img.src = "telefon2.webp"`
 * albo `setAttribute("src", …)` w skrypcie ucznia też trafia na obraz z zadania.
 * Zwraca pusty napis, gdy zadanie nie ma obrazów.
 */
export function assetRuntimeScript(assets: ReadonlyMap<string, string>): string {
  if (assets.size === 0) return "";
  const table = JSON.stringify(Object.fromEntries(assets)).replace(/</g, "\\u003c");
  return `
  (function () {
    var ASSETS = ${table};
    function mapAsset(v) {
      var s = String(v == null ? "" : v).trim();
      if (!s || /^[a-z][a-z0-9+.-]*:/i.test(s) || s.indexOf("//") === 0) return v;
      var path = s.split("#")[0].split("?")[0];
      var name = path.split("/").pop();
      try { name = decodeURIComponent(name); } catch (e) {}
      return Object.prototype.hasOwnProperty.call(ASSETS, name) ? ASSETS[name] : v;
    }
    try {
      var desc = Object.getOwnPropertyDescriptor(HTMLImageElement.prototype, "src");
      if (desc && desc.set && desc.get) {
        Object.defineProperty(HTMLImageElement.prototype, "src", {
          configurable: true,
          enumerable: desc.enumerable,
          get: desc.get,
          set: function (v) { desc.set.call(this, mapAsset(v)); }
        });
      }
      var setAttr = Element.prototype.setAttribute;
      Element.prototype.setAttribute = function (n, v) {
        if (this instanceof HTMLImageElement && String(n).toLowerCase() === "src") v = mapAsset(v);
        return setAttr.call(this, n, v);
      };
    } catch (e) {}
  })();`;
}
