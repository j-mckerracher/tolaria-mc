#!/bin/sh
# update-project-for-change.sh — Update project-level aggregation file for CHG workstream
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

Update project-level aggregation file for a CHG workstream.

Required:
  --change-id <ID>       CHG-YYYYMMDD-<slug> format
  --log-root <PATH>      Absolute path to change log folder
  --status <STATUS>      Workstream status
  --done <N>             Number of completed UoWs
  --total <M>            Total number of UoWs

Optional:
  --project-path <PATH>  Path to project-progress.md (default: ./project-progress.md)
  --dry-run              Show changes without writing

Exit codes:
  0 — Success (or graceful skip if project-progress.md not found)
  1 — Missing required argument
EOF
}

# ============================================================================
# CALCULATE_PERCENT: Calculate completion percentage
# ============================================================================
calculate_percent() {
    done_count="$1"
    total_count="$2"
    if [ "$total_count" -eq 0 ]; then
        echo "0"
    else
        # POSIX-compatible integer math
        echo $(( (done_count * 100) / total_count ))
    fi
}

# ============================================================================
# MAIN
# ============================================================================

# Parse arguments
parse_args "$@"

# Extract arguments
CHANGE_ID="${ARG_change_id:-}"
LOG_ROOT="${ARG_log_root:-}"
STATUS="${ARG_status:-}"
DONE="${ARG_done:-}"
TOTAL="${ARG_total:-}"
PROJECT_PATH="${ARG_project_path:-./project-progress.md}"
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

if [ -z "$STATUS" ]; then
    print_error "Missing required argument: --status"
    usage
    exit 1
fi

if [ -z "$DONE" ]; then
    print_error "Missing required argument: --done"
    usage
    exit 1
fi

if [ -z "$TOTAL" ]; then
    print_error "Missing required argument: --total"
    usage
    exit 1
fi

# Validate numeric values
if ! echo "$DONE" | grep -qE '^[0-9]+$'; then
    print_error "--done must be a non-negative integer"
    exit 1
fi

if ! echo "$TOTAL" | grep -qE '^[0-9]+$'; then
    print_error "--total must be a non-negative integer"
    exit 1
fi

# Check if project-progress.md exists - graceful skip if not found
if [ ! -f "$PROJECT_PATH" ]; then
    print_info "Warning: project-progress.md not found at: $PROJECT_PATH"
    print_info "Skipping project aggregation update (exit 0)"
    
    # Log execution even on skip
    if [ "$DRY_RUN" != "true" ]; then
        log_execution "update-project-for-change.sh" \
            "--change-id $CHANGE_ID --status $STATUS --done $DONE --total $TOTAL --project-path $PROJECT_PATH" \
            "skipped" "$LOG_ROOT" "project-progress.md not found"
    fi
    
    exit 0
fi

# Calculate percentage
PERCENT=$(calculate_percent "$DONE" "$TOTAL")

# Build progress link
PROGRESS_LINK="[[${LOG_ROOT}/progress/${CHANGE_ID}-progress]]"

# Build table entry
TABLE_ENTRY="| ${CHANGE_ID} | ${STATUS} | ${DONE}/${TOTAL} (${PERCENT}%) | ${PROGRESS_LINK} |"

# Create temporary file for modifications
TEMP_FILE=$(mktemp)
trap 'rm -f "$TEMP_FILE" "${TEMP_FILE}.new"' EXIT

# Copy original file
cp "$PROJECT_PATH" "$TEMP_FILE"

# Check if ## Incremental Changes section exists
if grep -q "^## Incremental Changes" "$TEMP_FILE"; then
    # Section exists - update or add entry
    SECTION_EXISTS=true
else
    # Section does not exist - need to create it
    SECTION_EXISTS=false
fi

# Check if entry for this change ID already exists
if grep -q "| ${CHANGE_ID} |" "$TEMP_FILE"; then
    ENTRY_EXISTS=true
else
    ENTRY_EXISTS=false
fi

if [ "$SECTION_EXISTS" = "false" ]; then
    # Append new section at end of file
    cat >> "$TEMP_FILE" <<EOF

## Incremental Changes

| Change ID | Status | Progress | Link |
|-----------|--------|----------|------|
${TABLE_ENTRY}
EOF
elif [ "$ENTRY_EXISTS" = "true" ]; then
    # Update existing entry using awk for safer handling of special characters
    awk -v change_id="$CHANGE_ID" -v new_entry="$TABLE_ENTRY" '
    {
        if (index($0, "| " change_id " |") > 0) {
            print new_entry
        } else {
            print
        }
    }
    ' "$TEMP_FILE" > "${TEMP_FILE}.new"
    mv "${TEMP_FILE}.new" "$TEMP_FILE"
else
    # Section exists but no entry for this change - add entry after table header
    awk -v entry="$TABLE_ENTRY" '
    BEGIN { in_section = 0; table_header_seen = 0; entry_added = 0 }
    
    /^## Incremental Changes/ {
        in_section = 1
        print
        next
    }
    
    # Detect table header separator line (|---|---|---|---|)
    in_section && /^\|[-|]+\|$/ {
        table_header_seen = 1
        print
        next
    }
    
    # After header separator, add our entry before any existing entries
    in_section && table_header_seen && !entry_added {
        # If this is an empty line or another table row or section header
        if (/^$/ || /^## / || /^\| /) {
            # Add our entry first
            print entry
            entry_added = 1
        }
    }
    
    # Handle next section - make sure entry is added before
    in_section && /^## / && !/^## Incremental Changes/ {
        if (!entry_added) {
            print entry
            entry_added = 1
        }
        in_section = 0
    }
    
    { print }
    
    END {
        # If we reached end of file without adding entry
        if (in_section && !entry_added) {
            print entry
        }
    }
    ' "$TEMP_FILE" > "${TEMP_FILE}.new"
    mv "${TEMP_FILE}.new" "$TEMP_FILE"
fi

# Show diff if dry-run, otherwise write changes
if [ "$DRY_RUN" = "true" ]; then
    print_info "=== DRY RUN — Changes that would be made ==="
    diff -u "$PROJECT_PATH" "$TEMP_FILE" || true
    print_info "=== End of dry run ==="
else
    # Write changes
    cp "$TEMP_FILE" "$PROJECT_PATH"
    
    # Log execution
    log_execution "update-project-for-change.sh" \
        "--change-id $CHANGE_ID --status $STATUS --done $DONE --total $TOTAL --project-path $PROJECT_PATH" \
        "success" "$LOG_ROOT" \
        "Updated project aggregation: ${CHANGE_ID} → ${STATUS} (${DONE}/${TOTAL})"
    
    if [ "$SECTION_EXISTS" = "false" ]; then
        print_info "Created '## Incremental Changes' section and added entry for $CHANGE_ID"
    elif [ "$ENTRY_EXISTS" = "true" ]; then
        print_info "Updated existing entry for $CHANGE_ID"
    else
        print_info "Added new entry for $CHANGE_ID to '## Incremental Changes' section"
    fi
fi

exit 0
