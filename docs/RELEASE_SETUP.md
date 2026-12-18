# Release setup (one-time, done by the repo owner)

## 1. Branch protection
Run as a repo admin: `scripts/setup-branch-protection.sh` (needs `gh auth login`). It requires a PR and the `validate` check on `main`, forbids force-push, enables auto-merge and squash-only merging. The `validate` check exists after the first PR runs `pr-validation.yml`; if GitHub rejects the context before that, open one PR first, then rerun.

## 2. Apple setup
Create App IDs `guru.parso.ponumika` and `guru.parso.ponumika.watchkitapp`, an App Store Connect app record, and two App Store distribution provisioning profiles named exactly **Ponumika App Store** and **Ponumika Watch App Store** (names are referenced in `ExportOptions.plist`).

## 3. GitHub Actions secrets
`APPLE_CERTIFICATE_BASE64`, `APPLE_CERTIFICATE_PASSWORD` (Apple Distribution .p12), `KEYCHAIN_PASSWORD` (any random string), `APPSTORE_API_KEY_ID`, `APPSTORE_API_ISSUER_ID`, `APPSTORE_API_PRIVATE_KEY` (.p8 contents), `TEAM_ID`, `APP_PROVISIONING_PROFILE_BASE64`, `WATCH_PROVISIONING_PROFILE_BASE64` (`base64 -i profile.mobileprovision`). Until all are set, the TestFlight job logs a notice and skips; tests and validation still run.

## 4. Runner
Workflows use `macos-26` (GitHub-hosted). If Xcode there lags your target SDK, switch `runs-on` to your self-hosted label (Tonearm uses `xcode-27`).

## 5. Agent PR flow
Branch → commit (hooks: `make hooks`) → push → PR → `gh pr merge --auto --squash --delete-branch`.
