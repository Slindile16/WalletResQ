# WalletResQ architecture

WalletResQ uses a feature-first Clean Architecture approach.

## Layers

- **Presentation:** Flutter screens, widgets and UI state.
- **Application:** use cases and feature orchestration.
- **Domain:** business entities, rules and repository contracts.
- **Data:** repository implementations and external/local data sources.

Dependencies should point inward: presentation and data depend on application/domain contracts; domain remains independent of Flutter and infrastructure.

## Top-level structure

- `lib/app`: application composition and global configuration.
- `lib/core`: shared theme, constants, routing, services and utilities.
- `lib/features`: independently organised product features.
- `lib/shared`: reusable UI components that are not owned by one feature.

Feature-specific layers will be introduced as each feature is implemented. Avoid creating empty abstractions before they are needed.
