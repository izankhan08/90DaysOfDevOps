# Day 21 – Shell Scripting Cheat Sheet

**90 Days of DevOps | 2 January 2027 | Bash on Ubuntu (WSL2)**

A practical reference for automation, troubleshooting, log analysis and infrastructure support. Run examples from `~/day21-practice` unless otherwise noted.

## 1. Quick Reference Table

| Topic | Key syntax | Example |
|---|---|---|
| Variable | `VAR="value"` | `NAME="DevOps"` |
| Argument | `$1`, `$2` | `./script.sh Docker Kubernetes` |
| Conditional | `if [ condition ]; then` | `if [ -f file ]; then` |
| For loop | `for i in list; do` | `for i in 1 2 3; do` |
| Function | `name() { ...; }` | `greet() { echo "Hi"; }` |
| Grep | `grep pattern file` | `grep -i error logs/app.log` |
| Awk | `awk '{print $1}' file` | `awk -F: '{print $1}' /etc/passwd` |
| Sed | `sed 's/old/new/g' file` | `sed 's/development/production/g' data/config.txt` |
| Strict mode | `set -euo pipefail` | Enable in automation scripts after considering expected failures |

## 2. Basics

### Shebang and execution
The shebang selects Bash when the executable script is launched directly. `bash script.sh` explicitly invokes Bash without requiring executable permission.

```bash
#!/bin/bash
# Single-line comment
echo "Learning Bash" # Inline comment
```

```bash
chmod +x scripts/basics.sh
./scripts/basics.sh Docker Kubernetes
bash scripts/basics.sh Docker Kubernetes
```

### Variables and quoting
Assignments have no spaces around `=`. Double quotes preserve spaces and expand variables; single quotes prevent expansion. Unquoted expansion can split words and expand globs.

```bash
NAME="DevOps"
echo $NAME
echo "$NAME"
echo '$NAME'
read -r -p "Enter your name: " USER_NAME
echo "Welcome, $USER_NAME!"
```

### Arguments and exit status

| Syntax | Meaning |
|---|---|
| `$0` | Script name or invocation path |
| `$1`, `$2` | First and second arguments |
| `$#` | Number of arguments |
| `"$@"` | All arguments, preserving boundaries |
| `$?` | Exit status of preceding command |

```bash
echo "$0"
echo "${1:-Not provided}"
echo "${2:-Not provided}"
echo "$#"
printf '%s\n' "$@"
true
echo "$?" # 0
```

## 3. Operators and Conditionals

### String comparisons
```bash
NAME=DevOps
EMPTY=""
[ "$NAME" = DevOps ] && echo Equal
[ "$NAME" != Linux ] && echo Different
[ -z "$EMPTY" ] && echo Empty
[ -n "$NAME" ] && echo Nonempty
```

### Integer comparisons
```bash
A=10; B=20
[ "$A" -eq 10 ] # equal
[ "$A" -ne "$B" ] # not equal
[ "$A" -lt "$B" ] # less than
[ "$B" -gt "$A" ] # greater than
[ "$A" -le 10 ] # less than or equal
[ "$B" -ge 20 ] # greater than or equal
```

### File tests
```bash
FILE=logs/app.log
[ -f "$FILE" ] # regular file
[ -d logs ] # directory
[ -e "$FILE" ] # exists
[ -r "$FILE" ] # readable
[ -w "$FILE" ] # writable
[ -x scripts/basics.sh ] # executable
[ -s "$FILE" ] # nonempty
```

### if / elif / else
```bash
DISK_USAGE=75 # simulated value
if [ "$DISK_USAGE" -ge 90 ]; then
    echo CRITICAL
elif [ "$DISK_USAGE" -ge 70 ]; then
    echo WARNING
else
    echo OK
fi
```

### Logical operators
```bash
[ -f "$FILE" ] && [ -r "$FILE" ] && echo Readable
[ "$A" -eq 10 ] || [ "$B" -eq 10 ]
[ ! -f missing.log ] && echo Missing
```
`&&` runs the next command on success; `||` runs it on failure; `!` negates status.

### Case statement
```bash
case "${1:-status}" in
    start) echo "Starting application..." ;;
    stop) echo "Stopping application..." ;;
    restart) echo "Restarting application..." ;;
    status) echo "Checking application status..." ;;
    *) echo "Invalid action" >&2; exit 1 ;;
esac
```
These actions demonstrate branching; they do not control a real service.

## 4. Loops

