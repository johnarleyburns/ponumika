# Audit: native app vs web prototype (2026-12-28)

The web prototype is the spec. Status: **Done** (compiled in CI, logic tested), **Partial**, **Missing**.
Nothing here has run on a device yet; CI proves compile and `swift test` only.

## iPhone

| Area | Prototype | Native | Backbone |
|---|---|---|---|
| Today: greeting, hero, 21 tiles, fixed order, 4 groups | yes | **Done** (static pose tiles) | none needed |
| Run: clock, figure at beat, sourced tips, ✓ | yes | **Partial**: generic run only | none |
| Run: strength planner, sets (reps and weight), rests, add/remove/swap rules | yes | **Done** (PRs 7, 11); photos, muscle map, effort and last time **Done** (weekly muscle coverage **Missing**) | free-exercise-db-plusplus (public, v1.22.0) |
| Run: yoga routines from Free Yoga DB++, hold timer, skip with ✓ | yes | **Done** (PR 8); pose photos on tap **Done** (PR 16) | free-yoga-db-plusplus (public, v0.2.0 content) |
| Run: boxing rounds and routines (amateur/pro/custom, round and rest configurable) | yes | **Done** (PR 8) | none (port `boxr.js`) |
| Run: meditation timer, bell, guidance | yes | **Missing** | parso-audio-engine for the bell |
| Run: per-activity tones and haptics | yes | **Done** (PR 11; rendered in memory, own pitch per activity) | parso-audio-engine not needed for tones |
| Run: driving, voice only | yes | **Missing** | none |
| Setup (length, until I end) | yes | **Done** (PR 12) | none |
| Calendar: day strip, add, remove one day, start from event | yes | **Done** | none |
| Calendar: month view, edit event, custom activities | yes | **Missing** | none |
| Reminders (local notifications) | yes | **Done** | none |
| Progress: week minutes, streak, recent runs | yes | **Partial** (no charts, no per-activity totals view) | none |
| Run history stored locally | yes | **Done** | none |
| Coach, Readiness, Goals, Tests, Race plan | yes | Built, see "Coach" below | prototype rules in `Coach.swift` |
| Music, libraries, playlists, radio and talk | yes | **Missing** | parso-audio-engine; parso-tonearm |
| Read with AI, audiobooks | yes | **Missing** | parso-voxglass |
| Settings, language, devices and sensors | yes | **Missing** | none |
| Data: export, import history (Strava, Garmin, FIT/GPX/TCX) | yes | Built, see "Workout files" below | own FIT writer and reader in `FitFile.swift`, no Garmin SDK in the app |
| Shortcuts and widgets | yes | Widgets and Watch complications **Done** (PR 16, unverified on device); Shortcuts **Built** (Siri and Shortcuts can start any built-in activity on iPhone; unverified on device; not yet: resume a book, sleep timer) | Tonearm and Voxglass widget code |
| CloudKit sync (optional) | yes | **Dropped** (decision 2026-12-29: no iCloud sync) | none |
| Supporter badge ($29.99, unlocks nothing) | yes | **Built** (More, Support Ponumika; StoreKit 2, product `guru.parso.ponumika.supporter`; owner must create it in App Store Connect) | none |
| Dark theme, Dynamic Type, VoiceOver pass | yes | **Partial** (system fonts only) | none |

## iPad
The app now targets iPhone and iPad (all four orientations). iPad: sidebar navigation (`.sidebarAdaptable`) for Today, Calendar, Progress and More; Today tiles four across; content capped at 880 pt. Not verified on a device: **Partial**. App Store Connect needs iPad screenshots (owner item).

## Apple Watch
**Done** (PRs 9, 10): home (greeting, suggestion, plain rows in fixed order), generic run page (clock, figure, tip with source flag, bottom green ✓, no top buttons), strength set entry (reps and weight boxes, − ✓ + bar, crown 1 rep / 0.5 weight, rest ✓). Strength exercises, last weights and the weight unit come from the iPhone, two weeks ahead, so the Watch works when the phone is away. Logged sets are saved with the session on both and reach the iPhone's Progress.
**Missing**: boxing and yoga pages, pictures toggle, calendar bottom bars, complications, HealthKit workout session, haptic and tone per activity.

## The three repos as backbone

All six repositories are publicly readable, so SwiftPM can fetch them in CI without tokens.

