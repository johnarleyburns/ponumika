"""Renders the prototype's own stick figures (prototype/src/buddy.js) to images.

  node prototype/serve.js &            # http://localhost:8766
  python3 design/figures-src/render_figures.py Resources/Figures

Two sets: `tile` (light ink, still) and `run` (dark ink with a face, moving). Edges and the
see-through fills keep their alpha; nothing is redrawn by hand.
"""
import glob, io, json, os, sys
from playwright.sync_api import sync_playwright
from PIL import Image

OUT = sys.argv[1]
ONLY = sys.argv[2:]
FPS = {"tile": 1, "run": 10}
PHONE = {"tile": (720, 576), "run": (640, 512)}
WATCH = (288, 230)
COLORS = 96


def encode(png, size):
    im = Image.open(io.BytesIO(png)).convert("RGBA").resize(size, Image.LANCZOS)
    # An octree palette keeps partly clear pixels, so edges stay smooth.
    q = im.quantize(colors=COLORS, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE)
    out = io.BytesIO()
    q.save(out, format="PNG", optimize=True)
    return out.getvalue()


def write(folder, name, data):
    os.makedirs(f"{OUT}/{folder}", exist_ok=True)
    with open(f"{OUT}/{folder}/{name}", "wb") as f:
        f.write(data)


with sync_playwright() as p:
    exe = (glob.glob("/opt/pw-browsers/chromium-*/chrome-linux64/chrome") + ["/usr/bin/google-chrome"])[0]
    b = p.chromium.launch(executable_path=exe, args=["--no-sandbox"])
    pg = b.new_page(viewport={"width": 420, "height": 340}, device_scale_factor=3)
    pg.goto("http://localhost:8766/")
    pg.wait_for_timeout(800)
    ids = ONLY or pg.evaluate("Object.keys(BUD)")
    phone = {"tile": {}, "run": {}}
    watch = {"tile": {}, "run": {}}
    for mode in ("tile", "run"):
        for fid in ids:
            html = pg.evaluate("(a)=>a[0]=='run'?buddyHtml(a[1]):tileFig(a[1])", [mode, fid])
            pg.evaluate("""(h)=>{document.body.style.background='transparent';document.documentElement.style.background='transparent';
              document.body.innerHTML='<div id="sc" style="width:320px;height:256px;position:fixed;left:10px;top:10px">'+h+'</div>';
              const s=document.querySelector('#sc svg');s.setAttribute('width','320');s.setAttribute('height','256');
              s.style.cssText+=';background:transparent;width:320px;height:256px';
              document.querySelectorAll('#sc button,#sc .ctl,#sc i,#sc text').forEach(e=>e.remove());
              document.querySelectorAll('#sc *').forEach(e=>{if(!e.closest('svg')||e.tagName=='svg'){e.style.background='transparent';e.style.border='0';e.style.boxShadow='none'}});
              bdStyle()}""", html)  # without bdStyle the limbs have no pose
            pg.wait_for_timeout(200)
            loop = 0
            for d, it, dr in pg.evaluate("document.getAnimations().map(a=>{const t=a.effect.getTiming();return [t.duration,t.iterations,t.direction]})"):
                if it is not None and d:
                    loop = max(loop, d * (2 if (dr or "").startswith("alternate") else 1))
            loop = min(loop or 1000, 12000)
            n = 1 if mode == "tile" else max(2, round(loop / 1000 * FPS[mode]))
            frames = []
            for i in range(n):
                t = i * loop / n
                pg.evaluate("(t)=>document.getAnimations().forEach(a=>{a.pause();a.currentTime=t})", t)
                png = pg.locator("#sc svg").screenshot(omit_background=True)
                name = f"{mode}-{fid}-{i:03d}.png"
                write("phone", name, encode(png, PHONE[mode]))
                if mode == "tile" or (mode == "run" and i % 2 == 0):
                    write("watch", name, encode(png, WATCH))
                frames.append(name)
            if mode == "tile":
                phone["tile"][fid] = watch["tile"][fid] = frames[0]
            else:
                phone[mode][fid] = {"loopMs": int(loop), "frames": frames}
                if mode == "run":
                    watch["run"][fid] = {"loopMs": int(loop), "frames": frames[::2]}
            print(fid, mode, n, int(loop), flush=True)
    if not ONLY:
        write("phone", "figures.json", json.dumps(phone).encode())
        write("watch", "figures.json", json.dumps(watch).encode())
    b.close()
