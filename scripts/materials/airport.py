"""The surfaces of the airport: poured concrete with a chipped blue base, worn terrazzo, a dark ceiling of steel sheets, and a blue and a red carpet.

python scripts/materials/airport.py assets/.local/CapsuleRun/Foam [Wall|Floor|Ceiling|Carpet|CarpetRed]
"""
import sys

import cv2
import numpy as np

from hotel import SIZE, noise, rgb


def seam(pic, at, upright, wide=7, deep=.45, glow=.14):
    """A joint: dark inside, a light edge on the side away from the lamp."""
    for k in range(-wide, wide + 1):
        t = 1 - abs(k) / (wide + 1)
        line = np.s_[:, (at + k) % SIZE] if upright else np.s_[(at + k) % SIZE, :]
        pic[line] *= 1 - deep * t if k < 3 else 1 + glow * t


def runs(seed, top, length, share=.5):
    """Dirt that ran down the wall from a joint. It fades out below."""
    strip = np.clip((noise(70, seed)[:1] - (1 - share)) * 5, 0, 1)
    strip = cv2.GaussianBlur(np.repeat(strip, 3, 0), (31, 1), 0)[:1]
    far = length * (.35 + .65 * noise(40, seed + 1)[:1])
    y = np.arange(SIZE, dtype=np.float32)[:, None] - top
    return np.where(y < 0, 0, np.clip(1 - y / far, 0, 1)) * strip


