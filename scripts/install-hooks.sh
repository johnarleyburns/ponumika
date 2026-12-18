#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
git config core.hooksPath scripts/git-hooks
chmod +x scripts/git-hooks/* scripts/*.sh
echo "Hooks installed (core.hooksPath=scripts/git-hooks)"
