---
_organized: true
tags: [incremental, impact-analysis]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
workstream_id: "CHG-20260126-person-id-hyperlink-tooltips"
is_hotfix: false
created: "2026-01-26"
log_root: "/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips"
source_intent: "[[planning/00-change-intent]]"
source_triage: "[[planning/01-triage]]"
status: "impact-analyzed"
type: "Work Note"
---

# Impact Analysis — CHG-20260126-person-id-hyperlink-tooltips

## 1. Summary
- **Title:** Person ID is a hyperlink in Tooltips
- **Type:** user_story
- **Hotfix:** false
- **Primary goal:** Transform Person ID text in tooltips (Receipted, Cancelled By, Notes) into clickable hyperlinks that open the quarterly page in a new tab, while keeping tooltips interactive (stay open on hover).
- **Risk level:** Medium — Tooltip hover behavior changes affect UX; PrimeNG pTooltip may require custom configuration for interactive content; multiple components affected.

## 2. Scope

### In Scope
- Make Person ID text in tooltips clickable hyperlinks
- Ensure tooltips remain open when user hovers over them (interactive tooltips)
- Implement link behavior for three contexts:
  - Receipted tooltip (test-pill-common)
  - Cancelled By tooltip (test-pill)
  - Notes (actor field in notes sidebar)
- Construct quarterly page URL: `https://quarterly.mayo.edu/directoryui/personDetails/{personId}`
- Open link in new tab (`target="_blank"`)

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

## 3. Acceptance Criteria Trace

| AC | Statement | Verification |
|----|-----------|--------------|
| AC1 | The tooltip stays open if I hover over it | Cypress component test: hover over tooltip content, assert tooltip remains visible |
| AC2 | Display the person ID as a clickable link | Visual inspection + Cypress test: link element with correct href present |
| AC3 | Clicking the link opens a new tab with the quarterly page | Cypress test: verify `target="_blank"` and correct URL construction |
| AC4 | Person ID is clickable in Cancelled By | Cypress test targeting cancel tooltip in test-pill |
| AC5 | Person ID is clickable in Notes | Cypress test targeting note-actor in notes sidebar |
| AC6 | Person ID is clickable in Receipted | Cypress test targeting receipt tooltip in test-pill-common |

## 4. Blast Radius

### Code Areas
| Area | Files (to be confirmed) | Impact |
|------|------------------------|--------|
| Receipt tooltip generation | `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/middleware/tests.middleware.ts` | `generateReceiptedTooltip()` returns string → must return HTML or TemplateRef |
| Receipt tooltip display | `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/test-pill-common.component.html` | Line 148: `[pTooltip]="receiptToolTip(testIndex())"` |
| Cancel tooltip display | `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.html` | Line 71: `[pTooltip]="tst.isCanceled ? cancelToolTip() : tst.addedReason"` |
| Cancel tooltip generation | `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/test-pill.component.ts` | `generateCancelTooltip()` method |
| Notes actor display | `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/sidebars/notes/notes-container/note/note.component.html` | Line 5: `{{ note()?.actor }}` |

### Data / Schema
- **No schema changes required**
- Person ID is already available in:
  - `test.receiptedBy` (string)
  - `test.canceledBy` (string, via `test.actor`)
  - `note.actor` (string)

### API / Contract
- **No API changes**
- Quarterly page URL is external: `https://quarterly.mayo.edu/directoryui/personDetails/{personId}`
- Person ID is used as-is in the URL path

### Downstream Consumers
- **External dependency:** Quarterly page must accept Person ID in URL format provided
- **Internal consumers:** Components using `generateReceiptedTooltip()` will receive different output type if signature changes

### Discovery Plan
Search hints anchored to repo structure:

```bash
# Receipt tooltip
grep -r "generateReceiptedTooltip\|receiptedBy\|receiptToolTip" libs/pearls/specimen-accessioning/

# Cancel tooltip
grep -r "cancelToolTip\|canceledBy\|generateCancelTooltip" libs/pearls/specimen-accessioning/

# Notes actor
grep -r "note.*actor\|actor.*note" libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/sidebars/notes/

# PrimeNG tooltip options
grep -r "pTooltip\|tooltipOptions\|escape" libs/pearls/specimen-accessioning/
```

## 5. Compatibility Assessment

- **Classification:** Non-breaking
- **Decision Status:** Confirmed

**Rationale:**
- Tooltip content changes from plain text to HTML/template with link
- Existing behavior preserved: tooltip still displays same information
- Additional functionality (clickable link) is additive
- PrimeNG 19 pTooltip supports `escape="false"` for HTML content
- No breaking changes to shared-ui or external APIs

**Migration Notes:**
- None required — purely additive enhancement

## 6. Testing & Regression

### Existing Tests Impacted
| Test File | Reason |
|-----------|--------|
| `tests.middleware.spec.ts` | Tests for `generateReceiptedTooltip()` — will need update if return type changes |
| `test-pill-common.component.spec.ts` | Tests referencing receipt tooltip content |
| `test-pill.component.spec.ts` | Tests referencing cancel tooltip content |
| `note.component.spec.ts` | Tests for note actor display |

