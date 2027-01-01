"""Pictures of the ground that the huge monsters tear up. Painted in greys, the game gives them the colour of the ground that is there.
Run `flare bake vfx/HugeWorm`. The cyclops, the house and the later ones use them too.

HugeJet and HugeJetL a wave of earth that shoots up, its tip curled to the right or to the left, for beams. HugePour earth that pours off
something, for beams that run, no seam. HugeClods four clods. HugeHole the torn hole with its cracks, on the floor. HugeDust a low wide
cloud, four by four pictures from its birth to its last crescents."""
import math
import pathlib
import runpy

import numpy as np
from PIL import Image, ImageChops, ImageDraw

from flare.bake import output_dir

out = output_dir()
globals().update({k: v for k, v in runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1]/"GearStamp/ink.py")).items() if not k.startswith("__")})
GREY = dict(dark="#a79c9a", mid="#dcd7d4", light="#ffffff", gleam="#ffffff")
LINE = "#2a2029"


def noise(n, cells, seed):
    r = np.random.default_rng(seed)
    total, amp = np.zeros((n, n), np.float32), 1
    for o in range(4):
        k = cells*2**o
        total += amp*np.asarray(Image.fromarray(r.random((k, k)).astype(np.float32)).resize((n, n), Image.BICUBIC))
        amp *= .5
    return total/1.875


# A wave of earth. Drawn standing: its root is at the bottom, it leans and curls over to the right ------------------------------------------
W, H = 1024, 2048
rng = np.random.default_rng(12)
im, low, lit = blank(W, H), blank(W, H), blank(W, H)
d, dl, di = ImageDraw.Draw(im), ImageDraw.Draw(low), ImageDraw.Draw(lit)


def arm(pen, points, sizes, grow=1.0, shift=(0, 0)):
    """A smooth arm through the points, as thick as sizes say."""
    p, n = np.array(points, float), 220
    t, k = np.linspace(0, len(p)-1, n), np.arange(len(p))
    x, y = (np.interp(t, k, p[:, i]) for i in (0, 1))
    soft = np.ones(25)/25
    x, y = (np.convolve(np.pad(v, 12, mode="edge"), soft, "valid") for v in (x, y))
    s = np.convolve(np.pad(np.interp(t, k, sizes), 12, mode="edge"), soft, "valid")*grow
    for a_, b_, c_ in zip(x+shift[0], y+shift[1], s):
        pen.ellipse([a_-c_, b_-c_, a_+c_, b_+c_], fill=255)


SPINE = [(450, 2120), (445, 1800), (425, 1450), (415, 1120), (430, 820), (490, 560), (610, 400), (740, 380), (815, 460), (790, 560), (720, 585)]
SIZE = [350, 300, 250, 220, 205, 195, 175, 145, 105, 68, 40]
arm(d, SPINE, SIZE)
for pts, size in (([(560, 1560), (690, 1330), (800, 1230), (865, 1270), (850, 1335)], [150, 112, 84, 56, 32]),       # smaller waves that leave it, each with a round head
                  ([(340, 1330), (235, 1120), (180, 990), (215, 905), (275, 925)], [130, 92, 70, 52, 28])):
    arm(d, pts, size)
for x, y, s in ((330, 500, 74), (450, 330, 84), (610, 235, 78), (770, 225, 62), (890, 300, 50), (265, 660, 46), (232, 830, 34),     # lumps along its crest
                (925, 620, 30), (880, 740, 18), (960, 210, 24), (650, 90, 24), (480, 150, 30), (300, 300, 30), (190, 420, 18), (120, 760, 24), (70, 600, 13), (965, 1120, 24), (870, 1010, 15), (60, 1330, 17), (985, 440, 14), (800, 70, 13)):
    d.ellipse([x-s, y-s, x+s, y+s], fill=255)
