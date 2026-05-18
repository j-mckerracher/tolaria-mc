---
type: "Work Note"
_organized: true
change_ids: ["4963559"]
belongs_to: ["[[WI-4963559: Remove triage reason if resolved]]"]
---

# Constraints for WI-4963559

## Technical Context

- Brownfield: Angular monorepo (Nx) with PEaRLS Specimen Accessioning domain
- Area Path: Mayo Collaborative Services\PEaRLS\Portal - Operations\Specimen Accessioning
- Iteration: 2026 Q2\Sprint 1
- Triage resolution values include "Case Created" as a special case that should NOT trigger triage reason clearing

## Examples

- None provided in story

## Non-Functional Requirements

- None noted

## Open Questions

- What are the possible triage resolution values? (Need to discover from codebase)
- Where is the triage reason field persisted in the log? (Need to discover from codebase)
- What component/service handles the Save action for triage? (Need to discover from codebase)
