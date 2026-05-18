---
change_id: '4205770'
story_title: Triage Label for Print
topics:
- triage
- label
- print
- barcode
- specimen
- orders
- docgen
- ui
- 1d-barcode
- 2d-barcode
domain: triage
components_affected: []
date: '2025-09-30'
log_type: workflow-summary
agent: orchestrator
verdict: in-progress
ac_count: 17
type: "Work Item"
change_ids: ["4205770"]
_organized: true
---

# Story 4205770 — Triage label for print

As a user, I need a triage label to be generated for print.

## Acceptance Criteria
- [ ] A triage label can be generated using the UI
- [ ] If the test in focus is not receipted and saved, the Triage print button is disabled in the print tray
- [ ] On the label, multiple tests can be displayed separated by commas; when space runs out, the last complete test is followed by a plus sign (+)
- [ ] The triage reason field contains the triage code (not full text)
- [ ] The 1D barcode can be scanned
- [ ] The 1D barcode is only the Specimen ID (Soft Specimen ID)
- [ ] The 2D barcode can be scanned
- [ ] The 2D barcode payload is: SpecimenID#OrderID#XRT Temp#Delivery Location

## Label Content Specification (from story)
- Last Name, First Name, Middle Name, Suffix
- DOB • Age/Sex • Collection date and time
- Soft Order # • Client Account #
- 1D Barcode (Soft Specimen ID) • XRT Temp
- Specimen ID (human-readable)
- Ordered Test IDs (multiple comma-separated; if overflow, append + after last complete test)
- Triage Reason Code (code only)
- Specimen Type
- Delivery Location (human-readable)
- 2D Barcode: SpecimenID#OrderID#XRT Temp#Delivery Location
- Title: “TRIAGE LABEL”

## Work Plan (by repository)

Note: The bottom four items from the screenshot (SQA: create test plan, SQA: execute test plan, Demo: PO & dPM, Demo: UX) are intentionally omitted per instructions.

### rls-docgen-system-api
- [x] Doc Gen: make sure it can handle triage label (status in screenshot: Closed)
- [x] Doc Gen: triage reason validation (allow punctuation)
- [x] Doc Gen: triage reason truncation (29 char limit with '+' indicator)
- [x] Doc Gen: patient name truncation refactor (30 char limit with '+' indicator)
- [x] Doc Gen: unit tests
- [x] Doc Gen: integration tests
- [x] Doc Gen: physical printer testing and verification

### rls-orders-cnsmr-api
- [ ] Orders consumer: ensure it can request/generate triage label (correct payload, field mapping)
- [ ] Orders consumer: unit tests
- [ ] Orders consumer: integration tests

### rls-ops-portal-ui
- [ ] Frontend: enable triage label generation through UI (respect receipted/saved gating)
- [ ] Frontend: ensure multiple test IDs are comma-separated with + truncation rule
- [ ] Frontend: ensure triage reason shows code, not text
- [ ] Frontend: unit tests
- [ ] Frontend: component tests

### SQA / Validation (kept, except bottom 4 excluded)
- [ ] SQA: verify printing/scanning of 1D and 2D barcodes

## Data and Behavior Notes
- Button disablement logic ties to "test in focus" and persistence state (receipted + saved)
- 1D barcode = Specimen ID only (Soft Specimen ID), Code 128
- 2D barcode encoded format: SpecimenID#OrderID#XRT Temp#Delivery Location, Data Matrix
- Test IDs list truncation: comma-separated; if overflow, append + after last complete test token
- Triage reasons truncation: max 29 chars per line with '+' indicator when overflow
- Patient name truncation: max 30 chars with '+' indicator when overflow
- Triage reason validation: allows letters, spaces, and common punctuation (/, -, comma, period, parentheses)

## Resolved Questions (DocGen)
- ~~What is the exact character limit/available width for the tests list before applying + truncation?~~ → **Resolved:** Triage reasons = 29 chars, Patient name = 30 chars
- ~~Confirm barcode symbologies (1D code type, 2D symbology/QR vs DataMatrix) and error correction level~~ → **Resolved:** 1D = Code 128, 2D = Data Matrix
- ~~Confirm exact mapping for Delivery Location human-readable text (source system field and format)~~ → **Resolved:** Mapped via BLL mapping profile

## Open Questions (Other Repos)
- Orders consumer API: field mapping and payload structure finalized?
- UI: exact button state logic and test receipting/save status checks?

## References
- Example label screenshot (see user-provided image in thread)
- Azure DevOps: 4205770 — Generate Triage Label through UI
