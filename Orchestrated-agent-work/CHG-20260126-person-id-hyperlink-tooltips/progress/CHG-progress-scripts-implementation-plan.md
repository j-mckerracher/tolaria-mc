---
_organized: true
tags: [progress, incremental, plan, option-b, track-a]
created: "2026-01-26"
status: "draft"
source_spec: "[[/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/CHG-progress-script-compatibility-spec]]"
log_root: "/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips"
type: "Work Note"
---

# CHG Progress Scripts — Implementation Plan (Option B)

## 1. Scope

### 1.1 Option B Restated

This plan implements **Option B: Parallel CHG Scripts**:
- Create new shell scripts specifically for CHG workstreams
- Leave existing W* scripts completely untouched (no W* scripts exist yet anyway)
- Scripts reside at `{log_root}/progress/scripts/`
- Incremental orchestration prompts will call CHG scripts directly

### 1.2 In Scope

- Add CHG-only scripts:
  - `init-change.sh` — Initialize progress file for a change
  - `update-change-status.sh` — Update a UoW's status
  - `mark-change-blocked.sh` — Record blockers
  - `complete-change.sh` — Mark workstream as done
  - `update-project-for-change.sh` — Update project-progress aggregation
- Create backup directory structure: `{log_root}/progress/.backup/`
- Add script execution logging to `{log_root}/meta/script-execution.log.md`
- Ensure all scripts support `--dry-run` mode

### 1.3 Out of Scope

- Modifying existing W* scripts (none exist, and if created, remain separate)
- Refactoring orchestration prompts (handled by IDS-A-07)
- Creating project-progress.md (handled by project-level tooling)
- Implementing greenfield W* scripts
- Automated test harness (manual verification defined instead)

---

## 2. Script Interfaces (Contract)

### 2.1 init-change.sh

**Location:** `{log_root}/progress/scripts/init-change.sh`

