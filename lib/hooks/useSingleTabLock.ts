"use client";

import { useEffect, useRef, useState } from "react";
import { type TabLock, lockDecision, parseLock } from "@/lib/tabLock";

const HEARTBEAT_MS = 2000;

function readLock(key: string): TabLock | null {
  try {
    return parseLock(window.localStorage.getItem(key));
  } catch {
    return null;
  }
}

/**
 * Pilnuje, żeby egzamin był otwarty tylko w jednej karcie.
 *
 * Karta, która pracuje, co 2 s odświeża wpis w localStorage. Nowa karta widzi
 * świeży wpis innej karty i zostaje zablokowana (pracująca działa dalej —
 * odwrotna kolejność pozwalałaby wyrzucić kolegę z egzaminu).
 *
 * Blokada puszcza sama, gdy tamta karta zniknie: przy zwykłym odświeżeniu od razu
 * (wpis kasuje `pagehide`), po awarii przeglądarki w kilka sekund. Gdy obie karty
 * uważają się za pracujące (uśpiona wróciła), zostaje ta, która zaczęła wcześniej.
 *
 * To zabezpieczenie działa w obrębie jednej przeglądarki i profilu. Okno
 * incognito albo inna przeglądarka go nie widzą — tam wejście blokuje serwer
 * (zajęte imię w sesji praktycznej) i wykrywanie utraty fokusa.
 */
export function useSingleTabLock(key: string | null, active: boolean) {
  const [blocked, setBlocked] = useState(false);
  const tabIdRef = useRef<string>("");

  if (tabIdRef.current === "") {
    tabIdRef.current = typeof crypto !== "undefined" ? crypto.randomUUID() : String(Math.random());
  }

  useEffect(() => {
    if (!active || key === null) {
      setBlocked(false);
      return;
    }
    const storageKey = `inf03.lock.${key}`;
    const tabId = tabIdRef.current;
    let since: number | null = null;

    const beat = () => {
      const now = Date.now();
      if (lockDecision(readLock(storageKey), tabId, since, now) === "yield") {
        since = null;
        setBlocked(true);
        return;
      }
      since ??= now;
      setBlocked(false);
      try {
        window.localStorage.setItem(storageKey, JSON.stringify({ tabId, at: now, since } satisfies TabLock));
      } catch {
        /* localStorage niedostępny — blokada po prostu nie działa */
      }
    };
    const release = () => {
      if (readLock(storageKey)?.tabId !== tabId) return;
      try {
        window.localStorage.removeItem(storageKey);
      } catch {
        /* ignorujemy */
      }
    };

    beat();
    const timer = window.setInterval(beat, HEARTBEAT_MS);
    window.addEventListener("pagehide", release);
    window.addEventListener("pageshow", beat);

    return () => {
      window.clearInterval(timer);
      window.removeEventListener("pagehide", release);
      window.removeEventListener("pageshow", beat);
      release();
    };
  }, [key, active]);

  return blocked;
}
