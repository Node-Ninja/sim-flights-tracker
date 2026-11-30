#!/usr/bin/env bash
# Release gate: run before handing over or uploading a bundle.
#
#  1. analyze + tests (including the resource-shrinking guard)
#  2. a real release APK (same R8/resource shrinking and upload-key signature
#     as the Play bundle, but App Check in debug mode so it can load data)
#     is installed and cold-started on the connected phone; fails on a
#     Flutter error, a crash, a hang on the splash, or no live data
#  3. the Play bundle itself is built without the test flag and checked for
#     the debug token
#
# Usage: tool/release_check.sh [adb-serial]   (default: first non-emulator)
set -euo pipefail
cd "$(dirname "$0")/.."

PKG=za.co.simflightstracker.www
# The registered App Check debug token: from the environment, or the
# gitignored file .app_check_debug_token in the project root. Never commit it.
TOKEN=${APP_CHECK_DEBUG_TOKEN:-$(cat .app_check_debug_token 2>/dev/null || true)}
[ -n "$TOKEN" ] || { echo "FAIL: set APP_CHECK_DEBUG_TOKEN or create .app_check_debug_token"; exit 1; }
SERIAL=${1:-$(adb devices | awk 'NR>1 && $2=="device" && $1 !~ /^emulator/ {print $1; exit}')}
[ -n "$SERIAL" ] || { echo "FAIL: no phone connected over adb"; exit 1; }
A() { adb -s "$SERIAL" "$@"; }
fail() { echo "FAIL: $*"; exit 1; }

echo "== analyze + tests"
flutter analyze >/dev/null || fail "flutter analyze"
flutter test >/dev/null || fail "flutter test"

echo "== release APK on $(A shell getprop ro.product.model | tr -d '\r')"
flutter build apk --release --dart-define=APP_CHECK_DEBUG=true \
  --dart-define=APP_CHECK_DEBUG_TOKEN="$TOKEN" >/dev/null
if ! A install -r build/app/outputs/flutter-apk/app-release.apk >/dev/null; then
  fail "install refused (a Play or debug-signed copy is on the phone; uninstall it after checking with the owner)"
fi
# Pre-grant notifications so Android's permission dialog doesn't cover the
# app when the UI is checked.
A shell pm grant $PKG android.permission.POST_NOTIFICATIONS >/dev/null 2>&1 || true
A logcat -c
A shell am force-stop $PKG
A shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 15

PID=$(A shell pidof $PKG 2>/dev/null | tr -d "\r" || true)
[ -n "$PID" ] || fail "app is not running after start (crash)"
LOG=$(A logcat -d --pid="$PID" || true)
if grep -qE "E flutter|FATAL EXCEPTION" <<<"$LOG"; then
  grep -E "E flutter|FATAL" <<<"$LOG" | head -20
  fail "errors in the start-up log"
fi
# The first frame reached the accessibility tree (not stuck on the splash),
# and, when Home is showing, live numbers loaded. (If someone taps into
# another page meanwhile, only the rendering check applies.)
A shell uiautomator dump /sdcard/sft_ui.xml >/dev/null 2>&1 || true
UI=$(A shell cat /sdcard/sft_ui.xml 2>/dev/null || true)
grep -q "package=\"$PKG\".*content-desc=\"[^\"]" <<<"$UI" \
  || fail "no app UI after 15 s (stuck on the splash?)"
if grep -q "in the air" <<<"$UI"; then
  grep -qE "LIVE · (VATSIM|IVAO)" <<<"$UI" \
    || fail "Home never went live (API or App Check problem?)"
else
  echo "   note: Home wasn't on screen (phone in use?), live-data check skipped"
fi
echo "   starts, renders and loads live data"

echo "== Play bundle"
flutter build appbundle --release >/dev/null
AAB=build/app/outputs/bundle/release/app-release.aab
if unzip -p "$AAB" base/lib/arm64-v8a/libapp.so | grep -aq "$TOKEN"; then
  fail "the Play bundle contains the App Check debug token"
fi
echo "PASS: $AAB ($(grep '^version' pubspec.yaml))"
