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
