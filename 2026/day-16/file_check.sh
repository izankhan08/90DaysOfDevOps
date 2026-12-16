#!/bin/bash

read -r -p "Enter filename: " FILE

if [ -f "$FILE" ]; then
    echo "File '$FILE' exists."
else
    echo "Regular file '$FILE' does not exist."
fi
