#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: Please run this script as root."
    exit 1
fi

PACKAGES=("nginx" "curl" "wget")

echo "Updating package lists..."

apt-get update || {
    echo "Error: Failed to update package lists."
    exit 1
}

FAILED=0

for PACKAGE in "${PACKAGES[@]}"
do
    echo ""
    echo "Checking $PACKAGE..."

    if dpkg -s "$PACKAGE" 2>/dev/null | grep -q "^Status: install ok installed$"; then
        echo "$PACKAGE is already installed. Skipping."
    else
        echo "Installing $PACKAGE..."

        if apt-get install -y "$PACKAGE"; then
            echo "$PACKAGE installed successfully."
        else
            echo "Error: Failed to install $PACKAGE."
            FAILED=1
        fi
    fi
done

echo ""

if [ "$FAILED" -eq 0 ]; then
    echo "All package checks completed successfully."
else
    echo "Some package installations failed."
    exit 1
fi
