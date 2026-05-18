---
type: "Work Note"
_organized: true
change_ids: ["4727830"]
---

# Failure Analysis: Change 4727830

## What the Workflow Produced (WRONG)

- Changed 1 guard condition in `autoPrintLabelsForReceiptedTest` (line 315):
  - `if (selectedTest.receiptedOnUtc === undefined) return;`
  - → `if (selectedTest.receiptedOnUtc === undefined && selectedTest.zeroSpecimens !== true) return;`
- Added 1 test, updated 1 existing test
- Total: +41 lines, -1 line across 2 files

## What Was Actually Needed (USER'S CORRECT IMPLEMENTATION)

- **Same guard change** at line 315 (kept)
- **Changed return type** of `autoPrintLabelsForReceiptedTest` from `void` to `boolean`
- **Created NEW method** `autoPrintPaperworkLabel()` (~25 lines):
  - Gets ALL tests from the order (not just selected/receipted)
  - Uses `getTestSpecimenCounts()` to find tests with `numOfSpecimens === 0`
  - Calls `labelRulesService.getLabelsForTest(order, test, LabelTypes.AdditionalPaperwork)` for each
  - Batches labels and calls `labelPrintService.printLabels(labels)`
- **Created NEW helper** `getTestSpecimenCounts()` (~8 lines)
- **Injected `LabelRulesService`** into SaveMiddleware
- **Called `autoPrintPaperworkLabel()`** from BOTH save paths (saveOrder AND saveAndClear)
- **Added 8+ comprehensive tests** covering positive, negative, mixed, batch, edge cases
- Total: +368 lines, -14 lines across 2 files

## Root Cause Analysis

### Failure 1: Shallow Domain Understanding

The workflow assumed that modifying the existing `autoPrintLabelsForReceiptedTest` guard was sufficient.
**Reality**: `autoPrintLabelsForReceiptedTest` is for receipted specimen labels on the SELECTED test.
Paperwork labels for zero-specimen tests require a SEPARATE pathway that:

- Iterates ALL tests (not just selected)
- Checks specimen COUNT (numOfSpecimens), not just the zeroSpecimens boolean
- Requests a SPECIFIC label type (AdditionalPaperwork)
- Uses a DIFFERENT print method (printLabels vs autoPrintLabelsForReceiptedTest)

### Failure 2: Insufficient Code Reading

The librarian found `LabelRulesService.createNonSpecimenLabels` and `hasZeroSpecimens`, but the workflow
didn't trace the full print pipeline deeply enough to understand:

- `getLabelsForTest()` is the public API for requesting specific label types
- `LabelTypes.AdditionalPaperwork` is the specific label type needed
- `printLabels()` on LabelPrintService is the direct print method (vs the auto-print method)
- The save middleware needed to inject LabelRulesService (it wasn't already injected)

### Failure 3: Task Generator Over-Simplified

The task generator produced a plan that was too shallow: "modify the guard condition."
It should have asked: "What NEW code path is needed to print paperwork labels?"
The existing `autoPrintLabelsForReceiptedTest` method was the WRONG method to modify for this feature.

### Failure 4: Evaluators Didn't Catch It

The task plan evaluator (7/10), assignment evaluator (9/10), implementation evaluator (10/10),
and QA evaluator (9/10) all passed. None questioned whether the approach was fundamentally correct.
They validated the implementation against its own definition of done rather than against the actual
AC requirements at a deeper level.

### Failure 5: Single AC Misinterpreted

AC1: "When a test with zero specimens is saved, the paperwork label prints when the save button is pressed."
Key missed signals:

- "paperwork label" → specific label type (AdditionalPaperwork), not just "labels in general"
- "a test with zero specimens" → any test on the order, not just the selected/receipted one
- "prints" → requires actually calling the print pipeline with the correct label type

## Lessons to Extract

1. When AC mentions a specific artifact (e.g., "paperwork label"), trace it to the exact code entity
2. Don't assume existing methods handle new requirements — verify the full pipeline
3. Read code MORE deeply before generating tasks — understand what public APIs exist
4. Task generator must ask "what NEW code is needed?" not just "what existing code needs modification?"
5. Evaluators must validate against the AC's INTENT, not just the implementation's self-defined DoD
6. When a feature involves printing/creating a SPECIFIC thing, verify the pipeline produces that specific thing
7. Small guard changes that seem to "unlock" existing behavior are a red flag — verify the full flow
