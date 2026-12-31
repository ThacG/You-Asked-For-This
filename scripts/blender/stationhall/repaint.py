"""Paints the planet's own sheet without steps, after the bake: python scripts/blender/stationhall/repaint.py. Light and stripes come from the place on the ball."""
import json
from pathlib import Path

import cv2
import numpy as np

HOME = Path(__file__).resolve().parents[3] / "assets/.local/CapsuleRun/StationHall/baked"
R, TILT = 12.0, np.radians(17)
LIGHT = np.array([-.55, .56, .62])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


def rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)


STRIPES = np.array([rgb(h) for h in "D9706E F08A74 E67C70 FFA57F F7937A FFB993 F08672 FF9F80 E87A72 FFB08A FFC79E F59078 FFB48E FFD0A8 F79C82".split()])
DARK, WARMTH = rgb("35247A"), rgb("FFE9C6")


def ball(x, y):
    nx, ny = x / R, y / R
    nz = np.sqrt(np.maximum(0, 1 - nx ** 2 - ny ** 2))
    up = -nx * np.sin(TILT) + ny * np.cos(TILT)
    side = nx * np.cos(TILT) + ny * np.sin(TILT)
    lane = (up * .5 + .5) * 14 + .22 * np.sin(side * 7 + up * 9) + .1 * np.sin(side * 19 - up * 23)
    lane = np.clip(lane, 0, 13.999)
    low = lane.astype(int)
    t = np.clip((lane - low - .35) / .3, 0, 1)[:, None]
    base = STRIPES[low] * (1 - t) + STRIPES[low + 1] * t
    lit = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
    shade = np.clip((lit + .28) / .95, 0, 1)[:, None]
    shade = shade * shade * (3 - 2 * shade)
    colour = DARK * (1 - shade) + base * shade
    glow = np.clip((lit - .72) / .28, 0, 1)[:, None] ** 2 * .45
    rim = (1 - nz)[:, None] ** 4 * .35 * shade
    return colour * (1 - glow - rim) + WARMTH * glow + rgb("FFC0D8") * rim


def ring(x, y):
    a = x * np.cos(TILT) + y * np.sin(TILT)
    b = (-x * np.sin(TILT) + y * np.cos(TILT)) / .2
    r = np.hypot(a, b)
    t = np.clip((r - 14.2) / 5.1, 0, 1)
    wave = .5 + .5 * np.sin(t * 30) * np.cos(t * 13)
    colour = rgb("C878B4") * (1 - wave[:, None]) + rgb("FFD3BE") * wave[:, None]
    dim = np.clip((a + 26) / 44, 0, 1)[:, None] * .45
    return colour * (1 - dim) + rgb("6A3F9E") * dim


row = json.loads((HOME / "models/RingPlanet.json").read_text())
data = np.load(HOME / "models/RingPlanet.npz")["Body"].reshape(-1, 3, 11)
path = HOME / f"textures/{row['sheet']}_color.png"
picture = cv2.imread(str(path))
high, wide = picture.shape[:2]
depth = data[:, :, 2]
flat = np.ptp(depth, axis=1) < 1e-4
order = np.argsort(~flat)
for grow in (2.2, .02):  # first the borders, then every face exactly
    for i in order:
        uv = data[i, :, 6:8] * [wide, high]
        x0, y0 = np.maximum(np.floor(uv.min(0) - 3), 0).astype(int)
        x1, y1 = np.minimum(np.ceil(uv.max(0) + 3), [wide, high]).astype(int)
        gx, gy = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5)
        (ax, ay), (bx, by), (cx, cy) = uv
        area = (bx - ax) * (cy - ay) - (cx - ax) * (by - ay)
        if abs(area) < 1e-6:
            continue
        w0 = ((bx - gx) * (cy - gy) - (cx - gx) * (by - gy)) / area
        w1 = ((cx - gx) * (ay - gy) - (ax - gx) * (cy - gy)) / area
        w2 = 1 - w0 - w1
        size = np.sqrt(abs(area))
        inside = np.minimum(np.minimum(w0, w1), w2) > -grow / max(size, 1)
        if not inside.any():
            continue
        w = np.stack([w0[inside], w1[inside], w2[inside]], 1)
        spot = w @ data[i, :, :2]
        colour = (ring if flat[i] else ball)(spot[:, 0], spot[:, 1])
        picture[gy[inside].astype(int), gx[inside].astype(int)] = np.clip(colour, 0, 255)[:, ::-1]
cv2.imwrite(str(path), picture)
print("painted", path.name)
