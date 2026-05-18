#!/bin/sh
# U05 Integration Tests — update-project-for-change.sh
# Tests project aggregation update functionality

set -e

LOG_ROOT="/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips"
SCRIPT="${LOG_ROOT}/progress/scripts/update-project-for-change.sh"
CHANGE_ID="CHG-20260126-person-id-hyperlink-tooltips"
TEST_DIR=$(mktemp -d)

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

# Create test project-progress.md with W* workstreams
setup_project_file() {
    cat > "${TEST_DIR}/project-progress.md" << 'EOF'
---
tags: [progress]
created: "2026-01-26"
project_id: "TEST-PROJECT"
---

# Project Progress

## Summary
Test project for integration testing.

## Workstreams
| Workstream | Status | Progress |
|------------|--------|----------|
| W1 | in_progress | 3/5 (60%) |
| W2 | pending | 0/3 (0%) |

## Notes
This is a test file.
EOF
}

# Create test project-progress.md with existing Incremental Changes section
setup_project_file_with_section() {
    cat > "${TEST_DIR}/project-progress.md" << 'EOF'
---
tags: [progress]
created: "2026-01-26"
project_id: "TEST-PROJECT"
---

# Project Progress

## Summary
Test project for integration testing.

## Workstreams
| Workstream | Status | Progress |
|------------|--------|----------|
| W1 | in_progress | 3/5 (60%) |

## Incremental Changes

| Change ID | Status | Progress | Link |
|-----------|--------|----------|------|
| CHG-20260126-existing | done | 3/3 (100%) | [[path/to/existing]] |

## Notes
This is a test file.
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
echo "U05 Integration Tests: update-project-for-change.sh"
echo "========================================"
echo ""

# --- Argument Validation Tests ---
echo "--- Argument Validation Tests ---"

# Test 1: Missing --change-id
echo "Test 1: Missing --change-id returns exit 1"
if $SCRIPT --log-root "$LOG_ROOT" --status in_progress --done 2 --total 5 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 1 ] && pass "Exit code 1" || fail "Wrong exit code"
fi

# Test 2: Missing --log-root
echo "Test 2: Missing --log-root returns exit 1"
if $SCRIPT --change-id "$CHANGE_ID" --status in_progress --done 2 --total 5 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 1 ] && pass "Exit code 1" || fail "Wrong exit code"
fi

# Test 3: Missing --status
echo "Test 3: Missing --status returns exit 1"
if $SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" --done 2 --total 5 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 1 ] && pass "Exit code 1" || fail "Wrong exit code"
fi

# Test 4: Missing --done
echo "Test 4: Missing --done returns exit 1"
if $SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" --status in_progress --total 5 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 1 ] && pass "Exit code 1" || fail "Wrong exit code"
fi

# Test 5: Missing --total
echo "Test 5: Missing --total returns exit 1"
if $SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" --status in_progress --done 2 2>/dev/null; then
    fail "Should exit with error"
else
    [ $? -eq 1 ] && pass "Exit code 1" || fail "Wrong exit code"
fi

# --- Graceful Skip Tests ---
echo ""
echo "--- Graceful Skip Tests ---"

# Test 6: Missing project-progress.md returns exit 0
echo "Test 6: Missing project-progress.md returns exit 0 (graceful skip)"
if $SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" --status in_progress \
    --done 2 --total 5 --project-path "${TEST_DIR}/nonexistent.md" 2>&1 | grep -q "Warning"; then
    pass "Warning message shown"
else
    fail "No warning message"
fi

# Test 7: Exit code is 0 for missing file
echo "Test 7: Exit code is 0 for missing file"
$SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" --status in_progress \
    --done 2 --total 5 --project-path "${TEST_DIR}/nonexistent.md" >/dev/null 2>&1
if [ $? -eq 0 ]; then
    pass "Exit code 0"
else
    fail "Wrong exit code"
fi

# --- Dry-Run Tests ---
echo ""
echo "--- Dry-Run Tests ---"

