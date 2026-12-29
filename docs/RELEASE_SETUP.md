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
Run `scripts/setup-secrets.sh` as a repo admin, with `gh auth login` done. By default it reads the four `Ponumika_*.mobileprovision` files from `~/Downloads`. It checks that they share one certificate, and that the private key matches it, before it sets anything, and generates `KEYCHAIN_PASSWORD` itself. It can be run in parts; it ends with a list of what is still missing.

**The certificate's private key is required.** A downloaded `.cer` holds only the public half and cannot sign. The private half stays where the certificate was requested: on a Mac, open Keychain Access → My Certificates, right-click the Apple Distribution entry, and export it as `.p12`; if it was requested with `openssl`, it is the `.key` file.

| Secret | Value |
|---|---|
| `APPLE_CERTIFICATE_BASE64`, `APPLE_CERTIFICATE_PASSWORD` | Apple Distribution `.p12` (certificate and private key) and its password |
| `KEYCHAIN_PASSWORD` | random |
| `APPSTORE_API_KEY_ID`, `APPSTORE_API_ISSUER_ID`, `APPSTORE_API_PRIVATE_KEY` | App Store Connect team key (App Manager or Admin), `.p8` contents |
| `TEAM_ID` | read from the app profile |
| `APP_PROVISIONING_PROFILE_BASE64`, `WATCH_PROVISIONING_PROFILE_BASE64` | app and Watch app profiles |
| `WIDGETS_PROVISIONING_PROFILE_BASE64`, `WATCH_WIDGETS_PROVISIONING_PROFILE_BASE64` | widget profiles; optional until the widget targets exist |

Until the first nine are set, the TestFlight job logs a notice and skips; tests and validation still run. When a widget target is added, give it Release signing settings in `project.yml` and an entry in `ExportOptions.plist`, as the app targets have.

## 4. Runner
Workflows use the `xcode-27` runner label, the same as Tonearm (Ponumika targets iOS 27).

## 5. Agent PR flow
Branch → commit (hooks: `make hooks`) → push → PR → `gh pr merge --auto --squash --delete-branch`.
