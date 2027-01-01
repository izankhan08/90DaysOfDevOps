#!/bin/bash

set -euo pipefail

# Function to validate input
validate_input() {
    if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
        echo "Usage: $0 <log_file_path> [--archive]" >&2
        return 1
    fi

    if [ "$#" -eq 2 ] && [ "$2" != "--archive" ]; then
        echo "Error: Invalid option: $2" >&2
        return 1
    fi

    if [ ! -f "$1" ]; then
        echo "Error: Log file does not exist: $1" >&2
        return 1
    fi

    if [ ! -r "$1" ]; then
        echo "Error: Log file is not readable: $1" >&2
        return 1
    fi
}

# Function to count total lines
count_lines() {
    awk 'END {print NR}' "$LOG_FILE"
}

# Function to count ERROR or Failed events
count_errors() {
    awk '/ERROR|Failed/ {count++}
         END {print count+0}' "$LOG_FILE"
}

# Function to count critical events
count_critical() {
    awk '/CRITICAL/ {count++}
         END {print count+0}' "$LOG_FILE"
}

# Function to display critical events
show_critical_events() {
    awk '
        /CRITICAL/ {
            printf "Line %d: %s\n", NR, $0
            found=1
        }
        END {
            if (!found)
                print "No critical events found."
        }
    ' "$LOG_FILE"
}

# Function to display top 5 error messages
show_top_errors() {
    awk '
        /ERROR/ {
            message=$0

            sub(/^.*ERROR\]?[[:space:]]*/, "", message)

            sub(/[[:space:]]+-[[:space:]]+[0-9]+$/, "", message)

            if (message == "")
                message="Unknown error"

            print message
        }
    ' "$LOG_FILE" |
    sort |
    uniq -c |
    sort -nr |
    awk '
        NR <= 5 {print}
        END {
            if (NR == 0)
                print "No error messages found."
        }
    '
}

# Function to generate summary report
generate_report() {
    echo "========================================"
    echo "        DAILY LOG ANALYSIS REPORT"
    echo "========================================"
    echo
    echo "Analysis date: $(date '+%Y-%m-%d %H:%M:%S %Z')"
    echo "Log file: $(basename "$LOG_FILE")"
    echo "Log path: $LOG_FILE"
    echo

    echo "========== LOG SUMMARY =========="
    echo "Total lines processed: $(count_lines)"
    echo "Total error count: $(count_errors)"
    echo "Total critical events: $(count_critical)"
    echo

    echo "========== TOP 5 ERROR MESSAGES =========="
    show_top_errors
    echo

    echo "========== CRITICAL EVENTS =========="
    show_critical_events
    echo

    echo "========================================"
    echo "Log analysis completed successfully."
    echo "========================================"
}

# Function to archive processed logs
archive_log() {
    local ARCHIVE_DIR
    local FILE_NAME
    local DESTINATION
    local TIMESTAMP
    local COUNTER=1

    ARCHIVE_DIR="$(dirname "$LOG_FILE")/archive"
    FILE_NAME="$(basename "$LOG_FILE")"

    mkdir -p -- "$ARCHIVE_DIR"

    DESTINATION="$ARCHIVE_DIR/$FILE_NAME"

    TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')

    # Prevent overwriting existing archived files
    while [ -e "$DESTINATION" ] || [ -L "$DESTINATION" ]; do
        DESTINATION="$ARCHIVE_DIR/${TIMESTAMP}_${COUNTER}_${FILE_NAME}"
        COUNTER=$((COUNTER + 1))
    done

    mv -nT -- "$LOG_FILE" "$DESTINATION"

    if [ -e "$LOG_FILE" ]; then
        echo "Error: Log file could not be archived." >&2
        return 1
    fi

    echo
    echo "========== LOG ARCHIVING =========="
    echo "Log file archived successfully."
    echo "Archive location: $DESTINATION"
}

# Main function
main() {
    validate_input "$@"

    LOG_FILE=$(realpath -- "$1")

    REPORT_FILE="log_report_$(date +%Y-%m-%d).txt"

    if [ "$LOG_FILE" = "$(realpath -m -- "$REPORT_FILE")" ] ||
       [ "$LOG_FILE" -ef "$REPORT_FILE" ]; then
        echo "Error: Input and report file cannot be the same." >&2
        return 1
    fi

    generate_report | tee "$REPORT_FILE"

    echo
    echo "Report saved to: $REPORT_FILE"

    # Archive only when explicitly requested
    if [ "${2:-}" = "--archive" ]; then
        archive_log
    else
        echo "Archiving skipped. Original log preserved."
    fi
}

# Execute main function
main "$@"
