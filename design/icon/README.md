# Ponumika app icon

The element symbol **Po** (polonium, 84), built like the Parso family (Voxglass V, Platterhead Pt,
Cladiron Fe): one outlined path, cap height 432, superellipse curves (n = 3), no box, no atomic number, no words.
Metal: pale mint to the design-system accent (dark `#35E4D4`) to a deeper teal, on a graphite-teal ground.
The accent comes from `docs/DESIGN_SYSTEM.md` (light `#0b7f70`, dark `#35e4d4`).

| | |
|---|---|
| Glyph stops | 0.00 `#F2FFFD`, 0.55 `#35E4D4`, 1.00 `#19A593` |
| Background, default | `#10201E` to `#060B0A` (top to bottom) |
| Background, dark | `#0A1514` to `#030505` |
| Layers | background = document fill; glyph = `layers/glyph.svg`, Liquid Glass on; no accent layer |
| Platforms | squares shared (iPhone, iPad); circles for watchOS |

Source of truth: `build_icon.py` (geometry, colours, contrast check, P3 conversion). Re-run it after any change; it
rewrites `layers/`, `mono/`, `png/`, `build-report.json` and `Icon/AppIcon.icon`.

Delivered here: `png/ponumika-1024-appstore.png` (RGB, no alpha, for App Store Connect), default and dark 1024
renders, a 1088 Watch render, black and white mono glyphs, and the Icon Composer document `Icon/AppIcon.icon`
that the app and Watch targets build from.

Not done here (needs Icon Composer on a Mac): open `Icon/AppIcon.icon` once, check Clear and Tinted appearances,
and re-save. Check the 29 pt size on a device and inside the Watch circle.
