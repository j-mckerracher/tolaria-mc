#!/bin/bash
# U04 Integration Tests for complete-change.sh
# Tests the workstream completion script in realistic scenarios

set -e

# Configuration
SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEST_ROOT="${SCRIPT_DIR}/test-workspace-u04"
SCRIPT="${SCRIPT_DIR}/progress/scripts/complete-change.sh"
PASSED=0
FAILED=0

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Helper functions
setup_test_environment() {
    rm -rf "$TEST_ROOT"
    mkdir -p "$TEST_ROOT/progress/.backup" "$TEST_ROOT/meta"
}

create_progress_file() {
    local change_id="$1"
    local status="$2"
    local units_done="$3"  # comma-separated list of done units, e.g., "U01,U02"
    local total_units="$4"
    local has_blockers="${5:-false}"
    
    local file_path="$TEST_ROOT/progress/${change_id}-progress.md"
    
    # Calculate done count
    local done_count=0
    if [ -n "$units_done" ]; then
        done_count=$(echo "$units_done" | tr ',' '\n' | grep -c . || echo 0)
    fi
    local percent=$((done_count * 100 / total_units))
    
    cat > "$file_path" << EOF
---
tags: [progress, incremental]
change_id: "${change_id}"
workstream_id: "${change_id}"
is_hotfix: false
created: "2026-01-26"
updated: "2026-01-26"
log_root: "${TEST_ROOT}"
planning_folder: "${TEST_ROOT}/planning/"
status: "${status}"
completion:
  total_uows: ${total_units}
  done_uows: ${done_count}
  percent: ${percent}
---

# Progress — ${change_id}

## Summary
- **Status:** ${status}
- **Completion:** ${done_count}/${total_units} (${percent}%)

## Units of Work

EOF
    
    # Generate units
    for i in $(seq 1 "$total_units"); do
        local unit_id=$(printf "U%02d" "$i")
        local state="pending"
        
        # Check if this unit is in the done list
        if echo "$units_done" | grep -q "$unit_id"; then
            state="done"
        fi
        
        cat >> "$file_path" << EOF
### ${unit_id} — Unit ${i}
- **State:** ${state}
- **Dependencies:** none
- **History:**
  - 2026-01-26T10:00:00Z — initialized as pending

EOF
    done
    
    # Add blockers section
    if [ "$has_blockers" = "true" ]; then
        cat >> "$file_path" << EOF
## Blockers
- **[ACTIVE]** Waiting for API deployment
  - Resolution required: API team to deploy v2

EOF
    else
        cat >> "$file_path" << EOF
## Blockers
(none)

EOF
    fi
    
    # Add status history
    cat >> "$file_path" << EOF
## Status History (Workstream-Level)
- 2026-01-26T10:00:00Z — Progress file created
EOF
}

run_test() {
    local test_name="$1"
    local expected_exit="$2"
    shift 2
    local cmd="$@"
    
    echo -n "  Testing: $test_name... "
    
    set +e
    OUTPUT=$(eval "$cmd" 2>&1)
    ACTUAL_EXIT=$?
    set -e
    
    if [ "$ACTUAL_EXIT" -eq "$expected_exit" ]; then
        echo -e "${GREEN}PASS${NC} (exit $ACTUAL_EXIT)"
        PASSED=$((PASSED + 1))
        return 0
    else
        echo -e "${RED}FAIL${NC} (expected exit $expected_exit, got $ACTUAL_EXIT)"
        echo "    Output: $OUTPUT"
        FAILED=$((FAILED + 1))
        return 1
    fi
}

assert_contains() {
    local file="$1"
    local pattern="$2"
    local desc="$3"
    
    echo -n "  Assert: $desc... "
    
    if grep -q "$pattern" "$file" 2>/dev/null; then
        echo -e "${GREEN}PASS${NC}"
        PASSED=$((PASSED + 1))
        return 0
    else
        echo -e "${RED}FAIL${NC} (pattern not found: $pattern)"
        FAILED=$((FAILED + 1))
        return 1
    fi
}

assert_not_contains() {
    local file="$1"
    local pattern="$2"
    local desc="$3"
    
    echo -n "  Assert: $desc... "
    
    if ! grep -q "$pattern" "$file" 2>/dev/null; then
        echo -e "${GREEN}PASS${NC}"
        PASSED=$((PASSED + 1))
        return 0
    else
        echo -e "${RED}FAIL${NC} (pattern found when it shouldn't be: $pattern)"
        FAILED=$((FAILED + 1))
        return 1
    fi
}

# ============================================================================
# TEST SUITE
# ============================================================================

echo "========================================"
echo "U04 Integration Tests: complete-change.sh"
echo "========================================"
echo ""

# Setup
setup_test_environment

# ----------------------------------------------------------------------------
echo "1. Required Arguments Tests"
echo "----------------------------"

run_test "Missing --change-id" 1 "$SCRIPT --log-root $TEST_ROOT"
run_test "Missing --log-root" 1 "$SCRIPT --change-id CHG-20260126-test"
run_test "Both args missing" 1 "$SCRIPT"

echo ""

# ----------------------------------------------------------------------------
echo "2. Validation Tests"
echo "--------------------"

run_test "Invalid change ID format (W1)" 1 "$SCRIPT --change-id W1 --log-root $TEST_ROOT"
run_test "Invalid change ID format (wrong date)" 1 "$SCRIPT --change-id CHG-1234-test --log-root $TEST_ROOT"
run_test "Progress file not found" 2 "$SCRIPT --change-id CHG-20260126-nonexistent --log-root $TEST_ROOT"

echo ""

