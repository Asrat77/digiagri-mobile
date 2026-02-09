# Setup Notes (Web/Chrome)

Date: 2026-01-27

## Flutter environment
- `flutter doctor` summary:
  - ✅ Flutter 3.38.7 (stable)
  - ✅ Chrome available for web
  - ⚠️ Android toolchain missing SDK 36/BuildTools 28.0.3 (not needed for web)
  - ⚠️ Xcode/CocoaPods missing (not needed for web)

## Repo setup
- Repo: `digiagriapp-mobile`
- Submodules:
  - `smashlibs` (required for `pub get`)
  - `flutter` (present in .gitmodules, not initialized)
- Command used:
  - `git submodule update --init smashlibs`

## Dependencies
- `flutter pub get` succeeded after initializing `smashlibs`.
- Notes from `pub get`:
  - 1 package discontinued.
  - 116 packages have newer versions incompatible with constraints.
  - L10n untranslated messages: es=310, ja=50, sv=3 (see l10n.yaml for report settings).

## Next steps
- Run on Chrome and capture runtime results.

## Chrome run attempt
- Command: `flutter run -d chrome`
- Result: App launched but crashed at startup.
- Error:
  - `DartError: Unsupported operation: Platform._operatingSystem`
  - Stack indicates `smashlibs` uses `Platform.isWindows` / `Platform._operatingSystem`:
    - `package:smashlibs/com/hydrologis/flutterlibs/ui/ui.dart` → `isDesktop`
    - `main.dart` → `_handleLocationPermission`
- Web-only notes:
  - `web/index.html` uses deprecated `FlutterLoader.loadEntrypoint` and `serviceWorkerVersion` variable.
  - Warnings are non-fatal but should be updated for future compatibility.
