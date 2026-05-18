---
_organized: true
tags: [se-log, unit-of-work, track-a]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
unit_id: "U04"
created: "2026-01-26"
status: "complete"
type: "Work Note"
---

# SE Implementation Log — U04: complete-change.sh

## Summary

| Field | Value |
|-------|-------|
| **Unit ID** | U04 |
| **Script** | complete-change.sh |
| **Implementation Status** | ✅ Complete |
| **Lines of Code** | ~240 (within 400 LOC limit) |
| **Test Results** | 8/8 passed |

## Implementation Details

### Files Created
- `{log_root}/progress/scripts/complete-change.sh` (240 lines)

### Dependencies Used
- `_common.sh` — parse_args(), validate_change_id(), get_timestamp(), get_date(), backup_file(), log_execution(), print_error(), print_info()

### Features Implemented

1. **Argument Parsing**
   - Required: `--change-id`, `--log-root`
   - Optional: `--force`, `--dry-run`

2. **Validation**
   - Change ID format validation (CHG-YYYYMMDD-<slug>)
   - Progress file existence check
   - UoW completion status verification

3. **UoW Counting & State Verification**
   - Counts all UoW sections (`### U[0-9]+` pattern)
   - Extracts state from `- **State:**` lines
   - Lists incomplete UoWs when completion blocked

4. **Completion Logic**
   - Normal mode: Only completes if all UoWs are done
   - Force mode: Completes with warning when incomplete
   - Updates frontmatter status to "done"
   - Sets completion.percent to 100
   - Sets completion.done_uows to total count

5. **Status History**
   - Appends timestamped completion entry
   - Notes force completion if applicable

6. **Blocker Resolution**
   - Adds note to Blockers section if active blockers exist
   - Marks blockers as resolved on completion

7. **Backup & Safety**
   - Creates backup before modification
   - Uses atomic write (temp file + mv)
   - Dry-run mode for preview

8. **Execution Logging**
   - Logs all executions to script-execution.log.md
   - Includes arguments and result details

## Exit Codes Implemented

| Code | Condition | Verified |
|------|-----------|----------|
| 0 | Success | ✅ |
| 1 | Missing required argument | ✅ |
| 2 | Progress file not found | ✅ |
| 3 | Not all UoWs done (no --force) | ✅ |

## Test Results

All 8 tests passed:

1. ✅ Dry-run with all done
2. ✅ Missing required argument detection
3. ✅ Progress file not found detection
4. ✅ Incomplete UoWs rejection (no force)
5. ✅ Force complete with dry-run
6. ✅ Actual completion updates file correctly
7. ✅ Backup file creation
8. ✅ Invalid change ID format detection

## Acceptance Criteria Verification

- [x] Locates progress file at correct path
- [x] Counts UoWs and verifies all have state `done`
- [x] If any UoW not done: exits with error listing incomplete UoWs (exit 3)
- [x] `--force` allows completion with warning
- [x] Sets frontmatter `status:` to `done`
- [x] Sets `completion.percent:` to 100
- [x] Appends to Status History: `<timestamp> — Workstream completed`
- [x] Clears active blockers or marks as resolved
- [x] Updates `updated:` field
- [x] Creates backup before modifying
- [x] `--dry-run` shows changes without writing

## Notes

- Script uses POSIX-compatible shell syntax for portability
- sed commands include macOS compatibility fallbacks
- State matching uses simple grep patterns on `- **State:**` lines

---

**Completed:** 2026-01-26T21:45:00Z
**SE Agent:** Software Engineer Agent
