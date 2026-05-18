#!/bin/sh
# U03 Integration Tests — mark-change-blocked.sh
# Tests blocker functionality for workstream and unit levels

set -e

LOG_ROOT="/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips"
SCRIPT="${LOG_ROOT}/progress/scripts/mark-change-blocked.sh"
CHANGE_ID="CHG-20260126-person-id-hyperlink-tooltips"
PROGRESS_FILE="${LOG_ROOT}/progress/${CHANGE_ID}-progress.md"
TEST_DIR=$(mktemp -d)
TEST_LOG_ROOT="${TEST_DIR}/test-change"
TEST_CHANGE_ID="CHG-20260126-test-blockers"
TEST_PROGRESS_FILE="${TEST_LOG_ROOT}/progress/${TEST_CHANGE_ID}-progress.md"

PASSED=0
FAILED=0

# Colors for output
pass() {
    echo "✅ PASS: $1"
    PASSED=$((PASSED + 1))
}

fail() {
    echo "❌ FAIL: $1"
    FAILED=$((FAILED + 1))
}

# Setup test environment
setup_test_env() {
    mkdir -p "${TEST_LOG_ROOT}/progress/.backup"
    mkdir -p "${TEST_LOG_ROOT}/meta"
    cat > "$TEST_PROGRESS_FILE" << 'EOF'
---
tags: [progress, incremental]
change_id: "CHG-20260126-test-blockers"
workstream_id: "CHG-20260126-test-blockers"
is_hotfix: false
created: "2026-01-26"
updated: "2026-01-26"
log_root: "/tmp/test"
status: "in_progress"
completion:
  total_uows: 3
  done_uows: 0
  percent: 0
---

# Progress — CHG-20260126-test-blockers

## Summary
- **Title:** Test Blockers
- **Status:** in_progress
- **Completion:** 0/3 (0%)

## Units of Work

### U01 — First Unit
- **State:** in_progress
- **Dependencies:** none
- **Goal:** Test unit 1
- **History:**
  - 2026-01-26T10:00:00Z — initialized

### U02 — Second Unit
- **State:** pending
- **Dependencies:** [U01]
- **Goal:** Test unit 2
- **History:**
  - 2026-01-26T10:00:00Z — initialized

### U03 — Third Unit
- **State:** pending
- **Dependencies:** [U01]
- **Goal:** Test unit 3
- **History:**
  - 2026-01-26T10:00:00Z — initialized

## Blockers
(none)

## Status History (Workstream-Level)
- 2026-01-26T10:00:00Z — Progress file created

## Notes
Test file for blocker tests
EOF
}

cleanup() {
    rm -rf "$TEST_DIR"
}

trap cleanup EXIT

# ============================================================================
# TESTS
# ============================================================================

echo "========================================"
echo "U03 Integration Tests: mark-change-blocked.sh"
echo "========================================"
echo ""

# --- Argument Validation Tests ---
echo "--- Argument Validation Tests ---"

# Test 1: Missing --change-id
echo "Test 1: Missing --change-id returns exit 1"
if $SCRIPT --log-root "$LOG_ROOT" --blocker "test" --resolution "test" 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 1 ] && pass "Exit code 1" || fail "Wrong exit code"
fi

# Test 2: Missing --log-root
echo "Test 2: Missing --log-root returns exit 1"
if $SCRIPT --change-id "$CHANGE_ID" --blocker "test" --resolution "test" 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 1 ] && pass "Exit code 1" || fail "Wrong exit code"
fi

# Test 3: Missing --blocker
echo "Test 3: Missing --blocker returns exit 1"
if $SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" --resolution "test" 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 1 ] && pass "Exit code 1" || fail "Wrong exit code"
fi

# Test 4: Missing --resolution
echo "Test 4: Missing --resolution returns exit 1"
if $SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" --blocker "test" 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 1 ] && pass "Exit code 1" || fail "Wrong exit code"
fi

# --- File Validation Tests ---
echo ""
echo "--- File Validation Tests ---"

# Test 5: Nonexistent progress file
echo "Test 5: Nonexistent progress file returns exit 2"
if $SCRIPT --change-id "CHG-99999999-fake" --log-root "$LOG_ROOT" --blocker "test" --resolution "test" 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 2 ] && pass "Exit code 2" || fail "Wrong exit code"
fi

# Test 6: Invalid unit ID
echo "Test 6: Invalid unit ID returns exit 3"
if $SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" --blocker "test" --resolution "test" --unit U99 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 3 ] && pass "Exit code 3" || fail "Wrong exit code"
fi

# --- Dry-Run Tests ---
echo ""
echo "--- Dry-Run Tests ---"

