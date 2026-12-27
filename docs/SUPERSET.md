# Ponumika as the superset of Platterhead (Tonearm), Voxglass and Cladiron (Cadence)

Reviewed 2026-12-19 from the three repos (READMEs, status files, marketing copy, docs sites) against the current Ponumika prototype.
Sources: `parso-tonearm` (Platterhead, music), `parso-voxglass` (LibriVox and public-domain audiobooks), `parso-workout-ios-app` (Cladiron/Cadence, strength, cardio, yoga coaching).

## 1. Principle: one magic surface, everything else is depth

The daily experience stays what the prototype is today: open, see one suggestion that fits the time, weather and day, press Start, get a calm coached session with a companion (music, audiobook, ambient, or silence). A capability from the other apps never adds a tab, a badge, a nudge or a required decision. It gets a *home in the depth ladder*:

| Layer | What it is | Rule |
|---|---|---|
| L0 Today | Hero suggestion + fixed-order tiles | No new controls, ever. Smarter defaults only. |
| L1 Run | Timer, figure, one tip, Pause / Finish | Companion audio and tips appear by themselves. Max 3 visible controls. |
| L2 Activity setup | The existing per-activity sheet (length, audio, guidance) | Each capability is one row with a sensible remembered default. "Auto" is always a choice. |
| L3 More | Libraries, Sources, Playback, Coach, Data | Reached by choice. Grouped, collapsed, searchable. |
| L4 Advanced | Power features (EQ, bit-perfect, FIT, HIIT protocol editor, assessments) | One "Advanced" row inside the relevant L3 page. Never on L0 to L2. |

Doors that skip the ladder (so power never needs menus): **Find** (one search box over music, books, podcasts, exercises, poses, routines), **hold** on any tile or agenda item (quick menu), **Siri / Shortcuts / widgets / Control Center** (start, resume, sleep timer), **CarPlay** for Drive and Walk.

Budgets (CI-checkable in the prototype audit): Today has the hero plus tiles, and nothing else interactive above the fold. Run has at most three always-visible controls. A setup sheet shows at most five rows before "More options". No screen uses more than three font sizes.

"Magic" means the app decides so the user doesn't: it picks the activity from time, weather and what was done; it picks the companion (last used, or pace-matched music while running); it resumes the audiobook at the exact second; it sets the sleep timer for wind-down; it cites a source for every tip. The user can always override, and the override is remembered.

## 2. Capability map

Status: **Have** (in the prototype), **Partial**, **Gap**. "Home" is the depth layer and place.

### 2a. From Cladiron / Cadence (training and coaching)

| Capability | Status | Home |
|---|---|---|
| Cited, deterministic coaching ("The science >" on every output, no invented tips, "No source yet" flag) | Have (tips + flags); Gap: full bibliography | L1 tip source link; L3 Coach → Research and bibliography |
| Recovery-aware "what to do today" engine (eligibility gates, weekly balance, learned preferences from alternatives picked) | Partial (time/day suggestion, "Something else") | L0 hero; "Why this?" sheet; L3 Coach → Methodology |
| Readiness: HealthKit HRV, resting HR, sleep, optional check-in, fused with (never overriding) self-report | Gap | Invisible input to the hero; L3 Coach → Readiness (off by default until Health is allowed) |
| Strength logging: per-set weight/reps, last-time recall, RPE/RIR, rest timer, PR detection, partner rotation, "Use previous workout" | Partial (exercise list, repeat last, swap) | L1 strength run; partners and RPE under L2 "More options" |
| Weekly dose: sets per muscle (4/8/12 scale), muscle coverage map, rings for strength, cardio, yoga | Partial (muscle coverage) | L3 Progress, expandable |
| Prescriptive targets (double progression, deload) from goal and experience | Gap | L1 next-set hint; goal and experience under L3 Coach |
| Assessments battery (e1RM, push-up, plank, VO2 field test, Wingate) with retest cadence | Gap | L3 Progress → Tests |
| Exercise library (938), 20-muscle ontology, localized names, images; routines (5x5, 5/3/1, PPL, DUP...); build, copy, edit routines | Have (100 exercises, programs), scales with DB++ | L3 Libraries → Strength; Find |
| Yoga: 340 photographed poses, guided routines, spoken pose cues, own weekly ring | Have (141 poses, routines) | L3 Libraries → Yoga; Find |
| Restrict equipment (global checklist) | Have | L2 / L3 |
| Cardio: GPS outdoor run/walk/cycle, indoor modes, swim (pool lengths, open water, water lock), rowing, elliptical, stair, live HR zones | Partial (zones, animated runs) | L1; swim and GPS are native-only |
| HIIT protocols (Tabata, Norwegian 4x4, Gibala, SIT, REHIT, 10-20-30, Gillen) and boxing rounds with bells | Gap | L2 "Format" row on cardio and boxing (Steady / Intervals); protocol picker under it |
| BLE chest strap with reconnection | Gap | Native only; L3 Sources → Sensors |
| Apple Watch standalone (strength with partners, cardio suite, warm-up/cool-down +1 min, Water lock) | Partial (watch prototype) | Watch pager; set entry via Crown |
| HealthKit read/write (workouts, HR, routes), Live Activity on lock screen, widgets | Gap | Quiet; permission asked at first use, never up front |
| History, trends, per-exercise charts, awards | Partial (awards, history) | L3 Progress |
| Data portability: JSON (lossless), CSV, Garmin FIT with sidecar, import with duplicate handling | Partial (FIT export row) | L3 Data |
| Localization (9 locales), plural rules, localized exercise names | Gap | Follows the system language |
| Free forever, optional one-time Supporter badge (unlocks nothing) | Align | L3 About |

