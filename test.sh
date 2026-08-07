#!/bin/bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEST_DIR=$(mktemp -d /tmp/screenshot-renamer-tests.XXXXXX)
trap 'rm -rf "$TEST_DIR"' EXIT

bash -n \
    "$PROJECT_DIR/install.sh" \
    "$PROJECT_DIR/uninstall.sh" \
    "$PROJECT_DIR/Sources/screenshot-renamer.sh"

mkdir -p "$TEST_DIR/module-cache" "$TEST_DIR/bin" "$TEST_DIR/screenshots"
swiftc \
    -module-cache-path "$TEST_DIR/module-cache" \
    -warnings-as-errors \
    "$PROJECT_DIR/Sources/screenshot-ocr.swift" \
    -o "$TEST_DIR/bin/screenshot-ocr-compiled"

set +e
"$TEST_DIR/bin/screenshot-ocr-compiled" > "$TEST_DIR/usage.txt" 2>&1
usage_status=$?
set -e

[ "$usage_status" -eq 2 ]
grep -q '^usage: screenshot-ocr <image>$' "$TEST_DIR/usage.txt"

install -m 755 "$PROJECT_DIR/Sources/screenshot-renamer.sh" "$TEST_DIR/bin/screenshot-renamer"
install -m 755 "$PROJECT_DIR/Tests/fake-ocr.sh" "$TEST_DIR/bin/screenshot-ocr"
touch "$TEST_DIR/screenshots/Screenshot 2026-08-07 at 10.42.18 AM.png"

SCREENSHOT_RENAMER_STATE_DIR="$TEST_DIR/state" \
    "$TEST_DIR/bin/screenshot-renamer" "$TEST_DIR/screenshots"

renamed=$(find "$TEST_DIR/screenshots" -maxdepth 1 -type f -name 'design-system-documentation-*.png')
[ -n "$renamed" ]
[ ! -e "$TEST_DIR/screenshots/Screenshot 2026-08-07 at 10.42.18 AM.png" ]

echo "All tests passed."
