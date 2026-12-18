#!/bin/bash

set -euo pipefail

case "${1:-}" in

    undefined)
        echo "Testing set -u..."
        echo "$UNDEFINED_VARIABLE"
        echo "This line should not execute."
        ;;

    failure)
        echo "Testing set -e..."
        false
        echo "This line should not execute."
        ;;

    pipeline)
        echo "Testing pipefail..."
        false | true
        echo "This line should not execute."
        ;;

    success)
        echo "Testing successful execution..."
        MESSAGE="Strict mode is working."
        echo "$MESSAGE"
        echo "Script completed successfully."
        ;;

    *)
        echo "Usage: $0 {undefined|failure|pipeline|success}"
        exit 1
        ;;

esac
