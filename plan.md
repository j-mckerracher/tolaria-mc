---
type: "Work Note"
_organized: true
---

# Refactoring Requirements Specification

## Purpose

This document captures the **explicit requirements** for the repository refactor discussed in this session. It is a requirements artifact only. It does **not** prescribe implementation steps beyond the dependency relationships already tracked in `todos` / `todo_deps`.

## Problem Statement

The current Nx monorepo creates too much coupling around `libs/shared`. When one team changes a shared library, every consuming team is immediately exposed to those changes. The repository also has operational friction around Nx, Docker, CI/CD complexity, and slow test execution. The desired direction is to reduce team interference, support independent adoption of shared changes, simplify the app workspace, and preserve existing testing investments.

## Confirmed Direction From This Conversation

| Topic | Decision |
| --- | --- |
| Repository topology | Final state uses **three repositories**: **(1)** design-system/storybook, **(2)** shared libraries, **(3)** consolidated apps |
| Design system & Storybook | Move to a **dedicated repository** separate from both shared libraries and apps |
| Shared libraries | Move non-design-system shared code to a **separate shared-library monorepo** that publishes npm packages |
| App repository | Keep consolidated apps in a **single app-consolidation monorepo** |
| Nx | **Fully remove Nx** from the apps repo |
| App structure | Consolidate the `apps/` directory; PEARLS becomes **1-2 apps**, Product Catalog remains **1 app** |
| Product logic in libs | Move product-specific logic out of `libs/pearls` and `libs/product-catalog` and into the consolidated apps |
| Shared package adoption | Apps choose package versions independently |
| Deployment independence | It must still be possible to deploy **PEARLS without Product Catalog** |
| Test execution | **Maximize parallelism**: across apps, across suites, and within an app where feasible |
| Test stack | Keep **Cypress component tests, Cypress E2E tests, and Jest** |

## Current-State Summary

### Applications

- **PEARLS** currently has 6 Angular apps plus 6 E2E apps:
  - `rls-accession-portal-ui`
  - `rls-specimen-accessioning`
  - `rls-sendouts-ui`
  - `rls-order-system-viewer-app`
  - `rls-core-home-app`
  - `rls-core-admin-app`
- **Product Catalog** currently has 1 Angular app plus 1 E2E app:
  - `prodcat-nexus-app`
- **Shared server**:
  - `apps/web-server`

### Shared libraries

The repository currently centralizes shared behavior under `libs/shared`, including:

- Design-system/storybook-oriented code that should move together into a dedicated repo:
  - `pattern-library`
  - `ui/design-system`
  - `storybook-host-shared`
  - any shared UI/component packages that are owned as part of the design system contract
- **General shared-library code that should move into the shared-library repo**:
  - `core`
  - `state`
  - `data-access/orders-data-access`
  - `models/orders-data`
  - `utils/date-utils`
  - `utils/string-utils`
  - `utils/export-utils`
  - `utils/form-input-utils`
  - `common-testing`
  - `cypress-testing`
  - `node-testing`
- **Nx-specific shared-folder tooling that should not survive the refactor**:
  - `plugins/mcs-plugin`

### Product-specific libraries

- `libs/pearls/**` contains feature, UI, common, and data-access libraries for PEARLS scopes.
- `libs/product-catalog/**` contains the same kind of layering for Product Catalog.
- These product-specific libs are intended to be **absorbed into the consolidated apps**, not retained as separate packages.

### Tooling and pipeline observations

- The workspace is currently built around **Nx v20**.
- It relies on a custom Nx plugin: `libs/shared/plugins/mcs-plugin`.
- Module boundaries are enforced with `@nx/enforce-module-boundaries`.
- CI/CD is Azure DevOps with per-app pipeline YAML files.
- Docker currently has Nx-aware build/test assumptions.
- Cypress component test execution currently uses a workaround script:
  - `tools/scripts/merge-affected-component-tests.ts`

## Requirement Inventory From Tracked Todos

