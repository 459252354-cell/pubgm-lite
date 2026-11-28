#!/usr/bin/env bash
set -e
mkdir -p ~/.android build/android
if [ ! -f ~/.android/debug.keystore ]; then
  keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android     -keystore ~/.android/debug.keystore -storepass android     -dname "CN=Android Debug,O=Android,C=US" -validity 9999
fi
godot --headless --import
godot --headless --export-release "Android" build/android/PUBGM-Lite.apk
echo "APK built at: build/android/PUBGM-Lite.apk"