# Test 8: Dry-run shows diff
echo "Test 8: Dry-run shows diff"
setup_project_file
OUTPUT=$($SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" \
    --status in_progress --done 2 --total 5 \
    --project-path "${TEST_DIR}/project-progress.md" --dry-run 2>&1)
if echo "$OUTPUT" | grep -q "DRY RUN"; then
    pass "Shows DRY RUN header"
else
    fail "Missing DRY RUN header"
fi

# Test 9: Dry-run shows Incremental Changes section
echo "Test 9: Dry-run shows Incremental Changes section"
if echo "$OUTPUT" | grep -q "## Incremental Changes"; then
    pass "Section in diff"
else
    fail "Section not in diff"
fi

# Test 10: Dry-run doesn't modify file
echo "Test 10: Dry-run doesn't modify file"
if ! grep -q "## Incremental Changes" "${TEST_DIR}/project-progress.md"; then
    pass "File not modified"
else
    fail "File was modified"
fi

# --- Section Creation Tests ---
echo ""
echo "--- Section Creation Tests ---"

# Test 11: Creates Incremental Changes section when missing
echo "Test 11: Creates Incremental Changes section when missing"
setup_project_file
$SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" \
    --status in_progress --done 2 --total 5 \
    --project-path "${TEST_DIR}/project-progress.md" >/dev/null
if grep -q "## Incremental Changes" "${TEST_DIR}/project-progress.md"; then
    pass "Section created"
else
    fail "Section not created"
fi

# Test 12: Table header created
echo "Test 12: Table header created"
if grep -q "| Change ID | Status | Progress | Link |" "${TEST_DIR}/project-progress.md"; then
    pass "Table header present"
else
    fail "Table header missing"
fi

# Test 13: Entry added with correct format
echo "Test 13: Entry added with correct format"
if grep -q "| ${CHANGE_ID} | in_progress | 2/5 (40%) |" "${TEST_DIR}/project-progress.md"; then
    pass "Entry format correct"
else
    fail "Entry format incorrect"
fi

# --- W* Protection Tests ---
echo ""
echo "--- W* Workstream Protection Tests ---"

# Test 14: W1 workstream entry preserved
echo "Test 14: W1 workstream entry preserved"
if grep -q "| W1 | in_progress | 3/5 (60%) |" "${TEST_DIR}/project-progress.md"; then
    pass "W1 entry preserved"
else
    fail "W1 entry modified or missing"
fi

# Test 15: W2 workstream entry preserved
echo "Test 15: W2 workstream entry preserved"
if grep -q "| W2 | pending | 0/3 (0%) |" "${TEST_DIR}/project-progress.md"; then
    pass "W2 entry preserved"
else
    fail "W2 entry modified or missing"
fi

# --- Entry Update Tests ---
echo ""
echo "--- Entry Update Tests ---"

# Test 16: Update existing entry
echo "Test 16: Update existing entry"
$SCRIPT --change-id "$CHANGE_ID" --log-root "$LOG_ROOT" \
    --status done --done 5 --total 5 \
    --project-path "${TEST_DIR}/project-progress.md" >/dev/null
if grep -q "| ${CHANGE_ID} | done | 5/5 (100%) |" "${TEST_DIR}/project-progress.md"; then
    pass "Entry updated"
else
    fail "Entry not updated"
fi

# Test 17: Old entry removed after update
echo "Test 17: Old entry removed after update"
count=$(grep -c "| ${CHANGE_ID} |" "${TEST_DIR}/project-progress.md" 2>/dev/null || echo 0)
if [ "$count" -eq 1 ]; then
    pass "Single entry present"
else
    fail "Duplicate entries (count=$count)"
fi

# --- Adding Second Entry Tests ---
echo ""
echo "--- Adding Second Entry Tests ---"

# Test 18: Add second entry to existing section
echo "Test 18: Add second entry to existing section"
$SCRIPT --change-id "CHG-20260126-another-change" --log-root "$LOG_ROOT" \
    --status pending --done 0 --total 3 \
    --project-path "${TEST_DIR}/project-progress.md" >/dev/null
if grep -q "CHG-20260126-another-change" "${TEST_DIR}/project-progress.md"; then
    pass "Second entry added"
else
    fail "Second entry not added"
fi

# Test 19: Both entries present
echo "Test 19: Both entries present"
count=$(grep -c "^| CHG-" "${TEST_DIR}/project-progress.md" 2>/dev/null || echo 0)
if [ "$count" -eq 2 ]; then
    pass "Both entries present"
else
    fail "Wrong number of entries (count=$count)"
fi

# --- Existing Section Tests ---
echo ""
echo "--- Existing Section Tests ---"

# Test 20: Works with existing Incremental Changes section
echo "Test 20: Works with existing Incremental Changes section"
setup_project_file_with_section
$SCRIPT --change-id "CHG-20260126-new" --log-root "$LOG_ROOT" \
    --status in_progress --done 1 --total 4 \
    --project-path "${TEST_DIR}/project-progress.md" >/dev/null
if grep -q "CHG-20260126-new" "${TEST_DIR}/project-progress.md"; then
    pass "New entry added to existing section"
else
    fail "Entry not added to existing section"
fi

# Test 21: Existing entry preserved
echo "Test 21: Existing entry in section preserved"
if grep -q "CHG-20260126-existing" "${TEST_DIR}/project-progress.md"; then
    pass "Existing entry preserved"
else
    fail "Existing entry lost"
fi

# --- Progress Link Tests ---
echo ""
echo "--- Progress Link Tests ---"

# Test 22: Progress link uses correct format
echo "Test 22: Progress link uses wikilink format"
if grep -q "\[\[${LOG_ROOT}/progress/" "${TEST_DIR}/project-progress.md"; then
    pass "Wikilink format correct"
else
    fail "Wikilink format incorrect"
fi

# --- Execution Logging Tests ---
echo ""
echo "--- Execution Logging Tests ---"

# Test 23: Script execution logged
echo "Test 23: Script execution logged"
if [ -f "${LOG_ROOT}/meta/script-execution.log.md" ]; then
    if grep -q "update-project-for-change.sh" "${LOG_ROOT}/meta/script-execution.log.md"; then
        pass "Execution logged"
    else
        fail "Script not in log"
    fi
else
    fail "Log file not found"
fi

echo ""
echo "========================================"
echo "Results: $PASSED passed, $FAILED failed"
echo "========================================"

if [ $FAILED -gt 0 ]; then
    exit 1
fi
exit 0
