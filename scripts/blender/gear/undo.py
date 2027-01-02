"""Ctrl+Z: two keys as large as cushions, paper cut-outs of whoever has come along here, the dotted outline that stays at the undone place, the
ball that it crumples into, and a splintered board that flies back. The cut-outs stand upright across the y axis, look the same from both
sides and run to +x. Only the pair of keys for the hand is modelled five times too large. Front -Y, Z up."""
import numpy as np
from gearkit import *  # noqa: F403

KEY, KEYS_, GLY = "gkey:undo", "gkeyD:undo", "gnav:undo"
PALE, BLUE, NAVY, WHITE, GLOW, BALL, WOOD, RAW = "ghal:undo", "ghalD:undo", "gnav:undo", "ghalW:undo", "gdash:undo", "gcrum:undo", "gplan:undo", "gplanD:undo"


def cap(x, kind, turn=0., wide=2.3):
    """One key: a broad foot, a hollow top, and a sign on it. wide: half its width."""
    with at((x, 0, 0), (0, 0, turn)):
        rows = [(wide, .55, 0.), (wide + .03, .6, .3), (wide - .05, .6, .55), (wide * .83, .62, 1.55), (wide * .80, .6, 1.72), (wide * .74, .52, 1.76), (wide * .5, .36, 1.66), (wide * .2, .15, 1.6)]
        slabs(rows[:3], KEYS_, 5)
        slabs(rows[2:], KEY, 5, angle=50)
        lid(wide * .2, .15, 1.6, KEY)
        s = wide / 2.3
        up = lambda px, py: (px * s, py * s, 1.72 + .05 * min(1, (px * px + py * py) * s * s / 2.4))
        flat = lambda q: face([up(*p) for p in q], GLY)
        if kind == "back":                                                          # an arrow that turns round
            arc = [(.15 + .72 * sin(rad(a)), -.02 + .72 * cos(rad(a))) for a in range(0, 181, 20)]
            inner = [(.15 + .40 * sin(rad(a)), -.02 + .40 * cos(rad(a))) for a in range(0, 181, 20)]
            for i in range(9):
                flat([inner[i], inner[i + 1], arc[i + 1], arc[i]])
            flat([(-.45, .38), (.15, .38), (.15, .70), (-.45, .70)]), flat([(-.62, -.74), (.15, -.74), (.15, -.42), (-.62, -.42)])
            flat([(-1.15, .54), (-.42, .02), (-.42, 1.06)])
        else:                                                                       # two triangles: rewind
            for dx in (-.95, .08):
                flat([(dx, 0), (dx + .95, -.72), (dx + .95, .72)])


def keys():
    """Both, as they lie in the hand."""
    box((0, 0, -.25), (9.6, 5., .5), NAVY, .2)
    cap(-2.42, "back", 2), cap(2.42, "rew", -2)


def figure(joints, lean=0.):
    """A cut-out. Every part is a rectangle from one joint to the next, drawn on both sides, and white paper stands out all round it."""
    def bar(a, b, w0, w1, grow=0.):
        (ax, az), (bx, bz) = a, b
        long = math.hypot(bx - ax, bz - az) or 1
        ux, uz = (bx - ax) / long, (bz - az) / long
        ax, az, bx, bz = ax - ux * grow, az - uz * grow, bx + ux * grow, bz + uz * grow
        w0, w1 = w0 / 2 + grow, w1 / 2 + grow
        return [(ax - uz * w0, az + ux * w0), (bx - uz * w1, bz + ux * w1), (bx + uz * w1, bz - ux * w1), (ax + uz * w0, az - ux * w0)][::-1]

    def turned(pts, c, k=1.):
        a = rad(lean)
        return [(c[0] + k * (x * cos(a) - z * sin(a)), c[1] + k * (x * sin(a) + z * cos(a))) for x, z in pts]
    j = joints
    hip, chest, head = j["hip"], j["chest"], j["head"]
    parts = []                                                                      # outline, how deep, material
    for limb, deep, m in (("armB", .10, BLUE), ("legB", .11, BLUE), ("legA", .15, PALE)):
        a, b, c = j[limb]
        wide = .82 if "leg" in limb else .74
        parts += [((a, b, wide + .06, wide), deep, m), ((b, c, wide, wide - .04), deep + .012, m)]
        if "leg" in limb:
            d = math.hypot(c[0] - b[0], c[1] - b[1]) or 1
            e = (c[0] + (c[0] - b[0]) / d * .26, c[1] + (c[1] - b[1]) / d * .26)
            parts.append(((c, e, wide + .06, wide + .10), deep + .02, NAVY))
    parts.append(((hip, chest, 1.45, 1.75), .17, PALE))
    a, b, c = j["armA"]
    arm = [((a, b, .80, .76), .21, PALE), ((b, c, .76, .72), .222, PALE)]
    for (p, q, w0, w1), deep, m in parts + arm:
        front(bar(p, q, w0, w1, .17), -.05, .05, WHITE, 0)
        front(bar(p, q, w0, w1), -deep, deep, m, 0)
    for (p, q, w0, w1), deep, m in arm:                                             # its edge, so that it stands out from the body
        front(bar(p, q, w0, w1, .05), -deep + .02, deep - .02, WHITE, 0)
    mid = lambda u: (hip[0] + (chest[0] - hip[0]) * u, hip[1] + (chest[1] - hip[1]) * u)
    front(bar(mid(.50), mid(.98), .30, .16), -.18, .18, NAVY, 0)                    # tie, belt
    front(bar(mid(.02), mid(.10), 1.46, 1.48), -.18, .18, NAVY, 0)
    box_ = [(-.62, -.55), (.62, -.55), (.62, .5), (-.62, .5)]
    front(turned(box_, head), -.17, .17, PALE, 0), front(turned([(-.79, -.72), (.79, -.72), (.79, .6), (-.79, .6)], head), -.05, .05, WHITE, 0)
    dome = [(.98, .22), (.98, .36), (.74, .42), (.66, .78), (.38, 1.02), (0, 1.1), (-.38, 1.02), (-.66, .78), (-.74, .42), (-.90, .36), (-.90, .22)]
    front(turned(dome[::-1], head), -.24, .24, NAVY, 0)
    front(turned([(x * 1.16, .14 + (z - .2) * 1.14) for x, z in dome][::-1], head), -.05, .05, WHITE, 0)
    for x in (.02, .36):                                                            # it looks where it runs, and does not like it
        front(turned([(x, -.2), (x + .13, -.2), (x + .13, .08), (x, .08)], head), -.185, .185, NAVY, 0)
    front(turned([(.02, -.38), (.46, -.34), (.46, -.27), (.02, -.31)], head), -.185, .185, NAVY, 0)


