---
_organized: true
tags: [progress, incremental, spec]
created: "2026-01-26"
status: "draft"
applies_to:
  - "{log_root}/progress/scripts/*"
  - "project-progress.md (if exists)"
log_root: "/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work-History/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips"
type: "Work Note"
---

# Progress Script Compatibility Spec — CHG Workstreams

## 1. Context

### 1.1 Current State

Existing progress tracking in the greenfield workflow expects **W* workstreams** (e.g., `W1`, `W2`, `W3`) with:
- Progress files at: `progress-tracking/W{N}-progress.md`
- Project aggregation at: `progress-tracking/project-progress.md`
- Scripts at: `progress-tracking/scripts/` (referenced but not yet implemented)

Referenced script invocations in greenfield orchestration prompts:
- `./progress-tracking/scripts/update-status.sh <WORKSTREAM_ID> <UNIT_ID> <STATUS>`
- `./progress-tracking/scripts/complete-workstream.sh W{N}`
- `./progress-tracking/scripts/update-project.sh W{N} <STATUS> <COMPLETED_COUNT>`
- `./progress-tracking/scripts/mark-blocked.sh` (implied)

### 1.2 Incremental System Requirements

The Incremental Design System (IDS) requires **CHG-* workstreams** where:
- `workstream_id == change_id` (hard rule: one story = one workstream)
- Change IDs follow pattern: `CHG-YYYYMMDD-<slug>` (e.g., `CHG-20260126-person-id-hyperlink-tooltips`)
- Progress files at: `{log_root}/progress/{CHANGE-ID}-progress.md`
- Log root is per-change: `{ORCHESTRATED_AGENT_WORK_ROOT}/{CHANGE-ID}/`

### 1.3 The Mismatch

| Aspect | Greenfield (W*) | Incremental (CHG*) |
|--------|-----------------|-------------------|
| ID Pattern | `W\d+` (e.g., W1, W2) | `CHG-YYYYMMDD-<slug>` |
| Progress Path | `progress-tracking/W{N}-progress.md` | `{log_root}/progress/{CHG}-progress.md` |
| Log Root | Shared project root | Per-change folder |
| Aggregation | `progress-tracking/project-progress.md` | `project-progress.md (if exists)` (optional) |
| Script Assumptions | Numeric workstream IDs | String-based change IDs |

---

## 2. Inventory of Existing Scripts/Behaviors

> **Note:** No shell scripts currently exist in the environment. The greenfield prompts **reference** scripts that are expected to be created. This spec defines what those scripts must do for CHG workstreams.

### 2.1 Referenced Script: `update-status.sh`

- **Inputs:** 
  - `WORKSTREAM_ID` (e.g., `W1` or `CHG-20260126-...`)
  - `UNIT_ID` (e.g., `U01`)
  - `STATUS` (e.g., `assigned`, `in_progress`, `ready_for_review`, etc.)
- **Reads/Writes:**
  - Reads: `progress-tracking/W{N}-progress.md` (greenfield assumption)
  - Writes: Same file (updates UoW status, adds history entry)
  - Writes: `project-progress.md (if exists)` (updates summary)
- **Assumptions:**
  - Greenfield: Workstream ID matches `W\d+` pattern
  - Progress file path derived as `progress-tracking/{WORKSTREAM_ID}-progress.md`
- **Compatibility Gap:**
  - CHG IDs are longer strings with dashes
  - CHG progress files are at `{log_root}/progress/{CHG}-progress.md`, not `progress-tracking/`

### 2.2 Referenced Script: `complete-workstream.sh`

- **Inputs:**
  - `WORKSTREAM_ID` (e.g., `W1`)
- **Reads/Writes:**
  - Reads: `progress-tracking/W{N}-progress.md`
  - Writes: Sets workstream status to `done`, adds completion timestamp
  - Writes: `project-progress.md (if exists)` (marks workstream complete)
- **Assumptions:**
  - Same as `update-status.sh`
- **Compatibility Gap:**
  - Same as `update-status.sh`

### 2.3 Referenced Script: `update-project.sh`

- **Inputs:**
  - `WORKSTREAM_ID`
  - `STATUS`
  - `COMPLETED_COUNT` (number of completed UoWs)
- **Reads/Writes:**
  - Reads/Writes: `progress-tracking/project-progress.md`
