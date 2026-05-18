---
type: "Work Note"
_organized: true
change_ids: ["4908156"]
belongs_to: ["[[Final Summary — Change ID 4908156]]"]
---

# Change 4908156 — Triage Worklist Reasons Dropdown: Planning Context Report

## Executive Summary
The "Triage Worklist Reasons dropdown text removal" change involves removing or modifying the "NotSelected" / "Not selected" placeholder text that appears in the Reasons column multiselect filter dropdown. The implementation is distributed across multiple libraries with primary ownership in PEARLS (specimen-accessioning) and supporting code in the shared design-system.

---

## 1. FILE LOCATIONS FOR REASONS DROPDOWN IMPLEMENTATION, TESTS, AND HARNESSES

### A. Primary Implementation Files

**Triage Worklist Table Component (UI Rendering)**
- **Path**: `libs/pearls/specimen-accessioning/ui/triage-worklist-ui/src/lib/components/triage-worklist-table/`
  - `triage-worklist-table.component.ts` — Main table component (lines 1-147)
  - `triage-worklist-table.component.html` — Template with `ds-primemcs-table` wrapper
  - `triage-worklist-table.component.test-harness.ts` — Test harness for ComponentFixture testing

**Triage Worklist Service (State Management)**
- **Path**: `libs/shared/data-access/orders-data-access/src/lib/services/`
  - `triage-worklist.service.ts` — Signal-based state + triageReasons mutator
  - `triage-worklist.service.spec.ts` — 17-test suite covering filter state

**Constants & Configuration**
- **Path**: `libs/pearls/specimen-accessioning/common/src/lib/constants/`
  - `constants.ts` — **TRIAGE_WORKLIST_TABLE_HEADERS** (8 columns, triageReasons column config)
    - Contains `filterType: 'multiselect'`, `filterOptions: Object.keys(TRIAGE_MAPPINGS)`
    - Contains display function for rendering triageReasons array as comma-separated text

**Triage Reason Enum/Mapping**
- **Path**: `libs/shared/data-access/orders-data-access/src/lib/types/`
  - `triageReasonTypes.ts` — **TRIAGE_MAPPINGS** (75-entry const object mapping display names → API codes)
    - **Key entry**: `NotSelected: 'Non Selected'` (line 5)
    - Used for filtering options population

**Multiselect Wrapper Component (Common/PEARLS)**
- **Path**: `libs/pearls/specimen-accessioning/common/src/lib/components/multiselect/`
  - `multiselect.component.ts` — Wrapper around PrimeNG p-multiSelect
    - Lines 143-147: `selectedItems` computed property filters out `NotSelected`
    - Line 231: `handleChange()` sets value to `[NotSelected]` when empty
  - `multiselect.component.html` — Template with p-multiSelect binding

**Multiselect Constants**
- **Path**: `libs/pearls/specimen-accessioning/common/src/lib/constants/`
  - `constants.ts` (lines ~3-5):
    - `export const NoneSelected = 'None Selected'`
    - `export const NotSelected = 'Not selected'` ← **TEXT TO REMOVE**
    - `export const NoMatchesFound = 'No matches found'`

---

### B. Test Files & Harnesses

**Cypress Component Tests**
- `libs/pearls/specimen-accessioning/ui/triage-worklist-ui/src/lib/components/triage-worklist-table/triage-worklist-table.component.cy.ts`
  - 4 tests covering multiselect rendering and filterChange output
  
- `libs/shared/ui/design-system/src/lib/components/multiselect/multi-select.component.cy.ts`
  - 21 total tests including selectedItemsLabel and maxSelectedLabels
  
- `libs/shared/ui/design-system/src/lib/components/primemcs-table/primemcs-table.component.cy.ts`
  - 16 total tests including multiselect filter row render + filterChange emission

**Jest Unit Tests**
- `libs/shared/data-access/orders-data-access/src/lib/services/triage-worklist.service.spec.ts`
  - 17 tests covering TRIAGE_MAPPINGS translation and filter state

