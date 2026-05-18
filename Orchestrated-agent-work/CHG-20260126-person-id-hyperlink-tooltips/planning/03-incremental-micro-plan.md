---
_organized: true
tags: [incremental, micro-plan]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
workstream_id: "CHG-20260126-person-id-hyperlink-tooltips"
is_hotfix: false
created: "2026-01-26"
log_root: "/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips"
source_intent: "[[planning/00-change-intent]]"
source_triage: "[[planning/01-triage]]"
source_impact: "[[meta/02-impact-analysis]]"
status: "micro-planned"
type: "Work Note"
---

# Incremental Micro Plan — CHG-20260126-person-id-hyperlink-tooltips

## 1. Summary
- **Title:** Person ID is a hyperlink in Tooltips
- **Type:** user_story
- **Hotfix:** false
- **Goal:** Transform Person ID text in tooltips (Receipted, Cancelled By, Notes) into clickable hyperlinks that open the quarterly page (`https://quarterly.mayo.edu/directoryui/personDetails/{personId}`) in a new tab, while keeping tooltips interactive.
- **Constraints (must obey):**
  - Must be backward compatible
  - No breaking changes to shared-ui
  - Use `rel="noopener noreferrer"` on external links
  - URL-encode Person ID before use in URL
  - Handle null/empty Person ID gracefully (plain text fallback)

## 2. Scope (Implementation Boundaries)
### In Scope
- Make Person ID text in tooltips clickable hyperlinks
- Ensure tooltips remain open when user hovers over them (interactive tooltips via `autoHide="false"` or equivalent)
- Implement link behavior for three contexts:
  - Receipted tooltip (test-pill-common)
  - Cancelled By tooltip (test-pill)
  - Notes actor field (notes sidebar)
- Construct quarterly page URL: `https://quarterly.mayo.edu/directoryui/personDetails/{personId}`
- Open link in new tab (`target="_blank"`)
- Add `rel="noopener noreferrer"` for security

### Out of Scope
- Changing how Person IDs are fetched/stored
- Modifying the quarterly page itself
- Adding Person ID links to new areas not specified
- Styling changes beyond link appearance
- Authentication/authorization for quarterly page access

### Non-Goals
- Deep linking into quarterly page sections
- Caching or prefetching quarterly page data
- Validating Person ID format before navigation

## 3. Compatibility Gate
- **Classification:** Non-breaking
- **Decision status:** Confirmed
- **Rationale:** Tooltip content changes from plain text to HTML with link. Existing behavior preserved. Additional functionality is purely additive. No breaking changes to shared-ui or external APIs.

## 4. Work Breakdown Structure (Constrained)
1. **Task 1:** Create shared utility function for constructing quarterly page Person ID links
2. **Task 2:** Update Receipted tooltip to display Person ID as clickable link (test-pill-common)
3. **Task 3:** Update Cancelled By tooltip to display Person ID as clickable link (test-pill)
4. **Task 4:** Update Notes actor display to render as clickable link (notes sidebar)
5. **Task 5:** Configure PrimeNG tooltips for interactive content (autoHide behavior)
6. **Task 6:** Add component tests for all three contexts

## 5. Proposed Units of Work (UoW Boundaries)
Each UoW remains implementable within: ≤5 files, ≤400 LOC, ≤10 steps.

### U01 — Create Person ID Link Utility & Receipted Tooltip
- **Goal:** Create shared utility for Person ID URL construction and update Receipted tooltip to use clickable link
- **Depends on:** None
- **Files to read first:**
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/middleware/tests.middleware.ts`
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/test-pill-common.component.html`
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/test-pill-common.component.ts`
- **Files to edit/create (target list):**
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/utils/person-id-link.util.ts` (create)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/utils/person-id-link.util.spec.ts` (create)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/middleware/tests.middleware.ts` (edit)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/middleware/tests.middleware.spec.ts` (edit)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/test-pill-common.component.html` (edit)
- **Acceptance criteria:** (testable)
  - [ ] Utility function `createPersonIdLinkHtml(personId: string | null | undefined)` exists
  - [ ] Utility returns anchor tag with correct href, target="_blank", rel="noopener noreferrer"
  - [ ] Utility URL-encodes Person ID
  - [ ] Utility returns plain text for null/undefined/empty Person ID
  - [ ] `generateReceiptedTooltip()` uses utility for Person ID rendering
  - [ ] Receipted tooltip pTooltip uses `escape="false"` to render HTML