im = round_off(im, 8)
shape = a(im)
inner = shrink(im, 15)
# flat bands: dark tongues that lick up from the root, a light crest that drips down into the middle tone
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
up = 1-yy/H
lick = np.abs(np.sin(xx*.0105+.9*np.sin(yy*.004)+.6))                                       # 0 in the gaps, 1 in the middle of a tongue
dark = smooth(up-(.10+.44*lick**1.5*(.55+.45*np.sin(xx*.0052+.4))), .004, -.004)
drip = np.abs(np.sin(xx*.0135+.7*np.sin(yy*.005)+2.1))
light = smooth(up-(.80-.20*drip**1.7*(.6+.4*np.sin(xx*.007+2))), -.004, .004)
c = np.broadcast_to(rgb(GREY["mid"]), (H, W, 3)).copy()
for where, tone in ((dark, GREY["dark"]), (light, GREY["light"])):
    c = c*(1-where[..., None])+rgb(tone)*where[..., None]
under = smooth(blur(ImageChops.offset(im, -46, -60), 5), .55, .45)                          # the lower right side of every lump is in the shade
c = np.where((under*(1-dark) > .5)[..., None], c*.80, c)
hi = blur(im, 26)                                                   # a rim of light along everything that looks to the upper left
gy, gx = np.gradient(hi)
rim = smooth((gx*.55+gy*.83)*26, .30, .34)
c = c*(1-rim[..., None])+rgb(GREY["gleam"])*rim[..., None]
c = rgb(LINE)*(1-inner[..., None])+c*inner[..., None]
jet = np.dstack([c, shape])
jet[..., 3] *= smooth(1-yy/H, 0, .05)
for name, pic in (("HugeJet", jet), ("HugeJetL", jet[:, ::-1])):
    save(pic[::-1], out/f"{name}.png", (256, 512))                   # a beam begins at the top of its picture

# Earth that pours: streams of different width that join and part. It repeats from top to bottom --------------------------------------------
W, H = 1024, 2048
x = np.linspace(0, 1, W)[None, :]
v = np.linspace(0, 1, H, endpoint=False)[:, None]
body, core = np.zeros((H, W), np.float32), np.zeros((H, W), np.float32)
rng = np.random.default_rng(3)
for at, wide, share in ((.50, .135, 1), (.29, .070, .8), (.70, .085, .9), (.13, .030, .5), (.87, .036, .55), (.40, .030, .6), (.61, .026, .5)):
    p1, p2, k1, k2 = rng.uniform(0, 6.28, 4)
    sway = .016*np.sin(2*math.pi*v+p1)+.010*np.sin(4*math.pi*v+p2)
    thick = wide*(1+.28*np.sin(4*math.pi*v+k1)+.22*np.sin(6*math.pi*v+k2))
    breaks = np.sin(2*math.pi*v*(2 if share > .7 else 3)+k1)+.6*np.sin(2*math.pi*v*5+k2)
    thick = thick*(1 if share == 1 else np.sqrt(smooth(breaks, -1.2+1.6*(1-share), 1.1+.5*(1-share))))
    far = np.abs(x-at-sway)/np.maximum(thick, 1e-4)
    body = np.maximum(body, smooth(far, 1, .96)*(thick > .004))
    core = np.maximum(core, smooth((x-at-sway)/np.maximum(thick, 1e-4)*-1, -.05, .05)*(far < .86))
grains = np.zeros((H, W), np.float32)
pen = blank(W, H)
dp = ImageDraw.Draw(pen)
for _ in range(150):
    gx_, gy_, s_ = rng.normal(.5, .24)*W, rng.uniform(0, H), rng.choice((7, 11, 17), p=(.5, .35, .15))
    for turn in (-H, 0, H):
        dp.ellipse([gx_-s_, gy_+turn-s_*1.7, gx_+s_, gy_+turn+s_*1.7], fill=255)
