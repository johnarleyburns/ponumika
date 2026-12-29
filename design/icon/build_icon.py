#!/usr/bin/env python3
"""Ponumika app icon: the element symbol Po (polonium, 84), same construction as
the Parso family (Voxglass V, Platterhead Pt, Cladiron Fe): cap height 432,
superellipse curves n=3, one outlined path, no text, no box, no atomic number.

Colours come from the Ponumika design system accent (docs/DESIGN_SYSTEM.md):
light #0a7567, dark #35e4d4. Rebuild: pip install shapely cairosvg pillow numpy
&& python3 design/icon/build_icon.py
"""
import json, math, pathlib
import numpy as np
from shapely.geometry import Polygon, box
from shapely.ops import unary_union
from shapely import affinity
import cairosvg
from PIL import Image

OUT = pathlib.Path(__file__).parent
ROOT = OUT.parent.parent
CAP_TOP, BASE, XTOP = 288.0, 720.0, 396.0     # cap height 432, x-height 324
STEM, BAR_CAP, BAR_X, SIDE_X = 90.7, 77.8, 67.0, 84.0
N = 3.0                                          # superellipse exponent
SAFE_INK_R = 360.0                               # px from the glyph box centre

def squircle(x0, y0, x1, y1, n=N, steps=160):
    cx, cy, a, b = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2
    pts = []
    for i in range(steps):
        t = 2 * math.pi * i / steps
        c, s = math.cos(t), math.sin(t)
        pts.append((cx + a * math.copysign(abs(c) ** (2 / n), c),
                    cy + b * math.copysign(abs(s) ** (2 / n), s)))
    return Polygon(pts)

def build():
    # P: stem + bowl with a counter. Bowl is 60 % of cap height.
    px = 0.0
    bowl_h, bowl_w = 262.0, 292.0
    stem = box(px, CAP_TOP, px + STEM, BASE)
    bowl = squircle(px, CAP_TOP, px + bowl_w, CAP_TOP + bowl_h)
    counter = squircle(px + STEM, CAP_TOP + BAR_CAP, px + bowl_w - SIDE_X + 8,
                       CAP_TOP + bowl_h - BAR_CAP)
    P = unary_union([stem, bowl]).difference(counter)
    # o: lowercase squircle ring at x-height.
    gap = 40.0
    ox = px + bowl_w + gap
    ow = 330.0
    o = squircle(ox, XTOP, ox + ow, BASE).difference(
        squircle(ox + SIDE_X, XTOP + BAR_X, ox + ow - SIDE_X, BASE - BAR_X))
    g = unary_union([P, o]).buffer(-4).buffer(4)      # soften sharp joins
    # centre horizontally on 512; the family box sits 8 px above centre.
    minx, miny, maxx, maxy = g.bounds
    g = affinity.translate(g, 512 - (minx + maxx) / 2, 0)
    cy = 504.0
    pts = np.array(g.exterior.coords if g.geom_type == "Polygon"
                   else [c for p in g.geoms for c in p.exterior.coords])
    r = float(np.max(np.hypot(pts[:, 0] - 512, pts[:, 1] - cy)))
    if r > SAFE_INK_R:
        g = affinity.scale(g, SAFE_INK_R / r, SAFE_INK_R / r, origin=(512, cy))
        r = SAFE_INK_R
    return g, r

def path_d(g):
    polys = [g] if g.geom_type == "Polygon" else list(g.geoms)
    d = []
    for p in polys:
        for ring in [p.exterior, *p.interiors]:
            c = list(ring.coords)[:-1]
            d.append("M" + " L".join(f"{x:.2f} {y:.2f}" for x, y in c) + " Z")
    return " ".join(d)

# colours (sRGB hex); stops from top of cap to baseline
METAL = [(0.0, "#F2FFFD"), (0.55, "#35E4D4"), (1.0, "#19A593")]
BG_DEFAULT = ("#10201E", "#060B0A")
BG_DARK = ("#0A1514", "#030505")

def lum(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    c = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]

def contrast(a, b):
    la, lb = sorted([lum(a), lum(b)], reverse=True)
    return (la + 0.05) / (lb + 0.05)

def p3(h):
    """sRGB hex to Display P3 components (4 dp)."""
    c = np.array([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)])
    lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    to_xyz = np.array([[0.4124564, 0.3575761, 0.1804375],
                       [0.2126729, 0.7151522, 0.0721750],
                       [0.0193339, 0.1191920, 0.9503041]])
    from_xyz_p3 = np.linalg.inv(np.array([[0.4865709, 0.2656677, 0.1982173],
                                          [0.2289746, 0.6917385, 0.0792869],
                                          [0.0000000, 0.0451134, 1.0439444]]))
    p = from_xyz_p3 @ (to_xyz @ lin)
    p = np.clip(p, 0, 1)
    enc = np.where(p <= 0.0031308, p * 12.92, 1.055 * p ** (1 / 2.4) - 0.055)
    return [round(float(v), 5) for v in enc]

