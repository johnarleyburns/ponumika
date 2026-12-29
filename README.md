# Ponumika

A privacy-first life-activity companion for iPhone and Apple Watch: scheduled and open-ended activities, sourced tips, no accounts, no telemetry, no ads.

- `prototype/` — interactive web prototype (the spec). `make prototype` serves it on http://localhost:8766.
- `Sources/PonumikaCore` — shared Swift 6 logic (tested with `swift test`).
- `App/`, `Watch/` — SwiftUI iOS and watchOS apps (XcodeGen: `make project`).
- `docs/PLAN.md` — SwiftUI implementation plan. `docs/SUPERSET.md` — how Ponumika absorbs Platterhead, Voxglass and Cladiron without losing simplicity. `docs/DESIGN_SYSTEM.md` — tokens. `docs/RELEASE_SETUP.md` — CI secrets and branch protection.

Status: skeleton. The Swift code has not yet been built on a Mac; the first PR's CI run is its first compile.

## License
Free software: GPL-3.0-or-later with the Ponumika App Store Exception (`LICENSE`, `COPYING`). Free with no ads, accounts or telemetry; an optional one-time $29.99 Supporter contribution unlocks nothing and adds a Supporter badge (same as Cladiron). Brand assets: `TRADEMARKS.md`.
