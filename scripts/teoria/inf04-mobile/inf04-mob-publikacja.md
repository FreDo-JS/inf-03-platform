**W skrócie:** przed publikacją aplikację testuje się na **fizycznym urządzeniu** (na Androidzie: włączone **opcje programisty** i **debugowanie USB**). Do sklepu wysyła się wersję **Release**, **podpisaną** kluczem dewelopera: na Androidzie jako pakiet **AAB** (Android App Bundle) do **Google Play Console**, na iOS przez **App Store Connect** (wymaga konta Apple Developer i komputera Mac). Potrzebne są: unikalny **identyfikator aplikacji** (np. `pl.szkola.zakupy`), **numer wersji**, ikona, zrzuty ekranu, opis, **polityka prywatności** i deklaracja danych zbieranych przez aplikację.

## Uruchomienie na telefonie z Androidem

1. Telefon: **Ustawienia → Informacje o telefonie → Numer kompilacji** — stuknij **7 razy**, aż pojawi się „Jesteś programistą”.
2. **Ustawienia → System → Opcje programisty → Debugowanie USB** — włącz.
3. Podłącz telefon kablem USB, zaakceptuj na ekranie telefonu klucz RSA komputera.
4. W Visual Studio telefon pojawi się na liście urządzeń (**Android Local Devices**) — wybierz go i naciśnij **F5**.
5. Alternatywa: **debugowanie bezprzewodowe** (Android 11+) przez parowanie kodem w tej samej sieci Wi-Fi.

Sprawdzenie połączenia z linii poleceń: `adb devices`.

**iOS**: wymaga Maca z Xcode (lokalnie lub przez **Pair to Mac** z Visual Studio) i profilu aprowizacji; na fizycznym iPhonie — konto Apple (darmowe pozwala na krótkoterminowe testy).

## Debug a Release

| | Debug | Release |
|---|---|---|
| Cel | praca programisty | publikacja |
| Optymalizacje | wyłączone | włączone (AOT, przycinanie kodu — *trimming*) |
| Rozmiar | duży | mały |
| Debugger, Hot Reload | tak | nie |
| Podpis | kluczem testowym (debug keystore) | **kluczem produkcyjnym** |

Przed publikacją zawsze **przetestuj wersję Release** — przycinanie kodu może usunąć klasy używane np. przez refleksję albo serializację JSON.

## Identyfikator i wersja

W pliku projektu `.csproj`:

```xml
<PropertyGroup>
    <ApplicationTitle>Lista zakupów</ApplicationTitle>
    <ApplicationId>pl.szkola.zakupy</ApplicationId>          <!-- unikalny, niezmienny po publikacji -->
    <ApplicationDisplayVersion>1.2.0</ApplicationDisplayVersion>  <!-- wersja widoczna dla użytkownika -->
    <ApplicationVersion>5</ApplicationVersion>              <!-- numer kompilacji — rośnie z każdym wydaniem -->
</PropertyGroup>
```

| Pojęcie | Android | iOS |
|---|---|---|
| identyfikator | `applicationId` / package name | Bundle Identifier |
| wersja dla użytkownika | `versionName` (1.2.0) | `CFBundleShortVersionString` |
| numer kompilacji | `versionCode` (liczba całkowita, **musi rosnąć**) | `CFBundleVersion` |

Wersjonowanie semantyczne: **MAJOR.MINOR.PATCH**.

## Podpisywanie

Każda aplikacja na Androida musi być **podpisana cyfrowo**. Podpis potwierdza autora i gwarantuje, że aktualizacja pochodzi od tego samego dewelopera.

- **Keystore** — plik z kluczem prywatnym (`.keystore` / `.jks`), chroniony hasłem.
- **Utrata klucza = brak możliwości aktualizacji aplikacji** (chyba że korzystamy z **Play App Signing**, gdzie Google przechowuje klucz wydania, a my podpisujemy kluczem przesyłania).
- Klucza i haseł **nie** umieszcza się w repozytorium.

Visual Studio: prawy klik na projekt → **Publikuj** → **Dystrybucja ad hoc** lub **Google Play** → utworzenie/wybór tożsamości podpisywania → zapis pakietu.

Linia poleceń:

```bash
dotnet publish -f net8.0-android -c Release -p:AndroidKeyStore=true -p:AndroidSigningKeyStore=moj.keystore -p:AndroidSigningKeyAlias=klucz -p:AndroidSigningKeyPass=env:HASLO -p:AndroidSigningStorePass=env:HASLO
```

| Format | Do czego |
|---|---|
| **APK** | instalacja bezpośrednia (testy, dystrybucja poza sklepem — „sideloading”) |
| **AAB** (Android App Bundle) | **wymagany w Google Play**; sklep generuje z niego APK dopasowane do urządzenia (mniejsze) |
| **IPA** | pakiet iOS |

