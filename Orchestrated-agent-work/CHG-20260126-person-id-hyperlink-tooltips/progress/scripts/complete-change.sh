#!/bin/sh
# complete-change.sh — Mark a CHG workstream as complete
# POSIX-compatible shell script
#
# Usage:
#   ./complete-change.sh --change-id <CHANGE_ID> --log-root <LOG_ROOT> [--force] [--dry-run]
#
# Exit Codes:
#   0 - Success
#   1 - Missing required argument
#   2 - Progress file not found
#   3 - Not all UoWs are done (and --force not provided)

set -e

# Get script directory and source common utilities
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "${SCRIPT_DIR}/_common.sh"

# ============================================================================
# USAGE
# ============================================================================
print_usage() {
    cat << 'EOF'
Usage: complete-change.sh --change-id <CHANGE_ID> --log-root <LOG_ROOT> [OPTIONS]

Mark a CHG workstream as complete.

Required:
  --change-id    CHG-YYYYMMDD-<slug> format
  --log-root     Absolute path to change log folder

Options:
  --force        Complete even if not all UoWs are done (with warning)
  --dry-run      Show what would change without writing

Exit Codes:
  0 - Success
  1 - Missing required argument
  2 - Progress file not found
  3 - Not all UoWs are done (and --force not provided)
EOF
}

# ============================================================================
# MAIN
# ============================================================================

# Parse arguments
parse_args "$@"

# Extract parsed values
CHANGE_ID="${ARG_change_id:-}"
LOG_ROOT="${ARG_log_root:-}"
FORCE="${ARG_force:-false}"
DRY_RUN="${ARG_dry_run:-false}"

# Validate required arguments
if [ -z "$CHANGE_ID" ]; then
    print_error "Missing required argument: --change-id"
    print_usage
    exit 1
fi

if [ -z "$LOG_ROOT" ]; then
    print_error "Missing required argument: --log-root"
    print_usage
    exit 1
fi

# Validate change ID format
if ! validate_change_id "$CHANGE_ID"; then
    print_error "Invalid change ID format: $CHANGE_ID"
    print_error "Expected format: CHG-YYYYMMDD-<slug> (e.g., CHG-20260126-my-change)"
    exit 1
fi

# Construct progress file path
PROGRESS_FILE="${LOG_ROOT}/progress/${CHANGE_ID}-progress.md"

# Check if progress file exists
if [ ! -f "$PROGRESS_FILE" ]; then
    print_error "Progress file not found: $PROGRESS_FILE"
    exit 2
fi

# ============================================================================
# COUNT UoWs AND CHECK STATES
# ============================================================================

# Count total UoWs (lines matching "### U[0-9]")
TOTAL_UOWS=$(grep -cE '^### U[0-9]+' "$PROGRESS_FILE" || echo "0")

# Extract UoW sections and their states
INCOMPLETE_UOWS=""
DONE_COUNT=0

# Get all UoW headers and their states
while IFS= read -r line; do
    if echo "$line" | grep -qE '^### U[0-9]+'; then
        current_unit=$(echo "$line" | sed 's/^### \(U[0-9]*\).*/\1/')
    fi
    if echo "$line" | grep -qE '^- \*\*State:\*\*'; then
        state=$(echo "$line" | sed 's/.*\*\*State:\*\* *//')
        if [ "$state" = "done" ]; then
            DONE_COUNT=$((DONE_COUNT + 1))
        else
            if [ -n "$INCOMPLETE_UOWS" ]; then
                INCOMPLETE_UOWS="${INCOMPLETE_UOWS}\n  - ${current_unit}: ${state}"
            else
                INCOMPLETE_UOWS="  - ${current_unit}: ${state}"
            fi
        fi
    fi
done < "$PROGRESS_FILE"

# Check if all UoWs are done
if [ "$DONE_COUNT" -lt "$TOTAL_UOWS" ]; then
    if [ "$FORCE" != "true" ]; then
        print_error "Not all UoWs are done ($DONE_COUNT/$TOTAL_UOWS complete)"
        echo "Incomplete UoWs:"
        printf "%b\n" "$INCOMPLETE_UOWS"
        echo ""
        echo "Use --force to complete anyway (with warning logged)"
        exit 3
    else
        print_info "WARNING: Force-completing with incomplete UoWs ($DONE_COUNT/$TOTAL_UOWS)"
        printf "Incomplete UoWs:\n%b\n" "$INCOMPLETE_UOWS"
    fi
fi

# ============================================================================
# PREPARE UPDATES
# ============================================================================

TIMESTAMP=$(get_timestamp)
CURRENT_DATE=$(get_date)

# Show dry-run info
if [ "$DRY_RUN" = "true" ]; then
    print_info "=== DRY RUN MODE ==="
    print_info "Would update: $PROGRESS_FILE"
    print_info ""
    print_info "Changes:"
    print_info "  - Set status: done"
    print_info "  - Set completion.percent: 100"
    print_info "  - Set completion.done_uows: $TOTAL_UOWS"
    print_info "  - Set updated: $CURRENT_DATE"
    print_info "  - Append to Status History: $TIMESTAMP — Workstream completed"
    if [ "$FORCE" = "true" ] && [ "$DONE_COUNT" -lt "$TOTAL_UOWS" ]; then
        print_info "  - WARNING: Force completion with $DONE_COUNT/$TOTAL_UOWS UoWs done"
    fi
    print_info "  - Mark any active blockers as resolved"
    print_info ""
    print_info "Backup would be created before modification"
    
    log_execution "complete-change.sh" "--change-id $CHANGE_ID --log-root $LOG_ROOT --dry-run" "dry-run" "$LOG_ROOT" "Would complete workstream"
    exit 0
