#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INDEX_PATH="$SCRIPT_DIR/index.html"
ICON_SRC="$SCRIPT_DIR/gallery.icns"

DEST=""
FORCE=0
for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    *) if [ -z "$DEST" ]; then DEST="$arg"; fi ;;
  esac
done
DEST="${DEST:-/Applications/Gallery.app}"

if [ ! -f "$INDEX_PATH" ]; then
  echo "error: index.html not found at $INDEX_PATH" >&2
  exit 1
fi
if [ ! -f "$ICON_SRC" ]; then
  echo "error: gallery.icns not found at $ICON_SRC" >&2
  exit 1
fi

if [ -e "$DEST" ]; then
  if [ "$FORCE" -ne 1 ]; then
    echo "error: $DEST already exists. Re-run with --force to overwrite." >&2
    exit 1
  fi
  rm -rf "$DEST"
fi

MACOS_DIR="$DEST/Contents/MacOS"
RES_DIR="$DEST/Contents/Resources"
mkdir -p "$MACOS_DIR" "$RES_DIR"

cp "$ICON_SRC" "$RES_DIR/gallery.icns"

# Bake the absolute index.html path into the launcher so the .app is portable
# while the source repo stays the source of truth.
cat > "$MACOS_DIR/Gallery" <<LAUNCHER
#!/bin/bash
HTML_PATH="$INDEX_PATH"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

if [ -x "\$CHROME" ]; then
  "\$CHROME" --app="file://\$HTML_PATH" >/dev/null 2>&1 &
else
  open -na "Google Chrome" --args --app="file://\$HTML_PATH" >/dev/null 2>&1 || open "\$HTML_PATH"
fi
exit 0
LAUNCHER
chmod +x "$MACOS_DIR/Gallery"

cat > "$DEST/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Gallery</string>
  <key>CFBundleDisplayName</key><string>Gallery</string>
  <key>CFBundleIdentifier</key><string>com.gtrush.gallery</string>
  <key>CFBundleVersion</key><string>1.0</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleSignature</key><string>????</string>
  <key>CFBundleExecutable</key><string>Gallery</string>
  <key>CFBundleIconFile</key><string>gallery</string>
  <key>LSMinimumSystemVersion</key><string>10.13</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

printf 'APPL????' > "$DEST/Contents/PkgInfo"

# Refresh LaunchServices so Spotlight picks up the new bundle id/icon promptly.
touch "$DEST"

echo "Gallery.app installed at $DEST. Launch from Spotlight or run: open -a Gallery"
