---
_organized: true
tags: [incremental, log, triage]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
created: "2026-01-26T15:53:19.056Z"
inputs:
  intent: "planning/00-change-intent.md"
outputs:
  triage: "planning/01-triage.md"
  log_copy: "meta/01-triage.md"
status: "complete"
change_ids: ["4729040"]
belongs_to: ["[[Final Summary: Change 4729040]]"]
type: "Work Note"
---

# Triage Log — CHG-20260126-person-id-hyperlink-tooltips

## Inputs Observed
- Title: Person ID is a hyperlink in Tool tips
- Type: user_story
- Hotfix: false
- Links: https://dev.azure.com/mclm/Mayo%20Collaborative%20Services/_workitems/edit/4729040

## Decisions Made
- Classification: user_story (new feature enhancement to add hyperlinks)
- Risk: Medium (tooltip behavior changes, multiple components, PrimeNG compatibility unknown)
- Scope boundaries:
  - IN: Make Person ID clickable in Receipted, Cancelled By, Notes tooltips; keep tooltip open on hover
  - OUT: No backend changes, no new Person ID display areas
- Escalation recommendation: No (contained scope, standard incremental work)

## Assumptions (Explicit)
- A1: A URL pattern exists for quarterly pages that accepts Person ID as a parameter
- A2: PrimeNG pTooltip can be configured to stay open on hover (or can be replaced with custom solution if needed)
- A3: Person ID is available in the data model at all tooltip locations (confirmed for receiptedBy; to be verified for cancelledBy and notes)
- A4: The quarterly page is accessible via standard browser navigation (new tab)

## Open Questions Raised
- Q1: What is the URL pattern for the quarterly page?
- Q2: Is the quarterly page in the same application or external?
- Q3: Does PrimeNG pTooltip support interactive content natively?
- Q4: Is there an existing PersonIdLink component in libs/shared?

## Paths Created / Ensured
- log_root: /Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips
- log_subdirs: meta/, assignments/, se/diffs/, reviews/, qa/, deployments/, orchestration/, postmortem/, planning/

## Codebase Exploration Summary
Searched `libs/pearls/specimen-accessioning`:
- Found `generateReceiptedTooltip` in `tests.middleware.ts` line 301 - returns `receiptedBy + ' on ' + date`
- Found `pTooltip` usage in `test-pill-common.component.html` line 148
- Found notes components under `sidebars/notes/`
- Found `cancelledBy` references in test-pill components and store files
