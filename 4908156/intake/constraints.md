---
type: "Work Note"
_organized: true
change_ids: ["4908156"]
belongs_to: ["[[Final Summary — Change ID 4908156]]"]
---

# Constraints for 4908156

## Technical Context

- **Brownfield**: Existing Triage Worklist in the mcs-products-mono-ui Nx monorepo
- **UI Pattern**: Multi-select dropdown with type-ahead (see example image: `agent-context/images/example.png`)
- **PrimeNG**: Project uses PrimeNG v19 — the multi-select component (`p-multiSelect`) is the likely candidate
- **Server-side filtering**: AC4 requires filtering across all pages, implying server-side or full-dataset filtering rather than client-only visible rows

## Examples

- Example image shows a multi-select dropdown with:
  - "3 selected" summary display
  - Search/filter input with magnifying glass icon
  - Checkbox list with selectable options
  - Blue checked state for selected items

## Non-Functional Requirements

- Filter should be performant with type-ahead (real-time filtering as user types)
- Must integrate with existing table pagination/data loading patterns

## Open Questions

- None identified — ACs are clear and testable

## Lessons Applied (from agent-context/lessons.md)

- **AC noun mapping**: Must map "Triage Reasons" to concrete code entities (component, service, enum/type, API endpoint) before planning
- **Pipeline tracing**: Must trace the full data flow: API → service → component → table header → filter → re-query
- **Save-path coverage**: If filtering triggers data re-fetch, all entry paths must be verified
