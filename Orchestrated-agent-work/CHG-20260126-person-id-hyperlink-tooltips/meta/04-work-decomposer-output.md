---
_organized: true
tags: [incremental, planning, work-decomposition, track-a]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
workstream_id: "CHG-20260126-person-id-hyperlink-tooltips"
created: "2026-01-26"
source_plan: "[[/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/CHG-progress-scripts-implementation-plan]]"
source_spec: "[[/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/CHG-progress-script-compatibility-spec]]"
status: "ready_for_assignment"
log_root: "/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips"
type: "Work Note"
---

# Work Decomposition — CHG Progress Scripts (Option B)

## Overview
- **Change ID / Workstream:** CHG-20260126-person-id-hyperlink-tooltips
- **Goal:** Implement parallel CHG progress scripts without modifying W* scripts.
- **Constraints:** ≤5 files / ≤400 LOC / ≤10 steps per UoW; no CI/CD automation changes.

## Units

### Unit U01: Common Utilities + init-change.sh

- **Goal:** Establish shared utility functions and implement progress file initialization script.
- **Scope:**
  - Create `_common.sh` with shared utilities: `parse_args()`, `log_execution()`, `validate_change_id()`, `get_timestamp()`, `backup_file()`
  - Create `init-change.sh` for progress file initialization
  - Create backup directory structure with `.gitkeep` marker
- **Traceability:**
  - Source plan sections: ["Section 2.1 init-change.sh", "Section 5 U01", "Appendix A"]
  - Notes: Foundation unit—all other scripts depend on `_common.sh`
- **Dependencies:** []
- **Inputs required:**
  - Implementation plan contract (Section 2.1)
  - Compatibility spec (Section 6.1 acceptance criteria)
- **Files to read:**
  - `{log_root}/progress/CHG-progress-scripts-implementation-plan.md`
  - `{log_root}/progress/CHG-progress-script-compatibility-spec.md`
- **Files to edit or create:**
  - `{log_root}/progress/scripts/_common.sh` (new)
  - `{log_root}/progress/scripts/init-change.sh` (new)
  - `{log_root}/progress/.backup/.gitkeep` (new, directory marker)
- **Acceptance criteria:**
  - [ ] `_common.sh` provides: `parse_args()`, `log_execution()`, `validate_change_id()`, `get_timestamp()`, `backup_file()`
  - [ ] `init-change.sh` creates progress file with correct YAML frontmatter
  - [ ] `init-change.sh` is idempotent (second run skips with message, exit 4)
  - [ ] `init-change.sh` validates change ID format (CHG-YYYYMMDD-<slug>)
  - [ ] `init-change.sh` fails gracefully if log_root missing (exit 3)
  - [ ] `--dry-run` shows what would be created without writing
  - [ ] Script appends execution log to `{log_root}/meta/script-execution.log.md`
- **Test plan:**
  - Unit: Run with `--dry-run` and verify no file created; run normally and verify file structure
  - Manual:
    1. `./progress/scripts/init-change.sh --change-id CHG-20260126-test --log-root /path --dry-run` → shows output, no file
    2. `./progress/scripts/init-change.sh --change-id CHG-20260126-person-id-hyperlink-tooltips --log-root $LOG_ROOT` → skips (file exists)
    3. `./progress/scripts/init-change.sh --change-id W1 --log-root /path` → error exit 2
    4. `./progress/scripts/init-change.sh --change-id CHG-20260126-test --log-root /nonexistent` → error exit 3
- **Risks/assumptions:**
  - POSIX-compatible shell assumed (bash or sh)
  - `sed`, `date`, `mkdir`, `cp` utilities available
- **Estimates:**
  - est_impl_tokens: 8000
  - max_changes: files=3, loc=200

---

### Unit U02: update-change-status.sh

