#!/bin/sh
# Integration Tests for U02: update-change-status.sh
# POSIX-compatible shell script

set -e

# Test configuration
TEST_ROOT="/tmp/u02-integration-tests-$$"
LOG_ROOT="${TEST_ROOT}/test-change"
SCRIPT_DIR="/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/scripts"
UPDATE_SCRIPT="${SCRIPT_DIR}/update-change-status.sh"
INIT_SCRIPT="${SCRIPT_DIR}/init-change.sh"
COMMON_SH="${SCRIPT_DIR}/_common.sh"

# Test change ID
TEST_CHG_ID="CHG-20260126-test-status"

# Counters
PASSED=0
FAILED=0
TOTAL=0

# Colors (optional, falls back gracefully)
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

# ============================================================================
# Test Helpers
# ============================================================================

setup() {
    rm -rf "$TEST_ROOT"
    mkdir -p "$LOG_ROOT/progress"
    mkdir -p "$LOG_ROOT/meta"
    mkdir -p "$LOG_ROOT/progress/.backup"
}

cleanup() {
    rm -rf "$TEST_ROOT"
}

# Create a minimal progress file with units for testing
create_test_progress_file() {
    cat > "${LOG_ROOT}/progress/${TEST_CHG_ID}-progress.md" << 'EOF'
---
tags: [progress, incremental]
change_id: "CHG-20260126-test-status"
workstream_id: "CHG-20260126-test-status"
is_hotfix: false
created: "2026-01-26"
updated: "2026-01-25"
log_root: "/tmp/test-change"
status: "in_progress"
completion:
  total_uows: 3
  done_uows: 0
  percent: 0
---

# Progress — CHG-20260126-test-status

## Summary
- **Title:** Test Progress File
- **Type:** tooling
- **Hotfix:** false
- **Status:** in_progress
- **Completion:** 0/3 (0%)

## Units of Work

### U01 — First Unit
- **State:** pending
- **Dependencies:** none
- **Goal:** Test unit 1
- **History:**
  - 2026-01-26T10:00:00Z — initialized as pending

### U02 — Second Unit
- **State:** pending
- **Dependencies:** [U01]
- **Goal:** Test unit 2
- **History:**
  - 2026-01-26T10:00:00Z — initialized as pending

### U03 — Third Unit
- **State:** pending
- **Dependencies:** [U01]
- **Goal:** Test unit 3
- **History:**
  - 2026-01-26T10:00:00Z — initialized as pending

## Blockers
(none)

## Status History
- 2026-01-26T10:00:00Z — Progress file created
EOF
}

assert_eq() {
    TOTAL=$((TOTAL + 1))
    if [ "$1" = "$2" ]; then
        PASSED=$((PASSED + 1))
        printf "${GREEN}✓${NC} %s\n" "$3"
    else
        FAILED=$((FAILED + 1))
        printf "${RED}✗${NC} %s\n" "$3"
        echo "  Expected: $1"
        echo "  Actual:   $2"
    fi
}

assert_neq() {
    TOTAL=$((TOTAL + 1))
    if [ "$1" != "$2" ]; then
        PASSED=$((PASSED + 1))
        printf "${GREEN}✓${NC} %s\n" "$3"
    else
        FAILED=$((FAILED + 1))
        printf "${RED}✗${NC} %s\n" "$3"
        echo "  Expected NOT: $1"
        echo "  Actual:       $2"
    fi
}

assert_file_exists() {
    TOTAL=$((TOTAL + 1))
    if [ -f "$1" ]; then
        PASSED=$((PASSED + 1))
        printf "${GREEN}✓${NC} %s\n" "$2"
    else
        FAILED=$((FAILED + 1))
        printf "${RED}✗${NC} %s\n" "$2"
        echo "  File not found: $1"
    fi
}

assert_file_not_exists() {
    TOTAL=$((TOTAL + 1))
    if [ ! -f "$1" ]; then
        PASSED=$((PASSED + 1))
        printf "${GREEN}✓${NC} %s\n" "$2"
    else
        FAILED=$((FAILED + 1))
        printf "${RED}✗${NC} %s\n" "$2"
        echo "  File should not exist: $1"
    fi
}

