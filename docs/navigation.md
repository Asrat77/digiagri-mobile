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