- **Assumptions:**
  - Workstream entries exist in standard format
  - Numeric completion tracking
- **Compatibility Gap:**
  - CHG entries may need separate "Incremental Changes" section
  - Path to project-progress may differ

### 2.4 Implied Script: `mark-blocked.sh`

- **Inputs:**
  - `WORKSTREAM_ID`
  - `UNIT_ID` (optional for unit-level block)
  - `BLOCKER_DESCRIPTION`
  - `RESOLUTION_REQUIRED`
- **Reads/Writes:**
  - Same pattern as `update-status.sh`
  - Adds blocker entry with timestamp
- **Assumptions:**
  - Same as above
- **Compatibility Gap:**
  - Same as above

### 2.5 Behavior from Orchestration Prompts

The Workstream Orchestrator (greenfield) and Work Assigner expect:

1. **Status updates at state transitions:**
   - `pending → assigned` (Work Assigner calls update-status)
   - `assigned → in_progress` (SE starts work)
   - `in_progress → ready_for_review` (SE completes)
   - `ready_for_review → code_review_approved/rejected`
   - `code_review_approved → qa_approved/rejected`
   - `qa_approved → deployed → done`
   - `any → blocked` (via mark-blocked)

2. **History entries:** Each status change appends timestamped entry to UoW history section.

3. **Project-level rollup:** After each UoW completion, project-progress.md is updated with new completion count.

---

## 3. Compatibility Requirements

### 3.1 Workstream IDs Supported

Scripts MUST support both:
- **Legacy:** `W{N}` where N is a positive integer (e.g., `W1`, `W2`, `W99`)
- **Incremental:** `CHG-YYYYMMDD-<slug>` (e.g., `CHG-20260126-person-id-hyperlink-tooltips`)

### 3.2 Progress File Location Rule

| ID Pattern | Progress File Path |
|------------|-------------------|
| `^W[0-9]+$` | `progress-tracking/{WORKSTREAM_ID}-progress.md` |
| `^CHG-.*` | `{log_root}/progress/{WORKSTREAM_ID}-progress.md` |

**Important:** For CHG workstreams, `log_root` MUST be provided as an environment variable or argument. The script cannot derive it from the change ID alone.

### 3.3 State Machine Alignment

Scripts MUST support all states from the existing lifecycle:

```
pending → assigned → in_progress → ready_for_review 
   → code_review_approved → qa_approved → deployed → done

Temporary states: blocked, code_review_rejected, qa_rejected
```

### 3.4 Backward Compatibility

- Existing greenfield workflows using W* IDs MUST continue working unchanged
- No changes to existing progress file format
- No changes to existing project-progress.md format (unless adding new CHG section)

---

## 4. Options

### Option A — Generalize Existing Scripts

**Approach:** Create a single set of scripts that handle both W* and CHG* workstreams by detecting the ID pattern and adjusting paths accordingly.

**Changes:**
- Scripts accept `--log-root` argument for CHG workstreams
- Scripts detect ID pattern: if `^W\d+$` → use legacy path; else → require `log_root`
- Project-progress update adds "Incremental Changes" section if not present

**Pros:**
- Single codebase to maintain
- Consistent interface for all workstreams
- Future-proof: easy to add new ID patterns

**Cons:**
- Risk of breaking W* flows if logic is buggy
- More complex conditional logic in scripts
- Testing must cover both paths

**Compatibility Notes:**
- Requires careful testing of W* flows after changes
- May require versioning/rollback strategy

### Option B — Parallel CHG Scripts (Recommended)

**Approach:** Leave W* scripts untouched (or create them as-is for greenfield). Create parallel scripts specifically for CHG workstreams with explicit `log_root` handling.

**New Scripts:**
- `{log_root}/progress/scripts/init-change.sh`
- `{log_root}/progress/scripts/update-change-status.sh`
- `{log_root}/progress/scripts/mark-change-blocked.sh`
- `{log_root}/progress/scripts/complete-change.sh`
- `{log_root}/progress/scripts/update-project-for-change.sh` (if project-progress aggregation needed)

**Pros:**
- Zero risk to W* workflows (completely isolated)
- Simpler scripts (no pattern detection)
- Easier to test and validate independently
- Clear separation of concerns

**Cons:**
- Two script sets to maintain
- Slight duplication of logic
- Requires orchestration prompts to know which scripts to call

