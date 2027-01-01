"""The surfaces of the swimming pool, after Concept_Pool_A.png: cream and sea green wall tiles with two coral bands, small floor tiles worn by
wet feet, and a plaster ceiling in panels with damp at the edges. All repeat without a seam.

python scripts/materials/pool.py assets/.local/CapsuleRun/Foam [Wall|Floor|Ceiling]
"""
import sys

import cv2
import numpy as np

from airport import runs
from hotel import SIZE, noise, rgb


def tiles(tones, across, seed, joint=6, chip=.002):
    """tones: one colour for each row of tiles, as an array of (rows, 3). Every tile has its own tone, a bright upper edge and a dark joint."""
    rng = np.random.default_rng(seed)
    rows, step = len(tones), SIZE // across
    each = tones[:, None, :] * (1 + (rng.random((rows, across, 1)) - .5) * .13)
    odd = rng.random((rows, across)) < .05                     # replaced later, in the wrong shade
    each[odd] *= rng.uniform(.88, 1.06, (odd.sum(), 1))
    y, x = np.mgrid[0:SIZE, 0:SIZE]
    j, i, ty, tx = np.minimum(y // step, rows - 1), np.minimum(x // step, across - 1), (y % step).astype(np.float32), (x % step).astype(np.float32)
    pic = each[j, i].astype(np.float32)
    tilt = rng.uniform(-1, 1, (rows, across, 2)).astype(np.float32)       # no two lie quite flat, so the gloss differs
    pic *= (1 + .07 * (tilt[j, i, 0] * (tx / step - .5) + tilt[j, i, 1] * (ty / step - .5)) * 2)[..., None]
    gone = rng.random((rows, across)) < chip                   # a missing one: bare mortar
    far = np.minimum(np.minimum(tx, step - tx), np.minimum(ty, step - ty))
    edge = np.clip((far - joint * .5) / 4, 0, 1)
    light = np.clip(1 - np.abs(np.minimum(tx, ty) - joint * .5 - 6) / 5, 0, 1) * (edge > 0)
    shade = np.clip(1 - np.abs(np.minimum(step - tx, step - ty) - joint * .5 - 6) / 5, 0, 1) * (edge > 0)
    pic *= (1 + .16 * light - .15 * shade)[..., None]
    mortar = rgb("AFA48A").astype(np.float32) * (.7 + .4 * noise(200, seed + 1))[..., None]
    bare = gone[j, i].astype(np.float32) * np.clip((noise(40, seed + 2) + .6), 0, 1)
    cover = (edge * (1 - bare))[..., None]
    return pic * cover + mortar * (.86 + .1 * bare[..., None]) * (1 - cover)


def wall():
    """17 studs wide and high, 32 tiles: cream, a coral band, cream, a double coral band at hand height, sea green, a dark foot."""
    cream, green, coral, foot = rgb("E6D6B2"), rgb("A3C6AC"), rgb("E08472"), rgb("5F978A")
    rows = [cream] * 32
    rows[6] = coral
    rows[19] = rows[21] = coral
    for k in range(22, 31):
        rows[k] = green
    rows[20] = green
    rows[30] = rows[31] = foot
    pic = tiles(np.array(rows), 32, 3)
    dirt = np.maximum(runs(21, 0, SIZE * .35, .35), runs(25, int(SIZE * .69), SIZE * .25, .3))[..., None] * .6
    rust = rgb("8A5A34").astype(np.float32)
    pic = pic * (1 - .36 * dirt) + rust * .36 * dirt * .8
    damp = np.clip((noise(5, 31) * .6 + noise(30, 32) * .4 - .56) * 4, 0, 1)
    pic *= (1 - .1 * damp)[..., None]
    low = np.clip((np.arange(SIZE, dtype=np.float32) - SIZE * .9) / (SIZE * .1), 0, 1)[:, None] * (.5 + .7 * noise(20, 33))
    return pic * (1 - .3 * low)[..., None]


def floor():
    """16 studs, 40 tiles: warm cream with single coral and green ones, puddle marks, darker where people walk."""
    rng = np.random.default_rng(8)
    pic = tiles(np.array([rgb("DCC8A2")] * 40), 40, 11, 5, .002)
    step = SIZE // 40
    for cx, cy, tone in [(a, b, "C97A68" if (a + b) % 16 == 0 else "8DB7A0") for a in range(4, 40, 8) for b in range(4, 40, 8)]:
        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):              # a small cross every eight tiles
            at = np.s_[(cy + dy) * step + 4:(cy + dy + 1) * step - 3, (cx + dx) * step + 4:(cx + dx + 1) * step - 3]
            mean = pic[at].mean((0, 1))
            pic[at] = pic[at] / mean * rgb(tone if (dx, dy) != (0, 0) else "E6DABB") * rng.uniform(.92, 1.06)
    wet = np.clip((noise(5, 41) * .65 + noise(22, 42) * .35 - .55) * 9, 0, 1)
    rim = np.clip(wet * (1 - wet) * 4, 0, 1)
    pic *= (1 - .2 * wet - .1 * rim)[..., None]
    worn = np.clip((noise(3, 43) * .7 + noise(60, 44) * .3 - .5) * 2.4, 0, 1)[..., None]
    return pic * (1 - .2 * worn) + rgb("8B7453").astype(np.float32) * .2 * worn


def ceiling():
    """20 studs: four by four plaster panels between low ribs, damp and a little flaked."""
    y, x = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32)
    step = SIZE / 4
    tx, ty = np.abs((x % step) - step / 2) / (step / 2), np.abs((y % step) - step / 2) / (step / 2)
    far = np.maximum(tx, ty)
    pic = rgb("C2C9AE").astype(np.float32) * (.84 + .2 * noise(6, 51) + .08 * noise(200, 52))[..., None]
    rib = np.clip((far - .84) * 40, 0, 1)[..., None]
    pic = pic * (1 - rib) + rgb("CFC6A9").astype(np.float32) * (.86 + .2 * noise(70, 53))[..., None] * rib
    pic *= (1 - .4 * np.clip(1 - np.abs(far - .83) / .03, 0, 1) + .14 * np.clip(1 - np.abs(far - .875) / .02, 0, 1))[..., None]
    for k in (0,):                                            # a rose in the middle of every panel
        r = np.hypot((x % step) - step / 2, (y % step) - step / 2)
        pic *= (1 + .12 * np.clip(1 - np.abs(r - 60) / 9, 0, 1) - .2 * np.clip(1 - np.abs(r - 74) / 9, 0, 1))[..., None]
    damp = np.clip((noise(4, 54) * .6 + noise(18, 55) * .4 - .57) * 6, 0, 1)
    edge = np.clip(damp * (1 - damp) * 4, 0, 1)[..., None]
    pic = pic * (1 - .09 * damp[..., None]) * (1 - .14 * edge) + rgb("7A5C34").astype(np.float32) * .2 * edge
    flake = np.clip((noise(14, 56) * .6 + noise(90, 57) * .4 - .7) * 14, 0, 1)[..., None]
    return pic * (1 - .25 * flake) + rgb("A39B84").astype(np.float32) * .25 * flake


if __name__ == "__main__":
    for name, draw in {"Wall": wall, "Floor": floor, "Ceiling": ceiling}.items():
        if len(sys.argv) < 3 or name in sys.argv[2:]:
            pic = np.clip(draw(), 0, 255).astype("u1")
            cv2.imwrite(f"{sys.argv[1]}/PlaceSurfacePool{name}.png", cv2.resize(pic, (1024, 1024), interpolation=cv2.INTER_AREA))
