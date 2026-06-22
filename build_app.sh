#!/bin/bash
# build_app.sh — creates a launchable desktop app from merge-csv.html
#   macOS : Wave CSV Fixer.app on your Desktop (HTML embedded in bundle)
#   Linux : launcher script + .desktop entry installed to ~/.local/share/applications

set -e
PROJ_DIR="$(cd "$(dirname "$0")" && pwd)"
HTML_SRC="$PROJ_DIR/merge-csv.html"

# ─── macOS ──────────────────────────────────────────────────────────────────
if [[ "$(uname)" == "Darwin" ]]; then

  APP="$HOME/Desktop/Wave CSV Fixer.app"
  RESOURCES="$APP/Contents/Resources"
  MACOS_BIN="$APP/Contents/MacOS"

  echo "Building Wave CSV Fixer.app …"
  rm -rf "$APP"
  mkdir -p "$RESOURCES" "$MACOS_BIN"

  # Embed the HTML so the bundle is self-contained
  cp "$HTML_SRC" "$RESOURCES/merge-csv.html"

  cat > "$APP/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>Wave CSV Fixer</string>
    <key>CFBundleIdentifier</key>
    <string>com.lala.wavecsvfixer</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleExecutable</key>
    <string>run</string>
    <key>CFBundleIconFile</key>
    <string></string>
</dict>
</plist>
PLIST

  cat > "$MACOS_BIN/run" << 'SHEOF'
#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
open "$DIR/../Resources/merge-csv.html"
SHEOF

  chmod +x "$MACOS_BIN/run"

  echo ""
  echo "✅  Done!  Wave CSV Fixer.app is on your Desktop."
  echo "    Double-click it to open the tool in your default browser."
  echo ""
  echo "NOTE: macOS may show a security warning the first time."
  echo "  Right-click the app → Open → Open  to allow it once."

# ─── Linux ──────────────────────────────────────────────────────────────────
elif [[ "$(uname)" == "Linux" ]]; then

  LAUNCHER="$PROJ_DIR/wave-csv-fixer.sh"
  DESKTOP_SRC="$PROJ_DIR/wave-csv-fixer.desktop"
  APPS_DIR="$HOME/.local/share/applications"

  echo "Building Wave CSV Fixer launcher …"

  cat > "$LAUNCHER" << 'SHEOF'
#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
xdg-open "$DIR/merge-csv.html"
SHEOF
  chmod +x "$LAUNCHER"

  # Absolute path to launcher baked into the .desktop file at build time
  cat > "$DESKTOP_SRC" << DEOF
[Desktop Entry]
Version=1.0
Name=Wave CSV Fixer
Comment=Merge withdrawal/deposit CSV columns for Wave accounting import
Exec=$LAUNCHER
Type=Application
Terminal=false
Categories=Office;Utility;
DEOF

  mkdir -p "$APPS_DIR"
  cp "$DESKTOP_SRC" "$APPS_DIR/wave-csv-fixer.desktop"
  command -v update-desktop-database &>/dev/null && update-desktop-database "$APPS_DIR"

  echo ""
  echo "✅  Done!"
  echo "    Launcher : $LAUNCHER"
  echo "    App menu : $APPS_DIR/wave-csv-fixer.desktop"
  echo ""
  echo "You can now find 'Wave CSV Fixer' in your application menu,"
  echo "or double-click wave-csv-fixer.desktop in your file manager."

else
  echo "Unsupported OS: $(uname)" >&2
  exit 1
fi
