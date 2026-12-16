# UI and State Contracts: Ava Ceram MVP

This document describes internal user-facing contracts for Provider state and repositories. It is not an HTTP API.

## Shared Provider Ownership

The root `AppProviders` composition MUST own exactly one catalog Provider and one bookmark Provider.
Exhibition, Management, and Calculation MUST consume those shared instances; feature state adapters
MUST NOT create duplicate catalog or bookmark sources of truth.

## Shared Catalog Contract

The shared catalog provider or repository MUST support:

- Read all products.
- Read products for category and filter values.
- Create a product with all required fields and a local image reference.
- Update an existing product.
- Delete a product only after explicit confirmation.
- Search products for Management by entered Persian or Latin text.
- Notify Exhibition, Management, and Calculation when shared data changes.

Every catalog mutation must return a success result or a typed failure with a Persian-friendly message key.

## Bookmark Contract

The bookmark provider or repository MUST support:

- Bookmark a product.
- Unbookmark a product.
- Read whether a product is bookmarked.
- Read all persisted bookmarks.
- Remove stale bookmark references when a product is deleted.
- Rehydrate bookmarks after application restart.

Toggling a bookmark must be idempotent: applying the same target state twice must not create duplicate records.

## Exhibition Contract

Exhibition state MUST expose:

- Available category tabs.
- Selected category.
- Active dimension, color, and surface filters.
- Filtered products.
- Open/closed detail overlay state.
- Selected product for the detail overlay.
- Bookmark state for each visible product.

Opening a product must set selected detail state and dim the background. Closing the detail view must clear it.
A missing image must produce a visible placeholder while keeping all text data available.

Exhibition MUST NOT expose search or price-filter state in this MVP.

## Management Contract

Management state MUST expose:

- Search text.
- Search results.
- Add/edit form values.
- Field validation errors.
- Selected local image reference or missing-image state.
- Saving, deleting, and cancellation outcomes.

Required-field and positive-value failures must prevent saving. A successful save must notify shared catalog
state. A delete request must present the impacted-bookmark warning and wait for explicit confirmation.
Integer product fields accept Persian and Arabic-Indic digits and are normalized before validation.

## Calculation Contract

Calculation state MUST expose:

- Persisted bookmarked products.
- One requested-area input per bookmarked product.
- Validation state for each requested area.
- Tile count and supplied area for each valid line.
- Line price for each valid line.
- Overall supplied area and overall Toman price.
- Pro forma preview visibility/content.

Each requested area must be positive and have no more than two decimal places. Invalid lines contribute nothing
to totals. A deleted or missing product disappears from current calculations and stale bookmark references.
The input parser MUST accept Persian and Arabic-Indic digits, normalize them to ASCII, and accept `.` or
`٫` as the decimal separator. It MUST reject grouping separators and parse directly to integer
hundredths without using floating point.

## Calculation Rules Contract

- Tile area square centimeters = widthCm * heightCm.
- Requested area in square centimeters = requested area hundredths × 100.
- Tile count = ceiling(requested area square centimeters / one-tile area in square centimeters).
- Supplied area in square centimeters = final tile count × one-tile area in cm²; no supplied-area rounding occurs.
- A 60 × 120 tile and 1.00 square-meter request produce 2 tiles and 1.44 square meters (14,400 cm²).
- A 15 × 15 tile and 1.00 square-meter request produce 45 tiles and 1.0125 square meters (10,125 cm²).
- Final line price = exact supplied cm² × integer Toman/m² ÷ 10,000, never requested area alone; use
  integer quotient/remainder or `BigInt` and ROUND_HALF_UP for the final whole-Toman amount.
- Final Toman amount is rounded to the nearest whole Toman, with exact .5 Toman rounded upward (ROUND_HALF_UP). Display no fractional Toman in the MVP.
- Total supplied area = sum of valid line supplied areas.
- Total price = sum of valid line prices after each line has been rounded once to whole Toman; do not
  round the total a second time.

## Error Contract

All repositories and Providers must translate storage, image, validation, and calculation failures into a stable
domain result containing:

- A stable error category.
- A Persian-readable user message.
- Optional field identifiers for validation errors.
- No secrets or unstable implementation details.
