#!/usr/bin/env bash
# Fast structural guards (<1s). Run by CI before the expensive jobs and by
# `make ci-guards` before pushing.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
bad() { echo "GUARD FAILED: $*" >&2; fail=1; }

# 1. Swift 6: no language-mode downgrade, no disabled strict concurrency.
if grep -rnE 'swiftLanguageMode\(\.v[345]\)|SWIFT_VERSION: *"?[345]' Package.swift project.yml; then
  bad "Swift language mode below 6"
fi
if grep -rnE 'SWIFT_STRICT_CONCURRENCY: *"?(minimal|targeted)' project.yml; then
  bad "strict concurrency must be 'complete'"
fi
if grep -rnE '@unchecked Sendable|nonisolated\(unsafe\)' Sources App Watch Shared 2>/dev/null; then
  bad "unchecked Sendable / nonisolated(unsafe) needs an explicit review; remove or justify in CLAUDE.md"
fi

# 2. Privacy invariants: no analytics/telemetry/ads SDKs, no account systems.
if grep -rniE 'firebase|crashlytics|amplitude|mixpanel|segment\.|appsflyer|admob|sentry|posthog' \
     Package.swift project.yml Sources App Watch Shared 2>/dev/null; then
  bad "telemetry/ads/analytics dependency (Ponumika ships none)"
fi

# 3. Secrets must never be committed.
if git ls-files | grep -E '\.(p12|p8|mobileprovision)$|Secrets\.xcconfig$'; then
  bad "signing/secret material is tracked"
fi
if git ls-files -z | xargs -0 grep -nE -- '-----BEGIN (RSA |EC )?PRIVATE KEY-----' 2>/dev/null; then
  bad "private key material in repo"
fi
# 4. Design tokens: phone type sizes come only from the design system.
if grep -rnE '\.font\(\.system\(size: *[0-9]' App Watch Shared 2>/dev/null; then
  bad "hard-coded font size in App/; use design-system tokens (docs/DESIGN_SYSTEM.md)"
fi

# 5. Design system (docs/DESIGN_SYSTEM.md): colours come from Palette/Tokens, not raw system colours.
if grep -rnE 'Color\.(green|orange|red|yellow|blue)\b|\.foregroundStyle\(\.(green|orange|red|yellow)\)|\.tint\(\.(green|orange|gray)\)' App Watch Shared 2>/dev/null; then
  bad "raw colour in App/Watch/Shared; use Tokens (tk.accent, tk.good, tk.caution) from Palette"
fi
# 5b. One button language: Liquid Glass styles from Shared/Components.swift.
if grep -rnE 'buttonStyle\(\.(bordered|borderedProminent)\)' App Watch Shared 2>/dev/null; then
  bad "use the glass button styles (Shared/Components.swift), not bordered styles"
fi
# 5c. Reduce Motion: any view that animates must read the setting.
for f in $(grep -rlE 'TimelineView\(\.animation|\.animation\(|withAnimation' App Watch Shared 2>/dev/null); do
  if ! grep -q 'accessibilityReduceMotion' "$f"; then
    bad "$f animates but does not read accessibilityReduceMotion"
  fi
done

# 5d. Siri and Shortcuts offer exactly the catalog's activities.
if ! diff <(grep -oE 'entry\("[a-z]+", "' Sources/PonumikaCore/ActivityCatalog.swift | cut -d'"' -f2 | sort) \
          <(grep -rhoE '^    case [a-z]+$' App --include=StartActivityIntent.swift | awk '{print $2}' | sort); then
  bad "ActivityChoice in StartActivityIntent.swift differs from ActivityCatalog"
fi

# 6. Figures: every catalog activity has its prototype scene (tile still and run frames) for phone and watch.
if ! python3 - <<'PY'
import json, os, re, sys
ids = re.findall(r'entry\("(\w+)"', open("Sources/PonumikaCore/ActivityCatalog.swift").read())
bad = []
for dev in ("phone", "watch"):
    d = f"Resources/Figures/{dev}"
    try:
        m = json.load(open(f"{d}/figures.json"))
    except Exception as e:
        bad.append(f"{d}/figures.json: {e}"); continue
    for i in ids:
        if i not in m["tile"] or i not in m["run"]:
            bad.append(f"{dev}: no figure for {i}"); continue
        for f in [m["tile"][i]] + m["run"][i]["frames"]:
            if not os.path.exists(f"{d}/{f}"): bad.append(f"{dev}: missing {f}")
        if not m["run"][i]["frames"]: bad.append(f"{dev}: no frames for {i}")
print("\n".join(bad)); sys.exit(1 if bad else 0)
PY
then bad "figure assets incomplete (see design/figures-src/render_figures.py)"; fi

# 7. Apple Watch size: our assets stay well inside Apple's 75 MB watchOS limit.
bash scripts/check-watch-size.sh source || fail=1

[ "$fail" -eq 0 ] && echo "CI guards: ok"
exit "$fail"
