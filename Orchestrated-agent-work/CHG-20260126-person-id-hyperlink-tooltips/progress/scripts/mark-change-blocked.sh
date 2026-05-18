#!/bin/sh
# mark-change-blocked.sh — Record a blocker for a CHG workstream or specific UoW
# POSIX-compatible shell script

set -e

# Determine script directory and source common utilities
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "${SCRIPT_DIR}/_common.sh"

# ============================================================================
# USAGE: Print help message
# ============================================================================
usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Record a blocker for a CHG workstream or specific UoW.

Required:
  --change-id <ID>       CHG-YYYYMMDD-<slug> format
  --log-root <PATH>      Absolute path to change log folder
  --blocker <DESC>       Description of the blocker
  --resolution <DESC>    What is required to resolve

Optional:
  --unit <UNIT_ID>       Unit ID for unit-level blocker (e.g., U01, U02)
  --dry-run              Show changes without writing

Exit codes:
  0 — Success
  1 — Missing required argument
  2 — Progress file not found
  3 — Unit ID not found (if --unit provided)
EOF
}

# ============================================================================
# FIND_UNIT_LINE: Find line number of UoW section
# Returns line number or empty if not found
# ============================================================================
find_unit_line() {
    file="$1"
    unit_id="$2"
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
# MAIN
# ============================================================================

# Parse arguments
parse_args "$@"

# Extract arguments
CHANGE_ID="${ARG_change_id:-}"
LOG_ROOT="${ARG_log_root:-}"
BLOCKER="${ARG_blocker:-}"
RESOLUTION="${ARG_resolution:-}"
UNIT_ID="${ARG_unit:-}"
DRY_RUN="${ARG_dry_run:-false}"

# Validate required arguments
if [ -z "$CHANGE_ID" ]; then
    print_error "Missing required argument: --change-id"
    usage
    exit 1
fi

if [ -z "$LOG_ROOT" ]; then
    print_error "Missing required argument: --log-root"
    usage
    exit 1
fi

if [ -z "$BLOCKER" ]; then
    print_error "Missing required argument: --blocker"
    usage
    exit 1
fi

if [ -z "$RESOLUTION" ]; then
    print_error "Missing required argument: --resolution"
    usage
    exit 1
fi

# Build progress file path
PROGRESS_FILE="${LOG_ROOT}/progress/${CHANGE_ID}-progress.md"

# Check if progress file exists
if [ ! -f "$PROGRESS_FILE" ]; then
    print_error "Progress file not found: $PROGRESS_FILE"
    exit 2
fi

# If unit is specified, validate it exists
if [ -n "$UNIT_ID" ]; then
    UNIT_LINE=$(find_unit_line "$PROGRESS_FILE" "$UNIT_ID")
    if [ -z "$UNIT_LINE" ]; then
        available=$(get_available_units "$PROGRESS_FILE")
        print_error "Unit ID not found: $UNIT_ID"
        echo "Available units: $available" >&2
        exit 3
    fi
fi

# Create temporary file for modifications
TEMP_FILE=$(mktemp)
trap 'rm -f "$TEMP_FILE"' EXIT

# Copy original file
cp "$PROGRESS_FILE" "$TEMP_FILE"

# Get timestamp for entries
TIMESTAMP=$(get_timestamp)
CURRENT_DATE=$(get_date)

# Build blocker entry
if [ -n "$UNIT_ID" ]; then
    BLOCKER_ENTRY="- ${TIMESTAMP} — [${UNIT_ID}] **Blocker:** ${BLOCKER} | **Resolution required:** ${RESOLUTION}"
    STATUS_ENTRY="- ${TIMESTAMP} — ${UNIT_ID} blocked: ${BLOCKER}"
else
    BLOCKER_ENTRY="- ${TIMESTAMP} — **Blocker:** ${BLOCKER} | **Resolution required:** ${RESOLUTION}"
    STATUS_ENTRY="- ${TIMESTAMP} — Workstream blocked: ${BLOCKER}"
fi

# Process the file using awk for precise section editing
awk -v unit_id="$UNIT_ID" \
    -v blocker_entry="$BLOCKER_ENTRY" \
    -v status_entry="$STATUS_ENTRY" \
    -v current_date="$CURRENT_DATE" \
    -v timestamp="$TIMESTAMP" \
'
BEGIN { 
    in_unit = 0
    in_unit_history = 0
    in_blockers = 0
    in_status_history = 0
    blocker_added = 0
    status_added = 0
    unit_state_updated = 0
    unit_history_added = 0
}

# Update frontmatter updated field
/^updated:/ {
    print "updated: \"" current_date "\""
    next
}

# Detect start of target unit section (for unit-level blockers)
/^### / {
    # If we were in unit history section, add entry if not added
    if (in_unit && in_unit_history && !unit_history_added && unit_id != "") {
        print "  - " timestamp " — blocked"
        unit_history_added = 1
    }
    in_unit_history = 0
    
    if (unit_id != "" && $0 ~ "^### " unit_id) {
        in_unit = 1
    } else {
        in_unit = 0
    }
    print
    next
}

