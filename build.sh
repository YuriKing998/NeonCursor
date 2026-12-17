#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
APP_NAME="NeonCursor"
BUILD_DIR=".build/release"
APP_BUNDLE="$APP_NAME.app"

swift build -c release
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"
cp "$BUILD_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
cat > "$APP_BUNDLE/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>NeonCursor</string>
<key>CFBundleIdentifier</key><string>com.local.neoncursor</string>
<key>CFBundleName</key><string>NeonCursor</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>NSHighResolutionCapable</key><true/>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
/usr/bin/codesign --force --deep --sign - "$APP_BUNDLE"
echo "构建完成：$APP_BUNDLE"
echo "启动命令：open $APP_BUNDLE"