- **Tests:** (unit/integration)
  - Unit: `person-id-link.util.spec.ts` — test URL construction, encoding, edge cases
  - Unit: `tests.middleware.spec.ts` — test updated `generateReceiptedTooltip()` output
- **Notes:** 
  - Must verify pTooltip supports `[escape]="false"` in PrimeNG 19
  - Person ID may contain special characters — URL-encode using `encodeURIComponent()`

### U02 — Update Cancelled By Tooltip (test-pill)
- **Goal:** Update Cancelled By tooltip to display Person ID as clickable link
- **Depends on:** U01 (reuses person-id-link utility)
- **Files to read first:**
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.ts`
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.html`
- **Files to edit/create (target list):**
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.ts` (edit)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.html` (edit)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.spec.ts` (edit)
- **Acceptance criteria:** (testable)
  - [ ] `generateCancelTooltip()` uses Person ID link utility for canceledBy rendering
  - [ ] Cancel tooltip pTooltip uses `escape="false"` to render HTML
  - [ ] Clicking link opens quarterly page in new tab
- **Tests:** (unit/integration)
  - Unit: `test-pill.component.spec.ts` — test cancel tooltip contains anchor tag
- **Notes:**
  - Cancel tooltip may contain multiple lines (reason + canceledBy) — ensure link is only around Person ID

### U03 — Update Notes Actor Display (notes sidebar)
- **Goal:** Update Notes actor display to render Person ID as clickable link
- **Depends on:** U01 (reuses person-id-link utility)
- **Files to read first:**
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/sidebars/notes/notes-container/note/note.component.html`
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/sidebars/notes/notes-container/note/note.component.ts`
- **Files to edit/create (target list):**
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/sidebars/notes/notes-container/note/note.component.html` (edit)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/sidebars/notes/notes-container/note/note.component.ts` (edit)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/sidebars/notes/notes-container/note/note.component.spec.ts` (edit)
- **Acceptance criteria:** (testable)
  - [ ] Actor field displays as clickable link (not inside tooltip — direct in template)
  - [ ] Link has correct href, target="_blank", rel="noopener noreferrer"
  - [ ] Null/empty actor displays plain text or empty
- **Tests:** (unit/integration)
  - Unit: `note.component.spec.ts` — test actor renders as anchor when present
- **Notes:**
  - This is NOT a tooltip context — the actor is directly rendered in the note template
  - May use same utility or inline the link construction

### U04 — Configure Interactive Tooltips & Component Tests
- **Goal:** Ensure tooltips stay open on hover (interactive) and add Cypress component tests for all contexts
- **Depends on:** U01, U02
- **Files to read first:**
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/test-pill-common.component.html`
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.html`
- **Files to edit/create (target list):**
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/test-pill-common.component.html` (edit — add tooltipOptions if needed)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.html` (edit — add tooltipOptions if needed)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/test-pill-common.component.cy.ts` (create or edit)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.cy.ts` (create or edit)
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/sidebars/notes/notes-container/note/note.component.cy.ts` (create or edit)
- **Acceptance criteria:** (testable)
  - [ ] Tooltips stay open when hovering over tooltip content (AC1)
  - [ ] Receipt tooltip: Person ID is clickable link (AC6)
  - [ ] Cancel tooltip: Person ID is clickable link (AC4)
  - [ ] Notes: Actor is clickable link (AC5)
  - [ ] All links have correct href format: `https://quarterly.mayo.edu/directoryui/personDetails/{personId}`
  - [ ] All links open in new tab (target="_blank")