**Compatibility Notes:**
- W* scripts remain at `progress-tracking/scripts/` (if created)
- CHG scripts live at `{log_root}/progress/scripts/`
- Orchestration prompts must reference correct script set based on workstream type

---

## 5. Recommendation (Human Decision Required)

**Recommended Option:** **B — Parallel CHG Scripts**

**Rationale:**
1. **Zero regression risk:** W* flows are untouched; this is critical since greenfield is the established workflow
2. **Cleaner architecture:** CHG scripts are self-contained within `{log_root}`, aligning with the per-change log folder pattern
3. **Incremental adoption:** Teams can adopt CHG workflows without affecting existing W* workflows
4. **Simpler scripts:** Each script set handles one pattern, reducing bugs
5. **Track A design alignment:** IDS-A-07 explicitly references Option B and parallel CHG scripts

**Decision Needed:**
- [ ] Human chooses Option A or Option B
- [ ] If Option A: Confirm acceptance of W* regression risk
- [ ] If Option B: Confirm scripts will be placed at `{log_root}/progress/scripts/`

---

## 6. Required Behaviors (Acceptance Criteria)

### 6.1 init-change.sh (Option B) / init-workstream.sh (Option A)

**Purpose:** Create initial progress file for a CHG workstream.

**Acceptance Criteria:**
- [ ] Creates `{log_root}/progress/{CHANGE-ID}-progress.md` if missing
- [ ] Does NOT overwrite if file already exists (idempotent for reruns)
- [ ] Populates YAML frontmatter with: `change_id`, `workstream_id`, `is_hotfix`, `created`, `updated`, `log_root`, `links`, `status`, `completion`
- [ ] Sets initial status to `pending` or `ready_for_assignment`
- [ ] Creates empty "Units of Work" section (placeholder if decomposition unavailable)
- [ ] Creates empty "Blockers" section
- [ ] Creates "Status History" section with initialization entry
- [ ] Validates `change_id` matches `CHG-YYYYMMDD-<slug>` pattern
- [ ] Exits with error if `log_root` is not provided or directory doesn't exist
- [ ] Writes execution log entry to `{log_root}/meta/progress-tracking-init.log.md`

### 6.2 update-change-status.sh

**Purpose:** Update a UoW's status within a CHG progress file.

**Inputs:**
- `CHANGE_ID` (required)
- `UNIT_ID` (required)
- `NEW_STATUS` (required: one of pending, assigned, in_progress, ready_for_review, code_review_approved, code_review_rejected, qa_approved, qa_rejected, deployed, done, blocked)
- `NOTE` (optional: text note for history entry)
- `LOG_ROOT` (required: path to change log root)

**Acceptance Criteria:**
- [ ] Locates progress file at `{LOG_ROOT}/progress/{CHANGE_ID}-progress.md`
- [ ] Finds UoW section by `UNIT_ID`
- [ ] Updates `State:` line to `NEW_STATUS`
- [ ] Appends timestamped history entry: `<ISO-8601> — {NEW_STATUS}[ — {NOTE}]`
- [ ] Updates `updated:` field in frontmatter to current date
- [ ] Recalculates `completion.done_uows` and `completion.percent` if status is `done`
- [ ] Does NOT corrupt YAML frontmatter (uses safe YAML update)
- [ ] Does NOT modify other UoW sections
- [ ] Exits with error if progress file doesn't exist
- [ ] Exits with error if UNIT_ID not found in progress file
- [ ] Exits with error if NEW_STATUS is not a valid state

### 6.3 mark-change-blocked.sh

**Purpose:** Record a blocker for a CHG workstream or specific UoW.

**Inputs:**
- `CHANGE_ID` (required)
- `UNIT_ID` (optional: if omitted, blocker is workstream-level)
- `BLOCKER_DESCRIPTION` (required)
- `RESOLUTION_REQUIRED` (required)
- `LOG_ROOT` (required)

**Acceptance Criteria:**
- [ ] Locates progress file at `{LOG_ROOT}/progress/{CHANGE_ID}-progress.md`
- [ ] If `UNIT_ID` provided: updates UoW state to `blocked`, adds to UoW history
- [ ] If `UNIT_ID` omitted: adds workstream-level blocker entry
- [ ] Adds entry to "Blockers" section: `**{UNIT_ID or "Workstream"}:** {BLOCKER_DESCRIPTION} — since {timestamp} — resolution: {RESOLUTION_REQUIRED}`
- [ ] Updates `updated:` field in frontmatter
- [ ] Appends to Status History: `<timestamp> — blocked: {BLOCKER_DESCRIPTION}`
- [ ] Does NOT overwrite existing blockers (appends)
- [ ] Exits with error if progress file doesn't exist

