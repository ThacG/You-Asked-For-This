"""What passes behind the glass of the station: a big ringed planet and rocks. Nearly flat, because it stands in the wall between pane and frame."""
from hallkit import *  # noqa: F403
from hallkit import face, rnd, cos, sin, pi, Vector

LIGHTS = 7
BAND = (3, 1, 1, 4, 2, 2, 0, 4, 1, 4, 2, 0, 0, 2, 4)  # the stripes from the south pole to the north pole
FLAT = .012


def planet():
    r, tilt = 12.0, rad(17)
    light = Vector((-.55, -.62, .56)).normalized()

    def turn(x, z):
        return x * cos(tilt) - z * sin(tilt), x * sin(tilt) + z * cos(tilt)

    def ringed(a0, a1, y):
        n = 40
        for r0, r1, m in ((14.2, 15.6, 0), (15.6, 16.0, 1), (16.0, 18.2, 2), (18.5, 19.3, 1)):
            for i in range(n):
                a, b = (a0 + (a1 - a0) * k / n for k in (i, i + 1))
                face([(p[0], y, p[1]) for p in (turn(q * cos(c), q * .2 * sin(c)) for q, c in ((r0, a), (r1, a), (r1, b), (r0, b)))], f"shring{m}:coat")

    # the far half of the ring, the ball, the near half
    ringed(0, pi, -.02)
    rows, cols = 30, 32
    for i in range(rows):
        for j in range(cols):
            spots = []
            for a, b in ((i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)):
                p, t = -pi / 2 + pi * a / rows, pi * b / cols
                spots.append(Vector((-cos(p) * cos(t), -cos(p) * sin(t), sin(p))))
            mid = sum(spots, Vector()) / 4
            mid.normalize()
            x, z = turn(mid.x, mid.z)
            lit = max(0, min(1, Vector((x, mid.y, z)).dot(light) * .62 + .42))
            level = min(LIGHTS - 1, int(lit * LIGHTS))
            band = BAND[int((mid.z * .5 + .5) * len(BAND) * .999)]
            pts = []
            for s in spots:
                x, z = turn(s.x * r, s.z * r)
                pts.append((x, -.06 + s.y * r * FLAT, z))
            pts = [p for k, p in enumerate(pts) if (Vector(p) - Vector(pts[k - 1])).length > .01]
            if len(pts) > 2:
                face(pts, f"shpl{band}{max(0, level)}:coat")
    ringed(pi, 2 * pi, -.32)


def rocks():
    for x, z, s in ((-13, -3, 1.0), (-8.5, 4.5, 1.5), (-3, -5, 2.6), (1.5, 6, 1.2), (6, 1, 3.4), (11, 6.5, 1.8), (13, -4.5, 2.0), (3, -1.5, .7)):
        n = 9
        rim = [(x + cos(2 * pi * k / n) * s * rnd.uniform(.8, 1.1), z + sin(2 * pi * k / n) * s * rnd.uniform(.7, 1)) for k in range(n)]
        core = [(x + (a - x) * .5 - s * .12, z + (b - z) * .5 + s * .14) for a, b in rim]
        for k in range(n):
            j = (k + 1) % n
            a = 2 * pi * (k + .5) / n
            m = "shrock%d:coat" % (0 if cos(a - 2.3) > .45 else 1 if cos(a - 2.3) > -.4 else 2)
            face([(rim[k][0], -.04, rim[k][1]), (rim[j][0], -.04, rim[j][1]), (core[j][0], -.3, core[j][1]), (core[k][0], -.3, core[k][1])], m)
        face([(a, -.3, b) for a, b in core], "shrock0:coat")
        face([(x + s * (.2 + .16 * cos(2 * pi * k / 7)), -.32, z + s * (.1 + .13 * sin(2 * pi * k / 7))) for k in range(7)], "shrock2:coat")


TABLE = {"RingPlanet": planet, "SpaceRocks": rocks}
