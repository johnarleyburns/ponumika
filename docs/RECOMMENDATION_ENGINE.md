# Cladiron Today: recommendation engine notes

Status: working prototype in the web preview (`v11.js`). Same design carries to the iPhone app.
Lineage: the strength/workout coach in **parso-workout-ios-app** (Cadence/Cladiron), generalized to all 20 life activities and tuned harder for weather and time of day.

## Principles
- **Based on progress and actual behavior**, not a fixed plan. Suggestions change as history, goals and conditions change.
- **Explainable.** Every pick shows its top reasons (max two on the card, full list under "Why this?"). No black box.
- **Honest about evidence.** Activity-level guidance cites studies where they exist (WHO 2020 for weekly activity). Picks that come only from the user's habits say so: "No source yet".
- **Private.** Computed on device from local history. No account, no telemetry, no upload. WeatherKit receives only a coarse location the user allows.
- **Rest counts.** A rest day is a valid pick and counts as a successful day. No streaks to break, no guilt visuals.
- **Fixed order stays fixed.** The engine ranks suggestions only; the tile grid order never changes.

## Inputs
| Signal | Source | Used for |
|---|---|---|
| Time of day, weekday/weekend | system clock, calendar | Prior fit per activity (morning yoga/run, evening strength/read, late sleep, weekday focus blocks, weekend chores) |
| Weather | WeatherKit (iPhone). Preview: manual "Mild / Cold / Rain / Hot" | Outdoor activities (run, walk, cycle, yard) penalized in rain, snow, below 28 F, above 92 F, strong wind; boosted when 50 to 78 F and clear. Indoor options boosted when outdoors is poor |
| History | local session log (last 60 days) | Habit: how often the user did this activity within 2 hours of now; typical session length (median of last 5); done-today and done-yesterday variety penalties |
| Goals | user setting: weekly active minutes (default 150), optional focus activities | Behind-pace boost for exercise activities (only after 3+ logged sessions, so new users are never told they are "behind"); focus activities get a small boost |
| Progress | active minutes this week vs. pace for the day | Same as above; goal met lowers exercise scores |
| Recovery / load | last 24 to 120 hours | Strength needs 36 h between sessions; hard cardio penalized within 20 h; after a hard day, walk/yoga/meditation are boosted; 150+ active minutes over two days with nothing yet today surfaces **Rest** as the pick |
| Health data (iPhone, optional) | HealthKit: sleep, HRV, resting HR, workouts from Watch | Readiness modifier (planned): poor sleep or low HRV lowers intensity, raises rest/gentle options |

## Scoring (v1)
`score = time prior + weekday/weekend + habit + weather + goal gap + focus + recovery + variety`
- All terms are small additive weights (roughly -1.6 to +1.2). Hard blocks: driving is never suggested; sleep only 9 pm to 5 am.
- Top two positive contributors become the reason text. "Something else" moves down the ranked list (top 6).
- Duration: median of the user's last five sessions of that activity; defaults per activity otherwise (strength 40, run 20, walk 20, yoga 15, meditation 10 ...).
- Start launches the activity directly. If another activity is paused, the one-at-a-time sheet appears first.

## What the iPhone app adds
1. **WeatherKit** current conditions plus the hourly forecast, so the engine can say "dry until 6 pm" and shift an outdoor run earlier, or move it indoors ahead of rain. Also air quality and UV.
2. **Strength coaching handoff.** When the pick is Strength, the existing parso-workout-ios-app coach chooses the session (exercises, loads, progression from the DB++ training engine). The Today engine only decides *whether and when*.
3. **Yoga and routines** from the user's own library; a custom routine can be pinned as "my usual".
4. **Watch complications and widgets** show the current pick; Home Screen quick action "Start my pick".
5. **Learning from skips.** Tapping "Something else" lowers that activity for that time-of-day slot a little; finishing a pick raises it. Stored locally.
6. **Optional plan-my-day** (mockup C): up to three picks scheduled across the day with opt-in local reminders.

## Differences from the workout coach
- Scope: all 20 activities, including rest, focus and home activities, not only training.
- Weather and time of day are first-class inputs, not afterthoughts.
- The coach plans *sessions*; this engine plans the *day* and defers to the coach for detail.

## Open questions
- Calibrating weights from real use (A/B on skip rate once there is data).
- How aggressively to move outdoor picks around a forecast window.
- Whether goals should be minutes, days, or per-activity targets.
- Evidence to cite for non-exercise picks (sleep hygiene, focus blocks); until found they stay "No source yet".

## Citations
- Bull FC et al. World Health Organization 2020 guidelines on physical activity and sedentary behaviour. Br J Sports Med 2020. https://doi.org/10.1136/bjsports-2020-102955
