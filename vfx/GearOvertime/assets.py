"""Pictures of Overtime, and the scraps and lines that others share. Run `flare bake vfx/GearOvertime`.

The fire stands in fire.py. GearScrap turns in the air in four by four frames: a receipt, seen from all sides. GearLines has four drawings of
speed lines, two by two, for the whole view."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})

# The fire -------------------------------------------------------------------------------------------------------------------------------------
fire = runpy.run_path(str(pathlib.Path(__file__).resolve().parent/"fire.py"))
for name, (shade, cover), size in (("OverLockA", fire["lock"](11, 15), (256, 768)), ("OverLockB", fire["lock"](23, 12), (256, 768)), ("OverLockC", fire["lock"](38, 9), (256, 768)),
                                   ("OverFlameA", fire["flame"](5, 3), (256, 768)), ("OverFlameB", fire["flame"](17, 2), (256, 768)), ("OverFlameC", fire["flame"](29, 4), (256, 768)),
                                   ("OverTrack", fire["track"](), (256, 512)), ("OverWisp", fire["wisp"](), (128, 512))):
    save(np.dstack([np.repeat(shade[..., None], 3, 2), cover]), out/f"{name}.png", size)

# A receipt that turns: a real bent sheet, looked at from sixteen sides --------------------------------------------------------------------------
n, cells = 768, []
u, v = np.meshgrid(np.linspace(-.5, .5, 9), np.linspace(-.5, .5, 17))
jag = np.random.default_rng(3).uniform(-.05, .05, 9)
v = v+np.where(np.arange(17)[:, None] == 16, jag[None, :], 0)+np.where(np.arange(17)[:, None] == 0, jag[None, ::-1]*.8, 0)
for frame in range(16):
    t = frame/16*math.tau
    bend = .34+.16*math.sin(t*2)
    p = np.stack([u*.86, v*1.35, bend*(np.cos(v*math.pi)-.6)+.10*np.sin(u*5+t)], -1)
    cx, sx, cz, sz = math.cos(t), math.sin(t), math.cos(.5*math.sin(t)+.35), math.sin(.5*math.sin(t)+.35)
    p = p@np.array([[1, 0, 0], [0, cx, sx], [0, -sx, cx]])@np.array([[cz, sz, 0], [-sz, cz, 0], [0, 0, 1]])
    k = n*.50/(1.0-p[..., 2]*.22)
    px, py = n/2+p[..., 0]*k, n/2+p[..., 1]*k
    im, tone, print_ = blank(n, n), blank(n, n), blank(n, n)
    d, dt, dp = ImageDraw.Draw(im), ImageDraw.Draw(tone), ImageDraw.Draw(print_)
    quads = []
    for i in range(16):
        for j in range(8):
            a0, b0, c0, d0 = p[i, j], p[i, j+1], p[i+1, j+1], p[i+1, j]
            nrm = np.cross(c0-a0, d0-b0)
            nrm = nrm/max(np.linalg.norm(nrm), 1e-6)
            quads.append((a0[2]+c0[2], i, j, nrm))
    for _, i, j, nrm in sorted(quads, key=lambda q: q[0]):
        q = [(px[i+f, j+g], py[i+f, j+g]) for f, g in ((0, 0), (0, 1), (1, 1), (1, 0))]
        d.polygon(q, fill=255, outline=255)
        lit = abs(nrm[2])*.62+max(0, -nrm[1]*np.sign(nrm[2]))*.5
        dt.polygon(q, fill=255 if lit > .60 else 150 if lit > .32 else 40, outline=255 if lit > .60 else 150 if lit > .32 else 40)
        if nrm[2] < 0 and i % 2 == 0 and 1 <= j <= (6 if i % 4 else 4) and 2 < i < 14:
            dp.line([q[0], q[1]], fill=255, width=9)
    m, s, ln = a(im), a(tone.filter(ImageFilter.GaussianBlur(3)))[..., None], a(print_)[..., None]
    c = np.where(s > .8, rgb(IVORY), np.where(s > .37, rgb("#e6d6b2"), rgb("#b7a683")))
    c = c*(1-.55*ln)+rgb("#5d5568")*.55*ln
    inner = shrink(im, 13)[..., None]
    cells.append(np.dstack([rgb("#2a2430")*(1-inner)+c*inner, m]))
save(np.vstack([np.hstack(cells[i:i+4]) for i in range(0, 16, 4)]), out/"GearScrap.png", (512, 512))

# Speed lines: four drawings. Wedges from the rim inwards, in clumps, the middle stays open ---------------------------------------------------
n, cells = 1024, []
for frame in range(4):
    rng = np.random.default_rng(40+frame)
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    for clump in range(15):
        mid = clump/15*math.tau+rng.uniform(-.2, .2)
        for _ in range(rng.integers(3, 9)):
            t = mid+rng.normal(0, .085)
            wide, deep = rng.uniform(.004, .019), rng.choice((.72, .82, .93), p=(.25, .4, .35))*rng.uniform(.97, 1.03)
            d.polygon([(n/2+n*math.cos(t+s)*.75, n/2+n*math.sin(t+s)*.75) for s in (-wide, wide)]+[(n/2+n/2*deep*math.cos(t), n/2+n/2*deep*math.sin(t))], fill=255)
    m = a(im)
    m[:4], m[-4:], m[:, :4], m[:, -4:] = 0, 0, 0, 0
    cells.append(np.dstack([np.ones((n, n, 3))*rgb(CHAR), m]))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"GearLines.png", (1024, 1024))
