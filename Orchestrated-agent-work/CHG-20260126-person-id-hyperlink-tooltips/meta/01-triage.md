---
_organized: true
tags: [incremental, change-triage]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
workstream_id: "CHG-20260126-person-id-hyperlink-tooltips"
change_type: "user_story"
is_hotfix: false
urgency: medium
created: "2026-01-26"
log_root: "/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips"
source_intent: "[[planning/00-change-intent]]"
status: "triaged"
type: "Work Note"
---

# Change Triage — CHG-20260126-person-id-hyperlink-tooltips

## 1. Restated Intent
- **Title:** Person ID is a hyperlink in Tool tips
- **Problem / Goal:** Users viewing tooltips that display Person IDs (in Receipted, Cancelled By, Notes areas) cannot navigate to the person's quarterly page. The Person ID should be a clickable link opening the quarterly page in a new tab.
- **Current behavior:** Person IDs are rendered as plain text within tooltips. Tooltips may close immediately when user tries to interact with them.
- **Desired behavior:** Person IDs are clickable hyperlinks opening the quarterly page in a new tab. Tooltips remain open while user hovers over them.

## 2. Acceptance Criteria (Normalized)
- [ ] AC1: The tooltip stays open if I hover over it
- [ ] AC2: Display the person ID as a clickable link
- [ ] AC3: Clicking the link opens a new tab with the quarterly page for that person
- [ ] AC4: Person ID is clickable in Cancelled By (test pill context)
- [ ] AC5: Person ID is clickable in Notes (sidebar context)
- [ ] AC6: Person ID is clickable in Receipted (test pill context)

## 3. Classification
- **Change type:** user_story
- **Hotfix:** false (declared by human)
- **Primary area(s):**
  - `apps/pearls/rls-specimen-accessioning`
  - `libs/pearls/specimen-accessioning`
  - Possibly `libs/shared` (if reusable link component needed)
- **Constraints:**
  - Must be backward compatible
  - No breaking changes to shared-ui

## 4. Scope Boundaries
### In Scope
- Make Person ID text in tooltips clickable hyperlinks
- Ensure tooltips remain open on hover (allow interaction)
- Implement link behavior for: Receipted, Cancelled By, Notes contexts
- Construct quarterly page URL from Person ID
- Open link in new tab

### Out of Scope
- Changing how Person IDs are fetched/stored
- Modifying quarterly page itself
- Adding Person ID display to new areas
- Styling changes beyond link appearance

## 5. Risk Assessment
- **Risk:** Medium
- **Why:**
  - Tooltip hover behavior change may affect UX in unexpected ways
  - Multiple components affected (test-pill-common, notes, potentially cancel confirmation)
  - Need to ensure PrimeNG pTooltip supports interactive content
- **Failure modes to watch:**
  - Tooltip closing before user can click link
  - Broken URLs / incorrect Person ID parsing
  - Accessibility concerns with interactive tooltip content

## 6. Suspected Impact (Initial)
- **Likely impacted modules/areas:**
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/middleware/tests.middleware.ts` - `generateReceiptedTooltip` function
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill-common/` - Receipt tooltip display
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/test-pill/` - Cancel/CancelledBy display
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/sidebars/notes/` - Notes display
- **Likely impacted interfaces/contracts:**
  - Tooltip content may change from `string` to `TemplateRef` or HTML content
  - May need a shared `PersonIdLink` component
- **Likely impacted data/schema:**
  - No data schema changes expected

### Discovery Plan (Targeted Search Hints)
Use anchored hints (do not invent filenames):
- `libs/pearls/specimen-accessioning/**` hints: `pTooltip`, `receiptedBy`, `cancelledBy`, `tooltip`, `generateReceiptedTooltip`
- `libs/shared/**` hints: `tooltip`, `link`, `hyperlink`
- Likely folders:
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/test-pills/`
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/components/sidebars/notes/`
  - `libs/pearls/specimen-accessioning/ui/orders-ui/src/lib/middleware/`
  - `libs/pearls/specimen-accessioning/common/src/lib/components/` (if shared components)

## 7. Hotfix Path Requirements (ONLY if is_hotfix: true)
N/A - This is not a hotfix.

## 8. Open Questions (Blocks Impact Analysis)
- [ ] Q1: What is the URL pattern for the quarterly page? (e.g., `/quarterly/{personId}` or external URL)
- [ ] Q2: Is the quarterly page in the same application or a different system?
- [ ] Q3: Does PrimeNG pTooltip support interactive content (clickable links), or do we need a custom tooltip solution?
- [ ] Q4: Is there an existing Person ID link component in `libs/shared` that can be reused?

## 9. Escalation Recommendation (Human Decides)
- **Recommend greenfield escalation?** No
- **Rationale:**
  - This is a focused UI enhancement within a well-defined scope
  - Changes are contained to tooltip rendering in specific components
  - No architectural changes required
  - Standard incremental development workflow is appropriate
- **If not escalated:** proceed with IDS-01 Impact Analysis

## 10. Next Step
Proceed to: `IDS-01 Impact Analysis` using this triage and the change intent.
