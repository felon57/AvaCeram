# Data Model: Ava Ceram MVP

## Product

**Represents:** A ceramic product in the shared local catalog.

| Field | Type | Rules |
|---|---|---|
| id | Stable local identifier | Required; generated once; immutable |
| name | Text | Required; trimmed; non-empty |
| category | Text | Required; one of the available catalog categories |
| widthCm | Positive integer | Required; greater than zero |
| heightCm | Positive integer | Required; greater than zero |
| pricePerSquareMeterToman | Non-negative integer | Required; zero or greater |
| brand | Text | Required; trimmed; non-empty |
| faces | Positive integer | Required; greater than zero |
| surfaceType | Text | Required; value is displayed without additional transformation |
| colorName | Text | Required for management and filter selection |
| colorHex | Text | Required; valid display color; represented in UI as a circle |
| imagePath | Local file path or reference | Required after save; local image must remain available |
| createdAt | Timestamp | Generated at creation |
| updatedAt | Timestamp | Updated on every catalog change |

Integer product inputs MUST accept Persian and Arabic-Indic digits and be normalized to integer values
before persistence.

**State transitions:**
- Draft -> Valid -> Saved
- Saved -> Edited -> Saved
- Saved -> DeleteConfirmed -> Removed

## Category

**Represents:** A grouping shown as an Exhibition tab.

| Field | Type | Rules |
|---|---|---|
| name | Persian text | Required; unique; non-empty |

Initial category values in the MVP are assumed to include **بین کابینتی**, **سرویسی**, and **نما**.
Category management is not specified and is therefore not a separate CRUD feature.

## Bookmark

**Represents:** A persistent association between a user selection and a product.

| Field | Type | Rules |
|---|---|---|
| productId | Foreign key | Required; references an existing Product |
| createdAt | Timestamp | Generated when bookmarked |

**Lifecycle:**
- Toggle on creates a bookmark if absent.
- Toggle off removes the bookmark if present.
- Product deletion cascades and removes the bookmark.
- A bookmark cannot outlive its product in a valid database state.

## CalculationLine

**Represents:** One bookmarked product's customer calculation.

| Field | Type | Rules |
|---|---|---|
| productId | Stable product identifier | Required; must be currently bookmarked |
| requestedAreaHundredths | Positive integer | Required for calculation; at most two decimal places in square meters |
| tileCount | Positive integer | Derived; always ceiling-rounded |
| suppliedAreaSquareCentimeters | Exact positive integer | Derived; tile count × one-tile area in cm², with no supplied-area rounding |
| suppliedAreaDisplay | Decimal derived value | Derived for display from exact cm²; not the basis for persisted or financial rounding |
| linePriceToman | Non-negative integer | Derived from exact supplied area and product Toman per square meter; final Toman policy applied once |


**Validation:**
- Requested area must be greater than zero.
- More than two decimal places are invalid.
- Input accepts Persian digits (`۰`–`۹`) and Arabic-Indic digits (`٠`–`٩`); normalize both to ASCII before parsing.
- `.` and Arabic decimal separator `٫` are accepted as decimal separators. Grouping separators, including `,` and `٬`, are rejected to avoid ambiguous values.
- Parse the normalized decimal string directly into integer hundredths; floating-point parsing must not determine validation or tile quantity.
- Missing or invalid requested area does not contribute to totals.
- Final Toman amounts use ROUND_HALF_UP: nearest whole Toman, and exact .5 Toman rounds upward.
- Compute tile area, requested cm², tile count, and supplied cm² with integer arithmetic. Compute line price from exact supplied cm² and integer Toman/m², using integer quotient/remainder or `BigInt` to apply ROUND_HALF_UP exactly. Sum already-rounded line Toman amounts without re-rounding the total.
- Width and height must be positive or the product cannot calculate.
- Negative or non-numeric prices are invalid catalog data.

## CalculationSummary

**Represents:** The overall customer estimate.

| Field | Type | Rules |
|---|---|---|
| suppliedAreaSquareCentimeters | Exact integer | Sum of valid line supplied areas in cm²; no intermediate rounding |
| totalPriceToman | Integer | Sum of valid line prices |
| validLineCount | Integer | Number of lines with complete valid input |

## Pro Forma Invoice Preview

**Represents:** The visual in-app summary of calculation lines.

It must contain product name, dimensions, tile quantity, supplied area, Toman price per square meter,
line total, overall supplied area, and overall Toman total.

It is not persisted unless a separate requirement is approved. It does not provide PDF, printing, or external sharing.

## Database Schema

### `products`

- `id` INTEGER PRIMARY KEY AUTOINCREMENT
- `name` TEXT NOT NULL
- `category` TEXT NOT NULL
- `width_cm` INTEGER NOT NULL CHECK (width_cm > 0)
- `height_cm` INTEGER NOT NULL CHECK (height_cm > 0)
- `price_per_m2_toman` INTEGER NOT NULL CHECK (price_per_m2_toman >= 0)
- `brand` TEXT NOT NULL
- `faces` INTEGER NOT NULL CHECK (faces > 0)
- `surface_type` TEXT NOT NULL
- `color_name` TEXT NOT NULL
- `color_hex` TEXT NOT NULL
- `image_path` TEXT NOT NULL
- `created_at` INTEGER NOT NULL
- `updated_at` INTEGER NOT NULL

### `bookmarks`

- `product_id` INTEGER PRIMARY KEY
- `created_at` INTEGER NOT NULL
- FOREIGN KEY (`product_id`) REFERENCES `products(id)` ON DELETE CASCADE

## Migration Strategy

- Schema version starts at 1.
- A database helper is the only component permitted to open, create, or migrate the database.
- Initial migration creates `products` and `bookmarks` in one ordered operation.
- Future migration steps are named and ordered by target schema version.
- Migrations must preserve existing product and bookmark data.
- Destructive migrations require an explicit migration decision and a data-preservation plan before implementation.
