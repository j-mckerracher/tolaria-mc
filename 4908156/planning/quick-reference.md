---
type: "Work Note"
_organized: true
change_ids: ["4908156"]
belongs_to: ["[[Final Summary — Change ID 4908156]]"]
---

# Change 4908156: Reasons Dropdown Text Removal — Quick Planning Reference

## Critical Files to Modify

| File | Change | Impact |
|------|--------|--------|
| `libs/shared/data-access/orders-data-access/src/lib/types/triageReasonTypes.ts` (line 5) | Remove or rename `NotSelected: 'Non Selected'` key from TRIAGE_MAPPINGS | Removes "NotSelected" from dropdown options list |
| `libs/pearls/specimen-accessioning/common/src/lib/constants/constants.ts` (line ~3) | Modify `export const NotSelected = 'Not selected'` | Changes sentinel value text (or remove if sentinel not needed) |
| `libs/pearls/specimen-accessioning/common/src/lib/components/multiselect/multiselect.component.ts` (lines 143-147, 231) | Update logic to not reference NotSelected if removed | Handles empty state differently |
| Tests covering NotSelected behavior | Update test expectations | 17 Jest + 21+ Cypress tests may need updates |

## Dependencies & Related Changes

- **TriageWorklistService tests**: `libs/shared/data-access/orders-data-access/src/lib/services/triage-worklist.service.spec.ts` (17 tests)
- **MultiSelect tests**: `libs/pearls/specimen-accessioning/common/src/lib/components/multiselect/multiselect.component.spec.ts` + `.cy.ts`
- **Triage Worklist Table tests**: `libs/pearls/specimen-accessioning/ui/triage-worklist-ui/src/lib/components/triage-worklist-table/triage-worklist-table.component.cy.ts`
- **Design-system table tests**: `libs/shared/ui/design-system/src/lib/components/primemcs-table/primemcs-table.component.cy.ts`

## Text Rendering Path

The "Not selected" text does **not** appear in any HTML template. Instead:
1. User clears all selections in multiselect dropdown
2. `handleChange()` (line 231) sets value to `[NotSelected]`
3. This is stored in the data model as sentinel
4. `selectedItems` computed (line 143-147) filters it out
5. `selectedLabelDisplay()` returns empty string
6. PrimeNG renders placeholder text (or empty label)

**Implication**: Removing NotSelected requires refactoring the empty-state handling logic, not just deleting a constant.

## Test Impact Summary

**Tests directly referencing NotSelected**:
- `triage-worklist.service.spec.ts`: 3+ assertions checking TRIAGE_MAPPINGS['NotSelected'] translation
- `multiselect.component.spec.ts`: Tests for selectedItems filtering logic
- `test-pill-common.component.spec.ts`: Tests filtering NotSelected before display

**Tests indirectly affected**:
- All multiselect Cypress tests (may expect empty state behavior)
- All triage worklist table tests (may mock NotSelected in test data)

## Quick Scope Assessment

**Estimated scope for text removal**:
- 2-3 main files modified (constants, type definitions, multiselect logic)
- 5-8 test files updated
- ~50 lines of code changes (including tests)
- No breaking API changes (internal constant)
- No UI/component file modifications (all computed)