### 2b. From Platterhead / Tonearm (music)

| Capability | Status | Home |
|---|---|---|
| Play local files in place, never copied; FLAC, Opus, ALAC, MP3, AAC, WAV/AIFF; gapless | Partial (library of 61, add from files) | L3 Libraries → Music |
| Remote libraries (12): archive.org, Jamendo genres, Dropbox, Google Drive, OneDrive, pCloud, Box, Subsonic/Navidrome, WebDAV, Jellyfin, Emby, Plex | Partial (Jamendo, files, Apple Music rows) | L3 Sources (one list, each connect is a guided sheet); nothing connected by default |
| Find pills: Jamendo, Radio & Talk, Classical, archive.org collections, Podcasts (Apple catalog via iTunes Search), Apple Music | Partial (Podcasts, search) | Find; pills appear only for connected or enabled sources |
| Queue, explicit playlists, cross-source mixing, Play Now/Next/Add to queue | Gap | L1 mini player; sheet from it |
| Keep Playing: strict BPM (±8%) + Camelot-key chain from the on-device Sound Index, "Why this track?" | Gap | **Magic hook**: companion "Auto" for Run/Cycle/Row uses it to match cadence and key. Visible only as the mini player's "Why this track?" |
| Sound Index (BPM, key, energy analysis) | Gap | Background job, no UI except Auto |
| Audio: 10-band and parametric EQ, ReplayGain, crossfade, crossfeed, convolution, bit-perfect | Partial (EQ table exists in state) | L3 Playback → Advanced |
| Offline cache and downloads (iPhone and Watch) | Gap | Automatic cache; L3 Data → Downloads |
| Listening stats | Gap | L3 Progress → Listening |
| CarPlay, widgets, Shortcuts, share extension (add a link or file from anywhere), Siri queues | Gap | Doors (see section 1); Drive tile uses CarPlay |
| Custom artwork per track/album/source | Gap (low priority) | L3 Libraries |
| Rights and privacy rules: talks only to services the user connects, credentials in Keychain, no server of ours | Align | Hard rule |

### 2c. From Voxglass (audiobooks and text)