### 6.4 complete-change.sh

**Purpose:** Mark a CHG workstream as complete.

**Inputs:**
- `CHANGE_ID` (required)
- `LOG_ROOT` (required)

**Acceptance Criteria:**
- [ ] Locates progress file at `{LOG_ROOT}/progress/{CHANGE_ID}-progress.md`
- [ ] Verifies all UoWs have state `done`
- [ ] If any UoW is not `done`: exits with error listing incomplete UoWs
- [ ] Sets frontmatter `status:` to `done`
- [ ] Sets `completion.percent:` to 100
- [ ] Appends to Status History: `<timestamp> — Workstream completed`
- [ ] Clears "Blockers" section or marks all as resolved
- [ ] Updates `updated:` field
- [ ] Optionally: triggers archive behavior (if defined)
- [ ] Exits cleanly with success message

### 6.5 update-project-for-change.sh

**Purpose:** Update project-level aggregation file for a CHG workstream.

**Inputs:**
- `CHANGE_ID` (required)
- `STATUS` (required: e.g., `in_progress`, `done`)
- `DONE_COUNT` (required: number of completed UoWs)
- `TOTAL_COUNT` (required: total UoWs)
- `LOG_ROOT` (required)
- `PROJECT_PROGRESS_PATH` (optional: defaults to `project-progress.md (if exists)` in current directory)

**Acceptance Criteria:**
- [ ] Locates project-progress.md (or skips gracefully if not found)
- [ ] Creates "Incremental Changes" section if not present (does NOT delete existing content)
- [ ] Adds or updates entry for `CHANGE_ID`: `**{CHANGE_ID}** — {STATUS} — {DONE_COUNT}/{TOTAL_COUNT} — progress: [[{LOG_ROOT}/progress/{CHANGE_ID}-progress]]`
- [ ] Links to planning folder if known
- [ ] Does NOT modify W* workstream entries
- [ ] Exits cleanly even if project-progress.md doesn't exist (warns but doesn't fail)

---

## 7. Interface Specification

### 7.1 Environment Variables

| Variable | Purpose | Required |
|----------|---------|----------|
| `LOG_ROOT` | Absolute path to change log folder | Yes (for all CHG scripts) |
| `PROJECT_PROGRESS_PATH` | Path to project-progress.md | No (uses default) |

### 7.2 Script Interfaces

#### init-change.sh

```bash
Usage: init-change.sh --change-id <CHANGE_ID> --log-root <LOG_ROOT> [--is-hotfix]

Arguments:
  --change-id      CHG-YYYYMMDD-<slug> format
  --log-root       Absolute path to change log folder
  --is-hotfix      Optional flag for hotfix changes

Example:
  ./progress/scripts/init-change.sh \
    --change-id "CHG-20260126-person-id-hyperlink-tooltips" \
    --log-root "/path/to/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips"
```

#### update-change-status.sh

```bash
Usage: update-change-status.sh --change-id <CHANGE_ID> --unit <UNIT_ID> --status <STATUS> --log-root <LOG_ROOT> [--note <NOTE>]

Arguments:
  --change-id      CHG-YYYYMMDD-<slug> format
  --unit           Unit ID (e.g., U01)
  --status         New status (pending|assigned|in_progress|ready_for_review|
                   code_review_approved|code_review_rejected|qa_approved|
                   qa_rejected|deployed|done|blocked)
  --log-root       Absolute path to change log folder
  --note           Optional note for history entry

Example:
  ./progress/scripts/update-change-status.sh \
    --change-id "CHG-20260126-person-id-hyperlink-tooltips" \
    --unit "U01" \
    --status "assigned" \
    --log-root "/path/to/CHG-20260126-person-id-hyperlink-tooltips" \
    --note "Assigned to SE Agent"
```

#### mark-change-blocked.sh

