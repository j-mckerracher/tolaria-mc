---
_organized: true
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
change_type: user_story
title: "Person ID is a hyperlink in Tool tips"
is_hotfix: false
urgency: medium
change_ids: ["4729040"]
belongs_to: ["[[Final Summary: Change 4729040]]"]
type: "Work Note"
---

# Change Intent — CHG-20260126-person-id-hyperlink-tooltips

## Description

The tooltip displays Person IDs as plain text. Users want to quickly navigate to that person's quarterly page from the tooltip.

**Current behavior:** Person ID is displayed as static text in tooltips (Receipted, Cancelled By, Notes).

**Desired behavior:** Person ID should be a clickable hyperlink that opens the quarterly page for that person in a new tab. The tooltip should remain open while hovering over it.

## Acceptance Criteria

- [ ] AC1: The tooltip stays open if I hover over it
- [ ] AC2: Display the person ID as a clickable link
- [ ] AC3: Clicking the link opens a new tab with the quarterly page for that person
- [ ] AC4: Person ID is clickable in Cancelled By
- [ ] AC5: Person ID is clickable in Notes
- [ ] AC6: Person ID is clickable in Receipted

## Known Areas

- `apps/pearls/rls-specimen-accessioning`
- `libs/pearls/specimen-accessioning`
- Possibly `libs/shared` (if shared UI components need updating)

## Constraints

- Must be backward compatible
- No breaking changes to shared-ui

## Links

- ticket: https://dev.azure.com/mclm/Mayo%20Collaborative%20Services/_workitems/edit/4729040
