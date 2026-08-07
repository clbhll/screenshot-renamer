#!/bin/bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
STATE_DIR="$HOME/.local/state"
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
PLIST="$LAUNCH_AGENTS_DIR/com.calebhill.screenshot-renamer.plist"
DOMAIN="gui/$(id -u)"

if ! command -v swiftc >/dev/null 2>&1; then
    echo "Swift is required. Install the Xcode Command Line Tools with:" >&2
    echo "  xcode-select --install" >&2
    exit 1
fi

if [ "$#" -gt 1 ]; then
    echo "usage: ./install.sh [screenshot-folder]" >&2
    exit 2
fi

if [ "$#" -eq 1 ]; then
    SCREENSHOTS_DIR="$1"
else
    SCREENSHOTS_DIR=$(defaults read com.apple.screencapture location 2>/dev/null || printf '%s' "$HOME/Desktop")
fi

[ -n "$SCREENSHOTS_DIR" ] || SCREENSHOTS_DIR="$HOME/Desktop"

case "$SCREENSHOTS_DIR" in
    "~") SCREENSHOTS_DIR="$HOME" ;;
    "~/"*) SCREENSHOTS_DIR="$HOME/${SCREENSHOTS_DIR#\~/}" ;;
    /*) ;;
    *) SCREENSHOTS_DIR="$PWD/$SCREENSHOTS_DIR" ;;
esac

mkdir -p "$SCREENSHOTS_DIR" "$BIN_DIR" "$STATE_DIR" "$LAUNCH_AGENTS_DIR"

echo "Building the on-device OCR helper…"
swiftc -O "$PROJECT_DIR/Sources/screenshot-ocr.swift" -o "$BIN_DIR/screenshot-ocr"
install -m 755 "$PROJECT_DIR/Sources/screenshot-renamer.sh" "$BIN_DIR/screenshot-renamer"

launchctl bootout "$DOMAIN" "$PLIST" 2>/dev/null || true

plutil -create xml1 "$PLIST"
plutil -insert Label -string "com.calebhill.screenshot-renamer" "$PLIST"
plutil -insert ProgramArguments -array "$PLIST"
plutil -insert ProgramArguments.0 -string "$BIN_DIR/screenshot-renamer" "$PLIST"
plutil -insert ProgramArguments.1 -string "$SCREENSHOTS_DIR" "$PLIST"
plutil -insert WatchPaths -array "$PLIST"
plutil -insert WatchPaths.0 -string "$SCREENSHOTS_DIR" "$PLIST"
plutil -insert ProcessType -string "Background" "$PLIST"
plutil -insert StandardOutPath -string "$STATE_DIR/screenshot-renamer.output.log" "$PLIST"
plutil -insert StandardErrorPath -string "$STATE_DIR/screenshot-renamer.error.log" "$PLIST"

launchctl bootstrap "$DOMAIN" "$PLIST"

echo "Screenshot Renamer is watching:"
echo "  $SCREENSHOTS_DIR"
echo
echo "Take a screenshot to try it."
