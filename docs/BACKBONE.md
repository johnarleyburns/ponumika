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
