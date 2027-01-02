#!/usr/bin/env bash
# Pictures of the real app in the iPhone simulator, to compare with the prototype
# (prototype/shots/calm). Started by hand or from a shots/* branch; never a CI gate.
set -euo pipefail
cd "$(dirname "$0")/.."
out="${1:-build/shots}"; mkdir -p "$out"
what="${2:-iphone}" # iphone, ipad or watch: one device per run, each needs its own long build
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
case $what in iphone) udid=$(pick iPhone Pro);; ipad) udid=$(pick iPad Pro);; watch) udid=$(pick "Apple Watch" Series);; esac
xcrun simctl boot "$udid" || true
xcrun simctl bootstatus "$udid" -b
scheme=Ponumika; sdk=iphonesimulator; id=guru.parso.ponumika
if [ "$what" = watch ]; then scheme=PonumikaWatch; sdk=watchsimulator; id=guru.parso.ponumika.watchkitapp; fi
xcodebuild -project Ponumika.xcodeproj -scheme $scheme -configuration Debug \
  -destination "id=$udid" -derivedDataPath build/sim CODE_SIGNING_ALLOWED=NO build > build/sim.log 2>&1 \
  || { grep -E "error:" build/sim.log | head -20; exit 1; }
app=$(find build/sim/Build/Products -maxdepth 2 -name 'Ponumika.app' -path "*$sdk*" | head -1)
xcrun simctl install "$udid" "$app"
shot() { # name, launch arguments
  local name=$1; shift
  xcrun simctl terminate "$udid" $id 2>/dev/null || true
  xcrun simctl launch "$udid" $id "$@" >/dev/null
  sleep "${wait:-6}"
  xcrun simctl io "$udid" screenshot "$out/$name.png" >/dev/null
}
case $what in
iphone)
xcrun simctl ui "$udid" appearance dark
xcrun simctl status_bar "$udid" override --time 20:58 --batteryState charged --batteryLevel 100
shot warmup; shot today
shot all -shot.all YES
shot options -shot.options walk
shot progress-empty -shot.tab progress
shot calendar -shot.tab calendar
shot more -shot.tab more
for a in walk med drive yoga box str; do shot "run-$a" -shot.run $a; done
for a in walk str box yoga; do shot "heart-$a" -shot.run $a -shot.heart 128; done
shot books -shot.books YES
shot book -shot.book art_of_war_librivox
# A book with your place, a chapter named in the file and a bookmark.
xcrun simctl terminate "$udid" $id 2>/dev/null || true
echo '{"books":[{"book":{"id":"art_of_war_librivox","title":"The Art of War","author":"Sun Tzu"},"chapters":[{"title":"Laying Plans","url":"https://archive.org/download/art_of_war_librivox/art_of_war_01-02_sun_tzu_64kb.mp3","seconds":900}],"place":{"chapter":0,"seconds":42},"speed":1,"heardAt":0,"marks":[{"id":"m","place":{"chapter":0,"seconds":30},"note":"Good line","kind":"mine"}]}]}' \
  > "$(xcrun simctl get_app_container "$udid" $id data)/Library/Application Support/audiobooks.json"
shot book-marks -shot.book art_of_war_librivox
shot radio -shot.coach radio
# A song needs a moment to load from archive.org; the picture shows its title and credit.
wait=20 shot run-music -shot.run walk -run.music YES -music.style upbeat
shot music -shot.music library
shot music-free -shot.music piano
shot pods -shot.pods science
for c in hub ready goal tests test race method; do shot "coach-$c" -shot.coach $c; done
shot apple-music -shot.apple YES
wait=20 shot read-list -shot.read list
wait=20 shot read-book -shot.read book
shot show -shot.show https://feeds.npr.org/510298/podcast.xml
shot exercise -shot.exercise Barbell_Squat
data=$(xcrun simctl get_app_container "$udid" $id data)
xcrun simctl terminate "$udid" $id 2>/dev/null || true
python3 - "$data/Library/Application Support/history.json" <<'PY'
import datetime, json, os, sys
now = datetime.datetime.now(datetime.timezone.utc)
rows = [("walk", 0.1, 32), ("yoga", 1, 20), ("str", 2, 41)]
os.makedirs(os.path.dirname(sys.argv[1]), exist_ok=True)
json.dump([{"id": a, "activityID": a, "seconds": m * 60, "completed": True,
            "startedAt": (now - datetime.timedelta(days=d)).strftime("%Y-%m-%dT%H:%M:%SZ"),
            **({"strength": [{"exerciseID": e, "name": e, "isTimed": False, "sets": [{"reps": 8, "weight": 45}] * n}
                             for e, n in [("Barbell_Squat", 3), ("Pushups", 2)]]} if a == "str" else {})} for a, d, m in rows],
          open(sys.argv[1], "w"))
PY
shot progress -shot.tab progress
shot awards -shot.coach awards
shot strength-week -shot.coach strength
shot data -shot.coach data
shot listening -shot.coach listening
shot today-history
xcrun simctl ui "$udid" content_size extra-extra-extra-large; shot today-large-text
xcrun simctl ui "$udid" content_size large
xcrun simctl ui "$udid" appearance light; shot today-light

;;
ipad)
xcrun simctl ui "$udid" appearance light
wait=12
shot ipad-warmup; shot ipad-today; shot ipad-all -shot.all YES
shot ipad-calendar -shot.tab calendar; shot ipad-progress -shot.tab progress; shot ipad-more -shot.tab more
for a in walk str yoga; do shot "ipad-run-$a" -shot.run $a; done
;;
watch)
wait=12
shot watch-warmup
shot watch-run-str-free -shot.run str
# What the iPhone sends: today's strength exercises.
data=$(xcrun simctl get_app_container "$udid" $id data)
xcrun simctl terminate "$udid" $id 2>/dev/null || true
echo '{"days":[{"day":20000,"items":[{"exerciseID":"Dumbbell_Step_Ups","name":"Dumbbell Step Ups","sets":3,"reps":[8,12],"restSeconds":90,"isTimed":false,"done":[],"note":""}],"last":{"Dumbbell_Step_Ups":{"reps":9,"weight":45}}}]}' \
  > "$data/Library/Application Support/synced-strength.json"
echo '[{"id":"e1","activityID":"yoga","title":"","time":"18:00","minutes":30,"repeatRule":"weekly","weekdays":[0,1,2,3,4,5,6],"skipped":[],"note":"Bring the mat"},{"id":"e2","activityID":"str","title":"","time":"07:30","minutes":45,"repeatRule":"daily","weekdays":[],"skipped":[],"note":""}]' \
  > "$data/Library/Application Support/synced-events.json"
# What "Send to Watch" on the iPhone sends.
echo '{"books":[{"book":{"id":"b1","title":"The Secret Garden","author":"Frances Hodgson Burnett"},"chapters":[{"title":"There Is No One Left","url":"https://archive.org/download/secret_garden_version2_librivox/secretgarden_01_burnett_64kb.mp3","seconds":600},{"title":"Mistress Mary Quite Contrary","url":"https://archive.org/download/secret_garden_version2_librivox/secretgarden_02_burnett_64kb.mp3","seconds":800}],"place":{"chapter":1,"seconds":42},"speed":1,"heardAt":0}]}' \
  > "$data/Library/Application Support/listen.json"
for p in form show activity mine log month listen; do shot "watch-plan-$p" -shot.plan $p; done
n=0; for p in today calendar activities progress more; do shot "watch-$p" -shot.page $n; n=$((n+1)); done
for a in med box yoga str walk; do shot "watch-run-$a" -shot.run $a; done
;;
esac
ls -la "$out"
