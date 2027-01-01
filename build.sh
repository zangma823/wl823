#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
APP="家庭网络.app"
rm -rf "$APP" "家庭网络-Mac版.zip"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -target arm64-apple-macosx11.0 -o /tmp/HomeNetwork-arm64 Sources/main.swift -framework Cocoa -framework WebKit
swiftc -O -target x86_64-apple-macosx11.0 -o /tmp/HomeNetwork-x86_64 Sources/main.swift -framework Cocoa -framework WebKit
lipo -create /tmp/HomeNetwork-arm64 /tmp/HomeNetwork-x86_64 -output "$APP/Contents/MacOS/HomeNetwork"
lipo -info "$APP/Contents/MacOS/HomeNetwork"
cp Info.plist "$APP/Contents/Info.plist"
cp AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --deep --sign - "$APP" || true
ditto -c -k --keepParent "$APP" "家庭网络-Mac版.zip"
ls -lh "家庭网络-Mac版.zip"
