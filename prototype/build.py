#!/usr/bin/env python3
"""Concatenate prototype/src/*.js (in dependency order) into prototype/site/app.js.
Later function declarations override earlier ones; see prototype/README.md."""
import pathlib
here = pathlib.Path(__file__).resolve().parent
order = ["legacy", "v6data", "v7data", "core", "audio_old", "old_page", "strength", "ui", "prog", "hig",
         "v6", "real", "v7", "buddy", "v8", "v9", "v10", "v11", "v12", "v13", "v14", "ipad", "depth", "depth2", "dance", "boxr", "calm", "sync2", "start", "ds"]
out = "\n".join((here / "src" / f"{n}.js").read_text() for n in order)
(here / "site" / "app.js").write_text(out)
css = (here / "site" / "style.css")
print(f"built site/app.js ({len(out)//1024} KB)")
