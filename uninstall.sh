#!/bin/bash

set -euo pipefail

PLIST="$HOME/Library/LaunchAgents/com.calebhill.screenshot-renamer.plist"
DOMAIN="gui/$(id -u)"

launchctl bootout "$DOMAIN" "$PLIST" 2>/dev/null || true

for file in \
    "$PLIST" \
    "$HOME/.local/bin/screenshot-renamer" \
    "$HOME/.local/bin/screenshot-ocr"; do
    if [ -e "$file" ]; then
        rm "$file"
        echo "Removed $file"
    fi
done

echo "Screenshot Renamer has been uninstalled. Your screenshots and logs were kept."
