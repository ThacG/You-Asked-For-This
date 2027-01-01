"""Pictures of Overtime, and the paper that others share. Run `flare bake vfx/GearOvertime`.

GearTape goes on and on, GearTapeEnd is its torn end, GearTapeBurn the same end when it smoulders. The length of a tape runs down the picture,
as a beam wants it. GearScrap turns in the air in four by four frames: a receipt, seen from all sides. GearLines has four drawings of speed
lines, two by two, for the whole view."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

from flare.bake import output_dir

out = output_dir()
ink = runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py"))
globals().update({k: v for k, v in ink.items() if not k.startswith("__")})

# The tape, lying along x: 2048 long and 512 wide. One length has sixteen rows, so it repeats -------------------------------------------------
W, H = 2048, 512
MARGIN = 40


def holes(d, until=W):
    rng = np.random.default_rng(6)
    for k in range(16):
        x = 64+k*128
        for lane in range(5):
            y = MARGIN+52+lane*82
            r = 15 if lane == 2 else 25
            if x+r < until and (lane == 2 or rng.random() < .62):
                d.ellipse([x-r, y-r, x+r, y+r], fill=0)


def paper(mask, long, seed):
    """Ivory paper with soft folds across, a printed line and a dark edge all around, also round every hole."""
    rng = np.random.default_rng(seed)
    m = a(mask)
    x = np.linspace(0, 1, W)[None, :]
    fold = sum(rng.uniform(.5, 1)*np.sin(x*math.tau*k+rng.uniform(0, 6)) for k in (2, 3, 5))/3    # whole waves only, or the repeat shows
    c = rgb(PAPER)*(1-smooth(fold, .22, .30)[..., None]*.0)+0
    c = np.broadcast_to(c, (H, W, 3)).copy()
    dark, lit = smooth(-fold, .18, .24), smooth(fold, .26, .32)
    c = c*(1-dark[..., None])+rgb(FOLD)*dark[..., None]
    c = c*(1-lit[..., None])+rgb("#fffaea")*lit[..., None]
    y = np.linspace(0, H, H)[:, None]
    for at in (MARGIN+22, H-MARGIN-22):                                # thin printed rules along both edges
        c = c*(1-.5*smooth(np.abs(y-at), 4, 2)[..., None])+rgb("#8a7f9c")*.5*smooth(np.abs(y-at), 4, 2)[..., None]
    inner = shrink(mask, 8)
    c = rgb("#2a2430")*(1-inner[..., None])+c*inner[..., None]
    return np.dstack([c, m])


im = blank(W*3, H)                                                   # three in a row, and the middle one is kept, so that the outline goes on
d = ImageDraw.Draw(im)
d.rectangle([0, MARGIN, W*3, H-MARGIN], fill=255)
one = blank(W, H)
ImageDraw.Draw(one).rectangle([0, MARGIN, W, H-MARGIN], fill=255)
holes(ImageDraw.Draw(one))
im.paste(one, (W, 0))
middle = paper(one, 1, 2)
edge = shrink(im, 8)[:, W:W*2]
c = middle.copy()
c[:, :60, :3], c[:, -60:, :3] = c[:, 60:61, :3], c[:, 60:61, :3]
body = smooth(np.abs(np.arange(H)-H/2), H/2-MARGIN-5, H/2-MARGIN-10)[:, None, None]
c[:, :60, :3] = rgb("#2a2430")*(1-body)+rgb(PAPER)*body
c[:, -60:, :3] = c[:, :60, :3]
save(c.transpose(1, 0, 2), out/"GearTape.png", (128, 512))

# Its end: torn into fingers, some of them long ------------------------------------------------------------------------------------------------
rng = np.random.default_rng(17)
end, y = [], MARGIN
while y < H-MARGIN:
    end.append((rng.choice((1180, 1500, 1880))+rng.uniform(-90, 90), y))
    y += rng.uniform(16, 40)
    end.append((rng.choice((820, 1060, 1300))+rng.uniform(-60, 60), min(y, H-MARGIN)))
    y += rng.uniform(12, 30)
torn = blank(W, H)
d = ImageDraw.Draw(torn)
d.polygon([(0, MARGIN)]+end+[(0, H-MARGIN)], fill=255)
holes(d, 1500)
for k in range(9):                                                   # shreds that hang on by a thread
    x, y = rng.uniform(1250, 1950), rng.uniform(70, H-70)
    d.polygon([(x, y-13), (x+rng.uniform(30, 90), y+rng.uniform(-16, 16)), (x+6, y+14)], fill=255)
torn = round_off(torn, 2.5)
save(paper(torn, 0, 3).transpose(1, 0, 2), out/"GearTapeEnd.png", (128, 512))

# The same end on fire without a flame: black ash, a thin orange line that eats its way in, holes with orange rims ------------------------------
ash = blank(W, H)
d = ImageDraw.Draw(ash)
d.polygon([(0, MARGIN)]+[(x*.86, y) for x, y in end]+[(0, H-MARGIN)], fill=255)
holes(d, 1200)
for k in range(11):
    x, y, r = rng.uniform(420, 1250), rng.uniform(90, H-90), rng.uniform(16, 62)
    d.polygon([(x+r*rng.uniform(.6, 1.25)*math.cos(t)*1.5, y+r*rng.uniform(.6, 1.25)*math.sin(t)) for t in np.linspace(0, math.tau, 11)[:-1]], fill=0)
ash = round_off(ash, 3)
burnt = paper(ash, 0, 3)
near = blur(ash, 34)
x = np.linspace(0, 1, W)[None, :]
burn = smooth(near+(.55-x)*1.1, 1.02, .80)
c = burnt[..., :3]
c = c*(1-burn[..., None])+rgb("#3a2f33")*burn[..., None]
line = smooth(shrink(ash, 15), .9, .2)*a(ash)*smooth(x, .16, .30)
glow = smooth(blur(ash, 12), .95, .62)*a(ash)*smooth(x, .16, .30)
c = c*(1-glow[..., None])+rgb("#d9571c")*glow[..., None]
c = c*(1-line[..., None])+rgb(ORANGE)*line[..., None]
c = c+(rgb("#ffe7b0")-c)*(smooth(shrink(ash, 6), .9, .2)*a(ash)*smooth(x, .2, .34))[..., None]
save(np.dstack([c, a(ash)]).transpose(1, 0, 2), out/"GearTapeBurn.png", (128, 512))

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
