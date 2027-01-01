#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
APP="家庭网络.app"
rm -rf "$APP" "家庭网络-Mac版.zip"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -o "$APP/Contents/MacOS/HomeNetwork" Sources/main.swift -framework Cocoa -framework WebKit
cp Info.plist "$APP/Contents/Info.plist"
cp AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --deep --sign - "$APP" || true
ditto -c -k --keepParent "$APP" "家庭网络-Mac版.zip"
ls -lh "家庭网络-Mac版.zip"
