#!/bin/sh
# _common.sh — Shared utilities for CHG progress scripts
# POSIX-compatible shell functions

# ============================================================================
# PARSE_ARGS: Parse command-line arguments
# Supports --key=value and --key value formats
# Sets variables: ARG_<key> for each argument
# Usage: parse_args "$@"
# ============================================================================
parse_args() {
    while [ $# -gt 0 ]; do
        case "$1" in
            --*=*)
                # Handle --key=value format
                key=$(echo "$1" | sed 's/^--//; s/=.*//' | tr '-' '_')
                value=$(echo "$1" | sed 's/^[^=]*=//')
                eval "ARG_${key}=\"\${value}\""
                shift
                ;;
            --*)
                # Handle --key value format or flags
                key=$(echo "$1" | sed 's/^--//' | tr '-' '_')
                shift
                if [ $# -gt 0 ] && [ "${1#--}" = "$1" ]; then
                    # Next arg doesn't start with --, treat as value
                    eval "ARG_${key}=\"\$1\""
                    shift
                else
                    # Flag without value
                    eval "ARG_${key}=\"true\""
                fi
                ;;
            *)
                shift
                ;;
        esac
    done
}

# ============================================================================
# VALIDATE_CHANGE_ID: Validate CHG-YYYYMMDD-<slug> format
# Returns: 0 if valid, 1 if invalid
# Usage: validate_change_id "CHG-20260126-my-change"
# ============================================================================
validate_change_id() {
    change_id="$1"
    # Pattern: CHG-YYYYMMDD-<slug> where slug is lowercase alphanumeric with dashes
    if echo "$change_id" | grep -qE '^CHG-[0-9]{8}-[a-z0-9]+(-[a-z0-9]+)*$'; then
        return 0
    else
        return 1
    fi
}

# ============================================================================
# GET_TIMESTAMP: Return ISO-8601 UTC timestamp
# Usage: timestamp=$(get_timestamp)
# ============================================================================
get_timestamp() {
    date -u +"%Y-%m-%dT%H:%M:%SZ"
}

# ============================================================================
# GET_DATE: Return ISO-8601 date (YYYY-MM-DD)
# Usage: current_date=$(get_date)
# ============================================================================
get_date() {
    date -u +"%Y-%m-%d"
}

# ============================================================================
# BACKUP_FILE: Copy file to .backup/ with timestamp suffix
# Usage: backup_file "/path/to/file.md" "/path/to/log_root"
# Creates: {log_root}/progress/.backup/filename.{timestamp}.md
# ============================================================================
backup_file() {
    src_file="$1"
    log_root="$2"
    
    if [ ! -f "$src_file" ]; then
        echo "Error: Source file does not exist: $src_file" >&2
        return 1
    fi
    
    backup_dir="${log_root}/progress/.backup"
    if [ ! -d "$backup_dir" ]; then
        mkdir -p "$backup_dir"
    fi
    
    filename=$(basename "$src_file")
    base="${filename%.*}"
    ext="${filename##*.}"
    timestamp=$(date -u +"%Y%m%dT%H%M%SZ")
    
    backup_path="${backup_dir}/${base}.${timestamp}.${ext}"
    cp "$src_file" "$backup_path"
    
    if [ $? -eq 0 ]; then
        echo "$backup_path"
        return 0
    else
        echo "Error: Failed to create backup" >&2
        return 1
    fi
}

# ============================================================================
# LOG_EXECUTION: Append execution log entry
# Usage: log_execution "script.sh" "arg1 arg2" "success" "log_root" ["details"]
# Appends to: {log_root}/meta/script-execution.log.md
# ============================================================================
log_execution() {
    script_name="$1"
    arguments="$2"
    result="$3"
    log_root="$4"
    details="${5:-}"
    
    log_file="${log_root}/meta/script-execution.log.md"
    timestamp=$(get_timestamp)
    
    # Create log directory and file if they don't exist
    if [ ! -d "${log_root}/meta" ]; then
        mkdir -p "${log_root}/meta"
    fi
    
    if [ ! -f "$log_file" ]; then
        cat > "$log_file" << 'HEADER'
---
tags: [log, progress-scripts]
created: "{{DATE}}"
---

# Script Execution Log

HEADER
        # Replace placeholder with actual date
        current_date=$(get_date)
        sed -i.bak "s/{{DATE}}/${current_date}/" "$log_file" 2>/dev/null || \
            sed -i '' "s/{{DATE}}/${current_date}/" "$log_file"
        rm -f "${log_file}.bak"
    fi
    
    # Append log entry
    cat >> "$log_file" << EOF
## ${timestamp} — ${script_name}
- **Script:** ${script_name}
- **Arguments:** ${arguments}
- **Result:** ${result}
EOF

    if [ -n "$details" ]; then
        echo "- **Details:** ${details}" >> "$log_file"
    fi
    
    echo "" >> "$log_file"
}

# ============================================================================
# PRINT_ERROR: Print error message to stderr
# Usage: print_error "Something went wrong"
# ============================================================================
print_error() {
    echo "Error: $1" >&2
}

# ============================================================================
# PRINT_INFO: Print info message to stdout
# Usage: print_info "Processing..."
# ============================================================================
print_info() {
    echo "$1"
}
