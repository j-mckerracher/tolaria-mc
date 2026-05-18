---
type: "Work Note"
_organized: true
change_ids: ["4945723"]
---

# Constraints — WI-4945723: Add health endpoints (E2E)

## Repository
- **Path**: `/Users/mckerracher.joshua/Code/mcs-products-mono-ui`
- **Branch**: `feature/4945723-E2E`

## Target App & E2E Project
- **App**: `rls-specimen-accessioning`
- **E2E Project**: `rls-specimen-accessioning-e2e`
- **E2E Path**: `apps/pearls/rls-specimen-accessioning-e2e`
- **Spec directory**: `apps/pearls/rls-specimen-accessioning-e2e/src/e2e/`

## Test Case References
| TC ID   | Title                                          | Steps |
|---------|-------------------------------------------------|-------|
| 4977461 | UIContainerHealthChecks_Startup                | 3     |
| 4977463 | UIContainerHealthChecks_Readiness              | 3     |
| 4977465 | UIContainerHealthChecks_Liveness               | 3     |

## Endpoints Under Test
- `/startup` — minimal check (asset_exists only)
- `/readiness` — deeper check (asset_exists, config_parse, upstream_probe)
- `/liveness` — full check (asset_exists, config_parse, upstream_probe, memory, latency, disk)

## Testability Constraints
- Health endpoints are served by the UI container's Node.js server, not the Angular app
- Must work when served locally (`nx serve` or `nx serve-static`)
- Must work in CI pipeline against served app
- Use `cy.request()` (HTTP-level), not `cy.visit()` (browser navigation)
- Follow established pattern from `rls-sendouts-ui-e2e/src/e2e/app-health-check.cy.ts`

## Existing Patterns to Reuse
- `_apiUrls.ts` environment-based URL configuration
- `cy.request()` pattern from sendouts-ui and prodcat-nexus-app health check specs
- `_testData.ts` Environment type definition

## Open Questions
- Are health endpoints available via `nx serve:development` (local dev server) or only via `nx serve-static` (containerized/built)?
- Should the base URL for health checks come from `baseUrl` (Cypress config) or from `_apiUrls.ts`?

## Assumptions
- Health endpoints are available at the same origin as the served app (same baseUrl)
- A new spec file `app-health-check.cy.ts` is appropriate since no existing spec covers health checks
- No login/auth is required for health endpoints (they are unauthenticated probes)
