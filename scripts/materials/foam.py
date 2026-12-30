"""Foam for the edge of the sea, thick at the front of the wave and lacy behind it.
    python scripts/materials/foam.py assets/.local/CapsuleRun/Foam
FxFoam.png is the band on the wet sand and tiles along its length. FxSurf.png is the breakers on the water and tiles both ways."""
import struct
import sys
import zlib

import numpy as np

W, H = 512, 128
rnd = np.random.default_rng(5)


def cells(count, seed):
    """Distance to the nearest and second nearest of some points, tiling along x. The thin walls between the cells look like bubbles."""
    r = np.random.default_rng(seed)
    pts = np.stack([r.uniform(0, W, count), r.uniform(-20, H + 20, count)], 1)
    pts = np.concatenate([pts, pts + [W, 0], pts - [W, 0]])
    y, x = np.mgrid[0:H, 0:W]
    d = np.sqrt((x[..., None] - pts[:, 0]) ** 2 + ((y[..., None] - pts[:, 1]) * 1.25) ** 2)
    d.partition(1, axis=-1)
    return d[..., 0], d[..., 1]


def wave(parts, seed):
    r = np.random.default_rng(seed)
    x = np.arange(W) / W * 2 * np.pi
    return sum(r.uniform(.4, 1) / k * np.sin(k * x + r.uniform(0, 6.28)) for k in range(1, parts))


lace = np.zeros((H, W))
for count, seed, wide, strong in ((70, 1, 5.5, 1.0), (210, 2, 3.2, .8)):
    a, b = cells(count, seed)
    lace = np.maximum(lace, np.clip(1 - (b - a) / wide, 0, 1) * strong)
y = np.arange(H)[:, None]
front = 16 + 6 * wave(9, 3)[None, :]          # where the wave ends on the sand
crest = np.clip((y - front) / 5, 0, 1)         # a crisp edge
body = np.exp(-np.clip(y - front, 0, None) / 13)  # thick right behind it
trail = np.clip(1 - (y - front) / (72 + 14 * wave(6, 4)[None, :]), 0, 1) ** .8
alpha = crest * np.clip(body * 1.25 + lace * trail * .95, 0, 1)
rgba = np.zeros((H, W, 4), np.uint8)
rgba[..., :3] = (250, 255, 255)
rgba[..., 3] = (alpha * 255).astype(np.uint8)


def png(path, pixels):
    pixels = np.ascontiguousarray(pixels)
    h, w, n = pixels.shape
    raw = b"".join(b"\0" + row.tobytes() for row in pixels)
    chunk = lambda name, data: struct.pack(">I", len(data)) + name + data + struct.pack(">I", zlib.crc32(name + data))
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6 if n == 4 else 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def surf(size=512, wide=62, long=120):
    """Two broken lines of foam in a tile of wide by long studs. Left is out at sea, right is the land."""
    r = np.random.default_rng(11)
    y, x = np.mgrid[0:size, 0:size]
    sx, sy = wide / size, long / size  # studs per pixel
    lines = np.zeros((size, size))
    for count, seed, thick, strong in ((700, 21, .5, 1.0), (1900, 22, .3, .75)):
        q = np.random.default_rng(seed)
        pts = np.stack([q.uniform(0, size, count), q.uniform(0, size, count)], 1)
        near = np.full((size, size, 2), 1e9)
        for dx in (-size, 0, size):  # in small steps, all points at once need too much memory
            for dy in (-size, 0, size):
                for px, py in pts + [dx, dy]:
                    if -60 < px < size + 60 and -60 < py < size + 60:
                        d = np.hypot((x - px) * sx, (y - py) * sy)
                        near[..., 1] = np.where(d < near[..., 0], near[..., 0], np.minimum(near[..., 1], d))
                        near[..., 0] = np.minimum(near[..., 0], d)
        lines = np.maximum(lines, np.clip(1 - (near[..., 1] - near[..., 0]) / thick, 0, 1) * strong)
    v = np.arange(size) / size * 2 * np.pi
    bend = lambda parts, q: sum(q.uniform(.4, 1) / k * np.sin(k * v + q.uniform(0, 6.28)) for k in range(1, parts))
    out = np.zeros((size, size))
    for start, power, seed in ((22, 1.0, 31), (52, .75, 32)):
        q = np.random.default_rng(seed)
        front = start + 2.6 * bend(7, q)[:, None]
        force = np.clip(.62 + .75 * bend(6, q)[:, None], 0, 1) * power  # where the line is torn
        behind = (front - x * sx) % wide
        edge = np.clip(behind / .35, 0, 1)
        fade = np.exp(-(behind / 2.4) ** 1.5) * 1.15 + lines * np.clip(1 - behind / (7 + 9 * force), 0, 1) ** .8
        out = np.maximum(out, edge * np.clip(fade, 0, 1) * force)
    rgba = np.full((size, size, 4), 255, np.uint8)
    rgba[..., 3] = (out * 255).astype(np.uint8)
    return rgba


def shown(pixels):  # the same on water, to look at
    share = pixels[..., 3:] / 255
    return (pixels[..., :3] * share + np.array([40, 160, 190]) * (1 - share)).astype(np.uint8)


if __name__ == "__main__":
    home = sys.argv[1]
    waves = surf()
    png(home + "/FxFoam.png", rgba.transpose(1, 0, 2))  # a Beam runs from the bottom of a picture to its top
    png(home + "/FxSurf.png", waves)
    png(home + "/Look.png", np.tile(shown(waves), (1, 2, 1)))
