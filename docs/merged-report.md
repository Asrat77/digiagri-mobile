# DigiAgriApp Combined Report

This document merges all current setup, exploration, and integration findings into a single shareable report.

---

## Task Report (100001–102024)

# DigiAgriApp Frontend + API Contract Analysis Report

This report summarizes deliverables and findings for tasks 100001–102024. It is written for team sharing and focuses on reproducible observations rather than individual setup issues.

## 100001 DigiAgriApp Frontend (Epic)

**Status:** In progress (initial setup + exploration complete)

**Artifacts (local):**
- `docs/setup-notes.md`
- `docs/architecture.md`
- `docs/dependencies.md`
- `docs/navigation.md`
- `docs/diagrams/architecture.puml`
- `docs/integration-notes.md`

## 101010 Clone and Run the Flutter Client

**Status:** Partially complete

**What was done:**
- Repository cloned locally.
- Web/Chrome run attempted.
- Web run initially failed due to an unsupported `dart:io` Platform call in a submodule.

**Key outcome:**
- After a web guard was added in the `smashlibs` submodule, the app booted on Chrome.
- A subsequent error appeared after location permission: preferences failed to load on web.

## 101011 Clone the DigiAgriApp Flutter Client Repository

**Status:** Done

**Output:**
- Repo cloned to `/Users/asrat/HOME/turmi/digiagriapp-mobile`.

## 101012 Install Flutter SDK and Required Dependencies

**Status:** Done

**Output:**
- Flutter SDK installed and detected by `flutter doctor` for Web/Chrome.
- `flutter pub get` initially failed due to a missing submodule dependency (`smashlibs`).
- Submodule initialized and `flutter pub get` completed.

## 101013 Run Flutter App On Target Platforms

**Status:** Blocked (resolved for initial web boot, pending API integration)

**Findings:**
- **Crash on Web:** `Platform._operatingSystem` usage in `smashlibs` caused a crash on Chrome.
- **Fix applied:** Web guard added so `Platform.*` is not executed when `kIsWeb` is true.
- **Next blocker:** After allowing location access, preferences failed to load on web due to `path_provider` not being supported in web cache logic.
- **Mitigation applied:** Introduced a web cache implementation using `sembast_web` (IndexedDB), and switched cache initialization by platform.

**Current behavior:**
- App boots on Chrome.
- Login and sign-up prompt for server URL as expected, but backend endpoints are not compatible yet.

## 101014 Document Any Platform-Specific Setup Issues

**Status:** Done

**Output:**
- `docs/setup-notes.md` includes:
  - Submodule setup requirements
  - Web crash cause and fix
  - Preferences error cause and fix

## 101020 Explore Project Structure

**Status:** Done

**Output:**
- `docs/architecture.md` with high-level folder and module structure.

## 101021 Identify Key Folders

**Status:** Done

**Key folders identified:**
- `lib/org/digiagriapp/api/`
- `lib/org/digiagriapp/core/`
- `lib/org/digiagriapp/widgets/`

**Reference:** `docs/architecture.md`

## 101022 Create High-Level Architecture Diagram

**Status:** Done

**Output:**
- `docs/diagrams/architecture.puml`

## 101023 List all external packages and their purposes

**Status:** Done

**Output:**
- `docs/dependencies.md`

## 101024 Document navigation flow between screens

**Status:** Done

**Output:**
- `docs/navigation.md`

---

## 102000 API Contract Analysis (Feature)

**Status:** In progress

## 102010 Identify API Endpoints Used by Flutter Client

**Status:** Done (high-level)

**Output:**
- Summary recorded in `docs/integration-notes.md`

## 102011 List All API Calls Made by The Client

**Status:** Partial

**Output:**
- High-level endpoint families listed in `docs/integration-notes.md`

**Gap:**
- Full inventory of all endpoint templates from `api_connection.dart` not yet enumerated in a dedicated doc.

## 102012 Capture Request/Response Formats For Each Endpoint

**Status:** Not started

**Gap:**
- Requires inspection of model serialization and API response usage across screens.

## 102013 Document Authentication Flow

**Status:** Not started

**Gap:**
- Auth flow details should include:
  - `POST /api/rest-auth/login/` token flow
  - `GET /api/rest-auth/user/`
  - Token header format (`Authorization: TOKEN <token>`)

## 102014 Map API Endpoints to Corresponding UI Components

**Status:** Not started

**Gap:**
- Requires tracing API usage in UI screens/widgets.

## 102020 Compare With Existing NodeJS Backend

**Status:** Done (high-level)

**Output:**
- `docs/integration-notes.md`

## 102021 Review Current Express Routes and Data Models

**Status:** Done

**Output:**
- Current routes captured:
  - `/api/auth`
  - `/api/user`
  - `/api/farmer`
  - `/api/contract`

**Reference:** `docs/integration-notes.md`

## 102022 Identify Mismatches in Schema or Route Structure

**Status:** Done (high-level)

**Key mismatch:**
- Flutter client expects a FEM-style API (`/api/rest-auth/*`, `/api/v1/farms/*` with nested resources).
- Backend exposes only `/api/auth`, `/api/user`, `/api/farmer`, `/api/contract`.

## 102023 Propose Adjustments or Adapters Needed

**Status:** Done

**Options:**
- **Option A (recommended):** Add a compatibility layer in the backend to match FEM endpoints.
- **Option B:** Refactor Flutter client to use existing backend routes.

