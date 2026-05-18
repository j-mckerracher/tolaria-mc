---
_organized: true
change_id: '4167036'
story_title: Client Account Validation - Client Not Active/Collections
topics:
- client-account
- validation
- triage
- collections
- inactive
- triage-reason
- label
- crm
- hold-results
- save-retain
domain: specimen-accessioning
components_affected: []
date: '2025-10-29'
log_type: workflow-summary
agent: orchestrator
verdict: in-progress
ac_count: 12
type: "Work Item"
change_ids: ["4167036"]
---

# 4167036 - Client Account Validation Client Not Active Collections

## Description / User Story

Client Account Validation - Client Not Active/Collections

## Acceptance Criteria
- [ ] If the Client Acct number exists in CRM but is not active, the Save/SR button is active
- [ ] There is a new Triage Reason on the list called "CLIENT ACCOUNT INACTIVE"
- [ ] Triage code is "INACTIVE" on the label when it prints
- [ ] If the Client Acct number exists in CRM but is not active, the Triage Reason is set to "CLIENT ACCOUNT INACTIVE" when the Save/SR button is pressed
- [ ] If the Client Acct number exists in CRM but is in collections, the Save/SR button is active
- [ ] There is a new Triage Reason on the list called "CLIENT IN COLLECTIONS"
- [ ] Triage code is "COLLECTIONS" on the label when it prints
- [ ] If the Client Acct number exists in CRM but is in collections, the Triage Reason is set to "CLIENT IN COLLECTIONS" when the Save/SR button is pressed
- [ ] The Hold Results toggle is set to positive

## Work Plan

### rls-ops-portal-ui
- Context/Notes:
- Tasks:
  - [ ] Implementation
  - [ ] Tests
  - [ ] Docs/Changelog
- Risks/Unknowns:
- Review/PR Plan:
- Deployment/Release Notes:

## References
- Source: ado/4167036
- Notes:
