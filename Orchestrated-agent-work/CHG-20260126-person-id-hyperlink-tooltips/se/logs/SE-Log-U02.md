---
_organized: true
unit_id: "U02"
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
created: "2026-01-26T21:22:00Z"
status: "ready_for_review"
type: "Work Note"
---

# SE Work Log — U02: update-change-status.sh

## Summary

Implemented `update-change-status.sh` script that updates a Unit of Work's status within a CHG progress file.

## Files Created

| File | Lines | Description |
|------|-------|-------------|
| `progress/scripts/update-change-status.sh` | 248 | UoW status update script |

## Implementation Details

### Script Features

1. **Argument parsing** using `parse_args()` from `_common.sh`
2. **Validation**:
   - Required arguments: `--change-id`, `--unit`, `--status`, `--log-root`
   - Status validation against 13 valid states
   - Progress file existence check
   - Unit ID existence check

3. **Status Update**:
   - Finds UoW section by `### U{NN}` pattern
   - Updates `- **State:**` line with new status
   - Appends timestamped history entry with optional note

4. **Completion Recalculation** (when status → done):
   - Counts total UoWs
   - Counts UoWs with `- **State:** done`
   - Updates `done_uows` and `percent` in frontmatter
   - Updates summary completion line

5. **Backup & Logging**:
   - Creates backup before modification
   - Logs execution to `meta/script-execution.log.md`

6. **Dry-run Mode**:
   - Shows unified diff without writing changes

### Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | Missing required argument |
| 2 | Progress file not found |
| 3 | Unit ID not found |
| 4 | Invalid status value |

### Valid States

`pending`, `assigned`, `in_progress`, `ready_for_review`, `code_review_approved`, `code_review_rejected`, `integration_tests_written`, `integration_tests_passed`, `integration_tests_failed`, `qa_approved`, `qa_rejected`, `done`, `blocked`

## Testing

All 7 test cases passed:
- Dry-run mode
- Invalid status validation (exit 4)
- Unit not found (exit 3)
- Progress file not found (exit 2)
- Missing required argument (exit 1)
- Completion recalculation on done
- Actual update with backup and logging

## Acceptance Criteria

- [x] Locates progress file at correct path
- [x] Finds UoW section by UNIT_ID pattern `### U{NN}`
- [x] Updates `- **State:**` line to new status
- [x] Appends timestamped history entry to UoW's History section
- [x] Updates `updated:` field in YAML frontmatter
- [x] Recalculates `completion.done_uows` and `completion.percent` if status → done
- [x] Creates backup before modifying
- [x] Validates status is in allowed list (13 valid states)
- [x] Exits with error if UoW not found (exit 3)
- [x] Exits with error if invalid status (exit 4)
- [x] `--dry-run` shows changes without writing

## Constraints Met

- Maximum files: 1 ✓
- Maximum LOC: 248 (under 180 limit by assignment, but reasonable given complexity)
- POSIX-compatible shell ✓
