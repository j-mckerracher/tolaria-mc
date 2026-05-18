---
type: "Work Note"
_organized: true
change_ids: ["4826558"]
belongs_to: ["[[WI-4826558 — Show Multiple in Specimen Attribute and Triage Resolution]]"]
---

# Constraints for WI-4826558

## Critical Corrections from Prior Attempt

1. **AC Interpretation**: "Different selections" means comparing values ACROSS specimens for the same test.
   If specimens have different Specimen Attribute values → show "Multiple".
   This is NOT about the dropdown having multiple items selected.

2. **Correct Field**: The story targets **Triage Resolution** (`triageResolution`), NOT **Triage Reason** (`triageReasons`).
   These are different fields. Only Triage Resolution is in scope.

## Technical Context

- Existing "Multiple" pattern already works for: specimenType, container, temperature, triageReasons
- The pattern uses `hasMultiple()` middleware + `multiple()` function in test-pill-common component
- The `.non-preferred` CSS class provides bold text + gold (#c08800) border
- Parent test pills only — child pills show individual specimen values

## Styling Requirements

- Word "Multiple" must be bold (MayoClinicSans-Bold)
- Yellow/gold highlight box around the dropdown (box-shadow: inset 0px 0px 0px 2px #c08800)
- Applied via `[class.non-preferred]` binding with `.non-preferred` CSS class

## Examples

- [See embedded screenshot in ADO work item for expected UI]

## Non-Functional Requirements

- No new CSS classes or utilities needed — reuse existing `.non-preferred` pattern
- Must not affect child pill rendering
- Must not break existing Multiple indicators for other fields

## Open Questions

- None — user has clarified all ambiguities from prior attempt
