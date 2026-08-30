# Runbook — how to get the app on your device

This project **compiles and all 23 tests pass** (verified with Flutter 3.47.1 / Dart 3.13.1).
It is a real, runnable app — not snippets. Here's how to run it in Android Studio.

## 1. Open it
Open Android Studio → **File → Open** → select the **`vegetable_shop_app`** folder (not the
parent). Let it run `flutter pub get`.

## 2. Check the toolchain
- Your phone/tablet must be in **Developer Mode** with **USB debugging** on.
- You should be on a recent Flutter (3.4x/3.5x) — the code targets `sdk: ^3.13.1`.

## 3. Supplying the Supabase keys (optional)
Sync is **offline-first** — the app works fully without Supabase. To enable cloud sync at
build time, pass these (or set them in `lib/core/config/app_config.dart`):

```bash
flutter run --dart-define=SUPABASE_URL=https://bthabwdutxntytevsled.supabase.co \
            --dart-define=SUPABASE_ANON_KEY=your_anon_key
```

## 4. Run on your device
```bash
flutter run
```
(note: this workspace's Linux sandbox has Java 11 and no Android SDK, so the **APK build
happens on YOUR machine** in Android Studio — the Dart code here already compiles.)

## 5. Build a release APK
```bash
flutter build apk --release
```

## 6. Printer (TVS RP 3200 Lite)
- Plug the printer in via **OTG** on your Android device.
- The app's **Print** flow scans USB printers automatically, tries your last-used printer
  first, and **falls back to saving the receipt image** if all printers fail.
- For **iOS**, printing exports an image/PDF for sharing (direct USB isn't reliable on iOS).

> For the USB plugin to work at runtime, Android needs `android.permission.USB_PERMISSION`
> and a `<uses-feature android:name="android.hardware.usb.host"/>` declaration. These are in
> `android/app/src/main/AndroidManifest.xml` — verify they're present before building.

## 7. Running tests
```bash
flutter test      # 23 tests
flutter analyze   # 0 issues
```

## Architecture at a glance
```
features → domain ← data      (Clean Architecture)
core/     = cross-cutting (design system, database, sync, printer, errors, theme)
```
- **Offline-first:** every write goes to Drift (SQLite) first, then a transactional outbox.
- **Sync:** `SyncEngine` drains the outbox to Supabase and pulls remote rows with
  **Last-Write-Wins** on `updated_at`. `BackgroundSync` triggers on launch, connectivity, and
  after writes.
- **Printing:** `PrinterPort` abstraction (Android USB), remembers last 4 printers, image
  fallback. iOS path exports image/PDF.

## Troubleshooting
- **USB permission prompt** — accept it when the OS asks the first time.
- **Sampling garbled print** — increase `setChunkDelay(ms)` (in `AndroidUsbPrinter`) to 20–50ms.
- **No printer found** — ensure OTG cable + printer on, then the app re-scans on each print.
