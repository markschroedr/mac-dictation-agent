#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
version="$(tr -d '[:space:]' < VERSION)"
name="Mac-Dictation-Agent-$version-macOS-arm64"
stage="$(mktemp -d)"
ditto -x -k "dist/$name.zip" "$stage"
installer="dist/Install Mac Dictation Agent.app"
[[ ! -e "$installer" ]]
mkdir -p "$installer/Contents/"{MacOS,Helpers,Resources}
ditto "$stage/$name/runtime" "$installer/Contents/Resources/runtime"
ditto "$stage/$name/MacDictationAgent.app" "$installer/Contents/Helpers/MacDictationAgent.app"
swiftc -O -target arm64-apple-macos14.0 scripts/Installer.swift -o "$installer/Contents/MacOS/Installer"
plist="$installer/Contents/Info.plist"
plutil -create xml1 "$plist"
plutil -insert CFBundleIdentifier -string com.markschroedr.mac-dictation.installer "$plist"
plutil -insert CFBundleExecutable -string Installer "$plist"
plutil -insert CFBundlePackageType -string APPL "$plist"
plutil -insert CFBundleName -string 'Install Mac Dictation Agent' "$plist"
plutil -insert CFBundleVersion -string "$version" "$plist"
plutil -insert CFBundleShortVersionString -string "$version" "$plist"
plutil -insert LSMinimumSystemVersion -string 14.0 "$plist"
if [[ -n "${DEVELOPER_ID_APPLICATION:-}" ]]; then
  codesign --verify --deep --strict -R '=anchor apple generic and certificate leaf[subject.OU] = "72UM459942"' "$installer/Contents/Helpers/MacDictationAgent.app"
  codesign --sign "$DEVELOPER_ID_APPLICATION" --options runtime --timestamp "$installer"
else
  codesign --sign - "$installer"
fi
codesign --verify --deep --strict "$installer"