**Test Harnesses**
- `libs/pearls/specimen-accessioning/ui/triage-worklist-ui/src/lib/components/triage-worklist-table/triage-worklist-table.component.test-harness.ts`
- `libs/shared/ui/design-system/src/testing/test-harnesses/primemcs-table.component.test-harness.ts`
- `libs/shared/ui/design-system/src/testing/test-harnesses/multi-select.component.test-harness.ts`

---

## 2. RELEVANT ARTIFACTS IN agent-context/4908156

### Planning Documents
**File**: `agent-context/4908156/planning/tasks.yaml`
- Task 1 (Query Answer): States multiselect filter **already renders** in triageReasons column header
- Task 2 (Coverage Detail): Confirms `filterType: 'multiselect'` already configured with 71 TRIAGE_MAPPINGS options
- **Key Finding**: "filterValues signal is maintained BUT NOT consumed by any parent component or service" — indicates prior implementation may be incomplete

**File**: `agent-context/4908156/planning/assignments.json`
- Confirms `ds-primemcs-table` wrapping PrimeNG p-table with 8 columns
- States triageReasons array rendered as human-readable text (not `[object Object]`)
- Documents filter propagation: user selects → ds-multiselect → filterChange output → TriageWorklistFeatComponent → TriageWorklistService

**File**: `agent-context/4908156/planning/assignment_evaluation.yaml`
- Maps AC1 & AC2 to `UOW-002` (multiselect filter implementation)
- Maps AC3 & AC4 to `UOW-003` (array cell rendering)
- Notes overlap but distinguishes header-filter rendering from body-cell display

**File**: `agent-context/4908156/summary/final_summary.md`
- **Status**: COMPLETE ✅
- All 4 ACs covered by tests (triage-worklist-table.cy.ts, primemcs-table.cy.ts, multi-select.cy.ts, triage-worklist.service.spec.ts)
- Documents fixes applied:
  - `PreferencesStore` mock (signal-backed stubs)
  - `TriageWorklistService` signal-based mock
  - `cy.mountWithSvg` for SVG icon rendering

---

## 3. EXISTING PATTERNS FOR DROPDOWN PLACEHOLDER/OPTION RENDERING

### Pattern 1: NotSelected Constant & Multiselect Behavior
**Source**: `libs/pearls/specimen-accessioning/common/src/lib/components/multiselect/multiselect.component.ts` (lines 140-147, 230-231)

```typescript
// When no items selected, database stores "Not selected" — but UI displays empty
selectedItems = computed(() => {
  if (this.labelOverride()) return [this.labelOverride()];
  const selected = clone(this.selected() ?? []);
  if (selected.length === 1 && selected[0] === NotSelected) {
    return [];  // ← Strip "Not selected" from UI display
  }
  return selected;
});

handleChange(event: MultiSelectChangeEvent): void {
  if (event.value.length === 0) event = { ...event, value: [NotSelected] };
  this.changed.emit(event);  // ← Force "Not selected" when user clears all
}
```

**Pattern**: "Not selected" is used as a sentinel value when the multiselect is emptied. It's stored in the data model but hidden from UI display.

### Pattern 2: Empty State Display
**Source**: `libs/pearls/specimen-accessioning/common/src/lib/components/multiselect/multiselect.component.ts` (lines 190-214)

```typescript
selectedLabelDisplay = computed(() => {
  if (this.labelOverride()) return this.labelOverride() as string;
  const selected = (this.selectedItems() as string[]) ?? [];
  if (selected.length > this.maxSelectedLabels)
    return `${selected.length} selected`;  // ← Pluralized count
  if (selected.length === 1) {
    // Return label from options
  }
  return '';  // ← Empty string when nothing selected (NotSelected filtered out)
});
```

**Pattern**: When the multiselect has no real selections (NotSelected stripped), the label display returns empty string. PrimeNG renders the placeholder instead.

### Pattern 3: Test Pills Component (Related Usage)
**Source**: `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/test-pill-common.component.ts`

```typescript
import { NotSelected } from '../../constants/constants';

// Filter out NotSelected before displaying
const visibleReasons = reasons.filter((reason) => reason !== NotSelected);

// Check if all reasons are NotSelected
if (reasons == null || reasons.length < 1 || reasons[0] == NotSelected) {
  // Render "No reasons" or similar
}
```

