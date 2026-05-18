---
type: "Work Note"
_organized: true
change_ids: ["4826558"]
belongs_to: ["[[WI-4826558 — Show Multiple in Specimen Attribute and Triage Resolution]]"]
---

# Multiple Indicator Pattern for Specimen Test Pills

## Summary
The specimen accessioning UI uses a 'Multiple' indicator pattern on parent test pills when child specimens have different values for the same property.

## Key Files
- **Detection logic**: `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/state/tests.middleware.ts` (line 86-98) — `hasMultiple(testIndex, prop)` uses `pluck` + `uniq` to detect differing values across specimens.
- **Display logic**: `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/test-pill-common.component.ts` (line 464-474) — `multiple(prop)` returns `'Multiple'` string when `hasMultiple` is true and it's a parent pill.
- **Constant**: `private readonly MULTIPLE = 'Multiple'` (line 133 of test-pill-common.component.ts)
- **Template**: `test-pill-common.component.html` — uses `[labelOverride]="multiple('propertyName')()"` to pass 'Multiple' to select/multiselect components.

## labelOverride Mechanism
- `select.component.ts` and `multiselect.component.ts` both accept `@Input() labelOverride`.
- When set, replaces the dropdown display with the override string.
- Applies `class="selected"` and conditionally `class="non-preferred"` (which adds bold font-family).

## Currently Supported Properties
- specimenType ✅ (line 50 of template)
- container ✅ (line 70)
- temperature ✅ (line 87)
- triageReasons ✅ (line 118)
- **specimenAttributes ❌ NOT bound** (line 92-105 — no [labelOverride])
- **triageResolution ❌ NOT bound** (line 125-137 — no [labelOverride])

## Implementation Path for WI-4826558
To add 'Multiple' support for specimenAttributes and triageResolution:
1. Add `[labelOverride]="multiple('specimenAttributes')()"` to the lib-multiselect in template
2. Add `[labelOverride]="multiple('triageResolution')()"` to the lib-select in template
3. The hasMultiple detection and multiple() function already handle arbitrary SpecimenModel properties — no middleware changes needed.
4. For bold + yellow highlight (AC3): need to add styling when labelOverride === 'Multiple'.

## Data Test IDs
- Specimen Attribute container: `tp-sacnt`
- Triage Resolution container: `tp-trscnt`
- Select option display: `select-option`

## Keywords
specimen attribute, triage resolution, multiple indicator, labelOverride, test pill, parent pill, hasMultiple, multiselect, select component
