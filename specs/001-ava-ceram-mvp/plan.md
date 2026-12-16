# Implementation Plan: Ava Ceram MVP

**Branch**: `001-ava-ceram-mvp` | **Date**: 2026-12-09 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-ava-ceram-mvp/spec.md`

## Summary

Build a small, offline-first Flutter application with shared local catalog data across Exhibition,
Product Management, and Calculation. SQLite will persist product and bookmark records, local device
storage will contain product images, Provider will coordinate state, and a lightweight repository/domain
layer will keep persistence and tile calculations independently testable.

## Technical Context

**Language/Version**: Dart `>=3.10.3 <4.0.0`, Flutter `>=3.38.4`; verified against the installed stable Flutter 3.38.4 / Dart 3.10.3 toolchain

**Primary Dependencies**: Flutter SDK `flutter_localizations`; runtime packages are `provider`, `sqflite`, `sqflite_common`, `sqflite_common_ffi_web`, `path`, `path_provider`, `image_picker`, and verified `share_plus`. `sqflite_common_ffi` is test-only for desktop-hosted repository tests. The Android Gradle Plugin and wrapper meet the selected `share_plus` minimum versions.

**Storage**: SQLite and application-private image files on Android; IndexedDB-backed SQLite and image bytes in the local database on Web

**Testing**: `flutter_test`, `integration_test`, and focused Provider/repository mocks as needed

**Target Platform**: Android and Chrome Web for the MVP; Chrome is the first user acceptance target, followed by Android. iOS support is explicitly outside scope.

**Project Type**: Flutter application with Android and Web targets

**Performance Goals**: Preserve responsive grid filtering and immediate valid-area recalculation for a modest local catalog

**Constraints**: Fully offline, Persian-first, RTL, Toman display, no cloud/authentication/remote APIs, and minimal dependencies

**Scale/Scope**: Three main screens, one local catalog, one local bookmark set, and a small device-local data volume

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- Simple, modular implementation: PASS — one mobile project with feature folders.
- Provider state management: PASS — shared providers coordinate catalog, bookmarks, and calculations.
- SQLite primary persistence: PASS — catalog and bookmark records use SQLite.
- UI/business/data separation: PASS — repositories, domain use cases, and widgets remain separate.
- Offline scope: PASS — product data, bookmarks, images, and calculations work without network access after the app is loaded.
- Persian/RTL: PASS — RTL and Persian-first resources are a root configuration requirement.
- Modern minimal UI/UX (Constitution Principle VI): PASS — a shared design system, responsive Android layouts, product-image prominence in Exhibition, and visual-quality acceptance checks are required.
- Incremental testing: PASS — domain, repository, Provider, and widget tests are planned.

## Project Structure

### Documentation (this feature)

```text
specs/001-ava-ceram-mvp/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── ui-state-contracts.md
└── checklists/
    └── requirements.md
```

### Source Code (repository root)

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── errors/
│   ├── localization/
│   ├── providers/
│   └── utils/
├── domain/
│   ├── models/
│   ├── repositories/
│   └── usecases/
├── data/
│   ├── database/
│   ├── repositories/
│   └── services/
├── features/
│   ├── exhibition/
│   │   ├── providers/
│   │   ├── screens/
│   │   └── widgets/
│   ├── management/
│   │   ├── providers/
│   │   ├── screens/
│   │   └── widgets/
│   └── calculation/
│       ├── providers/
│       ├── screens/
│       └── widgets/
└── shared/
    └── widgets/

test/
├── domain/
├── data/
├── providers/
└── widgets/
```

**Structure Decision**: Scaffold one Flutter project with Android and Web targets at the repository root, preserving
Spec Kit documents and configuration. Repositories abstract SQLite and local images. Domain use cases
own validation and calculations. `lib/core/providers/app_providers.dart` composes the single shared
catalog and bookmark Provider instances consumed by all features. Widgets do not access database or
image-storage APIs directly.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| Repository interfaces and implementations | Isolate SQLite, image storage, and testable catalog/bookmark behavior | Direct database calls in widgets would duplicate persistence logic and leak storage concerns |
| Separate calculation use case | Centralize ceiling and supplied-area rules shared by UI and tests | Widget-local formulas would be duplicated and difficult to verify independently |