**Pattern**: NotSelected is used as a sentinel; logic explicitly filters it before display.

### Pattern 4: PrimeNG Multiselect Integration
**Source**: `libs/pearls/specimen-accessioning/common/src/lib/components/multiselect/multiselect.component.html`

```html
<p-multiSelect
  [options]="filteredOptions()"
  [ngModel]="selectedItems()"
  [showHeader]="determineSearchStatus()"
  [filter]="determineSearchStatus()"
  [filterBy]="fieldToSortBy"
  [maxSelectedLabels]="maxSelectedLabels"
  (onChange)="handleChange($event)"
>
  <ng-template let-option pTemplate="item">
    <div>{{ option.valueInDropdown ?? option.value ?? option }}</div>
  </ng-template>
  <ng-template let-option pTemplate="selectedItems">
    <div>{{ selectedLabelDisplay() }}</div>
  </ng-template>
</p-multiSelect>
```

**Pattern**: Dropdown renders from `filteredOptions()` (which includes all TRIAGE_MAPPINGS). Selected display is computed via `selectedLabelDisplay()`, which returns empty string when NotSelected is present.

### Pattern 5: Design-System ds-select / ds-multiselect Wrappers
**Sources**:
- `libs/shared/ui/design-system/src/lib/components/select/select.component.ts`
- `libs/shared/ui/design-system/src/lib/components/multiselect/multi-select.component.ts`

**Pattern**: Design-system components wrap PrimeNG (p-select, p-multiSelect) and add:
- Placeholder text handling
- Label overrides
- Empty-state styling
- Tooltip/hover text formatting

NotSelected is **not explicitly handled** in design-system — it's a PEARLS-specific pattern.

---

## 4. LIKELY APP/PROJECT/LIBRARY OWNERSHIP

### Primary Ownership: PEARLS Specimen Accessioning

**Product Tag**: `product:pearls` (consistent across all affected libraries)

**Library Ownership**:
1. **Specimen Accessioning Common** (`specimen-accessioning-common`)
   - Contains: `MultiSelectComponent`, constants (NotSelected, NoneSelected)
   - **Owns**: Multiselect UI behavior and placeholder rendering logic

2. **Specimen Accessioning Triage Worklist UI** (`specimen-accessioning-triage-worklist-ui`)
   - Contains: `TriageWorklistTableComponent`, test harness, Cypress tests
   - **Owns**: Triage worklist table layout and filter integration

3. **Specimen Accessioning Triage Worklist Feature** (`specimen-accessioning-triage-worklist-feat`)
   - Contains: `TriageWorklistFeatComponent`
   - **Owns**: Feature-level state wiring (service ↔ table component)

### Supporting Ownership: Shared Data Access

**Library**: `orders-data-access` (under `shared/data-access`)
- **Owns**: `TriageWorklistService`, `TRIAGE_MAPPINGS`, type definitions
- **Responsibility**: Filter state management, API parameter translation

### Supporting Ownership: Shared Design System

**Library**: `design-system` (under `shared/ui`)
- **Owns**: `ds-primemcs-table`, `ds-multiselect`, `ds-select` wrapper components
- **Responsibility**: Generic table + dropdown rendering

---

## 5. EXACT FILE PATHS + CALL CHAIN / CONFIGURATION SUMMARY

### Data Flow for Text Removal Change

```
USER INTERACTION (Table Header)
         ↓
    triage-worklist-table.component.html
         ↓
    ds-primemcs-table (design-system wrapper)
         ↓
    PrimeMCSTableComponent.onDropdownFilterChange()
         ↓
    @Output filterChange emitted: { field: 'triageReasons', value: [...] }
         ↓
    triage-worklist-table.component.ts: onFilterChange()
         ↓
    @Output filterChange forwarded to parent
         ↓
    triage-worklist-feat.component.ts: receives filterChange
         ↓
    TriageWorklistService.setTriageReasons(value)
         ↓
    _triageReasons.set(reasons)
         ↓
    Service translates display names → API codes via TRIAGE_MAPPINGS
```

### Configuration Entry Points for Reasons Dropdown