```bash
# List-based for
for SERVER in web01 web02 db01 app01; do
    echo "$SERVER"
done
# C-style for
for ((i=1; i<=5; i++)); do echo "$i"; done
# While: repeat while true
COUNT=1
while [ "$COUNT" -le 5 ]; do
    echo "$COUNT"
    COUNT=$((COUNT + 1))
done
# Until: repeat until true
ATTEMPT=1
until [ "$ATTEMPT" -gt 3 ]; do
    echo "Retry attempt: $ATTEMPT"
    ATTEMPT=$((ATTEMPT + 1))
done
# Break exits loop; continue skips iteration
for i in 1 2 3 4 5; do
    [ "$i" -eq 4 ] && break
    [ "$i" -eq 2 ] && continue
    echo "$i"
done
# Loop over files; guard against unmatched glob
for FILE in logs/*.log; do
    [ -f "$FILE" ] || continue
    wc -l "$FILE"
done
# Read a file line by line
while IFS= read -r LINE; do echo "$LINE"; done < data/config.txt
# Read command output using Bash process substitution
while IFS= read -r LINE; do
    echo "Found error: $LINE"
done < <(grep 'ERROR' logs/app.log)
```

## 5. Functions

Define reusable commands and call them by name. Function arguments use their own positional parameters.

```bash
greet() { echo "Welcome to DevOps!"; }
greet
server_info() { echo "Server: $1 | IP: $2"; }
server_info web01 192.0.2.10
```

`return` sets a function's exit status (0–255); `echo` writes output that can be captured. `local` limits variable scope to the function and its called functions.

```bash
check_file() {
    if [ -f "$1" ]; then return 0; else return 1; fi
}
if check_file logs/app.log; then echo PASS; fi
add_numbers() {
    local NUM1="$1" NUM2="$2"
    echo $((NUM1 + NUM2))
}
RESULT=$(add_numbers 20 30)
echo "$RESULT" # 50
```

## 6. Text Processing Commands

### grep — search matching lines
```bash
grep 'ERROR' logs/app.log
grep -i error logs/app.log # ignore case
grep -r ERROR logs/ # recursive
grep -c ERROR logs/app.log # count matching lines
grep -n ERROR logs/app.log # line numbers
grep -v INFO logs/app.log # invert match
grep -E 'ERROR|CRITICAL' logs/app.log # extended regex
```

### awk — fields, patterns and aggregation
```bash
awk '{print $3}' logs/app.log
awk -F, 'NR > 1 {print $1, $2}' data/servers.csv
awk -F, '$3 == "stopped" {print $1}' data/servers.csv
awk 'BEGIN {print "Analysis"} /ERROR/ {count++} END {print count+0}' logs/app.log
```

### sed — substitution and deletion
```bash
sed 's/development/production/g' data/config.txt
sed '/^DEBUG=/d' data/config.txt
sed '1d' data/config.txt
cp data/config.txt data/config-demo.txt
sed -i.bak 's/DEBUG=true/DEBUG=false/g' data/config-demo.txt
```
Without `-i`, changes are printed only; `-i.bak` edits a file and saves a backup.

### cut — extract delimited fields
```bash
cut -d, -f1 data/servers.csv
cut -d, -f1,2 data/servers.csv
cut -d= -f1 data/config.txt
```

### sort and uniq — order and deduplicate
```bash
printf '%s\n' Linux Docker AWS | sort
printf '%s\n' 100 20 5 | sort -n
printf '%s\n' 100 20 5 | sort -nr
awk '{print $3}' logs/app.log | sort -u
awk '{print $3}' logs/app.log | sort | uniq
awk '{print $3}' logs/app.log | sort | uniq -c | sort -nr
```
`uniq` removes adjacent duplicates; sort first for global deduplication.

### tr — translate or delete characters
```bash
echo devops | tr '[:lower:]' '[:upper:]'
echo LINUX | tr '[:upper:]' '[:lower:]'
echo DevOps123 | tr -d '[:digit:]'
```

### wc — count lines, words, characters and bytes
```bash
wc -l logs/app.log
wc -w logs/app.log
wc -m logs/app.log
wc -c logs/app.log
```

### head / tail — inspect and follow files
```bash
head -n 3 logs/app.log
tail -n 3 logs/app.log
tail -f logs/app.log # Ctrl+C to stop
```

## 7. Practical DevOps One-Liners

