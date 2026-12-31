# Day 19 – Shell Scripting Project: Log Rotation, Backup & Crontab

**Challenge:** #90DaysOfDevOps | TrainWithShubham  
**Practice date:** 31 December 2026  
**Environment:** Ubuntu on WSL2, Bash 5.2.21, system timezone UTC  
**Status:** Practical tasks completed; cron examples documented, not installed.

## Objective

Automate log retention, directory backups, health reporting and scheduled maintenance using Bash functions, arguments, strict mode, error handling and cron.

## Environment setup

```bash
mkdir -p ~/day19-practice/{logs,source,backups}
cd ~/day19-practice
systemctl is-active cron
systemctl is-enabled cron
crontab -l
```

Observed: cron active and enabled; no personal crontab installed. Tests used dedicated practice directories rather than live application logs.

## Task 1 – Log rotation

Compress top-level `.log` files older than seven days and remove `.gz` files older than thirty days using modification-time checks. Count successful operations and reject invalid directories.

### `log_rotate.sh`

```bash
#!/bin/bash

set -euo pipefail

# Check command-line arguments
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <log_directory>"
    exit 1
fi

LOG_DIR="$1"

# Validate log directory
if [ ! -d "$LOG_DIR" ]; then
    echo "Error: Directory does not exist: $LOG_DIR"
    exit 1
fi

LOG_DIR=$(realpath -- "$LOG_DIR")

COMPRESSED=0
DELETED=0
FAILED=0

echo "========================================"
echo "          LOG ROTATION REPORT"
echo "========================================"
echo "Date: $(date)"
echo "Log directory: $LOG_DIR"
echo

# Compress old log files
echo "----- COMPRESSING OLD LOGS -----"

while IFS= read -r -d '' FILE
do
    echo "Compressing: $FILE"

    if gzip -- "$FILE"; then
        COMPRESSED=$((COMPRESSED + 1))
    else
        echo "Error: Failed to compress $FILE"
        FAILED=1
    fi

done < <(find "$LOG_DIR" -maxdepth 1 -type f \
    -name "*.log" -mmin +10080 -print0)

echo

# Delete expired compressed logs
echo "----- DELETING EXPIRED LOGS -----"

while IFS= read -r -d '' FILE
do
    echo "Deleting: $FILE"

    if rm -- "$FILE"; then
        DELETED=$((DELETED + 1))
    else
        echo "Error: Failed to delete $FILE"
        FAILED=1
    fi

done < <(find "$LOG_DIR" -maxdepth 1 -type f \
    -name "*.gz" -mmin +43200 -print0)

echo
echo "========================================"
echo "              SUMMARY"
echo "========================================"
echo "Files compressed: $COMPRESSED"
echo "Files deleted: $DELETED"

if [ "$FAILED" -ne 0 ]; then
    echo "Log rotation completed with errors."
    exit 1
fi

echo "Log rotation completed successfully."
exit 0
```

### Verified output

```text
Files compressed: 0
Files deleted: 0
Log rotation completed successfully.
Exit code: 0
```
This was a repeat run after rotation. The directory contained `old-app.log.gz`, `old-error.log.gz`, `retained.log.gz`, `current.log` and `recent.log`. Both newly compressed files passed `gzip -t` (exit 0). Missing argument and nonexistent directory tests returned 1. The repeat run does not independently establish the initial deletion count.

## Task 2 – Server backup

Create a timestamped archive in a temporary file, validate it using gzip and tar, move it to its final name, then remove matching backups older than fourteen days. Reject a missing source or a destination inside the source.

### `backup.sh`

