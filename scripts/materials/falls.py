"""Water that moves: PlaceSurfaceFall.png for a waterfall, white threads that run down, and PlaceSurfaceRiver.png for the stream below it, long
ripples along its way with foam on a few of them. Both tile both ways.
    python scripts/materials/falls.py assets/.local/CapsuleRun/Foam"""
import sys
from pathlib import Path

import cv2
import numpy as np

N = 1024


def noise(fx, fy, seed):
    """Soft noise that tiles: fx and fy are the waves over the whole picture."""
    r = np.random.default_rng(seed)
    grid = r.uniform(0, 1, (fy, fx)).astype("f4")
    big = cv2.resize(np.tile(grid, (3, 3)), (3 * N, 3 * N), interpolation=cv2.INTER_CUBIC)
    return big[N:2 * N, N:2 * N]


def mix(fx, fy, seed, steps=3):
    return sum(noise(fx * 2 ** i, fy * 2 ** i, seed + i) / 2 ** i for i in range(steps)) / sum(1 / 2 ** i for i in range(steps))


def step(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def paint(deep, lit, white, foam):
    c = np.array(deep)[None, None] * (1 - lit[..., None]) + np.array((168, 222, 214))[None, None] * lit[..., None]
    return np.clip(c * (1 - foam[..., None]) + np.array(white)[None, None] * foam[..., None], 0, 255)


def save(path, rgb, alpha):
    cv2.imwrite(str(path), np.dstack([rgb[..., ::-1], alpha * 255]).astype("u1"))


out = Path(sys.argv[1])
threads, fine, breaks = mix(26, 3, 1), mix(70, 5, 11), mix(7, 6, 21)
foam = np.clip(step(.52, .68, threads * .62 + fine * .38) * (.45 + .75 * step(.3, .65, breaks)) + .5 * step(.66, .8, fine), 0, 1)
save(out / "PlaceSurfaceFall.png", paint((74, 160, 164), step(.3, .7, threads), (248, 255, 253), foam), .72 + .28 * foam)
long_, small, where = mix(5, 30, 31), mix(12, 64, 41), mix(4, 5, 51)
crest = 1 - np.clip(abs(long_ - .5) / .022, 0, 1)
foam = np.clip(crest * step(.42, .62, where) * .9 + step(.66, .76, small) * step(.5, .7, where) * .8, 0, 1)
save(out / "PlaceSurfaceRiver.png", paint((52, 140, 142), step(.35, .75, long_ * .6 + small * .4) * .55, (240, 252, 248), foam), np.full((N, N), 1.0))
