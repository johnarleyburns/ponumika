"""Renders the prototype's own stick figures (prototype/src/buddy.js) to images.

  node prototype/serve.js &            # http://localhost:8766
  python3 design/figures-src/render_figures.py Resources/Figures

Two sets: `tile` (light ink, still) and `run` (moving, with a face): dark ink for the
iPhone, and the Watch prototype's own white ink (`afig` in site/watch.js) for the Watch. Edges and the
see-through fills keep their alpha; nothing is redrawn by hand.
"""
import glob, io, json, os, sys
from playwright.sync_api import sync_playwright
from PIL import Image

OUT = sys.argv[1]
ONLY = sys.argv[2:]
FPS = {"tile": 1, "run": 10, "watch": 6}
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


# The Watch prototype's `recol` and `afig`, which live inside its own page.
WATCH_FIGURE = r"""(id)=>{const f=BUD[id],c=bdTint((ART[id]||['#2a6f6f'])[0]),sp=f(c),old=BDI;
  if(typeof BDFWD!='undefined'&&BDFWD.indexOf(id)>=0)sp.face='fwd';
  BDI='#f4f9fa';BDNF=false;let h=bdFig(sp,c);BDI=old;
  h=h.replace(/<text[\s\S]*?<\/text>/g,'').replace(/r="12.5" fill="#fff"/g,'r="12.5" fill="rgba(12,28,38,.55)"')
   .replace(/fill="#fff"/g,'fill="rgba(255,255,255,.4)"').replace(/fill="#eaf5fb"/g,'fill="rgba(255,255,255,.07)"');
  return '<span class="wfg buddy"><svg viewBox="0 0 160 128" preserveAspectRatio="xMidYMid meet">'+h+'</svg></span>'}"""

with sync_playwright() as p:
    exe = (glob.glob("/opt/pw-browsers/chromium-*/chrome-linux64/chrome") + ["/usr/bin/google-chrome"])[0]
    b = p.chromium.launch(executable_path=exe, args=["--no-sandbox"])
    pg = b.new_page(viewport={"width": 420, "height": 340}, device_scale_factor=3)
    pg.goto("http://localhost:8766/")
    pg.wait_for_timeout(800)
    ids = ONLY or pg.evaluate("Object.keys(BUD)")
    phone = {"tile": {}, "run": {}}
    watch = {"tile": {}, "run": {}}
    for mode in ("tile", "run", "watch"):
        for fid in ids:
            html = pg.evaluate(WATCH_FIGURE, fid) if mode == "watch" else pg.evaluate("(a)=>a[0]=='run'?buddyHtml(a[1]):tileFig(a[1])", [mode, fid])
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
                if mode == "watch":
                    name = f"run-{fid}-{i:03d}.png"
                    write("watch", name, encode(png, WATCH))
                else:
                    name = f"{mode}-{fid}-{i:03d}.png"
                    write("phone", name, encode(png, PHONE[mode]))
                    if mode == "tile":
                        write("watch", name, encode(png, WATCH))
                frames.append(name)
            if mode == "tile":
                phone["tile"][fid] = watch["tile"][fid] = frames[0]
            else:
                (watch if mode == "watch" else phone)["run"][fid] = {"loopMs": int(loop), "frames": frames}
            print(fid, mode, n, int(loop), flush=True)
    if not ONLY:
        write("phone", "figures.json", json.dumps(phone).encode())
        write("watch", "figures.json", json.dumps(watch).encode())
    b.close()