- **Goal:** Implement UoW status update script that modifies progress file state and history.
- **Scope:**
  - Create `update-change-status.sh` script
  - Implement UoW section finding by `### U{NN}` pattern
  - Update `- **State:**` line and append history entry
  - Recalculate `completion.done_uows` and `completion.percent` when status → done
- **Traceability:**
  - Source plan sections: ["Section 2.2 update-change-status.sh", "Section 5 U02"]
  - Notes: Depends on `_common.sh` from U01
- **Dependencies:** [U01]
- **Inputs required:**
  - `_common.sh` utilities from U01
  - Implementation plan Section 2.2 contract
- **Files to read:**
  - `{log_root}/progress/scripts/_common.sh`
  - `{log_root}/progress/{CHANGE-ID}-progress.md` (at runtime)
- **Files to edit or create:**
  - `{log_root}/progress/scripts/update-change-status.sh` (new)
- **Acceptance criteria:**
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
- **Test plan:**
  - Unit: Use test progress file; verify state line and history updated
  - Manual:
    1. `--change-id CHG-... --unit U01 --status assigned --log-root $LOG_ROOT --note "Assigned" --dry-run` → shows diff
    2. `--unit U01 --status invalid` → error with valid options
    3. `--unit U99 --status assigned` → error listing available units
    4. `--change-id CHG-nonexistent` → error exit 2
- **Risks/assumptions:**
  - YAML frontmatter parsing uses simple sed/awk (may break on complex YAML)
  - UoW section format assumed consistent with IDS-A-04 schema
- **Estimates:**
  - est_impl_tokens: 7000
  - max_changes: files=1, loc=180

---

### Unit U03: mark-change-blocked.sh

- **Goal:** Implement blocker recording script for workstream-level or unit-level blockers.
- **Scope:**
  - Create `mark-change-blocked.sh` script
  - Support workstream-level blockers (no --unit) and unit-level blockers (with --unit)
  - Append to "## Blockers" section; update "## Status History"
- **Traceability:**
  - Source plan sections: ["Section 2.3 mark-change-blocked.sh", "Section 5 U03"]
  - Notes: Depends on `_common.sh` from U01
- **Dependencies:** [U01]
- **Inputs required:**
  - `_common.sh` utilities from U01
  - Implementation plan Section 2.3 contract
- **Files to read:**
  - `{log_root}/progress/scripts/_common.sh`
  - `{log_root}/progress/{CHANGE-ID}-progress.md` (at runtime)
- **Files to edit or create:**
  - `{log_root}/progress/scripts/mark-change-blocked.sh` (new)
- **Acceptance criteria:**
  - [ ] Locates progress file at correct path
  - [ ] If `--unit` provided: updates UoW state to `blocked`, adds to UoW history
  - [ ] If `--unit` omitted: adds workstream-level blocker entry
  - [ ] Adds entry to "## Blockers" section with timestamp
  - [ ] Appends to "## Status History" section
  - [ ] Updates `updated:` field in frontmatter
  - [ ] Does NOT overwrite existing blockers (appends)
  - [ ] Creates backup before modifying
  - [ ] `--dry-run` shows changes without writing
- **Test plan:**
  - Unit: Add blocker and verify "## Blockers" section updated
  - Manual:
    1. `--change-id CHG-... --log-root $LOG_ROOT --blocker "Waiting for API" --resolution "API team deploy" --dry-run` → workstream blocker shown
    2. `--unit U02 --blocker "PrimeNG issue" --resolution "Research"` → UoW blocked + blocker entry
    3. Run twice → second blocker appended, not overwritten
- **Risks/assumptions:**
  - "## Blockers" section assumed to exist in progress file (IDS-A-04 creates it)
- **Estimates:**
  - est_impl_tokens: 6000
  - max_changes: files=1, loc=150

---

### Unit U04: complete-change.sh

- **Goal:** Implement workstream completion script that validates all UoWs are done.
- **Scope:**
  - Create `complete-change.sh` script
  - Count UoWs and verify all have state `done`
  - Support `--force` flag for partial completion with warning
  - Set status to `done`, completion to 100%
