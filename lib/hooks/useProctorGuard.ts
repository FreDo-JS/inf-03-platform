"use client";

import { useCallback, useEffect, useRef, useState } from "react";

export type ProctorKind = "tab" | "focus" | "fullscreen";

export const PROCTOR_LABEL: Record<ProctorKind, string> = {
  tab: "przełączenie karty",
  focus: "przejście do innego okna",
  fullscreen: "wyjście z trybu pełnoekranowego",
};

/** Powiadomienie systemu potrafi zabrać fokus na moment — liczy się dopiero dłuższa nieobecność. */
const FOCUS_GRACE_MS = 3000;
/** Tyle czasu jest na powrót na pełny ekran (przypadkowy Esc albo F11). */
export const FULLSCREEN_GRACE_SEC = 10;

const hasLeft = (): boolean =>
  document.hidden || (!document.hasFocus() && !(document.activeElement instanceof HTMLIFrameElement));

/**
 * Nadzór nad uczniem w trakcie podejścia — wspólny dla części teoretycznej
 * (moduł Testy) i praktycznej.
 *
 * Wykrywa trzy sygnały:
 *  - `visibilitychange` → przełączenie karty lub zminimalizowanie okna; liczy się od razu,
 *  - `blur` okna → przejście do innego okna albo drugiego monitora, także gdy karta
 *    pozostaje widoczna; liczy się, gdy fokus nie wróci w ciągu 3 s,
 *  - wyjście z trybu pełnoekranowego; liczy się, gdy uczeń nie wróci w ciągu 10 s.
 *
 * Jedna nieobecność to jedno naruszenie, choćby składała się z kilku sygnałów. Odświeżenie
 * strony nie jest opuszczeniem. O tym, co z naruszenia wynika (ostrzeżenie, wstrzymanie,
 * oddanie pracy), decyduje strona wywołująca razem z serwerem — hook tylko zgłasza.
 *
 * UCZCIWE ZASTRZEŻENIE: to wykrywa zachowanie TEJ przeglądarki. Nie wykryje
 * telefonu obok, drugiego komputera ani kartki pod ławką. To sygnał dla
 * nauczyciela, nie blokada ściągania — pełną kontrolę daje Safe Exam Browser.
 */
export function useProctorGuard({
  active,
  onViolation,
  watchFullscreen = true,
}: {
  active: boolean;
  onViolation: (kind: ProctorKind) => void;
  watchFullscreen?: boolean;
}) {
  const [showWarning, setShowWarning] = useState(false);
  const [lastKind, setLastKind] = useState<ProctorKind>("tab");
  /** sekundy na powrót na pełny ekran; null = nic nie odliczamy */
  const [fullscreenLeft, setFullscreenLeft] = useState<number | null>(null);
  const violationRef = useRef(onViolation);

  useEffect(() => {
    violationRef.current = onViolation;
  }, [onViolation]);

  useEffect(() => {
    // Nasłuch tylko w trakcie aktywnego podejścia — poza nim (mapa, lista
    // testów, panel) nic się nie dzieje.
    if (!active) return;

    /** trwa nieobecność, która została już policzona */
    let away = false;
    /** strona jest właśnie zamykana lub odświeżana — ukrycie karty nic wtedy nie znaczy */
    let leaving = false;
    let blurTimer: number | null = null;
    let fullscreenDeadline: number | null = null;

    const stopFullscreen = () => {
      fullscreenDeadline = null;
      setFullscreenLeft(null);
    };

    const register = (kind: ProctorKind) => {
      // ostrzeżenie prowadzi z powrotem na pełny ekran, więc osobne odliczanie jest zbędne
      stopFullscreen();
      setLastKind(kind);
      setShowWarning(true);
      violationRef.current(kind);
    };

    const registerAbsence = (kind: "tab" | "focus") => {
      if (away || leaving) return;
      away = true;
      register(kind);
    };

    const checkBack = () => {
      if (!hasLeft()) away = false;
    };

    const onVisibility = () => {
      if (document.hidden) registerAbsence("tab");
      else checkBack();
    };

    const onBlur = () => {
      if (blurTimer !== null) window.clearTimeout(blurTimer);
      blurTimer = window.setTimeout(() => {
        blurTimer = null;
        if (hasLeft()) registerAbsence(document.hidden ? "tab" : "focus");
      }, FOCUS_GRACE_MS);
    };

    const onFocus = () => {
      if (blurTimer !== null) window.clearTimeout(blurTimer);
      blurTimer = null;
      checkBack();
    };

    const onFullscreen = () => {
      if (document.fullscreenElement !== null) stopFullscreen();
      else if (!away && !leaving) {
        fullscreenDeadline = Date.now() + FULLSCREEN_GRACE_SEC * 1000;
        setFullscreenLeft(FULLSCREEN_GRACE_SEC);
      }
    };

    const onPageHide = () => {
      leaving = true;
    };
    const onPageShow = () => {
      leaving = false;
    };

    const timer = window.setInterval(() => {
      if (away) checkBack();
      if (fullscreenDeadline === null) return;
      const left = Math.ceil((fullscreenDeadline - Date.now()) / 1000);
      if (left <= 0) register("fullscreen");
      else setFullscreenLeft(left);
    }, 500);

    document.addEventListener("visibilitychange", onVisibility);
    window.addEventListener("blur", onBlur);
    window.addEventListener("focus", onFocus);
    window.addEventListener("pagehide", onPageHide);
    window.addEventListener("pageshow", onPageShow);
    if (watchFullscreen) document.addEventListener("fullscreenchange", onFullscreen);
    return () => {
      window.clearInterval(timer);
      if (blurTimer !== null) window.clearTimeout(blurTimer);
      setFullscreenLeft(null);
      document.removeEventListener("visibilitychange", onVisibility);
      window.removeEventListener("blur", onBlur);
      window.removeEventListener("focus", onFocus);
      window.removeEventListener("pagehide", onPageHide);
      window.removeEventListener("pageshow", onPageShow);
      if (watchFullscreen) document.removeEventListener("fullscreenchange", onFullscreen);
    };
  }, [active, watchFullscreen]);

  const dismissWarning = useCallback(() => setShowWarning(false), []);

  return { showWarning, dismissWarning, lastKind, fullscreenLeft };
}
