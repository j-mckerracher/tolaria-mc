---
type: "Work Note"
_organized: true
change_ids: ["4938096"]
---

# Constraints for WI-4938096

## Technical Context

- **Area**: PEaRLS / Portal - Operations / Specimen Accessioning
- **Story Points**: 3
- **Iteration**: Mayo Collaborative Services\2026 Q1\Sprint 5
- **Screenshot Evidence**: `agent-context/images/img.png` — shows a dark tooltip popover with "Canceled by: {userId} on {date}" and "Reason: {reason text}" appearing on hover over a canceled test pill row (TSTPR1 / Pearls Test 1, ID: 00001010940)
- The test pill shows canceled state visually: strikethrough text, red left border, red circle-minus icon
- The tooltip/hover behavior is the component or directive that produces this popover — it must be suppressed when test is in canceled state AND has not been saved yet. After save, tooltip should display normally.

## Examples

- Screenshot at `agent-context/images/img.png` shows tooltip content: "Canceled by: M153469 on ." and "Reason: !CNCL! SPECIMEN HANDLING ISSUE AT MCL. SPECIMEN AT INCORRECT TEMPERATURE"

## Non-Functional Requirements

- None stated

## Open Questions

- None — story scope is clear from image evidence

## Applicable Lessons (from prior work)

- **Tooltip is an overlay component** → UI QA detection MUST be mechanical: any `.component.html`/`.component.ts` matching `UI_FILE_PATTERNS` = `ui_changes_detected=true`. Additionally scan for overlay keywords (`tooltip`, `popover`, `hover`, `overlay`) in impl_reports.
- **Translate AC nouns to code entities**: "hover for canceled test" must be mapped to the exact Angular component/directive/template binding responsible for the tooltip before planning.
- **Cypress component tests are mandatory**: Every modified Angular component must have `.cy.ts` + `*.test-harness.ts`. No exceptions.
