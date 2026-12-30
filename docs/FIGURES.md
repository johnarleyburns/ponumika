# Stick figures

The figures are the prototype's, exactly. `prototype/src/buddy.js` (and `v9.js` for tiles) defines every pose, prop, scene and timing in SVG and CSS keyframes. The native app does not redraw them: `design/figures-src/render_figures.py` runs that code in a browser, steps every CSS animation to a time, and saves frames.

- `Resources/Figures/phone`: 480 x 384, 10 frames per second, scene frames (`run-<id>-NNN.png`, with faces and scene props) and one light-ink tile still per activity (`tile-<id>-000.png`, no face, for the gradient tiles). `figures.json` lists loop length and frames.
- `Resources/Figures/watch`: 240 x 192, 5 frames per second, same names.
- `Shared/FigureSprites.swift` plays them (`ActivityFigure`). Loop length comes from the prototype's own animation durations (for example Swimming 7.2 s, Yoga 11 s).

Change a figure: edit `buddy.js`, serve the prototype (`node prototype/serve.js`), run `python3 design/figures-src/render_figures.py tile` and `... run` (needs `playwright`, Chrome, Pillow), then rebuild the manifests. `scripts/check-ci-guards.sh` fails if any catalog activity is missing frames.
