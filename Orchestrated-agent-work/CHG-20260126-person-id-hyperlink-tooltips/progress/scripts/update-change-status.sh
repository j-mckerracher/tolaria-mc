#!/bin/sh
# update-change-status.sh — Update a UoW's status within a CHG progress file
# POSIX-compatible shell script

set -e

# Determine script directory and source common utilities
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "${SCRIPT_DIR}/_common.sh"

# Valid status values
VALID_STATUSES="pending assigned in_progress ready_for_review code_review_approved code_review_rejected integration_tests_written integration_tests_passed integration_tests_failed qa_approved qa_rejected done blocked"

# ============================================================================
# USAGE: Print help message
# ============================================================================
usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Update a Unit of Work's status within a CHG progress file.

Required:
  --change-id <ID>     CHG-YYYYMMDD-<slug> format
  --unit <UNIT_ID>     Unit ID (e.g., U01, U02)
  --status <STATUS>    New status (see below)
  --log-root <PATH>    Absolute path to change log folder

Optional:
  --note <NOTE>        Note for history entry
  --dry-run            Show changes without writing

Valid statuses:
  pending, assigned, in_progress, ready_for_review,
  code_review_approved, code_review_rejected,
  integration_tests_written, integration_tests_passed, integration_tests_failed,
  qa_approved, qa_rejected, done, blocked

Exit codes:
  0 — Success
  1 — Missing required argument
  2 — Progress file not found
  3 — Unit ID not found
  4 — Invalid status value
EOF
}

# ============================================================================
# VALIDATE_STATUS: Check if status is in valid list
# ============================================================================
validate_status() {
    status="$1"
    for valid in $VALID_STATUSES; do
        if [ "$status" = "$valid" ]; then
            return 0
        fi
    done
    return 1
}

# ============================================================================
# FIND_UNIT_LINE: Find line number of UoW section
# Returns line number or empty if not found
# ============================================================================
find_unit_line() {
    file="$1"
    unit_id="$2"
    # Pattern: ### U{NN} (with optional —, :, or space after)
    grep -n "^### ${unit_id}" "$file" 2>/dev/null | head -1 | cut -d: -f1
}

# ============================================================================
# GET_AVAILABLE_UNITS: List available unit IDs
# ============================================================================
get_available_units() {
    file="$1"
    grep -E "^### U[0-9]+" "$file" 2>/dev/null | sed 's/^### //' | sed 's/ .*//' | tr '\n' ' '
}

# ============================================================================
# COUNT_TOTAL_UOWS: Count total UoWs in file
# ============================================================================
count_total_uows() {
    file="$1"
    grep -c "^### U[0-9]" "$file" 2>/dev/null || echo "0"
}

# ============================================================================
# COUNT_DONE_UOWS: Count UoWs with done status
# ============================================================================
count_done_uows() {
    file="$1"
    grep -c "^- \*\*State:\*\* done" "$file" 2>/dev/null || echo "0"
}

# ============================================================================
# MAIN
# ============================================================================

# Parse arguments
parse_args "$@"

# Extract arguments
CHANGE_ID="${ARG_change_id:-}"
UNIT_ID="${ARG_unit:-}"
STATUS="${ARG_status:-}"
LOG_ROOT="${ARG_log_root:-}"
NOTE="${ARG_note:-}"
DRY_RUN="${ARG_dry_run:-false}"

# Validate required arguments
if [ -z "$CHANGE_ID" ]; then
    print_error "Missing required argument: --change-id"
    usage
    exit 1
fi

if [ -z "$UNIT_ID" ]; then
    print_error "Missing required argument: --unit"
    usage
    exit 1
fi

if [ -z "$STATUS" ]; then
    print_error "Missing required argument: --status"
    usage
    exit 1
fi

if [ -z "$LOG_ROOT" ]; then
    print_error "Missing required argument: --log-root"
    usage
    exit 1
fi

# Validate status
if ! validate_status "$STATUS"; then
    print_error "Invalid status: $STATUS"
    echo "Valid statuses: $VALID_STATUSES" >&2
    exit 4
fi

# Build progress file path
PROGRESS_FILE="${LOG_ROOT}/progress/${CHANGE_ID}-progress.md"

# Check if progress file exists
if [ ! -f "$PROGRESS_FILE" ]; then
    print_error "Progress file not found: $PROGRESS_FILE"
    exit 2
fi

