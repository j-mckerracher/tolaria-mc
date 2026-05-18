---
_organized: true
tags: [integration-tests, incremental, track-a]
unit_id: "U05"
change_id: "CHG-20260126-person-id-hyperlink-tooltips"
created: "2026-01-26"
type: "Work Note"
---

# Integration Test Suite — U05: update-project-for-change.sh

## Overview
- **Unit:** U05
- **Script Under Test:** `progress/scripts/update-project-for-change.sh`
- **Test File:** `integration-tests/U05-tests.sh`
- **Total Tests:** 23

## Test Categories

### 1. Argument Validation Tests (5 tests)
| # | Test | Description |
|---|------|-------------|
| 1 | Missing --change-id | Returns exit 1 with usage message |
| 2 | Missing --log-root | Returns exit 1 with usage message |
| 3 | Missing --status | Returns exit 1 with usage message |
| 4 | Missing --done | Returns exit 1 with usage message |
| 5 | Missing --total | Returns exit 1 with usage message |

### 2. Graceful Skip Tests (2 tests)
| # | Test | Description |
|---|------|-------------|
| 6 | Missing file warning | Shows warning when project-progress.md not found |
| 7 | Exit code 0 for missing file | Gracefully exits with 0, not error |

### 3. Dry-Run Tests (3 tests)
| # | Test | Description |
|---|------|-------------|
| 8 | Dry-run shows diff | Output contains "DRY RUN" header |
| 9 | Dry-run shows section | Diff shows Incremental Changes section |
| 10 | Dry-run no modification | File is unchanged after dry-run |

### 4. Section Creation Tests (3 tests)
| # | Test | Description |
|---|------|-------------|
| 11 | Creates section | "## Incremental Changes" section created when missing |
| 12 | Table header created | Proper markdown table header added |
| 13 | Entry format correct | Entry has Change ID, Status, Progress, Link columns |

### 5. W* Workstream Protection Tests (2 tests)
| # | Test | Description |
|---|------|-------------|
| 14 | W1 entry preserved | Existing W1 workstream entry not modified |
| 15 | W2 entry preserved | Existing W2 workstream entry not modified |

### 6. Entry Update Tests (2 tests)
| # | Test | Description |
|---|------|-------------|
| 16 | Update existing entry | Entry values updated when change ID exists |
| 17 | No duplicate entries | Only one entry per change ID after update |

### 7. Adding Second Entry Tests (2 tests)
| # | Test | Description |
|---|------|-------------|
| 18 | Add second entry | New change ID added to existing section |
| 19 | Both entries present | Multiple entries coexist correctly |

### 8. Existing Section Tests (2 tests)
| # | Test | Description |
|---|------|-------------|
| 20 | Works with existing section | Adds to pre-existing Incremental Changes section |
| 21 | Existing entry preserved | Pre-existing entries not lost |

### 9. Progress Link Tests (1 test)
| # | Test | Description |
|---|------|-------------|
| 22 | Wikilink format | Progress link uses [[...]] wikilink format |

### 10. Execution Logging Tests (1 test)
| # | Test | Description |
|---|------|-------------|
| 23 | Execution logged | Script run recorded in script-execution.log.md |

## Test Environment

### Test Setup
- Creates temporary directory for test files
- Generates mock project-progress.md with W* workstreams
- Cleans up after tests complete

### Test Fixtures
1. **Basic project file:** Contains W1, W2 workstreams, no Incremental Changes section
2. **Project file with section:** Contains existing Incremental Changes section with entries

## Running Tests

```bash
./integration-tests/U05-tests.sh
```

## Exit Codes
- `0` — All tests passed
- `1` — One or more tests failed

## Coverage

| Acceptance Criterion | Tests |
|---------------------|-------|
| Locates project-progress.md | 6, 7, 8, 11 |
| Graceful skip if not found | 6, 7 |
| Creates section if not present | 11, 12 |
| Adds or updates entry | 13, 16, 17, 18, 19, 20 |
| Links to progress file | 22 |
| Does NOT modify W* entries | 14, 15 |
| Does NOT delete content | 21 |
| --dry-run shows changes | 8, 9, 10 |
