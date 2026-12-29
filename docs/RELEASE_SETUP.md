# Release setup (one-time, done by the repo owner)

## 1. Branch protection
Run as a repo admin: `scripts/setup-branch-protection.sh` (needs `gh auth login`). It requires a PR and the `validate` check on `main`, forbids force-push, enables auto-merge and squash-only merging. The `validate` check exists after the first PR runs `pr-validation.yml`; if GitHub rejects the context before that, open one PR first, then rerun.

## 2. Apple setup
Create App IDs `guru.parso.ponumika` and `guru.parso.ponumika.watchkitapp`, an App Store Connect app record, and two App Store distribution provisioning profiles named exactly **Ponumika App Store** and **Ponumika Watch App Store** (names are referenced in `ExportOptions.plist`).

### App ID capabilities
The current build needs none: reminders are local notifications, which have no capability. Enable these on **both** App IDs now so the provisioning profiles do not have to be regenerated when the features land:

| Capability | Setting | Used for |
|---|---|---|
| iCloud | CloudKit; container `iCloud.guru.parso.ponumika` | optional sync (planned) |
| HealthKit | on (no clinical records, no background delivery) | Watch workout session and heart rate (planned) |
| App Groups | `group.guru.parso.ponumika` | phone, Watch and widgets sharing data (planned) |

Not needed, so leave off: Push Notifications, Sign in with Apple, In-App Purchase on the Watch ID (the Supporter badge is configured on the phone app in App Store Connect). Background modes are Info.plist and entitlement settings, not App ID capabilities; they are added in the app when audio and workouts land.

## 3. GitHub Actions secrets
Run `scripts/setup-secrets.sh` (as a repo admin, with `gh auth login`): it sets all nine from local files and generates `KEYCHAIN_PASSWORD` itself. The values come from your Apple account, so they cannot be made any other way. Details of each:

`APPLE_CERTIFICATE_BASE64`, `APPLE_CERTIFICATE_PASSWORD` (Apple Distribution .p12), `KEYCHAIN_PASSWORD` (any random string), `APPSTORE_API_KEY_ID`, `APPSTORE_API_ISSUER_ID`, `APPSTORE_API_PRIVATE_KEY` (.p8 contents), `TEAM_ID`, `APP_PROVISIONING_PROFILE_BASE64`, `WATCH_PROVISIONING_PROFILE_BASE64` (`base64 -i profile.mobileprovision`). Until all are set, the TestFlight job logs a notice and skips; tests and validation still run.

## 4. Runner
Workflows use the `xcode-27` runner label, the same as Tonearm (Ponumika targets iOS 27).

## 5. Agent PR flow
Branch → commit (hooks: `make hooks`) → push → PR → `gh pr merge --auto --squash --delete-branch`.
