"""What grows where a place and a problem clash: a row of basalt over a stream, cooled lava, a mud hole with flowers, a hole in the ice, a floe, and a
drop of water that hangs in the air. Everything round is five to each side. Z up, the floor is 0."""
import numpy as np
from gearkit import *  # noqa: F403

BAS, BASD, SEAM = "gbas:meet", "gbasD:meet", "gbasG:meet"
MUD, MUDW, ICE, SNOW = "gmud:meet", "gmudW:meet", "gice:meet", "gsnow:meet"
LEAF, GOLD, PINK, HEART, DROP = "gleaf:meet", "gpetY:meet", "gpetP:meet", "gheart:meet", "gdrop:meet"


def plate(line, top, foot, rim=.14, tilt=(0., 0.), m=BAS, md=BASD):
    """A stone with a round shoulder. line: its outline, anticlockwise."""
    line = [np.array(p, float) for p in line]
    mid = np.mean(line, 0)
    def row(k, z):
        return [(*(mid + (p - mid) * k), z + (p[0] - mid[0]) * tilt[0] + (p[1] - mid[1]) * tilt[1]) for p in line]
    r = float(np.mean([np.linalg.norm(p - mid) for p in line]))
    rows = [row(.90, foot), row(1., foot + (top - foot) * .5), row(1., top - rim), row(1 - rim * .45 / r, top - rim * .3), row(1 - rim * 1.15 / r, top)]
    grid(rows[:3], md, 28, closed=True), grid(rows[2:], m, 50, closed=True), face(rows[-1], m)


def row_():
    """Hexagons side by side, eleven wide and 3.2 long. Rows follow each other without a seam."""
    q = np.random.default_rng(4)
    R = 1.06
    for j in range(2):
        for i in range(6):
            x, y = -4.6 + 1.84 * i + (.92 if j else 0) - .45, -.8 + 1.6 * j
            r = R * q.uniform(.84, .92)
            line = [(x + r * sin(pi / 3 * k) * q.uniform(.95, 1.02), y - r * cos(pi / 3 * k) * q.uniform(.95, 1.02)) for k in range(6)]
            plate(line, q.uniform(-.10, .14), -1.3, .16, (q.uniform(-.05, .05), q.uniform(-.05, .05)))


def crust():
    """Cooled lava: fat plates on a round patch."""
    q = np.random.default_rng(9)
    def cut(line, p, n):                                             # keeps what lies before the line through p
        out = []
        for a, b in zip(line, line[1:] + line[:1]):
            da, db = np.dot(a - p, n), np.dot(b - p, n)
            if da <= 0: out.append(a)
            if da * db < 0: out.append(a + (b - a) * da / (da - db))
        return out
    seeds = [np.array((q.uniform(-.35, .35), q.uniform(-.35, .35)))]
    for r, n in ((2.0, 5), (3.9, 9)):
        t = q.uniform(0, 6)
        seeds += [np.array((r * cos(t + 2 * pi * i / n + q.uniform(-.14, .14)), r * sin(t + 2 * pi * i / n + q.uniform(-.14, .14)))) * q.uniform(.92, 1.06) for i in range(n)]
    for i, s in enumerate(seeds):
        line = [np.array((5 * cos(t) * (1 + .035 * sin(3 * t + 1)), 5 * sin(t) * (1 + .03 * sin(5 * t)))) for t in np.linspace(0, 2 * pi, 30, endpoint=False)]
        for j, o in enumerate(seeds):
            if i != j:
                line = cut(line, (s + o) / 2, (o - s) / np.linalg.norm(o - s))
        mid = np.mean(line, 0)
        line = [p + (mid - p) / max(.4, np.linalg.norm(mid - p)) * .11 for p in line]
        keep = [line[0]]
        for p in line[1:]:
            if np.linalg.norm(p - keep[-1]) > .34 and np.linalg.norm(p - keep[0]) > .3: keep.append(p)
        plate(keep, .42 + q.uniform(-.07, .1) + .14 * (1 - np.linalg.norm(mid) / 5), -.1, .17, (q.uniform(-.03, .03), q.uniform(-.03, .03)))


def mud():
    """A hole with a fat wet rim. Its middle is flat, the game lets bubbles rise there."""
    q = np.random.default_rng(3)
    balls = []
    for i in range(21):
        t, r = 2 * pi * i / 21 + q.uniform(-.06, .06), q.uniform(.48, .72)
        balls.append(S.ball((4.35 * cos(t) * q.uniform(.97, 1.03), 4.35 * sin(t) * q.uniform(.97, 1.03), .05), (r * 1.25, r * 1.25, r)))
    S.sculpt(S.join(*balls, k=.22), (-5.6, -5.6, -.06), (5.6, 5.6, 1.1), MUD, 2100, 130)
    rings = [[(r * cos(t), r * sin(t), .10) for t in np.linspace(0, 2 * pi, 40, endpoint=False)] for r in (4.3, 3.1, 1.9, .8)]
    grid(rings, MUDW, 60, closed=True), face(rings[-1], MUDW)


