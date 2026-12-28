"""Draws the Boss's Desk plan and prints the planned distances and sightlines.

Usage: python plan.py <output.png>
Studs from the centre, x east, z south (north is -Z). Needs Pillow.
"""
import math
import sys
from PIL import Image, ImageDraw, ImageFont

SPEED = 16
SPAWN, SPAWN_FLOOR, EYE = (0, 84), 8, 4.5
PAD = (14, 12)
# name: centre, (width, depth, height)
CAPSULES = {
    "1 Stapler": ((-82, 38), (24, 16, 14)),
    "2 Alarm clock": ((-45, 23), (20, 14, 24)),
    "3 Lunchbox": ((0, 16), (24, 16, 14)),
    "4 Tape dispenser": ((46, 23), (24, 16, 16)),
    "5 Snow globe": ((84, 38), (22, 22, 22)),
}
PLAZA, PLAZA_R, PLAZA_Y = (0, -50), 44, 8
MUG_R, MUG_H = 14, 36
MONITOR = ((-46, -122), (56, 24, 44), 14)
STAIRS = (21, 12)  # x of each stair, width


def facing(at):
    dx, dz = SPAWN[0] - at[0], SPAWN[1] - at[1]
    n = math.hypot(dx, dz)
    return dx / n, dz / n


def rect(at, w, d, f):
    r = (f[1], -f[0])
    return [(at[0] + r[0] * a * w / 2 + f[0] * b * d / 2, at[1] + r[1] * a * w / 2 + f[1] * b * d / 2)
            for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]


def seg(p, a, b):
    vx, vz = b[0] - a[0], b[1] - a[1]
    t = max(0, min(1, ((p[0] - a[0]) * vx + (p[1] - a[1]) * vz) / (vx * vx + vz * vz)))
    return math.hypot(p[0] - a[0] - t * vx, p[1] - a[1] - t * vz)


def gap(a, b):
    return min(min(seg(p, q[i], q[(i + 1) % 4]) for p in o for i in range(4)) for o, q in ((a, b), (b, a)))


def pad_at(at, size):
    f = facing(at)
    k = size[1] / 2 + 1 + PAD[1] / 2
    return at[0] + f[0] * k, at[1] + f[1] * k


def report():
    bodies = {n: rect(at, s[0], s[1], facing(at)) for n, (at, s) in CAPSULES.items()}
    names = list(CAPSULES)
    for a, b in zip(names, names[1:]):
        print(f"gap {a} / {b}: {gap(bodies[a], bodies[b]):.1f}")
    for n, (at, s) in CAPSULES.items():
        p = pad_at(at, s)
        d = math.dist(SPAWN, p)
        print(f"walk to {n}: {d:.0f} studs, {d / SPEED:.1f} s")
    x = STAIRS[0]
    foot, top = (x, 6), (x, PLAZA[1] + math.sqrt(PLAZA_R**2 - x**2))
    d = math.dist(SPAWN, foot) + math.dist(foot, top)
    print(f"walk to plaza: {d:.0f} studs, {d / SPEED:.1f} s; stair run {foot[1] - top[1]:.1f} for {PLAZA_Y} up")
    for sx in (-x, x):
        lane = [(sx - STAIRS[1] / 2, 6), (sx + STAIRS[1] / 2, 6), (sx + STAIRS[1] / 2, 30), (sx - STAIRS[1] / 2, 30)]
        print(f"stair lane {sx}: clearance " + ", ".join(f"{n} {gap(lane, bodies[n]):.1f}" for n in names[1:4]))
    # How much of the mug shows above the lunchbox from the spawn.
    eye = SPAWN_FLOOR + EYE
    at, s = CAPSULES["3 Lunchbox"]
    front, back = at[1] + s[1] / 2, at[1] - s[1] / 2
    mug = PLAZA[1] + MUG_R
    line = max(eye + (s[2] - eye) * (SPAWN[1] - mug) / (SPAWN[1] - z) for z in (front, back))
    hidden = max(0, line - PLAZA_Y)
    print(f"mug visible from spawn: top {MUG_H - hidden:.0f} of {MUG_H} studs")
    shadow = MUG_R * (SPAWN[1] - MONITOR[0][1]) / (SPAWN[1] - PLAZA[1])
    left, right = MONITOR[0][0] - 28, MONITOR[0][0] + 28
    print(f"monitor width clear of the mug: {min(right, -shadow) - left:.0f} of {right - left}")