```bash
#!/bin/bash

set -euo pipefail

# Validate arguments
if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <source_directory> <backup_destination>"
    exit 1
fi

SOURCE_DIR="$1"
BACKUP_DIR="$2"

# Validate source directory
if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: Source directory does not exist: $SOURCE_DIR"
    exit 1
fi

SOURCE_DIR=$(realpath -- "$SOURCE_DIR")
BACKUP_DIR=$(realpath -m -- "$BACKUP_DIR")

# Prevent backup destination inside source
case "$BACKUP_DIR/" in
    "$SOURCE_DIR/"*)
        echo "Error: Backup destination cannot be inside source."
        exit 1
        ;;
esac

# Create backup destination
mkdir -p -- "$BACKUP_DIR"

# Generate timestamped archive name
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
ARCHIVE_NAME="backup-${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="$BACKUP_DIR/$ARCHIVE_NAME"

DELETED=0

echo "========================================"
echo "           SERVER BACKUP REPORT"
echo "========================================"
echo "Date: $(date)"
echo "Source: $SOURCE_DIR"
echo "Destination: $BACKUP_DIR"
echo

# Prevent overwriting an existing backup
if [ -e "$ARCHIVE_PATH" ]; then
    echo "Error: Backup archive already exists."
    exit 1
fi

# Create temporary archive
TEMP_ARCHIVE=$(mktemp "$BACKUP_DIR/.backup-XXXXXX")

trap 'rm -f -- "$TEMP_ARCHIVE"' EXIT

echo "Creating backup archive..."

if ! tar -czf "$TEMP_ARCHIVE" -C "$SOURCE_DIR" .; then
    echo "Error: Backup creation failed."
    exit 1
fi

# Verify archive integrity
echo "Verifying backup archive..."

if [ -s "$TEMP_ARCHIVE" ] &&
   gzip -t "$TEMP_ARCHIVE" &&
   tar -tzf "$TEMP_ARCHIVE" > /dev/null; then
    mv -- "$TEMP_ARCHIVE" "$ARCHIVE_PATH"
    echo "Backup verified successfully."
else
    echo "Error: Backup verification failed."
    exit 1
fi

echo
echo "Archive name: $ARCHIVE_NAME"
echo "Archive size: $(du -h "$ARCHIVE_PATH" | cut -f1)"
echo "Archive path: $ARCHIVE_PATH"

# Remove backups older than 14 days
echo
echo "----- REMOVING EXPIRED BACKUPS -----"

EXPIRED_LIST=$(mktemp)

trap 'rm -f -- "$TEMP_ARCHIVE" "$EXPIRED_LIST"' EXIT

find "$BACKUP_DIR" -maxdepth 1 -type f \
    -name "backup-*.tar.gz" \
    -mmin +20160 -print0 > "$EXPIRED_LIST"

while IFS= read -r -d '' FILE
do
    echo "Deleting: $FILE"
    rm -- "$FILE"
    DELETED=$((DELETED + 1))
done < "$EXPIRED_LIST"

echo
echo "========================================"
echo "              SUMMARY"
echo "========================================"
echo "Backup created: $ARCHIVE_NAME"
echo "Expired backups deleted: $DELETED"
echo "Backup completed successfully."

exit 0
```

### Verified output

```text
Backup verified successfully.
Archive name: backup-2026-12-31_09-24-18.tar.gz
Archive size: 4.0K
Expired backups deleted: 1
Backup completed successfully.
Exit code: 0
PASS: Expired backup removed successfully.
PASS: Retained backup preserved successfully.
```
The reported 4.0K is allocated disk space (`du -h`); `ls -lh` showed 343 bytes. An earlier archive (`backup-2026-12-31_09-17-59.tar.gz`) was extracted into `restore-test`; `diff -r source/ restore-test/` returned 0. Missing arguments, missing source and nested destination tests returned 1.

## Task 3 – Health check and cron

Report hostname, uptime, root filesystem usage, memory and cron service status.

### `health_check.sh`

```bash
#!/bin/bash

set -euo pipefail

# Function to display system information
check_system() {
    echo "Hostname: $(hostname)"
    echo "Date: $(date)"
}

# Function to check uptime
check_uptime() {
    echo "========== UPTIME =========="
    uptime
}

# Function to check disk usage
check_disk() {
    echo "========== DISK USAGE =========="
    df -h /
}

# Function to check memory usage
check_memory() {
    echo "========== MEMORY USAGE =========="
    free -h
}

# Function to check cron service
check_cron() {
    echo "========== CRON SERVICE =========="

    if systemctl is-active --quiet cron; then
        echo "Cron service is running."
    else
        echo "Warning: Cron service is not running."
        return 1
    fi
}

# Main function
main() {
    echo "========================================"
    echo "          SYSTEM HEALTH CHECK"
    echo "========================================"

    check_system
    echo

    check_uptime
    echo

    check_disk
    echo

    check_memory
    echo

    check_cron
    echo

    echo "========================================"
    echo "Health check completed successfully."
    echo "========================================"
}

main
```

### Verified output

```text
Cron service is running.
Health check completed successfully.
Exit code: 0
```
Observed root usage: 1%; memory: 3.5 GiB total, 471 MiB used, 3.0 GiB available; swap: 1.0 GiB total, 0 used.

### Cron syntax

`minute hour day-of-month month day-of-week command`

| Schedule | Expression |
|---|---|
| Daily 2 AM | `0 2 * * *` |
| Sunday 3 AM | `0 3 * * 0` |
| Every five minutes | `*/5 * * * *` |
| Daily 1 AM maintenance | `0 1 * * *` |

## Task 4 – Combined maintenance

Call the rotation and backup scripts through functions, aggregate failure status, and append timestamped output to `/var/log/maintenance.log` using `tee`. The log must already be writable by the executing user.

### `maintenance.sh`

