"""The outline of the glue puddle, for the model and for the brush. Only numpy."""
import math
import numpy as np

# angle from -y (the longest finger, it runs down a slope), how far its tip reaches, how fat the tip is
FINGERS = ((0, 3.62, .92), (49, 3.3, .74), (92, 3.5, .98), (141, 3.3, .70), (184, 3.45, .94), (233, 3.3, .76), (284, 3.55, .90))
CUT = 1.2                                                            # so far inside the outline the thick rim ends and the thin middle begins


def inland(p, grow=0.):
    """How far inside the outline a point lies, below 0 outside."""
    x, y = p[:, 0], p[:, 1]
    d = np.hypot(x * .97, y * 1.02) - 3.15 - .12 * np.sin(np.arctan2(y, x) * 3 + 1)
    for a, far, fat in FINGERS:
        r = math.radians(a)
        sx, sy = math.sin(r), -math.cos(r)
        t = np.clip((x * sx + y * sy) / far, 0, 1)
        bend = .22 * np.sin(t * 2.4 + a) * (1 - t)
        q = np.hypot(x - sx * far * t - sy * bend, y - sy * far * t + sx * bend) - (fat * (.80 + .20 * t ** 6) + .95 * (1 - t) ** 2)
        h = np.clip(.5 + .5 * (d - q) / .7, 0, 1)
        d = d + (q - d) * h - .7 * h * (1 - h)
    return -d - grow


def skin(p):
    """The puddle as a form: a fat round rim, and a thin floor of glue inside it."""
    d, z = inland(p), p[:, 2]
    a = d - .40
    rim = np.hypot(np.where(a > 0, a * .42, a * .86), z - .18) - .345 - .03 * np.sin(p[:, 0] * 2.1 + 1) * np.cos(p[:, 1] * 1.7)
    low = .36 + .035 * np.sin(p[:, 0] * 1.3 + .6) * np.sin(p[:, 1] * 1.1 + 2) + .05 * np.exp(-(p[:, 0] ** 2 + p[:, 1] ** 2) / 3.5)
    slab = np.maximum(z - low, .5 - d)
    h = np.clip(.5 + .5 * (slab - rim) / .12, 0, 1)
    d = slab + (rim - slab) * h - .12 * h * (1 - h)
    return np.maximum(d, -z)


def top(xy):
    """How high the skin is over these places."""
    lo, hi = np.zeros(len(xy)), np.full(len(xy), .9)
    for _ in range(18):
        mid = (lo + hi) / 2
        out = skin(np.column_stack([xy, mid])) > 0
        lo, hi = np.where(out, lo, mid), np.where(out, mid, hi)
    return hi