| Repo | How Ponumika uses it | Constraint |
|---|---|---|
| free-exercise-db-plusplus | Direct SwiftPM dependency (exercise data, names, muscles, equipment, plan and coach engine) | iOS 15+; pulls Garmin's FIT SDK only for the FIT product |
| free-yoga-db-plusplus | Direct dependency (poses, routines) | preview tag only |
| parso-audio-engine (MIT, 1.6.2) | Direct dependency for playback, streaming, bell and tones | used by Tonearm already |
| parso-workout-ios-app (Cadence) | Its logic lives in a subfolder (`CadenceCore/`), which SwiftPM cannot fetch by URL. Copy needed modules with credit (same owner, GPL-3) | decision below |
| parso-tonearm | Root package is usable, but requires iOS 27 and pulls GRDB and C targets | decision below |
| parso-voxglass | Root package is usable, but requires iOS 26 | decision below |

### Decisions needed from the owner
1. **Deployment target.** Decided 2026-12-29: Ponumika is iOS 27 (was 18), matching Tonearm. The old note: Ponumika was iOS 18. Tonearm needs 27 and Voxglass 26. Depending on them directly means raising it. Alternative: keep 18 and copy only the portable parts (Voxglass already has a Linux-portable `VoxglassPortable`).
2. **Copy or depend** for Cadence logic. Default here: copy with a credits file, since it cannot be fetched by URL.

## Order of work
1. Exercise library from free-exercise-db-plusplus + strength run (sets, rests, photos).
2. Boxing, yoga (yoga DB++), meditation, setup sheet, per-activity sound.
3. Audio: companion music through parso-audio-engine.
4. Watch run screens.
5. iPad layouts, settings, data, widgets, sync, Supporter.
6. Re-audit after each step; this table is updated in the same PR.

## Design system and accessibility audit (2026-12-29)

Findings against `docs/DESIGN_SYSTEM.md` before this change, and what was done. Device checks (VoiceOver, Larger Text at the largest size, Reduce Motion, Reduce Transparency, Increase Contrast) still need a pass on a real device; CI can only compile and run the pure tests.

| Finding | Status |
|---|---|
| Fonts were fixed point sizes (no Dynamic Type) | Fixed: sizes scale with Dynamic Type in `TokenReader`; heights are minimums |
| System green and orange used for the done check and warnings (about 1.2 to 3.9:1 on activity backgrounds, orange on white about 2.2:1) | Fixed: `Palette` roles, tested (`PaletteTests`); warnings also carry an icon |
| White text on light activity gradients (Walking 1.8:1, Yard Work 1.6:1, Yoga 1.9:1 at the top) | Fixed: `Legibility.readable` darkens only failing stops; all 21 activities tested at both ends |
| Selected day in Calendar was a white capsule (invisible in light mode); selection by colour only | Fixed: glass chip, tint plus selected trait |
| No Liquid Glass in the app's own controls | Done for floating controls (primary, check, chips, steppers, Watch bar); content is never glass |
| Tab bar did not minimise | Done: `tabBarMinimizeBehavior(.onScrollDown)` |
| Run clock not spoken as time; tips not announced | Fixed: `ClockText.spoken`, announcement on tip change |
| Animations ignored Reduce Motion | Fixed in the run screens; CI guard added |
| Small touch targets (Close, ± steppers, source link) | Fixed: `tk.tapTarget` |
| Accent `#0b7f70` was 4.39:1 on grouped background | Changed to `#0a7567` (5.01:1); prototype CSS updated to match |
| Placeholder app icon | Replaced by the Po icon |
| Not yet device-verified | VoiceOver rotor order, largest accessibility text size on fixed-layout run screens, Watch glass rendering, glass over every gradient |

## Screen-by-screen port (2026-12-29)

