// Decyzja „kto pracuje”, gdy ten sam egzamin jest otwarty w kilku kartach (useSingleTabLock).

/** `at` = ostatni znak życia karty, `since` = od kiedy karta pracuje. */
export type TabLock = { tabId: string; at: number; since: number };

/** Tyle milczenia oznacza, że karty już nie ma (awaria, zamknięcie bez pożegnania). */
export const LOCK_STALE_MS = 6000;

export function parseLock(raw: string | null): TabLock | null {
  if (raw === null) return null;
  try {
    const v: unknown = JSON.parse(raw);
    if (typeof v !== "object" || v === null) return null;
    const { tabId, at, since } = v as { tabId?: unknown; at?: unknown; since?: unknown };
    if (typeof tabId !== "string" || typeof at !== "number") return null;
    return { tabId, at, since: typeof since === "number" ? since : at };
  } catch {
    return null;
  }
}

/**
 * `mySince` = od kiedy pracuje ta karta (null = jeszcze nie pracuje).
 * Świeży wpis innej karty wygrywa, chyba że to my zaczęliśmy wcześniej.
 */
export function lockDecision(lock: TabLock | null, tabId: string, mySince: number | null, now: number): "work" | "yield" {
  if (lock === null || lock.tabId === tabId || now - lock.at >= LOCK_STALE_MS) return "work";
  if (mySince === null) return "yield";
  if (lock.since !== mySince) return lock.since < mySince ? "yield" : "work";
  return lock.tabId < tabId ? "yield" : "work";
}
