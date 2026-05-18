---
_organized: true
unit_id: "U01"
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
created: "2026-01-26T00:00:00Z"
test_count: 36
type: "Work Note"
---

# Integration Test Suite — U01

## Overview

Tests for Common Utilities (`_common.sh`) and `init-change.sh` — the foundation scripts for CHG progress tracking.

## Test Files

- `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/integration-tests/U01-tests.sh`

## Test Cases

### _common.sh Tests

| ID | Description | Function | Expected |
|----|-------------|----------|----------|
| T01 | validate_change_id accepts CHG-20260126-test-feature | `validate_change_id` | returns 0 |
| T02 | validate_change_id accepts CHG-20250101-simple | `validate_change_id` | returns 0 |
| T03 | validate_change_id accepts multi-part slug | `validate_change_id` | returns 0 |
| T04 | validate_change_id rejects W1 | `validate_change_id` | returns 1 |
| T05 | validate_change_id rejects CHG-invalid | `validate_change_id` | returns 1 |
| T06 | validate_change_id rejects uppercase slug | `validate_change_id` | returns 1 |
| T07 | validate_change_id rejects short date | `validate_change_id` | returns 1 |
| T08 | validate_change_id rejects empty string | `validate_change_id` | returns 1 |
| T09 | get_timestamp returns ISO-8601 format | `get_timestamp` | YYYY-MM-DDTHH:MM:SSZ |
| T10 | get_date returns YYYY-MM-DD format | `get_date` | YYYY-MM-DD |
| T11 | backup_file returns 0 on success | `backup_file` | returns 0 |
| T12 | backup_file creates backup in .backup directory | `backup_file` | file exists in .backup/ |
| T13 | backup_file returns non-zero for missing file | `backup_file` | returns non-zero |

### init-change.sh Tests

| ID | Description | Command | Expected |
|----|-------------|---------|----------|
| T14 | Creates progress file on success | `init-change.sh --change-id CHG-20260126-test --log-root ...` | exit 0, file created |
| T15 | Progress file has YAML frontmatter | `grep ^---$ progress.md` | match found |
| T16 | Progress file has change_id field | `grep change_id progress.md` | match found |
| T17 | Progress file has workstream_id field | `grep workstream_id progress.md` | match found |
| T18 | Progress file has is_hotfix default false | `grep is_hotfix progress.md` | is_hotfix: false |
| T19 | Progress file has status field | `grep status progress.md` | status: "pending" |
| T20 | Progress file has total_uows field | `grep total_uows progress.md` | total_uows: 0 |
| T21 | Progress file has tags field | `grep tags progress.md` | tags: [progress, incremental] |
| T22 | Idempotent - exits 4 when file exists | `init-change.sh` (second run) | exit 4 |
| T23 | Rejects invalid change ID (W1) | `init-change.sh --change-id W1` | exit 2 |
| T24 | Rejects invalid change ID (CHG-invalid) | `init-change.sh --change-id CHG-invalid` | exit 2 |
| T25 | Rejects missing log root | `init-change.sh --log-root /nonexistent` | exit 3 |
| T26 | Requires --change-id argument | `init-change.sh --log-root ...` | exit 1 |
| T27 | Requires --log-root argument | `init-change.sh --change-id ...` | exit 1 |
| T28 | --dry-run exits 0 | `init-change.sh --dry-run` | exit 0 |
| T29 | --dry-run doesn't create file | `init-change.sh --dry-run` | file not created |
| T30 | --title flag honored | `init-change.sh --title "Custom"` | title appears in file |
| T31 | --is-hotfix flag honored | `init-change.sh --is-hotfix` | is_hotfix: true |
| T32 | Execution logged | `init-change.sh` | script-execution.log.md updated |

## Run Instructions

```bash
chmod +x /Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/integration-tests/U01-tests.sh
/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/integration-tests/U01-tests.sh
```

## Exit Codes

- `0` — All tests passed
- `1` — One or more tests failed

## Test Isolation

Tests use isolated temporary directory `/tmp/u01-integration-tests-$$` (with PID suffix) to avoid conflicts. Each test function calls `setup()` before and `cleanup()` after.
