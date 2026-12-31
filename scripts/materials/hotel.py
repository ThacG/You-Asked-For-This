"""The hotel's wallpaper with its walnut panels, and its coffered ceiling. Both repeat without a seam.

python scripts/materials/hotel.py assets/.local/CapsuleRun/Foam
"""
import sys

import cv2
import numpy as np

SIZE = 2048                                       # drawn twice as big, then halved


def rgb(text):
    return np.array([int(text[i:i + 2], 16) for i in (4, 2, 0)], np.float32)


def noise(cells, seed, stretch=1):
    """Soft spots that wrap round in both directions."""
    small = np.random.default_rng(seed).random((cells * stretch, cells)).astype(np.float32)
    wide = cv2.resize(np.tile(small, (3, 3)), (SIZE * 3, SIZE * 3), interpolation=cv2.INTER_CUBIC)
    return wide[SIZE:SIZE * 2, SIZE:SIZE * 2]


def wood(tone, seed, along=0):
    grain = noise(6, seed) * .4 + noise(90, seed + 1) * .35 + noise(240, seed + 2) * .25
    broad = cv2.resize(grain, (SIZE, SIZE * 12), interpolation=cv2.INTER_LINEAR)[:SIZE]        # long fibres
    if along:
        broad = broad.T
    return rgb(tone) * (.72 + .5 * broad[..., None])


