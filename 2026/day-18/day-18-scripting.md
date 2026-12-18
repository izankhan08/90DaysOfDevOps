# Day 18 – Shell Scripting: Functions & Intermediate Concepts

## Overview

As part of the #90DaysOfDevOps challenge by TrainWithShubham, I completed hands-on practice with Bash functions, return values, strict mode, local and global variables, and system monitoring automation.

**Date:** 18 December 2026

## Objectives

- Create and call reusable Bash functions.
- Pass arguments to functions.
- Work with function output and return codes.
- Understand Bash strict mode.
- Understand local and global variable scope.
- Build an automated System Info Reporter.
- Validate script syntax and executable permissions.

## Environment

| Component | Details |
|---|---|
| Operating System | Ubuntu 24.04.5 LTS |
| Environment | WSL2 |
| Shell | Bash 5.2.21 |
| Architecture | x86_64 |
| Kernel | 6.18.58.1-microsoft-standard-WSL2 |
| Working Directory | ~/day18-practice |

---

## Task 1: Basic Functions

Created reusable functions to greet users and calculate the sum of two numbers.

### Script: functions.sh

```bash
#!/bin/bash

# Function to greet a user
greet() {
    echo "Hello, $1!"
}

# Function to add two numbers
add() {
    local NUM1="$1"
    local NUM2="$2"
    local SUM=$((NUM1 + NUM2))

    echo "$SUM"
}

# Call greet function
greet "Izan"
greet "DevOps Engineer"

# Call add function
echo "Sum of 10 and 20: $(add 10 20)"
echo "Sum of 50 and 25: $(add 50 25)"
```

### Execution Output

```text
Hello, Izan!
Hello, DevOps Engineer!
Sum of 10 and 20: 30
Sum of 50 and 25: 75
Exit code: 0
```

### Explanation

- `greet()` accepts a name through `$1`.
- `add()` accepts two numbers through `$1` and `$2`.
- `local` limits variable scope to the function and its active call context.
- `$(( ))` performs arithmetic operations.
- `$(add 10 20)` captures the output of the function.
- Exit code `0` indicates successful execution.

**Status:** Completed successfully.

---

## Task 2: Functions with Return Values

Created a system health check script using separate functions for disk and memory usage.

### Script: disk_check.sh

```bash
#!/bin/bash

# Function to check disk usage
check_disk() {
    echo "========== DISK USAGE =========="

    if df -h /; then
        return 0
    else
        echo "Error: Failed to check disk usage."
        return 1
    fi
}

# Function to check memory usage
check_memory() {
    echo "========== MEMORY USAGE =========="

    if free -h; then
        return 0
    else
        echo "Error: Failed to check memory usage."
        return 1
    fi
}

# Main function
main() {
    echo "===== SYSTEM HEALTH CHECK ====="
    echo

    check_disk || return 1
    echo

    check_memory || return 1
    echo

    echo "System health check completed successfully."
    return 0
}

# Execute main function
main
```

### Execution Output

```text
===== SYSTEM HEALTH CHECK =====

========== DISK USAGE ==========
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdd       1007G  1.9G  954G   1% /

========== MEMORY USAGE ==========
               total        used        free      shared  buff/cache   available
Mem:           3.5Gi       465Mi       3.0Gi       4.2Mi       149Mi       3.0Gi
Swap:          1.0Gi          0B       1.0Gi

System health check completed successfully.
Exit code: 0
```

### Explanation

- `df -h /` displays root filesystem usage.
- `free -h` displays memory and swap usage.
- `return 0` indicates function success.
- `return 1` indicates function failure.
- `check_disk || return 1` prevents the main function from continuing if the disk check fails.
- The `main()` function organizes the execution flow.

### Function Output vs Return Status

| Method | Purpose |
|---|---|
| echo | Prints data or results |
| return 0 | Indicates success |
| return 1 | Indicates failure |
| $? | Retrieves the previous command's exit status |
| $(function_name) | Captures standard output |

**Status:** Completed successfully.

---

## Task 3: Bash Strict Mode

Created a script to demonstrate how strict mode detects common scripting failures.

### Script: strict_demo.sh

