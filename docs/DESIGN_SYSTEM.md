# Ponumika design system (phone + watch)

Source of truth in the prototype: `prototype/src/ds.css`, `ds.js`, `prototype/site/watch.css`. Native code must mirror these tokens (put them in one `DesignTokens` Swift file).

## Phone
| Token | Value |
|---|---|
| Title | 28 |
| Body | 17 |
| Caption | 13 |
| Display (numerals) | ≥ 40 |
| Radius: control / card | 12 / 20 (pills for tags only, circles for icons) |
| Heights: compact / control / call-to-action | 44 / 52 / 56 |
| Min tap target | 44 pt |
| Accent | #0b7f70 (dark mode #35e4d4); `--bad`, `--good` for status |

## Watch (41 mm = 176×215 pt; 40/45 mm supported)
Caption 12 · Body 15 · Title 20 · Display 44 · Clock 54 · control radius 12 · card radius 20 · control height 40 (compact 32).

## Rules
- Two or three font sizes per screen. One button size per role. No emoji icons on Today tiles.
- Faces on stick figures: smiling / serene / concentrating only. Phone Today tiles are static; the run screen animates.
- Apple HIG is the tiebreaker.
