#!/bin/bash
# build_app.sh — run this once to create MergeCSVColumns.app on your Desktop

set -e

APP="$HOME/Desktop/Wave CSV Fixer.app"
SCRIPT_DIR="$APP/Contents/Resources"
MACOS_DIR="$APP/Contents/MacOS"

echo "Building Wave CSV Fixer.app..."

# ── App bundle structure ───────────────────────────────────────────────────
mkdir -p "$SCRIPT_DIR"
mkdir -p "$MACOS_DIR"

# ── Info.plist ─────────────────────────────────────────────────────────────
cat > "$APP/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>WaveCSVFixer</string>
    <key>CFBundleIdentifier</key>
    <string>com.maker9.wavecsvfixer</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleExecutable</key>
    <string>run</string>
    <key>CFBundleIconFile</key>
    <string></string>
    <key>CFBundleDocumentTypes</key>
    <array>
        <dict>
            <key>CFBundleTypeExtensions</key>
            <array>
                <string>csv</string>
            </array>
            <key>CFBundleTypeName</key>
            <string>CSV File</string>
            <key>CFBundleTypeRole</key>
            <string>Viewer</string>
        </dict>
    </array>
</dict>
</plist>
PLIST

# ── Python processing script ───────────────────────────────────────────────
cat > "$SCRIPT_DIR/wave_fix.py" << 'PYEOF'
#!/usr/bin/env python3
import csv, sys, os

def merge_columns(input_path):
    output_path = os.path.splitext(input_path)[0] + "_merged.csv"
    with open(input_path, newline='', encoding='utf-8-sig') as infile:
        rows = list(csv.reader(infile))
    rows = [r for r in rows if any(field.strip() for field in r)]
    if not rows:
        return f"No data in {os.path.basename(input_path)}"
    max_cols = max(len(r) for r in rows)
    if max_cols < 5:
        return f"ERROR: {os.path.basename(input_path)} has only {max_cols} columns — need at least 5."
    merged_rows = []
    for row in rows:
        while len(row) < 5:
            row.append('')
        col4, col5 = row[3], row[4]
        merged = (col4 + ' ' + col5).strip() if (col4 and col5) else (col4 or col5)
        merged_rows.append(row[:3] + [merged] + row[5:])
    with open(output_path, 'w', newline='', encoding='utf-8') as outfile:
        csv.writer(outfile, quoting=csv.QUOTE_MINIMAL).writerows(merged_rows)
    return f"Saved: {output_path}"

messages = []
for path in sys.argv[1:]:
    if not os.path.isfile(path):
        messages.append(f"Not a file: {path}")
    elif not path.lower().endswith('.csv'):
        messages.append(f"Skipped (not .csv): {os.path.basename(path)}")
    else:
        messages.append(merge_columns(path))

msg = "\n".join(messages) if messages else "No CSV files received."
# Show result via osascript dialog
import subprocess
subprocess.run(["osascript", "-e",
    f'display dialog "{msg}" buttons {{"OK"}} default button "OK" with title "Merge CSV Columns"'])
PYEOF

# ── Launcher shell script (the actual executable) ──────────────────────────
cat > "$MACOS_DIR/run" << 'SHEOF'
#!/bin/bash
SCRIPT="$(dirname "$0")/../Resources/wave_fix.py"
# Pass all dropped files as arguments
/usr/bin/python3 "$SCRIPT" "$@"
SHEOF

chmod +x "$MACOS_DIR/run"

echo ""
echo "✅  Done! Wave CSV Fixer.app is on your Desktop."
echo ""
echo "HOW TO USE:"
echo "  Drag one or more .csv files onto Wave CSV Fixer.app"
echo "  Output files are saved next to each input as  filename_merged.csv"
echo ""
echo "NOTE: macOS may show a security warning the first time."
echo "  If so: right-click the app → Open → Open (to allow it once)."
