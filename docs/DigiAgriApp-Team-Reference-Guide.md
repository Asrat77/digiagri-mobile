# DigiAgriApp Technical Reference Guide

**For Team Use** | Tasks 100001–102024

---

## Executive Summary

This guide consolidates findings from the initial setup and exploration of the DigiAgriApp Flutter client. It documents the project structure, technical requirements, web platform considerations, and the integration strategy between the Flutter frontend and the Node.js backend.

**Key Finding**: The Flutter client expects a FEM-style REST API with specific authentication and nested resource endpoints. The current backend exposes a different route structure, requiring an adapter layer or backend extension.

---

## 1. Flutter Client Setup

### 1.1 Repository Structure
```
digiagriapp-mobile/
├── lib/
│   ├── org/digiagriapp/
│   │   ├── api/          # API connection + models
│   │   ├── core/         # Core logic, caching, utilities
│   │   └── widgets/      # UI screens and components
│   └── main.dart         # Entry point
├── smashlibs/            # Required submodule (path dependency)
├── pubspec.yaml
└── web/                  # Web-specific configuration
```

**Important**: The `smashlibs` submodule must be initialized before running `flutter pub get`:
```bash
git submodule update --init smashlibs
flutter pub get
```

### 1.2 Web Platform Requirements

**Target**: Chrome/Web (primary platform for development)

**Known Web Compatibility Issues**:

1. **Platform Detection**: The `smashlibs` submodule uses `dart:io Platform` checks (e.g., `Platform.isWindows`) which are not supported on web. 
   - **Fix**: Add web guards using `kIsWeb` from `flutter/foundation.dart` before any `Platform.*` calls
   - **Location**: `smashlibs/lib/com/hydrologis/flutterlibs/ui/ui.dart` → `SmashPlatform.isDesktop()`

2. **Local Storage**: Default cache implementation uses `path_provider` + `sembast_io`, which fails on web.
   - **Fix**: Implement web cache using `sembast_web` (IndexedDB)
   - **Implementation**: Create `WebDigiAgriCache` implementing `ISmashCache` interface
   - **Initialization**: Switch cache implementation based on `kIsWeb` in `main.dart`

3. **Dependencies Required**:
```yaml
dependencies:
  sembast: ^3.x
  sembast_web: ^2.x  # For web cache
  path_provider: ^2.x  # For mobile/desktop only
```

### 1.3 Running the App

```bash
# Enable web support (one-time)
flutter config --enable-web

# Run on Chrome
flutter run -d chrome
```

**Post-Launch Behavior**: After successful launch, the app will request location permission, then proceed to the login screen. It will prompt for a "Server URL" because the app expects to connect to a FEM-compatible backend.

---

## 2. Project Architecture

### 2.1 Entry Points & Flow
- **Entry**: `lib/main.dart` → `FemFieldsApp`
- **Init Screen**: `WelcomeWidget` (handles permissions, preferences, GPS)
- **Main Screen**: `FemHomePage` (farms list, navigation hub)

### 2.2 Key Directories
| Directory | Purpose |
|-----------|---------|
| `lib/org/digiagriapp/api/` | API connection layer, HTTP methods, data models |
| `lib/org/digiagriapp/core/` | Business logic, caching, utilities, forms |
| `lib/org/digiagriapp/widgets/` | UI screens organized by feature |
| `lib/org/digiagriapp/widgets/fields/` | Field, subfield, row, plant screens |
| `lib/org/digiagriapp/widgets/experiment/` | Experiment management screens |
| `lib/org/digiagriapp/widgets/settings.dart` | Server configuration, login settings |

### 2.3 State Management
Uses `provider` package with multiple `ChangeNotifierProvider`s:
- `FemProjectState` - Main API state and authentication
- `FemGpsState` / `GpsState` - GPS/location state
- `FemSelectionState` - Selection state management
- `SmashMapBuilder` / `SmashMapState` - Map rendering state
- `GeometryEditorState` - Geometry editing
- `FormUrlItemsState` - Form URL handling
- `CameraState` - Camera/photo capture state

