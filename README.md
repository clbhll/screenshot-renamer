# Screenshot Renamer

Give macOS screenshots useful names automatically.

Screenshot Renamer watches your screenshot folder, reads each new image with
Apple's on-device Vision OCR, and renames it after the most prominent text it
finds:

```text
Screenshot 2026-08-07 at 10.42.18 AM.png
    ↓
design-system-documentation-20260807-104218.png
```

The image is also copied to your clipboard, ready to paste. Everything runs
locally on your Mac; screenshots and recognized text never leave your device.

## Requirements

- macOS 12 or later
- Xcode Command Line Tools (`xcode-select --install`)

## Install

```sh
git clone https://github.com/clbhll/screenshot-renamer.git
cd screenshot-renamer
./install.sh
```

The installer detects the folder macOS currently uses for screenshots. If you
want to watch a different folder, pass it explicitly:

```sh
./install.sh "$HOME/Screenshots"
```

New screenshots are renamed automatically. Existing files are left alone.

## How it works

1. A small `launchd` agent watches your screenshot folder.
2. A Swift helper uses Vision to recognize text in each new screenshot.
3. The largest meaningful line becomes a short filename slug.
4. A timestamp prevents collisions, and the image is copied to the clipboard.

If an image has no useful text, it gets a name like
`shot-20260807-104218.png`.

## Change the watched folder

Run the installer again with the new path:

```sh
./install.sh "/path/to/screenshots"
```

If you also want macOS to save screenshots there, press
<kbd>Shift</kbd>-<kbd>Command</kbd>-<kbd>5</kbd>, choose **Options**, then choose
a location under **Save to**.

## Troubleshooting

Check whether the background agent is loaded:

```sh
launchctl print "gui/$(id -u)/com.calebhill.screenshot-renamer"
```

View recent renames and errors:

```sh
tail "$HOME/.local/state/screenshot-renamer.log"
tail "$HOME/.local/state/screenshot-renamer.error.log"
```

After changing macOS's screenshot folder, rerun `./install.sh` so the watcher
uses the new location.

## Uninstall

```sh
./uninstall.sh
```

Your screenshots and log files are not removed.

## Development

Run the compiler and shell integration checks with:

```sh
./test.sh
```

## License

[MIT](LICENSE)