| Screen | Status |
| --- | --- |
| Run (phone) | Ported to the prototype layout: back and settings, warm clock, progress bar, scene card with the exact animated figure, tip with source, Pause, End. Missing: voice toggle, bell caption, mini music player. |
| Setup (phone) | Ported: banner, grouped rows (Length, Cartoon animation), "Use these settings next time", Start. Missing: Audio, Guidance, Voice guidance, Coaching style rows. |
| Today (phone) | Ported: greeting and context line, suggestion engine (`SuggestionEngine`, no weather or goals yet), white Start, Something else, Why this, Today so far, two ideas, See all. Missing: tab bar items for Watch and iPad previews (not planned for the app). |
| Tips | 69 of 92 carry a source; the 23 without one stay flagged. |
| Calendar (phone) | Ported: month grid (Monday first), previous/next/Today, selected day with a plus button, event rows with Start. Missing: New activity sheet with custom activities, edit event. |
| More (phone) | Grouped rows for the libraries and credits. Missing: Music, Audiobook, Podcasts, Yoga library, Activity defaults, Settings, data export. |
| Watch home | Suggestion card with Start (same engine as the phone); tapping any activity row now starts it (it only selected it before). |
| New activity / custom activities | Built: More, New activity (name, category, usual length, open-ended, "Looks like" scene). Custom activities show under their heading in Today's "See all", run like any activity, have no tips, and show by name in history. Missing: use in Calendar and on the Watch. |
| Progress | Ported: Today/Week/All time, donut by category with Uncategorized waking time (stepper, default 16 h), every activity with sessions and minutes. Awards, Tests and Listening added 1 January 2027. |
| More rows | Added: Activity defaults (forget remembered lengths), Yoga library (routines, poses, cues), Data and export (history as JSON via the share sheet), Sources and citations (every tip source), About. Not yet: Music, Audiobook, Podcasts (need the Tonearm and Voxglass backends), Settings, Apple Watch/iPad/Design system preview rows, Garmin FIT export. |
| Calendar edit | Added: Edit in an event's menu (same sheet, filled in; a repeating event changes the whole series), your own activities in the picker and Start. |
| Watch calendar and plan sync | Added: iPhone sends its events and your own activities to the Watch (WatchConnectivity application context; a copy is kept on the Watch for offline use). Watch home has a Calendar row: today's events, tap to start with the planned length. Events are added and edited on the iPhone only. History is not synced yet. |
| Boxing and Yoga | Phone: the stick figure now shows on both run screens (animated, still under Reduce Motion). Watch: new Boxing page (amateur routine defaults, rounds and rest with clock and figure) and Yoga page (routine list, pose by pose, green check moves on). Boxing and yoga settings are chosen on the iPhone only. |
| Meditation, voice and coaching | Run: meditation bell at the start and end, interval bells (None/2/5/10 min), guided spoken prompts with the Goyal et al. source on the breath prompt only, Guided/Silent. Voice guidance speaks each tip on-device (toggle on the scene card, in the settings sheet and on Setup); Coaching style (All tips/Light/Safety only) and voice speed; driving is voice only. Setup has the matching rows. Not yet: Audio/music row, music mini-player, Watch voice. |
| Music (Audio row, mini-player) | Setup has Audio (Tones only / Music) and Music style (Automatic, Gentle, Upbeat, Focus); Run shows a mini-player with the credit and licence, play/pause and next. Source: archive.org only, public domain / CC0 / plain CC BY (same rule as Tonearm; checked per item). Nothing is fetched unless Music is on. Not yet: Music library, playlists, radio, podcasts, Jamendo, background audio on the lock screen, Watch playback controls. |
| Settings | Added (More, Settings): weight units (lb/kg; stored in pounds, so history never changes), coaching tips and voice speed, equipment (Strength lists only exercises that need no gear or your gear), meditation guidance and bells, waking hours, cue sounds on/off with a test list per activity. Not yet: Max heart rate (needs the heart-rate feature), Language (the app follows the iPhone language). |
| Watch outdoor walk, run, ride | Added (ported from Cladiron): Outdoor or Indoor choice, GPS distance, current pace, climb and descent, live route map one swipe right, tap for each mile or kilometer, summary with map, route kept with the history record, recovery if the app is stopped mid-walk. Unverified on a device. Not yet: heart rate zones, splits list, zooming the map by hand. |
| Watch history on the iPhone | Added: every finished Watch activity (and its route) is sent to the iPhone and added to its history once; nothing existing is changed. Progress lists outdoor activities with a route map, distance, pace, climb and descent. Unverified on a device. |
| Heart rate and Apple Health (Watch) | Added for every exercise: live heart rate as a number, average and highest in the summary and history, a Health workout (outdoors with its route), paused and ended with the activity, and a leftover session closed at launch. Refusing Health changes nothing else. Unverified on a device. Zones follow the Max heart rate you set in Preferences, with the time in each zone kept per session. Not yet: heart rate on the iPhone run screen. |
| Data import | Added (More, Data and export): reads an exported history file, shows how many sessions are new, and adds only those after you confirm. Nothing existing changes. Routes travel in the same file, with a switch to leave them out. |

