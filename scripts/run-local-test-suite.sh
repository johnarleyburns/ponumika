#!/usr/bin/env bash
# Local Swift test run, serialized with a lock so two agents/hooks never run
# `swift test` at once in the same checkout.
set -euo pipefail
cd "$(dirname "$0")/.."
LOCK=".build/test.lock"
mkdir -p .build
for _ in $(seq 1 120); do
  if mkdir "$LOCK" 2>/dev/null; then break; fi
  sleep 2
done
trap 'rmdir "$LOCK" 2>/dev/null || true' EXIT
scripts/check-ci-guards.sh
swift test --no-parallel
