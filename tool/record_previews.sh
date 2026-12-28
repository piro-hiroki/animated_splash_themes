#!/bin/sh
# Re-record every README preview GIF (doc/*.gif) from a booted iOS simulator.
#
#   tool/record_previews.sh [simulator-udid]
#
# Needs: flutter, ffmpeg, python3, and a booted simulator (default: "booted").
set -eu

DEVICE="${1:-booted}"
BUNDLE_ID="com.example.animatedSplashThemesExample"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VIDEO="$(mktemp -d)/previews.mp4"

cd "$ROOT/example"
flutter build ios --simulator --debug -t lib/record_previews.dart
xcrun simctl install "$DEVICE" build/ios/iphonesimulator/Runner.app
xcrun simctl status_bar "$DEVICE" override --time "9:41" \
  --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3

xcrun simctl io "$DEVICE" recordVideo --codec h264 --force "$VIDEO" &
RECORDER=$!
sleep 2
xcrun simctl launch "$DEVICE" "$BUNDLE_ID"
# 3s lead-in + 6 styles x ~6.3s, with some slack.
sleep 52
kill -INT "$RECORDER"
wait "$RECORDER" || true

xcrun simctl terminate "$DEVICE" "$BUNDLE_ID" || true
xcrun simctl status_bar "$DEVICE" clear

cd "$ROOT"
python3 tool/split_previews.py "$VIDEO" doc
