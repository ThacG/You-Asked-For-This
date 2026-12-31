"""Warm lamp light baked into the colour sheet of a room, for the parcel cabin. Studio axes: Y up, front +Z."""
import json
import cv2
import numpy as np

# name: (lamps, box of the room as low and high corner)
ROOMS = {"ParcelCabin": ([(-4.2, 10, 13.8), (4.2, 10, 13.8), (0, 15, 9), (0, 11, -6), (-12.4, 9.3, 13.8), (12.4, 9.3, 13.8), (-12.5, 10.4, 2), (12.5, 10.4, 2)],
                         ((-17.4, -1, -14.6), (17.4, 16.6, 16.2)))}


def light(model, png):
    lamps, (low, high) = ROOMS[model.name]
    tex = cv2.imread(str(png)).astype(np.float32)
    side = len(tex)
    data = model.blob["Body"]
    pos = data[:, :3] + np.array(model.meta["parts"]["Body"]["centre"])
    gain = np.zeros((side, side), np.float32)
    for i in range(0, len(data), 3):
        p, n, uv = pos[i:i + 3], data[i:i + 3, 3:6], data[i:i + 3, 6:8] * side
        mid = p.mean(0)
        if (mid < low).any() or (mid > high).any():
            continue
        x0, y0 = np.floor(uv.min(0) - 1).astype(int).clip(0, side - 1)
        x1, y1 = np.ceil(uv.max(0) + 1).astype(int).clip(0, side - 1)
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
        a, b, c = uv
        den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(den) < 1e-6:
            continue
        u = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / den
        v = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / den
        w = np.stack([u, v, 1 - u - v], -1)
        inside = w.min(-1) > -.08
        q = w @ p
        nn = w @ n
        nn /= np.linalg.norm(nn, axis=-1, keepdims=True).clip(1e-6)
        total = np.zeros(gx.shape)
        for lamp in lamps:
            d = np.array(lamp) - q
            far = np.linalg.norm(d, axis=-1).clip(1e-6)
            facing = ((nn * d).sum(-1) / far).clip(0, 1)
            total += (.2 + .8 * facing) / (1 + (far / 4.5) ** 2)
        out = mid[2] > 14.4 and data[i:i + 3, 5].mean() > .5        # the outer face of the front stays outside
        value = (.2 + .7 * total).clip(0, 1.25) * (.12 if out else 1)
        area = gain[y0:y1 + 1, x0:x1 + 1]
        area[inside] = np.maximum(area[inside], value[inside])
    gain = np.maximum(gain, cv2.dilate(gain, np.ones((3, 3), np.uint8)) * (gain == 0))[..., None]
    tex = tex * (1 + gain * np.array([.1, .42, .68], np.float32)) + gain * np.array([3, 18, 40], np.float32)   # BGR
    cv2.imwrite(str(png), tex.clip(0, 255).astype(np.uint8))
