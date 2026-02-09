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