| Capability | Status | Home |
|---|---|---|
| LibriVox catalog (21,816 via Internet Archive), stream or download; multi-format | Partial (9 books) | L3 Libraries → Audiobooks; Find |
| **Never lose your place**: content-keyed identity, redundant persistence, resume at exact chapter and offset after crash, reinstall | Gap | Invisible: the Reading, Walk, Drive, Clean, Laundry and Sleep companions all resume |
| Speed 0.5x to 3.5x with per-book memory; sleep timer (fixed, end of chapter, fade); skip silence; volume normalization; bookmarks with notes; skip intervals | Partial (speed, silence skip exist) | L1 long-press on mini player; the rest under L3 Playback |
| Recommendations built on device from listening, cached | Gap | Hero suggestions for Reading/Sleep; shelf in Find |
| Read with AI (on-device voices narrate Gutenberg and other public-domain text, `.voxtext`) | Gap | Companion option "Read to me" on Reading, Study |
| Direct libraries by language with rights vetting (Wolne Lektury, Liber Liber, Litteratureaudio, Aozora, Ben-Yehuda, Kanripo, Ganjoor, Perseus); each labels its licence | Gap | L3 Sources, shown only for enabled book languages; licence label on every item |
| Book-language filter independent of UI language (48 languages) | Gap | L3 Libraries → Audiobooks |
| 15 UI languages incl. RTL (Hebrew, Persian) | Gap | System language; RTL must be a Ponumika design-system requirement |
| Apple Watch: standalone downloaded playback, Continue Listening Smart Stack | Partial | Watch More page; widget |
| Folder Watch, library backup and restore, bookmark/favorite sync | Gap | L3 Data |
| Narration production (Voxglass Studio) | Out of scope | Stays a separate product; Ponumika only plays |

## 3. Cross-cutting gaps (all three)

1. **Companion audio as one engine.** Music, audiobook, podcast, ambient and Read-with-AI share one player model: source, resume key, speed, sleep timer, EQ. `parso-audio-engine` is the natural home. Ponumika's Run screen owns the activity; the player owns audio.
2. **Resume everywhere.** Content-keyed positions for every spoken-word item; activity sessions resumable after force-quit.
3. **Health and sensors, quietly.** HealthKit, Live Activities, BLE straps: native-only, permission on first use, optional.
4. **Data portability.** One lossless JSON backup that covers activities, schedules, history, library, positions and preferences; CSV and FIT as exports. Matches the no-lock-in stance.
5. **Localization and RTL** from day one in the native app (String Catalogs, plurals, RTL).
6. **Rights metadata.** Every item carries source and licence; the UI shows it quietly (a caption), and Rights policy (PD, CC0, CC BY for Tonearm items; Jamendo cleared at account level) is enforced in code.
7. **Doors:** Widgets, Control Center, Shortcuts, Siri, CarPlay, share extension.

## 4. Information architecture (tabs do not change)

Tabs: **Today, Calendar, Progress, More** (Watch and iPad are preview-only in the prototype).

- **Today**: unchanged. One hero, fixed-order tiles, "or choose anything".
- **Progress**: rings, weekly dose, history, PRs; sub-pages *Tests* and *Listening* (new, collapsed).
- **More**
  - Libraries: Music, Audiobooks, Podcasts, Strength, Yoga (as now) + Radio & Talk
  - **Coach**: Readiness (Health), Goals and experience, Research and bibliography, Methodology
  - **Playback**: speed, sleep timer, skip silence, normalization, crossfade; *Advanced*: EQ, ReplayGain, crossfeed, bit-perfect
  - **Sources**: connect libraries (archive.org, Jamendo, cloud, NAS, Plex...), book languages and direct libraries, sensors (chest strap)
  - **Data**: backup and restore, export (JSON, CSV, FIT), import, downloads, Folder Watch, optional sync
  - Settings, Languages, Devices (Watch, iPad previews), Design system, About and Support

Find is not a tab: it is the search field at the top of Libraries and a pull-down on Today.

## 5. Phasing

Native build order, each step shippable and invisible to someone who just wants the daily flow:

1. Core activity loop + schedule + coach tips with sources (already specified by the prototype). One `PlayerEngine` with ambient + local files.
2. Spoken word: audiobooks with exact resume, speed, sleep timer; Read with AI; podcasts.
3. Training depth: strength logging (RPE, PR, partners), DB++ libraries, HIIT formats, HealthKit read/write, readiness fusion, Watch standalone.
4. Music depth: remote libraries, Sound Index and Keep Playing as pace-matched Auto, EQ and crossfade (L4).
5. Doors: widgets, Live Activities, Shortcuts, CarPlay, share extension.
6. Assessments, bibliography, listening stats, localization pass, backup/restore hardening.

## 6. Decisions (owner, 2026-12-19)

