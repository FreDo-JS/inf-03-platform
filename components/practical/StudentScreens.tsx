"use client";

// Ekrany ucznia przed pracą i po niej. Całą logikę trzyma PracticalStudent.

import type { ReactNode } from "react";
import { PinInput } from "@/components/tests/PinInput";
import { RetryNotice } from "@/components/tests/RetryNotice";
import { withoutTaskAssets } from "@/lib/practical/assets";
import { PRACTICAL_LIMITS } from "@/lib/practical/validation";
import { formatClock } from "@/lib/tests";
import { LIMITS } from "@/lib/validation";
import type { AttemptState, PracticalEndedReason } from "@/types/practical";
import { ArrowRight, CircleCheckBig, RotateCcw, Timer, User } from "lucide-react";

/** Karta na środku strony: komunikat z ikoną i ewentualnym przyciskiem. */
export function MessageCard({ icon, title, children }: { icon?: ReactNode; title: string; children?: ReactNode }) {
  return (
    <div className="card mx-auto max-w-lg animate-fade-up p-6 text-center sm:p-8">
      {icon}
      <h1 className="mt-4 text-2xl font-bold">{title}</h1>
      {children}
    </div>
  );
}

/** Wczytywanie rozpoczętej pracy. Dostępu nie kasujemy, choćby serwer długo milczał. */
export function ConnectingScreen({
  retryAt,
  onNow,
  onGiveUp,
}: {
  retryAt: number | null;
  onNow: () => void;
  onGiveUp: () => void;
}) {
  return (
    <MessageCard title="Wczytuję Twoją pracę">
      {retryAt === null ? (
        <p className="mt-2 animate-pulse text-muted">Chwileczkę…</p>
      ) : (
        <>
          <RetryNotice
            className="mt-4"
            at={retryAt}
            text="Serwer nie odpowiada. Praca jest bezpieczna, wczytam ją, gdy wróci połączenie."
            onNow={onNow}
          />
          <button type="button" className="btn-ghost mt-4 w-full" onClick={onGiveUp}>
            To nie moja praca, wpisuję PIN
          </button>
        </>
      )}
    </MessageCard>
  );
}

/** Po awarii przeglądarki: na tym komputerze jest czyjaś rozpoczęta praca. */
export function BackupScreen({ name, onResume, onForget }: { name: string; onResume: () => void; onForget: () => void }) {
  return (
    <MessageCard
      icon={<RotateCcw size={36} className="mx-auto text-accent" aria-hidden />}
      title={`Rozpoczęta praca: ${name}`}
    >
      <p className="mt-2 text-muted">Kod jest zapisany, ale czas sesji płynie dalej.</p>
      <button type="button" className="btn-primary mt-6 w-full py-3" onClick={onResume}>
        To moja praca, wracam do niej
      </button>
      <button type="button" className="btn-ghost mt-3 w-full" onClick={onForget}>
        To nie ja, wpisuję PIN
      </button>
    </MessageCard>
  );
}

export function JoinScreen({
  pin,
  name,
  error,
  joining,
  pinShake,
  onPin,
  onName,
  onSubmit,
}: {
  pin: string;
  name: string;
  error: string | null;
  joining: boolean;
  /** rośnie po każdym złym PIN-ie — pole zaczyna wtedy od nowa */
  pinShake: number;
  onPin: (v: string) => void;
  onName: (v: string) => void;
  onSubmit: (e: React.FormEvent) => void;
}) {
  return (
    <div className="mx-auto max-w-md animate-fade-up">
      <div className="card p-6 sm:p-8">
        <div className="text-center">
          <h1 className="mt-2 text-2xl font-bold tracking-tight">Egzamin praktyczny</h1>
          <p className="mt-2 text-sm text-muted">Wpisz PIN sesji od nauczyciela i swoje imię.</p>
        </div>

        <form onSubmit={onSubmit} className="mt-7 space-y-5" noValidate>
          <div>
            <p className="label text-center">PIN sesji</p>
            <PinInput
              key={pinShake}
              value={pin}
              onChange={onPin}
              disabled={joining}
              invalid={error !== null && pinShake > 0}
              autoFocus
            />
          </div>
          <div>
            <label htmlFor="practical-name" className="label">
              Imię
            </label>
            <input
              id="practical-name"
              className="input py-3 text-base"
              value={name}
              onChange={(e) => onName(e.target.value)}
              maxLength={PRACTICAL_LIMITS.studentName.max}
              placeholder="np. Ania K."
              autoComplete="given-name"
            />
          </div>
          {error && (
            <p className="alert-error" role="alert">
              {error}
            </p>
          )}
          <button
            type="submit"
            className="btn-primary w-full py-3"
            disabled={joining || pin.length !== LIMITS.pinLength || name.trim().length < 2}
          >
            {joining ? (
              "Dołączanie…"
            ) : (
              <>
                Dołącz do sesji <ArrowRight size={16} aria-hidden />
              </>
            )}
          </button>
        </form>
        <p className="mt-5 text-center text-xs leading-relaxed text-muted">
          Pracujesz w przeglądarce: arkusz, edytor kodu i podgląd strony. Wszystko zapisuje się automatycznie.
        </p>
      </div>
    </div>
  );
}

