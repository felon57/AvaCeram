# Quickstart Validation Guide: Ava Ceram MVP

This guide defines end-to-end validation scenarios for the implementation. It does not require a specific API or implementation structure.

## Prerequisites

- Flutter 3.38.4 / Dart 3.10.3 or compatible is installed and packages are resolved.
- Android and Web targets are present at the repository root; preserve the Spec Kit documents.
- Start with Chrome using `flutter run -d chrome --web-port 7357`. Keep the same port when checking browser persistence.
- `web/sqlite3.wasm` is required by the local Web SQLite backend.
- Use an available test image for gallery-selection checks.

## Chrome-First Validation

1. Run `flutter analyze` and `flutter test`.
2. Run `flutter build web`.
3. Start the application in Chrome with `flutter run -d chrome --web-port 7357`.
4. Verify the three screens and all user flows below before beginning Android-device validation.
5. Confirm product images and catalog data survive a page reload in the same browser profile and port.

## Scenario 1: Exhibition and Product Details

1. Launch the application with a populated local catalog.
2. Confirm the Persian RTL interface is active.
3. Confirm category tabs include available values and a subtle divider separates tabs from the grid.
4. Apply dimension, color, and surface filters separately and together.
5. Confirm the grid contains only matching products.
6. Open a product and confirm the background dims and a compact overlay/detail view appears.
7. Confirm image, dimensions, name, Toman price, brand, faces, surface type, and color circle are visible.
8. Bookmark and unbookmark from both card and detail contexts.
9. Close the detail view and confirm the Exhibition screen remains active.

## Scenario 2: Product Management

1. Open Management and confirm the catalog search field is active.
2. Add a complete product with a gallery image and valid required fields.
3. Confirm saving fails with clear field feedback for missing or invalid values.
4. Confirm the valid product appears in the shared Exhibition category.
5. Edit every editable field and confirm Exhibition and Calculation data update consistently.
6. Restart the application and confirm catalog values and the local image remain available.
7. Delete a product and confirm the warning explains Exhibition and bookmark removal.
8. Cancel deletion and confirm unchanged state; then explicitly confirm deletion and confirm it leaves no active bookmark or calculation entry.

## Scenario 3: Bookmark Persistence

1. Bookmark multiple products.
2. Restart the application.
3. Open Calculation and confirm all bookmarked products remain present.
4. Unbookmark a product and confirm it leaves the Calculation list.

## Scenario 4: 60 x 120 Calculation

1. Use a product with width 60 cm and height 120 cm.
2. Enter a requested area of 1.00 square meter.
3. Confirm the calculation reports 2 tiles.
4. Confirm supplied area is 1.44 square meters.
5. Use a known Toman price and confirm final price equals 1.44 times that price.
6. Repeat the calculation and confirm no floating-point drift changes tile count or supplied area.

## Scenario 5: 15 x 15 Calculation

1. Use a product with width 15 cm and height 15 cm.
2. Confirm one tile covers 225 cm².
3. Enter a requested area of 1.00 square meter.
4. Confirm the calculation reports 45 tiles.
5. Confirm supplied area is exactly 1.0125 square meters (10,125 cm²).
6. Confirm final price uses 1.0125 square meters, not the original 1.00 square meter request.

## Scenario 6: General Area Calculations

For multiple dimension and requested-area combinations:

- Confirm one-tile area equals width x height / 10,000 square meters.
- Confirm tile quantity is the ceiling to the next whole tile.
- Confirm supplied area equals final tile count multiplied by one-tile area.
- Confirm total price equals supplied area multiplied by price per square meter.
- Confirm invalid, zero, negative, or over-precision requested areas contribute no totals.

## Scenario 7: Empty and Error States

1. Start with no catalog and confirm Exhibition, Management, and Calculation show understandable empty states.
2. Remove or corrupt a product image and confirm a placeholder appears without losing product text.
3. Enter invalid dimensions or prices and confirm saving is blocked.
4. Disconnect all network interfaces and confirm every implemented catalog, bookmark, management, and calculation workflow remains usable.

## Scenario 8: Pro Forma Preview

1. Complete one or more valid Calculation lines.
2. Open the in-app pro forma preview.
3. Confirm product names, dimensions, quantities, supplied areas, Toman unit prices, line totals, overall supplied area, and overall Toman total are visible.
4. Confirm no PDF, print, or external export action is presented.

## Scenario 9: Browser-Local Persistence

1. Add a product from the browser gallery and confirm the image is saved locally.
2. Bookmark the product and enter a calculation.
3. Reload the page using the same Chrome profile and port.
4. Confirm product fields, image, and bookmark are restored.
5. Confirm all browsing, editing, calculation, and preview workflows continue while offline.
