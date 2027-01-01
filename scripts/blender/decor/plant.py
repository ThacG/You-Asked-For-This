"""Where the leaves of the desk plant are. Blender builds them from this and the brush finds their veins with it."""
from math import cos, pi, radians, sin

LEAVES = (  # angle around the pot (0 front, positive right), how far out its foot is, height of the foot, length, half width, lean from upright, droop, how far it turns its face to the front
    (-74, 1.35, 5.7, 4.0, 1.3, 56, 1.0, 52), (76, 1.3, 5.9, 4.0, 1.25, 52, .95, 52), (172, .15, 6.3, 4.7, 1.6, 10, -.25, 0), (-52, 1.45, 4.7, 3.3, 1.22, 78, .95, 40),
    (55, 1.4, 5.0, 3.3, 1.22, 74, .95, 40), (-150, .7, 6.1, 3.7, 1.2, 30, .5, 0), (128, 1.2, 5.2, 3.1, 1.05, 62, .9, 20))


def width(t, w):
    return w * max(.03, sin(pi * min(1, t ** .8 * .985 + .012)) ** .75)


def rows(leaf, n=7, across=(-1, -.55, 0, .55, 1)):
    """Points of a leaf from its foot to its tip, in the space of the model."""
    a, out, z, ln, w, lean, droop, face = leaf
    l, r, c, s = radians(lean), radians(face) * (1 if a > 0 else -1), cos(radians(a)), sin(radians(a))
    done = []
    for i in range(n):
        t = i / (n - 1)
        q, half = l + droop * t * t, width(t, w)
        y, h = -out - ln * t * sin(l + droop * t * t * .45), z + ln * t * cos(l + droop * t * t * .45)
        row = []
        for k in across:
            x, up = k * half * cos(r), k * half * sin(r) + abs(k) * half * .28        # to the side, and towards the upper side of the leaf
            px, py, pz = x, y + cos(q) * up, h + sin(q) * up
            row.append((px * c - py * s, px * s + py * c, pz))
        done.append(row)
    return done
