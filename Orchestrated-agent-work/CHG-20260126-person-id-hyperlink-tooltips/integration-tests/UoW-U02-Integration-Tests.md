---
_organized: true
test_suite_id: "IT-U02"
unit_id: "U02"
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
created: "2026-01-26T21:40:00Z"
status: "ready_for_runner"
type: "Work Note"
---

# Integration Test Suite — U02: update-change-status.sh

## Overview

This test suite validates the `update-change-status.sh` script which updates a Unit of Work's status within a CHG progress file.

## Test Script

**Location:** `integration-tests/U02-tests.sh`

**Execution:**
```bash
./integration-tests/U02-tests.sh
```

## Test Cases

### Core Functionality Tests

| # | Test Name | Description | Expected |
|---|-----------|-------------|----------|
| 1 | Updates state line correctly | Updates `- **State:**` line to new status | State line reflects new status |
| 2 | Appends history entry with timestamp | Adds timestamped entry to History section | ISO-8601 timestamp + status in history |
| 3 | Updates frontmatter updated field | Changes `updated:` in YAML frontmatter | Date reflects current date |
| 4 | Recalculates completion when status → done | Updates done_uows, percent, summary | Metrics recalculated correctly |
| 5 | Creates backup before modifying | Creates timestamped backup in .backup/ | Backup file exists with timestamp |

### Status Validation Tests

| # | Test Name | Description | Expected |
|---|-----------|-------------|----------|
| 6 | Validates status is in allowed list | All 13 valid statuses accepted | Exit 0 for all valid statuses |

### Exit Code Tests

| # | Test Name | Description | Expected |
|---|-----------|-------------|----------|
| 7 | Exit code 0 on success | Normal successful update | Exit 0 |
| 8 | Exit code 2 when progress file not found | Non-existent change ID | Exit 2 |
| 9 | Exit code 3 when unit not found | Non-existent unit ID | Exit 3, lists available units |
| 10 | Exit code 4 when invalid status | Invalid status value | Exit 4, lists valid statuses |

### Options Tests

| # | Test Name | Description | Expected |
|---|-----------|-------------|----------|
| 11 | --dry-run shows changes without writing | Previews changes, no file modification | Exit 0, file unchanged |
| 12 | Works with optional --note parameter | Adds note to history entry | Note appears in history |
| 13 | Missing required arguments (exit 1) | Each required arg missing | Exit 1 for each |

### Additional Tests

| # | Test Name | Description | Expected |
|---|-----------|-------------|----------|
| 14 | Logs execution | Appends to script-execution.log.md | Log entry created |
| 15 | Multiple consecutive updates maintain history | 3 sequential updates | All 3 in history, final state correct |
| 16 | Dry-run does not create backup | --dry-run flag | No backup file created |

## Valid Status Values

The script accepts 13 valid status values:
- `pending`
- `assigned`
- `in_progress`
- `ready_for_review`
- `code_review_approved`
- `code_review_rejected`
- `integration_tests_written`
- `integration_tests_passed`
- `integration_tests_failed`
- `qa_approved`
- `qa_rejected`
- `done`
- `blocked`

## Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | Missing required argument |
| 2 | Progress file not found |
| 3 | Unit ID not found in progress file |
| 4 | Invalid status value |

## Test Environment

- Tests run in isolated temp directory `/tmp/u02-integration-tests-$$`
- Creates mock progress file with 3 units (U01, U02, U03)
- Cleans up after each test function
- POSIX-compatible shell execution

## Dependencies

- `update-change-status.sh` (the script under test)
- `_common.sh` (shared utilities from U01)

## Coverage Summary

| Category | Tests | Status |
|----------|-------|--------|
| Core Functionality | 5 | Ready |
| Status Validation | 1 (13 sub-checks) | Ready |
| Exit Codes | 4 | Ready |
| Options | 3 | Ready |
| Additional | 3 | Ready |
| **Total** | **16** | **Ready** |

## Notes

- Test 6 validates all 13 valid status values in a loop
- Test 13 validates 4 missing argument scenarios
- Completion recalculation tested for 33% and 66% cases
- History accumulation verified across multiple updates
