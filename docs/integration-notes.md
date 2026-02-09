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
