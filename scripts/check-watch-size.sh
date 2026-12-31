#!/usr/bin/env bash
# Apple Watch size guard. App Store Connect rejects a watchOS app over 75 MB after app
# thinning ("Maximum build file sizes", App Store Connect Help). The Swift runtime and
# frameworks take a good share, so our own assets get a small budget.
#
#   check-watch-size.sh source            fast: assets that ship in the Watch app (every PR)
#   check-watch-size.sh archive <path>    after `xcodebuild archive`: the real Watch bundle
set -euo pipefail
cd "$(dirname "$0")/.."

LIMIT_MB=75        # Apple's hard limit for the watchOS app (after thinning)
WARN_MB=55         # tell us early
ASSET_BUDGET_MB=20 # our own figures/resources that ship in the Watch app

mb() { echo $(( ($1 + 1023) / 1024 )); }   # KiB -> MiB, rounded up

case "${1:-source}" in
  source)
    kb=0
    for d in Resources/Figures/watch Watch; do
      [ -d "$d" ] && kb=$(( kb + $(du -sk "$d" | cut -f1) ))
    done
    size=$(mb "$kb")
    echo "Watch assets: ${size} MB (budget ${ASSET_BUDGET_MB} MB)"
    if [ "$size" -gt "$ASSET_BUDGET_MB" ]; then
      echo "GUARD FAILED: Watch assets are ${size} MB, over the ${ASSET_BUDGET_MB} MB budget. Apple's limit for the whole watchOS app is ${LIMIT_MB} MB; shrink figures or move them to the iPhone." >&2
      exit 1
    fi
    ;;
  archive)
    arch="${2:?usage: check-watch-size.sh archive <xcarchive>}"
    app=$(find "$arch/Products" -type d -name '*.app' -path '*/Watch/*' 2>/dev/null | head -1 || true)
    if [ -z "$app" ]; then
      echo "GUARD FAILED: Watch app not found in $arch; size not checked" >&2
      exit 1
    fi
    kb=$(du -sk "$app" | cut -f1)
    size=$(mb "$kb")
    exe="$app/$(basename "$app" .app)"
    exe_mb=0
    [ -f "$exe" ] && exe_mb=$(mb $(( $(stat -f%z "$exe" 2>/dev/null || stat -c%s "$exe") / 1024 )))
    echo "Watch app: ${size} MB uncompressed, executable ${exe_mb} MB (limit ${LIMIT_MB} MB, warn at ${WARN_MB} MB)"
    echo "This is before app thinning, so the size users download is smaller."
    du -sk "$app"/* 2>/dev/null | sort -rn | head -8 | awk '{printf "  %6.1f MB  %s\n", $1/1024, $2}'
    if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
      echo "### Watch app size: ${size} MB of ${LIMIT_MB} MB" >> "$GITHUB_STEP_SUMMARY"
    fi
    if [ "$size" -gt "$LIMIT_MB" ]; then
      echo "GUARD FAILED: Watch app is ${size} MB, over Apple's ${LIMIT_MB} MB limit." >&2
      exit 1
    fi
    if [ "$size" -gt "$WARN_MB" ]; then
      echo "::warning::Watch app is ${size} MB; Apple's limit is ${LIMIT_MB} MB."
    fi
    ;;
  *) echo "usage: $0 source | archive <xcarchive>" >&2; exit 2 ;;
esac