```bash
#!/bin/bash

set -euo pipefail

case "${1:-}" in

    undefined)
        echo "Testing set -u..."
        echo "$UNDEFINED_VARIABLE"
        echo "This line should not execute."
        ;;

    failure)
        echo "Testing set -e..."
        false
        echo "This line should not execute."
        ;;

    pipeline)
        echo "Testing pipefail..."
        false | true
        echo "This line should not execute."
        ;;

    success)
        echo "Testing successful execution..."
        MESSAGE="Strict mode is working."
        echo "$MESSAGE"
        echo "Script completed successfully."
        ;;

    *)
        echo "Usage: $0 {undefined|failure|pipeline|success}"
        exit 1
        ;;

esac
```

### Execution Test: undefined

```text
./strict_demo.sh undefined
Testing set -u...
./strict_demo.sh: line 9: UNDEFINED_VARIABLE: unbound variable
Exit code: 1
```

### Execution Test: failure

```text
./strict_demo.sh failure
Testing set -e...
Exit code: 1
```

### Execution Test: pipeline

```text
./strict_demo.sh pipeline
Testing pipefail...
Exit code: 1
```

### Execution Test: success

```text
./strict_demo.sh success
Testing successful execution...
Strict mode is working.
Script completed successfully.
Exit code: 0
```

### Understanding set -euo pipefail

| Option | Explanation |
|---|---|
| set -e | Exits the script when an unhandled command fails, subject to Bash's conditional-command exceptions. |
| set -u | Treats expansion of an unset variable as an error. |
| set -o pipefail | Makes a pipeline return a non-zero status if any command in the pipeline fails. |

### Pipeline Comparison

```text
Without pipefail: 0
With pipefail: 1
```

### Test Results

| Test | Expected Exit Code | Result |
|---|---:|---|
| Undefined variable | 1 | Passed |
| Failed command | 1 | Passed |
| Failed pipeline | 1 | Passed |
| Successful execution | 0 | Passed |
| Pipeline without pipefail | 0 | Passed |
| Pipeline with pipefail | 1 | Passed |

The non-zero exit codes in the failure tests are intentional and demonstrate correct error handling.

### Real-World Importance

Strict mode helps detect failures in deployment scripts, infrastructure automation, CI/CD pipelines, and maintenance scripts. It does not replace explicit error handling.

**Status:** Completed successfully.

---

## Task 4: Local and Global Variables

Created a script to demonstrate variable scope and prevent unintended changes to global variables.

### Script: local_demo.sh

```bash
#!/bin/bash

set -euo pipefail

# Global variable
MESSAGE="Original global value"

# Function using local variables
local_function() {
    local MESSAGE="Local value"
    local SECRET="Only available inside function"

    echo "Inside local function: $MESSAGE"
    echo "Local secret: $SECRET"
}

# Function using regular variables
global_function() {
    MESSAGE="Modified global value"
    NEW_VARIABLE="Created inside global function"

    echo "Inside global function: $MESSAGE"
}

# Main section
echo "===== LOCAL AND GLOBAL VARIABLES ====="
echo

echo "Before function call: $MESSAGE"
echo

echo "----- LOCAL VARIABLE TEST -----"

local_function

echo "After local function: $MESSAGE"
echo "Outside local function: ${SECRET:-Not accessible}"
echo

echo "----- GLOBAL VARIABLE TEST -----"

global_function

echo "After global function: $MESSAGE"
echo "New global variable: $NEW_VARIABLE"
echo

echo "Script completed successfully."
```

### Execution Output

```text
===== LOCAL AND GLOBAL VARIABLES =====

Before function call: Original global value

----- LOCAL VARIABLE TEST -----
Inside local function: Local value
Local secret: Only available inside function
After local function: Original global value
Outside local function: Not accessible

----- GLOBAL VARIABLE TEST -----
Inside global function: Modified global value
After global function: Modified global value
New global variable: Created inside global function

Script completed successfully.
Exit code: 0
```

### Local vs Global Variables

| Feature | Local Variable | Global Variable |
|---|---|---|
| Declaration | local VARIABLE=value | VARIABLE=value |
| Scope | Function and its active call context | Script shell |
| Accessible after function returns | No, unless an outer variable exists | Yes |
| Can overwrite existing global value | No, when declared local | Yes |
| Recommended for function-specific data | Yes | Generally no |

### Observations