# ----------------------------------------------------------------------------
echo "3. All UoWs Done - Normal Completion"
echo "--------------------------------------"

create_progress_file "CHG-20260126-all-done" "in_progress" "U01,U02,U03" 3 false

run_test "Dry-run with all done" 0 "$SCRIPT --change-id CHG-20260126-all-done --log-root $TEST_ROOT --dry-run"

# Verify dry-run didn't change file
assert_contains "$TEST_ROOT/progress/CHG-20260126-all-done-progress.md" 'status: "in_progress"' "Status unchanged after dry-run"

# Actual completion
run_test "Complete workstream (all done)" 0 "$SCRIPT --change-id CHG-20260126-all-done --log-root $TEST_ROOT"

# Verify changes
assert_contains "$TEST_ROOT/progress/CHG-20260126-all-done-progress.md" 'status: "done"' "Status updated to done"
assert_contains "$TEST_ROOT/progress/CHG-20260126-all-done-progress.md" 'percent: 100' "Percent updated to 100"
assert_contains "$TEST_ROOT/progress/CHG-20260126-all-done-progress.md" 'done_uows: 3' "done_uows updated to total"
assert_contains "$TEST_ROOT/progress/CHG-20260126-all-done-progress.md" "Workstream completed" "Status history updated"

echo ""

# ----------------------------------------------------------------------------
echo "4. Incomplete UoWs - Rejection"
echo "-------------------------------"

create_progress_file "CHG-20260126-partial" "in_progress" "U01" 3 false

run_test "Reject when not all done" 3 "$SCRIPT --change-id CHG-20260126-partial --log-root $TEST_ROOT"

# Verify file unchanged
assert_contains "$TEST_ROOT/progress/CHG-20260126-partial-progress.md" 'status: "in_progress"' "Status unchanged after rejection"
assert_not_contains "$TEST_ROOT/progress/CHG-20260126-partial-progress.md" "Workstream completed" "No completion entry added"

echo ""

# ----------------------------------------------------------------------------
echo "5. Force Completion"
echo "--------------------"

create_progress_file "CHG-20260126-force" "in_progress" "U01,U02" 5 false

run_test "Force complete (dry-run)" 0 "$SCRIPT --change-id CHG-20260126-force --log-root $TEST_ROOT --force --dry-run"

# Verify dry-run didn't change
assert_contains "$TEST_ROOT/progress/CHG-20260126-force-progress.md" 'status: "in_progress"' "Status unchanged after force dry-run"

run_test "Force complete (actual)" 0 "$SCRIPT --change-id CHG-20260126-force --log-root $TEST_ROOT --force"

# Verify force completion
assert_contains "$TEST_ROOT/progress/CHG-20260126-force-progress.md" 'status: "done"' "Status updated after force"
assert_contains "$TEST_ROOT/progress/CHG-20260126-force-progress.md" "forced" "Force noted in history"

echo ""

# ----------------------------------------------------------------------------
echo "6. Blocker Handling"
echo "--------------------"

create_progress_file "CHG-20260126-blocked" "in_progress" "U01,U02,U03" 3 true

run_test "Complete with active blockers" 0 "$SCRIPT --change-id CHG-20260126-blocked --log-root $TEST_ROOT"

assert_contains "$TEST_ROOT/progress/CHG-20260126-blocked-progress.md" "resolved" "Blockers marked resolved"

echo ""

# ----------------------------------------------------------------------------
echo "7. Backup Creation"
echo "-------------------"

BACKUP_COUNT=$(ls -1 "$TEST_ROOT/progress/.backup/" 2>/dev/null | wc -l | tr -d ' ')
echo -n "  Assert: Backup files created... "
if [ "$BACKUP_COUNT" -gt 0 ]; then
    echo -e "${GREEN}PASS${NC} ($BACKUP_COUNT backups found)"
    PASSED=$((PASSED + 1))
else
    echo -e "${RED}FAIL${NC} (no backups found)"
    FAILED=$((FAILED + 1))
fi

echo ""

# ----------------------------------------------------------------------------
echo "8. Execution Logging"
echo "---------------------"

if [ -f "$TEST_ROOT/meta/script-execution.log.md" ]; then
    assert_contains "$TEST_ROOT/meta/script-execution.log.md" "complete-change.sh" "Script logged in execution log"
else
    echo -e "  ${RED}FAIL${NC}: Execution log not found"
    FAILED=$((FAILED + 1))
fi

echo ""

# ----------------------------------------------------------------------------
echo "9. Edge Cases"
echo "--------------"

# Single UoW workstream (all done)
create_progress_file "CHG-20260126-single" "in_progress" "U01" 1 false
run_test "Single UoW workstream" 0 "$SCRIPT --change-id CHG-20260126-single --log-root $TEST_ROOT"

# Large workstream (5 units all done)
create_progress_file "CHG-20260126-large" "in_progress" "U01,U02,U03,U04,U05" 5 false
run_test "Large workstream (5 units)" 0 "$SCRIPT --change-id CHG-20260126-large --log-root $TEST_ROOT"

echo ""

# ============================================================================
# Cleanup
# ============================================================================

rm -rf "$TEST_ROOT"

# ============================================================================
# Summary
# ============================================================================

echo "========================================"
echo "Test Summary"
echo "========================================"
TOTAL=$((PASSED + FAILED))
echo "Passed: $PASSED"
echo "Failed: $FAILED"
echo "Total:  $TOTAL"
echo ""

if [ "$FAILED" -eq 0 ]; then
    echo -e "${GREEN}All tests passed!${NC}"
    exit 0
else
    echo -e "${RED}Some tests failed.${NC}"
    exit 1
fi
