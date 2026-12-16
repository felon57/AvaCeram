# Feature Specification: Ava Ceram MVP

**Feature Branch**: `001-ava-ceram-mvp`

**Created**: 2026-12-09

**Status**: Draft

**Input**: User description: "Create a complete product specification for the Ava Ceram MVP, an offline-first Persian Flutter application with product exhibition, product management, and customer-facing tile quantity and price calculation."

## Product Overview

Ava Ceram is a Persian-first application for browsing ceramic products, maintaining the seller's product catalog, and preparing a customer-facing product quantity and price calculation.

The MVP has three integrated screens:

1. **Exhibition (نمایشگاه)** — Browse and filter a shared product catalog, inspect product details, and bookmark products.
2. **Management (مدیریت محصولات)** — Add, edit, search, and delete products in the shared catalog.
3. **Calculation (محاسبه)** — Use persisted bookmarks to calculate tile quantities, supplied areas, prices, and a simple pro forma invoice preview.

All actors use the same local product catalog. Changes made by the seller must be visible wherever catalog products are displayed.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Browse and Inspect Ceramic Products (Priority: P1)

As a customer, I want to browse Persian product categories and inspect product details so that I can identify suitable ceramic products.

**Why this priority**: Product browsing is the primary exhibition experience and is the entry point for the application's main customer journey.

**Independent Test**: Start with a populated catalog and verify that categories, product cards, filters, bookmarking, and the compact detail overlay work without using management or calculation features.

**Acceptance Scenarios**:

1. **Given** the catalog contains products in multiple categories, **When** the customer opens the Exhibition screen, **Then** category tabs are shown at the top and the products for the selected category are shown in a grid below a subtle divider.
2. **Given** the customer selects a category, **When** matching products exist, **Then** only products from that category are shown.
3. **Given** products have dimensions, colors, and surface types, **When** the customer applies filters, **Then** the grid shows only products matching the selected dimensions, color, and surface type criteria.
4. **Given** a product card is visible, **When** the customer activates the card, **Then** a compact overlay or bottom-sheet detail view opens over a dimmed background.
5. **Given** the detail view is open, **When** the customer activates the close button or dismiss action, **Then** the detail view closes and the Exhibition screen is visible again.
6. **Given** a product is displayed, **When** the customer opens its details, **Then** the large image, dimensions, product name, Toman price per square meter, brand, number of faces, surface type, and a colored representation of the color are visible.
7. **Given** a product is unbookmarked, **When** the customer activates its bookmark action, **Then** it becomes bookmarked and the change is visibly reflected on the card and detail view.
8. **Given** a product is bookmarked, **When** the customer activates its bookmark action again, **Then** it becomes unbookmarked and the change is visibly reflected on the card and detail view.

---

### User Story 2 - Manage the Shared Product Catalog (Priority: P1)

As a seller, I want to add, edit, search, and delete products so that the shared catalog remains accurate and useful.

**Why this priority**: Management enables the catalog and its persisted product data, which is required by browsing and calculation.

**Independent Test**: Start with a known catalog, add a valid product, edit it, search for it, and delete it while confirming that exhibition behavior changes consistently.

**Acceptance Scenarios**:

1. **Given** the seller opens Product Management, **When** the seller chooses to add a product, **Then** a form is shown for name, category, width, height, price per square meter, brand, number of faces, surface type, color, and image.
2. **Given** required product fields are missing or invalid, **When** the seller submits the form, **Then** the product is not saved and clear validation feedback identifies the invalid fields.
3. **Given** required information and an eligible image are provided, **When** the seller saves a product, **Then** the product is added to the shared catalog and appears in its category on Exhibition.
4. **Given** an existing product is selected for editing, **When** the seller changes fields and saves, **Then** the updated information is reflected everywhere that product is displayed.
5. **Given** the catalog has multiple products, **When** the seller searches in Management, **Then** matching products are displayed according to the seller's entered text.
6. **Given** an existing product is selected for deletion, **When** the seller activates deletion, **Then** a confirmation dialog explains that the product will be removed from Exhibition and the bookmarked products list.
7. **Given** the deletion warning is visible, **When** the seller explicitly confirms, **Then** the product is removed from the shared catalog, the bookmarked products list, and any active calculation list.
8. **Given** the deletion warning is visible, **When** the seller cancels, **Then** the product and all existing references remain unchanged.
9. **Given** products and images were previously saved, **When** the application restarts, **Then** the product information and available images remain accessible.