- The local MESSAGE variable did not modify the original global MESSAGE.
- The local SECRET variable was unavailable after the function returned.
- The regular MESSAGE variable modified the global value.
- NEW_VARIABLE remained accessible after the global function returned.
- Default variable expansion prevented an unset-variable error.

**Status:** Completed successfully.

---

## Task 5: System Info Reporter

Built an intermediate system monitoring script using reusable functions and Bash strict mode.

### Script: system_info.sh

```bash
#!/bin/bash

set -euo pipefail

# Function to print section headers
print_header() {
    echo
    echo "========== $1 =========="
}

# Function to display hostname and OS information
show_system_info() {
    print_header "SYSTEM INFORMATION"

    local HOST_NAME
    HOST_NAME=$(hostname)

    echo "Hostname: $HOST_NAME"

    if [ -r /etc/os-release ]; then
        (
            source /etc/os-release
            echo "Operating System: ${PRETTY_NAME:-Unknown}"
        )
    else
        echo "Operating System: Unknown"
    fi

    echo "Kernel Version: $(uname -r)"
    echo "Architecture: $(uname -m)"
}

# Function to display system uptime
show_uptime() {
    print_header "SYSTEM UPTIME"

    uptime -p
    uptime
}

# Function to display top 5 filesystems by size
show_disk_usage() {
    print_header "TOP 5 FILESYSTEMS BY SIZE"

    df -h --output=source,size,used,avail,pcent,target |
        awk 'NR == 1 {print; next} {print | "sort -hr -k2,2"}' |
        sed -n '1,6p'
}

# Function to display memory usage
show_memory_usage() {
    print_header "MEMORY USAGE"

    free -h
}

# Function to display top 5 CPU-consuming processes
show_cpu_processes() {
    print_header "TOP 5 CPU-CONSUMING PROCESSES"

    ps -eo pid,user,comm,%cpu,%mem --sort=-%cpu |
        sed -n '1,6p'
}

# Main function
main() {
    echo "========================================"
    echo "          SYSTEM INFO REPORTER"
    echo "========================================"

    echo "Report generated: $(date '+%Y-%m-%d %H:%M:%S %Z')"

    show_system_info
    show_uptime
    show_disk_usage
    show_memory_usage
    show_cpu_processes

    echo
    echo "========================================"
    echo "Report generated successfully."
    echo "========================================"
}

# Execute main function
main
```

### Execution Output

```text
========================================
          SYSTEM INFO REPORTER
========================================
Report generated: 2026-12-18 11:46:04 UTC

========== SYSTEM INFORMATION ==========
Hostname: LAPTOP-VVUORVLR
Operating System: Ubuntu 24.04.5 LTS
Kernel Version: 6.18.58.1-microsoft-standard-WSL2
Architecture: x86_64

========== SYSTEM UPTIME ==========
up 15 minutes
 11:46:04 up 15 min,  1 user,  load average: 0.02, 0.02, 0.00

========== TOP 5 FILESYSTEMS BY SIZE ==========
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdd       1007G  1.9G  954G   1% /
drivers         183G  150G   33G  83% /usr/lib/wsl/drivers
C:\             183G  150G   33G  83% /mnt/c
E:\             147G   88G   59G  61% /mnt/e
D:\             147G   79G   69G  54% /mnt/d

========== MEMORY USAGE ==========
               total        used        free      shared  buff/cache   available
Mem:           3.5Gi       466Mi       3.0Gi       4.2Mi       152Mi       3.0Gi
Swap:          1.0Gi          0B       1.0Gi

========== TOP 5 CPU-CONSUMING PROCESSES ==========
    PID USER     COMMAND         %CPU %MEM
   1015 mdizan_+ bash            12.5  0.1
      1 root     systemd          0.1  0.3
     45 root     systemd-journal  0.0  0.4
    312 mdizan_+ bash             0.0  0.1
    225 root     unattended-upgr  0.0  0.6

========================================
Report generated successfully.
========================================
Exit code: 0
```

### Functions Used

| Function | Purpose |
|---|---|
| print_header() | Prints readable section headers |
| show_system_info() | Displays hostname, OS, kernel and architecture |
| show_uptime() | Displays uptime and load averages |
| show_disk_usage() | Displays the five largest mounted filesystems |
| show_memory_usage() | Displays RAM and swap utilization |
| show_cpu_processes() | Displays the five processes with highest reported CPU usage |
| main() | Controls the overall execution flow |

