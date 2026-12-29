# Ponumika design system (iPhone, iPad, Apple Watch)

Live reference: `prototype/site/system.html` (More → Design system). Tokens: `prototype/site/system.css` (phone, iPad), `prototype/src/ds.css` + `ds.js` (snapping), `prototype/site/watch.css` (watch). Native mirror: `Sources/PonumikaCore/DesignTokens.swift`.

Principle: calm, minimal, Apple HIG first. Figures, animation, coaching content, weather and day/night behaviour are content, not chrome. The system never restyles them.

| Token | iPhone (compact) | iPad (regular) | Watch 41 mm |
|---|---|---|---|
| Title / Body / Caption | 28 / 17 / 13 | 34 / 17 / 13 | 20 / 15 / 12 |
| Display numerals | 40+ | 40+ | 44 (clock 54) |
| Control / card radius | 12 / 20 | 12 / 20 | 12 / 20 |
| Height compact / control / CTA | 44 / 52 / 56 | 44 / 52 / 56 | 32 / 40 / 40 |
| Navigation | Tab bar | Sidebar | Swipe pager |
| Today | 2 square tiles | auto-fill tiles (min 150) | suggestion + agenda |
| Sheets | Bottom sheet | Centered modal (620 max) | Full screen |
| Content width | 520 | 880 | n/a |

Space: 4-pt scale (4 8 12 16 24 32). Tap target ≥ 44 pt. Icons 20 (indicators) / 24 (rows, bars). Motion: 180 ms ease-out, press scale .985, none under Reduce Motion.
Color roles: background, card, text, secondary text, separator, accent (#0b7f70, dark #35e4d4), good, caution, destructive. Light and dark are both required.

Rules
- At most three font sizes per screen. One button size per role. No hard-coded sizes or radii in `App/`, `Watch/` (CI guard).
- iPad uses the same components as the phone at the regular size class; do not fork screens.
- Faces on figures: smiling, serene or concentrating only. Phone Today tiles are static; the run screen animates.
- Audit: `node prototype/tests/ds_audit.js phone|ipad` lists every font size, radius and control height used across screens.

## Calm pass (2026-12-20): one button, almost no text

Rules for every screen, phone, iPad and watch:

1. **One primary action per moment.** Today is one hero with one Start. Tapping Start (or any tile) begins the activity with its remembered settings. There is no setup page in the default path.
2. **The stick figure is always present:** Today hero, options sheet, run screen, summary.
3. **Text budget.** Titles are one to three words. The hero shows a name and a length. A tip is one line. Sources, "Why this?" and settings live behind ⓘ, ⋯ and long-press, never inline.
4. **Hidden, not removed.** Long-press (or right-click) any Start or tile opens options: Length, With (Music, Calm, Book, Talk, Quiet), More options. ⓘ shows the source and the "No source yet" flag. More is six doors: Activities, Library, Coach, Sound, Data, Settings.
5. **Run:** time, figure, one line, Pause, End. Heart rate is a number. Voice, animation and the settings gear stay in place but quiet.
6. **Summary:** a smiling figure, "Nice.", one line, Done. Notes, zones and exports sit under More.

Prototype: `prototype/src/calm.js` (loaded last) plus the "calm layer" block in `system.css`.

Second pass: the same rules apply to Strength (figure, one exercise, Weight and Reps, Log set; RPE under Effort; only the next exercise shown; Settings under ⋯), Yoga and Boxing (pose or round, one timer, Pause, only the next item), Calendar (month, the day, one ＋; New activity lives under More, Activities), and Progress (one ring and total, a figure row per activity, Awards, Tests, Listening and Data at the bottom; each activity shows this week, all time and seven days, with the rest under More).

## Watch rules from Cladiron (2026-12-27)

Taken from `parso-workout-ios-app` field-test requirements W1 to W20 and the owner's own Watch requests. They apply to `Watch/` and to `prototype/site/watch.js`.

1. **Nothing touchable in the top toolbar.** Titles, clock and status only. Actions live in the content or in a bottom bar.
2. **Dismiss or Back is never floating.** It is the last item of the scrolling content. A screen that already has Done, Save or a ✓ has no Dismiss at all.
3. **One floating bottom bar is allowed for the primary action of a run page:** a single large green ✓ (rest: skip rest; yoga: next pose; hold: finish hold), or − ✓ + on set entry (− and + change the focused weight by 5 lb or 2.5 kg, or reps by 1). Start on a start page may stay at the bottom; it is not a floating Dismiss.
4. **Crown:** on set entry it changes the focused field (reps by 1, weight by 0.5); it never scrolls that page. Elsewhere it scrolls.
5. **Rest** shows the countdown, the next set on one line, and the ✓. No weight or reps readouts, no +time buttons.
6. **No explanatory hint text** on run pages (for example "Crown changes the highlighted box").
7. **Pictures are optional.** Tap the exercise or pose name for the two exercise frames or the pose image, or turn on Settings → Pictures for an inline strip. Lists and rows on the Watch carry no images.
8. **Cardio and intervals warm-up faces have no controls**; Pause, Skip and +1 live on the controls page. Cardio and interval summaries show Max HR and effort attribution.
9. **Long names tick.** A pose or exercise name that does not fit scrolls once as a ticker (native); the prototype wraps to at most three lines.