---

### User Story 3 - Calculate Tiles and Prepare a Customer Preview (Priority: P1)

As a customer or seller, I want to enter an area for bookmarked products and see whole-tile quantities, supplied areas, and final prices so that I can prepare an accurate customer-facing estimate.

**Why this priority**: Calculation is the application's main business outcome and distinguishes it from a simple product catalog.

**Independent Test**: Bookmark known products, enter valid requested areas, and verify tile rounding, supplied area, pricing, totals, and the invoice preview independently of catalog editing.

**Acceptance Scenarios**:

1. **Given** one or more products are bookmarked, **When** the customer opens Calculation, **Then** all currently bookmarked products are displayed.
2. **Given** a bookmarked product with width and height dimensions, **When** the customer enters a requested area in square meters, **Then** the system calculates the required quantity as the smallest whole tile count whose supplied area is at least the requested area.
3. **Given** a 60 × 120 cm tile, **When** the customer requests 1 square meter, **Then** the system calculates 2 tiles, a supplied area of 1.44 square meters, and a price of 1.44 times the product's price per square meter.
4. **Given** one or more area entries are completed, **When** the calculation updates, **Then** the overall requested or supplied area and total price are displayed using Toman.
5. **Given** all bookmarked product calculations are complete, **When** the customer opens or views the invoice preview, **Then** a simple customer-facing pro forma preview shows product information, quantities, supplied areas, unit prices, and final prices.

---

### Edge Cases

- What happens when the catalog is empty in Exhibition, Management, or Calculation?
- How does the system handle a bookmarked product whose catalog entry is deleted or missing?
- How does the system handle a product image that is missing, deleted from the device, or unreadable?
- How does the system handle a requested area that is zero, negative, not numeric, or provided with more than two decimal places?
- How does the system handle non-positive dimensions, missing dimensions, or dimensions that do not support a valid tile area calculation?
- How does the system round quantities for dimensions and partial tiles?
- How does the system handle a product with a price of zero, a negative price, or an unexpectedly high price?
- How does the system handle a filter combination with no matching products?
- How does the system handle the first launch with no bookmarks or no previously saved catalog data?
- How does the system handle duplicate bookmark actions or stale bookmark selections after product changes or restart?
- How does the system present values if there are no area entries or some bookmarked products have no entered area?
- The pro forma preview is visual and in-app only; it does not provide PDF, printing, or external sharing.
- How does the system behave when only the width or only the height is edited for an existing tile dimension?

## Requirements *(mandatory)*

### Product Overview Requirements

- **FR-001**: System MUST provide exactly three integrated main screens for the MVP: Exhibition, Product Management, and Calculation.
- **FR-002**: Exhibition, Management, and Calculation MUST use the same catalog and current product data.
- **FR-003**: The interface MUST prioritize Persian content and MUST support full right-to-left layout and direction-aware interactions.
- **FR-004**: The application MUST operate without network, cloud, authentication, or remote API dependencies in the MVP.
- **FR-005**: Product information and bookmarks MUST remain available after the application restarts.

### Exhibition Requirements

