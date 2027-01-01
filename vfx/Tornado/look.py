"""Shows the tornado without Studio, in the numbers of StormController. Usage: python vfx/Tornado/look.py OUT.png [model folder]"""
import math
import pathlib
import sys

import numpy as np

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]/"scripts/vfx"))
import lens

BILLOW, PUFF = lens.film(HERE/"baked/Billow.png"), lens.film(HERE/"baked/Puff.png")
MODELS = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else None
HIGH, BASE, TOP, RINGS = 75, 12, 42, 9
LOW, MIDDLE, UP = (lens.rgb(c) for c in ("#E8BE8A", "#C4AC98", "#8E94A0"))  # DUST in StormController
GRAY = ["#6f7f92", "#8ea0b2", "#56657a", "#b9c6d2"]


def wide(share):
    return BASE+(TOP-BASE)*share**1.35


def storm(shot, now, at=(0, 0, 0), few=False, near=False):
    inside = max(0, min(1, 1-(math.hypot(shot.eye[0]-at[0], shot.eye[2]-at[2])-BASE)/22)) if not near else 0
    at, rings = np.array(at, float), 6 if few else RINGS
    tall = HIGH/rings
    for i in range(1, rings+1):
        share = (i-.5)/rings
        w = wide(share)*(1.12 if i % 2 == 0 else 1)
        spin = now*5*(1.6-share)*.5
        mid = at+(math.sin(now*.8+share*2.6)*share*HIGH*.055, HIGH*share, math.cos(now*.6+share*2)*share*HIGH*.055)
        if MODELS:
            name = "Body" if share < .3 else "Mid" if share < .75 else "Top"
            a = np.load(MODELS/f"Tornado_{name}.npz")["Body"][:, :3]
            p = a/np.ptp(a, axis=0)*(w, tall*1.7, w)
            c, s = math.cos(spin), math.sin(spin)
            p = np.stack([p[:, 0]*c+p[:, 2]*s, p[:, 1], -p[:, 0]*s+p[:, 2]*c], 1)+mid
            t = p.reshape(-1, 3, 3)
            shot.faces(t, [GRAY[k//9 % 4] for k in range(len(t))], .32+.55*inside)
        r0 = np.random.default_rng(i)
        color = LOW*(1-share*2)+MIDDLE*share*2 if share < .5 else MIDDLE*(2-share*2)+UP*(share*2-1)

        def ring(r, w=w):
            a = r.uniform(0, 2*math.pi)
            k = r.uniform(.36, .5)
            return (math.sin(a)*w*k, tall*.5, math.cos(a)*w*k)

        def orbit(p, now, spin=spin, mid=mid):
            c, s = math.cos(spin), math.sin(spin)
            return np.array((p[0]*c+p[2]*s, p[1], -p[0]*s+p[2]*c))+mid
        life = 4
        e = lens.Emitter(BILLOW, rate=(5 if few else 7)/life, life=(life*.85, life), size=w*.60+tall*.95, squash=-.3, vary=.15, clear=[(0, 1), (.2, .08+.6*inside), (.8, .08+.6*inside), (1, 1)], color=color,
                         at=ring, locked=orbit, fps=14, turn=(2, 22), influence=.75, seed=i*7)
        for p in e.alive(now+20):
            shot.sprite(**p)

    def rim(r):
        a = r.uniform(0, 2*math.pi)
        k = r.uniform(.36, 1.2)
        return (at[0]+math.sin(a)*k*BASE, 2, at[2]+math.cos(a)*k*BASE)

    def out(r):
        a = r.uniform(0, 2*math.pi)
        b = r.uniform(.05, 1)
        return (math.sin(a)*math.sqrt(1-b*b*.5), b*.5, math.cos(a)*math.sqrt(1-b*b*.5))
    skirt = lens.Emitter(PUFF, rate=5 if few else 11, life=(1.7, 2.4), size=[(0, 9), (.3, 17), (1, 24)], vary=.2, clear=[(0, .6), (.08, .1), (.6, .25), (1, 1)], color=LOW, at=rim, way=out,
                         speed=(7, 18), drag=1.6, turn=(-16, 16), influence=.75, seed=99)
    for p in skirt.alive(now+20):
        shot.sprite(**p)


def scene(eye, look, now, **k):
    shot = lens.Shot(eye, look, sky=("#2c3a3c", "#7d8a80"), ground="#a58a58", light=.82, tint=(1, .98, .95), **k)
    shot.box((-45, 7, 6), (20, 14, 16), "#9c3226")
    for x in range(-70, 70, 9):
        shot.box((x, 1.6, 34), (.8, 3.2, .8), "#6b4a2c")
    shot.box((-22, 2.5, 40), (2, 5, 1), "#e8c23a")
    return shot


if __name__ == "__main__":
    from PIL import Image
    views = [((0, 5, 130), (0, 36, 0), {}), ((0, 5, 260), (0, 36, 0), {}), ((12, 5, 34), (0, 20, 0), {}), ((2, 5, 2), (0, 9, -30), {}), ((0, 5, 130), (0, 36, 0), dict(few=True)), ((90, 40, 130), (0, 30, 0), {})]
    cells = []
    for i, (eye, look, how) in enumerate(views):
        shot = scene(eye, look, i*.7)
        storm(shot, i*.7, **how)
        pic = shot.picture()
        print(eye, "particles", shot.count, "pixels drawn over the screen", round(shot.pixels/shot.w/shot.h, 1))
        cells.append(np.asarray(pic.resize((640, 360), 3)))
        if i == 0:
            pic.save(str(sys.argv[1]).replace('.png', '_big.png'))
    Image.fromarray(np.vstack([np.hstack(cells[:3]), np.hstack(cells[3:])])).save(sys.argv[1])
