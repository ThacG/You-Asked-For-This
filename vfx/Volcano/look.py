"""Shows the column of ash and a vent without Studio, in the numbers of LavaController and Fx.Vent. Usage: python vfx/Volcano/look.py OUT.png"""
import pathlib
import sys

import numpy as np
from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]/"scripts/vfx"))
import lens

ASH, BILLOW, PUFF = lens.film(HERE/"baked/Ash.png"), lens.film(HERE.parent/"Tornado/baked/Billow.png"), lens.film(HERE.parent/"Tornado/baked/Puff.png")


def column(shot, now, at, few=False):
    def spot(r):
        return (at[0]+r.uniform(-17, 17), at[1]+4, at[2]+r.uniform(-17, 17))

    def way(r):
        return (r.uniform(-.1, .1), 1, r.uniform(-.1, .1))
    rate = .8 if few else 1.5
    for e in (lens.Emitter(BILLOW, rate=rate, life=(13, 16), size=[(0, 36), (.35, 68), (1, 122)], vary=.14, clear=[(0, 1), (.14, .1), (.6, .16), (1, 1)], color="#5b4c55", color2="#a58fb0", at=spot, way=way,
                           speed=(11, 15), pull=(.7, .1, 0), fps=8, turn=(-20, 20), influence=.45, seed=3),
              lens.Emitter(ASH, rate=rate*.8, life=(6, 7.5), size=[(0, 34), (1, 78)], vary=.14, clear=[(0, 1), (.12, .05), (.5, .25), (1, 1)], at=spot, way=way, speed=(9, 12), pull=(.5, 0, 0), fps=9, turn=(-12, 12),
                           influence=.1, z=8, seed=5)):
        for p in e.alive(now+40):
            shot.sprite(**p)


def vent(shot, now, at, blow):
    bursts = [(blow-1.5+i*.25, 1) for i in range(5)]+[(blow-.25, 3), (blow, 3)]
    for t, n in bursts:
        big = 3 if t > blow-.3 else 1.2
        e = lens.Emitter(PUFF, rate=1, bursts=[(t, n)], life=(.8, 1.1), size=[(0, 1.2*big), (.4, 2.6*big), (1, 3.6*big)], vary=.15, clear=[(0, .3), (.1, .1), (.5, .35), (1, 1)], color="#ffffff", at=lambda r: at,
                         way=lambda r: (r.uniform(-.12, .12), 1, r.uniform(-.12, .12)), speed=(6*big, 9*big), drag=2.2, turn=(-20, 20), influence=.5, seed=int(t*100) % 991)
        for p in e.alive(now):
            shot.sprite(**p)


def scene(eye, look):
    shot = lens.Shot(eye, look, sky=("#7a4a86", "#f09a6a"), ground="#4a4650", light=.8, tint=(1, .92, .92))
    shot.box((0, .3, -375), (420, .6, 110), "#ff6a12")
    for x, h in ((-150, 26), (-110, 34), (120, 30), (160, 42)):
        shot.box((x, h/2, -330), (30, h, 24), "#3a3640")
    shot.box((70, 17, -280), (6, 34, 6), "#7a5434")
    shot.box((-9, 2.5, -24), (2, 5, 1), "#e8c23a")
    return shot


if __name__ == "__main__":
    cells = []
    for i, (eye, look, few) in enumerate([((0, 8, 20), (0, 50, -375), False), ((-60, 10, -230), (0, 50, -375), False), ((0, 8, 20), (0, 50, -375), True)]):
        shot = scene(eye, look)
        column(shot, i*3.1, (0, 0, -375), few)
        cells.append(np.asarray(shot.picture().resize((640, 360), 3)))
        print(eye, "particles", shot.count, "pixels drawn over the screen", round(shot.pixels/shot.w/shot.h, 1))
    low = []
    for t in (1.0, 2.0, 2.45):
        shot = scene((-14, 6, 0), (0, 6, -24))
        vent(shot, t, (0, .5, -24), 2)
        low.append(np.asarray(shot.picture().resize((640, 360), 3)))
    Image.fromarray(np.vstack([np.hstack(cells), np.hstack(low)])).save(sys.argv[1])
