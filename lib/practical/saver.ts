// Autozapis pracy praktycznej: kiedy wysyłać i kiedy wolno napisać „Zapisano”.
// Bez Reacta i bez sieci, więc całość sprawdza tests/js/sprawdzian.test.mjs.

import { retryDelayMs } from "@/lib/exam";

/** Zapis rusza po 3 s przerwy w pisaniu… */
export const SAVE_DEBOUNCE_MS = 3000;
/** …ale przy pisaniu bez przerw najpóźniej po 15 s. */
export const SAVE_MAX_WAIT_MS = 15000;
/** Serwer przyjmuje najwyżej jeden zapis na sekundę. */
const THROTTLED_RETRY_MS = 1200;

/**
 * Wynik wysłania: `throttled` — serwer nic nie zapisał, bo poprzedni zapis był przed chwilą;
 * `retry` — sieć albo serwer; `invalid` — trzeba poprawić pliki; `stop` — praca się skończyła.
 */
export type SendResult = "saved" | "throttled" | "retry" | "invalid" | "stop";
export type SaveStatus = "idle" | "saving" | "saved" | "error";

export type Saver = {
  /** uczeń coś zmienił */
  change: () => void;
  /** spróbuj od razu, np. po powrocie internetu */
  flush: () => void;
  /** czy jest coś, czego serwer nie potwierdził */
  dirty: () => boolean;
  /** koniec zapisów (oddawanie pracy) */
  stop: () => void;
  /** oddanie się nie udało i uczeń pisze dalej */
  resume: () => void;
  /** na ekranie jest dokładnie to, co na serwerze */
  reset: () => void;
};

export function createSaver({
  send,
  onStatus,
}: {
  send: () => Promise<SendResult>;
  onStatus: (status: SaveStatus) => void;
}): Saver {
  // Numer zmiany zamiast flagi „brudne”: znak wpisany W TRAKCIE wysyłania podbija `version`,
  // więc potwierdzenie starszej treści nie udaje, że nowsza też jest zapisana.
  let version = 0;
  let saved = 0;
  let unsavedSince: number | null = null;
  let failures = 0;
  let active = true;
  let inFlight = false;
  let generation = 0;
  let timer: ReturnType<typeof setTimeout> | null = null;

  const clear = () => {
    if (timer !== null) clearTimeout(timer);
    timer = null;
  };
  const plan = (ms: number) => {
    clear();
    if (active) timer = setTimeout(() => void run(), ms);
  };

  async function run(): Promise<void> {
    clear();
    if (!active || inFlight || version === saved) return;
    const mine = generation;
    const sending = version;
    inFlight = true;
    const result = await send().catch((): SendResult => "retry");
    if (mine !== generation) return; // w międzyczasie wczytano pracę od nowa
    inFlight = false;

    if (result === "saved") {
      saved = sending;
      failures = 0;
      unsavedSince = version === saved ? null : Date.now();
      onStatus(version === saved ? "saved" : "saving");
      if (version !== saved) plan(SAVE_DEBOUNCE_MS);
    } else if (result === "throttled") {
      plan(THROTTLED_RETRY_MS);
    } else if (result === "retry") {
      onStatus("error");
      plan(retryDelayMs(failures++));
    } else if (result === "invalid") {
      failures = 0;
      onStatus("error"); // bez ponawiania: następną próbę uruchomi poprawka ucznia
      if (version !== sending) plan(SAVE_DEBOUNCE_MS);
    }
  }

  return {
    change() {
      version++;
      unsavedSince ??= Date.now();
      if (failures > 0) return; // czeka już ponowienie; pisanie nie może go odsuwać
      onStatus("saving");
      if (inFlight) return;
      plan(Math.max(0, Math.min(SAVE_DEBOUNCE_MS, unsavedSince + SAVE_MAX_WAIT_MS - Date.now())));
    },
    flush: () => void run(),
    dirty: () => version !== saved,
    stop() {
      active = false;
      clear();
    },
    resume() {
      active = true;
      void run();
    },
    reset() {
      clear();
      generation++;
      version = 0;
      saved = 0;
      unsavedSince = null;
      failures = 0;
      active = true;
      inFlight = false;
    },
  };
}
