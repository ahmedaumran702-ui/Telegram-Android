#!/usr/bin/env bash
set -euo pipefail
SDK="${ANDROID_HOME:-/usr/local/lib/android/sdk}"
SDKMANAGER="$(find "$SDK/cmdline-tools" -name sdkmanager -type f 2>/dev/null | head -1 || true)"
if [ -z "$SDKMANAGER" ]; then echo "sdkmanager not found"; exit 1; fi
echo "using $SDKMANAGER"
sudo rm -rf "$SDK/ndk" "$SDK/system-images" || true
( yes 2>/dev/null | "$SDKMANAGER" --install "ndk;27.2.12479018" "platforms;android-36" "build-tools;36.0.0" > /tmp/sdk.log 2>&1 ) || true
tail -5 /tmp/sdk.log || true
if [ ! -d "$SDK/ndk/27.2.12479018" ]; then echo "NDK 27.2 install failed"; exit 1; fi
echo "sdk.dir=$SDK" > local.properties
echo "ndk.dir=$SDK/ndk/27.2.12479018" >> local.properties
ABI_ARG="${TIQ_ABI:-}"
if [ -n "$ABI_ARG" ]; then
  sed -i "s/abiFilters \"armeabi-v7a\", \"arm64-v8a\", \"x86\", \"x86_64\"/abiFilters \"$ABI_ARG\"/g" TMessagesProj_App/build.gradle
fi
./gradlew TMessagesProj_App:assembleRelease --no-daemon --stacktrace
