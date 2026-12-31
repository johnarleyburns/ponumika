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
| In-App Purchase | all three | the $29.99 Supporter badge (unlocks nothing); non-consumable product id `guru.parso.ponumika.supporter` |
| CarPlay (Audio) | Tonearm, Voxglass | Drive activity, music and audiobooks in the car. **Not self-serve**: request it from Apple first (developer.apple.com/contact/carplay); approval can take weeks |

**Watch `guru.parso.ponumika.watchkitapp`**: HealthKit, WeatherKit, App Groups `group.guru.parso.ponumika`.

**Extensions are signed separately and need their own App IDs and profiles**, each with App Groups: `guru.parso.ponumika.widgets` (widgets, Live Activity) and `guru.parso.ponumika.watchkitapp.widgets` (Watch complications). The release job needs four profiles ("Ponumika App Store", "Ponumika Watch App Store", "Ponumika Widgets App Store", "Ponumika Watch Widgets App Store"), all made with the same Apple Distribution certificate. The widget and complication targets are in `project.yml` now.

**Leave off:** Push Notifications (no server; reminders and Live Activities are local), Sign in with Apple (no accounts), Associated Domains, Maps, Time Sensitive Notifications.

**Set in the app, not the portal** (not App ID capabilities): Background Modes (iPhone `audio`, `processing`, `location` for locked-phone routes, `bluetooth-central` for heart-rate straps; Watch `workout-processing`, `audio`) and the permission texts for Bluetooth, Health read and write, Location, Microphone and Speech (CarPlay voice search), Local Network and Apple Music. Heart-rate straps use CoreBluetooth, which needs only the Bluetooth text and the background mode. Release builds must never strip these from the Watch target (Cladiron once crashed Start run that way).

**No iCloud / CloudKit.** Ponumika does not sync through iCloud (decision 2026-12-29: it caused too many problems before). Each device keeps its own data; the Watch and phone share through WatchConnectivity. Do not enable the iCloud capability on any App ID. If sync is ever wanted, it needs a new profile.

## 3. GitHub Actions secrets
Run `scripts/setup-secrets.sh` as a repo admin, with `gh auth login` done. By default it reads the four `Ponumika_*.mobileprovision` files from `~/Downloads`. It checks that they share one certificate, and that the private key matches it, before it sets anything, and generates `KEYCHAIN_PASSWORD` itself. It can be run in parts; it ends with a list of what is still missing.

**The certificate's private key is required.** A downloaded `.cer` holds only the public half and cannot sign. The private half stays where the certificate was requested: on a Mac, open Keychain Access → My Certificates, right-click the Apple Distribution entry, and export it as `.p12`; if it was requested with `openssl`, it is the `.key` file.

| Secret | Value |
|---|---|
| `APPLE_CERTIFICATE_BASE64`, `APPLE_CERTIFICATE_PASSWORD` | Apple Distribution `.p12` (certificate and private key) and its password |
| `KEYCHAIN_PASSWORD` | random |
| `APPSTORE_API_KEY_ID`, `APPSTORE_API_ISSUER_ID`, `APPSTORE_API_PRIVATE_KEY` | App Store Connect team key (App Manager or Admin), `.p8` contents |
| `TEAM_ID` | read from the app profile |
| `APP_PROVISIONING_PROFILE_BASE64`, `WATCH_PROVISIONING_PROFILE_BASE64` | app and Watch app profiles |
| `WIDGETS_PROVISIONING_PROFILE_BASE64`, `WATCH_WIDGETS_PROVISIONING_PROFILE_BASE64` | widget and complication profiles |

Until all are set, the TestFlight job logs a notice and skips; tests and validation still run. When a widget target is added, give it Release signing settings in `project.yml` and an entry in `ExportOptions.plist`, as the app targets have.

## 4. Runner
Workflows use the `xcode-27` runner label, the same as Tonearm (Ponumika targets iOS 27).

## 5. Agent PR flow
Branch → commit (hooks: `make hooks`) → push → PR → `gh pr merge --auto --squash --delete-branch`.

## 6. First App Store submission checklist
- [x] In-app purchase `guru.parso.ponumika.supporter` created in App Store Connect (owner, 2026-12-31).
- [ ] Its review screenshot: a real screenshot of More, Support Ponumika, from a TestFlight build (In-App Purchases, Supporter, Review Information).
- [ ] Its status reads **Ready to Submit** (price, display name and description, screenshot all set; Paid Apps agreement active).
- [ ] **Attach it to the version.** An app's first in-app purchase is only reviewed together with a new app version: on the version page, under "In-App Purchases and Subscriptions", select Supporter before pressing Add for Review. If it is left out, the app ships without it and Contribute stays unavailable.
- [ ] iPad screenshots (the app targets iPhone and iPad).
- [ ] Privacy answers mention location: used on the device to record outdoor activities, not collected.
