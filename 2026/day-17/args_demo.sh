#!/bin/bash

echo "Script name: $0"
echo "Total arguments: $#"
echo "All arguments: $*"

echo "First argument: ${1:-Not provided}"
echo "Second argument: ${2:-Not provided}"

echo ""
echo "Individual arguments:"

for ARG in "$@"
do
    echo "$ARG"
done
