---
_organized: true
change_id: '4622534'
story_title: Print Triage Label Canceled Test
topics:
- triage
- label
- print
- canceled-test
- specimen
- bug-fix
- receipt
- ops-portal
domain: triage
components_affected: []
date: '2025-10-28'
log_type: workflow-summary
agent: orchestrator
verdict: in-progress
ac_count: 3
type: "Work Item"
change_ids: ["4622534"]
---

# 4622534 - Print Triage Label Canceled Test

## Description / User Story

Unable to print the triage label when a test has the triage reason 'Specimen(s) for Canceled Test Receipted'.

Reproduce Steps:
 Log in to Test : https://specac.rls-ui-test.mcs-rls-n.caf.mccapp.com/  
Click on New Order
 Add FEPA test , Hit Save & Retain button
Cancel the Test , Hit Save & Retain button
Receipt the cancelled test, Hit Save & Retain button
Print Triage label
Observe that the label is not printed.
Expected Behavior:The 
The triage label should be generated when clicking the print button.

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
- Source: ado/4622534
- Notes: