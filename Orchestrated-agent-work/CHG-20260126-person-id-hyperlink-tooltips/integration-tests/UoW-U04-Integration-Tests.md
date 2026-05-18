---
_organized: true
tags: [integration-tests, unit-of-work, track-a]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
unit_id: "U04"
created: "2026-01-26"
status: "passed"
type: "Work Note"
---

# Integration Test Suite — U04: complete-change.sh

## Overview

| Field | Value |
|-------|-------|
| **Unit ID** | U04 |
| **Script Under Test** | complete-change.sh |
| **Test File** | `integration-tests/U04-tests.sh` |
| **Total Tests** | 27 |
| **Status** | ✅ All Passed |

## Test Categories

### 1. Required Arguments Tests (3 tests)

| Test | Description | Expected Exit | Status |
|------|-------------|---------------|--------|
| 1.1 | Missing --change-id | 1 | ✅ |
| 1.2 | Missing --log-root | 1 | ✅ |
| 1.3 | Both args missing | 1 | ✅ |

### 2. Validation Tests (3 tests)

| Test | Description | Expected Exit | Status |
|------|-------------|---------------|--------|
| 2.1 | Invalid change ID format (W1) | 1 | ✅ |
| 2.2 | Invalid change ID (wrong date length) | 1 | ✅ |
| 2.3 | Progress file not found | 2 | ✅ |

### 3. All UoWs Done - Normal Completion (6 tests)

| Test | Description | Expected | Status |
|------|-------------|----------|--------|
| 3.1 | Dry-run with all done | Exit 0 | ✅ |
| 3.2 | Status unchanged after dry-run | status: "in_progress" | ✅ |
| 3.3 | Complete workstream (all done) | Exit 0 | ✅ |
| 3.4 | Status updated to done | status: "done" | ✅ |
| 3.5 | Percent updated to 100 | percent: 100 | ✅ |
| 3.6 | Status history updated | "Workstream completed" | ✅ |

### 4. Incomplete UoWs - Rejection (3 tests)

| Test | Description | Expected | Status |
|------|-------------|----------|--------|
| 4.1 | Reject when not all done | Exit 3 | ✅ |
| 4.2 | Status unchanged after rejection | status: "in_progress" | ✅ |
| 4.3 | No completion entry added | No "Workstream completed" | ✅ |

### 5. Force Completion (4 tests)

| Test | Description | Expected | Status |
|------|-------------|----------|--------|
| 5.1 | Force complete (dry-run) | Exit 0 | ✅ |
| 5.2 | Status unchanged after force dry-run | status: "in_progress" | ✅ |
| 5.3 | Force complete (actual) | Exit 0 | ✅ |
| 5.4 | Force noted in history | "forced" in history | ✅ |

### 6. Blocker Handling (2 tests)

| Test | Description | Expected | Status |
|------|-------------|----------|--------|
| 6.1 | Complete with active blockers | Exit 0 | ✅ |
| 6.2 | Blockers marked resolved | "resolved" text | ✅ |

### 7. Backup Creation (1 test)

| Test | Description | Expected | Status |
|------|-------------|----------|--------|
| 7.1 | Backup files created | >0 backups | ✅ |

### 8. Execution Logging (1 test)

| Test | Description | Expected | Status |
|------|-------------|----------|--------|
| 8.1 | Script logged in execution log | "complete-change.sh" | ✅ |

### 9. Edge Cases (2 tests)

| Test | Description | Expected Exit | Status |
|------|-------------|---------------|--------|
| 9.1 | Single UoW workstream | 0 | ✅ |
| 9.2 | Large workstream (5 units) | 0 | ✅ |

## Test Environment

- **Shell:** bash
- **Test Isolation:** Each test uses clean temporary directory
- **Cleanup:** Test workspace removed after completion
- **Progress Files:** Dynamically generated with configurable unit counts and states

## Test Helpers

The test suite includes these helper functions:

- `setup_test_environment()` — Creates clean test workspace
- `create_progress_file()` — Generates progress file with specified UoW states
- `run_test()` — Executes command and verifies exit code
- `assert_contains()` — Verifies pattern exists in file
- `assert_not_contains()` — Verifies pattern does not exist in file

## Coverage Analysis

### Exit Codes Covered

| Code | Meaning | Tested |
|------|---------|--------|
| 0 | Success | ✅ |
| 1 | Missing required argument | ✅ |
| 2 | Progress file not found | ✅ |
| 3 | Not all UoWs done (no --force) | ✅ |

### Features Covered

| Feature | Tested |
|---------|--------|
| Normal completion (all done) | ✅ |
| Incomplete rejection | ✅ |
| Force completion | ✅ |
| Dry-run mode | ✅ |
| Backup creation | ✅ |
| Execution logging | ✅ |
| Blocker resolution | ✅ |
| Status history append | ✅ |
| Frontmatter updates | ✅ |

---

**Created:** 2026-01-26T21:55:00Z
**Test Author:** Integration Test Writer Agent
