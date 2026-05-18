---
type: "Work Item"
_organized: true
change_ids: ["4826558"]
---

# WI-4826558 — Show Multiple in Specimen Attribute and Triage Resolution

## Commit
`13c8655d` on `feature/4826558-show-multiple-in-dropdowns`

## Changes (4 files, +119/-28)

| File | Change |
|------|--------|
| `test-pill-common.component.ts` | +10 — `specimenAttributeStyles` + `triageResolutionStyles` linkedSignals |
| `test-pill-common.component.html` | +4 — `[labelOverride]` + `[nonPreferredStyles]` bindings |
| `tests.middleware.spec.ts` | +76 — 4 unit tests for `hasMultiple` array/scalar validation |
| `...NotDefaults-NotReceipted.cy.ts` | Updated 4 Cypress tests + 2 comments |

## AC Coverage
- **AC1** ✅ specimenAttributes → "Multiple" when specimens differ
- **AC2** ✅ triageResolution → "Multiple" when specimens differ
- **AC3** ✅ Bold + gold styling via `.non-preferred` CSS class

## Test Results
- Jest: 1425/1425 ✅
- Cypress: 180/180 ✅
- Build: Clean ✅

## Approach
Replicated the existing Multiple indicator pattern (specimenType, container, temperature, triageReasons) for two new properties. No new abstractions, no CSS changes — purely additive wiring.