1. **Licence:** GPL-3.0-or-later with the Ponumika App Store Exception (same as Cladiron). Code from Platterhead, Voxglass and Cladiron (all GPLv3) can move in; shared parts get extracted into SwiftPM packages.
2. **Platterhead, Voxglass and Cladiron stay separate apps for now.** Extract shared code to packages rather than forking it, so they can converge later.
3. **Read with AI is in version 1.**
4. **Pricing:** free forever, no ads, accounts or telemetry; optional one-time **$29.99** Supporter contribution (Cladiron's price, its highest) that unlocks nothing and adds a Supporter badge.

Still open: default companion per activity type (the prototype uses Auto-music for cardio, audiobook for chores, walk and drive, ambient for yoga, meditation and sleep).

## 7. Prototyped (web prototype, 2026-12-19)

The hidden-depth layer is built in `prototype/src/depth.js` and `depth2.js`. Today and Run are untouched; More is now a short list of doors.

- **More:** Find (one search across music, books, podcasts, radio, exercises, poses, read-aloud texts), Your activities, Libraries, Coach, Playback, Sources, Data, Settings, Language, Shortcuts and widgets, Devices, About and support.
- **Libraries:** adds Radio and talk (live streams played directly) and Read with AI.
- **Coach:** Readiness (optional Health toggle plus daily check-in, sample values), Goals and experience, Tests (7 assessments with logging, trend, retest cadence, cited or "No source yet"), Research and bibliography, How the coach decides.
- **Playback:** default speed, sleep timer, skip silence, Keep Playing, crossfade, volume evening; Advanced: 10-band EQ with presets, ReplayGain, crossfeed (settings only in the web prototype).
- **Sources:** 12 connectable providers (preview flow), book languages with direct libraries and licence labels, heart-rate strap (native only).
- **Data:** real JSON backup export and merge-only restore (never deletes), CSV, FIT, Wi-Fi-only, cache, optional sync.
- **Language:** 15 languages including Hebrew and Persian with full RTL mirroring; tab labels are first-draft translations needing native review.
- **Shortcuts and widgets:** static previews of widget, Live Activity, Control Center, Siri, CarPlay, share extension.
- **Read with AI (v1):** public-domain excerpts read with on-device voices, sentence highlight and jump, resume.
- **Keep Playing:** tempo within 8 percent plus Camelot-compatible key, "Why this track?", "Shuffled · no match" fallback. BPM and key are sample values in the prototype.
- **Listening:** weekly time by kind and most played, counted locally; **Supporter:** $29.99 once, unlocks nothing, shown only in About and the More header.

Not verifiable in a browser: HealthKit, BLE, CarPlay, widgets, real provider sign-in, offline cache, bit-perfect output. Those are native-only.

## 8. Sync with the source apps (2026-12-27)

Reviewed commits since the 2026-12-19 baseline: `parso-workout-ios-app` (Cladiron) 51 commits to `0fe868e` (#1024), `parso-tonearm` (Platterhead) 17 commits to `48240cd` (#608), `parso-voxglass` none (last commit 2026-12-14, README only; nothing to take).

### 8a. From Cladiron

| Change in Cladiron | Ponumika decision | Status |
|---|---|---|
| Runner and triathlete layer: Watch GPS routes, live route and goal on the run screen, laps and splits, distance totals and goals, gear, live elevation, live maps that move and zoom | Native-only run depth. Lives in Run (live) and Progress → activity page. Nothing new on Today. | Gap (native) |
| Strava and Garmin history import, standard FIT, GPX, TCX; duplicates skipped by start time | Data → Import history. Merge-only, read on the device, nothing deleted (hard rule 1). | **Prototyped** (sheet; the web prototype does not read the files) |
| Race plans from recent training with cited limits (10% longest step, taper, marathon/half rules) | Coach → Race plan. Every rule links its study; no study, no rule (hard rule 4). | **Prototyped** (5 km, 10 km, half, marathon, sprint and Olympic triathlon; the five citations from Cladiron's `CITATIONS.md`) |
| Triathlon: phone and Watch, swim pace per 100, yard pools, bike cadence and power, recovery of interrupted legs | One more Cardio format beside Steady and Intervals. Same row, no new screen. | Gap (native) |
| Dancing as a cardio type | Decided 2026-12-27: Dance is its own tile, after Boxing and before Yoga in the Exercise group. Heart-rate zones on, music pace-matched (Disco energy playlist for now), tips carry "No source yet" until a study is added. | **Prototyped** (phone, figure, run, Watch heart-rate model) |
| One green cardio start page, 10 s get ready everywhere, countdowns keep running in the background (rest timers follow the clock) | Get ready is one remembered setting (default 10 s). All timers compute from the clock, never from a tick count. | Spec rule; native |
| Heart rate on every start page, automatic connection; Watch HR on one line, kept in strength and warm-up | Heart rate is a status on the start sheet, never a step. Watch keeps it in the run header. | Spec rule; native |
| Max HR and effort attribution on every cardio summary | Summary shows both under "More", not above the fold. | Spec rule; native |
| Today: local greeting, Recent, recommendation card, mixed recommendations, strength picks never repeat a movement, one planner for the card and the pick | Ponumika's hero keeps its single suggestion. Adopt: one planner behind hero and "Something else"; never repeat one movement in a strength suggestion; Recent stays under "All activities". | Spec rule |
| Coach Says removed (the on-device language model was too small and answered poorly) | Same stance: tips come from the cited rule engine; a language model may phrase, never decide or invent. Read with AI is reading, not coaching. | Align |
| Strength flow trims: no images on plan, swap and add rows; swap and add always confirm from the details page; delete by swipe; rest shows only Next up with "Add exercise" when nothing is left | Adopted for the native build: swap and add always confirm from the details page, rows carry no images, rest shows only Next up. The web prototype's strength run is not changed. | Spec rule |
| Watch field rules W1 to W20 (see docs/DESIGN_SYSTEM.md, "Watch rules from Cladiron") | Adopted. Two were already requested for Ponumika: single floating green check on Rest; Back or Dismiss never floating. | **Done** in `site/watch.js` |
| All languages on phone, App Store and site, one CI guard; local decimal separators; activity names and Watch titles in the person's language | Ponumika ships the same guard: a string that is not in every catalog fails CI. | Gap (CI, native) |
| App Store audit fixes: Apple Weather credit, Watch Bluetooth permission text, privacy text matching what the app does | Apple Weather credit and legal link added to About → Evidence and credits. Native checklist: Watch Info.plist has the Bluetooth usage string; privacy page states exactly "no accounts, no telemetry, nothing sent to us". | **Prototyped** (credit); checklist for release |
| Release job removed the Watch location background mode and crashed Start run | Release workflow must never strip entitlements or background modes from the Watch target; CI checks the shipped Watch Info.plist. | Spec rule |

### 8b. From Platterhead (Tonearm)

| Change in Tonearm | Ponumika decision | Status |
|---|---|---|
| One search, in Find, combined with BPM, key and energy; My Music no longer has its own search | Matches Ponumika's design: Find is the only search door; Libraries → Music lists and adds only. Native Find adds Tempo, Key, Energy filters on the music section, fed by the Sound Index. | Align; filters Gap (native) |
| Search shows results first, then one fix line per library that could not be searched | Find lists results immediately; each unsearched source adds one line with its fix ("Sign in to Dropbox again"). | Spec rule |
| Search Box, Dropbox and OneDrive by name; match folder names; read artist and album tags when adding cloud songs | Cloud sources search file and folder names; tags are read on add so Music lists show artist and album, not file names. Google Drive stays out (no restricted-scope review). | Spec rule; native |
| CarPlay: voice search, letter buttons, lists that play the right song | Drive door uses the same CarPlay list rules: letters, voice search, the tapped row is the song that plays. | Spec rule; native |
| Remote sign-in: explain a rejected sign-in; several installs no longer sign each other out | Sources connect sheet shows the provider's reason in plain words; credentials stay in Keychain per app, never shared with other Parso apps' sessions. | Spec rule |
| App Review prompt after positive listening | One system review prompt, on-device logic only, after a finished activity the person rated well. No analytics. | Spec rule |
| Release tooling: attach a build without touching the listing; update listing text without touching screenshots | Reuse these scripts for Ponumika's release workflow. | Reuse |

### 8c. From Voxglass

No change since 2026-12-14. The existing rows stand. The narration, SwiftFlac and SwiftLameMP3 specs are not in v1.