**1. Column Header Configuration**
```typescript
// File: libs/pearls/specimen-accessioning/common/src/lib/constants/constants.ts (line ~268)
{
  sortKey: 'triageReasons',
  displayName: 'Reasons',
  sortable: false,
  filter: true,
  filterType: 'multiselect' as const,
  filterPlaceholder: 'Filter reasons',
  filterOptions: Object.keys(TRIAGE_MAPPINGS),  // ← 75 display names, includes "NotSelected"
  displayFn: (row: unknown): string => {
    const reasons = (row as Record<string, unknown>)?.['triageReasons'];
    return Array.isArray(reasons) ? reasons.join(', ') : '';
  }
}
```

**2. Empty State Text**
```typescript
// File: libs/pearls/specimen-accessioning/common/src/lib/constants/constants.ts (line 3)
export const NotSelected = 'Not selected';  // ← TEXT TO REMOVE OR CHANGE
```

**3. Multiselect Sentinel Logic**
```typescript
// File: libs/pearls/specimen-accessioning/common/src/lib/components/multiselect/multiselect.component.ts (lines 140-147)
selectedItems = computed(() => {
  const selected = clone(this.selected() ?? []);
  if (selected.length === 1 && selected[0] === NotSelected) {
    return [];  // ← Filters out "Not selected" from display
  }
  return selected;
});

// Line 231: Force NotSelected when user clears all selections
if (event.value.length === 0) event = { ...event, value: [NotSelected] };
```

**4. Display Label Computation** (returns empty string for NotSelected)
```typescript
// File: libs/pearls/specimen-accessioning/common/src/lib/components/multiselect/multiselect.component.ts (lines 190-214)
selectedLabelDisplay = computed(() => {
  // ... if selected.length > maxSelectedLabels, show count
  // ... if selected.length === 1, show label
  return '';  // ← Empty when NotSelected (stripped by selectedItems computed)
});
```

### Triage Mapping Entry
```typescript
// File: libs/shared/data-access/orders-data-access/src/lib/types/triageReasonTypes.ts (line 5)
export const TRIAGE_MAPPINGS = {
  NotSelected: 'Non Selected',  // ← Display name in dropdown options
  'DEFECT LABELS FELL OFF IN TRANSIT': 'LABELS_FELL_OFF',
  // ... 73 more entries
} as const;
```

---

## CONFIDENCE ASSESSMENT

| Bullet | Confidence | Evidence |
|--------|-----------|----------|
| **1. File Locations** | **Full** | Direct grep hits + view of all source files |
| **2. Agent Context** | **Full** | Viewed 4908156/planning + summary docs; complete artifact coverage |
| **3. Existing Patterns** | **Full** | Found NotSelected usage in 5+ places; traced complete data flow |
| **4. Ownership** | **Full** | project.json tags + explicit library structure visible |
| **5. Call Chain** | **Full** | Traced from constants → multiselect.component → primemcs-table → triage-worklist-table → feat component → service |

---

## KEY FINDINGS FOR PLANNING

1. **"NotSelected" is NOT a hard-coded string in templates.** It's a constant (`NotSelected = 'Not selected'`) centrally defined in `libs/pearls/specimen-accessioning/common/src/lib/constants/constants.ts`.

2. **The text appears in two places**:
   - **Data**: `TRIAGE_MAPPINGS['NotSelected'] = 'Non Selected'` (typo: "Non" not "Not" — but this is display label for the enum key `NotSelected`)
   - **Constants**: `export const NotSelected = 'Not selected'` (used as sentinel value in business logic)

3. **Removal strategy depends on goal**:
   - **Remove from options dropdown**: Remove `NotSelected` key from `TRIAGE_MAPPINGS` (line 5 in triageReasonTypes.ts) + update references in multiselect.component.ts logic
   - **Change placeholder text**: Modify constant in constants.ts + update any tests expecting the old text
   - **Remove sentinel logic entirely**: Refactor multiselect.component.ts to handle empty state differently

4. **Test coverage is strong**: 17 Jest tests + 21+ Cypress tests already cover multiselect behavior, so test updates will be needed based on change scope.

5. **No direct "NotSelected" strings in HTML templates** — all text is computed via `selectedLabelDisplay()` or pulled from constants, making this a clean change with minimal template modifications.

