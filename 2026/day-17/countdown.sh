#!/bin/bash

read -r -p "Enter a non-negative number: " NUMBER

if ! [[ "$NUMBER" =~ ^(0|[1-9][0-9]{0,3})$ ]]; then
    echo "Invalid input. Please enter an integer from 0 to 9999."
    exit 1
fi

while [ "$NUMBER" -ge 0 ]
do
    echo "$NUMBER"
    NUMBER=$((NUMBER - 1))
done

echo "Done!"
