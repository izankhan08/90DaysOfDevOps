# Day 20 – Bash Scripting Challenge: Log Analyzer and Report Generator

## 90 Days of DevOps – 2026

**Author:** Mohammad Izan Khan  
**Practice Date:** January 1, 2027  
**Environment:** Ubuntu 24.04 LTS (WSL2)  
**Language:** Bash Shell Scripting  

---

## 1. Objective

The objective of this challenge is to automate system log analysis using Bash scripting and generate a daily summary report containing error statistics, frequently occurring error messages, and critical system events.

The solution also supports optional archiving of processed log files.

## 2. Challenge Tasks

- Accept a log file path as a command-line argument.
- Validate input arguments and file availability.
- Count lines containing ERROR or Failed.
- Identify CRITICAL events with line numbers.
- Extract the top five most frequently occurring error messages.
- Generate a date-based summary report.
- Optionally archive processed log files.
- Prevent overwriting existing archived files.

## 3. Environment and Prerequisites

- Ubuntu Linux running on WSL2
- Bash shell
- GNU/Linux command-line utilities
- System timezone: UTC

## 4. Project Workflow

1. Generate a sample log file containing 1000 entries.
2. Validate the input log file.
3. Count total log lines.
4. Identify ERROR and Failed events.
5. Extract and count CRITICAL events.
6. Normalize error messages by removing timestamps, log-level prefixes, and generated numeric identifiers.
7. Group identical error messages and sort them by frequency.
8. Generate a daily summary report.
9. Archive the processed log only when explicitly requested.

## 5. Project Structure

```text
Day-20/
├── log_generator.sh
├── log_analyzer.sh
├── sample_log.log
├── log_report_2027-01-01.txt
└── day-20-solution.md
```

## 6. Log Generator Script

The provided log generator creates randomized log entries with timestamps, log levels, error messages, and numeric identifiers.


```bash
#!/bin/bash

# Usage: ./log_generator.sh <log_file_path> <num_lines>

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <log_file_path> <num_lines>"
    exit 1
fi

log_file_path="$1"
num_lines="$2"

if [ -e "$log_file_path" ]; then
    echo "Error: File already exists at $log_file_path."
    exit 1
fi

# List of possible log message levels
log_levels=("INFO" "DEBUG" "ERROR" "WARNING" "CRITICAL")

# List of possible error messages
error_messages=("Failed to connect" "Disk full" "Segmentation fault" "Invalid input" "Out of memory")

# Function to generate a random log line
generate_log_line() {
    local log_level="${log_levels[$((RANDOM % ${#log_levels[@]}))]}"
    local error_msg=""

    if [ "$log_level" == "ERROR" ]; then
        error_msg="${error_messages[$((RANDOM % ${#error_messages[@]}))]}"
    fi

    echo "$(date '+%Y-%m-%d %H:%M:%S') [$log_level] $error_msg - $RANDOM"
}

# Create the log file with random log lines
touch "$log_file_path"

for ((i=0; i<num_lines; i++)); do
    generate_log_line >> "$log_file_path"
done

echo "Log file created at: $log_file_path with $num_lines lines."

```

### Generate Sample Logs

```bash
chmod +x log_generator.sh
./log_generator.sh sample_log.log 1000
```

### Actual Output

```text
Log file created at: sample_log.log with 1000 lines.
Exit code: 0
```

### Log Level Distribution

| Log Level | Count |
|---|---:|
| CRITICAL | 189 |
| DEBUG | 202 |
| ERROR | 208 |
| INFO | 192 |
| WARNING | 209 |
| Total | 1000 |

## 7. Log Analyzer Script

The analyzer uses Bash functions to separate input validation, log counting, error extraction, report generation, and optional archiving.


```bash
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

```

## 8. Script Execution

### Validate Script Syntax

```bash
bash -n log_generator.sh
bash -n log_analyzer.sh
```

### Set Executable Permissions

```bash
chmod +x log_generator.sh log_analyzer.sh
```

### Analyze the Sample Log

```bash
./log_analyzer.sh sample_log.log
```

The original log file is preserved by default.

### Analyze and Archive a Log

```bash
./log_analyzer.sh sample_log.log --archive
```

The archive option moves the processed log into an archive directory located beside the input log.

Existing archived filenames are protected using timestamp-based filenames and a counter.

For practical testing, a copy of the original sample log was used instead of moving the original file.

## 9. Actual Log Analysis Results

| Metric | Result |
|---|---:|
| Total lines processed | 1000 |
| Total error count | 208 |
| Total critical events | 189 |
| Error percentage | 20.8% |
| Critical event percentage | 18.9% |

### Top Five Error Messages

| Rank | Error Message | Occurrences |
|---|---|---:|
| 1 | Out of memory | 47 |
| 2 | Invalid input | 45 |
| 3 | Segmentation fault | 42 |
| 3 | Failed to connect | 42 |
| 5 | Disk full | 32 |
| | Total | 208 |

The error message counts match the total number of ERROR entries in the generated sample log.

## 10. Sample Generated Report

The following is an excerpt from the actual generated report. The local absolute path is omitted for privacy.

