# Ponumika web prototype

Static prototype; the UI/behaviour spec for the native app.

    python3 prototype/build.py     # concatenates src/*.js into site/app.js
    node prototype/serve.js        # http://localhost:8766  (phone: /, watch: /watch.html)

`site/aud/` (music loops) is intentionally not in the repo (size/licensing); the prototype runs without audio.
`tests/` are Playwright scripts (`npm i playwright`); they assume the server on port 8766 and write to `shots/` (gitignored).

iPad preview: the iPad tab (or `index.html?d=ipad`). Design audit: `NODE_PATH=<playwright> node tests/ds_audit.js phone|ipad`.