# When in target unit, update state line to blocked
in_unit && /^- \*\*State:\*\*/ && unit_id != "" {
    print "- **State:** blocked"
    unit_state_updated = 1
    next
}

# Detect history section within target unit
in_unit && /^- \*\*History:\*\*/ {
    in_unit_history = 1
    print
    next
}

# If in unit history and see next section marker or blank line
in_unit && in_unit_history && /^$/ {
    if (!unit_history_added && unit_id != "") {
        print "  - " timestamp " — blocked"
        unit_history_added = 1
    }
    print
    in_unit_history = 0
    next
}

# Detect ## Blockers section
/^## Blockers/ {
    in_blockers = 1
    print
    next
}

# In blockers section - look for (none) or first blocker or next section
in_blockers {
    if (/^\(none\)/) {
        # Replace (none) with our blocker entry
        print blocker_entry
        blocker_added = 1
        in_blockers = 0
        next
    } else if (/^## /) {
        # Hit next section, insert blocker before it if not added
        if (!blocker_added) {
            print blocker_entry
            print ""
            blocker_added = 1
        }
        in_blockers = 0
        print
        next
    } else if (/^- [0-9]/) {
        # Existing blocker entry - just print it
        print
        next
    } else if (/^$/ && !blocker_added) {
        # Empty line in blockers section - add entry before next section
        # Keep going
        print
        next
    } else {
        print
        next
    }
}

# Detect ## Status History section
/^## Status History/ {
    in_status_history = 1
    print
    next
}

# In status history section
in_status_history {
    if (/^## /) {
        # Hit next section, insert status entry before it
        if (!status_added) {
            print status_entry
            print ""
            status_added = 1
        }
        in_status_history = 0
        print
        next
    } else if (/^$/ && !status_added) {
        # Empty line - add entry
        print status_entry
        status_added = 1
        print
        in_status_history = 0
        next
    }
    print
    next
}

{ print }

END {
    # If file ended while still in relevant sections
    if (in_unit_history && !unit_history_added && unit_id != "") {
        print "  - " timestamp " — blocked"
    }
    if (!blocker_added) {
        # Should not happen if file is well-formed
    }
    if (!status_added) {
        # Append at end if status history section runs to end
        print status_entry
    }
}
' "$TEMP_FILE" > "${TEMP_FILE}.new"

mv "${TEMP_FILE}.new" "$TEMP_FILE"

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
    args="--change-id $CHANGE_ID --log-root $LOG_ROOT --blocker \"$BLOCKER\" --resolution \"$RESOLUTION\""
    if [ -n "$UNIT_ID" ]; then
        args="$args --unit $UNIT_ID"
    fi
    if [ -n "$UNIT_ID" ]; then
        log_execution "mark-change-blocked.sh" "$args" "success" "$LOG_ROOT" "Marked $UNIT_ID as blocked"
    else
        log_execution "mark-change-blocked.sh" "$args" "success" "$LOG_ROOT" "Added workstream-level blocker"
    fi
    
    if [ -n "$UNIT_ID" ]; then
        print_info "Successfully marked $UNIT_ID as blocked"
    else
        print_info "Successfully added workstream-level blocker"
    fi
fi

exit 0
