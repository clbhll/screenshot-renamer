#!/bin/bash

set -uo pipefail

SCREENSHOTS_DIR="${1:-$HOME/Desktop}"
BIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OCR_BIN="$BIN_DIR/screenshot-ocr"
STATE_DIR="${SCREENSHOT_RENAMER_STATE_DIR:-$HOME/.local/state}"
LOG="$STATE_DIR/screenshot-renamer.log"

mkdir -p "$STATE_DIR"
shopt -s nullglob

for screenshot in \
    "$SCREENSHOTS_DIR"/Screenshot*.png \
    "$SCREENSHOTS_DIR"/"Screen Shot"*.png; do
    [ -e "$screenshot" ] || continue

    first_size=$(stat -f%z "$screenshot" 2>/dev/null || echo 0)
    sleep 0.4
    second_size=$(stat -f%z "$screenshot" 2>/dev/null || echo 0)
    [ "$first_size" = "$second_size" ] || continue

    recognized_text=$("$OCR_BIN" "$screenshot" 2>/dev/null || true)
    slug=$(printf '%s' "$recognized_text" \
        | tr '[:upper:]' '[:lower:]' \
        | tr -c 'a-z0-9' ' ' \
        | xargs \
        | awk '{ count = NF > 6 ? 6 : NF; for (i = 1; i <= count; i++) printf "%s%s", (i > 1 ? "-" : ""), $i }' \
        | cut -c1-50 \
        | sed 's/-*$//')

    timestamp=$(date +%Y%m%d-%H%M%S)
    if [ -n "$slug" ]; then
        basename="$slug-$timestamp"
    else
        basename="shot-$timestamp"
    fi

    destination="$SCREENSHOTS_DIR/$basename.png"
    suffix=1
    while [ -e "$destination" ]; do
        destination="$SCREENSHOTS_DIR/$basename-$suffix.png"
        suffix=$((suffix + 1))
    done

    if mv -n "$screenshot" "$destination"; then
        printf "%s '%s' -> '%s'\n" \
            "$(date '+%F %T')" \
            "$(basename "$screenshot")" \
            "$(basename "$destination")" >> "$LOG"

        osascript - "$destination" >/dev/null 2>&1 <<'APPLESCRIPT' || true
on run arguments
    set imageFile to POSIX file (item 1 of arguments)
    set the clipboard to (read imageFile as «class PNGf»)
end run
APPLESCRIPT
    fi
done
