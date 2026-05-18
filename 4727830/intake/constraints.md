---
type: "Work Note"
_organized: true
change_ids: ["4727830"]
---

# Constraints for 4727830

## Technical Context

- Brownfield project: Angular 19+ Nx monorepo (mcs-products-mono-ui)
- PEARLS (RLS) product domain — likely involves accession/order workflows
- Related repos: mcs-products-mono-ui (UI), rls-orders-cnsmr-api (orders consumer API)
- Print functionality likely involves existing label printing infrastructure

## Examples

- None provided

## Non-Functional Requirements

- None specified

## Open Questions

- Where is the current "save" button logic for tests? (Need to locate the component/feature)
- What is a "paperwork label" in this context? Is there an existing label printing service/mechanism?
- How does the current print flow work for tests WITH specimens? (Need to understand existing behavior to extend it)
- What constitutes "zero specimens"? Is it an empty array, null, or a count of 0?
- Is the print triggered client-side or via an API call?