| Todo ID | Requirement Area | Depends On |
| --- | --- | --- |
| `req-shared-packages` | Shared Library Repo & npm Packages | — |
| `req-app-consolidation` | App Consolidation | `req-shared-packages` |
| `req-nx-removal` | Nx Removal | `req-shared-packages` |
| `req-testing-parallelism` | Testing & Parallelism | `req-nx-removal` |
| `req-cicd-pipelines` | CI/CD Pipeline Architecture | `req-app-consolidation`, `req-nx-removal` |
| `req-migration-constraints` | Migration Constraints | — |
| `req-design-system` | Design System Repo & Storybook | — |

---

## REQ-1: Shared Library Repo & npm Packages (`req-shared-packages`)

### REQ-1.1 Repository model

- The solution **MUST** create a separate repository dedicated to **non-design-system shared packages**.
- That repository **MUST** support publishing multiple packages from a single codebase.
- The packages **MUST** publish to the existing Azure DevOps private npm registry.

### REQ-1.2 Package ownership and scope

- Each existing **non-design-system** shared library with distinct ownership/use **MUST** become its own npm package or explicitly justified package grouping.
- The default expectation is **one package per current non-design-system shared library**, not one giant shared package.
- Product-specific code from `libs/pearls/**` and `libs/product-catalog/**` **MUST NOT** move into the shared-library repo.
- Design-system and Storybook code **MUST NOT** live in this shared-library repo; they belong to the dedicated design-system/storybook repo covered by `req-design-system`.

### REQ-1.3 Independent versioning

- Each shared package **MUST** support independent semantic versioning.
- Different apps **MUST** be able to consume different versions of the same shared package at the same time.
- Publishing a new shared package version **MUST NOT** force all apps to upgrade immediately.

### REQ-1.4 Suggested package mapping

The requirements assume package coverage at least equivalent to the current **non-design-system** shared libs:

| Current path | Expected package |
| --- | --- |
| `libs/shared/core` | `@mcs/core` |
| `libs/shared/state` | `@mcs/state` |
| `libs/shared/data-access/orders-data-access` | `@mcs/orders-data-access` |
| `libs/shared/models/orders-data` | `@mcs/orders-data-models` |
| `libs/shared/utils/date-utils` | `@mcs/date-utils` |
| `libs/shared/utils/string-utils` | `@mcs/string-utils` |
| `libs/shared/utils/export-utils` | `@mcs/export-utils` |
| `libs/shared/utils/form-input-utils` | `@mcs/form-input-utils` |
| `libs/shared/common-testing` | `@mcs/common-testing` |
| `libs/shared/cypress-testing` | `@mcs/cypress-testing` |
| `libs/shared/node-testing` | `@mcs/node-testing` |

Design-system-oriented packages are defined under `REQ-7`.

### REQ-1.5 Testing exports

- Shared packages that currently expose testing helpers **MUST** preserve a `/testing` export pattern or equivalent stable public API.
- Existing harness and testing utility consumers **MUST** have a supported migration path.

### REQ-1.6 Dependency hygiene

- Shared packages **MUST NOT** introduce circular dependencies.
- Inter-package dependencies **MUST** be explicit and minimal.
- Utility-style packages **SHOULD** remain leaf dependencies where possible.

### REQ-1.7 Shared package CI/CD

- The shared-library repo **MUST** build, lint, test, version, and publish packages in CI.
- CI **MUST** publish only the packages intended for release.
- The release workflow **SHOULD** support prereleases for validation before broad app adoption.

---

## REQ-2: App Consolidation (`req-app-consolidation`)

### REQ-2.1 PEARLS consolidation target

- The six current PEARLS apps **MUST** consolidate into **no more than two deployable apps**.
- The preferred target is:
  - one primary PEARLS application
  - optionally one separate admin-oriented PEARLS application if needed

### REQ-2.2 Product Catalog target

- Product Catalog **MUST** remain a single deployable app.

### REQ-2.3 Logic placement

- Product-specific logic currently in `libs/pearls/**` **MUST** move into the consolidated PEARLS app(s).
- Product-specific logic currently in `libs/product-catalog/**` **MUST** move into the Product Catalog app.
- The refactor **MUST NOT** preserve the current product-specific library layering as independent publishable units.

