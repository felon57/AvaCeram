# Phase 0 Research: Ava Ceram MVP

## Decision: Use a layered single Flutter project

**Rationale:** A small Flutter app can meet the offline requirements without separate packages or a backend.
Provider coordinates state, repositories isolate SQLite and image storage, and domain use cases contain
catalog and calculation rules.

**Alternatives considered:**
- Direct SQLite access from widgets: rejected because it duplicates data and image responsibilities.
- Separate Flutter packages per feature: rejected as unnecessary MVP complexity.
- Remote or synchronized storage: rejected by scope and offline-first requirements.

## Decision: Use Provider for application state

**Rationale:** Provider fits the constitution, is suitable for a small app, and allows shared catalog and
bookmark state across all screens.

**Alternatives considered:**
- Bloc/Riverpod/GetX: not selected because they add concept or dependency weight for this MVP and no existing
project preference overrides Provider.

## Decision: Use SQLite and local image files

**Rationale:** SQLite supports durable local catalog records and bookmarks. Product images are stored separately
in application-private device storage and references are saved in SQLite.

**Alternatives considered:**
- Storing images as database blobs: rejected for maintainability and device-storage behavior.
- Hive or document storage: rejected because SQLite is the constitution's chosen primary persistence mechanism.

## Decision: Package baseline

**Rationale:** The workspace has no existing Flutter project or pubspec dependencies. The smallest recommended
baseline is:

- `provider`: shared state management.
- `sqflite`: SQLite local database.
- `path`: construct database and image paths consistently.
- `path_provider`: locate application-private storage.
- `image_picker`: select images from the device gallery.
- `share_plus` 11.0.0: verified Android share-sheet support for Exhibition product sharing.

No package is recommended for PDF, printing, or pro forma export because they are out of scope.

**Sharing package compatibility:** `share_plus` 11.0.0 supports Android, requires Flutter >=3.22,
Dart >=3.4, Android Gradle Plugin >=8.3.0, and Gradle >=8.4. The selected Flutter 3.38.4 / Dart
3.10.3 toolchain and generated AGP 8.11.1 / Gradle 8.14 baseline satisfy these constraints. The newer
13.x release requires a newer AGP and provides no needed MVP capability, so the compatible 11.x
constraint is selected rather than upgrading the Android build stack.

**Alternatives considered:**
- `drift`: rejected for the MVP as higher abstraction and generated code complexity.
- `file_picker`: not needed when gallery selection is the required source.
- Custom gallery/plugin implementation: rejected unless existing package support is unavailable or unusable.

## Decision: Database migration strategy

**Rationale:** Start at schema version 1 and define every future schema migration in the database helper. Product,
bookmark, and metadata changes must remain backward compatible for upgrade builds. The database initializer
must create tables if absent and run migrations only through one ordered version map.

**Alternatives considered:**
- Recreating the database on version changes: rejected because it could erase real MVP data.
- Runtime ad hoc table checks: rejected because it creates inconsistent migration behavior.

## Decision: Exact cm² tile calculations and financial-safe integers

**Rationale:** Store width and height as positive integer centimeters and keep one-tile area as exact integer cm²:
`tileAreaCm2 = widthCm × heightCm`. Store requested area as hundredths of a square meter because user input may
have at most two decimal places. Convert it exactly to requested square centimeters with
`requestedCm2 = requestedHundredths × 100`. Supplied area must remain exact: `suppliedCm2 = tileCount × tileAreaCm2`.
Do not convert supplied area to a two-decimal display value before subsequent calculations.

Store Toman per square meter as an integer. Final line and total prices are Toman display amounts. Calculate from
exact supplied cm² and round only the final Toman amount once: use nearest whole Toman, with exact half Toman
rounded upward (ROUND_HALF_UP). Fractional Toman values are not displayed or persisted as currency decimals in this MVP.

**Alternatives considered:**
- Dart `double` calculations: used only for display formatting when unavoidable; never used as the source for tile count,
supplied-area derivation, or final monetary rounding.
- Arbitrary decimal package: deferred unless product data exposes fractional Toman pricing, which is not specified.

## Decision: Persian/Arabic area input parsing

**Rationale:** Accept Persian digits (`۰`–`۹`) and Arabic-Indic digits (`٠`–`٩`) by normalizing each
digit to ASCII before parsing. Accept `.` and Arabic decimal separator `٫` as decimal separators.
Reject grouping separators such as `,` and `٬` rather than guessing their meaning. Validate a positive
area with no more than two fractional digits, then convert the decimal text directly to integer
hundredths of a square meter. This keeps locale input support independent from binary floating-point
behavior and matches `CalculationLine.requestedAreaHundredths`.

**Alternatives considered:**
- `double.parse` after locale formatting: rejected because representation and rounding can drift.
- Guessing whether comma-like punctuation is a decimal or grouping separator: rejected as ambiguous.

## Decision: Ceiling calculation contract

Tile quantity is the ceiling of requested area in square centimeters divided by exact one-tile area in cm².
Calculate tile count with integer quotient/remainder ceiling. Keep supplied area in exact cm² until display.

For 60 × 120:
- 1.00 m² requested = 10,000 cm²
- tile area = 7,200 cm²
- tile count = ceil(10,000 / 7,200) = 2
- supplied area = 2 × 7,200 = 14,400 cm² = 1.44 m²

For 15 × 15:
- tile area = 225 cm²
- 1.00 m² requested = 10,000 cm²
- tile count = ceil(10,000 / 225) = 45
- supplied area = 45 × 225 = 10,125 cm² = 1.0125 m²

## Decision: Bookmark persistence and deletion

**Rationale:** Store bookmarks as product foreign keys in SQLite with deletion cascading. Product deletion
requires explicit confirmation explaining that the product leaves Exhibition and bookmarks, and removal
must also remove active calculation state.

**Alternatives considered:**
- Marking products deleted instead of removing them: not required and would add archive behavior outside MVP scope.
- Separate bookmark provider state only: rejected because bookmarks must survive restart.

## Remaining Technical Decisions

- Exact Flutter stable SDK constraint and Android minimum SDK/target SDK values are not specified and must be selected when project scaffolding begins.
- Toman display formatting, decimal separator, and thousands separator require localization review.
- Local image replacement uses a unique staged copy before a database transaction updates the product
  reference. If that transaction fails, remove the staged copy and preserve the old image/reference.
  After commit, remove the old image only if no product references it. Product deletion commits
  product/bookmark removal first, then performs the same reference check before cleanup. Cleanup
  failures are surfaced as warnings without undoing a committed catalog mutation.
- Exhibition sharing implementation package and share content format require platform-specific confirmation,
  but sharing remains a user requirement and must not be removed.
