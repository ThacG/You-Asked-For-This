"""Shows the steam of the capsule without Studio, in the numbers of Cinematic.luau and Fx.Doors. Usage: python vfx/CapsuleSteam/look.py OUT.png"""
import math
import pathlib
import sys

import numpy as np
from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]/"scripts/vfx"))
import lens

BLAST, PUFF = lens.film(HERE/"baked/Blast.png"), lens.film(HERE.parent/"Tornado/baked/Puff.png")
FADING = [(0, .1), (.5, .35), (1, 1)]


def jet(shot, now, born, pictures, at, way, count, size, life, speed, color, spread=6, up=0, clear=FADING, influence=0, drag=2.8, half=False):
    way = np.array(way, float)/np.linalg.norm(way)
    s = math.radians(spread)
    e = lens.Emitter(pictures, rate=1, bursts=[(born, math.ceil(count/2) if half else count)], life=life, size=size, vary=.2, clear=clear, color=color, at=lambda r: at, way=lambda r: way+r.uniform(-s, s, 3)*(1, .2, 1),
                     speed=speed, drag=drag, pull=(0, up, 0), turn=(-16, 16), influence=influence, seed=int(abs(at[0]*31+at[2]*17+born*100)) % 9999)
    for p in e.alive(now):
        shot.sprite(**p)


def ring(shot, now, born, pictures, middle, ways, each, out, half=False, side=0, **k):
    for i in range(1, ways+1):
        a = (i+.25*math.sin(i*7))/ways*math.pi*2+side
        way = (-math.sin(a), 0, -math.cos(a))
        jet(shot, now, born, pictures, np.array(middle)+np.array(way)*out, way, each, half=half, **k)


def capsule(shot, at):
    x, y, z = at
    shot.box((x, y+2, z), (15, 3, 13), "#3a4048")
    shot.box((x, y+8, z), (14, 9, 12), "#efe6d2")
    shot.box((x, y+14, z), (10, 3, 8), "#cfc6b4")
    shot.box((x, y+8, z+6.1), (6, 8, .4), "#65f5be")


def launch(t, half=False):
    up = max(0, t-2.75)/1.1
    high = 270*up**2.3
    shot = lens.Shot((25-5*(t-2.2), 4+3*up, 41-4*(t-2.2)), (0, 11+high*.96, 0), sky=("#141a3a", "#2c3560"), ground="#3a3d6a", light=.7)
    capsule(shot, (0, 2+high, 0))
    ring(shot, t, 2.26, PUFF, (0, 2, 2), 2, 5, 6, half, side=math.pi/2, size=[(0, 3), (1, 9)], life=(.6, 1), speed=(10, 30), color="#f2e4dc", spread=5)
    ring(shot, t, 2.45, BLAST, (0, 4, 0), 13, 2, 5, half, size=[(0, 9), (1, 23)], life=(1.2, 1.8), speed=(26, 54), color="#ffffff", spread=12)
    ring(shot, t, 2.45, BLAST, (0, 4, 0), 6, 2, 3, half, size=[(0, 9), (1, 19)], life=(.9, 1.4), speed=(12, 24), color="#ffffff", spread=20)
    return shot


def landing(t):
    left = min(1, max(0, (9.15-t)/1.45))
    u = (t-7.7)/2.2
    shot = lens.Shot((-25+5*u, 2.4+1.2*u, 7.5-4*u), (1, 13+13*left, -40), sky=("#0c0a22", "#241a44"), ground="#7a5c9a", light=.7)
    capsule(shot, (4-10*left, .3+96*left**1.9, -27))
    ring(shot, t, 8.7, PUFF, (3, 2, -27), 9, 2, 4, size=[(0, 5), (1, 12)], life=(.8, 1.3), speed=(22, 30), color="#cdbbe6", spread=12)
    ring(shot, t, 9.15, PUFF, (4, 2.6, -27), 15, 2, 7, size=[(0, 7), (1, 16)], life=(1.2, 1.9), speed=(44, 56), color="#ddcfef", spread=9)
    return shot


def doors(t):
    shot = lens.Shot((10, 6, 22), (0, 5, 0), sky=("#20202c", "#40404c"), ground="#6a6660", light=.8)
    shot.box((0, 5.5, -3), (20, 12, 5), "#efe6d2")
    shot.box((0, 4.5, -.3), (9, 9, .6), "#ffcf7a")
    shot.box((7, 2.5, 6), (2, 5, 1), "#e8c23a")
    for i, (x, y, w) in enumerate(((-1, 3.1, 5), (1, 3.8, 4.4), (1, .8, 3.6), (-1, .6, 3.2))):
        jet(shot, t, i*.08, PUFF, (x*4.6, y, .6), (x*2, .8, 4.4), 3, [(0, w*.45), (.3, w*1.3), (1, w*2)], (1.2, 1.5), (5, 18), "#f1f4f4", spread=8, up=3, clear=[(0, .15), (.5, .3), (1, 1)], influence=.4, drag=2.6)
    return shot


if __name__ == "__main__":
    cells = []
    for name, shot in (("launch 2.40", launch(2.4)), ("launch 2.65", launch(2.65)), ("launch 2.95", launch(2.95)), ("launch 2.95, less movement", launch(2.95, True)), ("landing 9.00", landing(9.0)), ("landing 9.35", landing(9.35)), ("landing 9.80", landing(9.8)), ("doors 0.3", doors(.3)), ("doors 0.8", doors(.8))):
        cells.append(np.asarray(shot.picture().resize((640, 360), 3)))
        print(name, "particles", shot.count, "pixels drawn over the screen", round(shot.pixels/shot.w/shot.h, 2))
    Image.fromarray(np.vstack([np.hstack(cells[i:i+3]) for i in (0, 3, 6)])).save(sys.argv[1])