## Publikacja w Google Play

1. Konto **Google Play Console** (jednorazowa opłata rejestracyjna, weryfikacja tożsamości).
2. **Utwórz aplikację**: nazwa, język, darmowa/płatna.
3. **Karta sklepu**: krótki i pełny opis, **ikona 512×512**, grafika promocyjna 1024×500, **zrzuty ekranu** (telefon, tablet).
4. **Zawartość aplikacji**: polityka prywatności (link), **sekcja bezpieczeństwa danych** (jakie dane zbierasz i po co), klasyfikacja treści (ankieta wiekowa), grupa docelowa, reklamy, uprawnienia.
5. **Testy**: wewnętrzne (do 100 testerów), zamknięte, otwarte — nowe konta deweloperów muszą przejść zamknięte testy z grupą testerów przez określony czas przed publikacją produkcyjną.
6. **Wydanie produkcyjne**: przesłanie AAB, informacje o wersji, kraje, ewentualnie wdrażanie etapowe (np. 10% użytkowników).
7. **Weryfikacja** przez Google (od godzin do kilku dni), potem publikacja.

Wymagania techniczne: aktualny **docelowy poziom API** (target SDK) zgodny z wymaganiami Google, poprawne uprawnienia (tylko potrzebne), 64-bitowe biblioteki.

## Publikacja w App Store (w skrócie)

Konto **Apple Developer Program** (opłata roczna), certyfikat dystrybucyjny i profil aprowizacji, rekord aplikacji w **App Store Connect**, przesłanie kompilacji (Xcode / Transporter), testy w **TestFlight**, przegląd przez Apple (ręczny, zgodność z wytycznymi), publikacja.

## Lista kontrolna przed publikacją

- [ ] testy na kilku urządzeniach i rozmiarach ekranu, obie orientacje, tryb jasny i ciemny,
- [ ] testy wersji **Release**, bez sieci i przy wolnej sieci,
- [ ] brak komunikatów debugowania, testowych adresów API, kluczy w kodzie,
- [ ] tylko niezbędne **uprawnienia** z sensownym uzasadnieniem dla użytkownika,
- [ ] ikona, ekran powitalny, nazwa wyświetlana,
- [ ] **polityka prywatności** i zgodność z **RODO** (zgody, usuwanie konta i danych),
- [ ] dostępność: kontrast, rozmiar czcionek, opisy dla czytnika ekranu (`SemanticProperties.Description`),
- [ ] obsługa błędów — aplikacja nie zamyka się przy braku sieci,
- [ ] zwiększony `versionCode` / numer kompilacji.

## Po publikacji

- **Raporty awarii** (Android vitals, Firebase Crashlytics, App Center) i oceny użytkowników.
- **Aktualizacje** — każda z wyższym numerem kompilacji, podpisana tym samym kluczem.
- Analityka (zgodnie ze zgodą użytkownika).
- Wycofanie wadliwej wersji — wstrzymanie wdrażania etapowego.

## Na egzaminie

- Telefon z Androidem: 7× „Numer kompilacji” → Opcje programisty → **Debugowanie USB**.
- Do sklepu: wersja **Release**, **podpisana**; Google Play wymaga **AAB**, APK — do instalacji bezpośredniej.
- `ApplicationId` — unikalny identyfikator (odwrócona domena), `versionCode` musi rosnąć.
- Utrata klucza podpisującego uniemożliwia aktualizacje (chyba że Play App Signing).
- Sklep wymaga ikony, zrzutów, opisu, polityki prywatności i deklaracji danych.

## Sprawdź się

1. Jak włączyć na telefonie z Androidem możliwość uruchamiania aplikacji z Visual Studio?
2. Czym różni się plik APK od AAB i który wysyła się do Google Play?
3. Dlaczego przed publikacją trzeba przetestować wersję Release, a nie tylko Debug?
4. Co się stanie, jeśli zgubisz plik keystore z kluczem, którym podpisano opublikowaną aplikację (bez Play App Signing)?
5. Wymień trzy elementy wymagane na karcie aplikacji w sklepie.

**Odpowiedzi:** 1. Stuknąć 7 razy w „Numer kompilacji”, w Opcjach programisty włączyć Debugowanie USB, podłączyć telefon i zaakceptować klucz komputera. 2. APK to instalowalny pakiet aplikacji; AAB to format publikacyjny, z którego Google Play generuje APK dla konkretnych urządzeń — do Google Play wysyła się AAB. 3. Release jest optymalizowany i przycinany (trimming, AOT), co może ujawnić błędy niewidoczne w Debug. 4. Nie będzie można wydać aktualizacji — nowa wersja musi być podpisana tym samym kluczem. 5. Np. ikona, zrzuty ekranu, opis aplikacji (oraz polityka prywatności, klasyfikacja treści).
