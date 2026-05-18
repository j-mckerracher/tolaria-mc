---
_organized: true
tags: [code-review, unit-of-work, track-a]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
unit_id: "U04"
created: "2026-01-26"
reviewer: "Code Review Agent"
verdict: "approved"
type: "Work Note"
---

# Code Review — U04: complete-change.sh

## Review Summary

| Field | Value |
|-------|-------|
| **Unit ID** | U04 |
| **Script** | complete-change.sh |
| **Verdict** | ✅ **APPROVED** |
| **Lines Reviewed** | ~240 |
| **Issues Found** | 0 critical, 0 major, 0 minor |

## Files Reviewed

- `{log_root}/progress/scripts/complete-change.sh`

## Review Checklist

### Code Quality

| Criterion | Status | Notes |
|-----------|--------|-------|
| POSIX compatibility | ✅ | Uses `#!/bin/sh`, portable syntax |
| Error handling | ✅ | All error paths have clear messages and correct exit codes |
| Argument validation | ✅ | Required args checked, format validated |
| Consistent style | ✅ | Matches existing scripts in the project |

### Functionality

| Criterion | Status | Notes |
|-----------|--------|-------|
| Sources _common.sh | ✅ | Uses relative path from script dir |
| UoW counting logic | ✅ | Correctly uses `### U[0-9]+` pattern |
| State extraction | ✅ | Parses `- **State:**` lines accurately |
| Completion blocking | ✅ | Exits with code 3 when incomplete UoWs |
| Force mode | ✅ | Allows completion with warning logged |
| Status update | ✅ | Sets status: "done" in frontmatter |
| Percent update | ✅ | Sets completion.percent: 100 |
| History append | ✅ | Appends timestamped completion entry |
| Blocker handling | ✅ | Marks active blockers as resolved |
| Backup creation | ✅ | Uses backup_file() from _common.sh |
| Dry-run mode | ✅ | Shows changes without writing |
| Execution logging | ✅ | Logs to script-execution.log.md |

### Security & Safety

| Criterion | Status | Notes |
|-----------|--------|-------|
| No secrets/PII | ✅ | No sensitive data handling |
| Atomic writes | ✅ | Uses temp file + mv pattern |
| Backup before modify | ✅ | Always creates backup first |
| Input validation | ✅ | Change ID format validated |

### Exit Codes

| Code | Implementation | Correct |
|------|----------------|---------|
| 0 | Success | ✅ |
| 1 | Missing required argument | ✅ |
| 2 | Progress file not found | ✅ |
| 3 | Not all UoWs done (no --force) | ✅ |

## Code Walkthrough

### Structure

1. **Header & Sourcing** (lines 1-17)
   - Proper shebang and documentation
   - Sources _common.sh using portable path resolution

2. **Usage Function** (lines 22-38)
   - Clear help text with all arguments documented
   - Exit codes documented

3. **Argument Parsing** (lines 44-57)
   - Uses parse_args() from _common.sh
   - Extracts all required and optional args

4. **Validation** (lines 59-78)
   - Required argument checks with helpful messages
   - Change ID format validation
   - Progress file existence check

5. **UoW Analysis** (lines 83-109)
   - Counts total UoWs using grep
   - Iterates through file to extract states
   - Builds list of incomplete UoWs

6. **Completion Check** (lines 111-123)
   - Normal mode: fails if incomplete
   - Force mode: warns but continues

7. **Dry-Run Mode** (lines 128-144)
   - Shows all planned changes
   - Logs execution and exits

8. **Backup Creation** (lines 149-156)
   - Creates backup via _common.sh function
   - Fails early if backup fails

9. **Updates** (lines 161-214)
   - Uses sed with macOS fallbacks
   - Updates frontmatter and summary
   - Appends to status history
   - Handles blocker resolution

10. **Logging & Exit** (lines 219-232)
    - Logs execution with details
    - Prints success summary

### Pattern Matching

The script uses these patterns:
- `^### U[0-9]+` — UoW headers
- `^- \*\*State:\*\*` — State lines within UoWs
- `^## Blockers` — Blockers section

All patterns are appropriate for the IDS-A-04 progress file schema.

### macOS Compatibility

The script includes proper sed fallbacks:
```sh
sed -i.bak '...' "$FILE" 2>/dev/null || \
    sed -i '' '...' "$FILE"
```

This handles both GNU sed and BSD sed (macOS).

## Issues Found

**None.** The implementation correctly satisfies all acceptance criteria.

## Recommendations

No changes required. The script is well-structured, properly documented, and follows all project conventions.

## Verdict

✅ **APPROVED** — Ready for integration testing.

---

**Review Completed:** 2026-01-26T21:48:00Z
**Reviewer:** Code Review Agent
