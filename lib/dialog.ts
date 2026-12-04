// Okna potwierdzenia i komunikatu zamiast natywnych window.confirm / window.alert.
// Wywołanie zwraca Promise, więc w kodzie wystarczy `if (!(await confirmDialog(…))) return;`.
// Rysuje je jeden <DialogHost /> wpięty w app/layout.tsx; ten moduł trzyma tylko kolejkę.

export type DialogOptions = {
  /** krótki nagłówek okna */
  title?: string;
  /** treść; podwójny enter rozdziela akapity */
  message: string;
  /** napis na przycisku akceptacji */
  confirmLabel?: string;
  /** napis na przycisku anulowania (tylko w potwierdzeniu) */
  cancelLabel?: string;
  /** `danger` — czerwony przycisk i fokus na „Anuluj” (usuwanie, operacje nieodwracalne) */
  tone?: "default" | "danger";
};

export type DialogRequest = DialogOptions & {
  id: number;
  kind: "confirm" | "alert";
  resolve: (ok: boolean) => void;
};

type Listener = (queue: readonly DialogRequest[]) => void;

let queue: DialogRequest[] = [];
let nextId = 1;
const listeners = new Set<Listener>();

const emit = () => {
  for (const l of listeners) l(queue);
};

export function subscribeDialogs(listener: Listener): () => void {
  listeners.add(listener);
  listener(queue);
  return () => {
    listeners.delete(listener);
  };
}

/** Zamyka okno z czoła kolejki i oddaje wynik temu, kto czekał. */
export function settleDialog(id: number, ok: boolean): void {
  const req = queue.find((r) => r.id === id);
  if (!req) return;
  queue = queue.filter((r) => r.id !== id);
  emit();
  req.resolve(ok);
}

function open(kind: DialogRequest["kind"], options: DialogOptions | string): Promise<boolean> {
  const opts = typeof options === "string" ? { message: options } : options;
  // bez zamontowanego okna (np. test bez layoutu) wracamy do natywnego, żeby nie zawiesić akcji
  if (typeof window === "undefined") return Promise.resolve(false);
  if (listeners.size === 0) {
    if (kind === "alert") {
      window.alert(opts.message);
      return Promise.resolve(true);
    }
    return Promise.resolve(window.confirm(opts.message));
  }
  return new Promise<boolean>((resolve) => {
    queue = [...queue, { ...opts, kind, id: nextId++, resolve }];
    emit();
  });
}

/** Pytanie z przyciskami „Anuluj” i akceptacji. `true` = zaakceptowano. */
export function confirmDialog(options: DialogOptions | string): Promise<boolean> {
  return open("confirm", options);
}

/** Komunikat z jednym przyciskiem. */
export async function alertDialog(options: DialogOptions | string): Promise<void> {
  await open("alert", options);
}
