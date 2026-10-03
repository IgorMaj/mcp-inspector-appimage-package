#!/usr/bin/env bash
set -euo pipefail

APPDIR="Inspector.AppDir"
TMPDIR="$(mktemp -d)"

cleanup() {
    rm -rf "$TMPDIR"
}
trap cleanup EXIT

TOOL="$TMPDIR/appimagetool-x86_64.AppImage"

echo "Fetching latest appimagetool..."

DOWNLOAD_URL="$(
    curl -fsSL https://api.github.com/repos/AppImage/appimagetool/releases/latest |
    grep -o '"browser_download_url": *"[^"]*appimagetool-x86_64.AppImage"' |
    head -n1 |
    sed -E 's/.*"browser_download_url": *"([^"]+)".*/\1/'
)"

if [[ -z "$DOWNLOAD_URL" ]]; then
    echo "Failed to find latest x86_64 appimagetool release." >&2
    exit 1
fi

curl -fL "$DOWNLOAD_URL" -o "$TOOL"
chmod +x "$TOOL"

echo "Packaging $APPDIR..."
"$TOOL" "$APPDIR"

echo "Done."