### Linux Commands Used

| Command | Purpose |
|---|---|
| hostname | Displays system hostname |
| uname -r | Displays kernel version |
| uname -m | Displays system architecture |
| uptime | Displays uptime and load averages |
| df -h | Displays filesystem usage |
| free -h | Displays memory usage |
| ps | Displays process information |
| awk | Processes command output |
| sort -hr | Sorts human-readable sizes in descending order |
| sed -n '1,6p' | Prints the header and first five entries |
| date | Displays report generation timestamp |

### Initial System Report Analysis

The first successful execution produced the following observations:

| Metric | Observed Value |
|---|---|
| Operating System | Ubuntu 24.04.5 LTS |
| System Uptime | 11 minutes |
| Root Filesystem Size | 1007 GB |
| Root Filesystem Usage | 1% |
| Windows C Drive Usage | 83% |
| Total RAM | 3.5 GiB |
| Used RAM | 472 MiB |
| Available RAM | 3.0 GiB |
| Total Swap | 1.0 GiB |
| Used Swap | 0 B |
| Load Average | 0.04, 0.02, 0.00 |
| Highest Reported CPU Usage | systemd (0.1%) |
| Exit Code | 0 |

### Observations

- Root filesystem utilization was low.
- The Windows C drive had 83% utilization and should be monitored.
- Available memory was approximately 3.0 GiB.
- No swap usage was observed.
- System load was low at the time of execution.
- The report completed successfully.

System resource values may change between executions. The WSL2 filesystem size represents virtual filesystem capacity, not necessarily physical disk capacity.

### Real-World DevOps Use Cases

- Linux server health monitoring.
- Infrastructure troubleshooting.
- Pre-deployment system checks.
- Scheduled system reporting using cron.
- Cloud instance resource monitoring.
- Application support and incident investigation.

**Status:** Completed successfully.

---

## Final Script Verification

### Syntax Validation

```text
disk_check.sh: Syntax OK
functions.sh: Syntax OK
local_demo.sh: Syntax OK
strict_demo.sh: Syntax OK
system_info.sh: Syntax OK
```

### Executable Permission Validation

```text
disk_check.sh: Executable
functions.sh: Executable
local_demo.sh: Executable
strict_demo.sh: Executable
system_info.sh: Executable
```

### Final Verification Summary

| Script | Syntax | Executable | Runtime Test |
|---|---|---|---|
| functions.sh | Passed | Yes | Passed |
| disk_check.sh | Passed | Yes | Passed |
| strict_demo.sh | Passed | Yes | Passed |
| local_demo.sh | Passed | Yes | Passed |
| system_info.sh | Passed | Yes | Passed |

---

## Key Learnings

1. **Reusable Functions:** Functions make shell scripts modular, readable, reusable, and easier to maintain. Function arguments, standard output, and return codes help organize automation workflows.

2. **Strict Mode and Error Handling:** Using `set -euo pipefail` helps detect unset variables, failed commands, and pipeline failures, improving script reliability.

3. **Variable Scope and System Automation:** Local variables reduce unintended modifications to global data. Combining functions with Linux commands makes it possible to automate system monitoring and infrastructure health checks.

---

## Skills Practiced

- Bash Shell Scripting
- Functions and Function Arguments
- Return Values and Exit Codes
- Command Substitution
- Bash Strict Mode
- Error Handling
- Local and Global Variables
- Linux System Monitoring
- Disk and Memory Analysis
- Process Monitoring
- Infrastructure Automation
- Script Validation and Troubleshooting

---

## Deliverables

- functions.sh
- disk_check.sh
- strict_demo.sh
- local_demo.sh
- system_info.sh
- day-18-scripting.md

## Conclusion

Successfully completed all five Day 18 practical tasks. Built reusable Bash functions, demonstrated strict mode and variable scope, and developed a functional System Info Reporter for Linux system monitoring.

All five scripts passed syntax validation, executable permission checks, and their respective runtime tests.

**Day 18 Status: Completed**

---

#90DaysOfDevOps #DevOpsKaJosh #TrainWithShubham
