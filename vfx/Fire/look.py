"""Shows the fire without Studio, in the numbers of Props.luau, PlaceController and CurseController. Usage: python vfx/Fire/look.py OUT.png"""
import pathlib
import sys

import numpy as np
from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]/"scripts/vfx"))
import lens

FIRE, BREATH, PUFF = lens.film(HERE/"baked/Fire.png"), lens.film(HERE/"baked/Breath.png"), lens.film(HERE.parent/"Tornado/baked/Puff.png")
SEEN = [(0, 1), (.15, 0), (.7, .1), (1, 1)]


def draw(shot, e, now):
    for p in e.alive(now):
        shot.sprite(**p)


def flames(shot, now, at, size, rate, life, speed=.1, z=0, seed=1, wide=0):
    s = size*1.15
    draw(shot, lens.Emitter(FIRE, rate=rate, life=life, size=[(0, s*.7), (.3, s), (1, s*.6)], vary=.12, clear=SEEN, at=lambda r: at+np.array((r.uniform(-wide, wide), 0, 0)), speed=(speed, speed), fps=28, glow=.15, influence=0, bright=1.3, z=z, seed=seed), now+30)


def campfire(shot, now, at):
    at = np.array(at, float)
    bed = at+(0, 3.5, 0)
    flames(shot, now, bed, 7.6, 1.8, (1.6, 2.2), wide=.75)
    flames(shot, now, bed, 4.8, 1.2, (1.6, 2.2), z=.8, seed=2, wide=.75)
    draw(shot, lens.Emitter(PUFF, rate=1.6, life=(2.8, 3.8), size=[(0, 3), (1, 9)], clear=[(0, 1), (.25, .68), (1, 1)], color="#77727c", at=lambda r: bed, way=lambda r: (r.uniform(-.1, .1), 1, 0), speed=(4, 6), turn=(-20, 20), influence=.6), now+30)


def breath(shot, t, start, way, reach=44, wide=6.8, few=False):
    """t: seconds since the strike landed. The mouth is where CurseController puts it."""
    way, speed = np.array(way, float), 44
    mouth = np.array(start)+way*4.5+(0, 5, 0)
    goal = np.array(start)+way*reach+(0, 2.8, 0)
    go = (goal-mouth)/np.linalg.norm(goal-mouth)
    flies = (reach-4.5)/speed*1.12
    rate = 17 if few else 34
    bursts = [(4.5/speed+i/rate, 1) for i in range(int((.6-4.5/speed)*rate)+1)]
    s = wide*1.5
    draw(shot, lens.Emitter(BREATH, rate=1, bursts=bursts, life=(flies, flies*1.05), size=[(0, s*.36), (.3, s*.72), (1, s)], vary=.1, clear=[(0, .1), (.85, 0), (1, 1)], at=lambda r: mouth,
                            way=lambda r: go+r.uniform(-.05, .05, 3), speed=(speed*.97, speed), turn=(-180, 180), spin=(-50, 50), glow=.15, influence=0, bright=1.3, seed=5), t)


if __name__ == "__main__":
    night = dict(sky=("#0d1428", "#26324a"), ground="#5a4a38", light=.45)
    cells = []

    def keep(name, shot):
        cells.append(np.asarray(shot.picture().resize((640, 360), 3)))
        print(name, "particles", shot.count, "pixels drawn over the screen", round(shot.pixels/shot.w/shot.h, 2))
    for now in (0, .7):
        shot = lens.Shot((0, 6, 20), (0, 4, 0), **night)
        for i in range(8):
            a = i*.785
            shot.box((2.6*np.cos(a), .5, 2.6*np.sin(a)), (1.5, 1, 1.5), "#6a6a70")
        shot.box((0, .8, 0), (3.4, .7, .8), "#6a4426")
        shot.box((7, 2.5, 0), (2, 5, 1), "#e8c23a")
        campfire(shot, now, (0, 0, 0))
        keep("campfire", shot)
    shot = lens.Shot((0, 6, 14), (0, 7, 0), **night)
    shot.box((0, 8, -2), (30, 16, 1), "#4a464e")
    for x, size in ((-6, 1.9), (0, 3.4), (6, 2.4)):
        shot.box((x, 6, -.8), (.5, 2, .5), "#3a2a20")
        flames(shot, x+7, (x, 7+size*.36, -.8), size, 2, (1.6, 2.2), seed=int(x+9))
    keep("torches", shot)
    for t, eye, look in ((.25, (26, 7, 34), (20, 3, 0)), (.55, (26, 7, 34), (20, 3, 0)), (.9, (26, 7, 34), (20, 3, 0)), (.3, (40, 5, 6), (0, 4, 0)), (.55, (40, 5, 6), (0, 4, 0)), (.55, (26, 7, 34), (20, 3, 0))):
        shot = lens.Shot(eye, look, sky=("#17141c", "#2c2830"), ground="#56505a", light=.6)
        shot.box((0, 3, 0), (6, 5, 4), "#3f9a4a")
        shot.box((3.6, 5.6, 0), (3, 2, 2.4), "#3f9a4a")
        shot.box((1+44*min(1, t), 2.5, -4), (1, 5, 2), "#e8c23a")
        breath(shot, t, (0, 0, 0), (1, 0, 0), few=len(cells) == 8)
        keep(f"breath {t}", shot)
    Image.fromarray(np.vstack([np.hstack(cells[i:i+3]) for i in (0, 3, 6)])).save(sys.argv[1])