RUNA = dict(hip=(0, 2.05), chest=(.62, 3.75), head=(1.08, 4.62), armB=((.72, 3.55), (1.55, 2.95), (2.25, 3.65)), armA=((.30, 3.55), (-.72, 3.05), (-1.25, 2.15)), legB=((-.15, 2.0), (-.62, 1.10), (-1.75, 1.35)), legA=((.25, 2.0), (1.28, 1.72), (1.42, .62)))
RUNB = dict(hip=(0, 1.95), chest=(.5, 3.7), head=(.92, 4.58), armB=((.5, 3.5), (.2, 2.55), (.95, 2.05)), armA=((.35, 3.5), (1.1, 2.75), (1.95, 2.9)), legB=((.0, 1.9), (.55, 1.05), (-.25, .42)), legA=((.05, 1.9), (-.45, .98), (-1.45, .62)))
FALL = dict(hip=(-.9, 1.15), chest=(.75, 1.0), head=(1.75, 1.55), armB=((.7, 1.15), (1.7, .85), (2.75, 1.25)), armA=((.6, .9), (1.6, .42), (2.7, .40)), legB=((-.95, 1.35), (-1.9, 1.75), (-2.65, 2.65)), legA=((-1.0, 1.0), (-2.1, .85), (-3.1, .45)))
STAND = dict(hip=(0, 2.1), chest=(0, 3.85), head=(0, 4.75), armB=((-1.15, 3.6), (-1.35, 2.75), (-1.3, 1.95)), armA=((1.15, 3.6), (1.38, 2.75), (1.34, 1.95)), legB=((-.47, 2.0), (-.50, 1.1), (-.52, .30)), legA=((.47, 2.0), (.50, 1.1), (.52, .30)))


def dashed():
    """Where somebody was: a line of dashes round them, and nothing in it. Two rows of it, so that it has a back."""
    shape = [(-.95, .05), (-.08, .05), (-.08, 1.75), (.08, 1.75), (.08, .05), (.95, .05), (1.0, 1.9), (1.06, 2.0), (1.06, 1.55), (1.78, 1.55), (1.72, 3.85), (1.1, 4.0), (.72, 4.05), (.74, 4.9), (1.02, 4.95), (1.0, 5.15), (.74, 5.2), (.55, 5.62), (.22, 5.86)]
    left = [(-x, z) for x, z in shape[::-1] if abs(x) > .09 or z > 2]
    line = shape[5:] + left + [(-.95, .05), (-.08, .05), (-.08, 1.75), (.08, 1.75), (.08, .05), (.95, .05)]
    way, pts = 0., []
    step, full = .44, .27
    for (ax, az), (bx, bz) in zip(line, line[1:]):
        long = math.hypot(bx - ax, bz - az)
        if long < .01:
            continue
        ux, uz = (bx - ax) / long, (bz - az) / long
        s = -(way % step)
        while s < long:
            p, q = max(0, s), min(long, s + full)
            if q - p > .05:
                a, b = (ax + ux * p, az + uz * p), (ax + ux * q, az + uz * q)
                front([(a[0] - uz * .075, a[1] + ux * .075), (b[0] - uz * .075, b[1] + ux * .075), (b[0] + uz * .075, b[1] - ux * .075), (a[0] + uz * .075, a[1] - ux * .075)][::-1], -.07, .07, GLOW, 0)
            s += step
        way += long


def crumpled():
    ico((0, 0, .72), (.78, .72, .74), BALL, 3, .55, 2.3, flat=True, seed=5)


def board():
    """A piece of a crate, 3 long, torn at both ends."""
    q = np.random.default_rng(8)
    top = [(-1.5 + q.uniform(-.25, .2), y) for y in np.linspace(-.42, .42, 6)]
    end = [(1.5 + q.uniform(-.35, .3), y) for y in np.linspace(.42, -.42, 7)]
    with at((0, 0, -.1)):
        plate((top + end)[::-1], .2, WOOD, b=.02, seg=1)
    for x in (-.85, .9):
        lathe([(.09, .1), (.08, .14), (0, .15)], GLY, (x, .18, 0), n=6)


MODELS = {"GearUndoKeys": keys, "GearUndoKeyA": lambda: cap(0, "back"), "GearUndoKeyB": lambda: cap(0, "rew"),
          "GearUndoRunA": lambda: figure(RUNA, -14), "GearUndoRunB": lambda: figure(RUNB, -10), "GearUndoFall": lambda: figure(FALL, 22), "GearUndoStand": lambda: figure(STAND),
          "GearUndoDots": dashed, "GearUndoBall": crumpled, "GearUndoBoard": board}