```bash
Usage: mark-change-blocked.sh --change-id <CHANGE_ID> --log-root <LOG_ROOT> --blocker <DESC> --resolution <RES> [--unit <UNIT_ID>]

Arguments:
  --change-id      CHG-YYYYMMDD-<slug> format
  --log-root       Absolute path to change log folder
  --blocker        Description of the blocker
  --resolution     What is required to resolve
  --unit           Optional unit ID (if unit-level blocker)

Example:
  ./progress/scripts/mark-change-blocked.sh \
    --change-id "CHG-20260126-person-id-hyperlink-tooltips" \
    --log-root "/path/to/CHG-20260126-person-id-hyperlink-tooltips" \
    --blocker "PrimeNG tooltip does not support interactive content" \
    --resolution "Research custom tooltip implementation"
```

#### complete-change.sh

```bash
Usage: complete-change.sh --change-id <CHANGE_ID> --log-root <LOG_ROOT>

Arguments:
  --change-id      CHG-YYYYMMDD-<slug> format
  --log-root       Absolute path to change log folder

Example:
  ./progress/scripts/complete-change.sh \
    --change-id "CHG-20260126-person-id-hyperlink-tooltips" \
    --log-root "/path/to/CHG-20260126-person-id-hyperlink-tooltips"
```

#### update-project-for-change.sh

```bash
Usage: update-project-for-change.sh --change-id <CHANGE_ID> --log-root <LOG_ROOT> --status <STATUS> --done <N> --total <M> [--project-path <PATH>]

Arguments:
  --change-id      CHG-YYYYMMDD-<slug> format
  --log-root       Absolute path to change log folder
  --status         Workstream status
  --done           Number of completed UoWs
  --total          Total number of UoWs
  --project-path   Optional path to project-progress.md

Example:
  ./progress/scripts/update-project-for-change.sh \
    --change-id "CHG-20260126-person-id-hyperlink-tooltips" \
    --log-root "/path/to/CHG-20260126-person-id-hyperlink-tooltips" \
    --status "in_progress" \
    --done 3 \
    --total 5
```

---

## 8. Migration Strategy

### 8.1 Existing W* Files

- **Action:** Remain untouched
- **Rationale:** Option B explicitly isolates CHG scripts from W* workflows
- **Future consideration:** If/when unified naming is desired, a separate migration prompt can be created

### 8.2 New CHG* Files

- **Created by:** IDS-A-04 (Progress Tracking Initializer) already creates CHG progress files
- **Location:** `{log_root}/progress/{CHANGE-ID}-progress.md`
- **Scripts location:** `{log_root}/progress/scripts/` (created by IDS-A-06 implementation)

### 8.3 Unified Naming (Deferred)

- **Not mandated in this spec**
- **Future option:** A migration script could rename W* to CHG* format if desired
- **Recommendation:** Keep separate for now; evaluate after 6 months of parallel operation

---

## 9. Test Plan

### 9.1 Dry Run Tests (Manual Verification)

Before implementation, verify with sample IDs:

| Test | W* Input | CHG* Input | Expected |
|------|----------|------------|----------|
| ID validation | `W1` | `CHG-20260126-test` | Both valid |
| Path derivation | `progress-tracking/W1-progress.md` | `{log_root}/progress/CHG-20260126-test-progress.md` | Correct paths |

### 9.2 File Creation Tests

