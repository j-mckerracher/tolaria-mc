---
type: "Work Note"
_organized: true
change_ids: ["4826558"]
belongs_to: ["[[WI-4826558 — Show Multiple in Specimen Attribute and Triage Resolution]]"]
---

# Specimen Data Model — Attributes, Triage, and Multi-Specimen Selection

## Core Model
File: `libs/shared/data-access/orders-data-access/src/lib/models/specimenModel.ts`

```typescript
export interface SpecimenDisplayModel {
  specimenId: string;
  testId: string;
  specimenAttributes?: string[];             // Multiple attributes per specimen
  triageReasons?: (keyof typeof TRIAGE_MAPPINGS)[];  // Multiple reasons
  triageResolution: TriageResolutionType;    // Single resolution
  // ... other fields
}
export interface SpecimenModel extends SpecimenDisplayModel { ... }
```

## Type Definitions
- Specimen Attributes (7 values): `libs/shared/data-access/orders-data-access/src/lib/types/specimenAttributeTypes.ts`
- Triage Resolutions (5 values incl empty): `libs/shared/data-access/orders-data-access/src/lib/types/triageResolutionTypes.ts`
- Triage Reasons (75 mappings): `libs/shared/data-access/orders-data-access/src/lib/types/triageReasonTypes.ts`

## Multi-Specimen Architecture
- Selection is at the **test level** (TestModel.selected boolean), NOT individual specimens
- Each test has `specimens: SpecimenModel[]` array
- Access pattern: `order.tests[testIdx].specimens[specIdx]`
- State management: ngrx signals with patchState and assocPath for immutable updates

## State Management
- Orders store: `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/state/orders.store.ts`
  - `setSpecimenAttributes(testId, specimenId, attributes)`
  - `setSpecimen(testIndex, specimenIndex, specimen)`
- Types store: `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/state/types.store.ts`
  - `getSpecimenAttributeTypesSorted()`
  - `getTriageResolutionTypesSorted()`

## Keywords
specimen model, specimen attributes, triage resolution, triage reason, multi-specimen, test model, orders store, types store
