#!/usr/bin/env bash
# Single source of truth for PR validation, used by pr-validation.yml.
set -euo pipefail
cd "${CI_VALIDATE_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
step() { echo "::group::$*"; echo "=== $* ==="; }
endstep() { echo "::endgroup::"; }

step "Shell syntax"
while IFS= read -r f; do bash -n "$f" || { echo "Shell syntax error: $f" >&2; exit 1; }; done < <(git ls-files '*.sh' 'scripts/git-hooks/*')
endstep

step "Workflow YAML"
while IFS= read -r f; do
  ruby -ryaml -e 'YAML.safe_load(File.read(ARGV[0]), aliases: true)' "$f" || { echo "Invalid YAML: $f" >&2; exit 1; }
done < <(git ls-files '.github/workflows/*.yml')
endstep

[[ "${1:-}" == "--fast" ]] && exit 0

step "Structural guards"
bash scripts/check-ci-guards.sh
endstep

step "Swift package tests"
swift test --no-parallel
endstep

step "Repository hygiene"
git diff --check
endstep

step "Select stable Xcode"
XCODE=$(find /Applications -maxdepth 1 -type d -name 'Xcode_*.app' ! -iname '*beta*' ! -iname '*rc*' -print | sort -V | tail -1)
test -n "$XCODE"
sudo xcode-select -s "$XCODE"
xcodebuild -version
endstep

step "Regenerate Xcode project"
command -v xcodegen >/dev/null || brew install xcodegen
make project
endstep

step "iOS + watchOS build"
bash scripts/build-apps-for-validation.sh
endstep