- [ ] `init-change.sh` creates progress file with correct structure
- [ ] `init-change.sh` is idempotent (second run doesn't overwrite)
- [ ] `init-change.sh` fails gracefully if `log_root` missing
- [ ] `init-change.sh` validates change ID format

### 9.3 Status Update Tests

- [ ] `update-change-status.sh` updates UoW status correctly
- [ ] `update-change-status.sh` appends history entry with timestamp
- [ ] `update-change-status.sh` recalculates completion when UoW → done
- [ ] `update-change-status.sh` fails if UoW not found
- [ ] `update-change-status.sh` fails if invalid status provided
- [ ] `update-change-status.sh` preserves YAML frontmatter integrity

### 9.4 Blocker Update Tests

- [ ] `mark-change-blocked.sh` adds workstream-level blocker
- [ ] `mark-change-blocked.sh` adds unit-level blocker when `--unit` provided
- [ ] `mark-change-blocked.sh` sets UoW state to `blocked`
- [ ] `mark-change-blocked.sh` appends to existing blockers (doesn't overwrite)

### 9.5 Project Progress Update Tests

- [ ] `update-project-for-change.sh` adds CHG entry to project-progress.md
- [ ] `update-project-for-change.sh` creates "Incremental Changes" section if missing
- [ ] `update-project-for-change.sh` does NOT modify W* entries
- [ ] `update-project-for-change.sh` handles missing project-progress.md gracefully

### 9.6 Failure Mode Tests

- [ ] Missing `--log-root` argument → clear error message
- [ ] Missing progress file → clear error message
- [ ] Malformed YAML in progress file → error without corruption
- [ ] Invalid status value → error listing valid options
- [ ] Non-existent UoW ID → error listing available UoWs
- [ ] Change ID not matching `CHG-*` pattern → error with format hint

---

## 10. Risks & Rollback

### 10.1 Risks

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| Breaking existing W* scripts | Low (Option B isolates) | High | Option B: complete isolation |
| Corrupting progress files | Medium | High | YAML validation before write; backup on each update |
| Partial updates (crash mid-write) | Low | Medium | Atomic write pattern (write temp, move) |
| Orchestrator calls wrong script set | Medium | Medium | Clear documentation; script naming convention |
| Stale progress data | Low | Low | Always read before write; no caching |

### 10.2 Mitigations

1. **Backup copies:** Before each update, copy current progress file to `{log_root}/progress/.backup/{CHANGE-ID}-progress.{timestamp}.md`
2. **Idempotent updates:** Scripts verify current state before modifying; no double-writes
3. **Validation checks:** Validate YAML structure before and after modifications
4. **Atomic writes:** Write to temp file, then move to target (prevents partial writes)
5. **Dry-run mode:** All scripts support `--dry-run` flag to show what would change without writing

### 10.3 Rollback Plan

**If CHG scripts cause issues:**

1. **Immediate:** Stop using CHG scripts; revert to manual progress file edits
2. **Restore:** Copy from backup: `cp {log_root}/progress/.backup/{latest} {log_root}/progress/{CHANGE-ID}-progress.md`
3. **Investigate:** Check script logs at `{log_root}/meta/script-execution.log`
4. **Fix:** Patch scripts and redeploy

**If W* scripts are accidentally affected (Option A only):**

1. **Revert scripts:** `git checkout -- progress-tracking/scripts/`
2. **Restore progress files:** Use git history or backups
3. **Notify team:** W* workflows may need manual progress updates until fixed

---

## Appendix A: Progress File Schema Reference

The CHG progress file follows the structure defined in IDS-A-04:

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
```

---

## Appendix B: State Machine Reference

```
                                    ┌──────────────────┐
                                    │     blocked      │
                                    └────────┬─────────┘
                                             │ (unblock)
                                             ▼
┌─────────┐    ┌──────────┐    ┌─────────────┐    ┌──────────────────┐
│ pending │───▶│ assigned │───▶│ in_progress │───▶│ ready_for_review │
└─────────┘    └──────────┘    └─────────────┘    └────────┬─────────┘
                                                           │
                    ┌──────────────────────────────────────┘
                    │
        ┌───────────┴───────────┐
        ▼                       ▼
┌───────────────────┐   ┌─────────────────────┐
│ code_review_rejected │   │ code_review_approved │
└─────────┬─────────┘   └──────────┬──────────┘
          │                        │
          │ (rework)               │
          ▼                        ▼
    ┌─────────────┐    ┌──────────────────────┐
    │ in_progress │    │     qa_approved      │───▶ deployed ───▶ done ✓
    └─────────────┘    └──────────┬───────────┘
                                  │
                                  ▼
                       ┌─────────────────┐
                       │   qa_rejected   │
                       └────────┬────────┘
                                │ (rework)
                                ▼
                          ┌─────────────┐
                          │ in_progress │
                          └─────────────┘
```

---

## Appendix C: Example Script Execution Log

```markdown
---
tags: [log, progress-scripts]
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
script: "update-change-status.sh"
executed: "2026-01-26T18:30:00Z"
---

## Execution Details
- **Script:** update-change-status.sh
- **Arguments:** --change-id CHG-20260126-person-id-hyperlink-tooltips --unit U01 --status assigned --log-root /path/to/...
- **Result:** success

## Changes Made
- Updated U01 state: pending → assigned
- Added history entry: 2026-01-26T18:30:00Z — assigned
- Updated frontmatter: updated → 2026-01-26

## Before/After (excerpt)
Before: `- **State:** pending`
After:  `- **State:** assigned`
```
