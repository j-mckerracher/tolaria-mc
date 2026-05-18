---
_organized: true
tags: [incremental, log, impact-analysis]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
created: "2026-01-26T16:26:27.046Z"
inputs:
  intent: "planning/00-change-intent.md"
  triage: "planning/01-triage.md"
outputs:
  impact_analysis: "planning/02-impact-analysis.md"
  log_copy: "/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/meta/02-impact-analysis.md"
status: complete
type: "Work Note"
---

# Impact Analysis Log — CHG-20260126-person-id-hyperlink-tooltips

## Inputs Observed

- **Change Intent:** `planning/00-change-intent.md`
  - Title: "Person ID is a hyperlink in Tool tips"
  - Type: user_story
  - Hotfix: false
  - 6 acceptance criteria defined
  - Constraints: backward compatible, no breaking changes to shared-ui

- **Change Triage:** `planning/01-triage.md`
  - Workstream ID confirmed: `CHG-20260126-person-id-hyperlink-tooltips`
  - Risk level: Medium
  - Suspected impact areas identified
  - 4 open questions listed

## Decisions Made

1. **URL Pattern Confirmed:** User provided quarterly page URL format:
   `https://quarterly.mayo.edu/directoryui/personDetails/{personId}`

2. **External vs Internal:** Quarterly page is an external system (not same app)

3. **Compatibility Classification:** Non-breaking
   - Change is additive (adds clickable links)
   - No API changes
   - No schema changes
   - Existing tooltip content preserved with enhanced functionality

4. **Three Tooltip Contexts Identified:**
   - Receipted tooltip (`test-pill-common`, uses `generateReceiptedTooltip()`)
   - Cancelled By tooltip (`test-pill`, uses `generateCancelTooltip()`)
   - Notes actor (`note.component`, displays `note.actor`)

5. **Implementation Approach:**
   - Use PrimeNG pTooltip with `escape="false"` for HTML content
   - Configure tooltip to stay open on hover (`autoHide="false"` or similar)
   - Add `target="_blank"` and `rel="noopener noreferrer"` to links

## Assumptions

1. PrimeNG 19 pTooltip supports HTML content via `escape="false"` option
2. Person ID values are safe to use directly in URLs (may need encoding)
3. Quarterly page is accessible to all users who can view the orders
4. No authentication handoff needed for quarterly page link
5. Person ID format is consistent across all three contexts

## Open Questions (Remaining)

- [ ] Q3: Does PrimeNG 19 pTooltip support interactive content? (spike during implementation)
- [ ] Q4: Should we add `rel="noopener noreferrer"`? (recommend yes)
- [ ] Q5: Behavior for empty/null Person ID? (recommend plain text fallback)

## Paths

- **log_root:** `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips`
- **Impact Analysis (repo):** `planning/02-impact-analysis.md`
- **Impact Analysis (log copy):** `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/meta/02-impact-analysis.md`
- **This log:** `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/meta/impact-analysis.log.md`

## Codebase Analysis Summary

### Files Analyzed
- `tests.middleware.ts` - Contains `generateReceiptedTooltip()` (line 301-314)
- `test-pill-common.component.html` - Receipt tooltip binding (line 148)
- `test-pill.component.ts` - Contains `generateCancelTooltip()` (line 557-563)
- `test-pill.component.html` - Cancel tooltip binding (line 71)
- `note.component.html` - Actor display (line 5)
- `note.component.ts` - Note component structure

### Key Observations
1. `generateReceiptedTooltip()` returns a string: `"receiptedBy on date"`
2. `generateCancelTooltip()` returns a string: `"Canceled by: actor on date \n Reason: reason"`
3. Notes use `note.actor` directly in template
4. PrimeNG 19 is installed (`primeng@^19.0.6`)
5. No existing interactive tooltip patterns found in codebase