```text
========================================
        DAILY LOG ANALYSIS REPORT
========================================

Analysis date: 2027-01-01 15:21:44 UTC
Log file: sample_log.log

========== LOG SUMMARY ==========
Total lines processed: 1000
Total error count: 208
Total critical events: 189

========== TOP 5 ERROR MESSAGES ==========
     47 Out of memory
     45 Invalid input
     42 Segmentation fault
     42 Failed to connect
     32 Disk full

========== CRITICAL EVENTS ==========
Line 4: 2027-01-01 14:53:11 [CRITICAL]  - 2249
Line 13: 2027-01-01 14:53:11 [CRITICAL]  - 28854
Line 14: 2027-01-01 14:53:11 [CRITICAL]  - 2265
Line 24: 2027-01-01 14:53:11 [CRITICAL]  - 12394
Line 32: 2027-01-01 14:53:11 [CRITICAL]  - 5998

... remaining critical events omitted ...

Line 984: 2027-01-01 14:53:13 [CRITICAL]  - 684
Line 987: 2027-01-01 14:53:13 [CRITICAL]  - 17415
Line 989: 2027-01-01 14:53:13 [CRITICAL]  - 27727
Line 992: 2027-01-01 14:53:13 [CRITICAL]  - 4267
Line 995: 2027-01-01 14:53:13 [CRITICAL]  - 1940
Line 996: 2027-01-01 14:53:13 [CRITICAL]  - 27353

========================================
Log analysis completed successfully.
========================================
```

The complete report is available in:

`log_report_2027-01-01.txt`

The report contains all 189 critical events with their original line numbers.

## 11. Commands and Tools Used

| Command | Purpose |
|---|---|
| bash | Execute scripts and validate syntax |
| awk | Count lines, match events, extract messages and format output |
| grep | Independently verify error and critical event counts |
| sed | Practice error message normalization |
| sort | Group and rank error messages |
| uniq -c | Count repeated error messages |
| head | Inspect initial log entries and top results |
| tail | Inspect final log entries and report output |
| wc -l | Verify total log lines |
| date | Generate timestamps and report filenames |
| tee | Display and save the report simultaneously |
| realpath | Resolve absolute file paths |
| basename | Extract filenames |
| dirname | Identify parent directories |
| mkdir -p | Create archive directories |
| mv -nT | Move files without overwriting existing destinations |
| cmp | Verify archived file integrity |
| chmod | Assign executable permissions |
| ls -lh | Verify generated files and sizes |

## 12. Testing and Validation

| Test Case | Expected Result | Actual Result |
|---|---|---|
| Valid sample log | Successful analysis | PASS |
| Total line count | 1000 lines | PASS |
| Error count | 208 errors | PASS |
| Critical event count | 189 events | PASS |
| Top five error messages | Sorted by frequency | PASS |
| Missing argument | Usage message and exit code 1 | PASS |
| Nonexistent log file | Error message and exit code 1 | PASS |
| Invalid option | Error message and exit code 1 | PASS |
| Default execution | Original log preserved | PASS |
| Archive option | Log moved into archive directory | PASS |
| Archive file integrity | cmp exit code 0 | PASS |
| Mixed log events | Correct ERROR or Failed count | PASS |
| Script syntax | No syntax errors | PASS |
| Executable permissions | Both scripts executable | PASS |

### Mixed Log Test

A separate five-line test log was analyzed to verify that lines containing Failed are counted even when they do not contain ERROR.

Actual results:

```text
Total lines processed: 5
Total error count: 3
Total critical events: 1
```

Only ERROR entries were included in the top error message ranking, as required by the challenge.

### Archive Verification

```text
PASS: Log file archived successfully.
File integrity verification exit code: 0
```

The archived file was compared with the original sample using cmp.

### Final Script Validation

```text
log_analyzer.sh: Syntax OK | Executable
log_generator.sh: Syntax OK | Executable
```

## 13. Error Handling and Safety

The analyzer includes:

- Bash strict mode using set -euo pipefail.
- Input argument validation.
- File existence and readability checks.
- Invalid option detection.
- Protection against using the input log as the output report.
- Optional archiving rather than automatic file movement.
- Archive filename collision protection.
- A post-move check to detect unsuccessful archiving.
- Informative error messages and exit codes.

## 14. What I Learned

1. Log Analysis and Text Processing

   Learned how to use awk, grep, sed, sort, and uniq to extract meaningful information from system logs and identify frequently occurring errors.

2. Bash Scripting and Automation

   Learned how to organize scripts using functions, validate command-line arguments, handle errors, and automate report generation.

3. Operational Safety and Troubleshooting

   Learned how to preserve original logs, implement optional archiving, prevent archive filename collisions, and verify file integrity after moving files.

## 15. Real-World DevOps Applications

- Application and infrastructure log analysis
- Incident investigation
- Production troubleshooting
- System health monitoring
- Daily operational reporting
- Error trend identification
- Log archival and maintenance

## 16. Limitations and Future Improvements

- Error message normalization is designed primarily for the supplied sample log format.
- Log keyword matching is case-sensitive.
- Running the analyzer multiple times from the same directory on the same date replaces the previous daily report.
- The generated sample contains synthetic events rather than actual production incidents.
- Archive filename collision protection is implemented in the script, but its separate test result has not yet been recorded in this documentation.
- Future improvements could include JSON reports, configurable output filenames, multiple log file support, and automated alerts.

## 17. Conclusion

Successfully implemented and tested a Bash-based log analyzer that processes system logs, identifies errors and critical events, generates a daily summary report, and optionally archives processed logs.

All five mandatory challenge tasks and the optional basic archiving task were implemented and demonstrated.

---

#90DaysOfDevOps #DevOpsKaJosh #TrainWithShubham
