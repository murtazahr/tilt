#!/bin/bash
# Builds Tilt.app next to this script.
set -euo pipefail
cd "$(dirname "$0")"
swift build -c release --product Tilt
APP=Tilt.app
mkdir -p "$APP/Contents/MacOS"
cp "$(swift build -c release --show-bin-path)/Tilt" "$APP/Contents/MacOS/Tilt"
# Debug symbols contain the full path of the build folder, including the user name.
strip -Sx "$APP/Contents/MacOS/Tilt"
cat > "$APP/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.tilt.privacy</string>
<key>CFBundleName</key><string>Tilt</string>
<key>CFBundleExecutable</key><string>Tilt</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force --sign - "$APP"
echo "Built $PWD/$APP"
