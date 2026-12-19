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
