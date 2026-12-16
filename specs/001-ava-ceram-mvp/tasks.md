# Tasks: Ava Ceram MVP

**Input**: Design documents from `/specs/001-ava-ceram-mvp/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/ui-state-contracts.md, quickstart.md

**Tests**: Tasks include unit, repository, widget, and integration tests because the specification explicitly requires verification of product management, calculations, persistence, RTL, offline behavior, and user flows.

**Organization**: Tasks are grouped into Setup, Foundation, three independently testable user stories,
and Polish. Execute only tasks whose dependencies are complete; task IDs do not override the
dependency graph.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: User story label (US1, US2, US3)
- Every implementation task includes exact target file paths.

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Create the Android-only Flutter project at the repository root and establish its
compatible baseline. Preserve `.specify/`, `specs/`, and any existing files; do not scaffold into or
replace a nested project.

- [X] T001 Create the Android-only Flutter project at the repository root with the installed stable Flutter SDK; configure Android and `pubspec.yaml` constraints for Dart `>=3.10.3 <4.0.0` and Flutter `>=3.38.4`, without overwriting `.specify/`, `specs/`, or existing project files
- [X] T002 Add compatible, resolved `provider`, `sqflite`, `path`, `path_provider`, `image_picker`, and Flutter SDK `flutter_localizations` dependencies to the root `pubspec.yaml`; verify Android support and resolve dependencies
- [X] T003 Configure SDK `flutter_test`, SDK `integration_test`, and test-only `sqflite_common_ffi` dependencies in the root `pubspec.yaml`; this is dependency configuration, not test-directory creation
- [X] T004 Verify Android support and Flutter/Dart compatibility for `share_plus`, pin a version compatible with the generated Android Gradle Plugin/Gradle baseline, and use the supported Android share sheet for T036
- [X] T005 Create the feature and shared source directories from `plan.md` under root `lib/`, including `core/providers/`, `core/`, `domain/`, `data/`, `features/exhibition/`, `features/management/`, `features/calculation/`, and `shared/`
- [X] T006 Create matching test directories under root `test/domain/`, `test/data/`, `test/providers/`, `test/widgets/`, and `integration_test/`; this is directory creation, not test dependency configuration
- [X] T007 Configure Persian-first locale, RTL direction, Toman labels, and the shared design system in root `lib/app.dart`, `lib/core/localization/`, and `lib/core/constants/`: semantic colors, typography, spacing, corner radii, icon style, and reusable theme components; verify RTL/Material 3 setup in `test/widgets/app_foundation_test.dart`
- [X] T008 Verify/configure the root `analysis_options.yaml` using the Flutter/Dart-compatible lint baseline and format all newly created Dart files; do not add another formatter or lint tool

---

## Phase 2: Foundational (Blocking Primitives)

**Purpose**: Build shared infrastructure required by every user story.

**⚠️ CRITICAL**: No user story implementation begins until this phase is complete.

- [X] T009 [P] Define shared domain error/result types in `lib/core/errors/` and map storage, image, validation, and calculation failures to Persian-readable messages
- [X] T010 [P] Implement domain models for `Product`, `Category`, and `Bookmark` in `lib/domain/models/`, respecting `data-model.md` constrained fields `Product.name`, `Product.category`, `Product.widthCm`, `Product.heightCm`, `Product.pricePerSquareMeterToman`, `Product.brand`, `Product.faces`, `Product.surfaceType`, `Product.colorName`, `Product.colorHex`, `Product.imagePath`, and `Bookmark.productId`
- [X] T011 [P] Implement `CalculationLine` and `CalculationSummary` models in `lib/domain/models/`, respecting `data-model.md` fields `CalculationLine.requestedAreaHundredths`, `CalculationLine.tileCount`, `CalculationLine.suppliedAreaSquareCentimeters`, `CalculationLine.linePriceToman`, and `CalculationSummary.suppliedAreaSquareCentimeters`
- [X] T012 Implement shared Persian/Arabic-Indic digit normalization and non-negative integer/area parsers plus calculation use cases in `lib/core/localization/` and `lib/domain/usecases/`: accept `.` and Arabic decimal separator `٫`, at most two fractional digits, and no grouping separators; store area as hundredths of m²; use integer/BigInt quotient-remainder ceiling for tile count, exact cm² supplied area, and ROUND_HALF_UP whole-Toman line prices; sum already-rounded line prices without re-rounding. Cite `research.md` and `data-model.md` `CalculationLine.*`
- [X] T013 [P] Add unit tests in `test/domain/` for exact integer arithmetic: 60×120 / 1 m² → 2 tiles / 14,400 cm² / 1.44 m²; 15×15 / 1 m² → 45 tiles / 10,125 cm² / 1.0125 m²; exact-tile boundaries, non-divisible areas, and summed rounded line totals
- [X] T014 [P] Add domain tests in `test/domain/` for localized integer and positive-area parsing, two-decimal precision, Persian and Arabic-Indic digits, `.` and `٫` decimal forms, rejected grouping/invalid forms, and ROUND_HALF_UP ties and non-ties for whole-Toman prices
- [X] T015 Initialize SQLite schema version 1 in `lib/data/database/` for `products` and `bookmarks` from `data-model.md`, including indexes/constraints as required
- [X] T016 Implement ordered migration and open/reopen database helpers in `lib/data/database/` with future migration placeholders and no destructive default
- [X] T017 [P] Add local image storage service in `lib/data/services/` for staging validated gallery copies under unique names, finalizing/cleaning staged files, stable references, missing-file detection, and reference-safe deletion; the Exhibition placeholder is implemented in T037; never delete the current image before a catalog update commits
- [X] T018 Define repository interfaces in `lib/domain/repositories/` for catalog, bookmarks, and images based on `contracts/ui-state-contracts.md`
- [X] T019 Implement SQLite catalog and bookmark repositories in `lib/data/repositories/` using `Product.*` and `Bookmark.productId` constraints from `data-model.md`; make product and bookmark database mutations transactional
- [X] T020 Implement local image repository/service integration in `lib/data/repositories/` and `lib/data/services/` for create, replacement, and cleanup: stage a new unique file first; update the database in a transaction; on database failure retain the old reference and remove the staged file; after commit remove the old file only when no product references it; report cleanup failures without losing the saved product
- [X] T021 [P] Add repository tests in `test/data/` for product create/update/delete, bookmark persistence and cascade deletion, restart rehydration, missing images, replacement rollback preserving the old image, staged-file cleanup, shared-image reference safety, and post-commit deletion cleanup
- [X] T022 Implement exactly one shared catalog Provider and one shared bookmark Provider, composed in `lib/core/providers/app_providers.dart`; all feature screens/providers MUST consume these instances and MUST NOT create feature-local catalog or bookmark sources of truth
- [X] T023 [P] Add Provider tests in `test/providers/` proving Exhibition, Management, and Calculation observe the same catalog/bookmark instances, plus bookmark toggle persistence, deletion cleanup, and rehydration

**Checkpoint**: Shared catalog, SQLite, image storage, bookmarks, Providers, validation, and exact calculation primitives are ready.

---

## Phase 3: User Story 1 - Browse and Inspect Ceramic Products (Priority: P1) 🎯 MVP

**Goal**: Customers can browse categories, filter products, open a dimmed compact detail view, bookmark, and share a product.

**Independent Test**: With a populated local catalog, verify categories/grid, combined filters, detail overlay, bookmarks, missing-image placeholder, and sharing in an offline Android run.

### Tests for User Story 1

- [ ] T024 [P] [US1] Add widget tests for category tabs and grid rendering in `test/widgets/exhibition/`
- [ ] T025 [P] [US1] Add widget tests for combined dimension/color/surface filters in `test/widgets/exhibition/`
- [ ] T026 [P] [US1] Add widget tests for compact detail overlay, dimmed background, close action, detail fields, bookmark, and missing-image placeholder in `test/widgets/exhibition/`
- [ ] T027 [P] [US1] Add integration test for browse/filter/detail/bookmark flow in `integration_test/exhibition_flow_test.dart`

### Implementation for User Story 1

- [ ] T028 [P] [US1] Implement exhibition state and category/filter derivation in `lib/features/exhibition/providers/exhibition_provider.dart` using `contracts/ui-state-contracts.md`
- [ ] T029 [P] [US1] Implement category tabs and subtle divider UI in `lib/features/exhibition/widgets/category_tabs.dart`
- [ ] T030 [P] [US1] Implement a responsive product grid and product cards that prioritize local product images and adapt to supported Android phone widths in `lib/features/exhibition/widgets/product_grid.dart` and `lib/features/exhibition/widgets/product_card.dart`
- [ ] T031 [P] [US1] Implement dimension, color, and surface filter controls in `lib/features/exhibition/widgets/filter_bar.dart`; do not add text search or price filtering
- [ ] T032 [US1] Implement the responsive Persian RTL Exhibition screen using the shared design system, clean spacing, and clear hierarchy in `lib/features/exhibition/screens/exhibition_screen.dart` by composing tabs, divider, filters, and grid
- [ ] T033 [US1] Implement compact bottom-sheet/overlay detail view with dimmed background and close action in `lib/features/exhibition/widgets/product_detail_overlay.dart`
- [ ] T034 [US1] Render all required detail fields in `lib/features/exhibition/widgets/product_detail_overlay.dart`: image, dimensions, name, Toman price, brand, faces, surface type, and color circle
- [ ] T035 [US1] Integrate bookmark and unbookmark actions in cards and detail overlay from shared bookmark state in `lib/features/exhibition/`
- [ ] T036 [US1] Implement Exhibition sharing action for the selected product in `lib/features/exhibition/` using the verified Android share package or platform capability
- [ ] T037 [US1] Add empty, no-filter-match, missing-image, and catalog-update states to `lib/features/exhibition/`

**Checkpoint**: US1 is independently usable and tested: exhibition browsing, filtering, details, bookmark, and sharing work offline; Principle VI visual checks cover responsive layout, readability, minimal decoration, and product-image prominence.

---

## Phase 4: User Story 2 - Manage the Shared Product Catalog (Priority: P1)

**Goal**: Sellers can add, edit, search, validate, and delete products in the shared catalog.

**Independent Test**: Add/edit/search/delete a complete product, confirm Exhibition/Calculation updates, restart, and verify persisted images and fields.

### Tests for User Story 2

- [ ] T038 [P] [US2] Add form validation tests for every `Product.*` field against `data-model.md`, test Persian/Arabic-Indic integer input, and add Management Provider search-result tests in `test/widgets/management/` and `test/providers/`
- [ ] T039 [P] [US2] Add CRUD repository tests for create, update of every persisted field, and delete in `test/data/`; Management search behavior is tested with its Provider in T038, while image replacement and safe deletion are covered by T021
- [ ] T040 [P] [US2] Add widget tests for delete warning, explicit confirmation, cancellation leaving product/bookmark/image unchanged, and confirmed deletion removing active calculation/bookmark state in `test/widgets/management/`
- [ ] T041 [P] [US2] Add integration test for add/edit-all-fields/image-replacement/restart/search/delete-confirmation-and-cancellation flow in `integration_test/management_flow_test.dart`

### Implementation for User Story 2

- [ ] T042 [P] [US2] Implement Management-only search text/results and form UI state in `lib/features/management/providers/management_provider.dart`; derive search results from the single shared Catalog Provider from T022 and delegate all catalog mutations to it
- [ ] T043 [P] [US2] Implement reusable Persian product form fields in `lib/features/management/widgets/product_form.dart`
- [ ] T044 [US2] Implement gallery image selection and preview in `lib/features/management/widgets/product_image_picker.dart` using Android gallery access
- [ ] T045 [US2] Implement a responsive Persian create/edit form for `Product.*` fields using shared theme components in `lib/features/management/screens/product_editor_screen.dart`
- [ ] T046 [US2] Implement the clean, responsive Management catalog list and search UI in `lib/features/management/screens/management_screen.dart`
- [ ] T047 [US2] Implement required-field and product-value validation in `lib/features/management/providers/management_provider.dart` from `data-model.md` `Product.*`
- [ ] T048 [US2] Implement create and update operations through the single shared Catalog Provider/repository and ensure Exhibition/Calculation observe the same updated records in `lib/features/management/`
- [ ] T049 [US2] Implement explicit confirmed deletion, database/bookmark cascade, removal from active calculations, and post-commit image cleanup only when no product references the image; surface cleanup failure without restoring a deleted catalog record in `lib/features/management/`
- [ ] T050 [US2] Implement persisted restart rehydration for products and selected local images in `lib/features/management/` and shared application initialization
- [ ] T051 [US2] Add empty-catalog, missing-image, save-failure, and delete-cancellation states to `lib/features/management/`; prevent rapid repeated save taps from creating duplicate products (not product cloning)

**Checkpoint**: US2 is independently usable and tested: the seller can manage a complete persistent product catalog and all shared screens update consistently; management screens pass Principle VI visual checks for clean hierarchy, responsiveness, and reusable design-system components.

---

## Phase 5: User Story 3 - Calculate Tiles and Prepare a Customer Preview (Priority: P1)

**Goal**: Users calculate ceiling-rounded tile quantities, exact supplied areas, rounded Toman line totals, overall totals, and an in-app pro forma preview for bookmarked products.

**Independent Test**: Bookmark products, enter areas, verify both 60×120 and 15×15 examples, invalid inputs, product changes, totals, and visual preview without network access.

### Tests for User Story 3

- [ ] T052 [P] [US3] Add unit tests for exact tile area and ceiling count in `test/domain/`
- [ ] T053 [P] [US3] Add unit tests for 60×120 / 1.00 m² and 15×15 / 1.00 m² in `test/domain/`
- [ ] T054 [P] [US3] Add unit tests that line prices use supplied cm² and exact totals sum already rounded line Toman amounts in `test/domain/`
- [ ] T055 [P] [US3] Add Provider tests for invalid requested area, missing bookmark entries, deletion updates, and total recalculation in `test/providers/`
- [ ] T056 [P] [US3] Add widget tests for requested-area inputs and pro forma preview in `test/widgets/calculation/`
- [ ] T057 [P] [US3] Add integration test for bookmark → area entry → exact calculation → preview flow in `integration_test/calculation_flow_test.dart`

### Implementation for User Story 3

- [ ] T058 [P] [US3] Implement Calculation Provider state for bookmarked products and per-product `CalculationLine` inputs in `lib/features/calculation/providers/calculation_provider.dart`
- [ ] T059 [P] [US3] Connect the area text field to T012's shared positive-area parser, show Persian validation feedback for invalid values, and retain the accepted value as `CalculationLine.requestedAreaHundredths`; do not implement a second parser or arbitrary maximum
- [ ] T060 [P] [US3] Implement calculation UI row for dimensions, requested area, tile count, supplied area, unit price, and line Toman total in `lib/features/calculation/widgets/calculation_line_card.dart`
- [ ] T061 [US3] Implement the responsive Calculation screen list from shared persisted bookmarks in `lib/features/calculation/screens/calculation_screen.dart`
- [ ] T062 [US3] Implement recalculation on area, dimension, or price changes in `lib/features/calculation/providers/calculation_provider.dart`
- [ ] T063 [US3] Implement exact supplied-area display and Toman line/total formatting in `lib/features/calculation/` and `lib/core/`
- [ ] T064 [US3] Implement overall supplied-area and total-Toman summary in `lib/features/calculation/screens/calculation_screen.dart`
- [ ] T065 [US3] Implement visual in-app pro forma preview in `lib/features/calculation/widgets/pro_forma_preview.dart` with no PDF, print, or external export
- [ ] T066 [US3] Handle empty bookmarks, invalid area lines, missing/deleted products, and missing images in `lib/features/calculation/`

**Checkpoint**: US3 is independently usable and tested: bookmarked products calculate exact tile quantity/supplied area/final prices and show a visual preview; calculation screens pass Principle VI readability, responsiveness, and consistency checks.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Integrate offline navigation, cross-screen consistency, accessibility, and final validation.

- [ ] T067 [P] Add modern, minimal, responsive bottom/tab navigation among Exhibition, Management, and Calculation in `lib/app.dart` and `lib/shared/widgets/`, using the shared design system from T007
- [ ] T068 [P] Verify with tests that the single root locale, RTL direction, Persian/Arabic numeral normalization, Toman formatting, and localized validation configured in T007/T012 are consistent across screens; do not configure a second locale or parser
- [ ] T069 [P] Verify and complete consistent missing-image, empty-catalog, no-bookmark, no-filter-match, and database/file failure presentation across screens; reuse existing feature states rather than adding duplicate state implementations
- [ ] T070 [P] Add screen and provider lifecycle checks for shared catalog update and bookmark rehydration in `test/providers/` and `integration_test/`
- [ ] T071 [P] Add final offline integration test covering all three screens with airplane/network-disabled behavior in `integration_test/app_flow_test.dart`
- [ ] T072 [P] Validate Android-only build configuration and required gallery/image access declarations for the selected `image_picker` version in `android/` and `pubspec.yaml`; do not add obsolete broad storage permissions
- [ ] T073 Run complete quickstart validation from `specs/001-ava-ceram-mvp/quickstart.md`, fix only task-related issues, and report results without changing reviewer-owned checklist markers
- [ ] T074 Run Flutter formatter, analyzer, unit tests, widget tests, and Android integration tests; resolve only regressions introduced by this feature
- [ ] T075 Review task and artifact coverage against every FR-001–FR-048, all success criteria, and Constitution Principle VI's per-screen visual-quality acceptance criteria; update `specs/001-ava-ceram-mvp/tasks.md` if a gap is found

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 Setup**: No dependencies and may begin immediately.
- **Phase 2 Foundational**: Depends on Phase 1 and blocks all user stories.
- **Phase 3 US1**: Depends on Phase 2; can proceed in parallel with US2 and US3 after Foundation is complete.
- **Phase 4 US2**: Depends on Phase 2; owns catalog mutation and is the source of data for US1 and US3.
- **Phase 5 US3**: Depends on Phase 2 plus shared bookmark/catalog state; integrates with US1 and US2 but remains independently testable.
- **Phase 6 Polish**: Depends on all selected user story phases.

### User Story Dependencies

- **US1 Exhibition**: Depends on the shared catalog and bookmark foundations; no dependence on management UI or calculation UI.
- **US2 Management**: Depends on shared persistence, image storage, and Provider foundations; no dependence on Exhibition UI or Calculation UI.
- **US3 Calculation**: Depends on shared catalog/bookmark foundations and exact calculation use cases; no dependence on Exhibition or Management UI implementation.

### Within Each User Story

- Tests are created or prepared before implementation in the story phase.
- Models and state contracts precede repositories and Providers.
- Providers precede screen/widget integration.
- Each story must reach its checkpoint before it is declared complete.

### Task-Level Dependencies

The following prerequisites are explicit; tasks may run in parallel only when all listed
prerequisites are complete and they do not edit the same files. User-story tasks remain out of scope
until Foundation (T023) is complete.

| Tasks | Depends on |
|---|---|
| T001 | None |
| T002–T008 | T001 |
| T009–T011 | T008 |
| T012 | T013, T014 |
| T013–T014 | T010, T011 |
| T015 | T010 |
| T016 | T015 |
| T017 | T001 |
| T018 | T010, T011 |
| T021 | T015–T018 |
| T019 | T016, T018, T021 |
| T020 | T017–T019, T021 |
| T023 | T018, T021 |
| T022 | T019, T020, T023 |
| T024–T027 | T023 |
| T028–T031 | T023, T024–T027 |
| T032–T037 | T028–T031 |
| T038–T041 | T023 |
| T042–T044 | T038–T041 |
| T045–T047 | T042–T044 |
| T048–T051 | T045–T047 |
| T052–T057 | T023 |
| T058–T060 | T052–T057 |
| T061–T066 | T058–T060 |
| T067–T072 | T032–T066 |
| T073–T075 | T067–T072 |

Tests in each story phase are authored before their corresponding implementation tasks. Tasks T013,
T014, T021, and T023 are also authored before T012, T019/T020, and T022 respectively; the dependency
graph takes precedence over task numbering.

## FR Traceability

Every functional requirement is covered by one or more implementation or verification tasks:

| Requirements | Covering tasks |
|---|---|
| FR-001 | T001, T067 |
| FR-002 | T022–T023, T048, T070 |
| FR-003 | T007, T032, T067–T068 |
| FR-004 | T001, T071, T073 |
| FR-005 | T021, T023, T050 |
| FR-006 | T028–T029 |
| FR-007 | T029 |
| FR-008 | T030, T032 |
| FR-009 | T030 |
| FR-010 | T022–T023, T035 |
| FR-011 | T031 |
| FR-012 | T031 |
| FR-013 | T026, T033 |
| FR-014 | T026, T033 |
| FR-015 | T026, T033 |
| FR-016 | T026, T034 |
| FR-017 | T026, T035–T036 |
| FR-018 | T023, T037, T048 |
| FR-019 | T038–T049 |
| FR-020 | T038, T042, T046 |
| FR-021 | T017, T044 |
| FR-022 | T038, T043, T045 |
| FR-023 | T038, T047 |
| FR-024 | T038, T047 |
| FR-025 | T012–T014, T038 |
| FR-026 | T038, T047 |
| FR-027 | T038, T047 |
| FR-028 | T023, T048, T070 |
| FR-029 | T040–T041, T049 |
| FR-030 | T021, T041, T050 |
| FR-031 | T055, T058, T061 |
| FR-032 | T012–T014, T059 |
| FR-033 | T012–T014, T052 |
| FR-034 | T012–T014, T052–T053 |
| FR-035 | T012–T014, T052–T053 |
| FR-036 | T012–T014, T052–T053 |
| FR-037 | T012–T014, T054 |
| FR-038 | T054–T055, T062–T064 |
| FR-039 | T056, T063–T064 |
| FR-040 | T056, T060, T065 |
| FR-041 | T014, T055, T059, T066 |
| FR-042 | T013, T053 |
| FR-043 | T055, T062 |
| FR-044 | T015–T021, T039, T048 |
| FR-045 | T019, T021, T023 |
| FR-046 | T021, T050, T057 |
| FR-047 | T037, T051, T066, T069 |
| FR-048 | T007, T034, T063, T068 |

## Task and Phase Count

- Total: **75 tasks**, with contiguous IDs T001–T075.
- Phase 1 Setup: **8 tasks** (T001–T008).
- Phase 2 Foundation: **15 tasks** (T009–T023).
- Phase 3 US1: **14 tasks** (T024–T037).
- Phase 4 US2: **14 tasks** (T038–T051).
- Phase 5 US3: **15 tasks** (T052–T066).
- Phase 6 Polish: **9 tasks** (T067–T075).
- Stage 1 is exactly Setup and Foundation (T001–T023); user-story tasks are not part of this stage.

---

## Parallel Execution Examples

### User Story 1

- Run T024–T027 test tasks together.
- Run T028–T031 state/widget tasks together after T022–T023.
- Integrate T032–T037 after shared widgets and Providers are available.

### User Story 2

- Run T038–T041 tests together.
- Run T042–T044 Provider/form/image tasks together.
- Integrate T045–T051 after repository and image foundations complete.

### User Story 3

- Run T052–T057 tests together.
- Run T058–T060 Provider and line-widget tasks together.
- Integrate T061–T066 after exact calculation use cases complete.

---

## Implementation Strategy

### MVP First

1. Complete Phase 1 Setup.
2. Complete Phase 2 Foundational infrastructure.
3. Complete US1 Exhibition as the first independently usable vertical slice.
4. Complete US2 Management and verify shared catalog consistency.
5. Complete US3 Calculation and pro forma preview.
6. Finish cross-cutting Polish and quickstart validation.

### Incremental Delivery

- Stop after US1 if only browsing is needed for an initial demo.
- Stop after US1 + US2 if catalog management is sufficient for the next milestone.
- US1 + US2 + US3 is the complete MVP scope.