export function LobbyScreen({
  state,
  resumed,
  leaveLimit,
  remainingSec,
  notice,
  sending,
  onStart,
}: {
  state: AttemptState;
  /** uczeń już wcześniej zaczął pisać (odświeżenie, awaria, przywrócenie przez nauczyciela) */
  resumed: boolean;
  leaveLimit: number;
  remainingSec: number | null;
  notice: string | null;
  /** czas minął, praca właśnie się oddaje */
  sending: ReactNode;
  onStart: () => void;
}) {
  const active = state.session.status === "active";
  return (
    <div className="mx-auto max-w-lg animate-fade-up">
      <div className="card p-6 text-center sm:p-8">
        <p className="eyebrow">{"// poczekalnia"}</p>
        <h1 className="mt-2 text-2xl font-bold">{state.task.title}</h1>
        <p className="mt-1 text-sm text-muted">{state.task.summary}</p>
        <div className="mt-4 flex flex-wrap justify-center gap-2">
          <span className="chip">
            <User size={12} aria-hidden /> {state.studentName}
          </span>
          <span className="chip">
            <Timer size={12} aria-hidden />{" "}
            {active && remainingSec !== null ? `zostało ${formatClock(remainingSec)}` : `${state.session.minutes} min`}
          </span>
          <span className="chip">pliki: {withoutTaskAssets(state.task.files, state.task.files).length}</span>
        </div>

        {sending ??
          (active ? (
            <>
              <div className="alert-ok mt-6 text-left">
                {resumed
                  ? "Twój kod jest zapisany. Po kliknięciu poniżej wrócisz do niego w trybie pełnoekranowym."
                  : "Nauczyciel rozpoczął egzamin. Po kliknięciu poniżej strona przejdzie w tryb pełnoekranowy."}
              </div>
              <ul className="mt-4 space-y-1 text-left text-sm text-muted">
                <li>• Wyjście z pełnego ekranu, zmiana karty i przejście do innego okna są rejestrowane.</li>
                {leaveLimit > 0 && <li>• Opuszczenie nr {leaveLimit} odda pracę automatycznie.</li>}
                <li>• Czas liczy serwer — zmiana zegara w komputerze nic nie daje.</li>
                <li>• Kod zapisuje się sam — po odświeżeniu strony wracasz do swojej pracy.</li>
              </ul>
              <button type="button" className="btn-primary mt-6 w-full py-3" onClick={onStart}>
                {resumed ? "Wracam do pracy ▶" : "Rozpocznij pracę ▶"}
              </button>
            </>
          ) : (
            <p className="mt-6 animate-pulse text-muted">Czekaj na rozpoczęcie przez nauczyciela…</p>
          ))}
        {notice && <p className="alert-error mt-4 text-left">{notice}</p>}
      </div>
    </div>
  );
}

/** Zdanie o tym, jak praca się skończyła. `lost` = ostatnie zmiany nie dotarły na serwer. */
export function endingNote(reason: PracticalEndedReason | null, lost: boolean, lastSavedAt: string | null): string | null {
  if (lost) {
    const at = lastSavedAt === null ? null : new Date(lastSavedAt).toLocaleTimeString("pl-PL");
    return `Sesja skończyła się, zanim dotarły Twoje ostatnie zmiany. ${
      at === null ? "Na serwerze jest wersja startowa." : `Na serwerze jest wersja z godziny ${at}.`
    } Powiedz o tym nauczycielowi.`;
  }
  if (reason === "teacher_ended") return "Nauczyciel zakończył sesję. Praca jest zapisana.";
  if (reason === "tab_switch")
    return "Praca zakończyła się przez opuszczenie okna egzaminu. Jeśli to pomyłka, zawołaj nauczyciela: może ją przywrócić, a wtedy ten ekran sam wróci do pracy.";
  if (reason === "time_up") return "Czas minął, praca oddała się sama.";
  return null;
}

export function SubmittedScreen({
  studentName,
  note,
  warn,
  resetIn,
  onRelease,
}: {
  studentName: string;
  note: string | null;
  warn: boolean;
  /** sekundy do powrotu na ekran PIN-u */
  resetIn: number;
  onRelease: () => void;
}) {
  // Bez linku do wyniku: praca siedzi w bazie, ocenę pokazuje nauczyciel.
  return (
    <MessageCard icon={<CircleCheckBig size={40} className="mx-auto text-accent" aria-hidden />} title="Praca oddana">
      <p className="mt-2 text-muted">{studentName}, wynik ogłosi nauczyciel po sprawdzeniu.</p>
      {note && <p className={`mt-4 text-left ${warn ? "alert-warn" : "alert-ok"}`}>{note}</p>}
      <p className="mt-6 text-sm text-muted">
        Ekran wróci do wyboru egzaminu za <span className="font-mono text-accent">{resetIn}</span> s.
      </p>
      <button type="button" className="btn-primary mt-4 w-full py-3" onClick={onRelease}>
        Gotowe — zwolnij komputer
      </button>
    </MessageCard>
  );
}
