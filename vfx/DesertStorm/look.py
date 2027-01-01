"""Shows the wall and the banks of the sandstorm without Studio, in the numbers of SandController. Usage: python vfx/DesertStorm/look.py OUT.png"""
import pathlib
import sys

import numpy as np
from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]/"scripts/vfx"))
import lens

BILLOW = lens.film(HERE.parent/"Tornado/baked/Billow.png")
OCHRE = "#dda868"


def storm(shot, since, much=1.0):
    eye, wind = shot.eye, np.array((1.0, 0, 0))
    if -4 <= since < 1.6:
        away = 46*2.6*min(1, max(-.4, -since/4))
        foot = eye-wind*away
        clear = 1-min(1, .4+abs(away)/34)
        e = lens.Emitter(BILLOW, rate=1, bursts=[(-4, max(14, int(26*much)))], life=(6, 6), size=44, vary=.2, clear=[(0, 1), (.16, .06), (.8, .12), (1, 1)], color=OCHRE,
                         at=lambda r: (r.uniform(-6, 6), r.uniform(-11, 11), r.uniform(-85, 85)), locked=lambda p, now: p+np.array((foot[0], 19, foot[2])), fps=12, turn=(-14, 14), influence=.35, squash=-.15, seed=4)
        for p in e.alive(since):
            p["clear"] = 1-(1-p["clear"])*(1-clear)
            shot.sprite(**p)
    build, full = min(1, max(0, (since+6)/6)), 1 if since >= 0 else 0
    rate = (2.2*build*build*(0 if full else 1)+8*full)*much
    if rate > .1:
        e = lens.Emitter(BILLOW, rate=rate, life=(2.4, 3.4), size=[(0, 16), (1, 31)], vary=.2, clear=[(0, 1), (.25, .5), (.7, .62), (1, 1)], color=OCHRE, way=lambda r: (1, r.uniform(-.03, .03), r.uniform(-.06, .06)), speed=(26, 38),
                         at=lambda r: eye+(-46, 6+r.uniform(-10, 10), r.uniform(-48, 48)), fps=12, turn=(-14, 14), influence=.35, seed=8)
        for p in e.alive(since+20):
            shot.sprite(**p)


if __name__ == "__main__":
    cells = []
    for since, look, much in ((-3, (-80, 12, -50), 1), (-1.2, (-80, 14, -50), 1), (.1, (-80, 12, -50), 1), (1, (-80, 12, -50), 1), (5, (-30, 6, -80), 1), (-1.5, (-80, 12, -50), .5)):
        shot = lens.Shot((0, 5, 0), look, sky=("#4d3a78", "#e0a07c"), ground="#c9804a", light=.85, tint=(1, .93, .86))
        shot.box((-30, 5, -34), (9, 8, 7), "#8a5a34")
        shot.box((-30, 11, -34), (11, 1, 9), "#b03a30")
        shot.box((-26, 7, -30), (1, 1.5, 1), "#ffe070")
        shot.box((-18, 2.5, -8), (1, 5, 2), "#e8c23a")
        storm(shot, since, much)
        cells.append(np.asarray(shot.picture().resize((640, 360), 3)))
        print(since, "particles", shot.count, "pixels drawn over the screen", round(shot.pixels/shot.w/shot.h, 1))
    Image.fromarray(np.vstack([np.hstack(cells[:3]), np.hstack(cells[3:])])).save(sys.argv[1])
