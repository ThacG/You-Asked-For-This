"""Torn walls and roofs: the edges of a hole and what flies out of it. Z up, -Y front, one stud per unit.

BOSSDESK=assets/.local/CapsuleRun/Smash and ../Shop. EdgeWall and EdgeRoof go with the shop pieces, the chunks with the smash pieces.
EdgeWall stands at the end of a 16 high wall and reaches into the hole along -Y. EdgeRoof hangs at the rim of a 10 wide roof tile, z = 0 is
the underside of the roof, and reaches in along -Y. Both can be stretched along Z or X a little.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"))
from kit import *  # noqa: F403


def rebar(pts, r=.09):
    sweep(soft([Vector(p) for p in pts], .25, 2), r, "copper", 5)


def lump(c, s, m, seed, rot=(0, 0, 0)):
    """A broken block: a box whose corners all moved a little."""
    r = random.Random(seed)
    bm = bmesh.new()
    vs = [bm.verts.new((c[0] + s[0] * (x + r.uniform(-.16, .16)), c[1] + s[1] * (y + r.uniform(-.16, .16)), c[2] + s[2] * (z + r.uniform(-.16, .16))))
          for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)]
    for f in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)):
        bm.faces.new([vs[i] for i in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bevel(bm, min(s) * .1, 1)
    if any(rot):
        bmesh.ops.rotate(bm, cent=c, matrix=Euler(tuple(map(rad, rot))).to_matrix(), verts=bm.verts)
    emit(bm, m, flat=True)


def edge_wall():
    r, z, k = random.Random(4), 0, 0
    while z < 15.9:                                          # courses of broken blocks, some gone, some hanging on
        h = min(r.uniform(1.3, 2.1), 16 - z)
        out = r.choice([.5, 1.1, 1.7, .8, 2.3]) * (1.15 if z < 4 else 1)
        lump((0, -out / 2 + .25, z + h / 2), (1.02, out + .5, h * .97), "stoneD" if k % 3 else "stone", k)
        if k % 2:
            lump((.02, -out - .1, z + h * .5), (.7, .8, h * .5), "stone", k + 40, (0, 0, r.uniform(-20, 20)))
        z, k = z + h, k + 1
    for z, l in ((3.1, 2.7), (6.4, 3.2), (9.7, 2.5), (12.9, 3)):
        for x in (-.24, .24):
            rebar([(x, 0, z), (x, -l * .6, z + .05), (x * 2.2, -l, z - r.uniform(.1, .7))], .08)
    return {"ground": 0}


def edge_roof():
    r = random.Random(9)
    x, k = -5, 0
    while x < 4.95:
        w = min(r.uniform(1, 1.9), 5 - x)
        out = r.choice([.3, .9, 1.5, .6, 2])
        lump((x + w / 2, -out / 2 + .2, .45 - r.uniform(0, .2)), (w * .97, out + .4, 1), "charcoal" if k % 3 else "gunmetal", k + 9)
        x, k = x + w, k + 1
    for x, w, d in ((-3.4, 1.5, 2.6), (.4, 1.9, 3.4), (3.3, 1.2, 2.1)):  # torn sheets that hang down
        plate([(-w / 2, 0), (w / 2, 0), (w * .36, -d * .6), (w * .1, -d), (-w * .3, -d * .75)], .08, "steel", (x, -.5, .1), (62 + 14 * sin(x), 0, 5 * x), b=0)
    for x, l in ((-4.2, 3), (-1.6, 2.2), (2, 2.8), (4.4, 2)):
        rebar([(x, .2, .4), (x, -1.4, .4), (x + .3, -l, -.7), (x + .35, -l - .1, -1.7)], .09)
    sweep(soft([Vector((1.4, 0, .3)), Vector((1.4, -1.2, .1)), Vector((1.5, -1.5, -2.2)), Vector((1.2, -1.2, -4.6))], .4, 2), .11, "ink", 5)  # a cable
    return {"ground": None}


def chunk(seed, s, bars=2):
    def make():
        r = random.Random(seed)
        lump((0, 0, 0), s, "stoneD", seed)
        lump((s[0] * .16, s[1] * .1, s[2] * .36), (s[0] * .62, s[1] * .7, s[2] * .5), "stone", seed + 3, (0, 0, 14))
        for _ in range(bars):
            y, z = r.uniform(-.3, .3) * s[1], r.uniform(-.2, .3) * s[2]
            rebar([(0, y, z), (s[0] * .55, y, z), (s[0] * .85, y + .2, z + r.uniform(-.4, .5))], .07)
        return {"ground": None}
    return make


def sheet():
    """Corrugated roofing, folded once."""
    for k in range(7):
        y = -1.8 + .6 * k
        box((-1.1, y, .28), (2.3, .34, .1), "steel", 0, (0, 14, 0)), box((1.1, y, .28), (2.3, .34, .1), "steel", 0, (0, -14, 0))
        box((-1.1, y + .3, .16), (2.3, .3, .1), "gunmetal", 0, (0, 14, 0)), box((1.1, y + .3, .16), (2.3, .3, .1), "gunmetal", 0, (0, -14, 0))
    return {"ground": None}


def beam():
    """The end of a roof girder."""
    for s in (-1, 1):
        box((0, 0, s * .5), (5.4, .9, .14), "darkred", 0)
    box((0, 0, 0), (5.2, .14, .9), "darkred", 0)
    lump((2.8, 0, 0), (.7, .7, .9), "gunmetal", 5, (0, 0, 20))
    return {"ground": None}


def wreck_rubble():
    """What is left lying where a wall stood, 12 by 6."""
    r = random.Random(12)
    for k in range(24):
        a, d = r.uniform(0, 2 * pi), r.uniform(0, 1) ** .7
        s = r.uniform(.7, 2.3) * (1.25 - d * .6)
        lump((cos(a) * d * 5.2, sin(a) * d * 2.3, s * .2), (s, s * .8, s * .55), "stone" if k % 3 == 0 else "stoneD", k, (r.uniform(-18, 18), r.uniform(-18, 18), r.uniform(0, 90)))
    for x in (-3, 1, 3.6):
        rebar([(x, -.6, .3), (x + .7, .2, .9), (x + 1.5, .9, 1.9)], .08)
    return {"ground": 0}


MODELS = {"EdgeWall": edge_wall, "EdgeRoof": edge_roof, "ChunkWallA": chunk(1, (2.2, 1.6, 1.5)), "ChunkWallB": chunk(2, (1.4, 1.2, 1), 1), "ChunkWallC": chunk(3, (3.2, 1.9, 1.3), 3),
          "ChunkSheet": sheet, "ChunkBeam": beam, "WreckRubble": wreck_rubble}

if __name__ == "__main__":
    run(MODELS)