def leaf(mask, x, y, angle, long, wide, tip=.75):
    """A leaf that starts at x, y. tip under 1 ends in a point, above 1 it is a round petal."""
    t = np.linspace(0, 1, 40)
    side = (np.sin(np.pi * t ** tip) if tip < 1 else np.sqrt(np.clip(1 - ((t - .72) / np.where(t < .72, .72, .28)) ** 2, 0, 1))) * wide / 2
    c, s = np.sin(angle), -np.cos(angle)
    outline = np.concatenate([np.stack([x + c * t * long - s * side, y + s * t * long + c * side], 1), np.stack([x + c * t * long + s * side, y + s * t * long - c * side], 1)[::-1]])
    for off in (-SIZE, 0, SIZE):
        cv2.fillPoly(mask, [np.round((outline + (off, 0)) * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)


def damask(mask, lines, gaps, x, y, u):
    """One figure of the wallpaper: a shell over two scrolls, in a pointed frame. u is a quarter of its width."""
    for i in range(-3, 4):                            # round petals: pointed ones look like the wrong plant
        leaf(mask, x, y + .3 * u, i * .4, u * (1.5 - abs(i) * .13), u * .5, 2)
    for i in range(-2, 4):                            # and the gaps between them, so the shell shows its ribs
        leaf(gaps, x, y + .1 * u, (i - .5) * .4, u * 1.25, u * .07)
    for way in (-1, 1):
        leaf(mask, x, y + .5 * u, way * 2.15, u * 1.2, u * .4)
        leaf(mask, x + way * .5 * u, y + 1.12 * u, way * 1.1, u * .7, u * .26)
        leaf(mask, x, y + .6 * u, way * 2.8, u * 1.15, u * .3)
    leaf(mask, x, y - 1.75 * u, 0, u * .55, u * .3)
    for off in (-SIZE, 0, SIZE):
        t = np.linspace(0, 1, 60)
        for way in (-1, 1):
            curve = np.stack([x + off + way * 2 * u * np.sin(np.pi * t) ** 1.25, y + (t * 2 - 1) * 2.7 * u], 1)
            cv2.polylines(lines, [np.round(curve * 16).astype(np.int32)], False, 255, 7, cv2.LINE_AA, 4)
            for k in (12, 22, 38, 48):                # small leaves along the frame
                turn = np.arctan2(curve[k + 1][0] - curve[k][0], -(curve[k + 1][1] - curve[k][1]))
                leaf(lines, *curve[k], turn + .7, u * .38, u * .2)


def panel(pic, x0, y0, x1, y1, wide, bright):
    """A sunk panel: dark above and left, light below and right."""
    for i in range(wide):
        shade = 1 - i / wide
        pic[y0 + i, x0 + i:x1 - i] *= 1 - .5 * shade
        pic[y0 + i:y1 - i, x0 + i] *= 1 - .4 * shade
        pic[y1 - i, x0 + i:x1 - i] *= 1 + bright * shade
        pic[y0 + i:y1 - i, x1 - i] *= 1 + bright * .8 * shade


def wall():
    paper = np.zeros((SIZE, SIZE), np.uint8)
    lines, gaps = paper.copy(), paper.copy()
    unit = SIZE / 4 / 4
    for row in range(-1, 6):
        for column in range(4):
            damask(paper, lines, gaps, (column + (row % 2) / 2 + .25) * SIZE / 4, row * 2.75 * unit + 60, unit)
    paper = cv2.subtract(paper, gaps)
    worn = .75 + .35 * noise(5, 3)
    ground = rgb("1F5752") * (.9 + .16 * noise(4, 1)[..., None]) * (.97 + .05 * noise(256, 2)[..., None])
    figure, frame = paper[..., None] / 255 * worn[..., None], lines[..., None] / 255 * worn[..., None]
    pic = ground * (1 - figure * .75) + rgb("3F8477") * figure * .75
    pic = pic * (1 - frame * .6) + rgb("A98F50") * frame * .6
    low = int(SIZE * .7)                              # the same height as the marble of the museum
    pic[low:] = wood("6E3F28", 5)[low:]
    brass = rgb("C2934A")
    for top, high in ((low - 14, 34), (SIZE - 64, 64)):
        t = np.linspace(0, 1, high)[:, None, None]
        pic[top:top + high] = (brass if high < 40 else rgb("5A3220")) * (1.2 - .6 * t)
    for i in range(4):
        x = int((i + .5) * SIZE / 4)
        panel(pic, x - 196, low + 76, x + 196, SIZE - 118, 14, .5)
        pic[low + 104:SIZE - 146, x - 168:x + 168] *= 1.12
        panel(pic, x - 168, low + 104, x + 168, SIZE - 146, 6, .4)
    pic[low - 80:low - 14] *= np.linspace(1, .8, 66)[:, None, None]
    return pic


def ceiling():
    pic, half = wood("7A4A30", 9), SIZE // 2
    beams = wood("7A4A30", 21, 1)
    for i in range(2):
        pic[i * half - 0:i * half + 92] = beams[i * half:i * half + 92]
        pic[(i + 1) * half - 92:(i + 1) * half] = beams[(i + 1) * half - 92:(i + 1) * half]
    plaster = rgb("D8C7A2") * (.9 + .14 * noise(7, 13)[..., None])
    for a in range(2):
        for b in range(2):
            x0, y0, x1, y1 = b * half + 110, a * half + 110, (b + 1) * half - 110, (a + 1) * half - 110
            panel(pic, x0 - 14, y0 - 14, x1 + 14, y1 + 14, 14, .4)
            pic[y0:y1, x0:x1] = rgb("B58A48")
            pic[y0 + 12:y1 - 12, x0 + 12:x1 - 12] = plaster[y0 + 12:y1 - 12, x0 + 12:x1 - 12]
            for i in range(60):                       # the beams throw a shadow on the plaster
                k = 1 - .45 * (1 - i / 60) ** 2
                pic[y0 + 12 + i, x0 + 12 + i:x1 - 12 - i] *= k
                pic[y0 + 12 + i:y1 - 12 - i, x0 + 12 + i] *= k
                pic[y1 - 13 - i, x0 + 12 + i:x1 - 12 - i] *= k
                pic[y0 + 12 + i:y1 - 12 - i, x1 - 13 - i] *= k
            rose = np.zeros((SIZE, SIZE), np.uint8)
            cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
            for k in range(12):
                leaf(rose, cx, cy, k * np.pi / 6, 200 if k % 2 else 260, 62)
            cv2.circle(rose, (int(cx), int(cy)), 300, 255, 8, cv2.LINE_AA)
            m = rose[..., None] / 255 * .55
            pic = pic * (1 - m) + rgb("B4935A") * m
    return pic


if __name__ == "__main__":
    for name, make in (("Wall", wall), ("Ceiling", ceiling)):
        pic = cv2.resize(np.clip(make(), 0, 255).astype(np.uint8), (1024, 1024), interpolation=cv2.INTER_AREA)
        cv2.imwrite(f"{sys.argv[1]}/PlaceSurfaceHotel{name}.png", pic)
