---
type: "Work Note"
_organized: true
change_ids: ["4933065"]
belongs_to: ["[[Final Summary — WI-4933065: Statuses - Can't Unreceipt]]"]
---

# Constraints for WI-4933065

## Technical Context

- Story is about restricting the "unreceipt" action based on test status
- Statuses that block unreceipt: Revised, Partial, Final
- Status that allows unreceipt: Canceled
- Parent work item: 4933048 (Feature: Statuses)
- Area path: PEaRLS > Portal - Operations > Specimen Accessioning

## Examples

- None provided in the story

## Non-Functional Requirements

- None noted

## Open Questions

- What UI mechanism is used to prevent unreceipt? (disable button, hide button, show error message?)
- Are there other test statuses beyond Revised, Partial, Final, and Canceled?
- Where in the codebase is the unreceipt action currently implemented?
- Is there existing status-based gating logic that can be extended?