### REQ-2.4 Directory simplification

- The `apps/` directory **MUST** be simplified so the final app layout reflects the consolidated deployable units.
- The solution **MUST** reduce the current sprawl of app folders and app-specific E2E wrappers.

### REQ-2.5 Routing and composition

- Consolidated apps **MUST** preserve the current user workflows and navigation paths.
- Feature areas currently separated by app boundary **SHOULD** become route- or domain-based modules/features within the consolidated app.
- Lazy loading **SHOULD** be used where it helps preserve startup and deployment characteristics.

### REQ-2.6 Independent deployment

- It **MUST** remain possible to deploy PEARLS independently from Product Catalog.
- Independent deployment **MUST NOT** depend on Nx affected graph behavior.

---

## REQ-3: Nx Removal (`req-nx-removal`)

### REQ-3.1 Workspace tooling

- The apps repo **MUST** fully remove Nx as the build/task orchestration layer.
- The apps repo **MUST** replace Nx commands with standard Angular CLI and/or plain Node/npm script execution.

### REQ-3.2 Nx-specific artifacts

- The refactor **MUST** remove or replace:
  - `nx.json`
  - per-project `project.json` files
  - `@nx/*` package dependencies
  - Nx plugin registration
  - `.nx/` artifacts where applicable

### REQ-3.3 Custom Nx plugin

- `libs/shared/plugins/mcs-plugin` **MUST** be retired or replaced.
- Any developer workflows currently depending on custom Nx generators **MUST** gain a non-Nx replacement or documented manual alternative.

### REQ-3.4 Module boundaries

- Nx-specific module-boundary enforcement **MUST** be removed.
- If import restrictions are still required, they **SHOULD** be reimplemented with standard ESLint/import rules or through repo/package structure.

### REQ-3.5 Caching and affected behavior

- The final design **MUST NOT** depend on Nx caching or `affected:*` commands.
- Any required selective-build behavior **MUST** move to CI path filters, git-diff logic, or app/package-level scripts.

---

## REQ-4: Testing & Parallelism (`req-testing-parallelism`)

### REQ-4.1 Preserve current test stack

- The refactor **MUST** keep:
  - Cypress component tests
  - Cypress E2E tests
  - Jest unit tests

### REQ-4.2 Parallelism across apps

- PEARLS and Product Catalog test execution **MUST** be able to run in parallel in CI.

### REQ-4.3 Parallelism within an app

- For the same app, component tests and E2E tests **MUST** be able to run in parallel where infrastructure permits.
- Jest **SHOULD** also be able to run in parallel with Cypress jobs.

### REQ-4.4 Maximum practical parallelism

- The pipeline design **MUST** optimize for maximum practical parallelism:
  - across apps
  - across test suites
  - within a suite when sharding or native parallelization is available

### REQ-4.5 Current Cypress performance workaround

- The future design **MUST** address the need currently served by `merge-affected-component-tests.ts`.
- The solution **SHOULD** reduce component-test startup bottlenecks rather than carry forward Nx-specific workarounds unchanged.

### REQ-4.6 Test conventions

- The refactor **MUST** preserve the current testing conventions that matter to the team:
  - test harness usage
  - `data-test-id` conventions
  - shared testing utilities
  - code coverage/reporting behavior, or an agreed equivalent

---

## REQ-5: CI/CD Pipeline Architecture (`req-cicd-pipelines`)

### REQ-5.1 Repository-level pipelines

- The final topology **MUST** support independent CI/CD for all three repositories:
  - design-system/storybook repo
  - shared-library repo
  - app-consolidation repo

### REQ-5.2 App-level pipelines

- Each deployable app **MUST** have its own Azure DevOps pipeline definition or clearly independent pipeline path.
- A pipeline for one app **MUST NOT** require building or deploying unrelated apps.

### REQ-5.3 Path-based triggering

- CI/CD **SHOULD** use path-aware triggers or equivalent change detection so that app builds are scoped to relevant changes.

### REQ-5.4 Shared package adoption flow

- The pipeline/release model **MUST** support:
  1. a team publishes a shared package version
  2. consuming apps adopt that version on their own schedule
  3. deployment remains independent per app

