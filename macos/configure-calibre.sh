#!/bin/bash
set -euo pipefail

usage() {
    cat <<'EOF'
Configure calibre to open EPUB, MOBI, AZW3 and AZW4 with the macOS default application.

Usage: ./macos/configure-calibre.sh /path/to/calibre.app
       ./macos/configure-calibre.sh --help

Close calibre before running this command. Set theReader as the default app
for EPUB, MOBI, AZW3 and AZW4 in Finder separately; that setting applies system-wide.
The script preserves calibre's other internal-viewer format settings and does
not change books. CALIBRE_CONFIG_DIRECTORY, when set, selects the calibre
configuration directory just as it does for calibre itself.

Examples:
  ./macos/configure-calibre.sh /Applications/calibre.app
  ./macos/configure-calibre.sh "$HOME/Applications/calibre.app"

To undo this change, open calibre Preferences > Interface > Behavior and
enable the desired formats in the internal viewer list.
EOF
}

if [[ $# -eq 1 && "$1" == "--help" ]]; then
    usage
    exit 0
fi
if [[ $# -ne 1 || "$1" == -* ]]; then
    usage >&2
    exit 2
fi

calibre_debug="$1/Contents/MacOS/calibre-debug"
if [[ ! -x "$calibre_debug" ]]; then
    printf 'Cannot find calibre-debug in the specified calibre.app: %s\n' "$1" >&2
    exit 1
fi

if ! running=$(osascript -e 'application "calibre" is running'); then
    printf 'Could not check whether calibre is running. Close it and try again.\n' >&2
    exit 1
fi
if [[ "$running" != "false" ]]; then
    printf 'Close calibre before changing its preferences.\n' >&2
    exit 1
fi

"$calibre_debug" -c '
from calibre.gui2 import config

formats = config["internally_viewed_formats"]
if not isinstance(formats, (list, tuple)) or not all(isinstance(item, str) for item in formats):
    raise ValueError("Unexpected calibre internal-viewer configuration")
updated = [item for item in formats if item.upper() not in {"EPUB", "MOBI", "AZW3", "AZW4"}]
if updated != list(formats):
    config["internally_viewed_formats"] = updated
print("calibre will use the macOS default application for EPUB, MOBI, AZW3 and AZW4.")
print("Choose theReader as the default application for each format in Finder.")
'