grains = a(pen)
m = np.maximum(body, grains)
big = np.concatenate([m[-200:], m, m[:200]])
inner = shrink(big, 9)[200:-200]
stripe = smooth(np.sin(x*92+1.4*np.sin(2*math.pi*v*2)+2*np.sin(x*17)), .72, .80)*smooth(np.sin(2*math.pi*v*3+x*21), -.2, .2)
c = np.where(core[..., None] > .5, rgb(GREY["light"]), rgb(GREY["mid"]))
c = c*(1-stripe[..., None])+rgb(GREY["dark"])*stripe[..., None]
c = rgb(LINE)*(1-inner[..., None])+c*inner[..., None]
save(np.dstack([c, m]), out/"HugePour.png", (256, 512))

# Four clods, with facets like a stone that somebody cut from paper ---------------------------------------------------------------------------
n, cells = 1024, []
rng = np.random.default_rng(9)
for k in range(4):
    im = blank(n, n)
    d = ImageDraw.Draw(im)
    count = (7, 6, 8, 5)[k]
    turn = np.sort((np.arange(count)+rng.uniform(-.28, .28, count))/count*math.tau)
    far = rng.uniform(270, 400, count)
    ring = [(n/2+math.cos(t)*f*(1.12 if k % 2 else 1), n/2+math.sin(t)*f*.9) for t, f in zip(turn, far)]
    d.polygon(ring, fill=255)
    m = a(round_off(im, 9))
    top = (n/2-70+rng.uniform(-30, 30), n/2-80+rng.uniform(-30, 30))
    c = np.zeros((n, n, 3)) + rgb(GREY["mid"])
    for i in range(count):                                           # each side of it gets one flat tone by where it looks
        p, q = ring[i], ring[(i+1) % count]
        mx, my = (p[0]+q[0])/2-n/2, (p[1]+q[1])/2-n/2
        look = -(mx*.55+my*.83)/max(1, math.hypot(mx, my))
        tone = GREY["gleam"] if look > .75 else GREY["light"] if look > .2 else GREY["mid"] if look > -.45 else GREY["dark"]
        face = blank(n, n)
        ImageDraw.Draw(face).polygon([top, (p[0]*1.2-n*.1, p[1]*1.2-n*.1), (q[0]*1.2-n*.1, q[1]*1.2-n*.1)], fill=255)
        f = a(face)[..., None]
        c = c*(1-f)+rgb(tone)*f
    edge = blank(n, n)
    de = ImageDraw.Draw(edge)
    for i in range(0, count, 2):
        de.line([top, ring[i]], fill=255, width=13)
    e = a(edge)[..., None]*.8
    c = c*(1-e)+rgb(LINE)*e
    inner = shrink(image(m), 24)[..., None]
    cells.append(np.dstack([rgb(LINE)*(1-inner)+c*inner, m]))
save(np.vstack([np.hstack(cells[:2]), np.hstack(cells[2:])]), out/"HugeClods.png", (512, 512))

# The torn hole: dark, with a ragged lip, and cracks that run out from it, longest to one side --------------------------------------------------
N = 2048
im, lip = blank(N, N), blank(N, N)
d, l = ImageDraw.Draw(im), ImageDraw.Draw(lip)
rng = np.random.default_rng(27)


def crack(px, py, ang, size, left):
    while left > 0 and size > 2.4:
        step = N*rng.uniform(.018, .05)
        qx, qy = px+step*math.cos(ang), py+step*math.sin(ang)
        nx, ny = -math.sin(ang)*size/2, math.cos(ang)*size/2
        d.polygon([(px+nx, py+ny), (px-nx, py-ny), (qx-nx*.84, qy-ny*.84), (qx+nx*.84, qy+ny*.84)], fill=255)
        l.line([(px+nx+4, py+ny+7), (qx+nx*.84+4, qy+ny*.84+7)], fill=255, width=max(4, int(size*.42)))
        if rng.random() < .34:
            crack(qx, qy, ang+rng.choice((-1, 1))*rng.uniform(.5, 1.1), size*.58, left*.5)
        px, py, ang, size, left = qx, qy, ang+rng.uniform(-.5, .5), size*.84, left-step