### REQ-5.5 Docker simplification

- Docker build/test flows **MUST** no longer depend on Nx commands.
- Container build logic **SHOULD** simplify around standard app builds and test runners.

### REQ-5.6 Environment continuity

- The existing multi-environment deployment model (dev, test, stage, pen, prod where applicable) **MUST** be preserved unless explicitly changed by the business.

---

## REQ-6: Migration Constraints (`req-migration-constraints`)

### REQ-6.1 Functional parity

- The refactor **MUST** preserve current business behavior.
- Existing critical workflows **MUST NOT** regress.

### REQ-6.2 Incremental adoption

- The migration approach **SHOULD** support staged adoption rather than a single all-at-once cutover.
- Shared package extraction and app consolidation **SHOULD** be capable of being sequenced.

### REQ-6.3 Import migration

- Current local library imports **MUST** have a clear migration path:
  - non-design-system shared imports move to shared-library npm package imports
  - design-system/storybook-owned imports move to packages from the design-system repo
  - product-specific imports move to app-internal imports

### REQ-6.4 Developer workflow continuity

- The refactor **MUST** define the new developer workflow for:
  - local app startup
  - component tests
  - E2E tests
  - unit tests
  - adding new features/components

### REQ-6.5 Documentation

- The future-state architecture **MUST** be documented clearly enough that teams can work without Nx-specific tribal knowledge.

---

## REQ-7: Design System Repo & Storybook (`req-design-system`)

### REQ-7.1 Dedicated repository

- Design-system code and Storybook code **MUST** live in their own repository.
- This repository **MUST** be separate from both:
  - the shared-library repo
  - the app-consolidation repo
- The design-system/storybook repo **MUST** be treated as a first-class top-level target of the refactor, not as a sub-area of the shared-library repo.

### REQ-7.2 Minimum scope

- At minimum, the dedicated design-system/storybook repo **MUST** own:
  - `libs/shared/pattern-library`
  - `libs/shared/ui/design-system`
  - `libs/shared/storybook-host-shared`
  - Storybook configuration and code used to document/design shared UI
- Shared UI/component packages that are design-system-owned **SHOULD** be colocated here instead of in the general shared-library repo.

### REQ-7.3 Package consumption

- The pattern library **MUST** remain consumable by all apps after extraction.
- Theme assets, icons, tokens, and shared styling hooks **MUST** remain available from this repo's published packages.
- Shared design-system components **MUST** remain centrally owned and reusable across apps.
- Consumers **MUST** be able to upgrade design-system packages independently, like other shared packages.

### REQ-7.4 Storybook

- Storybook **MUST** continue to exist for shared UI/design-system work.
- Storybook hosting **MUST** move with the design-system repo and **MUST NOT** remain coupled to the apps repo.

---

## Dependency Notes From `todo_deps`

These dependencies express the logical foundation of the requirements:

1. **Shared packages first**: both app consolidation and Nx removal depend on the shared-package model being defined.
2. **Nx removal before test parallelism requirements are finalized**: the testing model depends on the post-Nx execution model.
3. **CI/CD requirements depend on both app consolidation and Nx removal**: pipeline design must match the final app topology and non-Nx tooling.
4. **Migration constraints and design-system requirements are cross-cutting**: they apply regardless of the sequencing.
5. **The final target is three repos, not two**: design-system/storybook is distinct from the general shared-library repo.

## Out of Scope for This Artifact

- Detailed implementation sequencing
- Effort estimates
- Branching strategy for the migration
- Exact package manager / release tool selection
- Final decision on whether PEARLS needs one consolidated app or two, beyond the agreed **1-2 app** constraint

## Result

The requirements above define the target constraints for the refactor:

- design-system and Storybook code move to a dedicated repository
- non-design-system shared code moves to independently versioned npm packages in a separate shared-library repo
- app-specific logic moves into a consolidated apps repo
- Nx is removed from the app workspace
- PEARLS and Product Catalog remain independently deployable
- Cypress/Jest remain in place
- test execution is redesigned for maximum parallelism
