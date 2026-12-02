#!/bin/sh
# Install Balloons: curl -fsSL https://kaaneryilmaz.com/balloons/install.sh | sh
# Downloads the signed app, puts it in /Applications (or ~/Applications) and opens it.
set -eu

URL="${BALLOONS_URL:-https://github.com/keryilmaz/balloons/releases/latest/download/Balloons.zip}"
DEST="${BALLOONS_DEST:-/Applications}"

[ "$(uname)" = Darwin ] || { echo "Balloons is a Mac app."; exit 1; }
if [ ! -w "$DEST" ]; then DEST="$HOME/Applications"; mkdir -p "$DEST"; fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "Downloading Balloons…"
curl -fL --progress-bar "$URL" -o "$TMP/Balloons.zip"
ditto -x -k "$TMP/Balloons.zip" "$TMP"
codesign --verify --deep --strict "$TMP/Balloons.app" || { echo "The download didn't pass its signature check. Nothing was installed."; exit 1; }

pkill -x Balloons 2>/dev/null || true
rm -rf "$DEST/Balloons.app"
ditto "$TMP/Balloons.app" "$DEST/Balloons.app"
echo "Installed to $DEST/Balloons.app"

[ -n "${BALLOONS_NO_OPEN:-}" ] || open "$DEST/Balloons.app"
echo "Allow Balloons in System Settings → Privacy & Security → Accessibility when it asks, and your notifications will float up as balloons."
