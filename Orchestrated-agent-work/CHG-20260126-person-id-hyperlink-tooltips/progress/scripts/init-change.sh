#!/bin/sh
# init-change.sh — Initialize progress file for a CHG workstream
# POSIX-compatible shell script

set -e

# Get script directory and source common utilities
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
. "${SCRIPT_DIR}/_common.sh"

# ============================================================================
# USAGE
# ============================================================================
usage() {
    cat << 'EOF'
Usage: init-change.sh --change-id <CHANGE_ID> --log-root <LOG_ROOT> [OPTIONS]

Initialize a progress file for a CHG workstream.

Required Arguments:
  --change-id     CHG-YYYYMMDD-<slug> format (e.g., CHG-20260126-my-feature)
  --log-root      Absolute path to change log folder

Optional Arguments:
  --is-hotfix     Flag indicating this is a hotfix change
  --title         Human-readable title for the change summary
  --dry-run       Show what would be created without writing files

Exit Codes:
  0 - Success
  1 - Missing required argument
  2 - Invalid change ID format
  3 - Log root directory doesn't exist
  4 - Progress file already exists

Example:
  ./init-change.sh \
    --change-id "CHG-20260126-person-id-hyperlink-tooltips" \
    --log-root "/path/to/change/folder"
EOF
}

# ============================================================================
# MAIN
# ============================================================================
main() {
    # Parse arguments
    parse_args "$@"
    
    # Extract arguments
    change_id="${ARG_change_id:-}"
    log_root="${ARG_log_root:-}"
    is_hotfix="${ARG_is_hotfix:-false}"
    title="${ARG_title:-}"
    dry_run="${ARG_dry_run:-}"
    
    # Validate required arguments
    if [ -z "$change_id" ]; then
        print_error "Missing required argument: --change-id"
        echo ""
        usage
        exit 1
    fi
    
    if [ -z "$log_root" ]; then
        print_error "Missing required argument: --log-root"
        echo ""
        usage
        exit 1
    fi
    
    # Validate change ID format
    if ! validate_change_id "$change_id"; then
        print_error "Invalid change ID format: $change_id"
        echo "Expected format: CHG-YYYYMMDD-<slug> (e.g., CHG-20260126-my-feature)"
        echo "  - Must start with 'CHG-'"
        echo "  - Followed by 8-digit date (YYYYMMDD)"
        echo "  - Followed by lowercase slug with dashes"
        exit 2
    fi
    
    # Validate log root exists
    if [ ! -d "$log_root" ]; then
        print_error "Log root directory does not exist: $log_root"
        exit 3
    fi
    
    # Define progress file path
    progress_dir="${log_root}/progress"
    progress_file="${progress_dir}/${change_id}-progress.md"
    
    # Check if progress file already exists
    if [ -f "$progress_file" ]; then
        print_info "Progress file already exists: $progress_file"
        print_info "Skipping initialization (idempotent behavior)"
        exit 4
    fi
    
    # Generate timestamps
    current_date=$(get_date)
    current_timestamp=$(get_timestamp)
    
    # Set is_hotfix to boolean string
    if [ "$is_hotfix" = "true" ]; then
        is_hotfix_str="true"
    else
        is_hotfix_str="false"
    fi
    
    # Set default title if not provided
    if [ -z "$title" ]; then
        title="Progress tracking for ${change_id}"
    fi
    
    # Build progress file content
    progress_content="---
tags: [progress, incremental]
change_id: \"${change_id}\"
workstream_id: \"${change_id}\"
is_hotfix: ${is_hotfix_str}
created: \"${current_date}\"
updated: \"${current_date}\"
log_root: \"${log_root}\"
planning_folder: \"${log_root}/planning/\"
links:
  intent: \"[[planning/00-change-intent]]\"
  triage: \"[[planning/01-triage]]\"
  impact: \"[[planning/02-impact-analysis]]\"
  micro_plan: \"[[planning/03-incremental-micro-plan]]\"
  decomposition: \"[[planning/04-work-decomposer-output]]\"
status: \"pending\"
completion:
  total_uows: 0
  done_uows: 0
  percent: 0
---

# Progress — ${change_id}

## Summary

${title}

## Units of Work

_(Units of work will be added by the work decomposer)_

## Blockers

_(none)_

## Status History (Workstream-Level)

- ${current_timestamp} — Progress file created
"

    # Dry run mode
    if [ "$dry_run" = "true" ]; then
        print_info "=== DRY RUN MODE ==="
        print_info ""
        print_info "Would create file: $progress_file"
        print_info ""
        print_info "=== FILE CONTENT ==="
        echo "$progress_content"
        print_info "=== END DRY RUN ==="
        exit 0
    fi
    
    # Create progress directory if needed
    if [ ! -d "$progress_dir" ]; then
        mkdir -p "$progress_dir"
    fi
    
    # Write progress file
    echo "$progress_content" > "$progress_file"
    
    # Log execution
    log_execution "init-change.sh" "--change-id ${change_id} --log-root ${log_root}" "success" "$log_root" "Created progress file: ${progress_file}"
    
    print_info "Created progress file: $progress_file"
    exit 0
}

# Run main function
main "$@"
