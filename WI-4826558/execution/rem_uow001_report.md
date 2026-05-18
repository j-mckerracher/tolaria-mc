---
type: "Work Note"
_organized: true
change_ids: ["4826558"]
belongs_to: ["[[WI-4826558 — Show Multiple in Specimen Attribute and Triage Resolution]]"]
---

# Implementation Report — REM-UOW-001

**Change ID**: WI-4826558
**UoW**: REM-UOW-001 — Fix hasMultiple() to filter empty values before uniqueness check
**Status**: ✅ Complete
**Attempt**: 1

---

## Files Modified

### 1. `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/middleware/tests.middleware.ts`

**Change type**: Modified (lines 92–96)

Added filter step using already-imported `notNilOrEmpty` between `pluck` and `uniq`:

```typescript
const values = pluck(prop, test.specimens); // returns an array
// WI-4826558/FB-001-01: Filter empty/nil values before checking uniqueness
// so that empty specimens don't count as "different" from non-empty ones
const nonEmptyValues = values.filter(notNilOrEmpty);
const foundDiff = uniq(nonEmptyValues).length > 1;
```

- No new imports added — `notNilOrEmpty` was already imported at line 8 from `@rls/core`
- `pluck` and `uniq` already imported at line 12 from `ramda`

### 2. `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/middleware/tests.middleware.spec.ts`

**Change type**: Modified (updated 2 tests, added 3 new tests)

#### Updated Tests

1. **Line 249 (was 231)**: Renamed from `'should return true if specimenAttributes differ across specimens'` → `'should return false when only one specimen has a non-empty specimenAttribute'`. Changed assertion from `expect(result()).toBe(true)` → `expect(result()).toBe(false)`.

2. **Line 323 (was 287)**: Renamed from `'should return true if triageResolution differs across specimens'` → `'should return false when only one specimen has a non-empty triageResolution'`. Changed assertion from `expect(result()).toBe(true)` → `expect(result()).toBe(false)`.

#### New Tests Added

3. **Line 219**: `'should return false when some specimenType are empty but all non-empty are the same'` — specimenType with `['SERUM', '', 'SERUM']` → expects `false`

4. **Line 269**: `'should return true when specimens have genuinely different non-empty specimenAttributes'` — specimenAttributes with `[['LKBAG'], ['L -Specimen in Bag with Leaking Specimen'], []]` → expects `true`

5. **Line 341**: `'should return true when specimens have genuinely different non-empty triageResolution'` — triageResolution with `['Case created', 'Issue resolved', '']` → expects `true`

---

## Test Results

### Targeted Run (`tests.middleware.spec`)
- **Result**: PASS
- **Tests**: 90 passed, 0 failed
- **hasMultiple tests**: All 12 passed (7 unchanged + 2 updated + 3 new)

### Full Suite (`specimen-accessioning-orders-ui`)
- **Result**: PASS
- **Tests**: 1427 passed, 6 skipped, 0 failed
- **Time**: 37.3s

---

## Definition of Done Checklist

| # | DoD Item | Status | Evidence |
|---|----------|--------|----------|
| 1 | hasMultiple() filters out empty/nil values before uniqueness check using notNilOrEmpty | ✅ Pass | `const nonEmptyValues = values.filter(notNilOrEmpty)` added at line 95 |
| 2 | No new imports added | ✅ Pass | `notNilOrEmpty` already imported at line 8; no import lines changed |
| 3 | Existing test at ~line 231 updated to expect false (renamed) | ✅ Pass | Test renamed and assertion changed to `toBe(false)` |
| 4 | Existing test at ~line 287 updated to expect false (renamed) | ✅ Pass | Test renamed and assertion changed to `toBe(false)` |
| 5 | New test: specimenAttributes genuinely different non-empty → true | ✅ Pass | Added at line 269, passes |
| 6 | New test: triageResolution genuinely different non-empty → true | ✅ Pass | Added at line 341, passes |
| 7 | New test: specimenType mixed empty, all non-empty same → false | ✅ Pass | Added at line 219, passes |
| 8 | All 7 unchanged existing hasMultiple tests still pass | ✅ Pass | specimenType diffs→true, all same→false, no specimens→false; specimenAttributes all empty→false, single specimen→false; triageResolution all empty→false, single specimen→false |
| 9 | `npx nx test orders-ui` passes with no failures | ✅ Pass | 1427 passed, 0 failed |

---

## Issues Encountered

- Project name is `specimen-accessioning-orders-ui` (not `orders-ui` as stated in spec). Test commands adjusted accordingly.

---

## Metacognitive Context

- **Decision rationale**: Used the exact fix prescribed — single filter line with existing `notNilOrEmpty` utility. This is the minimal, surgical change that fixes the root cause without affecting any other behavior.
- **Alternatives discarded**: None — the prescribed approach is clearly correct and minimal.
- **Knowledge gaps**: None — full context was provided in the remediation schedule.
- **Tool anomalies**: None.
