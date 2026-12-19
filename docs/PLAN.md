# SwiftUI implementation plan

The web prototype in `prototype/` is the spec; behaviour and layout match it, with Apple HIG as the tiebreaker.

## Targets
- `Ponumika` (iOS 18+, SwiftUI) and `PonumikaWatch` (watchOS 11+, embedded, watch-first run experience).
- `PonumikaCore` (SwiftPM, Swift 6): pure models and logic shared by both. Everything testable lives here.

## Core model (PonumikaCore)
- `Activity` (id, name, duration fixed|indefinite, tips with optional sources) — done.
- `RunClock` (display seconds, finish, 30-min tip cycle for indefinite) — done.
- Next: `Schedule` (per-activity days/times; one schedule per custom activity), `Routine`/fixed activity order with group headings, `Session` history, `RecommendationEngine` (see `docs/RECOMMENDATION_ENGINE.md`), per-activity remembered settings, per-activity tones/bells.

## Persistence and sync
SwiftData (or GRDB) local store; optional CloudKit sync, off by default; no account, no telemetry. Export/import so there is no lock-in. Never delete user data implicitly.

## Phone screens (from prototype)
Today (large two-column square tiles with group headings; hero card; fixed order) · Start (per-activity settings) · Run (one activity at a time; animated figure; Controls/Metrics/Tips) · Calendar (custom activities, per-day scheduling) · Progress (donut + history) · More (libraries, citations).

## Watch screens
Pager: Today · Calendar · Activities · Progress · More. Home face: date, clock, one suggestion/in-progress button. Swipe to a vertical 14-day agenda (＋ New, Month, per-day ＋; long-press 550 ms → Start now / Edit / Skip day / Delete). Run: Controls, Metrics, Tips pages. Phone↔watch via WatchConnectivity; the watch can run standalone.

## Milestones
1. Tokens + shell: tab structure, DesignTokens, stick-figure renderer (SwiftUI Canvas), Today tiles.
2. Run engine: timers (background-safe, HealthKit-free initially), tones/bells, open-ended mode, tips with sources.
3. Scheduling + notifications; Calendar.
4. Watch app parity + WatchConnectivity.
5. Progress, recommendation engine, CloudKit option, TestFlight beta.

## Superset scope
Ponumika is the superset of Platterhead (music), Voxglass (audiobooks) and Cladiron (training). Capability map, depth-ladder rules and phasing: `docs/SUPERSET.md`. Rule: new capabilities never add to Today or Run; they live in Find, More, activity setup, or system doors (widgets, Siri, CarPlay).

## Open decisions
Bundle ids (`guru.parso.ponumika[.watchkitapp]`), Apple team id, license, SwiftData vs GRDB, final deployment targets; licence (GPLv3-or-later + App Store exception recommended, see SUPERSET.md section 6).