def draw(path):
    k, ox, oz = 5, 150, 175
    im = Image.new("RGB", (300 * k, 300 * k), "#2B2438")
    d = ImageDraw.Draw(im)
    big, small = (ImageFont.truetype("arialbd.ttf", n) for n in (26, 20))
    P = lambda p: ((p[0] + ox) * k, (p[1] + oz) * k)
    def poly(pts, fill): d.polygon([P(p) for p in pts], fill=fill, outline="#15111C", width=3)
    def box(at, w, h, fill): poly([(at[0] - w / 2, at[1] - h / 2), (at[0] + w / 2, at[1] - h / 2), (at[0] + w / 2, at[1] + h / 2), (at[0] - w / 2, at[1] + h / 2)], fill)
    def disc(at, r, fill): d.ellipse([*P((at[0] - r, at[1] - r)), *P((at[0] + r, at[1] + r))], fill=fill, outline="#15111C", width=3)
    def text(at, s, font=small, fill="white"): d.multiline_text(P(at), s, font=font, fill=fill, anchor="mm", align="center", stroke_width=3, stroke_fill="#15111C")
    box((0, -22), 264, 254, "#8A5A3B")
    text((0, -162), "GIANT DARK OFFICE  ·  window and empty chair in the distance", big, "#C9B8FF")
    for z, x, w, h, s in ((-22, -126, 12, 180, ""), (-22, 126, 12, 180, ""), (96, -80, 90, 14, "NOTEBOOK EDGE"), (96, 80, 90, 14, "PEN AND BOOKS EDGE")):
        box((x, z), w, h, "#5B4A8C")
        text((x, z), s)
    box((-70, -50), 60, 12, "#E9C46A"); box((62, -44), 50, 12, "#F29AC0")
    box((-34, -94), 14, 40, "#E9C46A"); box((44, -82), 14, 40, "#F29AC0")
    disc((-96, -50), 26, "#3F7F4F"); text((-96, -50), "BONSAI PARK\n+16", big)
    disc(PLAZA, PLAZA_R, "#C98F55"); disc(PLAZA, 23, "#4FB8B0"); disc(PLAZA, MUG_R, "#F5F0E4")
    text(PLAZA, "MUG\n36 tall", big); text((0, -18), "CORK COASTER PLAZA +8", big)
    box(MONITOR[0], 56, 24, "#398AFF"); text(MONITOR[0], "MONITOR\nleaderboard +14", big)
    box((62, -116), 44, 30, "#9AA3B5"); text((62, -116), "PENCIL CUP\nshop +12", big)
    box((100, -40), 38, 56, "#A8703F"); text((100, -40), "DRAWER\nworkshop\n+4", big)
    box((-90, -4), 52, 20, "#6F7C8C"); text((-90, -4), "KEYBOARD STEPS\n+2 to +8")
    box((92, 4), 48, 18, "#FF9F6B"); text((92, 4), "STICKY NOTE GARDEN\n+1 to +5")
    for x in (-STAIRS[0], STAIRS[0]):
        box((x, -2.4), 12, 16.8, "#FFE27A"); text((x, -2.4), "stairs")
    box((0, 84), 34, 18, "#F5F0E4"); box((0, 68), 34, 14, "#D8D0BC"); text((0, 85), "SPAWN +8", big); text((0, 68), "steps down")
    for n, (at, s) in CAPSULES.items():
        f = facing(at)
        poly(rect(at, s[0], s[1], f), "#D9483B"); poly(rect(pad_at(at, s), *PAD, f), "#65F5BE")
        text(at, n.replace(" ", "\n", 1), small)
    d.line([P((-140, 118)), P((-90, 118))], fill="white", width=5); text((-115, 113), "50 studs")
    text((60, 117), "Red: capsule   Mint: boarding pad   +n: height above the desk", small)
    im.save(path)


if __name__ == "__main__":
    report()
    draw(sys.argv[1])