## Visual audit against the live prototype (2026-12-31)

Earlier rows were checked against pictures from 2026-12-18, before the calm pass. These pages were rebuilt from the live prototype (`prototype/shots/calm`):

| Page | Was wrong | Now |
|---|---|---|
| Figures | Hard, jagged edges; solid black heads; yoga had no arms or legs; run figures on a cream box | Re-rendered with smooth, see-through edges and the right pose; the activity's colour behind the moving figure |
| Today | Old layout with five labels | Date, greeting, one card (figure, name, length, Start), two ideas, All activities; why, something else and options behind three buttons; long press for options; one tap starts |
| Options | Missing | Figure, Length, With, More options, Start |
| Run | Name in the bar, orange clock, source text inline | Clock, figure, one line with its source behind a button, Pause, End; driving shows its figure |
| Summary | Missing | Figure, "Nice.", time, Done |
| Progress | Group donut, every activity listed | Ring per activity with the total, rows only for what you did, a page per activity |
| More | Long list | Find and six doors |
| Yoga, boxing, strength | Opened on a setup page; strength opened empty; older run layout | Start at once (closest routine, your last rounds, a legs/press/pull starter for your gear); same run layout, next item, Pause and End; setup behind More options |
| Calendar | Text only when empty, oversized plus | Figure and "Nothing planned", small plus |

Differences kept on purpose: system background colours, darker colours only where white words sit (contrast), no rows for features that do not exist yet (Awards, Tests, Listening, Readiness, Goals, Race plan, Audiobooks, Podcasts, Radio, Language). The run screens have no heart rate on the iPhone yet, and strength has no exercise photos or muscle map.

### Watch (2026-12-31)

| Page | Was | Now |
|---|---|---|
| Home | One long text list | Five pages to swipe: Today, Calendar, Activities (picture tiles), Progress, More |
| Run | Tip always on screen, a check that ended the run at once | Figure on its colour, clock, bar, heart rate and kcal. Controls one swipe right (End asks: Save, Discard, Keep going), coach one swipe left; a new tip shows for seven seconds |
| Summary | Outdoors only | Every run: time, kcal, heart rate, zones, Done |
| Rest and poses | Plain clock | Ring |
| Moving figure | The iPhone's dark ink | The Watch prototype's white ink |

Differences kept on purpose: a tap on an activity starts it (the prototype opens a start page first; the owner asked for one tap); the check stays green; no scheduling, logging or new activities on the Watch yet; no spoken tips, no now-playing page.

### iPad (2026-12-31)

Today uses the prototype's wide card; tiles fit to the width. Opening with the sidebar was tried and taken out: upright, iPadOS lays it over the page. The tabs sit at the top with a button for the sidebar.

## Heart rate on the iPhone
**Built**, unverified on devices: every exercise on the iPhone shows live heart rate and its zone, and keeps average, highest and zone times in history. Source: a paired Bluetooth strap (Preferences, Heart rate), otherwise the Apple Watch, which the iPhone opens (`startWatchApp`) and which stops when the exercise ends. Not yet: strap battery warning.

## Planning on the Watch
**Built**: schedule, edit, skip a day, delete; new, edit and delete your own activities; log one you already did; month calendar. The iPhone keeps the plan. Each Watch edit is queued on disk, shows at once, and is merged on the iPhone field by field and only once (`PlanChange`, tested), so edits on both sides survive. Not yet: open-ended calendar events, choosing a strength or yoga routine for an event.
The iPhone calendar gained notes, "Skip this day" beside "Delete every day", and times as the device writes them.

## Audiobooks
**Built**: Library, Audiobooks: LibriVox search and most heard, parts, exact resume per book, speed, 15 second skips, sleep timer, lock-screen and headphone controls, plays with the screen locked. "Audiobook" is a choice beside Music for activities. Bookmarks with a note, your own files (one or several as one book, with the chapters named inside M4B files), and downloads were added 2 January 2027.

