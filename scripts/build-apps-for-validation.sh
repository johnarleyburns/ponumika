#!/usr/bin/env bash
# Compile generic device targets in CI. Needs device SDKs, not simulators.
set -euo pipefail
cd "${CI_VALIDATE_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
# Never pass a global -sdk override: the iOS app embeds the watchOS app.
xcodebuild build -project Ponumika.xcodeproj -scheme Ponumika \
    -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO
xcodebuild build -project Ponumika.xcodeproj -scheme PonumikaWatch \
    -destination 'generic/platform=watchOS' CODE_SIGNING_ALLOWED=NO
