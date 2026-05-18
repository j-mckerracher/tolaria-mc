---
type: "Work Note"
_organized: true
change_ids: ["4908156"]
belongs_to: ["[[Final Summary — Change ID 4908156]]"]
---

# Constraints for 4908156

## Technical Context

- **Framework**: Angular 19.2.14 with signals, OnPush change detection
- **UI Library**: PrimeNG 19.0.6 via design system wrappers
- **State Management**: @ngrx/signals 19.0.1 (signalStore pattern)
- **Component**: Use `ds-multiselect` from `@rls/shared/ui/design-system` (NOT legacy multiselect)
- **Data Source**: `TRIAGE_MAPPINGS` in `libs/shared/data-access/orders-data-access/src/lib/types/triageReasonTypes.ts` (74 entries)
- **Visual Reference**: `agent-context/multi-select.png` — shows multi-select dropdown with checkboxes, search/filter input, and "N selected" display

## Architecture Decisions

- Filter controls live in `TriageHeaderComponent` (header area above table, NOT column headers)
- Filter state managed by `TriageFilterService` (signals-based, sessionStorage persistence)
- Feature component (`TriageWorklistFeatComponent`) acts as orchestrator, exposing service signals
- FormControl ↔ Signal bridge pattern for ds-multiselect integration
- Filter applies to full dataset before pagination (AC4)

## Examples

- **Production Reference**: Order Search Form (`libs/pearls/order-system-viewer/ui/orders-search-ui/src/lib/components/order-search-form/`) uses ds-multiselect with filter enabled
- **Test Harness**: `libs/shared/ui/design-system/src/testing/test-harnesses/multi-select.component.test-harness.ts`

## Non-Functional Requirements

- Type-ahead must be responsive with 74+ options
- Filter state persists across page refresh (sessionStorage)
- Filter resets on new tab/window (sessionStorage scoping)

## Open Questions

- None identified — accumulated knowledge provides sufficient context