def wall():
    """17 studs wide and high: four slabs, a walnut-brown rail, and a base of painted steel."""
    cloud = .8 + .22 * noise(4, 11) + .1 * noise(17, 12) + .09 * noise(120, 13) + .06 * noise(400, 14)
    pic = rgb("A3978A").astype(np.float32) * cloud[..., None]
    rng = np.random.default_rng(3)
    low = int(SIZE * .745)
    half = int(SIZE * .36)
    for col in range(4):                                       # every slab has its own tone
        for a, b in ((0, half), (half, low)):
            pic[a:b, col * SIZE // 4:(col + 1) * SIZE // 4] *= 1 + (rng.random() - .5) * .15
    for col in range(4):
        seam(pic, col * SIZE // 4, True)
    seam(pic, half, False)
    seam(pic, 6, False)
    y, x = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32)
    for col in range(4):                                       # the round holes of the formwork
        for cx in (.22, .78):
            for cy in (half * .22, half * .8, half + (low - half) * .2, half + (low - half) * .78):
                r = np.hypot(x - (col + cx) * SIZE / 4, y - cy)
                pic *= (1 - .55 * np.clip((21 - r) / 5, 0, 1) + .2 * np.clip(1 - np.abs(r - 25) / 4, 0, 1) * (y > cy))[..., None]
    dirt = np.maximum(runs(21, 0, SIZE * .3), runs(25, half, SIZE * .33))
    pic *= (1 - .3 * dirt)[..., None]
    patch = np.clip((noise(6, 31) * .7 + noise(60, 32) * .3 - .7) * 7, 0, 1)          # where the skin of the concrete came off
    edge = np.clip(patch * (1 - patch) * 4, 0, 1)
    pic *= (1 - .13 * patch - .1 * edge)[..., None]
    # The base: grey blue sheet steel, chipped down to primer and metal
    steel = rgb("46535C").astype(np.float32) * (.82 + .22 * noise(6, 41) + .12 * noise(200, 42))[..., None]
    chip = np.clip((noise(16, 43) * .6 + noise(110, 44) * .4 + .22 * np.clip((y - SIZE * .93) / (SIZE * .07), 0, 1) - .71) * 16, 0, 1)
    under = rgb("8C8378").astype(np.float32) * (.75 + .4 * noise(90, 45))[..., None]
    steel = steel * (1 - chip[..., None]) + under * chip[..., None]
    steel *= (1 - .3 * np.clip(chip * (1 - chip) * 4, 0, 1))[..., None]
    pic[low:] = steel[low:]
    for k in range(4):
        seam_x = k * SIZE // 4 + SIZE // 8
        for d in range(-6, 7):
            pic[low:, seam_x + d] *= 1 - .4 * (1 - abs(d) / 7) if d < 3 else 1.12
        for cy in (low + 90, SIZE - 110):                      # bolts
            for cx in (seam_x - 40, seam_x + 40):
                r = np.hypot(x - cx, y - cy)
                ball = np.clip((13 - r) / 3, 0, 1)
                pic *= (1 + ball * (.45 * ((cy - y) / 13 + (cx - x) / 13) * .7) - .35 * np.clip(1 - np.abs(r - 15) / 3, 0, 1))[..., None]
    rail = rgb("B98A3E").astype(np.float32)                    # a worn brass strip on top of the base
    for k in range(34):
        t = k / 33
        pic[low - 24 + k] = rail * (1.3 - .95 * t) * (.86 + .24 * noise(60, 51)[k])[:, None]
    for k in range(18):
        pic[low + 10 + k] *= .55 + .45 * k / 18
    foot = int(SIZE * .965)
    pic[foot:] *= (.42 + .2 * noise(30, 61)[foot:])[..., None]
    return pic


def floor():
    """16 studs: four slabs of terrazzo with brass joints, scuffed where people drag their cases."""
    pic = rgb("9C8D7B").astype(np.float32) * (.88 + .16 * noise(5, 71) + .05 * noise(300, 72))[..., None]
    rng = np.random.default_rng(9)
    tones = [rgb(t).astype(np.float32) for t in ("D8CCB8", "5E5347", "B07A55", "C9BEAF", "77695B", "46525A")]
    for i in range(5200):                                      # the chips, wrapped round the edges
        cx, cy, r, turn = rng.integers(SIZE), rng.integers(SIZE), rng.uniform(4, 15), rng.uniform(0, 6.28)
        n = rng.integers(4, 7)
        a = np.sort(rng.uniform(0, 6.28, n)) + turn
        pts = np.stack([np.cos(a) * r, np.sin(a) * r * rng.uniform(.5, 1)], 1)
        tone = tuple(float(c) for c in tones[rng.choice(6, p=(.3, .2, .12, .2, .12, .06))] * rng.uniform(.85, 1.1))
        for ox in (-SIZE, 0, SIZE) if min(cx, SIZE - cx) < 16 else (0,):
            for oy in (-SIZE, 0, SIZE) if min(cy, SIZE - cy) < 16 else (0,):
                cv2.fillPoly(pic, [np.round((pts + (cx + ox, cy + oy)) * 16).astype(np.int32)], tone, cv2.LINE_AA, 4)
    soft = cv2.GaussianBlur(pic, (0, 0), 1.2)
    pic = soft * (.9 + .18 * noise(6, 73))[..., None]
    for i in range(2):
        for j in range(2):
            pic[i * SIZE // 2:(i + 1) * SIZE // 2, j * SIZE // 2:(j + 1) * SIZE // 2] *= 1 + (rng.random() - .5) * .12
    dirt = np.clip((noise(5, 74) * .6 + noise(30, 75) * .4 - .52) * 4, 0, 1)
    pic *= (1 - .2 * dirt)[..., None]
    for i in range(46):                                        # long soft scratches of little wheels
        x0, y0, a, long = rng.integers(SIZE), rng.integers(SIZE), rng.uniform(0, 3.14), rng.uniform(150, 620)
        mark = np.zeros((SIZE, SIZE), np.float32)
        for ox in (-SIZE, 0, SIZE):
            for oy in (-SIZE, 0, SIZE):
                cv2.line(mark, (int(x0 + ox), int(y0 + oy)), (int(x0 + ox + np.cos(a) * long), int(y0 + oy + np.sin(a) * long)), 1., int(rng.integers(2, 5)), cv2.LINE_AA)
        pic *= (1 + (.1 if i % 3 else -.16) * mark)[..., None]
    brass = rgb("A9803F").astype(np.float32)
    for at in (0, SIZE // 2):
        for k in range(-9, 10):
            tone = brass * (1.15 - .05 * abs(k)) if abs(k) < 6 else None
            for line in (np.s_[:, (at + k) % SIZE], np.s_[(at + k) % SIZE, :]):
                pic[line] = tone * (.8 + .3 * noise(50, 76)[at, :, None]) if tone is not None else pic[line] * .6
    return pic


def ceiling():
    """20 studs: sheets of dark steel between beams, with rivets and rust at the joints."""
    pic = rgb("5E5C59").astype(np.float32) * (.8 + .28 * noise(5, 81) + .14 * noise(160, 82))[..., None]
    y, x = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32)
    ribs = np.sin(x * 2 * np.pi * 16 / SIZE)                   # corrugated sheets
    pic *= (1 + .2 * ribs)[..., None]
    beam = SIZE // 2
    for at in (0, beam):
        for k in range(-62, 63):
            t = k / 62
            face = .0 if abs(k) > 50 else 1.
            tone = rgb("7A756D").astype(np.float32) * (.82 + .3 * noise(90, 83)[at, :, None]) * (1.14 - .22 * t)
            pic[(at + k) % SIZE, :] = tone if face else pic[(at + k) % SIZE, :] * .42
        for k in range(16):
            r = np.hypot(x - (k + .5) * SIZE / 16, (y - at + SIZE / 2) % SIZE - SIZE / 2)
            ball = np.clip((12 - r) / 3, 0, 1)
            up = ((y - at + SIZE / 2) % SIZE - SIZE / 2) / 12
            pic *= (1 - ball * .5 * up - .4 * np.clip(1 - np.abs(r - 14) / 3, 0, 1))[..., None]
    rust = np.clip((noise(8, 84) * .6 + noise(60, 85) * .4 - .66) * 4, 0, 1)[..., None]
    return pic * (1 - .45 * rust) + rgb("6E4327").astype(np.float32) * .45 * rust


def carpet(ground="2C3E63", light="5C7BA6", spark="D9A24A", seed=91):
    """10 studs: a woven lounge carpet with small paper planes flying in rows, worn where everybody walks."""
    pic = rgb(ground).astype(np.float32) * (.9 + .16 * noise(5, seed) + .1 * noise(90, seed + 1))[..., None]
    plane = np.array([(0, -58), (46, 44), (8, 24), (0, 50), (-8, 24), (-46, 44)], np.float32)
    step = SIZE // 4
    for i in range(4):
        for j in range(4):
            cx, cy = (i + .5) * step, (j + .5) * step
            if (i + j) % 2:                                    # a small diamond between two planes
                pts = np.array([(0, -22), (22, 0), (0, 22), (-22, 0)], np.float32)
                tone = rgb(spark)
            else:
                a = (np.pi / 4, -np.pi / 4)[j % 2]
                pts = plane @ np.array([(np.cos(a), np.sin(a)), (-np.sin(a), np.cos(a))], np.float32)
                tone = rgb(light)
            cv2.fillPoly(pic, [np.round((pts + (cx, cy)) * 16).astype(np.int32)], tuple(float(c) for c in tone), cv2.LINE_AA, 4)
    y, x = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32)
    weave = np.sin(x * 2 * np.pi * 128 / SIZE) * np.sin(y * 2 * np.pi * 128 / SIZE)
    pic *= (1 + .1 * weave + .1 * (noise(400, seed + 2) - .5))[..., None]
    worn = np.clip((noise(4, seed + 3) * .7 + noise(40, seed + 4) * .3 - .55) * 3, 0, 1)[..., None]
    return pic * (1 - .28 * worn) + rgb("7A7468").astype(np.float32) * .28 * worn


if __name__ == "__main__":
    for name, draw in {"Wall": wall, "Floor": floor, "Ceiling": ceiling, "Carpet": carpet, "CarpetRed": lambda: carpet("6E2A2C", "A85A48", "D9A24A", 97)}.items():
        if len(sys.argv) < 3 or name in sys.argv[2:]:
            pic = np.clip(draw(), 0, 255).astype("u1")
            cv2.imwrite(f"{sys.argv[1]}/PlaceSurfaceAirport{name}.png", cv2.resize(pic, (1024, 1024), interpolation=cv2.INTER_AREA))
