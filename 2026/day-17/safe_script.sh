#!/bin/bash

set -e

DIRECTORY="/tmp/devops-test"
FILE="test.txt"

echo "Creating directory..."

mkdir -p "$DIRECTORY" || {
    echo "Error: Failed to create directory."
    exit 1
}

echo "Directory created or already exists."

echo "Navigating into directory..."

cd "$DIRECTORY" || {
    echo "Error: Failed to access directory."
    exit 1
}

echo "Creating file..."

touch "$FILE" || {
    echo "Error: Failed to create file."
    exit 1
}

echo "File created successfully."

echo "Current directory:"
pwd

echo "File details:"
ls -l "$FILE"

echo "Script completed successfully."
