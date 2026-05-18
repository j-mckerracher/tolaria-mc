---
_organized: true
assignment_id: "ASSIGN-U01"
unit_id: "U01"
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
created: "2026-01-26T00:00:00Z"
status: "ready"
type: "Work Note"
---

# Assignment — U01: Common Utilities + init-change.sh

## Context

This change implements parallel CHG progress scripts for the Incremental Design System (Track A) to enable automated progress tracking for CHG-* workstreams without modifying existing W* scripts. This is the foundation unit (U01) that establishes shared utility functions and the progress file initialization script. All subsequent units (U02-U05) depend on the common utilities created in this unit.

## Goal

Establish shared utility functions and implement progress file initialization script.

## Scope

- Create `_common.sh` with shared utilities: `parse_args()`, `log_execution()`, `validate_change_id()`, `get_timestamp()`, `backup_file()`
- Create `init-change.sh` for progress file initialization
- Create backup directory structure with `.gitkeep` marker

## Dependencies

**None** — This is the foundation unit. All other units (U02-U05) depend on this unit.

## Files to Read (Before Implementation)

- `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/CHG-progress-scripts-implementation-plan.md` (Section 2.1 contract, Section 5 U01 details, Appendix A)
- `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/CHG-progress-script-compatibility-spec.md` (Section 6.1 acceptance criteria, Section 7.2 interface spec)

## Files to Create/Modify

1. **Create** `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/scripts/_common.sh`
   - Shared utility library for all CHG progress scripts
   - Functions: `parse_args()`, `log_execution()`, `validate_change_id()`, `get_timestamp()`, `backup_file()`
   - POSIX-compatible shell syntax

2. **Create** `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/scripts/init-change.sh`
   - Progress file initialization script
   - Arguments: `--change-id`, `--log-root`, `[--is-hotfix]`, `[--title]`, `[--dry-run]`
   - Creates progress file with correct YAML frontmatter per IDS-A-04 schema
   - Exit codes: 0=success, 1=missing arg, 2=invalid format, 3=log root missing, 4=already exists

3. **Create** `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/.backup/.gitkeep`
   - Marker file to ensure backup directory exists in git

## Acceptance Criteria

- [ ] `_common.sh` provides: `parse_args()`, `log_execution()`, `validate_change_id()`, `get_timestamp()`, `backup_file()`
- [ ] `init-change.sh` creates progress file with correct YAML frontmatter
- [ ] `init-change.sh` is idempotent (second run skips with message, exit 4)
- [ ] `init-change.sh` validates change ID format (CHG-YYYYMMDD-<slug>)
- [ ] `init-change.sh` fails gracefully if log_root missing (exit 3)
- [ ] `--dry-run` shows what would be created without writing
- [ ] Script appends execution log to `{log_root}/meta/script-execution.log.md`

## Test Plan

### Manual Tests

```bash
# Test 1: Dry run shows output without creating file
./progress/scripts/init-change.sh \
  --change-id CHG-20260126-test \
  --log-root /Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips \
  --dry-run
# Expected: Shows what would be created, no file written

# Test 2: Idempotent - skip when file already exists
./progress/scripts/init-change.sh \
  --change-id CHG-20260126-person-id-hyperlink-tooltips \
  --log-root /Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips
# Expected: Exits with code 4, message "Progress file already exists"

# Test 3: Invalid change ID format
./progress/scripts/init-change.sh \
  --change-id W1 \
  --log-root /Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips
# Expected: Error exit 2 with format hint

# Test 4: Missing log root directory
./progress/scripts/init-change.sh \
  --change-id CHG-20260126-test \
  --log-root /nonexistent
# Expected: Error exit 3 with message about missing log root
```

## Implementation Notes

### Common Utilities (`_common.sh`)

1. **`parse_args()`** - Parse command-line arguments using getopt-style pattern
2. **`validate_change_id()`** - Verify format matches `CHG-YYYYMMDD-<slug>` pattern
3. **`get_timestamp()`** - Generate ISO-8601 timestamp (use `date -u +"%Y-%m-%dT%H:%M:%SZ"`)
4. **`backup_file()`** - Create timestamped backup before modifying files
5. **`log_execution()`** - Append execution log entry to `{log_root}/meta/script-execution.log.md`

### YAML Frontmatter Template

Per IDS-A-04 schema and Section 3.1 of implementation plan:

```yaml
---
tags: [progress, incremental]
change_id: "<CHANGE_ID>"
workstream_id: "<CHANGE_ID>"  # Always equals change_id
is_hotfix: true|false
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
log_root: "<LOG_ROOT>"
planning_folder: "<LOG_ROOT>/planning/"
links:
  intent: "[[planning/00-change-intent]]"
  triage: "[[planning/01-triage]]"
  impact: "[[planning/02-impact-analysis]]"
  micro_plan: "[[planning/03-incremental-micro-plan]]"
  decomposition: "[[planning/04-work-decomposer-output]]"
status: "pending"
completion:
  total_uows: 0
  done_uows: 0
  percent: 0
---
```

### Exit Code Strategy

- **0** — Success (file created or dry-run successful)
- **1** — Missing required argument (show usage)
- **2** — Invalid change ID format (show format hint)
- **3** — Log root directory doesn't exist
- **4** — Progress file already exists (idempotent skip)

### Dry Run Behavior

When `--dry-run` is provided:
- Print what would be created
- Show file paths and content preview
- Do NOT write any files
- Exit with code 0

## Constraints

- **Maximum files:** 3
- **Maximum LOC:** 200
- **POSIX-compatible shell required** (bash or sh)
- Use portable commands: `sed`, `date`, `mkdir`, `cp`, `mv`
- No external dependencies beyond standard Unix utilities

## Expected Outputs

1. `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/scripts/_common.sh`
2. `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/scripts/init-change.sh`
3. `/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/.backup/.gitkeep`