- **Traceability:**
  - Source plan sections: ["Section 2.4 complete-change.sh", "Section 5 U04"]
  - Notes: Depends on `_common.sh` from U01
- **Dependencies:** [U01]
- **Inputs required:**
  - `_common.sh` utilities from U01
  - Implementation plan Section 2.4 contract
- **Files to read:**
  - `{log_root}/progress/scripts/_common.sh`
  - `{log_root}/progress/{CHANGE-ID}-progress.md` (at runtime)
- **Files to edit or create:**
  - `{log_root}/progress/scripts/complete-change.sh` (new)
- **Acceptance criteria:**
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
- **Test plan:**
  - Unit: Mock progress file with all done → verify completion; with some not done → verify error
  - Manual:
    1. `--change-id CHG-... --log-root $LOG_ROOT --dry-run` (all done) → shows completion changes
    2. `--change-id CHG-...` (some not done) → error with incomplete list
    3. `--force` (some not done) → completes with warning
- **Risks/assumptions:**
  - UoW counting relies on `### U{NN}` pattern matching
- **Estimates:**
  - est_impl_tokens: 5000
  - max_changes: files=1, loc=120

---

### Unit U05: update-project-for-change.sh

- **Goal:** Implement project aggregation update script for CHG workstreams.
- **Scope:**
  - Create `update-project-for-change.sh` script
  - Create or update "## Incremental Changes" section in project-progress.md
  - Add/update table entry for change ID with progress link
- **Traceability:**
  - Source plan sections: ["Section 2.5 update-project-for-change.sh", "Section 5 U05", "Section 3.2"]
  - Notes: Gracefully handles missing project-progress.md
- **Dependencies:** [U01]
- **Inputs required:**
  - `_common.sh` utilities from U01
  - Implementation plan Section 2.5 contract
- **Files to read:**
  - `{log_root}/progress/scripts/_common.sh`
  - `project-progress.md` (at runtime, optional)
- **Files to edit or create:**
  - `{log_root}/progress/scripts/update-project-for-change.sh` (new)
- **Acceptance criteria:**
  - [ ] Locates project-progress.md (or skips gracefully with warning if not found, exit 0)
  - [ ] Creates "## Incremental Changes" section if not present
  - [ ] Adds or updates entry for change ID in table format
  - [ ] Links to progress file
  - [ ] Does NOT modify W* workstream entries
  - [ ] Does NOT delete existing content
  - [ ] `--dry-run` shows changes without writing
- **Test plan:**
  - Unit: Create test project-progress.md; verify section and table updated
  - Manual:
    1. `--change-id CHG-... --log-root $LOG_ROOT --status in_progress --done 2 --total 5 --project-path ./project-progress.md --dry-run` → shows addition
    2. `--project-path ./new-project-progress.md` (section missing) → section created
    3. `--project-path ./nonexistent.md` → warning, exit 0
- **Risks/assumptions:**
  - Table format assumed: `| Change ID | Status | Progress | Link |`
  - Assumes project-progress.md uses standard markdown
- **Estimates:**
  - est_impl_tokens: 5000
  - max_changes: files=1, loc=130

---

## Dependency Graph (DAG)

```
U01 (Common Utilities + init-change.sh)
 │
 ├──▶ U02 (update-change-status.sh)
 │
 ├──▶ U03 (mark-change-blocked.sh)
 │
 ├──▶ U04 (complete-change.sh)
 │
 └──▶ U05 (update-project-for-change.sh)
```

**Execution Order:** U01 must complete first. U02-U05 can execute in parallel after U01.

## Open Questions

(none — implementation plan is complete and unambiguous)

---

> [!tip] Persistence
> Save this note to: `{planning_root}/04-work-decomposer-output.md`
> Copy to: `{log_root}/meta/04-work-decomposer-output.md`
