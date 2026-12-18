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
