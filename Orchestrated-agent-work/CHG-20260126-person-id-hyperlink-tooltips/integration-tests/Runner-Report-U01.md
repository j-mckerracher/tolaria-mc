---
_organized: true
unit_id: "U01"
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
run_number: 1
created: "2026-01-26T21:14:47Z"
decision: "passed"
type: "Work Note"
---

# Integration Test Runner Report — U01

## Summary
- **Total Tests:** 36
- **Passed:** 36
- **Failed:** 0
- **Skipped:** 0

## Decision
**PASSED**

## Test Output
```
===== U01 Integration Tests =====
Testing: _common.sh and init-change.sh


--- Test: validate_change_id accepts valid formats ---
✓ validate_change_id accepts CHG-20260126-test-feature
✓ validate_change_id accepts CHG-20250101-simple
✓ validate_change_id accepts multi-part slug

--- Test: validate_change_id rejects invalid formats ---
✓ validate_change_id rejects W1
✓ validate_change_id rejects CHG-invalid
✓ validate_change_id rejects uppercase slug
✓ validate_change_id rejects short date
✓ validate_change_id rejects empty string

--- Test: get_timestamp returns ISO-8601 format ---
✓ get_timestamp returns ISO-8601 format (2026-01-26T21:14:41Z)

--- Test: get_date returns ISO date format ---
✓ get_date returns YYYY-MM-DD format (2026-01-26)

--- Test: backup_file creates backup with timestamp ---
✓ backup_file returns 0 on success
✓ Backup file created at /tmp/u01-integration-tests-19732/test-change/progress/.backup/test-file.20260126T211441Z.md
✓ Backup file is in .backup directory

--- Test: backup_file handles missing source file ---
✓ backup_file returns non-zero for missing file

--- Test: init-change.sh creates progress file ---
Created progress file: /tmp/u01-integration-tests-19732/test-change/progress/CHG-20260126-test-feature-progress.md
✓ init-change.sh exits 0 on success
✓ Progress file created

--- Test: init-change.sh creates correct YAML structure ---
Created progress file: /tmp/u01-integration-tests-19732/test-change/progress/CHG-20260126-yaml-test-progress.md
✓ Progress file has YAML frontmatter delimiter
✓ Progress file has change_id field
✓ Progress file has workstream_id field
✓ Progress file has is_hotfix field (default false)
✓ Progress file has status field
✓ Progress file has total_uows field
✓ Progress file has tags field

--- Test: init-change.sh is idempotent (exit 4) ---
Created progress file: /tmp/u01-integration-tests-19732/test-change/progress/CHG-20260126-idempotent-test-progress.md
Progress file already exists: /tmp/u01-integration-tests-19732/test-change/progress/CHG-20260126-idempotent-test-progress.md
Skipping initialization (idempotent behavior)
✓ init-change.sh exits 4 when file already exists

--- Test: init-change.sh rejects invalid change ID (exit 2) ---
Expected format: CHG-YYYYMMDD-<slug> (e.g., CHG-20260126-my-feature)
  - Must start with 'CHG-'
  - Followed by 8-digit date (YYYYMMDD)
  - Followed by lowercase slug with dashes
✓ init-change.sh exits 2 for invalid change ID (W1)
Expected format: CHG-YYYYMMDD-<slug> (e.g., CHG-20260126-my-feature)
  - Must start with 'CHG-'
  - Followed by 8-digit date (YYYYMMDD)
  - Followed by lowercase slug with dashes
✓ init-change.sh exits 2 for invalid change ID (CHG-invalid)

--- Test: init-change.sh rejects missing log root (exit 3) ---
✓ init-change.sh exits 3 for missing log root

--- Test: init-change.sh requires arguments (exit 1) ---

Usage: init-change.sh --change-id <CHANGE_ID> --log-root <LOG_ROOT> [OPTIONS]

Initialize a progress file for a CHG workstream.

Required Arguments:
  --change-id     CHG-YYYYMMDD-<slug> format (e.g., CHG-20260126-my-feature)
  --log-root      Absolute path to change log folder

Optional Arguments:
  --is-hotfix     Flag indicating this is a hotfix change
  --title         Human-readable title for the change summary
  --dry-run       Show what would be created without writing files

Exit Codes:
  0 - Success
  1 - Missing required argument
  2 - Invalid change ID format
  3 - Log root directory doesn't exist
  4 - Progress file already exists

Example:
  ./init-change.sh \
    --change-id "CHG-20260126-person-id-hyperlink-tooltips" \
    --log-root "/path/to/change/folder"
✓ init-change.sh exits 1 for missing --change-id

Usage: init-change.sh --change-id <CHANGE_ID> --log-root <LOG_ROOT> [OPTIONS]

Initialize a progress file for a CHG workstream.

Required Arguments:
  --change-id     CHG-YYYYMMDD-<slug> format (e.g., CHG-20260126-my-feature)
  --log-root      Absolute path to change log folder

Optional Arguments:
  --is-hotfix     Flag indicating this is a hotfix change
  --title         Human-readable title for the change summary
  --dry-run       Show what would be created without writing files

Exit Codes:
  0 - Success
  1 - Missing required argument
  2 - Invalid change ID format
  3 - Log root directory doesn't exist
  4 - Progress file already exists

Example:
  ./init-change.sh \
    --change-id "CHG-20260126-person-id-hyperlink-tooltips" \
    --log-root "/path/to/change/folder"
✓ init-change.sh exits 1 for missing --log-root

--- Test: init-change.sh --dry-run doesn't create files ---
✓ init-change.sh --dry-run exits 0
✓ --dry-run doesn't create progress file

--- Test: init-change.sh --title is honored ---
Created progress file: /tmp/u01-integration-tests-19732/test-change/progress/CHG-20260126-title-test-progress.md
✓ --title flag content appears in file

--- Test: init-change.sh --is-hotfix is honored ---
Created progress file: /tmp/u01-integration-tests-19732/test-change/progress/CHG-20260126-hotfix-test-progress.md
✓ --is-hotfix flag sets is_hotfix to true

--- Test: init-change.sh logs execution ---
Created progress file: /tmp/u01-integration-tests-19732/test-change/progress/CHG-20260126-log-test-progress.md
✓ Execution log file created
✓ Execution log contains script name
✓ Execution log contains success result

===== Results =====
Passed: 36 / 36
Failed: 0

ALL TESTS PASSED
```

## Failed Tests
None. All tests passed successfully.