def flower(petal):
    """About 1.3 high, with leaves at its foot."""
    q = np.random.default_rng(5)
    turnery([(.0, 0), (.055, 0), (.045, .5), (.05, .98), (0, 1.)], LEAF, 7)
    for t, long in ((.3, .95), (2.3, .8), (4.1, 1.05), (5.4, .7)):
        out = []
        for i in range(5):
            s = i / 4
            w = .19 * sin(pi * min(1, s * .86 + .13)) * (1 if i < 4 else .1)
            p = np.array((cos(t) * long * s, sin(t) * long * s, .08 + .62 * sin(pi * s * .62) * (1 - .3 * s)))
            n = np.array((-sin(t), cos(t), 0))
            out.append([tuple(p - n * w), tuple(p - np.array((0, 0, .05))), tuple(p + n * w)])
        grid(out, LEAF, 60), grid([r[::-1] for r in out], LEAF, 60)
    shape = [S.ball((.33 * cos(2 * pi * i / 5), .33 * sin(2 * pi * i / 5), 1.07), (.235, .235, .12)) for i in range(5)]
    S.sculpt(S.join(*shape, k=.05), (-.7, -.7, .85), (.7, .7, 1.3), petal, 520, 70)
    S.sculpt(S.ball((0, 0, 1.13), (.19, .19, .15)), (-.3, -.3, .9), (.3, .3, 1.35), HEART, 120, 30)


def hole():
    """The edge of a hole in the ice: broken blocks with snow on them. The water in it belongs to the game."""
    q = np.random.default_rng(21)
    t = 0
    edge = []
    while t < 2 * pi - .22:
        w = q.choice([.26, .40, .62, .85]) * q.uniform(.9, 1.1)
        edge.append((t, min(t + w, 2 * pi)))
        t += w
    for a, b in edge:
        r0, r1, high = q.uniform(3.55, 4.3), q.uniform(5.0, 5.9), q.uniform(.26, .66)
        n = max(2, round((b - a) / .2))
        out = [(r1 * k * cos(t_), r1 * k * sin(t_)) for t_, k in ((a + .008 + (b - a - .016) * i / n, q.uniform(.93, 1.05)) for i in range(n + 1))]
        back = [(r0 * k * cos(t_), r0 * k * sin(t_)) for t_, k in ((a + .012 + (b - a - .024) * i / n, q.uniform(.93, 1.06)) for i in range(n + 1))]
        line = out + back[::-1]
        plate(line, high, -.5, .2, (q.uniform(-.04, .04), q.uniform(-.04, .04)), SNOW, ICE)


def floe():
    """A melted slab: a soft cushion of snow that hangs over its blue side in wide drips."""
    n = 40
    def row(k, z, drip=0.):
        out = []
        for i in range(n):
            t = 2 * pi * i / n
            r = k * (1 + .07 * sin(2 * t + .6) + .075 * sin(5 * t + 1.2))
            out.append((1.16 * r * cos(t), .96 * r * sin(t), z - drip * (.5 + .5 * sin(8 * t + .4)) ** 1.6))
        return out
    lip = row(1.05, .0, .20)
    grid([row(.84, -.45), row(.92, -.2), row(.97, .02)], ICE, 40, closed=True)
    grid([row(.95, .02, .16), lip, row(1.06, .14), row(.99, .27), row(.84, .335), row(.45, .35)], SNOW, 70, closed=True), face(row(.45, .35), SNOW)


def drop():
    """Water without weight: nearly a ball, its skin pulled in and out."""
    balls = [S.ball((0, 0, 0), (3.5, 3.5, 3.4)), S.ball((2.1, -.7, 1.3), (2.6, 2.5, 2.6)), S.ball((-2.1, 1.1, -1.2), (2.5, 2.6, 2.5)), S.ball((-1.7, -1.9, 1.6), (2.3, 2.3, 2.2)), S.ball((1.2, 2.2, -1.5), (2.4, 2.4, 2.4)), S.ball((.9, -1.5, -2.2), (2.2, 2.2, 2.1))]
    S.sculpt(S.join(*balls, k=1.4), (-5.4, -5.4, -5.4), (5.4, 5.4, 5.4), DROP, 2000, 90)


MODELS = {"GearMeetRow": row_, "GearMeetCrust": crust, "GearMeetMud": mud, "GearMeetFlowerA": lambda: flower(GOLD), "GearMeetFlowerB": lambda: flower(PINK), "GearMeetHole": hole, "GearMeetFloe": floe, "GearMeetDrop": drop}
