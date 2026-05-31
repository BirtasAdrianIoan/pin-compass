# Pin Compas

Android compass app for saving locations and navigating toward them on foot. Built with Flutter.

![Pin Compas on Android](docs/screenshots/demo.png)

**Package ID:** `bai.pin.compas`  
**Branding:** powered by bai & cursor

## Project goal

Help you mark places (“pins”) with GPS, see how far they are, and which direction to walk—using the phone compass. Designed for low battery use when sensors are not needed continuously.

**Platform:** Android phones only — install via APK for personal use and testing.

## Features

### Compass

- Magnetic compass with **N / E / S / W** labels and heading in degrees.
- **Multiple direction arrows** on the main compass—one per selected pin, each in that pin’s color.

### Saved pins (max 5)

- Add a pin with a **name**; **current GPS** is fetched automatically when the dialog opens (Save stays disabled until location is ready).
- At **5 pins**, adding another is **refused** (delete one first)—no automatic FIFO removal.
- Each pin gets a **unique color** from a fixed palette (colors are not reused while pins exist).
- **Multi-select** via checkboxes; selected pins show arrows on the main compass.
- **Delete** with the **−** button on each row.

### Pin list row

Each saved pin shows:

- Name (bold)
- Date/time (`dd-MMM-yyyy HH:mm:ss`) and GPS coordinates on separate lines
- **Distance** in its own column (`25m` or `3.4km`)—most prominent text
- **Mini compass** with direction toward that pin
- Checkbox and remove control

### Sensor modes (battery)

| Mode | Behavior |
|------|----------|
| **Freeze** | Stops compass and GPS updates; keeps last readings. |
| **Refresh once** | One GPS + compass read, then stops again (default after launch). |
| **Live** | Continuous compass and location updates (uses more battery). |

### Localization

- **English** and **Romanian**—follows the device system language.

### Permissions

- **Location** (fine/coarse)—required for distance, bearing, and adding pins.

## Getting started

### Prerequisites

- Flutter SDK (stable)
- Android SDK and a device or emulator with compass + GPS (physical device recommended)

### Run (debug)

```bash
cd pin_compas
flutter pub get
flutter run
```

### Release APK (share via WhatsApp, etc.)

```bash
flutter build apk --release
```

Output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Install on a device: enable installation from unknown sources, open the APK. If an older build with package `com.example.pin_compas` is installed, uninstall it first—this app uses `bai.pin.compas`.

### App icon

Launcher icons are generated from `assets/icon/app_icon.png` via `flutter_launcher_icons`:

```bash
dart run flutter_launcher_icons
```

## Project layout

```text
lib/
  main.dart                 App entry, theme, localization
  screens/landing_page.dart Main UI and pin/sensor logic
  widgets/                  Compass, pin rows, add-pin dialog, sensor toggle
  models/                   SavedPin, compass targets
  services/                 Pin storage, location
  utils/geo_utils.dart      Distance, bearing, formatting
  l10n/                     EN / RO strings
```

## Tech stack

- Flutter + Material 3
- `flutter_compass`, `geolocator`, `shared_preferences`
- `flutter_localizations` / ARB files

## License

This project is licensed under the [MIT License](LICENSE).

You may fork, modify, and redistribute the code (including in other apps) if you keep the copyright and license notice. There is no warranty. Third-party packages used by the app remain under their own licenses; see Flutter’s license page in the app or `flutter pub licenses`.
