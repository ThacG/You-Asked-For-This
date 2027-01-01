"""Shows the haze without Studio, in the numbers of GlowController. Usage: python vfx/Glow/look.py OUT.png"""
import pathlib
import sys

import numpy as np
from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]/"scripts/vfx"))
import lens

HAZE = lens.film(HERE/"baked/Haze.png")


def haze(shot, now, at, size, color, share=1.0):
    at, size = np.array(at, float), np.maximum(np.array(size, float), 1)
    wide = min(13, max(2.4, size[0], size[2], size[1]*.7))
    c = lens.rgb(color)*.88+.12
    box = size*(1.2, .7, 1.2)/2
    e = lens.Emitter(HAZE, rate=.75*share, life=(4.5, 6), size=[(0, wide*1.4), (1, wide*2.1)], vary=.12, clear=[(0, 1), (.3, .5), (.65, .58), (1, 1)], color=c, at=lambda r: at+r.uniform(-1, 1, 3)*box, speed=(wide*.03, wide*.07),
                     fps=9, turn=(-12, 12), glow=.5, influence=0, z=-wide*.3, seed=int(at[0])+50)
    for p in e.alive(now+40):
        shot.sprite(**p)


def crystal(shot, at, size, color):
    x, y, z = at
    for dx, h, w in ((-.28, .6, .3), (0, 1, .34), (.3, .7, .28)):
        shot.box((x+dx*size[0], h*size[1]/2, z), (w*size[0]*.8, h*size[1], w*size[2]), lens.rgb(color)*1.3)


if __name__ == "__main__":
    cells = []
    for now, share, on in ((0, 1, False), (0, 1, True), (2.5, 1, True), (5, 1, True), (0, .5, True), (1, 1, True)):
        near = len(cells) == 5
        shot = lens.Shot((0, 5, 26) if not near else (-9, 5, 9), (0, 4, 0), sky=("#07070f", "#15182a"), ground="#55545c", light=.5)
        for at, size, color in (((-9, 4, -2), (7, 8, 7), "#9febff"), ((4, 4, -8), (6, 6.5, 5), "#b79cff"), ((8, 1, 4), (1.4, 1.4, 1.4), "#ff5fd2")):
            if size[0] > 2:
                crystal(shot, at, size, color)
            else:
                shot.box(at, size, color)
            if on:
                haze(shot, now, (at[0], size[1]/2, at[2]), size, color, share)
        shot.box((1, 2.5, 2), (2, 5, 1), "#e8c23a")
        cells.append(np.asarray(shot.picture().resize((640, 360), 3)))
        print("particles", shot.count, "pixels drawn over the screen", round(shot.pixels/shot.w/shot.h, 2))
    Image.fromarray(np.vstack([np.hstack(cells[:3]), np.hstack(cells[3:])])).save(sys.argv[1])