assert_file_contains() {
    TOTAL=$((TOTAL + 1))
    if grep -q "$2" "$1" 2>/dev/null; then
        PASSED=$((PASSED + 1))
        printf "${GREEN}✓${NC} %s\n" "$3"
    else
        FAILED=$((FAILED + 1))
        printf "${RED}✗${NC} %s\n" "$3"
        echo "  Pattern not found: $2"
        echo "  In file: $1"
    fi
}

assert_file_not_contains() {
    TOTAL=$((TOTAL + 1))
    if ! grep -q "$2" "$1" 2>/dev/null; then
        PASSED=$((PASSED + 1))
        printf "${GREEN}✓${NC} %s\n" "$3"
    else
        FAILED=$((FAILED + 1))
        printf "${RED}✗${NC} %s\n" "$3"
        echo "  Pattern should NOT be found: $2"
        echo "  In file: $1"
    fi
}

assert_exit_code() {
    TOTAL=$((TOTAL + 1))
    if [ "$1" = "$2" ]; then
        PASSED=$((PASSED + 1))
        printf "${GREEN}✓${NC} %s\n" "$3"
    else
        FAILED=$((FAILED + 1))
        printf "${RED}✗${NC} %s\n" "$3"
        echo "  Expected exit code: $1"
        echo "  Actual exit code:   $2"
    fi
}

# ============================================================================
# Test 1: Updates state line correctly
# ============================================================================

test_updates_state_line() {
    echo ""
    echo "--- Test: Updates state line correctly ---"
    
    setup
    create_test_progress_file
    
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status assigned \
        --log-root "$LOG_ROOT"
    EXIT_CODE=$?
    
    progress_file="${LOG_ROOT}/progress/${TEST_CHG_ID}-progress.md"
    
    assert_eq "0" "$EXIT_CODE" "update-change-status.sh exits 0 on success"
    
    # Find the U01 section and check state is updated
    state_line=$(grep -A5 "^### U01" "$progress_file" | grep "State:")
    if echo "$state_line" | grep -q "assigned"; then
        assert_eq "0" "0" "State line updated to assigned"
    else
        assert_eq "0" "1" "State line updated to assigned (got: $state_line)"
    fi
    
    cleanup
}

# ============================================================================
# Test 2: Appends history entry with timestamp
# ============================================================================

test_appends_history_entry() {
    echo ""
    echo "--- Test: Appends history entry with timestamp ---"
    
    setup
    create_test_progress_file
    
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status in_progress \
        --log-root "$LOG_ROOT"
    
    progress_file="${LOG_ROOT}/progress/${TEST_CHG_ID}-progress.md"
    
    # Check for history entry with timestamp format and new status
    assert_file_contains "$progress_file" "in_progress" "History entry contains new status"
    
    # Verify timestamp format exists in history (ISO-8601)
    if grep -E "20[0-9]{2}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z.*in_progress" "$progress_file" >/dev/null; then
        assert_eq "0" "0" "History entry has ISO-8601 timestamp"
    else
        assert_eq "0" "1" "History entry has ISO-8601 timestamp"
    fi
    
    cleanup
}

# ============================================================================
# Test 3: Updates frontmatter updated field
# ============================================================================

test_updates_frontmatter_date() {
    echo ""
    echo "--- Test: Updates frontmatter updated field ---"
    
    setup
    create_test_progress_file
    
    # Check original updated date
    progress_file="${LOG_ROOT}/progress/${TEST_CHG_ID}-progress.md"
    original_date=$(grep "^updated:" "$progress_file" | head -1)
    
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status assigned \
        --log-root "$LOG_ROOT"
    
    new_date=$(grep "^updated:" "$progress_file" | head -1)
    
    # The updated date should change (original was 2026-01-25)
    assert_neq "$original_date" "$new_date" "Frontmatter updated field is changed"
    
    # Verify new date format
    if echo "$new_date" | grep -qE '^updated: "[0-9]{4}-[0-9]{2}-[0-9]{2}"'; then
        assert_eq "0" "0" "Frontmatter updated field has valid date format"
    else
        assert_eq "0" "1" "Frontmatter updated field has valid date format (got: $new_date)"
    fi
    
    cleanup
}

# ============================================================================
# Test 4: Recalculates completion when status → done
# ============================================================================

