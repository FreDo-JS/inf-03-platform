**W skrócie:** jedna aplikacja .NET MAUI działa na wielu platformach, ale każda ma swoje zwyczaje: inne marginesy, wysokość paska stanu, czcionki, wygląd przycisków, zasady nawigacji. Wygląd dopasowuje się w XAML rozszerzeniem **`OnPlatform`** (wartość zależna od systemu: Android, iOS, WinUI, MacCatalyst) i **`OnIdiom`** (zależna od typu urządzenia: telefon, tablet, komputer). W kodzie C# platformę sprawdza się przez **`DeviceInfo.Platform`**, a kod natywny umieszcza w folderze **`Platforms/`** lub w blokach kompilacji warunkowej **`#if ANDROID`**.

## OnPlatform w XAML

```xml
<Label Text="Witaj"
       FontSize="{OnPlatform Android=18, iOS=20, WinUI=16, Default=18}"
       Margin="{OnPlatform iOS='0,40,0,0', Android='0,10,0,0'}"/>

<Button Text="Zapisz"
        BackgroundColor="{OnPlatform Android='#3DDC84', iOS='#007AFF', Default='#512BD4'}"/>
```

Pełna składnia (gdy wartość jest złożona):

```xml
<ContentPage.Padding>
    <OnPlatform x:TypeArguments="Thickness">
        <On Platform="iOS" Value="0,20,0,0"/>
        <On Platform="Android" Value="0"/>
        <On Platform="WinUI" Value="10"/>
    </OnPlatform>
</ContentPage.Padding>
```

Nazwy platform: **`Android`**, **`iOS`**, **`MacCatalyst`**, **`WinUI`** (Windows), **`Tizen`**. `Default` — wartość dla pozostałych.

## OnIdiom — typ urządzenia

```xml
<Grid ColumnDefinitions="{OnIdiom Phone='*', Tablet='*,*', Desktop='*,*,*'}"/>
<Label FontSize="{OnIdiom Phone=16, Tablet=22, Desktop=18}"/>
<Image HeightRequest="{OnIdiom Phone=120, Default=240}"/>
```

Idiomy: `Phone`, `Tablet`, `Desktop`, `TV`, `Watch`.

## Sprawdzanie platformy w C#

```csharp
if (DeviceInfo.Platform == DevicePlatform.Android)
    lblInfo.Text = "Android";
else if (DeviceInfo.Platform == DevicePlatform.iOS)
    lblInfo.Text = "iOS";
else if (DeviceInfo.Platform == DevicePlatform.WinUI)
    lblInfo.Text = "Windows";

bool telefon = DeviceInfo.Idiom == DeviceIdiom.Phone;
string model = DeviceInfo.Model;              // np. "Pixel 5"
string wersja = DeviceInfo.VersionString;     // wersja systemu
string producent = DeviceInfo.Manufacturer;
bool emulator = DeviceInfo.DeviceType == DeviceType.Virtual;

var ekran = DeviceDisplay.MainDisplayInfo;
double szer = ekran.Width / ekran.Density;    // szerokość w jednostkach niezależnych
DisplayOrientation orientacja = ekran.Orientation;
```

## Kompilacja warunkowa

Kod kompilowany tylko dla jednej platformy:

```csharp
#if ANDROID
    // kod używający API Androida
    var kontekst = Android.App.Application.Context;
#elif IOS
    // kod iOS
#elif WINDOWS
    // kod Windows
#endif
```

Symbole: `ANDROID`, `IOS`, `MACCATALYST`, `WINDOWS`.

## Folder Platforms

```text
Platforms/
├── Android/
│   ├── AndroidManifest.xml     — uprawnienia, nazwa pakietu, minimalna wersja API
│   ├── MainActivity.cs         — główna aktywność
│   └── MainApplication.cs
├── iOS/
│   ├── Info.plist              — uprawnienia (opisy użycia aparatu, lokalizacji)
│   └── AppDelegate.cs
├── MacCatalyst/
└── Windows/
    └── Package.appxmanifest
```

Pliki z tego folderu kompilują się **tylko** dla danej platformy. Można też tworzyć **klasy częściowe** (`partial`) z implementacją dla każdej platformy w osobnym pliku.

## Uprawnienia (permissions)

| Funkcja | Android (`AndroidManifest.xml`) | iOS (`Info.plist`) |
|---|---|---|
| internet | `android.permission.INTERNET` | domyślnie dozwolony (HTTPS) |
| aparat | `CAMERA` | `NSCameraUsageDescription` |
| lokalizacja | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | `NSLocationWhenInUseUsageDescription` |
| mikrofon | `RECORD_AUDIO` | `NSMicrophoneUsageDescription` |
| kontakty | `READ_CONTACTS` | `NSContactsUsageDescription` |
| wibracje | `VIBRATE` | — |

```xml
<!-- AndroidManifest.xml -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.CAMERA" />
```