- **FR-006**: The Exhibition screen MUST display category tabs at the top, including the example categories **بین کابینتی**, **سرویسی**, and **نما**, with future categories supported if added by the seller.
- **FR-007**: The category tabs MUST be visually separated from the product grid by a subtle divider.
- **FR-008**: The Exhibition screen MUST display products in a grid layout.
- **FR-009**: Each product card MUST prioritize a product image, then show dimensions and a bookmark action beneath the image.
- **FR-010**: The Exhibition screen MUST allow customers to bookmark and unbookmark products.
- **FR-011**: The Exhibition screen MUST provide filters for dimensions, color, and surface type.
- **FR-012**: The Exhibition screen MUST NOT provide product text search or price filtering.
- **FR-013**: Selecting a product MUST open a compact overlay or bottom-sheet detail view instead of navigating to a separate page.
- **FR-014**: The background MUST be dimmed while the compact detail view is open.
- **FR-015**: The detail view MUST include a visible close action.
- **FR-016**: The detail view MUST display a large product image, dimensions, product name, price per square meter in Toman, brand, number of faces, surface type value, and color as a colored circle.
- **FR-017**: The detail view MUST provide bookmark and share actions.
- **FR-018**: A change in a product's catalog data or image MUST be reflected in the Exhibition view without requiring a separate synchronized action.

### Product Management Requirements

- **FR-019**: The Management screen MUST allow the seller to create, view, edit, and delete products.
- **FR-020**: The Management screen MUST allow searching within the product catalog.
- **FR-021**: The Management product form MUST allow selection of a product image from the device gallery.
- **FR-022**: The Management product form MUST expose every catalog field displayed in Exhibition: name, category, width, height, price per square meter, brand, number of faces, surface type, and color.
- **FR-023**: The system MUST validate required product fields before saving and identify invalid or missing values clearly.
- **FR-024**: Required fields MUST include product name, category, width, height, price per square meter, brand, number of faces, surface type, color, and image.
- **FR-025**: Width and height MUST be positive physical dimensions expressed consistently in centimeters.
- **FR-026**: Price per square meter MUST be a non-negative whole-Toman value. Product integer fields MUST accept Persian and Arabic-Indic digits.
- **FR-027**: Number of faces MUST be a positive whole number.
- **FR-028**: Saving a product change MUST update the shared catalog immediately for Exhibition and Calculation data.
- **FR-029**: Before deleting a product, the seller MUST receive a confirmation dialog stating that the product will be removed from Exhibition and the bookmarked products list. Deleting must require explicit confirmation and MUST remove the product from the catalog, bookmarked selections, and any active calculation list. Canceling the dialog MUST leave all data unchanged.
- **FR-030**: Product information and the selected image reference or stored copy MUST remain available after application restart.

### Calculation Requirements

- **FR-031**: The Calculation screen MUST display every currently bookmarked product.
- **FR-032**: The user MUST be able to enter a positive requested area in square meters for each bookmarked product, with up to two decimal places and no arbitrary maximum area limit. Input MUST accept Persian and Arabic-Indic digits and either `.` or Arabic decimal separator `٫`; grouping separators MUST be rejected.
- **FR-033**: The system MUST calculate tile area using the stored physical width and height in centimeters: tile area in square meters = (width × height) / 10,000.
- **FR-034**: The system MUST calculate the minimum whole tile quantity that supplies at least the requested area.
- **FR-035**: Tile quantity MUST always be a whole number rounded up, never down or to the nearest number.
- **FR-036**: The system MUST calculate the actual supplied area as the whole tile quantity multiplied by the tile's physical area.
- **FR-037**: The system MUST calculate the line price as exact actual supplied area multiplied by the product's whole-Toman price per square meter, then round once to the nearest whole Toman using ROUND_HALF_UP.
- **FR-038**: The system MUST calculate the overall supplied area and total Toman price across entered bookmarked product lines by summing exact supplied areas and already-rounded line prices without re-rounding the total.
- **FR-039**: The Calculation screen MUST display the overall supplied area and overall Toman price clearly.
- **FR-040**: The system MUST provide a simple in-app, customer-facing visual pro forma invoice preview containing product name, dimensions, tile quantity, supplied area, Toman price per square meter, and line total. PDF, printing, and external pro forma sharing MUST NOT be included in the MVP.
- **FR-041**: If a bookmarked product has no valid positive requested area with no more than two decimal places, that line MUST NOT contribute to totals until a valid area is entered.
- **FR-042**: A 60 × 120 cm product with a 1 square meter request MUST produce 2 tiles, 1.44 square meters of supplied area, and a line price of 1.44 multiplied by the product price per square meter.
- **FR-043**: Changing a tile product's dimensions or price MUST update subsequent calculation results for that product. The final price MUST use the whole-tile supplied area, never the originally requested area alone.