### 2.4 Navigation Pattern
- Primary method: `Navigator.push` with `MaterialPageRoute`
- No global `routes:` map or `onGenerateRoute` in `main.dart`
- Key navigation flows:
  - `WelcomeWidget` → `FemHomePage` (post-init)
  - `FemHomePage` → `ServerSettings` (configuration)
  - `FemHomePage` → `CreateAccountPage` (registration)
  - `FemHomePage` → `FieldsListPage` → `FieldPage` → `SubfieldPage` → `RowPage` → `PlantPage`

---

## 3. Dependencies Overview

### 3.1 Core Dependencies
```yaml
# State Management
provider: ^6.x

# HTTP/Networking
http: ^1.x

# Storage
dependencies:
  sembast: ^3.x              # NoSQL database
  sembast_web: ^2.x          # Web implementation (IndexedDB)
  path_provider: ^2.x        # File system paths (mobile/desktop only)

# Location/Maps
flutter_map: ^6.x
geolocator: ^10.x
proj4dart: ^2.x
mapsforge_flutter: ^2.x
geojson_vi: ^2.x

# Media
image_picker: ^1.x
video_player: ^2.x
cached_network_image: ^3.x

# UI Components
flutter_svg: ^2.x
fl_chart: ^0.66
flutter_slidable: ^3.x
flutter_markdown: ^0.6.x    # Note: discontinued, consider alternatives

# Localization
flutter_localizations: sdk
intl: ^0.20.x               # Pinned via dependency_overrides
```

### 3.2 Local Dependencies
- `smashlibs`: Path dependency (`./smashlibs/`)
  - Required for build
  - Must be initialized as git submodule
  - Contains platform utilities that need web guards

---

## 4. API Integration Analysis

### 4.1 Flutter Client API Expectations (FEM-Style)

The Flutter client is built around a FEM (Farm Management System) API pattern with nested resources.

**Authentication Endpoints**:
```
POST /api/rest-auth/login/           # Username/password → token
POST /api/rest-auth/registration/    # User registration
GET  /api/rest-auth/user/            # Current user info
GET  /version/                       # Server version
```

**Core Resource Hierarchy**:
```
/v1/farms/
/v1/farms/{farmId}/
/v1/farms/{farmId}/fields/
/v1/farms/{farmId}/fields/{fieldId}/
/v1/farms/{farmId}/fields/{fieldId}/subfields/
/v1/farms/{farmId}/fields/{fieldId}/rows/
/v1/farms/{farmId}/fields/{fieldId}/plants/
/v1/farms/{farmId}/fields/{fieldId}/observations/
/v1/farms/{farmId}/fields/{fieldId}/measures/
/v1/farms/{farmId}/fields/{fieldId}/operations/
/v1/farms/{farmId}/fields/{fieldId}/treatments/
/v1/farms/{farmId}/fields/{fieldId}/materials/
/v1/farms/{farmId}/fields/{fieldId}/irrigations/
/v1/farms/{farmId}/fields/{fieldId}/images/
/v1/farms/{farmId}/fields/{fieldId}/chart/{days}/
/v1/farms/{farmId}/fields/{fieldId}/remotechart/
/v1/farms/{farmId}/experiments/
/v1/farms/{farmId}/thesisplants/
/v1/farms/{farmId}/machinerys/
/v1/farms/{farmId}/remote-sensors/
/v1/remote-bands/
/v1/forms/
/v1/measuretypes/
/v1/operationtypes/
/v1/adversitys/
/v1/images-upload/
/v1/images-predict-insects/
```

**HTTP Methods**: GET (list/detail), POST (create), PUT (update), DELETE (remove)

**Authentication Header**:
```
Authorization: TOKEN <token>
```

**Content-Type**: `application/json; charset=UTF-8`

### 4.2 Current Backend (Agrifin-tech)

**Exposed Routes**:
```
/api/auth       # Authentication (login/logout)
/api/user       # User management
/api/farmer     # Farmer records
/api/contract   # Contract management
```

**Technology Stack**:
- Node.js + Express
- PostgreSQL + PostGIS
- JWT/cookie-based authentication

### 4.3 Integration Gap

| Aspect | Flutter Expects | Backend Provides |
|--------|----------------|------------------|
| Auth | `/api/rest-auth/*` | `/api/auth` |
| Resources | `/api/v1/farms/*` nested hierarchy | Flat `/api/{user,farmer,contract}` |
| Data Model | Farm → Field → Subfield → Row → Plant → Observation | Farmer-centric model |
| Token Format | `Authorization: TOKEN <token>` | TBD (likely JWT) |

