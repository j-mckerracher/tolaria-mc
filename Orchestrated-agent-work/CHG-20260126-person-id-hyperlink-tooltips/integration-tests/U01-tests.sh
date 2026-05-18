#!/bin/sh
# Integration Tests for U01: Common Utilities + init-change.sh
# POSIX-compatible shell script

set -e

# Test configuration
TEST_ROOT="/tmp/u01-integration-tests-$$"
LOG_ROOT="${TEST_ROOT}/test-change"
SCRIPT_DIR="/Users/mckerracher.joshua/Documents/sbx-rls-iac-josh/Work/Orchestrated-agent-work/CHG-20260126-person-id-hyperlink-tooltips/progress/scripts"
COMMON_SH="${SCRIPT_DIR}/_common.sh"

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
    mkdir -p "$LOG_ROOT/planning"
}

cleanup() {
    rm -rf "$TEST_ROOT"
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
# _common.sh Tests
# ============================================================================

test_validate_change_id_valid() {
    echo ""
    echo "--- Test: validate_change_id accepts valid formats ---"
    
    . "$COMMON_SH"
    
    # Test valid CHG ID format
    if validate_change_id "CHG-20260126-test-feature"; then
        assert_eq "0" "0" "validate_change_id accepts CHG-20260126-test-feature"
    else
        assert_eq "0" "1" "validate_change_id accepts CHG-20260126-test-feature"
    fi
    
    if validate_change_id "CHG-20250101-simple"; then
        assert_eq "0" "0" "validate_change_id accepts CHG-20250101-simple"
    else
        assert_eq "0" "1" "validate_change_id accepts CHG-20250101-simple"
    fi
    
    if validate_change_id "CHG-20260126-person-id-hyperlink-tooltips"; then
        assert_eq "0" "0" "validate_change_id accepts multi-part slug"
    else
        assert_eq "0" "1" "validate_change_id accepts multi-part slug"
    fi
}

test_validate_change_id_invalid() {
    echo ""
    echo "--- Test: validate_change_id rejects invalid formats ---"
    
    . "$COMMON_SH"
    
    # Test W-prefixed IDs (should reject)
    if validate_change_id "W1"; then
        assert_eq "1" "0" "validate_change_id rejects W1"
    else
        assert_eq "1" "1" "validate_change_id rejects W1"
    fi
    
    # Test invalid CHG format (missing date)
    if validate_change_id "CHG-invalid"; then
        assert_eq "1" "0" "validate_change_id rejects CHG-invalid"
    else
        assert_eq "1" "1" "validate_change_id rejects CHG-invalid"
    fi
    
    # Test invalid CHG format (uppercase slug)
    if validate_change_id "CHG-20260126-TestFeature"; then
        assert_eq "1" "0" "validate_change_id rejects uppercase slug"
    else
        assert_eq "1" "1" "validate_change_id rejects uppercase slug"
    fi
    
    # Test invalid CHG format (short date)
    if validate_change_id "CHG-2026-test"; then
        assert_eq "1" "0" "validate_change_id rejects short date"
    else
        assert_eq "1" "1" "validate_change_id rejects short date"
    fi
    
    # Test empty string
    if validate_change_id ""; then
        assert_eq "1" "0" "validate_change_id rejects empty string"
    else
        assert_eq "1" "1" "validate_change_id rejects empty string"
    fi
}

test_get_timestamp_format() {
    echo ""
    echo "--- Test: get_timestamp returns ISO-8601 format ---"
    
    . "$COMMON_SH"
    
    timestamp=$(get_timestamp)
    
    # Check format matches ISO-8601: YYYY-MM-DDTHH:MM:SSZ
    if echo "$timestamp" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$'; then
        assert_eq "0" "0" "get_timestamp returns ISO-8601 format ($timestamp)"
    else
        assert_eq "0" "1" "get_timestamp returns ISO-8601 format (got: $timestamp)"
    fi
}

test_get_date_format() {
    echo ""
    echo "--- Test: get_date returns ISO date format ---"
    
    . "$COMMON_SH"
    
    current_date=$(get_date)
    
    # Check format matches YYYY-MM-DD
    if echo "$current_date" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'; then
        assert_eq "0" "0" "get_date returns YYYY-MM-DD format ($current_date)"
    else
        assert_eq "0" "1" "get_date returns YYYY-MM-DD format (got: $current_date)"
    fi
}

test_backup_file() {
    echo ""
    echo "--- Test: backup_file creates backup with timestamp ---"
    
    setup
    . "$COMMON_SH"
    
    # Create a test file
    test_file="${LOG_ROOT}/progress/test-file.md"
    echo "test content" > "$test_file"
    
    # Create backup
    backup_result=$(backup_file "$test_file" "$LOG_ROOT")
    exit_code=$?
    
    assert_eq "0" "$exit_code" "backup_file returns 0 on success"
    
    # Verify backup file exists and has timestamp pattern
    if [ -f "$backup_result" ]; then
        assert_eq "0" "0" "Backup file created at $backup_result"
    else
        assert_eq "0" "1" "Backup file created"
    fi
    
    # Verify backup is in .backup directory
    if echo "$backup_result" | grep -q "progress/.backup/"; then
        assert_eq "0" "0" "Backup file is in .backup directory"
    else
        assert_eq "0" "1" "Backup file is in .backup directory"
    fi
    
    cleanup
}

test_backup_file_missing_source() {
    echo ""
    echo "--- Test: backup_file handles missing source file ---"
    
    setup
    . "$COMMON_SH"
    
    # Try to backup nonexistent file (disable set -e temporarily)
    set +e
    backup_result=$(backup_file "/nonexistent/file.md" "$LOG_ROOT" 2>&1)
    exit_code=$?
    set -e
    
    assert_neq "0" "$exit_code" "backup_file returns non-zero for missing file"
    
    cleanup
}

# ============================================================================
# init-change.sh Tests
# ============================================================================

test_init_creates_file() {
    echo ""
    echo "--- Test: init-change.sh creates progress file ---"
    
    setup
    
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-20260126-test-feature" \
        --log-root "$LOG_ROOT"
    EXIT_CODE=$?
    
    assert_eq "0" "$EXIT_CODE" "init-change.sh exits 0 on success"
    assert_file_exists "$LOG_ROOT/progress/CHG-20260126-test-feature-progress.md" "Progress file created"
    
    cleanup
}

test_init_yaml_structure() {
    echo ""
    echo "--- Test: init-change.sh creates correct YAML structure ---"
    
    setup
    
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-20260126-yaml-test" \
        --log-root "$LOG_ROOT"
    
    progress_file="$LOG_ROOT/progress/CHG-20260126-yaml-test-progress.md"
    
    assert_file_contains "$progress_file" "^---$" "Progress file has YAML frontmatter delimiter"
    assert_file_contains "$progress_file" 'change_id: "CHG-20260126-yaml-test"' "Progress file has change_id field"
    assert_file_contains "$progress_file" 'workstream_id: "CHG-20260126-yaml-test"' "Progress file has workstream_id field"
    assert_file_contains "$progress_file" 'is_hotfix: false' "Progress file has is_hotfix field (default false)"
    assert_file_contains "$progress_file" 'status: "pending"' "Progress file has status field"
    assert_file_contains "$progress_file" 'total_uows: 0' "Progress file has total_uows field"
    assert_file_contains "$progress_file" 'tags: \[progress, incremental\]' "Progress file has tags field"
    
    cleanup
}

test_init_idempotent() {
    echo ""
    echo "--- Test: init-change.sh is idempotent (exit 4) ---"
    
    setup
    
    # First run - should succeed
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-20260126-idempotent-test" \
        --log-root "$LOG_ROOT"
    
    # Second run - should exit with 4
    set +e
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-20260126-idempotent-test" \
        --log-root "$LOG_ROOT" 2>/dev/null
    EXIT_CODE=$?
    set -e
    
    assert_eq "4" "$EXIT_CODE" "init-change.sh exits 4 when file already exists"
    
    cleanup
}

test_init_invalid_change_id() {
    echo ""
    echo "--- Test: init-change.sh rejects invalid change ID (exit 2) ---"
    
    setup
    
    set +e
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "W1" \
        --log-root "$LOG_ROOT" 2>/dev/null
    EXIT_CODE=$?
    set -e
    
    assert_eq "2" "$EXIT_CODE" "init-change.sh exits 2 for invalid change ID (W1)"
    
    set +e
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-invalid" \
        --log-root "$LOG_ROOT" 2>/dev/null
    EXIT_CODE=$?
    set -e
    
    assert_eq "2" "$EXIT_CODE" "init-change.sh exits 2 for invalid change ID (CHG-invalid)"
    
    cleanup
}

test_init_missing_log_root() {
    echo ""
    echo "--- Test: init-change.sh rejects missing log root (exit 3) ---"
    
    set +e
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-20260126-test" \
        --log-root "/nonexistent/path" 2>/dev/null
    EXIT_CODE=$?
    set -e
    
    assert_eq "3" "$EXIT_CODE" "init-change.sh exits 3 for missing log root"
}

test_init_missing_required_args() {
    echo ""
    echo "--- Test: init-change.sh requires arguments (exit 1) ---"
    
    setup
    
    # Missing change-id
    set +e
    "$SCRIPT_DIR/init-change.sh" \
        --log-root "$LOG_ROOT" 2>/dev/null
    EXIT_CODE=$?
    set -e
    
    assert_eq "1" "$EXIT_CODE" "init-change.sh exits 1 for missing --change-id"
    
    # Missing log-root
    set +e
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-20260126-test" 2>/dev/null
    EXIT_CODE=$?
    set -e
    
    assert_eq "1" "$EXIT_CODE" "init-change.sh exits 1 for missing --log-root"
    
    cleanup
}

test_init_dry_run() {
    echo ""
    echo "--- Test: init-change.sh --dry-run doesn't create files ---"
    
    setup
    
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-20260126-dry-run-test" \
        --log-root "$LOG_ROOT" \
        --dry-run > /dev/null
    EXIT_CODE=$?
    
    assert_eq "0" "$EXIT_CODE" "init-change.sh --dry-run exits 0"
    assert_file_not_exists "$LOG_ROOT/progress/CHG-20260126-dry-run-test-progress.md" "--dry-run doesn't create progress file"
    
    cleanup
}

test_init_title_flag() {
    echo ""
    echo "--- Test: init-change.sh --title is honored ---"
    
    setup
    
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-20260126-title-test" \
        --log-root "$LOG_ROOT" \
        --title "Custom Title for Testing"
    
    progress_file="$LOG_ROOT/progress/CHG-20260126-title-test-progress.md"
    
    assert_file_contains "$progress_file" "Custom Title for Testing" "--title flag content appears in file"
    
    cleanup
}

test_init_hotfix_flag() {
    echo ""
    echo "--- Test: init-change.sh --is-hotfix is honored ---"
    
    setup
    
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-20260126-hotfix-test" \
        --log-root "$LOG_ROOT" \
        --is-hotfix
    
    progress_file="$LOG_ROOT/progress/CHG-20260126-hotfix-test-progress.md"
    
    assert_file_contains "$progress_file" "is_hotfix: true" "--is-hotfix flag sets is_hotfix to true"
    
    cleanup
}

test_init_logs_execution() {
    echo ""
    echo "--- Test: init-change.sh logs execution ---"
    
    setup
    
    "$SCRIPT_DIR/init-change.sh" \
        --change-id "CHG-20260126-log-test" \
        --log-root "$LOG_ROOT"
    
    log_file="$LOG_ROOT/meta/script-execution.log.md"
    
    assert_file_exists "$log_file" "Execution log file created"
    assert_file_contains "$log_file" "init-change.sh" "Execution log contains script name"
    assert_file_contains "$log_file" "success" "Execution log contains success result"
    
    cleanup
}

# ============================================================================
# Main
# ============================================================================

echo "===== U01 Integration Tests ====="
echo "Testing: _common.sh and init-change.sh"
echo ""

# _common.sh tests
test_validate_change_id_valid
test_validate_change_id_invalid
test_get_timestamp_format
test_get_date_format
test_backup_file
test_backup_file_missing_source

# init-change.sh tests
test_init_creates_file
test_init_yaml_structure
test_init_idempotent
test_init_invalid_change_id
test_init_missing_log_root
test_init_missing_required_args
test_init_dry_run
test_init_title_flag
test_init_hotfix_flag
test_init_logs_execution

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
