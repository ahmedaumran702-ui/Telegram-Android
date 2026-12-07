#!/usr/bin/env bash
set -euo pipefail
SDK="${ANDROID_HOME:-/usr/local/lib/android/sdk}"
SDKMANAGER="$(find "$SDK/cmdline-tools" -name sdkmanager -type f 2>/dev/null | head -1 || true)"
if [ -z "$SDKMANAGER" ]; then echo "sdkmanager not found"; exit 1; fi
echo "using $SDKMANAGER"
sudo rm -rf "$SDK/ndk" "$SDK/system-images" || true
yes | "$SDKMANAGER" --install "ndk;27.2.12479018" "platforms;android-36" "build-tools;36.0.0" > /dev/null
echo "sdk.dir=$SDK" > local.properties
echo "ndk.dir=$SDK/ndk/27.2.12479018" >> local.properties
./gradlew TMessagesProj_App:assembleRelease --no-daemon --stacktrace
