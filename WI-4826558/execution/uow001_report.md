---
type: "Work Note"
_organized: true
change_ids: ["4826558"]
belongs_to: ["[[WI-4826558 — Show Multiple in Specimen Attribute and Triage Resolution]]"]
---

# UOW-001 Implementation Report — Specimen Attributes "Multiple" Indicator

## Summary
Added the "Multiple" indicator for Specimen Attributes in parent test pills (AC1 + AC3). When specimens under the same test have different `specimenAttributes` values, the parent pill now displays "Multiple" with a non-preferred (thick orange) border style, matching the existing pattern used by triageReasons.

## Files Modified

### 1. `test-pill-common.component.ts`
- **Change**: Added `specimenAttributeStyles` linkedSignal after the `// #endregion` attributes block.
- **Pattern**: Follows the identical boolean-only `linkedSignal` pattern used by `triageReasonStyles`.
- **Logic**: Returns `true` when `this.multiple('specimenAttributes')()` is truthy (i.e., specimens have differing values).

### 2. `test-pill-common.component.html`
- **Change**: Added `[nonPreferredStyles]="specimenAttributeStyles()"` and `[labelOverride]="multiple('specimenAttributes')()"` bindings to the specimen attributes `<lib-multiselect>`.
- **Pattern**: Mirrors the triageReasons `<lib-multiselect>` which already has these bindings.

### 3. `test-pill-common-default-child-NotDefaults-NotReceipted.cy.ts` (Cypress)
- **Test A**: Renamed test to "specimen attributes is Multiple in parent pill" — assertion changed from `'empty'` to `'Multiple'`.
- **Test B**: Renamed test to "parent pill specimen attributes (Multiple) has non-preferred (thick orange) border" — assertion changed to expect `.non-preferred` class and `rgb(192, 136, 0) 0px 0px 0px 2px inset` box-shadow.

### 4. `tests.middleware.spec.ts` (Jest)
- **Added 3 new tests** inside the existing `describe('hasMultiple', ...)` block:
  - `should return true if specimenAttributes differ across specimens`
  - `should return false if specimenAttributes are the same across specimens`
  - `should return false for specimenAttributes when test has only 1 specimen`

## Test Results

| Suite | Command | Result |
|-------|---------|--------|
| Jest unit tests | `npx nx test specimen-accessioning-orders-ui --skip-nx-cache` | **47/47 suites passed, 1421 tests passed** |
| Cypress component tests | `npx nx component-test specimen-accessioning-orders-ui --skip-nx-cache --browser=chrome` | **All specs passed — 549 passed, 7 pending** |

## What Was NOT Changed (per scope constraints)
- triageReasons multiselect / triageReasonStyles — untouched
- `hasMultiple()` middleware — already works generically
- `multiple()` function — already works generically
- No new CSS classes — existing `.non-preferred` class provides the gold highlight
- No new files created
- triageResolution — deferred to UOW-002
