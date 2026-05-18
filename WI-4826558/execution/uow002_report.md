---
type: "Work Note"
_organized: true
change_ids: ["4826558"]
belongs_to: ["[[WI-4826558 — Show Multiple in Specimen Attribute and Triage Resolution]]"]
---

# UOW-002 Implementation Report — Triage Resolution "Multiple" Indicator

## Summary
Added "Multiple" indicator for the Triage Resolution field on parent test pills (AC2 + AC3). When specimens under the same test have different `triageResolution` values, the parent pill now displays "Multiple" with non-preferred (thick orange border) styling.

## Files Modified

### 1. `test-pill-common.component.ts`
- **Change:** Added `triageResolutionStyles` linkedSignal after `candidateTriageResolutions`
- **Pattern:** Boolean-only linkedSignal using `this.multiple('triageResolution')()`, identical to UOW-001's `specimenAttributeStyles`

### 2. `test-pill-common.component.html`
- **Change:** Added `[nonPreferredStyles]="triageResolutionStyles()"` and `[labelOverride]="multiple('triageResolution')()"` bindings to the `<lib-select>` with `data-test-id="tp-tresolution-drp"`
- **NOT touched:** `triageReasons` multiselect (different field entirely)

### 3. `test-pill-common-default-child-NotDefaults-NotReceipted.cy.ts`
- **Test A:** Updated "triage resolution is empty in parent pill" → now asserts `select-option` text is "Multiple"
- **Test B:** Updated "preferred (thin gray) border" → now asserts `.non-preferred` class and thick orange `box-shadow`

### 4. `tests.middleware.spec.ts`
- **Added 3 Jest tests** inside existing `describe('hasMultiple')` block:
  - `triageResolution` differs across specimens → returns `true`
  - `triageResolution` same across specimens → returns `false`
  - Single specimen → returns `false`

## Test Results

| Test Suite | Result | Details |
|---|---|---|
| Jest (`tests.middleware.spec`) | ✅ 87/87 passed | All hasMultiple tests pass including 3 new triageResolution tests |
| Cypress (`NotDefaults-NotReceipted.cy.ts`) | ✅ 64/64 passed | Both updated triage resolution tests pass |

## Scope Control
- No changes to `hasMultiple()` middleware (already generic)
- No changes to `multiple()` function (already generic)
- No changes to `triageReasons` (different field)
- No new CSS — reuses existing `.non-preferred` class
- UOW-001 changes (specimenAttributeStyles) preserved intact
