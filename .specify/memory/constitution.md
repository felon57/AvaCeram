<!-- Sync Impact Report
Version change: 1.0.0 → 1.1.0
Modified principles: none
Added sections: Core Principles - VI. Modern, Minimal, Product-Focused UI/UX
Removed sections: none
Deferred TODOs: RATIFICATION_DATE still requires project adoption approval
-->

# Ava Ceram Constitution

## Core Principles

### I. Simple, Modular Architecture

The application MUST use the simplest modular structure that satisfies a requirement. Flutter and Dart
MUST provide clear responsibility boundaries, predictable naming conventions, and consistent formatting.
Overengineering, speculative abstractions, and unnecessary packages are prohibited. UI, business
logic, and data access MUST remain separate, and repository patterns MUST be used where they isolate
SQLite or file persistence without adding avoidable indirection.

### II. Provider and Local Persistence

Provider MUST be used for application state management. The local SQLite database MUST be the primary
persistent data source for product records and application data. Product images MUST be stored locally
on the device, and the database MUST persist stable references to those files. Data access SHOULD use
repository interfaces where they improve separation and testability. State, UI, and storage concerns
MUST remain independently understandable and maintainable.

### III. Offline-First Scope

The initial application MUST work fully offline. Cloud services, authentication, remote APIs, and
network-dependent feature flows MUST NOT be introduced in the initial version. The three required
feature areas are product exhibition, product CRUD management, and calculation of required tile
quantities and prices. Implementations MUST remain usable when local storage or files are unavailable.

### IV. Reliability and User Trust

User input MUST be validated at feature boundaries. Database errors, file-system errors, and unexpected
application failures MUST be handled and presented with actionable, localized feedback without exposing
secrets or unstable internal details. Business calculations, especially tile quantities and prices,
MUST use explicit rules that can be independently tested and reviewed.

### V. Persian-First, Tested Incremental Delivery

The application MUST prioritize Persian as the primary experience and MUST support proper RTL layouts,
text, and direction-aware interactions. Important business logic, especially product management and
area/price calculations, MUST have focused automated tests. Features MUST be delivered incrementally,
and each increment MUST be verified by relevant tests before implementation is considered complete.

### VI. Modern, Minimal, Product-Focused UI/UX

Every screen MUST use a modern, minimal, clean, and practical visual language. Decoration MUST NOT
compete with usability or product content. Spacing, alignment, typography, and visual hierarchy MUST
be consistent. The application MUST use a shared design system for colors, typography, spacing, corner
radii, icons, and reusable components. Persian text and RTL direction MUST be considered from the
initial design of every screen, and layouts MUST adapt to the Android phone sizes supported by the
application. Product exhibition screens MUST keep product imagery central. Screens MUST use
page-appropriate layouts and reusable components rather than relying solely on Flutter widgets'
default arrangements. Visual quality MUST be an acceptance criterion for every screen; reviews MUST
check consistency, readability, responsiveness, usability, and product-image prominence where
applicable.

## Offline and Persistence Constraints

A device-local SQLite database MUST remain the source of truth for product metadata. Local image files
MUST have durable references in SQLite, and implementations MUST handle missing, moved, or unwritable
files. The initial version MUST make no remote API, cloud synchronization, authentication, or
server-dependent behavioral requirement. Packages MUST be reliable and actively maintained, support
the project's target platforms, and account for package availability and development constraints in
Iran. A new package MUST be justified by a concrete need rather than convenience alone.

## Development Workflow

Implementation MUST follow the specification and plan for the feature being built. UI, business logic,
and data access MUST be checked as separate responsibilities. Product CRUD and exhibition behavior,
RTL/Persian presentation, local image handling, offline operation, validation, error handling, and
area/price calculations MUST receive appropriate targeted verification. Reviewers MUST reject
unjustified complexity, architectural leakage, untested important calculations, and changes that
introduce online dependencies. The project MUST use a single Dart formatting standard and clear,
idiomatic names that describe responsibilities.

## Governance

This constitution supersedes conflicting informal project practices. Amendments MUST document the
motivation, affected principles, migration impact, and approval through the repository review process.
Semantic versioning applies: MAJOR for incompatible governance or principle redefinitions, MINOR for
new or materially expanded principles or sections, and PATCH for clarification or non-semantic
refinements. Every pull request and review MUST verify applicable compliance, and unresolved exceptions
MUST be recorded with an owner and resolution plan.

**Version**: 1.1.0 | **Ratified**: TODO(RATIFICATION_DATE): record the project adoption date | **Last Amended**: 2026-12-10
