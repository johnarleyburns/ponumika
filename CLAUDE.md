# Ponumika — agent and contributor rules

Ponumika is a privacy-first life-activity companion (iPhone + Apple Watch) by Parso.
`prototype/` is the interactive web spec; the native SwiftUI app is built to match it.

## Hard rules
1. **Never destroy user data.** No migration, reset or sync path may delete user activities, schedules or history without an explicit user action.
2. **No accounts, no telemetry, no ads.** Local-first; optional CloudKit sync only. `scripts/check-ci-guards.sh` enforces the dependency side.
3. **Swift 6, complete strict concurrency.** No language-mode downgrades; no `@unchecked Sendable` / `nonisolated(unsafe)` without review.
4. **Tips are never invented.** Every tip carries a source; no source ⇒ the UI shows "No source yet". See `docs/RECOMMENDATION_ENGINE.md` and `prototype/CITATIONS.md` if present.
5. **One design system** across phone and watch (`docs/DESIGN_SYSTEM.md`). No hard-coded font sizes/radii in `App/` or `Watch/`.
6. **No secrets in the repo.** Signing material and API keys live only in GitHub Actions secrets. Third-party client ids (e.g. Jamendo) are never committed.

7. **Apple Watch app stays under Apple's 75 MB limit.** `scripts/check-watch-size.sh` runs in the guards (our Watch assets, budget 20 MB) and in `ios.yml` on the real archive (warns at 55 MB, fails at 75 MB). Keep big images and data on the iPhone side.

## Git workflow (main is protected)
- Direct pushes to `main` are blocked (PR + `validate` check required). One task → one small branch → one PR → `gh pr merge --auto --squash --delete-branch`.
- Merging to `main` triggers `ios.yml`: tests, then archive and upload to TestFlight (build number = commit count).
- Install hooks once: `make hooks`. `pre-commit` refuses commits on `main`, runs guards and `swift test`. Never use `--no-verify` on your own initiative.
- Use the `gh` CLI for GitHub operations.

## Testing
- TDD for `PonumikaCore` logic (pure, deterministic, shared by phone and watch). `swift test` only; no simulator tests in CI.
- CI builds device targets only: `generic/platform=iOS` and `generic/platform=watchOS` with `CODE_SIGNING_ALLOWED=NO`. Never pass a global `-sdk` override to the iOS scheme (it embeds the watch app).
- Prototype regression scripts live in `prototype/tests/` (Playwright; see `prototype/README.md`).

## Layout
`Sources/PonumikaCore` shared logic · `App/` iOS · `Watch/` watchOS · `project.yml` XcodeGen spec (project is generated, not committed) · `scripts/` CI + hooks · `docs/` plan and design.
