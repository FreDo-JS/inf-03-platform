// Wspólne dla testu i praktyki: co zrobić, gdy sieć albo serwer zawiodą w trakcie egzaminu.
// Bez Reacta, więc całość sprawdza tests/js/sprawdzian.test.mjs.

type MaybeError = { code?: unknown; message?: unknown } | null | undefined;

const codeOf = (err: MaybeError): string => (typeof err?.code === "string" ? err.code : "");

/** Czy błąd to nasz wyjątek z bazy o podanej nazwie, np. "already_submitted". */
export function isError(err: MaybeError, ...names: string[]): boolean {
  const msg = typeof err?.message === "string" ? err.message : "";
  return names.some((n) => msg.includes(n));
}

/** Funkcji nie ma w bazie — zwykle nowa wersja strony działa jeszcze bez najnowszej migracji. */
export function isMissingFunction(err: MaybeError): boolean {
  return ["PGRST202", "42883"].includes(codeOf(err));
}

/** Kolumny lub tabeli nie ma w bazie (jak wyżej). */
export function isMissingColumn(err: MaybeError): boolean {
  return ["42703", "42P01", "PGRST204", "PGRST205"].includes(codeOf(err));
}

// Klasy błędów, w których powtórka nic nie zmieni: złe dane, naruszona reguła, brak uprawnień,
// wyjątek z naszej funkcji. PGRST000–003 to kłopoty PostgREST z bazą, więc te ponawiamy.
const FINAL_CODE = /^(0A|2|42|P0|PGRST(?!00[0-3]))/;

/** Brak sieci, przeciążenie, limit zapytań na serwerze: ta sama prośba za chwilę może się udać. */
export function isRetryable(err: MaybeError): boolean {
  return err !== null && err !== undefined && !FINAL_CODE.test(codeOf(err));
}

const RETRY_STEPS_MS = [1000, 2000, 4000, 8000, 15000] as const;

/**
 * Odstęp przed kolejną próbą: 1, 2, 4, 8 i dalej po 15 s, każdy ±50%. Losowość jest tu
 * najważniejsza — bez niej cała klasa ponawiałaby w tej samej chwili i znów zatkała serwer.
 */
export function retryDelayMs(attempt: number, random: number = Math.random()): number {
  const step = RETRY_STEPS_MS[Math.min(Math.max(Math.trunc(attempt), 0), RETRY_STEPS_MS.length - 1)] ?? 15000;
  return Math.round(step * (0.5 + random));
}

/** Odstęp cyklicznego pytania z rozrzutem ±15%, żeby 30 przeglądarek nie pytało równo. */
export function jitterMs(ms: number, random: number = Math.random()): number {
  return Math.round(ms * (0.85 + 0.3 * random));
}

const DEVICE_KEY = "inf03.device";
const DEVICE_RE = /^[0-9a-f-]{36}$/;
let memoryDevice: string | null = null;

/**
 * Losowy numer tej przeglądarki. Cała szkoła wychodzi do internetu jednym adresem, więc bez
 * niego błędne PIN-y jednej osoby blokowałyby całą klasę. Nie zawiera danych ucznia ani komputera.
 */
export function deviceId(): string {
  try {
    const saved = window.localStorage.getItem(DEVICE_KEY);
    if (saved !== null && DEVICE_RE.test(saved)) return saved;
  } catch {
    /* pamięć przeglądarki niedostępna — numer zostaje do zamknięcia karty */
  }
  memoryDevice ??= crypto.randomUUID();
  try {
    window.localStorage.setItem(DEVICE_KEY, memoryDevice);
  } catch {
    /* jak wyżej */
  }
  return memoryDevice;
}
