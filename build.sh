#!/bin/bash
# Builds "Stay Awake.app" next to this script.
set -euo pipefail
cd "$(dirname "$0")"
APP="Stay Awake.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp Info.plist "$APP/Contents/"
swiftc -O -target "$(uname -m)-apple-macos14.0" main.swift -o "$APP/Contents/MacOS/StayAwake"
codesign --force --sign - "$APP"
echo "Built $APP"
