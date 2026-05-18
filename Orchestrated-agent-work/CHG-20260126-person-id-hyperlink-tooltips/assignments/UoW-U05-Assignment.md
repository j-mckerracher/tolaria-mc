---
_organized: true
tags: [assignment, incremental, track-a]
unit_id: "U05"
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
assigned: "2026-01-26"
status: "assigned"
type: "Work Note"
---

# Work Assignment — U05: update-project-for-change.sh

## Overview
- **Unit:** U05
- **Goal:** Implement project aggregation update script for CHG workstreams
- **Dependencies:** U01 (✅ complete)

## Scope
- Create `update-project-for-change.sh` script
- Create or update "## Incremental Changes" section in project-progress.md
- Add/update table entry for change ID with progress link

## Interface Contract (from Section 2.5)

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

### Arguments
| Arg | Required | Description |
|-----|----------|-------------|
| `--change-id` | Yes | CHG-YYYYMMDD-<slug> format |
| `--log-root` | Yes | Absolute path to change log folder |
| `--status` | Yes | Workstream status |
| `--done` | Yes | Number of completed UoWs |
| `--total` | Yes | Total number of UoWs |
| `--project-path` | No | Path to project-progress.md (default: `./project-progress.md`) |
| `--dry-run` | No | Show what would change without writing |

### Exit Codes
- `0` — Success (or graceful skip if project-progress.md not found)
- `1` — Missing required argument

## Files to Read
- `{log_root}/progress/scripts/_common.sh`
- `project-progress.md` (at runtime, optional)

## Files to Create
- `{log_root}/progress/scripts/update-project-for-change.sh`

## Acceptance Criteria
- [ ] Locates project-progress.md (or skips gracefully with warning if not found, exit 0)
- [ ] Creates "## Incremental Changes" section if not present
- [ ] Adds or updates entry for change ID in table format
- [ ] Links to progress file
- [ ] Does NOT modify W* workstream entries
- [ ] Does NOT delete existing content
- [ ] `--dry-run` shows changes without writing

## Test Plan
1. `--change-id CHG-... --log-root $LOG_ROOT --status in_progress --done 2 --total 5 --project-path ./project-progress.md --dry-run` → shows addition
2. `--project-path ./new-project-progress.md` (section missing) → section created
3. `--project-path ./nonexistent.md` → warning, exit 0

## Estimates
- est_impl_tokens: 5000
- max_changes: files=1, loc=130

## Deliverables
- Script: `{log_root}/progress/scripts/update-project-for-change.sh`
- SE Log: `{log_root}/se/logs/SE-Log-U05.md`
- Test Results: `{log_root}/se/test-results-U05.txt`
