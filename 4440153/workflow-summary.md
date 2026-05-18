---
_organized: true
change_id: '4440153'
story_title: Receipted Tests on New Order
topics:
- orders
- receipting
- specimen
- order-update
- new-order
- api
- e2e
- cypress
- deep-copy
- bug-fix
domain: orders
components_affected: []
date: '2025-10-29'
log_type: workflow-summary
agent: orchestrator
verdict: in-progress
ac_count: 0
type: "Work Item"
change_ids: ["4440153"]
---

# 4440153 - Receipted Tests on New Order

## Description / User Story
Ensure tests receipted prior to initial save remain receipted after saving a new order.

## Reproduce Steps (from original bug)
- Create a new order
- Add a test
- Receipt the test
- Hit Save
- Current: the test does not stay receipted
- Expected: the test remains receipted

## Review Summary (commit dcf12b4a2b800d7ddb5719b08aa5d61052c6103f)
- Added OrderExtensions.DeepCopy and introduced OrderUpdateHelper to modularize update operations, including ApplyReceiptedTests with specimen filtering and validation.
- OrderService create flow now detects pre-receipted tests and performs a follow-up update to apply receipt states, preserving specimen links and revision handling.
- Update flow builds an OrderUpdateContext and applies changes sequentially (order-level, changed/canceled/unreceipted/added/receipted tests, specimen resolution), tracking revision increments.
- Mapping added from CreateManualOrderModel → UpdateManualOrderModel; new tests cover POST with pre-receipted tests, PUT error handling, and helper logic.

## Review Summary (commit b47f614b4d25c8469358e33fe53b92a02142a9c3)
- Added Cypress E2E cases to verify receipted tests remain receipted after save (single and multi-test scenarios) with explicit intercepts for order create/update and AOE modal handling.
- OrderDetails page objects extended with helpers to validate default values and verify receipt toggle states.
- TestPillCommonComponent updated: when receipted and `initialNumberOfSpecimens` is null, derive minimum from current `numOfSpecimens` to seed options; expanded unit/Cypress specs cover null/edge cases.
- receiptable-utils: null-safe `init?.tests?.find` to avoid undefined errors.

## References
- Commit: dcf12b4a2b800d7ddb5719b08aa5d61052c6103f — "Handle Receipted Tests on New Order"
- Commit: b47f614b4d25c8469358e33fe53b92a02142a9c3 — "feat(order): enhance specimen handling and initialization in new orders"
