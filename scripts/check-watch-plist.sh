#!/usr/bin/env bash
# The released Watch app must keep background location. Without it an outdoor walk
# loses its route when the wrist goes down (and Cladiron once crashed on start).
set -euo pipefail
arch="${1:?usage: check-watch-plist.sh <xcarchive>}"
app=$(find "$arch/Products" -type d -name '*.app' -path '*/Watch/*' | head -1)
[ -n "$app" ] || { echo "Watch app not found in $arch" >&2; exit 1; }
plist="$app/Info.plist"
/usr/libexec/PlistBuddy -c 'Print :UIBackgroundModes' "$plist" | grep -q location \
  || { echo "Watch Info.plist has no background location" >&2; exit 1; }
/usr/libexec/PlistBuddy -c 'Print :NSLocationWhenInUseUsageDescription' "$plist" >/dev/null
/usr/libexec/PlistBuddy -c 'Print :WKBackgroundModes' "$plist" | grep -q workout-processing \
  || { echo "Watch Info.plist has no workout-processing" >&2; exit 1; }
# Using HealthKit without these two texts ends the app.
/usr/libexec/PlistBuddy -c 'Print :NSHealthShareUsageDescription' "$plist" >/dev/null
/usr/libexec/PlistBuddy -c 'Print :NSHealthUpdateUsageDescription' "$plist" >/dev/null
/usr/libexec/PlistBuddy -c 'Print :WKApplication' "$plist" >/dev/null
echo "Watch Info.plist: ok"