def grad_defs(gid, y0, y1, stops):
    s = "".join(f'<stop offset="{o:.3f}" stop-color="{c}"/>' for o, c in stops)
    return (f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" x1="0" y1="{y0}" x2="0" y2="{y1}">{s}</linearGradient>')

def svg(body, size=1024):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 1024 1024">{body}</svg>'

def main():
    g, r = build()
    d = path_d(g)
    minx, miny, maxx, maxy = g.bounds
    glyph = svg(f'<defs>{grad_defs("metal", CAP_TOP, BASE, METAL)}</defs><path id="glyph" fill="url(#metal)" fill-rule="evenodd" d="{d}"/>')
    (OUT / "layers/glyph.svg").write_text(glyph)
    (ROOT / "Icon/AppIcon.icon/Assets/glyph.svg").write_text(glyph)
    def bg(top, bot):
        return svg(f'<defs>{grad_defs("bg", 0, 1024, [(0, top), (1, bot)])}</defs><rect width="1024" height="1024" fill="url(#bg)"/>')
    (OUT / "layers/background.svg").write_text(bg(*BG_DEFAULT))
    for name, fill in (("black", "#000000"), ("white", "#FFFFFF")):
        (OUT / f"mono/ponumika-glyph-{name}.svg").write_text(svg(f'<path fill="{fill}" fill-rule="evenodd" d="{d}"/>'))
    # PNGs (RGB, no alpha)
    def png(name, top, bot, size=1024, glyph_svg=glyph):
        comp = bg(top, bot).replace("</svg>", "") + glyph_svg.split("</defs>", 1)[0].split("<defs>", 1)[1].join(["<defs>", "</defs>"]) + glyph_svg.split("</defs>", 1)[1]
        cairosvg.svg2png(bytestring=comp.encode(), write_to=str(OUT / f"png/{name}.png"), output_width=size, output_height=size)
        im = Image.open(OUT / f"png/{name}.png").convert("RGB"); im.save(OUT / f"png/{name}.png")
    png("ponumika-1024-appstore", *BG_DEFAULT)
    png("ponumika-1024-default", *BG_DEFAULT)
    png("ponumika-1024-dark", *BG_DARK)
    png("ponumika-1088-watch", *BG_DEFAULT, size=1088)
    # Icon Composer document
    doc = {
        "fill-specializations": [
            {"value": {"linear-gradient": [f"display-p3:{p3(BG_DEFAULT[0])[0]:.5f},{p3(BG_DEFAULT[0])[1]:.5f},{p3(BG_DEFAULT[0])[2]:.5f},1.00000",
                                           f"display-p3:{p3(BG_DEFAULT[1])[0]:.5f},{p3(BG_DEFAULT[1])[1]:.5f},{p3(BG_DEFAULT[1])[2]:.5f},1.00000"]}},
            {"appearance": "dark", "value": {"linear-gradient": [f"display-p3:{p3(BG_DARK[0])[0]:.5f},{p3(BG_DARK[0])[1]:.5f},{p3(BG_DARK[0])[2]:.5f},1.00000",
                                                                  f"display-p3:{p3(BG_DARK[1])[0]:.5f},{p3(BG_DARK[1])[1]:.5f},{p3(BG_DARK[1])[2]:.5f},1.00000"]}},
        ],
        "groups": [{"layers": [{"fill-specializations": [{"appearance": "tinted", "value": "automatic"}],
                                "glass": True, "image-name": "glyph.svg", "name": "glyph",
                                "position": {"scale": 1, "translation-in-points": [0, 0]}}],
                    "name": "Glyph", "shadow": {"kind": "layer-color", "opacity": 0.45},
                    "specular": True, "translucency": {"enabled": False, "value": 0}}],
        "supported-platforms": {"circles": ["watchOS"], "squares": "shared"},
    }
    (ROOT / "Icon/AppIcon.icon/icon.json").write_text(json.dumps(doc, indent=2))
    worst = min(contrast(c, b) for _, c in METAL for b in (*BG_DEFAULT, *BG_DARK))
    report = {"ink_radius_px": round(r, 1), "bbox": [round(v, 1) for v in (minx, miny, maxx, maxy)],
              "worst_contrast": round(worst, 2),
              "p3": {h: p3(h) for h in [c for _, c in METAL] + list(BG_DEFAULT) + list(BG_DARK)}}
    (OUT / "build-report.json").write_text(json.dumps(report, indent=2))
    print(json.dumps(report, indent=2))

if __name__ == "__main__":
    main()
