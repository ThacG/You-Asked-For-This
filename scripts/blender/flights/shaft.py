"""The stairs of the old mine: a squared log holds every step, worn stone slabs lie behind it. Rope and lanterns along the side."""
import json
import os
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
from flightkit import *  # noqa: F403,E402
sys.path.insert(1, str(HERE.parent / 'cavern'))
import cave  # noqa: E402
from cave import (timber, rope, sag, lantern, bolt, beam, coil, crack, ROCKL, PALED, GRIT, WOOD, WOODD, WOODL, IRON, IRONL)  # noqa: E402

BLACK = "cblack:timbers"
u = rnd.uniform


def slabs(x0, x1, n):
    """Uneven joints between the stones of one step."""
    cuts = [x0] + sorted(x0 + (x1 - x0) * (k + u(-.24, .24)) / n for k in range(1, n)) + [x1]
    return list(zip(cuts, cuts[1:]))


def mine():
    [q.clear() for q in (cave.TIPS, cave.CRACKS, cave.ROPES, cave.GLOWS, cave.CAPS)]
    for i, y0, y1, z in steps():
        flat(-IN, IN, y0 + .5, y1 + .2, z - .16, BLACK)
        m = (WOOD, WOODL, WOOD, WOODD)[(i * 7 + i // 3) % 4]
        timber((0, y0 + .4, z - .5), (2 * IN - .02, .72, .98), m, .09, wild=0 if i == N else .012, cuts=1)
        for a, b in slabs(-IN, IN, 3 + (i % 3 == 0)):
            top = z - u(0, .035)
            span(a + .04, b - .04, y0 + .72, y1 + .06, z - .34, top, rnd.choice((ROCKL, ROCKL, PALED, GRIT, GRIT)), .09)
        for x in (-6.9, 6.9) if i % 2 else ():                                                 # spikes that hold the log
            bolt(x + u(-.2, .2), y0 + .05, z - .5, .17, IRONL)
        if i % 3 == 0:
            x = u(-5, 4)
            crack([(x, y0 + .03, z - .35), (x + 1.2, y0 + .03, z - .42), (x + 2.4, y0 + .03, z - .38)], .03)
    string(WOODD, None, .2)
    top = at_nose(HIGH - 3.0)
    for s in sides:
        x = s * MID
        a, b = -14.6, at_nose(17.6)
        for k in range(4):                                                    # the wall beam, in four lengths with an iron strap at each joint
            p, q = a + (b - a) * k / 4, a + (b - a) * (k + 1) / 4
            beam((x, p + .03, nose(p) + .0), (x, q - .03, nose(q) + .0), .6, .66, (WOOD, WOODL)[k % 2], .08)
            if k:
                with at((x, p, nose(p)), (SLOPE, 0, 0)):
                    B((0, 0, 0), (.66, .8, .7), IRON, .05)
        ys = [-15.45 + (top + 15.45) * k / 4 for k in range(5)]
        for k, y in enumerate(ys):
            low = 0 if k == 0 else nose(y) - .3
            timber((x, y, (low + nose(y) + 2.9) / 2), (.62, .72, nose(y) + 2.9 - low), (WOODL, WOOD)[k % 2], .09, wild=.02, cuts=1)
            coil(x, y, nose(y) + 2.2, .38, 2, .1, .72) if k == 0 else None
            B((x, y, nose(y) + 2.95), (.66, .78, .16), IRON, .04)
        for h, r in ((2.25, .13), (1.35, .1)):
            for p, q in zip(ys, ys[1:]):
                rope(sag((x, p + .3, nose(p + .3) + h), (x, q - .3, nose(q - .3) + h), .34, 5), r, k=5, gap=9)
        for y in (ys[1], ys[3]):                                              # small lanterns on the inside of a post
            beam((x, y - .3, nose(y) + 2.75), (x, y - 1.05, nose(y) + 2.75), .16, .2, IRON, .03)
            lantern(x, y - .9, nose(y) + 2.72, .42)
    # below: planks on crooked beams, two props of iron and a lantern
    y0, y1 = -DEEP / 2 + THICK * RUN, DEEP / 2 - .02
    face([(-IN, y1, HIGH - THICK), (IN, y1, HIGH - THICK), (IN, y0, 0), (-IN, y0, 0)], BLACK)
    for z0, m in ((HIGH - THICK - .02, WOOD), (HIGH - THICK + .62, WOODL)):
        span(-IN, IN, y1 - .22, y1, z0, z0 + .58, m, .06)
    n = 9
    for k in range(n):                                                        # planks along the slope
        x0, x1 = -IN + 2 * IN * k / n, -IN + 2 * IN * (k + 1) / n
        along((x0 + x1) / 2 + u(-.02, .02), -13.1 + u(0, .3), 15.6, x1 - x0 - .07, u(.12, .2), (WOODD, WOOD, WOODD, WOOD, WOODL)[(k * 3) % 5], .05)
    for k, y in enumerate((-8.6, -2.4, 3.8, 10.0, 14.6)):
        with under(y):
            timber((0, 0, -.5), (2 * IN, 1.05, .95), (WOOD, WOODL)[k % 2], .1, (0, 0, u(-1, 1)), .04, 2)
            for x in (-6.2, 6.2):
                B((x, 0, -.52), (.5, 1.16, 1.02), IRON, .05)
    for s in sides:
        along(s * 7.3, -11.4, 15.2, .95, .7, WOODD, .1)
    for y, x in ((1.0, 0),):
        lantern(x, 3.8, soffit(3.8) - 1.0, 1.0)


MINE = {"FlightMine": mine}


def marks(name, out):
    """Where the ropes, cracks and lights are. The cavern's own surfaces paint strands, splits and a warm glow there."""
    turn = lambda v: [round(float(v[0]), 3), round(float(v[2]), 3), round(float(-v[1]), 3)]
    data = {"tips": [], "caps": [], "cracks": [[turn(q[:3]) + [q[3]] for q in line] for line in cave.CRACKS],
            "ropes": [[turn(q) for q in line] + [r] for line, r in cave.ROPES], "glows": [turn(q[:3]) + [q[3]] for q in cave.GLOWS]}
    where = Path(out).parent / 'marks'
    where.mkdir(parents=True, exist_ok=True)
    (where / (name + '.json')).write_text(json.dumps(data))
