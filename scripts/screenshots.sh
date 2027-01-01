#!/usr/bin/env bash
# Pictures of the real app in the iPhone simulator, to compare with the prototype
# (prototype/shots/calm). Started by hand or from a shots/* branch; never a CI gate.
set -euo pipefail
cd "$(dirname "$0")/.."
out="${1:-build/shots}"; mkdir -p "$out"
command -v xcodegen >/dev/null || brew install xcodegen >/dev/null
bash scripts/generate-project.sh >/dev/null
pick() { # kind, preferred word: the newest matching simulator
  xcrun simctl list devices available -j | python3 -c '
import json,sys
kind, word = sys.argv[1:]
d=json.load(sys.stdin)["devices"]
p=[x for r in sorted(d) for x in d[r] if x["name"].startswith(kind)]
best=[x for x in p if (x["name"].endswith(word) if kind=="iPhone" else word in x["name"])] or p
print(best[-1]["udid"])' "$1" "$2"
}
udid=$(pick iPhone Pro)
xcrun simctl boot "$udid" || true
xcrun simctl bootstatus "$udid" -b
xcrun simctl ui "$udid" appearance dark
xcrun simctl status_bar "$udid" override --time 20:58 --batteryState charged --batteryLevel 100
xcodebuild -project Ponumika.xcodeproj -scheme Ponumika -configuration Debug \
  -destination "id=$udid" -derivedDataPath build/sim CODE_SIGNING_ALLOWED=NO build > build/sim.log 2>&1 \
  || { grep -E "error:" build/sim.log | head -20; exit 1; }
app=$(find build/sim/Build/Products -maxdepth 2 -name 'Ponumika.app' -path '*iphonesimulator*' | head -1)
xcrun simctl install "$udid" "$app"
id=guru.parso.ponumika
shot() { # name, launch arguments
  local name=$1; shift
  xcrun simctl terminate "$udid" $id 2>/dev/null || true
  xcrun simctl launch "$udid" $id "$@" >/dev/null
  sleep 6
  xcrun simctl io "$udid" screenshot "$out/$name.png" >/dev/null
}
shot warmup; shot today
shot all -shot.all YES
shot options -shot.options walk
shot progress-empty -shot.tab progress
shot calendar -shot.tab calendar
shot more -shot.tab more
for a in walk med drive yoga box str; do shot "run-$a" -shot.run $a; done
data=$(xcrun simctl get_app_container "$udid" $id data)
xcrun simctl terminate "$udid" $id 2>/dev/null || true
python3 - "$data/Library/Application Support/history.json" <<'PY'
import datetime, json, os, sys
now = datetime.datetime.now(datetime.timezone.utc)
rows = [("walk", 0.1, 32), ("yoga", 1, 20), ("str", 2, 41)]
os.makedirs(os.path.dirname(sys.argv[1]), exist_ok=True)
json.dump([{"id": a, "activityID": a, "seconds": m * 60, "completed": True,
            "startedAt": (now - datetime.timedelta(days=d)).strftime("%Y-%m-%dT%H:%M:%SZ")} for a, d, m in rows],
          open(sys.argv[1], "w"))
PY
shot progress -shot.tab progress
shot today-history
xcrun simctl ui "$udid" content_size extra-extra-extra-large; shot today-large-text
xcrun simctl ui "$udid" content_size large
xcrun simctl ui "$udid" appearance light; shot today-light

# iPad: the same pages at the regular size.
pad=$(pick iPad "Pro")
xcrun simctl boot "$pad" || true; xcrun simctl bootstatus "$pad" -b
xcrun simctl ui "$pad" appearance light
xcrun simctl install "$pad" "$app"
udid=$pad
shot ipad-warmup; shot ipad-today; shot ipad-all -shot.all YES
shot ipad-calendar -shot.tab calendar; shot ipad-progress -shot.tab progress; shot ipad-more -shot.tab more
shot ipad-run -shot.run walk; shot ipad-strength -shot.run str

# Watch: built on its own scheme for the Watch simulator.
watch=$(pick "Apple Watch" "Series")
xcrun simctl boot "$watch" || true; xcrun simctl bootstatus "$watch" -b
xcodebuild -project Ponumika.xcodeproj -scheme PonumikaWatch -configuration Debug \
  -destination "id=$watch" -derivedDataPath build/simw CODE_SIGNING_ALLOWED=NO build > build/simw.log 2>&1 \
  || { grep -E "error:" build/simw.log | head -20; exit 1; }
app=$(find build/simw/Build/Products -maxdepth 2 -name 'Ponumika.app' -path '*watchsimulator*' | head -1)
xcrun simctl install "$watch" "$app"
udid=$watch; id=guru.parso.ponumika.watchkitapp
shot watch-warmup
n=0; for p in today calendar activities progress more; do shot "watch-$p" -shot.page $n; n=$((n+1)); done
for a in med box yoga str walk; do shot "watch-run-$a" -shot.run $a; done
ls -la "$out"
