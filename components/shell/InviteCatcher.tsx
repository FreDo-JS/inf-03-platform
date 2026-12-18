"use client";

import { usePathname, useRouter } from "next/navigation";
import { useEffect } from "react";

const CEL = "/admin/haslo";

/**
 * Przechwytuje link z mejla (zaproszenie, reset hasła) na dowolnej stronie.
 *
 * Supabase odsyła po weryfikacji pod adres ustawiony jako Site URL — zwykle
 * stronę główną — dołączając dane sesji po krzyżyku (#access_token=…) albo jako
 * ?code=… . Bez tego przekierowania użytkownik ląduje na mapie nauki, token
 * przepada i nie ma gdzie ustawić hasła. Przenosimy go razem z tokenem na
 * stronę ustawiania hasła.
 */
export function InviteCatcher() {
  const router = useRouter();
  const pathname = usePathname();

  useEffect(() => {
    if (pathname === CEL) return;

    const hash = window.location.hash;
    const query = new URLSearchParams(window.location.search);
    const hashParams = new URLSearchParams(hash.replace(/^#/, ""));
    const typ = hashParams.get("type") ?? query.get("type");

    const dozwolonyTyp = typ === "invite" || typ === "recovery" || typ === "signup";
    const maHashToken = hashParams.has("access_token") && hashParams.has("refresh_token") && dozwolonyTyp;
    const maKodPkce = query.has("code") && (dozwolonyTyp || typ === null);

    if (maHashToken || maKodPkce) {
      router.replace(`${CEL}${window.location.search}${hash}`);
    }
  }, [pathname, router]);

  return null;
}