# Find unit section
UNIT_LINE=$(find_unit_line "$PROGRESS_FILE" "$UNIT_ID")
if [ -z "$UNIT_LINE" ]; then
    available=$(get_available_units "$PROGRESS_FILE")
    print_error "Unit ID not found: $UNIT_ID"
    echo "Available units: $available" >&2
    exit 3
fi

# Create temporary file for modifications
TEMP_FILE=$(mktemp)
trap 'rm -f "$TEMP_FILE"' EXIT

# Copy original file
cp "$PROGRESS_FILE" "$TEMP_FILE"

# Get timestamp for history entry
TIMESTAMP=$(get_timestamp)
CURRENT_DATE=$(get_date)

# Build history entry
if [ -n "$NOTE" ]; then
    HISTORY_ENTRY="  - ${TIMESTAMP} — ${STATUS} (${NOTE})"
else
    HISTORY_ENTRY="  - ${TIMESTAMP} — ${STATUS}"
fi

# Process the file using awk for precise section editing
awk -v unit_id="$UNIT_ID" \
    -v new_status="$STATUS" \
    -v history_entry="$HISTORY_ENTRY" \
    -v current_date="$CURRENT_DATE" \
'
BEGIN { 
    in_unit = 0
    in_history = 0
    found_unit = 0
    history_added = 0
    state_updated = 0
}

# Update frontmatter updated field
/^updated:/ {
    print "updated: \"" current_date "\""
    next
}

# Detect start of target unit section
/^### / {
    # If we were in history section, we need to check if history was added
    if (in_unit && in_history && !history_added) {
        print history_entry
        history_added = 1
    }
    in_history = 0
    
    if ($0 ~ "^### " unit_id) {
        in_unit = 1
        found_unit = 1
    } else {
        in_unit = 0
    }
    print
    next
}

# When in target unit, update state line
in_unit && /^- \*\*State:\*\*/ {
    print "- **State:** " new_status
    state_updated = 1
    next
}

# Detect history section within target unit
in_unit && /^- \*\*History:\*\*/ {
    in_history = 1
    print
    next
}

# If in history and see next section marker or blank line before new section
in_unit && in_history && /^$/ {
    if (!history_added) {
        print history_entry
        history_added = 1
    }
    print
    in_history = 0
    next
}

# If in history and see next bullet at same level (new section or end of unit)
in_unit && in_history && /^### / {
    if (!history_added) {
        print history_entry
        history_added = 1
    }
    in_history = 0
    in_unit = 0
    print
    next
}

{ print }

END {
    # If file ended while still in history section
    if (in_history && !history_added) {
        print history_entry
    }
}
' "$TEMP_FILE" > "${TEMP_FILE}.new"

mv "${TEMP_FILE}.new" "$TEMP_FILE"

# If status is done, recalculate completion metrics
if [ "$STATUS" = "done" ]; then
    total=$(count_total_uows "$TEMP_FILE")
    done_count=$(count_done_uows "$TEMP_FILE")
    if [ "$total" -gt 0 ]; then
        percent=$((done_count * 100 / total))
    else
        percent=0
    fi
    
    # Update completion fields in YAML frontmatter
    sed -i.bak "s/^  done_uows:.*/  done_uows: ${done_count}/" "$TEMP_FILE"
    sed -i.bak "s/^  percent:.*/  percent: ${percent}/" "$TEMP_FILE"
    
    # Update summary completion line
    sed -i.bak "s/^- \*\*Completion:\*\*.*/- **Completion:** ${done_count}\/${total} (${percent}%)/" "$TEMP_FILE"
    
    rm -f "${TEMP_FILE}.bak"
fi

# Show diff if dry-run, otherwise write changes
if [ "$DRY_RUN" = "true" ]; then
    print_info "=== DRY RUN — Changes that would be made ==="
    diff -u "$PROGRESS_FILE" "$TEMP_FILE" || true
    print_info "=== End of dry run ==="
else
    # Create backup before modifying
    backup_path=$(backup_file "$PROGRESS_FILE" "$LOG_ROOT")
    print_info "Backup created: $backup_path"
    
    # Write changes
    cp "$TEMP_FILE" "$PROGRESS_FILE"
    
    # Log execution
    args="--change-id $CHANGE_ID --unit $UNIT_ID --status $STATUS --log-root $LOG_ROOT"
    if [ -n "$NOTE" ]; then
        args="$args --note \"$NOTE\""
    fi
    log_execution "update-change-status.sh" "$args" "success" "$LOG_ROOT" "Updated $UNIT_ID to $STATUS"
    
    print_info "Successfully updated $UNIT_ID to $STATUS"
fi

exit 0