- **Tests:** (unit/integration)
  - Cypress: Component tests for tooltip interactivity and link behavior
- **Notes:**
  - PrimeNG pTooltip may require `tooltipOptions="{autoHide: false}"` or `[autoHide]="false"`
  - Test that tooltip still closes when mouse leaves the hover area entirely
  - Consider `showDelay` and `hideDelay` for better UX

## 6. Test Strategy (Change-Level)
### 6.1 Required Automated Tests
- Unit tests:
  - `person-id-link.util.spec.ts` — URL construction, encoding, null handling
  - `tests.middleware.spec.ts` — updated `generateReceiptedTooltip()` output
  - `test-pill.component.spec.ts` — cancel tooltip anchor tag presence
  - `note.component.spec.ts` — actor anchor tag rendering
- Integration tests:
  - N/A for this change (covered by component tests)

### 6.2 Regression Checklist (From Impact Analysis)
- [ ] Existing receipt tooltip displays correctly (happy path)
- [ ] Existing cancel tooltip displays correctly (happy path)
- [ ] Notes actor displays correctly
- [ ] Tooltip closes when mouse leaves (original behavior for non-interactive areas)
- [ ] Person ID without valid format still displays (edge case: empty/null actor)
- [ ] Long Person IDs truncate/display properly
- [ ] Link opens in new tab (does not navigate away from current page)
- [ ] Accessibility: Link is keyboard-accessible within tooltip

### 6.3 Manual Verification (If Needed)
- Navigate to order with receipted test, verify receipt tooltip shows clickable Person ID
- Navigate to order with canceled test, verify cancel tooltip shows clickable Person ID
- Open Notes sidebar, verify actor displays as clickable link
- Click Person ID link, verify new tab opens with quarterly page
- Verify tooltip stays open when hovering over it

### 6.4 Determinism / Flake Controls
- No reliance on network/clock where avoidable (mock external URL in tests)
- No timing-dependent assertions (use Cypress retry-ability)
- Stable ordering / seeded randomness if needed

## 7. Operational / Observability Notes
- Logging constraints (no secrets; avoid PII; sanitize):
  - No logging changes required
  - Person ID is not considered PII in this context (confirm with team)
- Metrics/tracing changes (if applicable):
  - No new metrics required
- Error handling expectations:
  - Null/undefined Person ID → display plain text fallback
  - External link failure → handled by browser (new tab shows error)

## 8. Deployment / Rollback Notes
### 8.1 Deployment Notes
- Environments impacted: Dev, Test, Prod
- Rollout expectations: Standard CI/CD deployment
- Verification steps:
  - [ ] Smoke test: Receipted tooltip clickable
  - [ ] Smoke test: Cancel tooltip clickable
  - [ ] Smoke test: Notes actor clickable
  - [ ] Link test: New tab opens quarterly page

### 8.2 Rollback Notes
- How to rollback: Revert code changes and redeploy
- Irreversible changes: None
- Mitigations: No database migrations; no feature flags required

## 9. Hotfix Addendum (ONLY if is_hotfix: true)
N/A — This is not a hotfix.

## 10. Open Questions & Blocked Decisions
- [ ] Q3: Does PrimeNG 19 pTooltip support interactive content out-of-box, or do we need custom configuration? — **Resolution during U04:** Test with `autoHide: false`; fallback to custom popover if needed. Does not block implementation.
- [ ] Q4: Should we add `rel="noopener noreferrer"` to external links? — **Resolved:** Yes (security best practice). Included in plan.
- [ ] Q5: What is the expected behavior if Person ID is empty/null? — **Resolved:** Show plain text without link. Included in utility design.

## 11. Handoff to Work Decomposer
- **Decomposer input:** this file (`planning/03-incremental-micro-plan.md`)
- **Recommended output location (if you choose to keep per-change decomposition):**
  - `planning/04-work-decomposer-output.md` (copy of decomposer output for archival)
- **Notes:** tests may be included in the same UoW as code where most efficient.