## 102024 Document Integration Strategy

**Status:** Done (high-level)

**Output:**
- `docs/integration-notes.md` summarizes the strategy options and the mismatch findings.

---

## Actionable Next Steps (Suggested)

1. Complete 102011–102014 by producing:
   - Full endpoint inventory (method + path)
   - Request/response shapes (from models and API usage)
   - Auth flow documentation
   - UI-to-endpoint mapping
2. Decide integration path:
   - Implement FEM-compatible routes in backend (faster for Flutter reuse), or
   - Refactor Flutter client to the existing `/api/*` schema (larger UI/logic changes)

---

## Setup Notes (Web/Chrome)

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

---

## Architecture Overview (High-Level)

# Architecture Overview (High-Level)

## Entry point
- `lib/main.dart`
  - App root widget: `FemFieldsApp`
  - Initial screen: `WelcomeWidget`
  - Main screen after init: `FemHomePage`

## Key packages / layers (by folder)
- `lib/org/digiagriapp/api/`
  - API connection + models
- `lib/org/digiagriapp/core/`
  - Core models, caching, utilities, and shared logic
- `lib/org/digiagriapp/widgets/`
  - UI widgets and screens

## Providers / State
- `main.dart` configures multiple `ChangeNotifierProvider`s:
  - `FemProjectState`, `GenericReloader`, `FemGpsState`, `GpsState`,
    `FemSelectionState`, `SmashMapBuilder`, `SmashMapState`,
    `GeometryEditorState`, `FormUrlItemsState`, `CameraState`

## Primary UI flow (observed)
1. `WelcomeWidget` handles initialization steps (permissions, preferences, GPS)
2. `FemHomePage` displays farms and navigation to fields & settings

---

## Dependencies Overview

# Dependencies Overview

Source: `pubspec.yaml`

## Local/Path Dependencies
- `smashlibs` (path: `./smashlibs/`)

## Core Dependencies (selected)
- State management: `provider`
- HTTP/Networking: `http`
- Storage/DB: `sembast`
- Localization: `flutter_localizations`, `intl`
- Maps/Geo: `flutter_map`, `geolocator`, `proj4dart`, `mapsforge_flutter`, `geojson_vi`
- Media: `image_picker`, `video_player`, `cached_network_image`
- UI: `flutter_svg`, `fl_chart`, `flutter_markdown`, `flutter_slidable`

## Notes
- `intl` pinned via `dependency_overrides: 0.20.2`
- `flutter_markdown` is discontinued (per `pub get` output)

---

## Navigation Notes (Initial Pass)

# Navigation Notes (Initial Pass)

## App root
- `MaterialApp` is created in `lib/main.dart`
- `home` is set to `WelcomeWidget`

## Observed navigation usage
- Predominantly `Navigator.push` with `MaterialPageRoute`
- No global `routes:` map or `onGenerateRoute` found in `main.dart`

## Key navigation points (examples)
- `WelcomeWidget` → `FemHomePage` (after init)
- `FemHomePage`:
  - Settings: `ServerSettings` (settings.dart)
  - Create account: `CreateAccountPage`
  - Farms → fields list: `FieldsListPage`

## Screens / Widgets of interest
- `lib/org/digiagriapp/widgets/fields/`:
  - `FieldsListPage`, `FieldPage`, `SubfieldPage`, `RowPage`, `PlantPage`
- `lib/org/digiagriapp/widgets/experiment/`:
  - `ExperimentPage`
- `lib/org/digiagriapp/widgets/settings.dart`

---

## Backend ↔ Flutter Integration Notes

# Backend ↔ Flutter Integration Notes

## Backend (Agrifin-tech)
**Base routes**
- `/api/auth` (GET isAuth, POST login, DELETE logout)
- `/api/user` (CRUD; update/delete TODO)
- `/api/farmer` (CRUD; most handlers TODO)
- `/api/contract` (CRUD; most handlers TODO)

**DB**
- PostgreSQL via `pg` pool (`config/db.js`)
- Only `auth` and `user` controllers run SQL queries right now

## Flutter client (DigiAgriApp)
The Flutter client expects a **FEM-style API** with **versioned** and **nested** farm/field resources.

**Base pattern**
```
/v1/farms/...
```

**Examples of expected endpoints**
```
/v1/farms/
/v1/farms/{farmId}/fields/
/v1/farms/{farmId}/fields/{fieldId}/subfields/
/v1/farms/{farmId}/fields/{fieldId}/rows/
/v1/farms/{farmId}/fields/{fieldId}/plants/
/v1/farms/{farmId}/fields/{fieldId}/observations/
... (charts, measures, treatments, operations, materials, images, sensors, etc.)
```

## Integration gap
- Current backend does **not** expose the farm/field/plant hierarchy or `/v1/` routes
- Backend focuses on `auth`, `user`, `farmer`, `contract`
- Flutter relies on a much broader, nested FEM API surface

## Integration options
### Option A — Backend adapts to Flutter (recommended)
- Implement FEM-compatible routes in backend (`/v1/farms/...`)
- Map to current DB or extend schema accordingly
- Minimal changes required in Flutter

### Option B — Flutter adapts to backend
- Rewrite Flutter `api_connection.dart` to call `/api/*` endpoints
- Refactor UI/flows that assume farms/fields/plants
- Significantly larger change surface

## Recommendation
**Option A** is more practical: add a thin FEM-compatible API layer to the backend to match Flutter’s expectations.