```bash
#!/bin/bash

set -euo pipefail

# Configuration
BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

LOG_DIR="$BASE_DIR/logs"
SOURCE_DIR="$BASE_DIR/source"
BACKUP_DIR="$BASE_DIR/backups"
LOG_FILE="/var/log/maintenance.log"

# Function to print timestamped messages
log_message() {
    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')" "$*"
}

# Function to execute log rotation
run_log_rotation() {
    log_message "Starting log rotation..."

    if /bin/bash "$BASE_DIR/log_rotate.sh" "$LOG_DIR"; then
        log_message "Log rotation completed successfully."
    else
        log_message "ERROR: Log rotation failed."
        return 1
    fi
}

# Function to execute server backup
run_backup() {
    log_message "Starting server backup..."

    if /bin/bash "$BASE_DIR/backup.sh" "$SOURCE_DIR" "$BACKUP_DIR"; then
        log_message "Server backup completed successfully."
    else
        log_message "ERROR: Server backup failed."
        return 1
    fi
}

# Main maintenance function
main() {
    local STATUS=0

    echo "========================================"
    log_message "SCHEDULED MAINTENANCE STARTED"
    echo "========================================"

    run_log_rotation || STATUS=1

    echo

    run_backup || STATUS=1

    echo
    echo "========================================"

    if [ "$STATUS" -eq 0 ]; then
        log_message "Maintenance completed successfully."
    else
        log_message "Maintenance completed with errors."
    fi

    echo "========================================"

    return "$STATUS"
}

# Verify log file permission
if [ ! -w "$LOG_FILE" ]; then
    echo "ERROR: Cannot write to $LOG_FILE" >&2
    exit 1
fi

# Execute maintenance and timestamp all output
main 2>&1 |
    while IFS= read -r LINE; do
        printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$LINE"
    done |
    tee -a "$LOG_FILE"
```

### Verified output

```text
[2026-12-31 10:17:53] Backup created: backup-2026-12-31_10-17-53.tar.gz
[2026-12-31 10:17:53] Expired backups deleted: 0
[2026-12-31 10:17:53] Backup completed successfully.
[2026-12-31 10:17:53] [2026-12-31 10:17:53 UTC] Server backup completed successfully.
[2026-12-31 10:17:53] [2026-12-31 10:17:53 UTC] Maintenance completed successfully.
```
Log verified: 5.6K, permissions `-rw-r-----` (640). The supplied output confirms the success message; the maintenance process exit code was not visible in the supplied evidence.

## Complete cron configuration

`cron_entries.txt` (example only, UTC):

```cron
# Day 19 - Scheduled Maintenance Cron Jobs
# Timezone: UTC
# Example configuration - not installed

SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

# Log rotation - Every day at 2 AM
0 2 * * * /bin/bash "$HOME/day19-practice/log_rotate.sh" "$HOME/day19-practice/logs" >> "$HOME/day19-practice/cron-rotation.log" 2>&1

# Server backup - Every Sunday at 3 AM
0 3 * * 0 /bin/bash "$HOME/day19-practice/backup.sh" "$HOME/day19-practice/source" "$HOME/day19-practice/backups" >> "$HOME/day19-practice/cron-backup.log" 2>&1

# System health check - Every 5 minutes
*/5 * * * * /bin/bash "$HOME/day19-practice/health_check.sh" >> "$HOME/day19-practice/cron-health.log" 2>&1
# Combined maintenance - Every day at 1 AM
0 1 * * * /bin/bash "$HOME/day19-practice/maintenance.sh" >> "$HOME/day19-practice/cron-maintenance.log" 2>&1
```

The entries were not installed. The combined maintenance job overlaps with the standalone rotation and backup schedules; choose the intended schedule before deployment. WSL must be running for cron jobs to execute.

## Final validation

```bash
for SCRIPT in *.sh; do
    bash -n "$SCRIPT" && echo "$SCRIPT: Syntax OK"
    [ -x "$SCRIPT" ] && echo "$SCRIPT: Executable"
done
```

| Script | Syntax | Executable |
|---|---|---|
| log_rotate.sh | Passed | Yes |
| backup.sh | Passed | Yes |
| health_check.sh | Passed | Yes |
| maintenance.sh | Passed | Yes |

## What I learned

1. Log rotation and retention use file modification times, compression and controlled deletion to manage storage.
2. Reliable backups require archive integrity checks and restore testing, not just successful archive creation.
3. Bash functions, strict mode, exit statuses, timestamped logs and cron schedules support repeatable maintenance automation.

## Limitations and production considerations

- These are lab scripts, not production-ready log rotation for actively written logs. Use a service-aware rotation strategy in production.
- The rotation script matches all top-level `.gz` files and does not explicitly propagate failures from `find` inside process substitution. Use a dedicated log directory and improve error propagation before production use.
- Backups are local directory archives, not offsite or application-consistent database backups. Add locking and independent backup storage for production.
- Cron examples were not installed or tested by the scheduler. The maintenance log requires appropriate permissions; do not grant broad write access to `/var/log`.

## Deliverables

- `log_rotate.sh`
- `backup.sh`
- `health_check.sh`
- `maintenance.sh`
- `cron_entries.txt`
- `day-19-project.md`

## Conclusion

Completed the Day 19 practical exercises using Bash on WSL2. Verified script syntax, executable permissions, backup integrity, restoration, retention and timestamped maintenance output. Cron schedules were prepared for documentation without installing recurring jobs.

**Day 19 practical status: Completed.**

#90DaysOfDevOps #DevOpsKaJosh #TrainWithShubham