### General Persistence and State Requirements

- **FR-044**: The system MUST persist catalog changes locally.
- **FR-045**: The system MUST persist bookmark state locally.
- **FR-046**: The system MUST restore catalog data, local product images, and bookmarks after restart.
- **FR-047**: The system MUST handle empty states, invalid inputs, missing images, deleted bookmarked products, and calculation edge cases with understandable Persian feedback.
- **FR-048**: Toman MUST be the displayed currency label or symbol for prices and totals.

### Key Entities

- **Product**: Shared catalog record containing name, category, width, height, Toman price per square meter, brand, number of faces, surface type, color, and local image reference.
- **Category**: A seller-facing or predefined grouping used to organize products and populate the Exhibition tabs.
- **Bookmark**: A persistent association between a customer-facing browsing selection and a Product.
- **Calculation Line**: A temporary or persisted customer calculation view for one bookmarked product, including requested area and derived tile quantity, supplied area, and price.
- **Pro Forma Invoice Preview**: A customer-facing summary of calculation lines, overall supplied area, and overall Toman price.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In usability testing, at least 90% of first-time users can locate, open, and close a product detail overlay within 60 seconds.
- **SC-002**: In usability testing, at least 90% of sellers can create a complete valid product and confirm it appears in the matching Exhibition category within 2 minutes.
- **SC-003**: In usability testing, at least 90% of users can bookmark a product and complete a calculation for it within 90 seconds.
- **SC-004**: For 100% of tested valid dimension combinations, tile quantities follow whole-tile ceiling rules and supplied areas match the final count exactly.
- **SC-005**: The 60 × 120 cm example produces exactly 2 tiles and 1.44 square meters for a 1 square meter request across every test run.
- **SC-006**: 100% of tested product, bookmark, and image changes remain available after application restart.
- **SC-007**: At least 95% of users can understand why an invalid or missing area or required field was rejected without developer assistance.
- **SC-008**: Exhibition filters combine predictably and return only products matching every selected criterion in 100% of test scenarios.
- **SC-009**: The pro forma preview includes all required product and total fields in 100% of completed calculation sessions.
- **SC-010**: The MVP performs every catalog, bookmark, management, and calculation workflow with no network connection in 100% of tested offline sessions.

## Assumptions

- The user of Product Management is a trusted local seller operating on the same application installation; no login or cloud role model is required.
- The default category set includes **بین کابینتی**, **سرویسی**, and **نما**; adding, renaming, or removing categories is not explicitly required in the MVP and remains an unresolved business rule if editing categories is requested.
- Dimensions are displayed and entered in centimeters and converted to square meters for calculation using 10,000 square centimeters per square meter.
- Area requests may contain decimal values, and display precision will be consistent enough to show fractions of a square meter without inventing additional rounding rules.
- Prices are recorded as Toman per square meter and are not converted to other currencies.
- Deleting a product removes its bookmark and no archive or deleted-product history is included in the MVP.
- The catalog and bookmarks apply to the full application installation rather than separate online accounts.
- Sharing an Exhibition product detail is a user-facing share action, while the exact share destination is left to normal device capabilities.
- The pro forma preview is a visual in-app preview only; printing, PDF export, and external sending are excluded from the MVP.
- Missing or unreadable product images receive a clear placeholder and do not prevent product or calculation information from being used.

## Dependencies and Constraints

- The MVP depends on persistent local device storage and local access to images selected from the gallery.
- The MVP MUST remain fully functional offline and MUST NOT depend on remote APIs, cloud synchronization, authentication, or online package services.
- The specification does not require implementation architecture or framework-specific file structure decisions.
- Product management, exhibition, and calculation share one catalog and consistent bookmark state.
- The initial scope excludes product search on Exhibition, price filtering on Exhibition, category management, account systems, and online features unless separately approved.