```bash
# 1. Preview old logs, then delete only after reviewing
find old-logs/ -type f -name '*.log' -mtime +7 -print
find old-logs/ -type f -name '*.log' -mtime +7 -delete
# 2. Count lines across logs
find logs/ -type f -name '*.log' -exec wc -l {} +
# 3. Replace configuration in demo files with backups
find demo-configs/ -type f -name '*.conf' -exec sed -i.bak 's/ENV=development/ENV=production/g' {} +
# 4. Check service status
systemctl is-active --quiet cron && echo 'OK: cron active' || echo 'ALERT: cron not active'
# 5. Disk usage alert at 80%
df -P / | awk 'NR==2 {gsub(/%/,"",$5); if ($5+0>=80) print "ALERT: " $5 "%"; else print "OK: " $5 "%"}'
# 6. Identify stopped servers from simple CSV
awk -F, 'NR>1 && $3=="stopped" {print "ALERT: " $1 " (" $2 ")"}' data/servers.csv
# 7. Rank error messages
awk '$3=="ERROR" {$1=$2=$3=""; sub(/^[[:space:]]+/,""); print}' logs/app.log | sort | uniq -c | sort -nr
# 8. Filter critical logs
grep -E 'ERROR|CRITICAL' logs/app.log
# 9. Follow and filter logs in real time
tail -f logs/app.log | grep --line-buffered -E 'ERROR|CRITICAL'
```
Use deletion only in an approved directory. GNU find `-mtime +7` matches files at least eight complete 24-hour periods old. Simple comma splitting is not a full CSV parser. The disk alert prints a message, not an external notification.

## 8. Error Handling and Debugging

### Exit codes
`0` means success; nonzero indicates failure or another command-specific condition. Capture `$?` immediately.
```bash
true; echo "$?"
false; echo "$?"
# Inside a script: exit 0 for success, exit 1 for failure
```

### Strict mode and debugging
```bash
(set -e; echo 'Before failure'; false; echo 'Not reached')
(set -u; unset DAY21_UNDEFINED_VAR; echo "$DAY21_UNDEFINED_VAR")
(set +o pipefail; false | true; echo "$?") # 0
(set -o pipefail; false | true; echo "$?") # 1
(set -x; NAME=DevOps; echo "$NAME"; set +x)
```
`set -e` exits on many unhandled failures, with exceptions such as conditional tests. `set -u` rejects unset variables; `pipefail` propagates pipeline failures; `set -x` traces expanded commands (avoid exposing secrets).

### Trap and cleanup
```bash
(
    set -euo pipefail
    TEMP_FILE=$(mktemp)
    cleanup() { rm -f -- "$TEMP_FILE"; }
    trap 'cleanup' EXIT
    echo 'Temporary practice data' > "$TEMP_FILE"
    cat "$TEMP_FILE"
)
```

### Custom validation and safe defaults
```bash
check_file() {
    local FILE="$1"
    if [ ! -f "$FILE" ]; then
        echo "ERROR: File not found: $FILE" >&2
        return 1
    fi
    return 0
}
if check_file logs/app.log; then echo OK; fi
echo "${DAY21_ENV:-development}"
```
`grep` returns 1 when no lines match; handle that expected outcome explicitly when using strict mode. Validate input and quote paths before modifying files.

## 9. Actual Hands-on Results

| Verification | Observed result |
|---|---|
| Bash syntax and executable checks | All seven practice scripts passed |
| Sample log | 8 lines, 3 ERROR, 1 CRITICAL |
| Error ranking | Connection failed: 2; Disk full: 1 |
| Server inventory | web02 stopped; three other demo servers running |
| Original configuration | ENV=development |
| Demo configurations | ENV=production in app.conf and server.conf |
| Cron service | active |
| Root filesystem usage | 1% at time of practice |
| Invalid case action | Exit 1 |
| Function addition | 50 |
| Pipefail demonstration | 0 without, 1 with pipefail |
| Temporary cleanup | Cleanup success message displayed |
| Old log deletion | old-app.log removed; current-app.log retained |

Practice scripts: `basics.sh`, `conditionals.sh`, `loops.sh`, `functions.sh`, `text_processing.sh`, `oneliners.sh`, `error_handling.sh` (under `scripts/`). The logs and server inventory are synthetic; service status and disk usage were observed locally. Syntax checks do not establish correctness for every possible input. Live filtering displayed matching existing lines; receipt of a newly appended line was not independently confirmed in the supplied evidence.

## 10. Best Practices

- Quote variables, validate arguments and use meaningful exit statuses.
- Use `bash -n script.sh` before execution; use ShellCheck when available.
- Preview destructive operations and keep backups before editing configurations.
- Keep credentials out of scripts, logs and debug traces.
- Test both success and failure paths; use functions for reusable logic.

#90DaysOfDevOps #DevOpsKaJosh #TrainWithShubham
