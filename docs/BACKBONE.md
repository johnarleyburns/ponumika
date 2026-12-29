# Making Cadence reachable by URL (exploration, 2026-12-29)

Goal: Ponumika (and Cadence itself) depend on Cadence's logic as a SwiftPM package fetched by URL, with one source of truth.

## What is there
- `parso-workout-ios-app/CadenceCore/Package.swift` is the package. SwiftPM only reads a manifest at the **repository root**, so `.package(url: ".../parso-workout-ios-app.git")` finds nothing. That is the whole blocker.
- Products worth sharing: `CadenceCore` (169 files: RacePlan, Coach engine, assessments, cardio math, citations, data export), `CadencePlanning` (3 files, Foundation-only), `CadenceFeatures`. App-only: `CadencePhoneFeatures`, `CadenceWorkoutFeatures` (SwiftData), `CadenceFixtures`.
- Heavy resources: `CadenceCore/Resources` 20 MB, `CadenceExerciseImages` 37 MB, `CadenceYogaMedia` 21 MB. The repository's `.git` is 379 MB, and 18 stray `.whl`/`.tar.gz` files sit at the repo root (tracked). SwiftPM clones the whole repository on every fresh CI run.
- `CadenceCore` depends on `free-exercise-db-plusplus` 1.22.0 (fine, same as Ponumika) and on `.package(path: "Vendor/FreeYogaDBPlusPlus")`, a vendored copy in Swift 5 mode.

## Options
| | What | Cost | Verdict |
|---|---|---|---|
| A | Add a second `Package.swift` at the Cadence repo root whose targets use `path: "CadenceCore/Sources/..."`, tag a release | Small. Two manifests to keep in step. Consumers still clone 379 MB. | Quick, but slow in CI and fragile. |
| B | **New small repo** (e.g. `cadence-core`) made with `git subtree split --prefix=CadenceCore`, root manifest, releases `v1.x`; Cadence and Ponumika both depend on it by URL | Medium, one time. Cadence changes its dependency from a local path to a URL. | **Recommended.** One source of truth, small clone, real versions. |
| C | Copy the needed files into Ponumika with credit | Cheapest now, but forks the logic. | Fallback only. |

For B, decide before splitting:
1. **Split the heavy media** into a separate app-only package (`CadenceExerciseImages`, `CadenceYogaMedia`, 58 MB) so Ponumika does not download photos it does not use yet.
2. **Remove the path dependency.** I have not verified that SwiftPM accepts a `.package(path:)` inside a package that is itself fetched by URL, so do not rely on it. Either inline the vendored yoga sources as a target of the new package, or give `free-yoga-db-plusplus` a root `Package.swift` (it has one only under `packages/swift/FreeYogaDBPlusPlus`) and depend on that tag. The second also lets Ponumika drop its bundled copy of the yoga JSON.
3. **Tag**, using plain semver (`1.0.0`). Cadence already pins the exercise database that way (`exact: "1.22.0"`).
4. **Licence**: Cadence is GPL-3.0, same as Ponumika, so linking is allowed. The CC BY-SA yoga data keeps its credit (`CadenceCore/CREDITS.md`).

## What I can do, and what needs you
- I can prepare option B end to end (subtree split, root manifest, tests in the new repo, a Cadence PR switching to the URL) if the new repo and Cadence are attached to this session. Creating the new GitHub repository needs you (or give me permission to create it).
- Nothing here has been built, because this environment has no Swift toolchain: CI is the first compile.

# Update 2026-12-29: what was done

Cadence stays frozen. Instead of touching it:
- **free-yoga-db-plusplus** got a root `Package.swift` with three products (MIT code, CC BY-SA data JSON bundled, 340 attributed photos read in place from `media/`). Merged to `main` at `4d5385c`.
- **free-exercise-db-plusplus** gets a `FreeExerciseDBPlusPlusImages` product: 938 HEIC photo sets (36 MB) plus per-exercise credits (`credits.json`, `ExerciseImages.credit(forExerciseId:)`). Open as PR #15, CI green, not merged yet.
- **parso-cadence-core** (new, private) is `CadenceCore/` at Cadence commit `0fe868e` minus the media targets, the vendored yoga loader and the 92 tests that read the iOS app's own source. Its history stays in the Cadence repo.
- Ponumika's yoga now comes from the yoga package, with the photo shown when you tap the pose name (design system rule 7).

Not done and why: the GitHub releases and version tags could not be created from this session (the tool refuses release and tag writes), so consumers pin a commit (`revision:`) for now. Once you tag, change the pins to `from: "0.2.0"` (yoga) and `from: "1.23.0"` (exercise db).

# Voxglass and Platterhead (parso-tonearm): can we do the same?

Both are already SwiftPM packages with a root manifest, so no repository split is needed. What blocks reuse is smaller:

| | Voxglass (`VoxglassCore`) | Platterhead (`TonearmCore`, `TonearmDiscovery`) |
|---|---|---|
| Already a URL package | yes: `VoxglassCore`, `VoxglassWatchProtocol`, `VoxglassWatchCore` (plus `VoxglassPortable` on Linux) | yes: `TonearmCore`, `TonearmDiscovery`, `TonearmWatchProtocol`, `TonearmWatchCore` |
| Platform | iOS 26, tools 6.2 | iOS 27, tools 6.0 |
| Heavy payload | 37 MB `CuratedLists` inside the core target | 34 MB `Resources/Audio` and `Resources/Video` (ambient rain, ocean, flowing water loops) inside `TonearmCore` |
| UI-free | 3 files in Core import SwiftUI/UIKit | none in the non-UI sources checked |
| Audio engine pin | `parso-audio-engine` **exact 1.2.2** | **exact 1.6.2** |
| Tags | 3 remote tags, build-style (`v1.1.3-build.862`) | 16, mixed (`v1.1`, `starter-v4-...`) |
| Layout | clean directories | `path: "."` with a ~60-line exclude list |

Findings:
1. **Hard blocker: the two exact audio-engine pins cannot resolve together.** An app that takes both Voxglass and Platterhead (Ponumika, for example) fails to resolve. Fix: change both to `from: "1.6.2"` (the engine is MIT and semver).
2. **Read with AI is cheap to extract.** `Voxglass/Core/ReadWithAI` is ten Foundation-only importers (Aozora, EPUB, PDF via PDFKit, Perseus, Kanripo, Gutenberg-style text, ...) plus `NaturalLanguage` for one. A `VoxglassReadWithAI` product of those files, with the portable duration estimate, is what Ponumika's v1 Read with AI needs, without the 37 MB catalog or the database.
3. **Carve the heavy resources into optional products**, as done for exercise and yoga: `VoxglassCuratedLists` (37 MB) and `TonearmAmbientSounds` (34 MB). The ambient loops are directly useful for Ponumika's meditation and yoga runs, and they carry an `ATTRIBUTION.md` that must travel with them.
4. **Platterhead**: replace `path: "."` with a normal `Sources/` layout, and split radio and Internet Archive discovery (`TonearmDiscovery`, GRDB, `sqlite-vec`) from the player core, so an app can take radio without the C targets it does not use (LAME encoder, sqlite-vec).
5. **Tag with semver** (`1.0.0`) once the above lands so consumers can use `from:`.

Suggested order: (1) relax the pins, (2) `VoxglassReadWithAI`, (3) `TonearmAmbientSounds`, (4) radio and discovery, (5) the Platterhead layout clean-up. Steps 1 to 3 give Ponumika Read with AI and ambient sound, which are the two audited gaps with the most value. None of this has been started; both repos are untouched.