test_recalculates_completion_on_done() {
    echo ""
    echo "--- Test: Recalculates completion when status → done ---"
    
    setup
    create_test_progress_file
    
    progress_file="${LOG_ROOT}/progress/${TEST_CHG_ID}-progress.md"
    
    # First mark U01 as done
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status done \
        --log-root "$LOG_ROOT"
    
    # Check completion metrics updated
    assert_file_contains "$progress_file" "done_uows: 1" "done_uows updated to 1"
    assert_file_contains "$progress_file" "percent: 33" "percent updated to 33%"
    assert_file_contains "$progress_file" "1/3" "Completion summary shows 1/3"
    
    # Mark U02 as done too
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U02 \
        --status done \
        --log-root "$LOG_ROOT"
    
    assert_file_contains "$progress_file" "done_uows: 2" "done_uows updated to 2"
    assert_file_contains "$progress_file" "percent: 66" "percent updated to 66%"
    
    cleanup
}

# ============================================================================
# Test 5: Creates backup before modifying
# ============================================================================

test_creates_backup() {
    echo ""
    echo "--- Test: Creates backup before modifying ---"
    
    setup
    create_test_progress_file
    
    # Ensure backup directory is empty
    rm -rf "${LOG_ROOT}/progress/.backup"
    mkdir -p "${LOG_ROOT}/progress/.backup"
    
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status assigned \
        --log-root "$LOG_ROOT"
    
    # Check backup directory has a file
    backup_count=$(ls -1 "${LOG_ROOT}/progress/.backup/" 2>/dev/null | wc -l | tr -d ' ')
    
    if [ "$backup_count" -ge 1 ]; then
        assert_eq "0" "0" "Backup file created in .backup directory"
    else
        assert_eq "0" "1" "Backup file created in .backup directory (found $backup_count files)"
    fi
    
    # Verify backup has timestamp in filename
    backup_file=$(ls -1 "${LOG_ROOT}/progress/.backup/" | head -1)
    if echo "$backup_file" | grep -qE "[0-9]{8}T[0-9]{6}Z"; then
        assert_eq "0" "0" "Backup filename contains timestamp"
    else
        assert_eq "0" "1" "Backup filename contains timestamp (got: $backup_file)"
    fi
    
    cleanup
}

# ============================================================================
# Test 6: Validates status is in allowed list
# ============================================================================

test_validates_status_list() {
    echo ""
    echo "--- Test: Validates status is in allowed list ---"
    
    setup
    create_test_progress_file
    
    # Test all valid statuses
    valid_statuses="pending assigned in_progress ready_for_review code_review_approved code_review_rejected integration_tests_written integration_tests_passed integration_tests_failed qa_approved qa_rejected done blocked"
    
    for status in $valid_statuses; do
        # Re-create fresh progress file for each test
        create_test_progress_file
        
        set +e
        "$UPDATE_SCRIPT" \
            --change-id "$TEST_CHG_ID" \
            --unit U01 \
            --status "$status" \
            --log-root "$LOG_ROOT" >/dev/null 2>&1
        exit_code=$?
        set -e
        
        if [ "$exit_code" = "0" ]; then
            assert_eq "0" "0" "Valid status '$status' accepted"
        else
            assert_eq "0" "$exit_code" "Valid status '$status' accepted"
        fi
    done
    
    cleanup
}

# ============================================================================
# Test 7: Exit code 0 on success
# ============================================================================

test_exit_code_success() {
    echo ""
    echo "--- Test: Exit code 0 on success ---"
    
    setup
    create_test_progress_file
    
    set +e
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status assigned \
        --log-root "$LOG_ROOT" >/dev/null 2>&1
    EXIT_CODE=$?
    set -e
    
    assert_eq "0" "$EXIT_CODE" "Exit code 0 on successful update"
    
    cleanup
}

# ============================================================================
# Test 8: Exit code 2 when progress file not found
# ============================================================================

test_exit_code_2_no_progress_file() {
    echo ""
    echo "--- Test: Exit code 2 when progress file not found ---"
    
    setup
    # Don't create progress file
    
    set +e
    "$UPDATE_SCRIPT" \
        --change-id "CHG-20260126-nonexistent" \
        --unit U01 \
        --status assigned \
        --log-root "$LOG_ROOT" 2>/dev/null
    EXIT_CODE=$?
    set -e
    
    assert_eq "2" "$EXIT_CODE" "Exit code 2 when progress file not found"
    
    cleanup
}

# ============================================================================
# Test 9: Exit code 3 when unit not found
# ============================================================================