Uprawnienia „niebezpieczne” (aparat, lokalizacja) trzeba dodatkowo **poprosić w czasie działania**:

```csharp
var status = await Permissions.CheckStatusAsync<Permissions.Camera>();
if (status != PermissionStatus.Granted)
    status = await Permissions.RequestAsync<Permissions.Camera>();
if (status != PermissionStatus.Granted)
{
    await DisplayAlert("Brak zgody", "Aplikacja potrzebuje dostępu do aparatu.", "OK");
    return;
}
```

## Funkcje urządzenia — wspólne API

MAUI udostępnia jednolite API do sprzętu (dawniej Xamarin.Essentials):

| API | Zastosowanie |
|---|---|
| `Geolocation` | lokalizacja GPS |
| `MediaPicker` | zdjęcie z aparatu lub galerii |
| `Accelerometer`, `Gyroscope`, `Compass` | czujniki |
| `Battery` | poziom naładowania, oszczędzanie energii |
| `Connectivity` | stan sieci (Wi-Fi, komórkowa, brak) |
| `Vibration`, `HapticFeedback` | wibracje |
| `Flashlight` | latarka |
| `Clipboard` | schowek |
| `Share` | udostępnianie treści do innych aplikacji |
| `Launcher`, `Browser` | otwarcie adresu / innej aplikacji |
| `PhoneDialer`, `Sms`, `Email` | połączenie, SMS, e-mail |
| `TextToSpeech` | czytanie tekstu na głos |
| `Preferences`, `SecureStorage` | przechowywanie ustawień i sekretów |

```csharp
var lokalizacja = await Geolocation.GetLocationAsync();
if (lokalizacja != null)
    lblGps.Text = $"{lokalizacja.Latitude:F5}, {lokalizacja.Longitude:F5}";

FileResult? zdjecie = await MediaPicker.Default.CapturePhotoAsync();
if (zdjecie != null) imgPodglad.Source = ImageSource.FromFile(zdjecie.FullPath);

await Share.Default.RequestAsync(new ShareTextRequest { Text = "Mój wynik: 95 pkt" });
```

## Różnice w projektowaniu między platformami

| | Android (Material Design) | iOS (Human Interface Guidelines) |
|---|---|---|
| Przycisk „wstecz” | systemowy (gest / przycisk) | w pasku nawigacji, gest przesunięcia od lewej krawędzi |
| Nawigacja główna | szuflada (flyout), dolny pasek | dolny pasek zakładek |
| Tytuł strony | zwykle do lewej | wyśrodkowany lub duży tytuł |
| Czcionka systemowa | Roboto | San Francisco |
| Akcent | pływający przycisk akcji (FAB) | przyciski w pasku nawigacji |
| Wycięcia ekranu | marginesy systemowe | **bezpieczny obszar (safe area)** |

```xml
<!-- iOS: treść poza wycięciem i paskiem stanu -->
<ContentPage xmlns:ios="clr-namespace:Microsoft.Maui.Controls.PlatformConfiguration.iOSSpecific;assembly=Microsoft.Maui.Controls"
             ios:Page.UseSafeArea="True">
```

**Motyw jasny/ciemny**: `{AppThemeBinding Light=White, Dark=Black}` — kolor zależny od ustawień systemu.

## Na egzaminie

- `OnPlatform` — wartość zależna od systemu (`Android`, `iOS`, `WinUI`, `MacCatalyst`, `Default`).
- `OnIdiom` — zależna od urządzenia (`Phone`, `Tablet`, `Desktop`).
- C#: `DeviceInfo.Platform == DevicePlatform.Android`; kompilacja warunkowa `#if ANDROID`.
- Uprawnienia: `AndroidManifest.xml` / `Info.plist` + `Permissions.RequestAsync` w czasie działania.
- Kod natywny w folderze `Platforms/`.

## Sprawdź się

1. Zapisz w XAML margines etykiety: 30 na górze dla iOS, 10 dla Androida, 0 dla pozostałych.
2. Jak w C# sprawdzić, czy aplikacja działa na tablecie?
3. Gdzie dodasz uprawnienie do aparatu dla Androida i co jeszcze trzeba zrobić w kodzie?
4. Czym różni się `OnPlatform` od `OnIdiom`?
5. Jak sprawić, by kolor tła zmieniał się zależnie od trybu jasnego i ciemnego systemu?

**Odpowiedzi:** 1. `Margin="{OnPlatform iOS='0,30,0,0', Android='0,10,0,0', Default='0'}"`. 2. `DeviceInfo.Idiom == DeviceIdiom.Tablet`. 3. W `Platforms/Android/AndroidManifest.xml` (`android.permission.CAMERA`); w kodzie poprosić o zgodę przez `Permissions.RequestAsync<Permissions.Camera>()`. 4. `OnPlatform` rozróżnia system operacyjny, `OnIdiom` — rodzaj urządzenia (telefon, tablet, komputer). 5. `BackgroundColor="{AppThemeBinding Light=White, Dark=Black}"`.
