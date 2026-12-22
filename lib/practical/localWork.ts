// Dostęp do rozpoczętej pracy praktycznej w pamięci przeglądarki.
//
// Token (losowy klucz do pracy) siedzi w sessionStorage: znika z zamknięciem karty.
// Kopia w localStorage ratuje po awarii przeglądarki — ale na wspólnym komputerze
// następny uczeń musi najpierw potwierdzić, że to jego imię (ekran „Wróć do pracy”).

import { parseFiles } from "@/lib/practical/parse";
import type { ProjectFile } from "@/types/practical";

const TOKEN_KEY = "inf03.practical.token";
const BACKUP_KEY = "inf03.practical.ostatnia";
const UNSAVED_KEY = "inf03.practical.niezapisane";

/** Kopia starsza niż najdłuższa sesja nie jest już nikomu potrzebna. */
const BACKUP_TTL_MS = 12 * 60 * 60 * 1000;

export type WorkBackup = {
  token: string;
  name: string;
  /** uczeń kliknął już „Rozpocznij pracę” */
  started: boolean;
  /** kiedy karta z pracą ostatnio działała (ms) */
  seenAt: number;
};

/** Treść, której serwer jeszcze nie potwierdził. `at` = kiedy ją odłożono, według zegara serwera (ms). */
export type UnsavedWork = { attemptId: string; at: number; files: ProjectFile[] };

const isRecord = (v: unknown): v is Record<string, unknown> => typeof v === "object" && v !== null && !Array.isArray(v);

function parseJson(raw: string | null): Record<string, unknown> | null {
  if (raw === null) return null;
  try {
    const v: unknown = JSON.parse(raw);
    return isRecord(v) && v.v === 1 ? v : null;
  } catch {
    return null;
  }
}

export function parseBackup(raw: string | null, now: number): WorkBackup | null {
  const v = parseJson(raw);
  if (v === null || typeof v.token !== "string" || v.token === "" || typeof v.name !== "string") return null;
  if (typeof v.seenAt !== "number" || now - v.seenAt > BACKUP_TTL_MS) return null;
  return { token: v.token, name: v.name, started: v.started === true, seenAt: v.seenAt };
}

/** Zapis wysłany tuż przed odświeżeniem dociera chwilę po odłożeniu kopii, a jest od niej starszy. */
const SAVE_IN_FLIGHT_MS = 10_000;

/** Kopię bierzemy tylko wtedy, gdy na serwerze nie ma nic nowszego (np. z innego komputera). */
export function parseUnsaved(raw: string | null, attemptId: string, lastSavedAt: string | null): ProjectFile[] | null {
  const v = parseJson(raw);
  if (v === null || v.attemptId !== attemptId || typeof v.at !== "number") return null;
  if (lastSavedAt !== null && Date.parse(lastSavedAt) > v.at + SAVE_IN_FLIGHT_MS) return null;
  const files = parseFiles(v.files);
  return files.length > 0 ? files : null;
}

type Area = "sessionStorage" | "localStorage";
const read = (area: Area, key: string): string | null => {
  try {
    return window[area].getItem(key);
  } catch {
    return null;
  }
};
const write = (area: Area, key: string, value: string | null): void => {
  try {
    if (value === null) window[area].removeItem(key);
    else window[area].setItem(key, value);
  } catch {
    /* pamięć przeglądarki niedostępna albo pełna — praca działa dalej do odświeżenia strony */
  }
};

export const readToken = (): string | null => read("sessionStorage", TOKEN_KEY);
export const writeToken = (token: string): void => write("sessionStorage", TOKEN_KEY, token);

export const readBackup = (now: number = Date.now()): WorkBackup | null => parseBackup(read("localStorage", BACKUP_KEY), now);
export const writeBackup = (b: WorkBackup): void => write("localStorage", BACKUP_KEY, JSON.stringify({ v: 1, ...b }));

export const readUnsaved = (attemptId: string, lastSavedAt: string | null): ProjectFile[] | null =>
  parseUnsaved(read("sessionStorage", UNSAVED_KEY), attemptId, lastSavedAt);
export const writeUnsaved = (u: UnsavedWork | null): void =>
  write("sessionStorage", UNSAVED_KEY, u === null ? null : JSON.stringify({ v: 1, ...u }));

/** Praca oddana: nie ma już do czego wracać, ale token zostaje na ocenę koleżeńską. */
export function forgetBackup(): void {
  write("sessionStorage", UNSAVED_KEY, null);
  write("localStorage", BACKUP_KEY, null);
}

/** Koniec pracy przy tym komputerze: następny uczeń zaczyna od zera. */
export function forgetWork(): void {
  write("sessionStorage", TOKEN_KEY, null);
  forgetBackup();
}