test_exit_code_3_unit_not_found() {
    echo ""
    echo "--- Test: Exit code 3 when unit not found ---"
    
    setup
    create_test_progress_file
    
    set +e
    output=$("$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U99 \
        --status assigned \
        --log-root "$LOG_ROOT" 2>&1)
    EXIT_CODE=$?
    set -e
    
    assert_eq "3" "$EXIT_CODE" "Exit code 3 when unit not found"
    
    # Should list available units in error message
    if echo "$output" | grep -q "U01\|U02\|U03"; then
        assert_eq "0" "0" "Error message lists available units"
    else
        assert_eq "0" "1" "Error message lists available units"
    fi
    
    cleanup
}

# ============================================================================
# Test 10: Exit code 4 when invalid status
# ============================================================================

test_exit_code_4_invalid_status() {
    echo ""
    echo "--- Test: Exit code 4 when invalid status ---"
    
    setup
    create_test_progress_file
    
    set +e
    output=$("$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status invalid_status_value \
        --log-root "$LOG_ROOT" 2>&1)
    EXIT_CODE=$?
    set -e
    
    assert_eq "4" "$EXIT_CODE" "Exit code 4 for invalid status"
    
    # Should list valid statuses in error
    if echo "$output" | grep -qi "pending\|assigned\|done"; then
        assert_eq "0" "0" "Error message lists valid statuses"
    else
        assert_eq "0" "1" "Error message lists valid statuses"
    fi
    
    cleanup
}

# ============================================================================
# Test 11: --dry-run shows changes without writing
# ============================================================================

test_dry_run_no_write() {
    echo ""
    echo "--- Test: --dry-run shows changes without writing ---"
    
    setup
    create_test_progress_file
    
    progress_file="${LOG_ROOT}/progress/${TEST_CHG_ID}-progress.md"
    
    # Get original content hash
    original_hash=$(cat "$progress_file" | md5 2>/dev/null || md5sum "$progress_file" | cut -d' ' -f1)
    
    output=$("$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status assigned \
        --log-root "$LOG_ROOT" \
        --dry-run 2>&1)
    EXIT_CODE=$?
    
    # Get new content hash
    new_hash=$(cat "$progress_file" | md5 2>/dev/null || md5sum "$progress_file" | cut -d' ' -f1)
    
    assert_eq "0" "$EXIT_CODE" "--dry-run exits 0"
    assert_eq "$original_hash" "$new_hash" "--dry-run does not modify file"
    
    # Check output contains diff or change preview
    if echo "$output" | grep -qi "dry.run\|diff\|assigned"; then
        assert_eq "0" "0" "--dry-run shows changes preview"
    else
        assert_eq "0" "1" "--dry-run shows changes preview"
    fi
    
    cleanup
}

# ============================================================================
# Test 12: Works with optional --note parameter
# ============================================================================

test_optional_note_parameter() {
    echo ""
    echo "--- Test: Works with optional --note parameter ---"
    
    setup
    create_test_progress_file
    
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status assigned \
        --log-root "$LOG_ROOT" \
        --note "Assigned to SE agent"
    EXIT_CODE=$?
    
    progress_file="${LOG_ROOT}/progress/${TEST_CHG_ID}-progress.md"
    
    assert_eq "0" "$EXIT_CODE" "Update with --note exits 0"
    assert_file_contains "$progress_file" "Assigned to SE agent" "Note appears in history entry"
    
    cleanup
}

# ============================================================================
# Test 13: Missing required arguments
# ============================================================================

test_missing_required_args() {
    echo ""
    echo "--- Test: Missing required arguments (exit 1) ---"
    
    setup
    create_test_progress_file
    
    # Missing --change-id
    set +e
    "$UPDATE_SCRIPT" \
        --unit U01 \
        --status assigned \
        --log-root "$LOG_ROOT" 2>/dev/null
    EXIT_CODE=$?
    set -e
    assert_eq "1" "$EXIT_CODE" "Exit 1 when --change-id missing"
    
    # Missing --unit
    set +e
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --status assigned \
        --log-root "$LOG_ROOT" 2>/dev/null
    EXIT_CODE=$?
    set -e
    assert_eq "1" "$EXIT_CODE" "Exit 1 when --unit missing"
    
    # Missing --status
    set +e
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --log-root "$LOG_ROOT" 2>/dev/null
    EXIT_CODE=$?
    set -e
    assert_eq "1" "$EXIT_CODE" "Exit 1 when --status missing"
    
    # Missing --log-root
    set +e
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status assigned 2>/dev/null
    EXIT_CODE=$?
    set -e
    assert_eq "1" "$EXIT_CODE" "Exit 1 when --log-root missing"
    
    cleanup
}

# ============================================================================
# Test 14: Logs execution to script-execution.log.md
# ============================================================================

test_logs_execution() {
    echo ""
    echo "--- Test: Logs execution to script-execution.log.md ---"
    
    setup
    create_test_progress_file
    
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status assigned \
        --log-root "$LOG_ROOT"
    
    log_file="${LOG_ROOT}/meta/script-execution.log.md"
    
    assert_file_exists "$log_file" "Execution log file created"
    assert_file_contains "$log_file" "update-change-status.sh" "Log contains script name"
    assert_file_contains "$log_file" "success" "Log contains success result"
    
    cleanup
}

# ============================================================================
# Test 15: Multiple consecutive updates maintain history
# ============================================================================

test_multiple_updates_history() {
    echo ""
    echo "--- Test: Multiple consecutive updates maintain history ---"
    
    setup
    create_test_progress_file
    
    progress_file="${LOG_ROOT}/progress/${TEST_CHG_ID}-progress.md"
    
    # Perform 3 status updates
    "$UPDATE_SCRIPT" --change-id "$TEST_CHG_ID" --unit U01 --status assigned --log-root "$LOG_ROOT"
    "$UPDATE_SCRIPT" --change-id "$TEST_CHG_ID" --unit U01 --status in_progress --log-root "$LOG_ROOT"
    "$UPDATE_SCRIPT" --change-id "$TEST_CHG_ID" --unit U01 --status ready_for_review --log-root "$LOG_ROOT"
    
    # All 3 status changes should appear in history plus original
    history_count=$(grep -c "assigned\|in_progress\|ready_for_review" "$progress_file" 2>/dev/null || echo "0")
    
    if [ "$history_count" -ge 3 ]; then
        assert_eq "0" "0" "All 3 status updates appear in history"
    else
        assert_eq "3" "$history_count" "All 3 status updates appear in history"
    fi
    
    # Final state should be ready_for_review
    state_line=$(grep -A5 "^### U01" "$progress_file" | grep "State:")
    if echo "$state_line" | grep -q "ready_for_review"; then
        assert_eq "0" "0" "Final state is ready_for_review"
    else
        assert_eq "0" "1" "Final state is ready_for_review (got: $state_line)"
    fi
    
    cleanup
}

# ============================================================================
# Test 16: Dry-run does not create backup
# ============================================================================

test_dry_run_no_backup() {
    echo ""
    echo "--- Test: --dry-run does not create backup ---"
    
    setup
    create_test_progress_file
    
    rm -rf "${LOG_ROOT}/progress/.backup"
    mkdir -p "${LOG_ROOT}/progress/.backup"
    
    "$UPDATE_SCRIPT" \
        --change-id "$TEST_CHG_ID" \
        --unit U01 \
        --status assigned \
        --log-root "$LOG_ROOT" \
        --dry-run >/dev/null 2>&1
    
    backup_count=$(ls -1 "${LOG_ROOT}/progress/.backup/" 2>/dev/null | wc -l | tr -d ' ')
    
    assert_eq "0" "$backup_count" "--dry-run does not create backup files"
    
    cleanup
}

# ============================================================================
# Main
# ============================================================================

echo "===== U02 Integration Tests ====="
echo "Testing: update-change-status.sh"
echo ""

# Core functionality tests
test_updates_state_line
test_appends_history_entry
test_updates_frontmatter_date
test_recalculates_completion_on_done
test_creates_backup

# Status validation tests
test_validates_status_list

# Exit code tests
test_exit_code_success
test_exit_code_2_no_progress_file
test_exit_code_3_unit_not_found
test_exit_code_4_invalid_status

# Options tests
test_dry_run_no_write
test_optional_note_parameter
test_missing_required_args

# Additional tests
test_logs_execution
test_multiple_updates_history
test_dry_run_no_backup

echo ""
echo "===== Results ====="
echo "Passed: $PASSED / $TOTAL"
echo "Failed: $FAILED"
echo ""

if [ "$FAILED" -gt 0 ]; then
    echo "${RED}TESTS FAILED${NC}"
    exit 1
fi

echo "${GREEN}ALL TESTS PASSED${NC}"
exit 0
