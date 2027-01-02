"""The edge of stopped time on big floors and walls: a disc of steel blue, drawn over a part as a Texture, see client/Still.luau.

    python scripts/art/stilldisc.py

Two pictures with one disc each. In FxStillNear it is a third as wide as the picture, in FxStillFar an eighth, for a small cut on a long wall.
White takes the colour that the script gives. Needs cv2."""
import pathlib
import sys

import cv2
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "scripts")]
from studio_folder import textures

SIZE = 1024


def disc(share, seed):
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32) + 0.5
    x, y = x - SIZE / 2, y - SIZE / 2
    r, a = np.hypot(x, y) / (SIZE * share / 2), np.arctan2(y, x)
    rim = 1 + 0.012 * sum(np.sin(a * n + rng.uniform(0, 6.28)) * w for n, w in ((9, 1), (23, 0.7), (51, 0.5)))
    edge = 1.5 / (SIZE * share / 2)
    alpha = np.clip((rim - r) / edge, 0, 1)
    grain = cv2.GaussianBlur(rng.normal(0, 1, (SIZE, SIZE)).astype(np.float32), (0, 0), 2.2)
    shade = 0.80 + 0.05 * grain / grain.std()
    line = np.exp(-(((r - rim + 0.022) / 0.012) ** 2))                     # a bright seam right at the edge
    for i in range(60):                                                     # the minutes, short strokes inside it
        t = i * np.pi / 30
        away = np.abs(np.angle(np.exp(1j * (a - t)))) * r * (SIZE * share / 2)
        long = 0.075 if i % 5 == 0 else 0.035
        line = np.maximum(line, (away < (2.6 if i % 5 == 0 else 1.3)) * (r < 0.955) * (r > 0.955 - long) * 0.9)
    shade = np.clip(shade + line * 0.5, 0, 1)
    solid = alpha * np.clip(0.80 + line * 0.2, 0, 1)
    grey = (shade * 255).astype(np.uint8)
    return np.dstack([grey, grey, grey, (solid * 255).astype(np.uint8)])


home = textures("doubleg_run")
cv2.imwrite(str(home / "FxStillNear.png"), disc(1 / 3, 1))
cv2.imwrite(str(home / "FxStillFar.png"), disc(1 / 8, 2))
