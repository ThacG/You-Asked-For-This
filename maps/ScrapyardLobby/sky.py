"""Paint the stylised sunset skybox: one side face used four times, one top and one bottom.

Every side is the same image and mirrors at its edges, so the seams match without knowing
which way Studio turns each face. Run with any Python that has numpy and Pillow.
    python sky.py <output folder>
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image

SIZE = 512
STOPS = [(-90, "4A3566"), (-6, "8A4A78"), (0, "FFC27A"), (7, "FF9E6B"), (17, "F47C82"), (32, "B860A0"), (55, "6B4A9E"), (90, "43358A")]


def ramp(elevation):
    xs = [s[0] for s in STOPS]
    rgb = np.array([[int(s[1][i:i + 2], 16) for i in (0, 2, 4)] for s in STOPS], float)
    return np.stack([np.interp(elevation, xs, rgb[:, c]) for c in range(3)], -1)


def side():
    a = (np.arange(SIZE * 2) + .5) / (SIZE * 2) * 2 - 1
    x, y = np.meshgrid(a, -a)
    azimuth = np.degrees(np.arctan(np.abs(x)))                    # 0 centre, 45 at both edges
    elevation = np.degrees(np.arctan(y / np.sqrt(1 + x * x)))
    img = ramp(elevation)
    # Flat-bottomed cartoon cloud banks: (azimuth, base elevation, half width, height)
    for at, base, wide, tall, tint, alpha in ((0, 13, 17, 5, "FFD9A8", .75), (45, 19, 15, 6, "FFB9A6", .6), (24, 27, 10, 3.2, "E79BC4", .5), (45, 7, 11, 2.6, "FFE3B0", .7)):
        u = (azimuth - at) / wide
        bumps = np.sqrt(np.clip(1 - u * u, 0, 1)) * (.62 + .38 * np.abs(np.cos(u * 5.2)))
        v = elevation - base
        mask = np.clip((bumps * tall - v) / .5, 0, 1) * np.clip((v + .4) / .5, 0, 1) * (bumps > 0)
        colour = np.array([int(tint[i:i + 2], 16) for i in (0, 2, 4)], float)
        fade = (alpha * (.45 + .55 * np.clip(v / tall, 0, 1)) * mask)[..., None]
        img = img * (1 - fade) + colour * fade
    return img


def cap(sign):
    a = (np.arange(SIZE * 2) + .5) / (SIZE * 2) * 2 - 1
    x, y = np.meshgrid(a, a)
    return ramp(sign * np.degrees(np.arctan(1 / np.sqrt(np.maximum(x * x + y * y, 1e-9)))))


def save(img, path):
    img = img + (np.random.default_rng(4).random(img.shape) - .5) * 1.5   # hides banding
    Image.fromarray(np.clip(img, 0, 255).astype("uint8")).resize((SIZE, SIZE), Image.LANCZOS).save(path)


out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
save(side(), out / "SkySide.png"); save(cap(1), out / "SkyUp.png"); save(cap(-1), out / "SkyDown.png")
print("sky painted in", out)