**Critical Mismatch**: The Flutter UI and data models are built around the concept of **Farms containing Fields containing Plants with Observations/Measures**. The current backend does not expose these concepts or the hierarchical API structure.

---

## 5. Integration Strategy Options

### Option A: Backend Adapts to Flutter (Recommended)

**Approach**: Extend the backend to expose FEM-compatible routes while mapping to existing data models.

**Implementation**:
1. Add `/api/rest-auth/login/` and related auth endpoints
2. Create `/api/v1/` namespace
3. Implement nested routes: `/v1/farms/{id}/fields/{id}/plants/...`
4. Map farm/field/plant concepts to existing farmer/contract data or extend schema

**Pros**:
- Flutter client requires minimal changes
- Preserves existing UI flows and data models
- Faster to achieve working integration
- Can reuse Flutter's existing caching and offline logic

**Cons**:
- Backend must maintain dual API surface (existing + FEM)
- May require database schema extensions

### Option B: Flutter Adapts to Backend

**Approach**: Refactor Flutter client to use existing backend routes.

**Implementation**:
1. Update `api_connection.dart` to call `/api/auth`, `/api/farmer`, `/api/contract`
2. Replace farm/field/plant screens with farmer/contract screens
3. Redesign data models and UI flows

**Pros**:
- Backend remains unchanged
- Simpler API surface

**Cons**:
- Massive UI/UX refactor in Flutter
- Loses specialized farm management features
- High effort, high risk

### Recommendation

**Choose Option A**. The Flutter client is heavily invested in the FEM data model (farms, fields, subfields, rows, plants, observations). Rebuilding this would be a ground-up rewrite. Adding a compatibility layer to the backend is significantly more practical.

---

## 6. Next Steps for Team

### Immediate (Setup)
1. Clone repository and initialize `smashlibs` submodule
2. Apply web compatibility fixes (Platform guards, web cache)
3. Run `flutter run -d chrome` and verify boot
4. Configure local backend URL in app settings

### Short Term (Backend Alignment - Option A)
1. Implement `/api/rest-auth/login/` endpoint matching FEM spec
2. Implement `/api/v1/farms/` GET endpoint returning test data
3. Verify Flutter can authenticate and load farm list
4. Incrementally add nested resources (fields, plants, observations)

### Medium Term
1. Extend PostgreSQL schema to support farm/field/plant hierarchy
2. Implement full CRUD for all FEM endpoints
3. Add image upload, chart data, and remote sensor endpoints
4. Test full user flows end-to-end

### Documentation Needed
- Complete endpoint inventory from `api_connection.dart` (102011)
- Request/response payload specifications (102012)
- Authentication flow details (102013)
- API-to-UI component mapping (102014)

---

## 7. Quick Reference

### Key Files
| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry, cache initialization, providers |
| `lib/org/digiagriapp/api/api_connection.dart` | All API endpoints, HTTP methods |
| `lib/org/digiagriapp/core/models.dart` | Data models, API state management |
| `lib/org/digiagriapp/widgets/settings.dart` | Server URL configuration |
| `lib/org/digiagriapp/core/CacheHandler.dart` | Mobile/desktop cache |
| `pubspec.yaml` | Dependencies |

### Required Web Fixes
```dart
// In smashlibs: Guard Platform calls
import 'package:flutter/foundation.dart';

static bool isDesktop() {
  if (kIsWeb) return false;
  return Platform.isWindows || Platform.isLinux || Platform.isMacOS;
}
```

```dart
// In main.dart: Initialize web cache
if (kIsWeb) {
  await SmashCache().init(WebDigiAgriCache());
} else {
  await SmashCache().init(DigiAgriCache());
}
```

### Backend Route Mapping (Option A)
| Flutter Expects | Backend Should Add | Maps To |
|----------------|-------------------|---------|
| POST /api/rest-auth/login/ | New endpoint | JWT token generation |
| GET /api/v1/farms/ | New endpoint | Query farmers table |
| GET /api/v1/farms/{id}/fields/ | New endpoint | Query farmer lands/fields |
| POST /api/v1/farms/{id}/fields/{id}/observations/ | New endpoint | Create observation record |

---

**Document Version**: 1.0  
**Date**: 2026-01-30  
**Scope**: Tasks 100001–102024 (Setup & API Contract Analysis)