fi

# ============================================================================
# CREATE BACKUP
# ============================================================================

BACKUP_PATH=$(backup_file "$PROGRESS_FILE" "$LOG_ROOT")
if [ $? -ne 0 ]; then
    print_error "Failed to create backup"
    exit 1
fi
print_info "Backup created: $BACKUP_PATH"

# ============================================================================
# APPLY UPDATES
# ============================================================================

# Create temp file for atomic write
TEMP_FILE="${PROGRESS_FILE}.tmp"
cp "$PROGRESS_FILE" "$TEMP_FILE"

# Update frontmatter status to done
sed -i.bak 's/^status: .*/status: "done"/' "$TEMP_FILE" 2>/dev/null || \
    sed -i '' 's/^status: .*/status: "done"/' "$TEMP_FILE"

# Update completion.percent to 100
sed -i.bak 's/^  percent: .*/  percent: 100/' "$TEMP_FILE" 2>/dev/null || \
    sed -i '' 's/^  percent: .*/  percent: 100/' "$TEMP_FILE"

# Update completion.done_uows to total
sed -i.bak "s/^  done_uows: .*/  done_uows: $TOTAL_UOWS/" "$TEMP_FILE" 2>/dev/null || \
    sed -i '' "s/^  done_uows: .*/  done_uows: $TOTAL_UOWS/" "$TEMP_FILE"

# Update the updated: field
sed -i.bak "s/^updated: .*/updated: \"$CURRENT_DATE\"/" "$TEMP_FILE" 2>/dev/null || \
    sed -i '' "s/^updated: .*/updated: \"$CURRENT_DATE\"/" "$TEMP_FILE"

# Update Summary section status
sed -i.bak 's/^\(- \*\*Status:\*\*\) .*/\1 done/' "$TEMP_FILE" 2>/dev/null || \
    sed -i '' 's/^\(- \*\*Status:\*\*\) .*/\1 done/' "$TEMP_FILE"

# Update Summary section completion
sed -i.bak "s/^\(- \*\*Completion:\*\*\) .*/\1 $TOTAL_UOWS\/$TOTAL_UOWS (100%)/" "$TEMP_FILE" 2>/dev/null || \
    sed -i '' "s/^\(- \*\*Completion:\*\*\) .*/\1 $TOTAL_UOWS\/$TOTAL_UOWS (100%)/" "$TEMP_FILE"

# Mark blockers as resolved (replace "(none)" is fine, otherwise add resolved note)
if grep -q "^## Blockers" "$TEMP_FILE"; then
    # Check if there are active blockers (lines after ## Blockers that aren't (none) or empty)
    IN_BLOCKERS=false
    BLOCKERS_CONTENT=""
    while IFS= read -r line; do
        if echo "$line" | grep -qE '^## Blockers'; then
            IN_BLOCKERS=true
            continue
        fi
        if [ "$IN_BLOCKERS" = "true" ]; then
            if echo "$line" | grep -qE '^## '; then
                break
            fi
            if [ -n "$line" ] && [ "$line" != "(none)" ]; then
                BLOCKERS_CONTENT="yes"
                break
            fi
        fi
    done < "$TEMP_FILE"
    
    if [ "$BLOCKERS_CONTENT" = "yes" ]; then
        # Append resolved note to Blockers section
        sed -i.bak "/^## Blockers/a\\
\\
> **Note:** All blockers marked as resolved on $TIMESTAMP (workstream completed)" "$TEMP_FILE" 2>/dev/null || \
        sed -i '' "/^## Blockers/a\\
\\
> **Note:** All blockers marked as resolved on $TIMESTAMP (workstream completed)" "$TEMP_FILE"
    fi
fi

# Append to Status History section
COMPLETION_NOTE="$TIMESTAMP — Workstream completed"
if [ "$FORCE" = "true" ] && [ "$DONE_COUNT" -lt "$TOTAL_UOWS" ]; then
    COMPLETION_NOTE="$TIMESTAMP — Workstream completed (forced: $DONE_COUNT/$TOTAL_UOWS UoWs done)"
fi

# Find Status History section and append
if grep -q "^## Status History" "$TEMP_FILE"; then
    # Add entry after the Status History header line
    sed -i.bak "/^## Status History/a\\
- $COMPLETION_NOTE" "$TEMP_FILE" 2>/dev/null || \
    sed -i '' "/^## Status History/a\\
- $COMPLETION_NOTE" "$TEMP_FILE"
fi

# Clean up backup files from sed
rm -f "${TEMP_FILE}.bak"

# Atomic move
mv "$TEMP_FILE" "$PROGRESS_FILE"

# ============================================================================
# LOG AND REPORT
# ============================================================================

if [ "$FORCE" = "true" ] && [ "$DONE_COUNT" -lt "$TOTAL_UOWS" ]; then
    log_execution "complete-change.sh" "--change-id $CHANGE_ID --log-root $LOG_ROOT --force" "success (forced)" "$LOG_ROOT" "Completed with $DONE_COUNT/$TOTAL_UOWS UoWs done"
else
    log_execution "complete-change.sh" "--change-id $CHANGE_ID --log-root $LOG_ROOT" "success" "$LOG_ROOT" "All $TOTAL_UOWS UoWs complete"
fi

print_info "✓ Workstream completed successfully"
print_info "  Status: done"
print_info "  Completion: $TOTAL_UOWS/$TOTAL_UOWS (100%)"
print_info "  Updated: $PROGRESS_FILE"

exit 0
