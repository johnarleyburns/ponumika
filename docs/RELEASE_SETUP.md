# Release setup (one-time, done by the repo owner)

## 1. Branch protection
Run as a repo admin: `scripts/setup-branch-protection.sh` (needs `gh auth login`). It requires a PR and the `validate` check on `main`, forbids force-push, enables auto-merge and squash-only merging. The `validate` check exists after the first PR runs `pr-validation.yml`; if GitHub rejects the context before that, open one PR first, then rerun.

## 2. Apple setup
Create App IDs `guru.parso.ponumika` and `guru.parso.ponumika.watchkitapp`, an App Store Connect app record, and two App Store distribution provisioning profiles named exactly **Ponumika App Store** and **Ponumika Watch App Store** (names are referenced in `ExportOptions.plist`).

### App ID capabilities (full Ponumika, read from what the three source apps actually use)
Source: the entitlements, Info.plists and imports of Cladiron, Tonearm and Voxglass (2026-12-29). The current build needs none of these yet. Enable them now: **adding a capability later means regenerating the provisioning profile and replacing its secret.**

**iPhone/iPad `guru.parso.ponumika`**
| Capability | Comes from | Used for |
|---|---|---|
| HealthKit (leave Clinical Health Records and background delivery off) | Cladiron | read heart rate, steps, workouts; save workout summaries |
| WeatherKit (under App Services) | Cladiron | weather in suggestions and outdoor runs; Apple Weather credit required |
| App Groups `group.guru.parso.ponumika` | all three | app, widgets and Watch share data |
| Siri | Tonearm | voice: "start a walk" (Shortcuts and App Intents alone need no capability) |
| MusicKit (under App Services) | Tonearm | optional Apple Music playback |
| In-App Purchase | all three | the $29.99 Supporter badge (unlocks nothing) |
| CarPlay (Audio) | Tonearm, Voxglass | Drive activity, music and audiobooks in the car. **Not self-serve**: request it from Apple first (developer.apple.com/contact/carplay); approval can take weeks |
| iCloud with CloudKit, container `iCloud.guru.parso.ponumika` | your product rule, not the three apps | optional sync (below) |

**Watch `guru.parso.ponumika.watchkitapp`**: HealthKit, WeatherKit, App Groups `group.guru.parso.ponumika`.

**Extensions are signed separately and need their own App IDs and profiles**, each with App Groups: `guru.parso.ponumika.widgets` (widgets, Live Activity) and `guru.parso.ponumika.watchkitapp.widgets` (Watch complications). The release job then needs four profiles, not two; the extra secrets and ExportOptions entries are added when the widgets land.

**Leave off:** Push Notifications (no server; reminders and Live Activities are local), Sign in with Apple (no accounts), Associated Domains, Maps, Time Sensitive Notifications.

**Set in the app, not the portal** (not App ID capabilities): Background Modes (iPhone `audio`, `processing`, `location` for locked-phone routes, `bluetooth-central` for heart-rate straps; Watch `workout-processing`, `audio`) and the permission texts for Bluetooth, Health read and write, Location, Microphone and Speech (CarPlay voice search), Local Network and Apple Music. Heart-rate straps use CoreBluetooth, which needs only the Bluetooth text and the background mode. Release builds must never strip these from the Watch target (Cladiron once crashed Start run that way).

**What CloudKit is for.** None of the three apps uses it. It is the one way to meet your rule "local-first with optional sync, no accounts, no server": the same person's iPhone and iPad (and a replacement phone) share schedule, history, plans and custom activities through their own private iCloud, and you never see the data. Phone to Watch uses WatchConnectivity, not CloudKit. If you leave it off, everything works and each device keeps its own data. Recommendation: enable it now so sync can ship without a profile change; skip it only if you decide there will be no sync.

## 3. GitHub Actions secrets
Run `scripts/setup-secrets.sh` (as a repo admin, with `gh auth login`): it sets all nine from local files and generates `KEYCHAIN_PASSWORD` itself. The values come from your Apple account, so they cannot be made any other way. Details of each:

`APPLE_CERTIFICATE_BASE64`, `APPLE_CERTIFICATE_PASSWORD` (Apple Distribution .p12), `KEYCHAIN_PASSWORD` (any random string), `APPSTORE_API_KEY_ID`, `APPSTORE_API_ISSUER_ID`, `APPSTORE_API_PRIVATE_KEY` (.p8 contents), `TEAM_ID`, `APP_PROVISIONING_PROFILE_BASE64`, `WATCH_PROVISIONING_PROFILE_BASE64` (`base64 -i profile.mobileprovision`). Until all are set, the TestFlight job logs a notice and skips; tests and validation still run.

## 4. Runner
Workflows use the `xcode-27` runner label, the same as Tonearm (Ponumika targets iOS 27).

## 5. Agent PR flow
Branch → commit (hooks: `make hooks`) → push → PR → `gh pr merge --auto --squash --delete-branch`.