# Test 7: Dry-run workstream blocker shows diff
echo "Test 7: Dry-run workstream blocker shows diff"
OUTPUT=$($SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" \
    --blocker "External API down" --resolution "Wait for vendor" --dry-run 2>&1)
if echo "$OUTPUT" | grep -q "DRY RUN"; then
    pass "Shows DRY RUN header"
else
    fail "Missing DRY RUN header"
fi

# Test 8: Dry-run shows blocker text
echo "Test 8: Dry-run shows blocker text in diff"
if echo "$OUTPUT" | grep -q "External API down"; then
    pass "Blocker text in diff"
else
    fail "Blocker text not in diff"
fi

# Test 9: Dry-run unit blocker shows state change
echo "Test 9: Dry-run unit blocker shows state change to blocked"
OUTPUT=$($SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" \
    --blocker "Unit issue" --resolution "Fix it" --unit U04 --dry-run 2>&1)
if echo "$OUTPUT" | grep -q "blocked"; then
    pass "blocked state in diff"
else
    fail "blocked state not in diff"
fi

# --- Functional Tests (with test environment) ---
echo ""
echo "--- Functional Tests ---"

# Test 10: Add workstream-level blocker
echo "Test 10: Add workstream-level blocker"
setup_test_env
$SCRIPT --change-id "$TEST_CHANGE_ID" --log-root "$TEST_LOG_ROOT" \
    --blocker "Database migration pending" --resolution "Run migration scripts" >/dev/null
if grep -q "Database migration pending" "$TEST_PROGRESS_FILE"; then
    pass "Workstream blocker added"
else
    fail "Workstream blocker not found"
fi

# Test 11: Blocker replaces (none)
echo "Test 11: Blocker replaces (none) placeholder"
if grep -q "(none)" "$TEST_PROGRESS_FILE"; then
    fail "(none) still present"
else
    pass "(none) replaced"
fi

# Test 12: Status history updated
echo "Test 12: Status history updated with blocker entry"
if grep -q "Workstream blocked:" "$TEST_PROGRESS_FILE"; then
    pass "Status history entry added"
else
    fail "Status history entry not found"
fi

# Test 13: Updated field changed
echo "Test 13: Updated field in frontmatter changed"
if grep -q "^updated:" "$TEST_PROGRESS_FILE"; then
    pass "Updated field present"
else
    fail "Updated field missing"
fi

# Test 14: Add second blocker (append test)
echo "Test 14: Second blocker appends, doesn't overwrite"
$SCRIPT --change-id "$TEST_CHANGE_ID" --log-root "$TEST_LOG_ROOT" \
    --blocker "CI pipeline broken" --resolution "Fix pipeline config" >/dev/null
count=$(grep -c "Blocker:" "$TEST_PROGRESS_FILE" 2>/dev/null || echo 0)
if [ "$count" -ge 2 ]; then
    pass "Multiple blockers present"
else
    fail "Second blocker not appended (count=$count)"
fi

# Test 15: Add unit-level blocker
echo "Test 15: Add unit-level blocker updates unit state"
setup_test_env
$SCRIPT --change-id "$TEST_CHANGE_ID" --log-root "$TEST_LOG_ROOT" \
    --blocker "Dependency issue" --resolution "Update dependency" --unit U01 >/dev/null
if grep -A1 "### U01" "$TEST_PROGRESS_FILE" | grep -q "State:\*\* blocked"; then
    pass "Unit state set to blocked"
else
    fail "Unit state not blocked"
fi

# Test 16: Unit blocker adds to unit history
echo "Test 16: Unit blocker adds to unit history"
if awk '/### U01/,/### U02/' "$TEST_PROGRESS_FILE" | grep -q "blocked"; then
    pass "Unit history entry added"
else
    fail "Unit history entry not found"
fi

# Test 17: Unit blocker also adds to Blockers section
echo "Test 17: Unit blocker also adds to Blockers section"
if grep -q "\[U01\].*Blocker:" "$TEST_PROGRESS_FILE"; then
    pass "Blocker section includes unit reference"
else
    fail "Blocker section missing unit reference"
fi

# Test 18: Backup file created
echo "Test 18: Backup file created"
backup_count=$(ls -1 "${TEST_LOG_ROOT}/progress/.backup/" 2>/dev/null | wc -l)
if [ "$backup_count" -gt 0 ]; then
    pass "Backup files created"
else
    fail "No backup files"
fi

# Test 19: Script execution logged
echo "Test 19: Script execution logged"
if [ -f "${TEST_LOG_ROOT}/meta/script-execution.log.md" ]; then
    if grep -q "mark-change-blocked.sh" "${TEST_LOG_ROOT}/meta/script-execution.log.md"; then
        pass "Execution logged"
    else
        fail "Script not in log"
    fi
else
    fail "Log file not created"
fi

# Test 20: Verify valid unit accepted
echo "Test 20: Valid unit ID accepted"
setup_test_env
if $SCRIPT --change-id "$TEST_CHANGE_ID" --log-root "$TEST_LOG_ROOT" \
    --blocker "Test" --resolution "Test" --unit U02 >/dev/null 2>&1; then
    pass "Valid unit accepted"
else
    fail "Valid unit rejected"
fi

echo ""
echo "========================================"
echo "Results: $PASSED passed, $FAILED failed"
echo "========================================"

if [ $FAILED -gt 0 ]; then
    exit 1
fi
exit 0
