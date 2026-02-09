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
