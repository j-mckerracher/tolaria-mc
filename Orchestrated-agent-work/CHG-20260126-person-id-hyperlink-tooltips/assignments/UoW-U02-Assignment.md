---
_organized: true
assignment_id: "ASSIGN-U02"
unit_id: "U02"
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
created: "2026-01-26T12:00:00Z"
status: "ready"
type: "Work Note"
---

# Assignment — U02: update-change-status.sh

## Context

This unit implements the `update-change-status.sh` script, which updates a Unit of Work's status within a CHG progress file. The script locates the UoW section by pattern matching, updates the state line, appends history entries, and recalculates completion metrics when a UoW transitions to `done`. This script depends on utility functions provided by `_common.sh` (from U01, which is now complete).

## Goal

Implement UoW status update script that modifies progress file state and history.

## Scope

- Create `update-change-status.sh` script
- Implement UoW section finding by `### U{NN}` pattern
- Update `- **State:**` line and append history entry
- Recalculate `completion.done_uows` and `completion.percent` when status → done

## Dependencies

- **U01:** _common.sh (COMPLETE) - provides utility functions (`parse_args()`, `validate_change_id()`, `get_timestamp()`, `backup_file()`, `log_execution()`)

## Files to Read

- `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/scripts/_common.sh` (dependency from U01)
- `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/CHG-progress-scripts-implementation-plan.md` (Section 2.2 for implementation contract)
- `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/CHG-20260126-person-id-hyperlink-tooltips-progress.md` (at runtime, to understand structure)

## Files to Create/Modify

- `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/scripts/update-change-status.sh` (new)

## Acceptance Criteria

- [ ] Locates progress file at correct path
- [ ] Finds UoW section by UNIT_ID pattern `### U{NN}`
- [ ] Updates `- **State:**` line to new status
- [ ] Appends timestamped history entry to UoW's History section
- [ ] Updates `updated:` field in YAML frontmatter
- [ ] Recalculates `completion.done_uows` and `completion.percent` if status → done
- [ ] Creates backup before modifying
- [ ] Validates status is in allowed list (11 valid states)
- [ ] Exits with error if UoW not found (exit 3)
- [ ] Exits with error if invalid status (exit 4)
- [ ] `--dry-run` shows changes without writing

## Test Plan

### Manual Test Cases

**Test 1: Update status pending → assigned**
```bash
./progress/scripts/update-change-status.sh \
  --change-id CHG-20260126-person-id-hyperlink-tooltips \
  --unit U01 \
  --status assigned \
  --log-root /Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips \
  --note "Assigned to SE" \
  --dry-run
```
Expected: Shows diff of changes without writing

**Test 2: Invalid status**
```bash
./progress/scripts/update-change-status.sh \
  --change-id CHG-20260126-person-id-hyperlink-tooltips \
  --unit U01 \
  --status invalid \
  --log-root /Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips
```
Expected: Error with valid options list

**Test 3: Unit not found**
```bash
./progress/scripts/update-change-status.sh \
  --change-id CHG-20260126-person-id-hyperlink-tooltips \
  --unit U99 \
  --status assigned \
  --log-root /Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips
```
Expected: Error listing available units

**Test 4: Progress file not found**
```bash
./progress/scripts/update-change-status.sh \
  --change-id CHG-nonexistent \
  --unit U01 \
  --status assigned \
  --log-root /Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips
```
Expected: Error exit 2

## Implementation Notes

### Script Interface (from Section 2.2)

**Usage:**
```bash
./progress/scripts/update-change-status.sh \
  --change-id <CHANGE_ID> \
  --unit <UNIT_ID> \
  --status <STATUS> \
  --log-root <LOG_ROOT> \
  [--note <NOTE>] \
  [--dry-run]
```

**Arguments:**
| Arg | Required | Description |
|-----|----------|-------------|
| `--change-id` | Yes | CHG-YYYYMMDD-<slug> format |
| `--unit` | Yes | Unit ID (e.g., U01, U02) |
| `--status` | Yes | New status (see valid states below) |
| `--log-root` | Yes | Absolute path to change log folder |
| `--note` | No | Optional note for history entry |
| `--dry-run` | No | Show what would change without writing |

**Valid States:**
`pending`, `assigned`, `in_progress`, `ready_for_review`, `code_review_approved`, `code_review_rejected`, `qa_approved`, `qa_rejected`, `deployed`, `done`, `blocked`

**Files Touched:**
- Updates: `{log_root}/progress/{CHANGE-ID}-progress.md`
- Creates: `{log_root}/progress/.backup/{CHANGE-ID}-progress.{timestamp}.md`
- Appends: `{log_root}/meta/script-execution.log.md`

**Exit Codes:**
- `0` — Success
- `1` — Missing required argument
- `2` — Progress file not found
- `3` — Unit ID not found in progress file
- `4` — Invalid status value

### Implementation Approach

1. **Parse arguments** using `parse_args()` from `_common.sh`
2. **Validate inputs**: change ID format, required args, status in valid list
3. **Locate progress file** at `{log_root}/progress/{CHANGE-ID}-progress.md`
4. **Create backup** using `backup_file()` before modification
5. **Find UoW section** by pattern `### U{NN}` (case-insensitive)
6. **Update state line** matching `- **State:**` pattern
7. **Append history entry** to UoW's `- **History:**` section with timestamp and optional note
8. **Update frontmatter** `updated:` field to current date
9. **Recalculate completion** if status → `done`:
   - Count total UoWs (`### U{NN}` patterns)
   - Count UoWs with `- **State:** done`
   - Update `completion.done_uows` and `completion.percent`
10. **Write changes** (or show diff if `--dry-run`)
11. **Log execution** using `log_execution()`

### Key Implementation Details

- Use `sed` for in-place editing with portable syntax
- Pattern for UoW section: `^### U[0-9][0-9]`
- Pattern for state line: `^- \*\*State:\*\*`
- Use atomic write pattern: write to temp file, then `mv` to target
- For completion calculation, use `grep -c` to count patterns
- Format history entry: `  - <timestamp> — status: <status> [— <note>]`

## Constraints

- Maximum files: 1
- Maximum LOC: 180
- POSIX-compatible shell (no bash-specific features)
- Use utilities available in standard POSIX: `sed`, `awk`, `grep`, `date`, `cp`, `mv`

## Expected Output

- `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/scripts/update-change-status.sh` (executable shell script)

## Verification

After implementation, verify:

1. Script is executable (`chmod +x`)
2. Sources `_common.sh` correctly
3. All test cases pass
4. Script follows POSIX shell conventions
5. Error messages are clear and actionable
6. Backup is created before modification
7. Execution is logged to `script-execution.log.md`
8. `--dry-run` shows changes without writing
9. Completion metrics update correctly when status → done
