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
