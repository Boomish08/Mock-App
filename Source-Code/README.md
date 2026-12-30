# Source-Code/

The Flutter application lives here. All `flutter` commands run from this folder.

## Code layout

- `lib/core/` — app shell and shared theme
- `lib/data/` — data sources, models, and repositories
- `lib/features/` — feature-specific screens and logic
- `lib/services/` — shared integrations and services
- `lib/state/` — app and feature state

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

