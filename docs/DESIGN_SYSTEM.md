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
Colour: see Colour roles below. Light, dark and Increase Contrast are all required.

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


## Colour roles (verified by `PaletteTests`)

System colours (background, grouped background, label, secondary label, separator, destructive) come from iOS and are never overridden: they adapt to light, dark and Increase Contrast by themselves. Ponumika adds three roles, defined once in `Sources/PonumikaCore/Palette.swift` and read through `Tokens` (`tk.accent`, `tk.good`, `tk.caution`).

| Role | Light | Dark | Increase Contrast (light / dark) | Used for | Checked against |
|---|---|---|---|---|---|
| Accent | `#0a7567` | `#35e4d4` | `#05544a` / `#7ff3e8` | tint, links, selection | system backgrounds, 4.5:1 (7:1 in Increase Contrast) |
| Good | `#1b7f3b` | `#1b7f3b` | `#136b2d` | fill of the done check and primary buttons, always with a white glyph | white on fill, 4.5:1 |
| Caution | `#8a4b00` | `#ffb84d` | `#6b3a00` / `#ffd27a` | "No source yet", recovery notices | system backgrounds, 4.5:1 (7:1) |
| Caution on activity | `#ffe2a6` | same | same | caution line on an activity background | every activity gradient, 4.5:1 |

Never use `Color.green`, `Color.orange` or other raw colours in `App/`, `Watch/` or `Shared/` (CI guard). Meaning is never colour alone: warnings carry the ⚠ icon and words, selection carries a check or outline plus the VoiceOver selected trait, the busy-day dot is also in the spoken label.

**Activity backgrounds.** Each activity has its own gradient (content, from the catalog and the prototype). White text must stay readable on it, so `Legibility.readable` darkens a gradient stop toward black only as far as needed for 4.5:1 for white text and for 80 % white secondary text. Stops that already pass are untouched. Primary text on an activity is `tk.onGradient` (white); secondary text is `tk.onGradientSecondary` (80 % white). Nothing smaller or fainter.

## Typography and Dynamic Type

Sizes come from the token table (28 / 17 / 13 on iPhone, 34 / 17 / 13 on iPad, 20 / 15 / 12 on Watch) and are multiplied by the user's Dynamic Type scale (`@ScaledMetric` in `TokenReader`), so every size grows with Settings → Display → Text Size and Accessibility → Larger Text, including the accessibility sizes. Heights (button, row, tap target) are minimums and grow with the text. Rules:

- Never `.font(.system(size: <number>))` in views: use `tk.title`, `tk.body`, `tk.bodyStrong`, `tk.caption`, `tk.captionStrong`, `tk.clock` (CI guard).
- Lists and forms that are system `List` or `Form` use system text styles and need nothing extra.
- The run clock is one line with a minimum scale factor so it never wraps; everything else wraps.
- At most three sizes per screen (rule above), no truncation of names or tips: they wrap.

## Liquid Glass (iOS 27 SDK, HIG "Materials")

Glass is for the controls and navigation that float above content, never for content itself.

- **System glass, no code:** tab bar (minimises on scroll: `tabBarMinimizeBehavior(.onScrollDown)`), navigation bars, sheets, menus, toolbars, alerts. Build with the current SDK and do not restyle them. Do not put your own background behind a bar.
- **Our glass controls** (in `Shared/Components.swift`): `PrimaryButton` and `CheckButton` use `.glassProminent` tinted with `tk.good`; `ChoiceChip`, the ± steppers and the Calendar day chips use `.glass`, tinted `tk.good` when selected. One `PrimaryButton` or `CheckButton` per screen.
- **Never glass:** activity backgrounds, cards, tiles, text, the stick figure, list rows. Do not stack glass on glass, and do not put glass behind body text.
- Glass adapts by itself to Reduce Transparency, Increase Contrast and Reduce Motion; do not draw a fallback.
- Watch: the same two styles (`.glass`, `.glassProminent`), same tint, same components.
- The app icon is an Icon Composer document (`Icon/AppIcon.icon`, see `design/icon/README.md`) with Liquid Glass on its glyph layer.

## Accessibility (WCAG 2.2 AA, Apple HIG Accessibility)

Required on every screen, phone, iPad and Watch. The run screens are checked first.

| Area | Rule | Where |
|---|---|---|
| VoiceOver | Every control has a label that starts with its visible text (Voice Control). Icon-only buttons say what they do ("Finish Yoga", "Less reps"). Headings carry the header trait. Decorative art (the stick figure) is hidden. | all views |
| Run clock | Spoken as words ("12 minutes 34 seconds") through `ClockText.spoken`, with the updates-frequently trait; tips are announced when they change. | RunView, Boxing, Yoga, Watch |
| Dynamic Type | Fonts and minimum heights scale; see above. | `Tokens` |
| Reduce Motion | The figure holds still and the clock ticks once per second; cross-fades are off. | RunView, WatchRunView |
| Reduce Transparency, Increase Contrast | Handled by system glass; our palette has Increase Contrast variants. | `Palette` |
| Contrast | Text 4.5:1, large text and icons 3:1, Increase Contrast 7:1; tested. | `PaletteTests` |
| Touch targets | At least 44 pt on phone and iPad (40 pt on Watch), including text links and ± buttons: `tk.tapTarget`. | `Components` |
| Not colour alone | Warnings carry an icon and words; selected states carry a check or outline. | `Components`, Watch |
| Switch Control, Voice Control | Controls are real `Button`s with labels; no gesture-only actions (long-press options always have a visible path). | all views |
| Haptics and sound | Every sound has a haptic, and neither is the only signal: the screen always shows the change. | RunView |
| Language | All user-visible text is plain, short, and localizable (no concatenated sentences with fragments). | all views |

## Verification

1. `swift test`: `PaletteTests` (every colour pair and every activity gradient), `DesignTokensTests`, `ClockSpokenTests`.
2. `scripts/check-ci-guards.sh`: no hard-coded font sizes, raw colours, `.borderedProminent`, or animations without a Reduce Motion check in `App/`, `Watch/`, `Shared/`.
3. Before each release, on a device: Accessibility Inspector audit on Today, a run, Calendar; VoiceOver pass on a run; Larger Text at the largest accessibility size; Reduce Motion, Reduce Transparency, Increase Contrast, Differentiate Without Color and Dark appearance on; Voice Control "Show names". Record results in `docs/AUDIT.md`.
