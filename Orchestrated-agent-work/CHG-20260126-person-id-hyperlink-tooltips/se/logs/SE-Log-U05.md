---
_organized: true
tags: [se-log, incremental, track-a]
unit_id: "U05"
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
created: "2026-01-26"
status: "complete"
type: "Work Note"
---

# SE Log — U05: update-project-for-change.sh

## Summary
- **Unit:** U05
- **Goal:** Implement project aggregation update script for CHG workstreams
- **Status:** Complete
- **Duration:** ~15 minutes

## Implementation Details

### Files Created
1. `{log_root}/progress/scripts/update-project-for-change.sh` (207 lines)

### Key Design Decisions

1. **Graceful Missing File Handling**: If project-progress.md doesn't exist, the script logs a warning and exits with code 0 (success) rather than failing, per the spec requirement.

2. **Section Management**: 
   - Checks if "## Incremental Changes" section exists
   - Creates the section with proper table format if missing
   - Appends section at end of file to not disrupt existing content

3. **Entry Management**:
   - Uses awk for updating existing entries (safer than sed with special chars)
   - Adds new entries after the table header separator
   - Preserves all existing entries

4. **W* Workstream Protection**: Script only touches the "## Incremental Changes" section, never modifying existing W* workstream tables.

5. **Progress Calculation**: Uses POSIX-compatible integer math to calculate percentage.

### Interface Implemented
```bash
./progress/scripts/update-project-for-change.sh \
  --change-id <CHANGE_ID> \
  --log-root <LOG_ROOT> \
  --status <STATUS> \
  --done <N> \
  --total <M> \
  [--project-path <PATH>] \
  [--dry-run]
```

### Exit Codes
- `0` — Success (or graceful skip if project-progress.md not found)
- `1` — Missing required argument

## Testing

### Tests Executed
| # | Test Case | Result |
|---|-----------|--------|
| 1 | Missing project-progress.md (graceful skip) | PASS |
| 2 | Create section and add entry | PASS |
| 3 | Update existing entry | PASS |
| 4 | Add second entry to existing section | PASS |
| 5 | W* workstream entries not modified | PASS |
| 6 | Missing --change-id shows error | PASS |
| 7 | dry-run mode doesn't modify file | PASS |

### Test Results
- **Total:** 7
- **Passed:** 7
- **Failed:** 0
- **See:** `{log_root}/se/test-results-U05.txt`

## Bug Fix
Initial implementation had a sed escaping issue with parentheses in the table entry. Fixed by switching to awk for safer string handling when updating existing entries.

## Acceptance Criteria Status

| Criterion | Status |
|-----------|--------|
| Locates project-progress.md (or skips gracefully if not found) | ✅ |
| Creates "## Incremental Changes" section if not present | ✅ |
| Adds or updates entry for change ID in table format | ✅ |
| Links to progress file | ✅ |
| Does NOT modify W* workstream entries | ✅ |
| Does NOT delete existing content | ✅ |
| --dry-run shows changes without writing | ✅ |

## Artifacts
- **Script:** `{log_root}/progress/scripts/update-project-for-change.sh`
- **Test Results:** `{log_root}/se/test-results-U05.txt`