**Purpose:** Create initial progress file for a CHG workstream (if IDS-A-04 hasn't already created it).

**Usage:**
```bash
./progress/scripts/init-change.sh \
  --change-id <CHANGE_ID> \
  --log-root <LOG_ROOT> \
  [--is-hotfix] \
  [--title <TITLE>] \
  [--dry-run]
```

**Arguments:**
| Arg | Required | Description |
|-----|----------|-------------|
| `--change-id` | Yes | CHG-YYYYMMDD-<slug> format |
| `--log-root` | Yes | Absolute path to change log folder |
| `--is-hotfix` | No | Flag indicating hotfix (default: false) |
| `--title` | No | Human-readable title for summary |
| `--dry-run` | No | Show what would happen without writing |

**Files Touched:**
- Creates: `{log_root}/progress/{CHANGE-ID}-progress.md`
- Appends: `{log_root}/meta/script-execution.log.md`

**Exit Codes:**
- `0` — Success
- `1` — Missing required argument
- `2` — Invalid change ID format
- `3` — Log root directory doesn't exist
- `4` — Progress file already exists (skip, not error)

---

### 2.2 update-change-status.sh

**Location:** `{log_root}/progress/scripts/update-change-status.sh`

**Purpose:** Update a Unit of Work's status within a CHG progress file.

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

---

### 2.3 mark-change-blocked.sh

**Location:** `{log_root}/progress/scripts/mark-change-blocked.sh`

**Purpose:** Record a blocker for a CHG workstream or specific UoW.

**Usage:**
```bash
./progress/scripts/mark-change-blocked.sh \
  --change-id <CHANGE_ID> \
  --log-root <LOG_ROOT> \
  --blocker <DESCRIPTION> \
  --resolution <RESOLUTION_REQUIRED> \
  [--unit <UNIT_ID>] \
  [--dry-run]
```

**Arguments:**
| Arg | Required | Description |
|-----|----------|-------------|
| `--change-id` | Yes | CHG-YYYYMMDD-<slug> format |
| `--log-root` | Yes | Absolute path to change log folder |
| `--blocker` | Yes | Description of the blocker |
| `--resolution` | Yes | What is required to resolve |
| `--unit` | No | Unit ID (omit for workstream-level blocker) |
| `--dry-run` | No | Show what would change without writing |

**Files Touched:**
- Updates: `{log_root}/progress/{CHANGE-ID}-progress.md`
- Creates: `{log_root}/progress/.backup/{CHANGE-ID}-progress.{timestamp}.md`
- Appends: `{log_root}/meta/script-execution.log.md`

**Exit Codes:**
- `0` — Success
- `1` — Missing required argument
- `2` — Progress file not found
- `3` — Unit ID not found (if --unit provided)

---

### 2.4 complete-change.sh

**Location:** `{log_root}/progress/scripts/complete-change.sh`

**Purpose:** Mark a CHG workstream as complete.

**Usage:**
```bash
./progress/scripts/complete-change.sh \
  --change-id <CHANGE_ID> \
  --log-root <LOG_ROOT> \
  [--force] \
  [--dry-run]
```

**Arguments:**
| Arg | Required | Description |
|-----|----------|-------------|
| `--change-id` | Yes | CHG-YYYYMMDD-<slug> format |
| `--log-root` | Yes | Absolute path to change log folder |
| `--force` | No | Complete even if UoWs not all done (with warning) |
| `--dry-run` | No | Show what would change without writing |

**Files Touched:**
- Updates: `{log_root}/progress/{CHANGE-ID}-progress.md`
- Creates: `{log_root}/progress/.backup/{CHANGE-ID}-progress.{timestamp}.md`
- Appends: `{log_root}/meta/script-execution.log.md`

**Exit Codes:**
- `0` — Success
- `1` — Missing required argument
- `2` — Progress file not found
- `3` — Not all UoWs are done (and --force not provided)

---

### 2.5 update-project-for-change.sh

**Location:** `{log_root}/progress/scripts/update-project-for-change.sh`

**Purpose:** Update project-level aggregation file for a CHG workstream.

**Usage:**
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

**Arguments:**
| Arg | Required | Description |
|-----|----------|-------------|
| `--change-id` | Yes | CHG-YYYYMMDD-<slug> format |
| `--log-root` | Yes | Absolute path to change log folder |
| `--status` | Yes | Workstream status |
| `--done` | Yes | Number of completed UoWs |
| `--total` | Yes | Total number of UoWs |
| `--project-path` | No | Path to project-progress.md (default: `./project-progress.md`) |
| `--dry-run` | No | Show what would change without writing |

**Files Touched:**
- Updates: `project-progress.md` (at specified or default path)
- Appends: `{log_root}/meta/script-execution.log.md`

**Exit Codes:**
- `0` — Success (or graceful skip if project-progress.md not found)
- `1` — Missing required argument

---

## 3. File Formats

### 3.1 CHG Progress File Format

Location: `{log_root}/progress/{CHANGE-ID}-progress.md`

Aligns to IDS-A-04 schema:

```yaml
---
tags: [progress, incremental]
change_id: "CHG-YYYYMMDD-<slug>"
workstream_id: "CHG-YYYYMMDD-<slug>"  # Always equals change_id
is_hotfix: true|false
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
log_root: "/absolute/path/to/change/folder"
planning_folder: "/absolute/path/to/planning/"
links:
  intent: "[[planning/00-change-intent]]"
  triage: "[[planning/01-triage]]"
  impact: "[[planning/02-impact-analysis]]"
  micro_plan: "[[planning/03-incremental-micro-plan]]"
  decomposition: "[[planning/04-work-decomposer-output]]"
status: "pending|ready_for_assignment|in_progress|blocked|done"
completion:
  total_uows: 0
  done_uows: 0
  percent: 0
---

# Progress — CHG-YYYYMMDD-<slug>

## Summary
...

## Units of Work-History
### U01 — <Title>
- **State:** pending
- **Dependencies:** ...
- **History:**
  - YYYY-MM-DDTHH:MM:SSZ — initialized as pending

## Blockers
(none or list)

## Status History (Workstream-Level)
- YYYY-MM-DDTHH:MM:SSZ — Progress file created
```

### 3.2 Project Progress Update Rules

If `project-progress.md` exists:
1. Locate or create "## Incremental Changes" section
2. Add/update entry for the change ID
3. DO NOT modify existing W* workstream entries
4. DO NOT delete existing content

Entry format:
```markdown
## Incremental Changes

| Change ID | Status | Progress | Link |
|-----------|--------|----------|------|
| CHG-20260126-person-id-hyperlink-tooltips | in_progress | 2/5 (40%) | [[{log_root}/progress/CHG-...-progress]] |
```

---

## 4. Work Breakdown (Constrained)

| # | Task | Description |
|---|------|-------------|
| 1 | Create backup directory structure | `{log_root}/progress/.backup/` |
| 2 | Implement common utilities | Arg parsing, validation, logging functions |
| 3 | Implement `init-change.sh` | Progress file creation |
| 4 | Implement `update-change-status.sh` | UoW status updates |
| 5 | Implement `mark-change-blocked.sh` | Blocker recording |
| 6 | Implement `complete-change.sh` | Workstream completion |
| 7 | Implement `update-project-for-change.sh` | Project aggregation |
| 8 | Manual verification | Run test plan |
| 9 | Documentation | Update README if needed |

---

## 5. Proposed Units of Work (UoWs)

### U01 — Common Utilities + init-change.sh

**Goal:** Establish shared utility functions and implement progress file initialization.

**Files (3):**
- `{log_root}/progress/scripts/_common.sh` (new)
- `{log_root}/progress/scripts/init-change.sh` (new)
- `{log_root}/progress/.backup/.gitkeep` (new, directory marker)

**Estimated LOC:** ~200

**Acceptance Criteria:**
- [ ] `_common.sh` provides: `parse_args()`, `log_execution()`, `validate_change_id()`, `get_timestamp()`, `backup_file()`
- [ ] `init-change.sh` creates progress file with correct YAML frontmatter
- [ ] `init-change.sh` is idempotent (second run skips with message)
- [ ] `init-change.sh` validates change ID format (CHG-YYYYMMDD-<slug>)
- [ ] `init-change.sh` fails gracefully if log_root missing
- [ ] `--dry-run` shows what would be created without writing

**Test Plan:**
```bash
# Test 1: Create new progress file
./progress/scripts/init-change.sh --change-id CHG-20260126-test --log-root /path --dry-run

# Test 2: Idempotent (already exists)
./progress/scripts/init-change.sh --change-id CHG-20260126-person-id-hyperlink-tooltips --log-root /path

# Test 3: Invalid change ID
./progress/scripts/init-change.sh --change-id W1 --log-root /path

# Test 4: Missing log root
./progress/scripts/init-change.sh --change-id CHG-20260126-test --log-root /nonexistent
```

---

### U02 — update-change-status.sh

**Goal:** Implement UoW status update script.

**Files (1):**
- `{log_root}/progress/scripts/update-change-status.sh` (new)

**Estimated LOC:** ~180

**Acceptance Criteria:**
- [ ] Locates progress file at correct path
- [ ] Finds UoW section by UNIT_ID pattern `### U{NN}`
- [ ] Updates `- **State:**` line to new status
- [ ] Appends timestamped history entry to UoW's History section
- [ ] Updates `updated:` field in YAML frontmatter
- [ ] Recalculates `completion.done_uows` and `completion.percent` if status → done
- [ ] Creates backup before modifying
- [ ] Validates status is in allowed list
- [ ] Exits with error if UoW not found
- [ ] `--dry-run` shows changes without writing

**Test Plan:**
```bash
# Test 1: Update status pending → assigned
./progress/scripts/update-change-status.sh --change-id CHG-20260126-person-id-hyperlink-tooltips \
  --unit U01 --status assigned --log-root /path --note "Assigned to SE" --dry-run

# Test 2: Invalid status
./progress/scripts/update-change-status.sh --change-id CHG-20260126-test --unit U01 --status invalid --log-root /path

# Test 3: Unit not found
./progress/scripts/update-change-status.sh --change-id CHG-20260126-test --unit U99 --status assigned --log-root /path

# Test 4: Progress file not found
./progress/scripts/update-change-status.sh --change-id CHG-20260126-nonexistent --unit U01 --status assigned --log-root /path
```

---

### U03 — mark-change-blocked.sh

**Goal:** Implement blocker recording script.

**Files (1):**
- `{log_root}/progress/scripts/mark-change-blocked.sh` (new)

**Estimated LOC:** ~150

**Acceptance Criteria:**
- [ ] Locates progress file at correct path
- [ ] If `--unit` provided: updates UoW state to `blocked`, adds to UoW history
- [ ] If `--unit` omitted: adds workstream-level blocker entry
- [ ] Adds entry to "## Blockers" section with timestamp
- [ ] Appends to "## Status History" section
- [ ] Updates `updated:` field in frontmatter
- [ ] Does NOT overwrite existing blockers (appends)
- [ ] Creates backup before modifying
- [ ] `--dry-run` shows changes without writing

**Test Plan:**
```bash
# Test 1: Workstream-level blocker
./progress/scripts/mark-change-blocked.sh --change-id CHG-20260126-test \
  --log-root /path --blocker "Waiting for API" --resolution "API team to deploy" --dry-run

# Test 2: Unit-level blocker
./progress/scripts/mark-change-blocked.sh --change-id CHG-20260126-test \
  --log-root /path --blocker "PrimeNG issue" --resolution "Research alternatives" --unit U02 --dry-run

# Test 3: Append to existing blockers (run twice)
./progress/scripts/mark-change-blocked.sh --change-id CHG-20260126-test \
  --log-root /path --blocker "Second blocker" --resolution "Fix it"
```

---

### U04 — complete-change.sh

**Goal:** Implement workstream completion script.

**Files (1):**
- `{log_root}/progress/scripts/complete-change.sh` (new)

**Estimated LOC:** ~120

**Acceptance Criteria:**
- [ ] Locates progress file at correct path
- [ ] Counts UoWs and verifies all have state `done`
- [ ] If any UoW not done: exits with error listing incomplete UoWs
- [ ] `--force` allows completion with warning
- [ ] Sets frontmatter `status:` to `done`
- [ ] Sets `completion.percent:` to 100
- [ ] Appends to Status History: `<timestamp> — Workstream completed`
- [ ] Clears active blockers or marks as resolved
- [ ] Updates `updated:` field
- [ ] Creates backup before modifying
- [ ] `--dry-run` shows changes without writing

**Test Plan:**
```bash
# Test 1: Complete when all done
./progress/scripts/complete-change.sh --change-id CHG-20260126-test --log-root /path --dry-run

# Test 2: Fail when not all done
./progress/scripts/complete-change.sh --change-id CHG-20260126-test --log-root /path

# Test 3: Force complete
./progress/scripts/complete-change.sh --change-id CHG-20260126-test --log-root /path --force --dry-run
```

---

### U05 — update-project-for-change.sh

**Goal:** Implement project aggregation update script.

**Files (1):**
- `{log_root}/progress/scripts/update-project-for-change.sh` (new)

**Estimated LOC:** ~130

**Acceptance Criteria:**
- [ ] Locates project-progress.md (or skips gracefully with warning if not found)
- [ ] Creates "## Incremental Changes" section if not present
- [ ] Adds or updates entry for change ID in table format
- [ ] Links to progress file
- [ ] Does NOT modify W* workstream entries
- [ ] Does NOT delete existing content
- [ ] `--dry-run` shows changes without writing

**Test Plan:**
```bash
# Test 1: Add entry when section exists
./progress/scripts/update-project-for-change.sh --change-id CHG-20260126-test \
  --log-root /path --status in_progress --done 2 --total 5 --project-path ./project-progress.md --dry-run

# Test 2: Create section when missing
./progress/scripts/update-project-for-change.sh --change-id CHG-20260126-test \
  --log-root /path --status in_progress --done 2 --total 5 --project-path ./new-project-progress.md --dry-run

# Test 3: Graceful skip when file not found
./progress/scripts/update-project-for-change.sh --change-id CHG-20260126-test \
  --log-root /path --status in_progress --done 2 --total 5 --project-path ./nonexistent.md
```

---

## 6. Verification Plan

### 6.1 Pre-Implementation Checklist

- [ ] Compatibility spec (IDS-A-05) is complete and approved
- [ ] Log root directory exists with progress folder
- [ ] At least one CHG progress file exists for testing

### 6.2 Per-Script Verification (Manual)

| Script | Test | Command | Expected |
|--------|------|---------|----------|
| init-change.sh | Create new file | `--change-id CHG-20260126-new --log-root ...` | File created with frontmatter |
| init-change.sh | Idempotent | Run twice | Second run skips |
| init-change.sh | Invalid ID | `--change-id W1` | Error with format hint |
| init-change.sh | Missing log-root | `--log-root /nonexistent` | Error |
| update-change-status.sh | Update status | `--unit U01 --status assigned` | State line updated, history appended |
| update-change-status.sh | Invalid status | `--status invalid` | Error listing valid states |
| update-change-status.sh | Unknown unit | `--unit U99` | Error listing available units |
| mark-change-blocked.sh | Workstream blocker | (no --unit) | Entry in Blockers section |
| mark-change-blocked.sh | Unit blocker | `--unit U01` | UoW state → blocked, history entry |
| complete-change.sh | All done | (all UoWs done) | Status → done, 100% |
| complete-change.sh | Incomplete | (some not done) | Error with list |
| complete-change.sh | Force | `--force` | Completes with warning |
| update-project-for-change.sh | Update existing | (project-progress exists) | Entry added/updated |
| update-project-for-change.sh | Create section | (section missing) | Section created |
| update-project-for-change.sh | Missing file | (file not found) | Warning, exit 0 |

### 6.3 Failure Mode Verification

- [ ] Missing `--log-root` → clear error message with usage
- [ ] Missing `--change-id` → clear error message with usage
- [ ] Progress file not found → error with expected path
- [ ] Malformed YAML in progress file → error without corruption
- [ ] Invalid status value → error listing valid options
- [ ] Non-existent UoW ID → error listing available UoWs
- [ ] Change ID not matching `CHG-*` pattern → error with format hint

### 6.4 Integration Verification

- [ ] After running `init-change.sh`, progress file parses as valid YAML
- [ ] After running `update-change-status.sh`, frontmatter `updated` is current date
- [ ] After marking UoW done, `completion.done_uows` increments
- [ ] Backup files are created before each modification
- [ ] Execution logs are appended to `{log_root}/meta/script-execution.log.md`

---

## 7. Risks & Rollback

### 7.1 Risks

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| YAML corruption | Medium | High | Backup before write; validate structure |
| Partial writes (crash mid-update) | Low | Medium | Atomic write (temp + move) |
| sed/awk regex issues | Medium | Medium | Test with sample files; use portable syntax |
| Missing bash dependencies | Low | Low | Use POSIX-compatible commands where possible |
| Orchestrator calls wrong path | Medium | Medium | Clear docs; consistent naming |

### 7.2 Mitigations

1. **Backup copies:** Before each update, copy to `{log_root}/progress/.backup/{CHANGE-ID}-progress.{timestamp}.md`
2. **Atomic writes:** Write to temp file, then `mv` to target
3. **Validation:** After write, verify YAML frontmatter is parseable (simple grep check)
4. **Dry-run mode:** All scripts support `--dry-run` to preview changes
5. **Execution logging:** All script runs logged to `{log_root}/meta/script-execution.log.md`

### 7.3 Rollback Plan

**If a script corrupts a progress file:**

1. **Immediate:** Stop script usage
2. **Restore:** `cp {log_root}/progress/.backup/{CHANGE-ID}-progress.{latest}.md {log_root}/progress/{CHANGE-ID}-progress.md`
3. **Investigate:** Check `{log_root}/meta/script-execution.log.md` for last action
4. **Fix:** Patch script and re-test

**If scripts cause widespread issues:**

1. Delete scripts: `rm {log_root}/progress/scripts/*.sh`
2. Revert to manual progress file edits
3. Fix and redeploy scripts after root cause analysis

---

## 8. Constraints Verification

| Constraint | Target | This Plan |
|------------|--------|-----------|
| Files per UoW | ≤ 5 | U01: 3, U02: 1, U03: 1, U04: 1, U05: 1 ✓ |
| LOC per UoW | ≤ 400 | Max ~200 ✓ |
| Steps per UoW | ≤ 10 | Max 10 ✓ |
| One feature per unit | Yes | ✓ |
| No W* modifications | Yes | ✓ |
| State machine alignment | Yes | All 11 states supported ✓ |
| Long-lived documentation | Yes | This plan artifact ✓ |

---

## 9. Next Steps

After this plan is approved:

1. **IDS-A-07** — Update orchestration prompts to call CHG scripts
2. **IDS-A-08** — Work Decomposer generates UoWs from this plan
3. **IDS-A-09** — Execution Orchestrator executes UoWs

---

## Appendix A: Script Dependency Graph

```
_common.sh (shared utilities)
    │
    ├── init-change.sh
    │
    ├── update-change-status.sh
    │
    ├── mark-change-blocked.sh
    │
    ├── complete-change.sh
    │
    └── update-project-for-change.sh
```

All scripts depend on `_common.sh` for:
- Argument parsing
- Change ID validation
- Timestamp generation
- Backup creation
- Execution logging

---

## Appendix B: Tooling Story Reference

This implementation is tracked as a CHG workstream:
- **Change ID:** `CHG-YYYYMMDD-chg-progress-scripts` (assign actual date when created)
- **Log root:** `{ORCHESTRATED_AGENT_WORK_ROOT}/CHG-YYYYMMDD-chg-progress-scripts/`
- **Progress:** `{log_root}/progress/CHG-YYYYMMDD-chg-progress-scripts-progress.md`
