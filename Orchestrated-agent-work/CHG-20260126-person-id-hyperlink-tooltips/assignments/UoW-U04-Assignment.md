---
_organized: true
tags: [assignment, unit-of-work, track-a]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
unit_id: "U04"
created: "2026-01-26"
assigned_to: "SE-Agent"
status: "assigned"
type: "Work Note"
---

# UoW Assignment — U04: complete-change.sh

## Unit Overview

| Field | Value |
|-------|-------|
| **Unit ID** | U04 |
| **Title** | complete-change.sh |
| **Goal** | Implement workstream completion script that validates all UoWs are done |
| **Dependencies** | U01 (Common Utilities) — ✅ Complete |
| **Estimated Tokens** | 5000 |
| **Max Changes** | files=1, loc=120 |

## Scope

### Files to Create
- `{log_root}/progress/scripts/complete-change.sh` (new)

### Files to Read
- `{log_root}/progress/scripts/_common.sh` — Shared utilities
- `{log_root}/progress/{CHANGE-ID}-progress.md` — Target for updates (at runtime)

## Interface Contract (from Section 2.4)

```bash
./progress/scripts/complete-change.sh \
  --change-id <CHANGE_ID> \
  --log-root <LOG_ROOT> \
  [--force] \
  [--dry-run]
```

### Arguments

| Arg | Required | Description |
|-----|----------|-------------|
| `--change-id` | Yes | CHG-YYYYMMDD-<slug> format |
| `--log-root` | Yes | Absolute path to change log folder |
| `--force` | No | Complete even if UoWs not all done (with warning) |
| `--dry-run` | No | Show what would change without writing |

### Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | Missing required argument |
| 2 | Progress file not found |
| 3 | Not all UoWs are done (and --force not provided) |

## Acceptance Criteria

- [ ] Locates progress file at correct path
- [ ] Counts UoWs and verifies all have state `done`
- [ ] If any UoW not done: exits with error listing incomplete UoWs (exit 3)
- [ ] `--force` allows completion with warning
- [ ] Sets frontmatter `status:` to `done`
- [ ] Sets `completion.percent:` to 100
- [ ] Appends to Status History: `<timestamp> — Workstream completed`
- [ ] Clears active blockers or marks as resolved
- [ ] Updates `updated:` field
- [ ] Creates backup before modifying
- [ ] `--dry-run` shows changes without writing

## Test Plan

```bash
# Test 1: Complete when all done (dry-run)
./progress/scripts/complete-change.sh --change-id CHG-20260126-test --log-root /path --dry-run

# Test 2: Fail when not all done
./progress/scripts/complete-change.sh --change-id CHG-20260126-test --log-root /path

# Test 3: Force complete (dry-run)
./progress/scripts/complete-change.sh --change-id CHG-20260126-test --log-root /path --force --dry-run

# Test 4: Missing required arg
./progress/scripts/complete-change.sh --log-root /path

# Test 5: Progress file not found
./progress/scripts/complete-change.sh --change-id CHG-20260126-nonexistent --log-root /path
```

## Traceability

- **Source Plan:** Section 2.4 (complete-change.sh interface)
- **Decomposition:** Unit U04 from 04-work-decomposer-output.md
- **Compatibility Spec:** CHG-progress-script-compatibility-spec.md

## Artifacts to Produce

| Artifact | Path |
|----------|------|
| Implementation | `{log_root}/progress/scripts/complete-change.sh` |
| SE Log | `{log_root}/se/logs/SE-Log-U04.md` |
| Test Results | `{log_root}/se/test-results-U04.txt` |
| Review | `{log_root}/reviews/Review-U04.md` |
| Integration Tests | `{log_root}/integration-tests/UoW-U04-Integration-Tests.md` |
| QA Report | `{log_root}/qa/QA-Report-U04.md` |

---

**Assignment Date:** 2026-01-26T21:40:00Z
**Assigner:** Work Assigner Agent
