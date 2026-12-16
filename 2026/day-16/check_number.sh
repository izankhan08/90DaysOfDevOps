#!/bin/bash

read -r -p "Enter a number: " NUMBER

if ! [[ "$NUMBER" =~ ^-?[0-9]+$ ]]; then
    echo "Invalid input. Please enter an integer."
    exit 1
fi

if [ "$NUMBER" -gt 0 ]; then
    echo "$NUMBER is a positive number."
elif [ "$NUMBER" -lt 0 ]; then
    echo "$NUMBER is a negative number."
else
    echo "The number is zero."
fi
