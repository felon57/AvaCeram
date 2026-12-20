# Ava Ceram

Offline-first Persian ceramic catalog, favorites-based room simulator, and tile
calculator.

## Requirements

- Flutter 3.38.4 or newer
- Dart 3.10.3 or newer
- Android SDK

## Run

```powershell
flutter pub get
flutter run
```

## Simulator

The simulator applies locally stored favorite-product images to perspective-mapped
bathroom and kitchen surfaces. It uses every scene photo in `assets/photos/kitchen/`
and `assets/photos/bathroom/`; each surface has image-specific geometry and
foreground masks. Scene photos and product images are loaded from local assets
or the existing catalog image storage; the simulator does not fetch them over
the network.

## Validate

```powershell
dart format lib test
flutter analyze
flutter test
```

The Flutter application lives at the repository root. Spec Kit documents remain under
`.specify/` and `specs/`.
