---
_organized: true
tags: [assignment, incremental, track-a]
unit_id: "U03"
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
assigned: "2026-01-26"
status: "assigned"
type: "Work Note"
---

# Work Assignment — U03: mark-change-blocked.sh

## Overview
- **Unit:** U03
- **Goal:** Implement blocker recording script for workstream-level or unit-level blockers
- **Dependencies:** U01 (✅ complete)

## Scope
- Create `mark-change-blocked.sh` script
- Support workstream-level blockers (no --unit) and unit-level blockers (with --unit)
- Append to "## Blockers" section; update "## Status History"

## Interface Contract (from Section 2.3)

```bash
./progress/scripts/mark-change-blocked.sh \
  --change-id <CHANGE_ID> \
  --log-root <LOG_ROOT> \
  --blocker <DESCRIPTION> \
  --resolution <RESOLUTION_REQUIRED> \
  [--unit <UNIT_ID>] \
  [--dry-run]
```

### Arguments
| Arg | Required | Description |
|-----|----------|-------------|
| `--change-id` | Yes | CHG-YYYYMMDD-<slug> format |
| `--log-root` | Yes | Absolute path to change log folder |
| `--blocker` | Yes | Description of the blocker |
| `--resolution` | Yes | What is required to resolve |
| `--unit` | No | Unit ID (omit for workstream-level blocker) |
| `--dry-run` | No | Show what would change without writing |

### Exit Codes
- `0` — Success
- `1` — Missing required argument
- `2` — Progress file not found
- `3` — Unit ID not found (if --unit provided)

## Files to Read
- `{log_root}/progress/scripts/_common.sh`
- `{log_root}/progress/{CHANGE-ID}-progress.md` (at runtime)

## Files to Create
- `{log_root}/progress/scripts/mark-change-blocked.sh`

## Acceptance Criteria
- [ ] Locates progress file at correct path
- [ ] If `--unit` provided: updates UoW state to `blocked`, adds to UoW history
- [ ] If `--unit` omitted: adds workstream-level blocker entry
- [ ] Adds entry to "## Blockers" section with timestamp
- [ ] Appends to "## Status History" section
- [ ] Updates `updated:` field in frontmatter
- [ ] Does NOT overwrite existing blockers (appends)
- [ ] Creates backup before modifying
- [ ] `--dry-run` shows changes without writing

## Test Plan
1. `--change-id CHG-... --log-root $LOG_ROOT --blocker "Waiting for API" --resolution "API team deploy" --dry-run` → workstream blocker shown
2. `--unit U02 --blocker "PrimeNG issue" --resolution "Research"` → UoW blocked + blocker entry
3. Run twice → second blocker appended, not overwritten

## Estimates
- est_impl_tokens: 6000
- max_changes: files=1, loc=150

## Deliverables
- Script: `{log_root}/progress/scripts/mark-change-blocked.sh`
- SE Log: `{log_root}/se/logs/SE-Log-U03.md`
- Test Results: `{log_root}/se/test-results-U03.txt`