## Podcasts
**Built**: Library, Podcasts: search Apple's public directory (no account, no key), add any feed address, follow shows, newest episodes from the show's own feed. Episodes use the audiobook player, so they have exact resume, speed, sleep timer and lock-screen controls. "Podcast" is a choice for activities. Not yet: downloads for offline, new-episode notices.

## Music library
**Built**: Library, Music: your own audio files (copied into the app, never uploaded) and free music from archive.org (public domain, CC0, CC BY), favorites, search, play all. "My music" is a style for activities. Songs follow on by themselves, and the lock screen shows the song with next. Not yet: Jamendo (needs its client id kept out of the repo); playlists per activity.

Mood music (Gentle, Upbeat, Focus) plays 25 albums chosen by hand (`MusicPicks`), since 1 January 2027. Before, it searched archive.org with a query the site rejects, so it never played in any build. The prototype's own playlists are not used: most of their tracks are non-commercial or no-derivatives.

## Apple Music
**Built** (to be tried on a real iPhone; the simulator cannot play it): Library, Music, Apple Music: connect once, your playlists, search of playlists, albums and songs, one choice for activities ("Apple Music" as the style), with play, pause and next on the run screen. Apple's player does the playing. Full songs need the user's own subscription; without one the page says so.

## Listening on the Watch
**Built** (to be tried on real devices):
- Now Playing: Apple's page is the last page of every activity and the second page while the Watch measures heart rate for the iPhone. It controls what plays on the Watch or on the iPhone, Apple Music included. watchOS has no MusicKit player, so Apple Music itself cannot play inside our Watch app.
- Our own sound without the iPhone: "Send to Watch" on a book, an episode or your music. The Watch downloads about 5 hours from your place on, over Wi-Fi or through the iPhone, never mobile data, and streams the rest. Files sit beside the app, not in it, so the 75 MB limit is untouched. Your place goes both ways and the later one wins. More, Listen: play, "Play when an activity starts", remove.

## Read with AI
**Built**: Library, Read with AI: most read and search at Project Gutenberg, the whole text with the current sentence marked, tap a sentence to go there, previous and next sentence, 0.85 to 1.5 times speed, any voice on the device for the book's language, exact place per book, lock-screen play and pause, goes on with the screen locked. The text stays on the device for offline use. "Audiobook" during an activity goes on with the last book you heard, recorded or read aloud. Texts that Gutenberg marks as copyrighted are refused.

## Coach
**Built**: Readiness (a 1 to 5 check-in for the day, with resting heart rate, variability and sleep from Apple Health shown beside it when turned on), Goal and experience (strength sets, reps and rest; leans Today on iPhone and Watch), Tests (seven, with trend and retest time), Race plan (longest run per week, from your own recorded runs), How the coach decides. Different from the prototype on purpose: the check-in alone decides, the method page lists only rules that exist, and tests do not claim to set starting loads. Race citations were checked on 1 January 2027; the prototype credited a half-marathon finding to Doherty 2020, which studied marathons only. Not yet: weekly load progression and deloads, race plan on the calendar.

## Awards and listening time
**Built**: Progress has Awards (the prototype's ten per activity and nine overall, worked out from history, with the next one named; a new one shows after the activity), Tests and Listening (time by day and kind, counted on this iPhone only). Not yet: listening done on the Watch alone.

## Radio and downloads
**Built**: Library, Radio: KEXP, and any https stream or .pls/.m3u list you add; "Radio" is a music style for activities. The prototype's SomaFM, BBC World Service and Radio Swiss Classic are left out until the stations agree: none publishes its address for third-party apps the way KEXP does. Downloads: a book or an episode, in the background, Wi-Fi only unless changed under Data; removing one keeps your place.

## Workout files
**Built**: Data exports history as JSON, CSV and Garmin FIT (one file per workout: time, distance, climb, heart rate, route when allowed, sets with name, reps and weight), and reads FIT, GPX and TCX from other apps. The FIT files were read back without errors by Garmin's own `garmin-fit-sdk` on 2 January 2027. Not in the FIT files: effort per set (no field) and the time of each set (not recorded). Import matches by start time within two minutes and only adds. Not yet: reading .zip and .gz directly, and sets from other apps' strength workouts.

## Muscles this week
**Built**: Progress, Strength shows the muscles of the last seven days on the body map, or the sets per group (direct 1, helping 0.5, as in free-exercise-db-plusplus). It shows no target number: none has a source here yet.