y, x = np.mgrid[0:N, 0:N]/(N-1)*2-1
far, turn = np.hypot(x, y), np.arctan2(y, x)
ragged = .47+.045*np.sin(turn*5+1)+.03*np.sin(turn*11+2)+.02*np.sin(turn*23)
for k in range(15):
    t = k/15*math.tau+rng.uniform(-.16, .16)
    r0 = N/2*.44
    crack(N/2+r0*math.cos(t), N/2+r0*math.sin(t), t, N*rng.uniform(.013, .027), N*rng.uniform(.10, .22)*(1+.45*max(0, math.cos(t-.6))))
hole = smooth(far-ragged, .006, -.006)
depth = smooth(far/ragged, .97, .70)                                  # lighter earth on its wall, dark in the middle
wall = smooth(np.sin(turn*46+3*np.sin(turn*7))+far*6-2.9, .2, .5)
dark = np.maximum(a(im), hole)
pale = a(lip)*(1-dark)
c = rgb("#241a20")*(1-pale[..., None])+rgb("#efe9de")*pale[..., None]
earth = rgb("#8e8480")*(1-.45*wall[..., None])
c = np.where((hole > .5)[..., None], earth*(1-depth[..., None])+rgb("#1b1319")*depth[..., None], c)
save(np.dstack([c, np.maximum(dark, pale*.8)]), out/"HugeHole.png", (1024, 1024))

# A low, wide cloud that rolls out over the floor: lumps with a flat foot, eaten from behind until only crescents are left ----------------------
n = 1024
rng = np.random.default_rng(41)
yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
lumps = [dict(x=rng.uniform(-1, 1), size=s*rng.uniform(.9, 1.1), late=rng.uniform(0, .18), eat=rng.uniform(.36, .66), turn=rng.uniform(-.9, .9)) for s in (205, 180, 165, 150, 125, 112, 88, 74, 62)]
for i, q in enumerate(lumps):
    q["x"] = (i*.618 % 1*2-1)*(.55 if i < 4 else .95)
FOOT = n*.74
cells = []
for frame in range(16):
    t = .08+.92*frame/15
    c, alpha = np.zeros((n, n, 3), np.float32), np.zeros((n, n), np.float32)
    for q in lumps:
        age = (t-q["late"]*.5)/(1-q["late"]*.5)
        if age < 0:
            continue
        go, grow = 1-(1-age)**2.4, .42+.70*(1-(1-age)**2.2)
        r = q["size"]*grow
        px, py = n/2+q["x"]*330*(.42+.68*go), FOOT-r*.62-95*age**1.6*(1-abs(q["x"])*.5)
        at = (slice(int(max(0, py-r-9)), int(min(n, py+r+9))), slice(int(max(0, px-r-9)), int(min(n, px+r+9))))
        gx, gy = xx[at], yy[at]
        if not gx.size:
            continue
        dist = np.hypot(gx-px, gy-py)
        bite = smooth(age, q["eat"], 1.03)
        ex, ey = px+math.sin(q["turn"])*r*1.1*(1.5-1.25*bite), py+r*1.1*(1.5-1.25*bite)
        eaten = r*1.06-np.hypot(gx-ex, gy-ey) if bite > 0 else np.full(gx.shape, -999., np.float32)
        inside = np.maximum(np.maximum(dist-r, eaten), (gy-FOOT-10*np.sin(gx*.02))*(1-.6*age))
        m = smooth(inside, 1.5, -1.5)
        line = smooth(inside, -17, -13)
        lit = np.hypot(gx-px+.30*r, gy-py+.44*r)/r
        tone = np.where(lit < .86, 1.0, np.where(lit < 1.2, .87, .74))
        tone = (tone*(1-line)+.30*line)[..., None]
        c[at] = c[at]*(1-m[..., None])+tone*m[..., None]
        alpha[at] = np.maximum(alpha[at], m)
    cells.append(np.dstack([c, alpha]))
save(np.vstack([np.hstack(cells[i:i+4]) for i in range(0, 16, 4)]), out/"HugeDust.png", (1024, 1024))