### New / Updated Tests

**Unit Tests (Jest):**
- [ ] `tests.middleware.spec.ts`: Verify `generateReceiptedTooltip()` returns properly formatted HTML with link
- [ ] `test-pill.component.spec.ts`: Verify `generateCancelTooltip()` returns properly formatted HTML with link
- [ ] New utility: Verify URL construction `https://quarterly.mayo.edu/directoryui/personDetails/{personId}`

**Component Tests (Cypress):**
- [ ] `test-pill-common.component.cy.ts`: 
  - Tooltip stays open on hover
  - Receipt tooltip contains clickable Person ID link
  - Link has correct href and target="_blank"
- [ ] `test-pill.component.cy.ts`:
  - Cancel tooltip contains clickable Person ID link
  - Link has correct href and target="_blank"
- [ ] `note.component.cy.ts`:
  - Actor is displayed as clickable link
  - Link has correct href and target="_blank"

**Integration Tests:**
- [ ] Verify tooltip interactivity across all three contexts
- [ ] Verify no regression in tooltip display when not hovering

### Regression Checklist
- [ ] Existing receipt tooltip displays correctly (happy path)
- [ ] Existing cancel tooltip displays correctly (happy path)
- [ ] Notes actor displays correctly
- [ ] Tooltip closes when mouse leaves (original behavior for non-interactive areas)
- [ ] Person ID without valid format still displays (edge case: empty/null actor)
- [ ] Long Person IDs truncate/display properly
- [ ] Link opens in new tab (does not navigate away from current page)
- [ ] Accessibility: Link is keyboard-accessible within tooltip

**Determinism Expectations:**
- No network reliance in tests (mock external URL)
- No timing flakes (use Cypress retry-ability)
- Stable ordering (tooltips appear in predictable locations)

## 7. Operational Considerations

### Logging Constraints
- No logging changes required
- No PII in logs (Person ID is not considered PII in this context — confirm with team)
- No secrets exposed

### Observability Notes
- No new metrics required
- Existing error boundaries handle navigation failures

### Failure Modes
| Failure | Impact | Handling |
|---------|--------|----------|
| Person ID is null/undefined | Link not rendered | Display plain text fallback or empty |
| Person ID contains special characters | Malformed URL | URL-encode Person ID in link |
| Quarterly page unavailable | User sees error page in new tab | Not in scope — external system |
| Tooltip closes before user can click | Poor UX | Ensure `autoHide="false"` or equivalent |

### Security Notes
- External link opens in new tab — consider `rel="noopener noreferrer"` for security
- Input validation: Person ID should be URL-encoded before use
- No sensitive data exposed in URL

## 8. Rollback & Verification

### Rollback
- **Fully reversible:** Revert code changes and redeploy
- **No database migrations:** Nothing to roll back
- **No feature flags required:** Change is low-risk

### Verification Checklist
Post-deploy verification:

- [ ] **Smoke test:** Navigate to order with receipted test, verify receipt tooltip shows clickable Person ID
- [ ] **Smoke test:** Navigate to order with canceled test, verify cancel tooltip shows clickable Person ID  
- [ ] **Smoke test:** Open Notes sidebar, verify actor displays as clickable link
- [ ] **Link test:** Click Person ID link, verify new tab opens with quarterly page
- [ ] **Hover test:** Verify tooltip stays open when hovering over it
- [ ] **No errors:** Check browser console for JavaScript errors
- [ ] **Latency:** No noticeable performance degradation

## 9. Risks & Mitigations

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| PrimeNG pTooltip doesn't support interactive content well | Medium | Medium | Test early; fallback to custom popover component if needed |
| Tooltip closes before user can click link | Medium | High | Configure `autoHide="false"` or use popover pattern |
| Person ID format mismatch with quarterly page | Low | Medium | Confirm format with quarterly page team |
| Accessibility concerns with links in tooltips | Medium | Medium | Ensure keyboard navigation works; consider ARIA attributes |
| Performance impact from HTML in tooltips | Low | Low | Minimal HTML; lazy rendering via Angular signals |

## 10. Open Questions

- [x] ~~Q1: What is the URL pattern for the quarterly page?~~ **Resolved:** `https://quarterly.mayo.edu/directoryui/personDetails/{personId}`
- [x] ~~Q2: Is the quarterly page in the same application or a different system?~~ **Resolved:** External system
- [ ] Q3: Does PrimeNG 19 pTooltip support interactive content out-of-box, or do we need custom configuration? (Can be resolved during implementation via spike)
- [ ] Q4: Should we add `rel="noopener noreferrer"` to external links? (Security best practice — recommend yes)
- [ ] Q5: What is the expected behavior if Person ID is empty/null? (Recommend: show plain text without link)

## 11. Next Step

Proceed to **IDS-02 Incremental Micro Plan**.
