#!/bin/bash

SERVICE="systemd-resolved"

echo "Service to check: $SERVICE"

read -r -p "Do you want to check the status? (y/n): " CHOICE

if [ "$CHOICE" = "y" ]; then

    systemctl status "$SERVICE" --no-pager

    if systemctl is-active --quiet "$SERVICE"; then
        echo "Service '$SERVICE' is active."
    else
        echo "Service '$SERVICE' is not active."
    fi

elif [ "$CHOICE" = "n" ]; then
    echo "Skipped."
else
    echo "Invalid choice. Please enter y or n."
fi
