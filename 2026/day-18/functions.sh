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
