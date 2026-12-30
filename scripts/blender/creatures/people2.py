"""Second shift. Build with boss_desk/make.sh build ../creatures/people2.py [piece names].

One stud per unit, looking down -Y. Each callable emits one rigid mesh in bind
space. Only the loose props have their own origins. No scene edits on import.
"""
import os
import sys

import bmesh
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from people import (HIP, KNEE, SHOULDER, ELBOW, MOUTH, NECK, piece, skin, upper,
                    thigh, shin, torso, neck, tie, eye, ragged)
from kit import (UPRIGHT, TRIS, at, ball, box, cyl, emit, ico, lathe, loft, plate,
                 run, sweep, sin, cos, rad, pi)


SIDES = (-1, 1)
BONE = "cream"


def figure(name, body, head, jaw, arm, forearm, leg, lower):
    parts = {name + "Body": body, name + "Head": head, name + "Jaw": jaw}
    for part, fn in (("Arm", arm), ("Fore", forearm), ("Leg", leg), ("Shin", lower)):
        for s, suffix in ((1, "L"), (-1, "R")):
            parts[name + part + suffix] = partial(fn, s)
    return parts


def front(points, y, depth, mat, bevel=0):
    plate(points, depth, mat, (0, y, 0), UPRIGHT, bevel, 1)


def rings(rows, mat, n=10, x=0):
    """Rows of z, radius across, radius in depth, and optional fore/aft offset."""
    skin([(x, offset[0] if offset else 0, z, w, d) for z, w, d, *offset in rows],
         mat, n=n, angle=55)


def band(c, r, h, mat, depth=1, n=10):
    lathe([(r * .88, -h / 2), (r, -h * .32), (r, h * .32), (r * .88, h / 2)],
          mat, c, n=n, scale=(1, depth, 1))


def spike(a, b, r, mat, tip=.016, k=6):
    sweep([a, b], [r, tip], mat, k)


def clip(c, rot, scale, mat):
    # Open wire, including the return on the inside of the clip.
    with at(c, rot, scale):
        sweep([(x, 0, z) for x, z in ((-.12, .08), (-.12, -.18), (-.07, -.25),
               (.06, -.25), (.12, -.18), (.12, .17), (.06, .25), (-.04, .25),
               (-.075, .18), (-.075, -.12), (0, -.17), (.05, -.12), (.05, .08))],
              .028, mat, 4)


def brow(s, x, y, z, mat="ink", tilt=-22, w=.63):
    with at((s * x, y, z), (0, s * tilt, s * 18)):
        front([(-w / 2, -.068), (w / 2, -.068), (w * .38, .09), (-w * .35, .09)],
              .09, .19, mat, .025)


def bite(up, count=4, depth=.9, width=.18, length=.15, fangs=False):
    """An arc of tapered teeth on either side of the lip line."""
    for i in range(count):
        u = i - (count - 1) / 2
        fang = fangs and i in (0, count - 1)
        z = MOUTH + .055 if up else 4.28
        with at((u * (width + .018), -depth + u * u * .029, z),
                (0, 0, u * 12), (1, 1, -1 if up else 1)):
            if fang:
                spike((0, 0, 0), (0, -.035, length * 1.85), width * .59, BONE)
            else:
                w = width / 2
                front([(-w, 0), (w, 0), (.8*w, length), (-.8*w, length)], .076, .14, "ceramic")


def shell(rows, a0, a1, n, mats, thick=.12):
    """An open coat: rows of z, half width, half depth, y. Angles run from a0 to a1, 0 is the front. The inside gets the second material."""
    bm = bmesh.new()
    grid = []
    for z, w, d, y in rows:
        row = []
        for i in range(n + 1):
            a = rad(a0 + (a1 - a0) * i / n)
            row.append([bm.verts.new(((w - t) * sin(a), y - (d - t) * cos(a), z)) for t in (0, thick)])
        grid.append(row)
    for a, b in zip(grid, grid[1:]):
        for k in (0, 1):
            for i in range(n):
                bm.faces.new((a[i][k], a[i+1][k], b[i+1][k], b[i][k])).material_index = k
        for i in (0, -1):
            bm.faces.new((*a[i], *b[i][::-1])).material_index = 0
    for row in (grid[0], grid[-1]):
        for a, b in zip(row, row[1:]):
            bm.faces.new((*a, *b[::-1])).material_index = 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, mats, 40)


def grin(mat, width=.81, depth=.91, low=4.04, tongue=True):
    # A cupped lower lip. The dark throat extends into the skull behind the
    # teeth, keeping the backdrop out of the mouth as the jaw rotates.
    rings([(low, width*.5, depth*.48, -.12), (4.17, width*.86, depth*.81, -.09),
           (4.3, width, depth), (4.34, width*.94, depth*.95)], mat, 12)
    rings([(4.29, width*.93, depth*.94), (4.56, width*.97, depth*.91),
           (4.75, width*.88, depth*.79), (5.01, width*.64, depth*.49)], "ink", 12)
    shell([(4.2, width*.9, depth*.86, -.07), (4.36, width*1.03, depth*1.02, 0), (4.78, width*1.05, depth*1.0, .01)], 78, 282, 7, [mat, "ink"], .06)
    for s in SIDES:
        sweep([(s*width*.7, -depth*.61, 4.21), (s*width*.88, -depth*.43, 4.45),
               (s*width*.96, -.13, 4.74)], [.122, .105, .105], mat, 6)
    if tongue:
        ball((0, -depth*.86, 4.325), (.26, .1, .078), "pink", n=6)


def glove(s, mat, size=1, x=1.34, z=1.85, tips=None):
    """Three curled fingers and an opposed thumb, in a relaxed C."""
    with at((s*x, -.08, z), scale=(size*s, size, size)):
        rings([(-.21, .23, .24), (.02, .285, .28), (.25, .17, .18)], mat, 8)
        for k in (-1, 0, 1):
            y = k*.155
            sweep([(.1, y, -.11), (.115, y, -.38), (-.025, y, -.56 + .05*abs(k))],
                  [.137, .12, .078], mat, 5)
            if tips:
                spike((-.03, y, -.51), (-.19, y, -.58), .085, tips, .023, 5)
        sweep([(-.125, -.125, .02), (-.305, -.19, -.14), (-.32, -.185, -.33)],
              [.125, .105, .077], mat, 5)


def sleeve(s, mat, r=.28, cuff=None, hand=None, size=1):
    x, z = ELBOW
    skin([(s*x, 0, z+.17, r*.58, r*.58), (s*x, 0, z, r, r),
          (s*1.34, -.04, 2.12, r*1.04, r*1.04), (s*1.34, -.06, 1.99, r*.82, r*.82)], mat, n=8, angle=55)
    if cuff:
        band((s*1.34, -.06, 2.055), r*1.18, .18, cuff, n=8)
    if hand:
        glove(s, hand, size)


# Skeleton: a real cavity inside three separate ribs. The tie is the sternum.
def skeleton_body():
    sweep([(0, .12, 2.16), (0, .33, 2.79), (0, .29, 3.65), (0, .05, 4.57)],
          [.18, .12, .135, .18], BONE, 7)
    for i, w in enumerate((.77, .92, .99)):
        z = 2.83 + i*.345
        for s in SIDES:
            sweep([(0, .35, z+.14), (s*w*.72, .29, z+.04), (s*w, 0, z-.075),
                   (s*w*.81, -.36, z-.04), (s*.115, -.55, z+.15)],
                  [.1, .12, .115, .102, .075], BONE, 5)
    sweep([(-1.12, 0, 3.73), (0, -.08, 3.86), (1.12, 0, 3.73)], .15, BONE, 7)
    for s in SIDES:
        with at(scale=(s, 1, 1)):
            front([(0, 2.33), (.68, 2.54), (.83, 2.38), (.56, 2.19),
                   (.18, 2.13), (0, 2.18)], .27, .54, BONE, .065)
            sweep([(.04, -.09, 2.29), (.27, -.08, 1.98), (.59, -.07, 2.31)], .104, BONE, 6)
    band((0, -.02, 3.955), .38, .185, "darkred")
    tie("red", (-.05, -.68, 3.79), (-3, -12, -5), 1.36, .235)


def skeleton_head():
    rings([(4.64, .78, .8), (4.78, 1.04, .96), (5.24, 1.155, 1.0),
           (5.64, 1.06, .93), (5.95, .78, .73), (6.12, .39, .39), (6.15, .15, .16)], BONE, 16)
    for s in SIDES:
        with at((s*.476, -.833, 5.29), (0, -s*9, s*23), (1, 1, 1.14)):
            lathe([(0, -.12), (.37, -.12), (.444, -.02), (.424, .105),
                   (.365, .145), (.337, .104), (.26, .085), (0, .085)],
                  [BONE, BONE, BONE, "ceramic", "tan", "ink", "ink"], rot=UPRIGHT, n=12)
            ico((-s*.07, -.118, -.04), (.084, .052, .09), "snow", 1)
    front([(-.158, 4.8), (-.033, 5.084), (.03, 5.084), (.158, 4.8),
           (.062, 4.79), (0, 4.85), (-.062, 4.79)], -.907, .095, "ink")
    bite(True, 5, .88, .195, .19)


def skeleton_jaw():
    grin(BONE, .86, .94, 4.025, False)
    bite(False, 4, .886, .2, .125)


def bone(a, b, r):
    p = [tuple(u + (v-u)*t for u, v in zip(a, b)) for t in (-.09, .02, .18, .79, .98, 1.09)]
    sweep(p, [r*k for k in (1.08, 1.51, .92, .91, 1.48, 1.05)], BONE, 7)


def skeleton_fore(s):
    bone((s*ELBOW[0], 0, ELBOW[1]), (s*1.34, -.04, 1.98), .135)
    glove(s, BONE, 1.03)


def skeleton_shin(s):
    x = s*KNEE[0]
    bone((x, 0, KNEE[1]), (x, 0, .265), .147)
    with at((x, 0, 0), (0, 0, s*11)):
        rings([(0, .29, .48, -.1), (.17, .345, .54, -.14), (.33, .215, .28)], BONE, 8)
        for i in (-1, 0, 1):
            sweep([(i*.13, -.38, .143), (i*.207, -.73, .143), (i*.22, -.93+.09*abs(i), .11)],
                  [.14, .129, .1], "ceramic", 6)


def skeleton_hand():
    with at(rot=(-90, 0, 0)):
        bone((0, 0, -1.14), (0, 0, .36), .183)
        with at((0, 0, .56), (180, 0, 0)):
            glove(1, BONE, 1.33, 0, 0)


# Vampire: violet satin in front, dark wool at the back, with a scalloped hem.
def vampire_body():
    torso("matt", "ink", .89)
    neck("lilac")
    front([(-.57, 3.95), (.57, 3.95), (0, 2.77)], -.54, .126, "cream")
    for s in SIDES:
        with at(scale=(s, 1, 1)):
            front([(0, 2.72), (.7, 3.43), (.54, 3.51), (.81, 3.73), (.49, 3.91)],
                  -.56, .165, "charcoal", .03)
            front([(.02, 3.77), (.23, 3.99), (.54, 4.02), (.49, 3.62),
                   (.32, 3.69), (.22, 3.59)], -.71, .15, "violet", .022)
    ico((0, -.84, 3.805), (.155, .108, .152), "leatherL", 1)
    for z in (3.49, 3.24, 2.63):
        ico((0, -.68, z), .067, "ink", 1)
    # Loft each horizontal row across the cape, including the turned-up collar.
    # Front and back share their edge ring, so the violet stays inside.
    bm = bmesh.new()
    rows = []
    for z, w, y, wrap in ((.46, 1.93, 1.19, .64), (2.34, 1.69, .94, .55),
                           (3.88, 1.12, .75, .74), (4.49, 1.43, .91, .72),
                           (5.1, 1.82, 1.03, .79)):
        row = []
        for i in range(13):
            u = i/6 - 1
            h = z + (.29*(i%2) if z < 1 else .3*u*u if z > 5 else 0)
            v = y - wrap*u*u + (.095 if i%2 else 0)
            row.append([bm.verts.new((u*w, v+t, h)) for t in (0, .135)])
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        for k in (0, 1):
            for i in range(12):
                bm.faces.new((a[i][k], a[i+1][k], b[i+1][k], b[i][k])).material_index = k
        for i in (0, -1):
            bm.faces.new((*a[i], *b[i][::-1])).material_index = 1
    for row in (rows[0], rows[-1]):
        for a, b in zip(row, row[1:]):
            bm.faces.new((*a, *b[::-1])).material_index = 1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ["violet", "leather"], 40)


def vampire_head():
    shell([(4.72, .9, .92, .02), (5.1, .98, .98, .03), (5.6, 1.0, .99, .03)], 100, 260, 7, ["ink", "ink"], .08)
    rings([(4.64, .75, .85), (4.88, .87, .89), (5.55, .94, .91),
           (5.92, .75, .73)], "lilac", 12)
    rings([(5.54, .962, .93), (5.89, 1.05, 1.01, .08),
           (6.17, .69, .76, .17), (6.28, .31, .42, .24)], "ink", 12)
    for s in SIDES:
        eye(s*.365, 5.105, .267, .42, BONE, look=(-s*.22, 0), y=-.804)
        brow(s, .405, -.91, 5.425)
        with at(scale=(s, 1, 1)):
            front([(.71, 4.74), (1.038, 4.91), (1.39, 5.52), (.81, 5.26)],
                  .11, .32, "lilac", .045)
            front([(.85, 4.98), (1.23, 5.37), (.85, 5.19)], -.195, .036, "violet")
            spike((.84, -.34, 5.72), (.886, -.265, 4.94), .236, "ink")
    loft([[(-.48, -.87, 5.84), (0, -1.056, 5.42), (.48, -.87, 5.84)],
          [(-.6, -.41, 6.14), (0, -.64, 6.206), (.6, -.41, 6.14)]], "ink")
    spike((0, -.845, 5.15), (0, -1.126, 4.819), .143, "lilac", .086)
    for s in SIDES:
        spike((s*.36, -.806, 4.7), (s*.314, -.923, 4.344), .115, "ceramic", .018, 7)


def bat():
    ico((0, 0, 0), (.414, .327, .382), "furD", 2, .105)
    for s in SIDES:
        with at(scale=(s, 1, 1)):
            wing = [(.24, .12), (.6, .452), (.855, .43), (1.2, .148),
                    (1.01, .103), (.888, -.125), (.71, -.074), (.56, -.265), (.304, -.2)]
            front(wing, .083, .103, "leather", .017)
            front([(.33, .085), (.619, .338), (.981, .2), (.835, -.008),
                   (.68, .031), (.549, -.154)], -.022, .022, "violet")
            front([(.117, .24), (.362, .519), (.345, .149)], .095, .179, "furD")
            spike((.273, 0, -.051), (.444, -.01, -.247), .107, "furD")
            ico((.15, -.289, .037), (.071, .042, .089), "noteY", 1)
            spike((.095, -.298, -.08), (.087, -.301, -.204), .044, BONE, k=5)


# Alien: a tiny visitor behind an enormous, very official badge.
def visitor():
    with at((0, -.589, 3.281), (-5, 0, -3)):
        box((0, 0, 0), (1.19, .103, .605), "blue", .038, seg=1)
        box((0, -.055, 0), (1.045, .037, .44), BONE, 0)
        box((0, -.067, .295), (.193, .08, .197), "gunmetal", 0)
        # A tiny block alphabet keeps the badge independent of installed fonts.
        glyphs = {
            "V": [[(0, 7), (1.7, 0), (3.3, 0), (5, 7), (3.45, 7), (2.5, 2.3), (1.5, 7)]],
            "I": [[(0, 0), (1.55, 0), (1.55, 7), (0, 7)]],
            "S": [[(0, 0), (5, 0), (5, 4.2), (1.5, 4.2), (1.5, 5.55), (5, 5.55),
                   (5, 7), (0, 7), (0, 2.8), (3.5, 2.8), (3.5, 1.45), (0, 1.45)]],
            "T": [[(0, 7), (5, 7), (5, 5.5), (3.25, 5.5), (3.25, 0), (1.75, 0), (1.75, 5.5), (0, 5.5)]],
            "O": [[(0, 0), (5, 0), (5, 7), (0, 7)]],
            "R": [[(0, 0), (1.55, 0), (1.55, 2.55), (2.3, 2.55), (3.57, 0), (5.3, 0),
                   (4, 2.7), (5, 3.5), (5, 7), (0, 7)]],
        }
        x = -17.15
        for ch in "VISITOR":
            with at((x*.027, -.074, -.117), scale=(.027, .012, .032)):
                for outline in glyphs[ch]:
                    front(outline, 0, 1, "ink")
                if ch in "OR":
                    front([(1.49, 1.5 if ch=="O" else 4), (3.5, 1.5 if ch=="O" else 4),
                           (3.5, 5.58), (1.49, 5.58)], -1, .29, BONE)
            x += 2.55 if ch == "I" else 6


def alien_body():
    rings([(1.99, .47, .37), (2.24, .72, .54), (2.51, .65, .505),
           (3.52, .784, .55), (3.788, 1.086, .482), (3.948, .48, .38)], "chrome", 12)
    neck("teal", 3.8)
    band((0, 0, 3.947), .512, .231, "gunmetal", .91)
    band((0, 0, 2.473), .72, .254, "gunmetal", .788)
    box((0, -.565, 2.47), (.49, .132, .36), "chrome", .051, seg=1)
    box((0, -.64, 2.47), (.281, .04, .19), "stoneD", 0)
    visitor()


def alien_head():
    rings([(4.64, .869, .855), (4.939, 1.19, 1.02), (5.35, 1.34, 1.086),
           (5.797, 1.224, 1.01), (6.093, .894, .822), (6.29, .456, .465),
           (6.33, .199, .198)], "teal", 16)
    for s in (-1, 0, 1):
        with at((s*.758, -.814 if s else -1.024, 5.233 if s else 5.521), (0, s*13, s*32)):
            ball((0, 0, 0), (.41, .22, .5), "darkgreen", n=10)
            ball((0, -.08, .01), (.358, .239, .454), "ink", n=12)
            ico((.077, -.302, .17), (.084, .048, .09), "snow", 1)
            ico((-.108, -.31, -.103), (.032, .022, .036), "noteB", 1)
    sweep([(0, 0, 6.19), (0, 0, 6.511), (.087, .015, 6.759), (.295, .012, 6.939)],
          [.1, .085, .079, .056], "teal", 7)
    ball((.3, .012, 6.94), .191, "mint", n=9)
    bite(True, 4, .838, .158, .139)


def alien_shin(s):
    shin(s, "steel", "chrome", .192, "stone", big=1.22)
    band((s*KNEE[0], 0, .916), .27, .187, "gunmetal")


def saucer():
    lathe([(0, 0), (1.56, 0), (1.88, .135), (2.03, .322), (3.94, .7),
           (4.5, .957), (4.5, 1.268), (4.31, 1.405), (2.36, 1.892),
           (2.14, 1.91), (2.05, 2.04), (1.945, 2.42), (1.58, 2.926),
           (1.086, 3.236), (.48, 3.4), (0, 3.4)],
          ["g_mint", "g_mint", "gunmetal", "steel", "charcoal", "navy", "chrome", "steel",
           "gunmetal", "chrome", "glaze", "glaze", "glazeL", "glazeL", "noteB"], n=20)
    for i in range(12):
        with at(rot=(0, 0, i*30)):
            lathe([(.212, 0), (.178, .086), (0, .094)], "g_mint" if i%3 else "yellow",
                  (0, -3.745, 1.52), (13, 0, 0), n=7)


# Werewolf: hunched shoulders, a shredded shirt and a brush curling past one hip.
def wolf_body():
    torso("paper", "navy", 1.11)
    neck("bark", 3.83)
    front([(-.47, 3.978), (0, 3.42), (.47, 3.978)], -.523, .126, "bark")
    for s in SIDES:
        with at(scale=(s, 1, 1)):
            front([(.144, 3.615), (.591, 3.99), (.847, 3.475), (.524, 3.672),
                   (.315, 3.48)], -.502, .209, "ceramic", .022)
            front([(.462, 2.775), (.637, 3.063), (.725, 2.756), (.584, 2.633)],
                  -.482, .133, "bark")
    tie("navy", (0, -.709, 3.555), (-3, 5, 0), 1.109, .228)
    ragged(1, 2.44, .69, "paper", 15)
    sweep([(0, .36, 2.26), (-.35, .94, 1.846), (-.77, 1.357, 1.15),
           (-1.404, 1.464, .85), (-1.95, 1.397, 1.345)],
          [.238, .36, .477, .409, .047], "bark", 8)
    for x, y, z in ((-1.283, 1.312, .735), (-1.516, 1.533, 1.006), (-1.48, 1.17, .897)):
        spike((x, y, z), (x-.582, y-.059, z+.252), .271, "stoneD")


def wolf_head():
    rings([(4.622, .936, .879), (5.161, 1.135, .981), (5.639, .96, .82),
           (5.938, .57, .634)], "bark", 12)
    for s in SIDES:
        with at(scale=(s, 1, 1)):
            front([(.423, 5.663), (1.057, 6.47), (1.135, 5.91), (.967, 5.36)],
                  .267, .604, "soil", .09)
            front([(.619, 5.73), (1.005, 6.252), (1.03, 5.649)], -.319, .067, "skin")
            for k, (z, x, dz) in enumerate(((5.467, 1.597, .029), (5.202, 1.818, -.295),
                                           (4.869, 1.644, -.533), (4.57, 1.179, -.579))):
                spike((.788, -.09, z), (x, -.166, z+dz), .423, "stoneD" if k%2 else "bark", .045)
            spike((.631, -.678, 4.977), (1.214, -.598, 4.87), .227, "tan")
            spike((.657, -.596, 4.946), (1.101, -.599, 4.563), .233, "tan")
        eye(s*.352, 5.232, .256, .4, "noteY", look=(-s*.22, -.07), y=-.91)
        brow(s, .411, -1.024, 5.518, "soil", -24, .74)
        spike((s*.112, -.276, 5.803), (s*.305, -.411, 6.174), .276, "woodD")
    rings([(4.64, .671, .459, -.875), (4.795, .784, .544, -.886),
           (5.034, .465, .393, -.885)], "tan", 10)
    rings([(4.76, .123, .102, -1.377), (4.947, .337, .225, -1.33),
           (5.072, .222, .141, -1.301)], "ink", 9)
    bite(True, 6, 1.31, .177, .146, True)


def wolf_jaw():
    grin("tan", .805, 1.346, 4.009, False)
    bite(False, 4, 1.287, .211, .098, True)


def wolf_arm(s):
    upper(s, "paper", .441, "bark")
    ragged(s, 3.487, .452, "paper", 9, s*1.17)
    for i in (0, 1):
        spike((s*1.404, .014, 3.361-i*.226), (s*(1.895-i*.118), .074, 2.989-i*.301),
              .237, "stoneD" if i else "bark")


def wolf_fore(s):
    sleeve(s, "bark", .383)
    glove(s, "bark", 1.447, 1.416, 1.918, BONE)
    spike((s*1.511, 0, 2.602), (s*1.84, 0, 2.07), .248, "stoneD")


def wolf_leg(s):
    thigh(s, "navy", .467)
    ragged(s, 1.436, .396, "navy", 9, s*.555)


def wolf_shin(s):
    x = s*KNEE[0]
    rings([(.073, .391, .641, -.125), (.386, .442, .54, -.071),
           (.719, .323, .326), (1.151, .377, .389), (1.36, .266, .247)], "bark", 9, x)
    spike((s*.763, 0, 1.139), (s*1.043, .001, .673), .198, "stoneD")
    for k in (-1, 0, 1):
        with at((x+k*.279, -.61+.112*abs(k), 0), (0, 0, k*11)):
            rings([(0, .188, .38), (.247, .222, .386), (.417, .128, .237, .05)], "woodD", 7)
            spike((0, -.249, .216), (0, -.623, .069), .136, "cream", .035)


# Mummy: alternating wraps with sloping edges, each gap cut into the silhouette.
def wraps(rows, x=0, n=9, phase=0, gap=None):
    bm = bmesh.new()
    prev = None
    for j, (z, r, d) in enumerate(rows):
        slope = (1 if (j+phase)%2 else -1)*min(.119, r*.156) if 0 < j < len(rows)-1 else 0
        edge = []
        for i in range(n):
            a = (i+.5)*2*pi/n
            edge.append(bm.verts.new((x+r*sin(a), -d*cos(a), z+slope*sin(a))))
        if prev:
            for i in range(n):
                k = (i+1)%n
                f = bm.faces.new((prev[i], prev[k], edge[k], edge[i]))
                f.material_index = 3 if gap == j else (j+phase)%3
        else:
            bm.faces.new(edge[::-1])
        prev = edge
    bm.faces.new(prev)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ["cream", "paper", "tan", "ink"], 54)


def mummy_body():
    wraps([(1.938, .612, .463), (2.237, .904, .689), (2.556, .921, .666), (2.904, .948, .711),
           (3.253, .989, .722), (3.66, 1.023, .673), (3.948, .805, .538), (4.14, .413, .37)], n=12)
    neck("tan")
    # Wide overlapping diagonals across the belly.
    for s, z in ((1, 2.712), (-1, 3.057)):
        loft([[(i*.92, y+t, z+s*i*.39+h) for t, h in ((0, 0), (0, .265), (.106, .265), (.106, 0))]
              for i, y in ((-1, -.238), (-.59, -.657), (0, -.783), (.59, -.657), (1, -.238))], BONE)
    sweep([(.944*sin(rad(a)), -.726*cos(rad(a)), 3.71-.11*cos(rad(a)))
           for a in range(-90, 91, 30)], .054, "gold", 5)
    for a in range(-60, 61, 30):
        clip((.998*sin(rad(a)), -.804*cos(rad(a)), 3.544-.186*cos(rad(a))),
             (0, -a*.35, a*.74), 1.04 if a else 1.277, "gold")


def tail_strip(c, angle, length):
    with at(c, (0, angle, 0)):
        front([(-.118, .106), (.114, .1), (.067, -length*.531), (.139, -length),
               (0, -.887*length), (-.098, -length), (-.165, -length*.432)], .023, .068, BONE)


def mummy_head():
    wraps([(4.633, .842, .854), (4.958, 1.057, 1.022), (5.536, 1.12, 1.022),
           (5.835, 1.038, .95), (6.122, .698, .662), (6.203, .335, .312)], n=14, gap=2)
    for s in SIDES:
        eye(s*.295, 5.233+s*.047, .239, .38, "yellow", look=(-s*.155, .084), y=-.941)
    with at((0, 0, 5.887), (0, -23, 0)):
        band((0, 0, 0), 1.071, .296, "cream", .848, 14)
    tail_strip((-1.022, -.077, 5.638), 14, .956)
    tail_strip((-1.03, -.032, 5.58), -4, 1.32)
    bite(True, 4, .869, .184, .156)


def mummy_jaw():
    grin("paper", .862, .933, 4.026, False)
    bite(False, 3, .903, .173, .099)


def mummy_arm(s):
    with at((s*1.19, 0, 3.316), (0, -s*11, 0)):
        wraps([(-.67, .256, .246), (-.45, .304, .304), (-.19, .318, .32),
               (.04, .372, .372), (.354, .434, .43), (.589, .33, .33)], phase=s+1)


def mummy_fore(s):
    wraps([(1.918, .227, .22), (2.139, .336, .331), (2.415, .281, .277),
           (2.691, .329, .328), (2.941, .251, .25)], s*1.32, phase=s+1)
    glove(s, "paper", 1.189)
    tail_strip((s*1.53, .083, 2.208), -s*10, 1.347 if s > 0 else 1.126)
    with at((s*1.347, -.056, 1.789), (0, -s*24, 0)):
        band((0, 0, 0), .365, .174, "cream", n=8)


def mummy_leg(s):
    wraps([(1.058, .253, .27), (1.291, .381, .37), (1.579, .408, .4),
           (1.882, .38, .403), (2.173, .434, .446), (2.421, .359, .35)], s*.542, phase=s+1)


def mummy_shin(s):
    x = s*KNEE[0]
    wraps([(.214, .326, .354), (.51, .392, .354), (.823, .323, .338),
           (1.103, .38, .376), (1.372, .279, .277)], x, phase=s+1)
    with at((x, 0, 0), (0, 0, 9*s)):
        rings([(0, .437, .712, -.209), (.215, .453, .715, -.207),
               (.468, .337, .485, -.029)], "paper")
        with at((0, -.513, .075), (90, 0, 0)):
            band((0, 0, 0), .447, .205, BONE, .813)


def mummy_roll():
    lathe([(.195, -.6), (.446, -.6), (.485, -.555), (.485, .55), (.444, .6), (.195, .6),
           (.167, .563), (.167, -.563), (.195, -.6)], [BONE, "paper", BONE, "paper",
           BONE, "tan", "woodM", "tan"], rot=(0, 90, 0), n=14)
    for x in (-.601, .601):
        lathe([(.316, 0), (.338, 0)], "tan", (x, 0, 0), (0, 90 if x < 0 else -90, 0), n=14)
    loft([[(x, y, z+t) for x, t in ((-.505, 0), (.53, 0), (.53, .058), (-.505, .058))]
          for y, z in ((.025, -.469), (-.566, -.462), (-.871, -.24), (-1.195, -.348))], "paper")



# ---- limbs and jaws of the first five

def skeleton_arm(s):
    ico((s*1.1, 0, 3.73), (.25, .25, .25), BONE, 1)
    bone((s*1.12, 0, 3.66), (s*ELBOW[0], 0, ELBOW[1]), .145)


def skeleton_leg(s):
    ico((s*HIP[0], 0, 2.24), (.24, .24, .24), BONE, 1)
    bone((s*HIP[0], 0, 2.2), (s*KNEE[0], 0, KNEE[1]), .165)


def vampire_jaw():
    grin("lilac", .8, .86, 4.05)
    bite(False, 4, .82, .18, .08)


def vampire_fore(s):
    sleeve(s, "matt", .29, "violet", "lilac")


def alien_jaw():
    grin("teal", .78, .86, 4.1, False)
    ball((0, -.5, 4.33), (.3, .42, .09), "darkgreen", n=8)


def alien_fore(s):
    sleeve(s, "chrome", .2, "gunmetal", "teal", 1.05)


# Witch: more nose than sense, and a kitchen on her apron.
GREEN = "leafB"


def flask(c, scale=1, liquid="g_violet", rot=(0, 0, 0), n=12):
    with at(c, rot, scale):
        lathe([(0, -.62), (.3, -.6), (.54, -.4), (.62, -.12), (.6, .04)] if n > 8 else [(0, -.62), (.5, -.44), (.6, .04)], liquid, n=n)
        lathe([(.6, .04), (.5, .24), (.24, .4), (.2, .62), (.27, .66), (.27, .72), (.17, .73)] if n > 8 else [(.6, .04), (.24, .4), (.22, .72)], "noteB", n=n)
        lathe([(.18, .68), (.2, .86), (0, .88)], "woodL", n=n - 2)


def witch_body():
    rings([(1.5, 1.16, .96), (1.62, 1.2, 1.0), (2.1, .98, .8), (2.5, .74, .56), (2.95, .82, .62), (3.5, .96, .62), (3.9, .78, .5), (4.08, .44, .4)], "leather", 14)
    for i in range(14):                                                                 # a hem that has seen many cauldrons
        a = 360/14*(i+.5)
        with at((1.15*sin(rad(a)), -.95*cos(rad(a)), 1.58), (0, 0, a)):
            front([(-.26, .06), (.26, .06), (.05*(i % 3 - 1), -.3 - .12*(i % 2))], .05, .08, "leather")
    front([(-.52, 2.52), (.52, 2.52), (.72, 1.6), (.42, 1.44), (0, 1.52), (-.42, 1.42), (-.72, 1.6)], -.86, .1, "paper", .02)
    band((0, 0, 2.5), .78, .2, "orange", .78, 14)
    for x, m, k in ((-.36, "g_mint", .4), (.36, "g_violet", .44)):
        flask((x, -1.06, 2.16), k, m, n=7)
        front([(x-.25, 2.1), (x+.25, 2.1), (x+.2, 1.72), (x-.2, 1.72)], -1.0, .28, "tan", .03)
    for i in range(9):                                                                  # a shawl of points
        a = -130 + 260/8*i
        with at((1.02*sin(rad(a)), -.6*cos(rad(a)), 3.72), (-12, 0, a)):
            front([(-.3, .34), (.3, .34), (0, -.5)], .06, .09, "violet")
    ball((0, -.66, 3.86), (.16, .1, .16), "gold", n=8)
    neck(GREEN)


def witch_head():
    rings([(4.64, .74, .82), (4.95, .9, .9), (5.3, .92, .9), (5.7, .8, .78), (5.9, .5, .5)], GREEN, 14)
    bite(True, 3, .8, .24, .16)
    eye(.36, 5.22, .3, .34, "noteY", look=(-.2, -.1), y=-.76)
    eye(-.36, 5.18, .23, .42, "noteY", look=(.2, 0), y=-.8)
    brow(1, .4, -.92, 5.56, "orange", -20, .6)
    brow(-1, .4, -.92, 5.46, "orange", -26, .6)
    sweep([(0, -.78, 5.1), (0, -1.16, 5.0), (.04, -1.5, 4.78), (.02, -1.62, 4.56)], [.17, .19, .15, .05], GREEN, 7)
    ico((.12, -1.4, 5.0), .085, "moss", 1)
    for s in SIDES:                                                                     # hair that has given up
        for x, y, z, dx, dz, r in ((.72, .02, 5.5, .62, -.5, .27), (.78, .12, 5.15, .74, -.62, .28), (.68, .3, 4.85, .5, -.9, .28), (.4, .62, 5.0, .3, -1.1, .32)):
            sweep([(s*x, y, z), (s*(x+dx*.6), y+.06, z+dz*.35), (s*(x+dx), y+.1, z+dz)], [r, r*.8, .03], "orange", 5)
    with at((0, .04, 5.72), (-7, 5, 0)):
        lathe([(0, 0), (1.5, -.06), (1.66, .02), (1.5, .11), (.86, .15)], "leather", n=16)
        lathe([(.84, .1), (.88, .16), (.8, .42), (.76, .44)], "violet", n=14)
        sweep([(0, 0, .1), (0, .02, .6), (.05, .1, 1.1), (.28, .18, 1.55), (.72, .16, 1.78), (1.08, .08, 1.62)], [.84, .72, .54, .38, .22, .05], "leather", 10)
        box((0, -.86, .3), (.42, .12, .4), "gold", .04, seg=1)
        box((0, -.93, .3), (.2, .04, .18), "leather", 0)


def witch_jaw():
    grin(GREEN, .72, .84, 4.06)
    ball((0, -.86, 4.02), (.3, .34, .26), GREEN, (24, 0, 0), 9)                          # quite a chin
    bite(False, 2, .8, .3, .13)


def witch_arm(s):
    upper(s, "leather", .3)


def witch_fore(s):
    x, z = ELBOW
    rings([(1.96, .5, .5), (2.05, .52, .52), (2.5, .33, .33), (2.86, .29, .29), (2.98, .18, .18)], "leather", 9, s*1.32)
    band((s*1.33, 0, 2.0), .54, .13, "violet", 1, 9)
    glove(s, GREEN, 1.02, 1.34, 1.78, "ink")


def stripes(s, zs, r, x0, x1):
    """A stocking: rings with a new colour every step."""
    rows = [(s*(x0+(x1-x0)*i/(len(zs)-1)), 0, z, r*k, r*k) for i, (z, k) in enumerate(zs)]
    skin(rows, ["orange", "ink"], lambda j, f, q: j % 2, 9, angle=50)


def witch_leg(s):
    stripes(s, [(1.06, .62), (1.22, .94), (1.5, 1), (1.78, 1.02), (2.06, 1.06), (2.36, .8)], .27, .56, .5)


def witch_shin(s):
    stripes(s, [(.3, .8), (.52, .92), (.76, 1), (1.0, 1.06), (1.24, .96), (1.36, .6)], .25, .56, .56)
    with at((s*.56, 0, 0), (0, 0, s*9)):
        rings([(0, .27, .52, -.16), (.14, .3, .55, -.18), (.3, .24, .34, -.02), (.44, .26, .28, .04), (.5, .2, .22, .04)], "leather", 10)
        sweep([(0, -.56, .13), (0, -.88, .16), (0, -1.02, .34), (0, -.92, .46)], [.2, .14, .09, .04], "leather", 6)
        box((0, -.42, .3), (.3, .08, .2), "gold", .03, (28, 0, 0), 1)


def frog_hat():
    """Worn over the head by whoever caught the flask."""
    rings([(0, 1.1, 1.02), (.16, 1.24, 1.14), (.6, 1.3, 1.18), (1.05, 1.12, 1.0), (1.36, .7, .66), (1.46, .3, .28)], "leafB", 16)
    rings([(-.02, 1.12, 1.04), (.2, 1.28, 1.19), (.3, 1.24, 1.14)], "lettuce", 16)
    sweep([(-1.17, -.44, .62), (-.86, -.9, .5), (0, -1.21, .42), (.86, -.9, .5), (1.17, -.44, .62)], .055, "darkgreen", 5)
    for s in SIDES:
        ball((s*.62, -.42, 1.42), (.46, .42, .46), "leafB", n=10)
        ball((s*.64, -.66, 1.48), (.34, .24, .34), "snow", n=9)
        ball((s*.6, -.86, 1.46), (.17, .08, .15), "ink", n=8)
        ball((s*.86, -.86, .72), (.17, .08, .12), "pink", n=6)
        ico((s*.12, -1.17, .86), (.045, .04, .04), "darkgreen", 1)


# Pirate: the paper clip on the hat is the company fleet.
def pirate_body():
    rows = [(1.86, .5, .4), (2.02, .84, .6), (2.3, .94, .68), (2.42, .94, .68), (2.68, 1.02, .78), (2.94, 1.04, .8), (3.2, 1.03, .76), (3.46, 1.0, .69), (3.7, .98, .6), (3.92, .8, .52), (4.08, .46, .42)]
    skin([(0, 0, z, w, d) for z, w, d in rows], ["snow", "woodD", "red"], lambda j, f, s: 1 if j < 3 else 2*(j % 2), 14)
    neck("skin")
    shell([(1.16, 1.42, 1.2, .1), (1.75, 1.26, 1.02, .08), (2.42, 1.08, .8, .04), (3.1, 1.16, .86, .02), (3.7, 1.16, .72, .02), (4.02, .72, .58, .04)], 34, 326, 13, ["navy", "yellow"], .1)
    for s in SIDES:
        with at(scale=(s, 1, 1)):
            front([(.36, 3.96), (.72, 3.94), (.98, 3.2), (.7, 2.98), (.52, 3.4)], -.66, .13, "yellow", .02)
        for z in (2.86, 2.62):
            ball((s*.78, -.72, z), (.09, .07, .09), "gold", n=7)
    band((0, -.02, 2.46), 1.0, .27, "leather", .76, 14)
    box((0, -.78, 2.46), (.52, .13, .42), "gold", .05, seg=1)
    box((0, -.85, 2.46), (.27, .04, .19), "leather", 0)
    sweep([(-.92, -.36, 3.86), (-.3, -.86, 3.2), (.42, -.86, 2.8), (.96, -.42, 2.5)], .09, "leather", 5)


def pirate_head():
    rings([(4.64, .8, .84), (4.95, .94, .92), (5.35, .94, .9), (5.7, .8, .78)], "skin", 14)
    bite(True, 4, .8, .2, .15)
    front([(-.62+.02, 4.82), (-.6, 4.72), (-.4, 4.72), (-.4, 4.84)], -.86, .05, "gold")
    eye(-.37, 5.16, .28, .42, "snow", look=(.15, 0), y=-.8)
    brow(-1, .4, -.96, 5.48, "soil", -14, .62)
    with at((.37, -.82, 5.16), (0, 0, 17)):
        ball((0, 0, 0), (.33, .16, .32), "ink", n=9)
    sweep([(-.66, -.6, 5.62), (0, -.92, 5.44), (.42, -.88, 5.24), (.9, -.32, 4.96), (.96, .3, 4.86)], .055, "ink", 5)
    ball((0, -.96, 4.98), (.2, .2, .18), "skin", n=8)
    for s in SIDES:
        sweep([(s*.04, -.98, 4.82), (s*.36, -1.08, 4.72), (s*.7, -.96, 4.82), (s*.92, -.8, 5.06)], [.15, .17, .12, .03], "soil", 6)
        ball((s*.94, .04, 4.98), (.1, .2, .25), "skin", n=7)
        sweep([(s*.72, .2, 5.4), (s*.86, .3, 4.9), (s*.8, .3, 4.3)], [.28, .27, .1], "soil", 6)
    sweep([(.98, -.02, 4.76), (1.06, -.1, 4.62), (.99, -.17, 4.5), (.93, -.08, 4.6)], .045, "gold", 5)
    with at((0, .02, 5.5), (-5, -4, 0)):                                                 # the hat: a crown between two raised brims
        rings([(0, .98, .96), (.3, .94, .92), (.72, .8, .78), (.92, .46, .44)], "charcoal", 14)
        brim = [(-1.86, .28), (-1.5, .04), (-.7, -.1), (0, -.13), (.7, -.1), (1.5, .04), (1.86, .28), (1.5, .52), (.95, 1.02), (.45, 1.28), (0, 1.34), (-.45, 1.28), (-.95, 1.02), (-1.5, .52)]
        for y, t in ((-.88, -10), (1.02, 10)):
            with at((0, y, 0), (t, 0, 0)):
                front(brim, 0, .15, "charcoal", .04)
                sweep([(x, -.07, z) for x, z in brim[6:] + brim[:1]], .065, "gold", 3)
        clip((0, -1.13, .56), (-10, 24, 0), 2.1, "chrome")


def pirate_jaw():
    grin("skin", .8, .84, 4.12)
    rings([(3.3, .12, .1, -.86), (3.56, .5, .3, -.72), (3.9, .84, .56, -.44), (4.2, .98, .72, -.22), (4.4, .94, .7, -.2)], "soil", 12)
    for s, x, z in ((1, .5, 3.52), (-1, .5, 3.5), (1, .84, 3.9), (-1, .84, 3.88)):
        spike((s*x*.8, -.62, z+.34), (s*(x+.12), -.86, z-.28), .26, "soil", .03)
    bite(False, 3, .8, .24, .12)
    for z in (3.5, 3.34):
        band((0, -.8, z), .2, .09, "red", 1, 7)


def pirate_arm(s):
    upper(s, "navy", .37)
    ball((s*1.12, 0, 3.94), (.4, .38, .13), "gold", (0, s*18, 0), 9)


def pirate_fore(s):
    x = 1.33
    rings([(1.98, .46, .46), (2.08, .48, .48), (2.44, .34, .34), (2.86, .35, .35), (2.98, .2, .2)], "navy", 9, s*x)
    band((s*x, 0, 2.16), .5, .26, "yellow", 1, 9)
    if s > 0:
        glove(s, "skin", 1.08, x, 1.76)
    else:
        lathe([(0, .3), (.27, .28), (.33, .06), (.2, -.08), (0, -.1)], "gunmetal", (-x, 0, 1.76), n=9)
        sweep([(-x, 0, 1.7), (-x, 0, 1.42), (-x-.02, -.14, 1.14), (-x, -.42, 1.04), (-x, -.64, 1.2), (-x, -.66, 1.44)], [.1, .11, .12, .12, .1, .05], "chrome", 7)


def pirate_leg(s):
    thigh(s, "woodD", .4)


def pirate_shin(s):
    if s > 0:
        lathe([(0, .1), (.2, .1), (.26, .02), (.2, -.06), (.24, -.1), (.17, -.7), (.15, -.86), (.2, -.92), (.2, -1.06), (0, -1.06)], ["woodL", "woodL", "woodL", "woodL", "woodM", "woodM", "gunmetal", "gunmetal", "gunmetal"], (s*.56, 0, 1.06), n=9)
        lathe([(.4, 0), (.42, .1), (.36, .36), (.2, .4)], "woodD", (s*.56, 0, 1.0), n=9)
    else:
        shin(s, "woodD", "leather", .34, big=1.12)
        band((s*.56, .02, .8), .45, .3, "leather", 1, 9)


def pirate_ball():
    ball((0, 0, 0), .8, "charcoal", n=14)
    lathe([(.3, .72), (.32, .92), (.2, .94)], "gunmetal", n=9)
    sweep([(0, 0, .86), (.04, 0, 1.08), (.2, .02, 1.22), (.36, .02, 1.2)], .055, "tan", 5)
    ico((.4, .02, 1.2), .13, "g_yellow", 1)
    ball((-.3, -.66, .3), (.2, .1, .24), "steel", (0, 0, -20), 7)


def pirate_chest():
    box((0, 0, .6), (3, 2, 1.2), "woodM", .08, seg=1)
    box((0, 0, 1.18), (2.62, 1.62, .1), "ink", 0)
    with at((0, .94, 1.2), (-68, 0, 0)):                                                 # the lid stands open
        loft([[(x, -1.0*cos(rad(a))-1.0, .72*sin(rad(a))) for a in range(0, 181, 30)] for x in (-1.5, 1.5)], "woodM")
        for x in (-1.1, 1.1):
            loft([[(x+t, -1.05*cos(rad(a))-1.0, .78*sin(rad(a))) for a in range(0, 181, 30)] for t in (-.14, .14)], "gold")
    for x in (-1.1, 1.1):
        box((x, 0, .62), (.28, 2.1, 1.28), "gold", .03, seg=1)
    box((0, -1.04, .88), (.5, .14, .56), "gold", .05, seg=1)
    box((0, -1.12, .84), (.12, .04, .24), "ink", 0)
    for x, y, z, m in ((-.7, -.2, 1.24, "gold"), (0, .1, 1.34, "gold"), (.7, -.1, 1.24, "gold"), (.3, -.4, 1.22, "yellow"), (-.3, .3, 1.24, "yellow")):
        ball((x, y, z), (.5, .42, .26), m, n=8)
    ico((.55, .1, 1.56), .2, "g_mint", 1, flat=True)


# Ninja: night shift. The sword is a pencil, sharpened with great care.
CLOTH = "navy"


def ninja_body():
    torso(CLOTH, CLOTH, .94)
    neck(CLOTH)
    for s in SIDES:                                                                      # the jacket crosses in front
        with at((s*.24, -.61, 3.34), (-3, s*28, -s*4)):
            box((0, 0, 0), (.24, .14, 1.36), "mattL", .03, seg=1)
    band((0, 0, 2.42), .97, .34, "orange", .74, 14)
    for k in range(-2, 3):                                                               # staples, in a neat row
        with at((k*.3, -.73+.03*k*k, 2.42), (0, 0, k*11)):
            sweep([(-.1, .02, -.08), (-.1, -.05, -.08), (-.1, -.05, .08), (.1, -.05, .08), (.1, -.05, -.08), (.1, .02, -.08)], .025, "chrome", 4)
    for dx, long in ((-.12, 1.15), (.16, .86)):
        with at((.5+dx, -.68, 2.34), (-6, -dx*50, 10)):
            front([(-.12, 0), (.12, 0), (.15, -long), (0, -long+.12), (-.15, -long)], 0, .07, "orange", .015)
    lathe([(.44, -.16), (.62, -.08), (.66, .06), (.52, .18)], "orange", (0, .04, 4.06), n=12)  # the scarf, and its two long ends
    for s, a in ((1, .2), (-1, -.05)):
        loft([[(s*.1+x+w*u, y+.03*u, z+t) for u, t in ((-1, 0), (1, 0), (1, .1), (-1, .1))] for x, y, z, w in
              ((s*.06, .5, 3.96, .16), (s*.22+a, 1.05, 3.9+a, .24), (s*.4+a, 1.65, 4.12+a, .27), (s*.42+a, 2.2, 3.92+a, .27), (s*.6+a, 2.7, 4.1+a, .22))], "orange", 60)
    with at((0, .72, 3.1), (0, 38, 0)):                                                  # the pencil
        lathe([(0, -2.0), (.2, -1.98), (.21, -1.7), (.21, -1.4), (.21, 1.3), (.07, 1.78), (0, 1.95)], ["pink", "pink", "chrome", "yellow", "woodL", "ink"], n=6)
    sweep([(-.9, -.3, 3.75), (-.2, -.72, 3.2), (.6, -.66, 2.7), (.92, .1, 2.5)], .07, "leather", 5)


def ninja_head():
    rings([(4.62, .86, .86), (4.86, .98, .94), (5.0, 1.0, .95)], CLOTH, 14)
    rings([(4.96, .9, .85), (5.36, .9, .85)], "skin", 14)
    rings([(5.32, 1.0, .95), (5.6, .96, .9), (5.9, .7, .68), (6.06, .34, .34)], CLOTH, 14)
    for s in SIDES:
        eye(s*.36, 5.17, .245, .5, "snow", look=(-s*.12, 0), y=-.76)
        with at((s*.37, -.93, 5.36), (0, s*-19, s*17)):
            front([(-.34, -.05), (.34, -.05), (.34, .12), (-.34, .12)], 0, .16, CLOTH, .02)
    band((0, 0, 5.62), 1.02, .26, "orange", .95, 14)
    box((0, -.99, 5.63), (.62, .1, .3), "chrome", .04, seg=1)
    clip((0, -1.05, 5.63), (0, 90, 0), .8, "gunmetal")
    ico((0, .98, 5.6), (.2, .16, .18), "orange", 1)
    for dx, dz in ((-.34, -.5), (.3, -.75)):
        sweep([(0, 1.0, 5.6), (dx*.6, 1.3, 5.5), (dx, 1.52, 5.6+dz)], [.09, .13, .05], "orange", 5)


def ninja_jaw():
    grin(CLOTH, .86, .9, 4.08, False)
    for z in (4.16, 4.3):
        sweep([(-.62, -.62, z+.04), (0, -.92, z-.03), (.62, -.62, z+.04)], .035, "mattL", 4)


def ninja_arm(s):
    upper(s, CLOTH, .29)


def ninja_fore(s):
    sleeve(s, CLOTH, .26, "orange", "matt", 1.02)
    for z in (2.58, 2.34):
        with at((s*1.32, -.02, z), (0, s*9, 0)):
            band((0, 0, 0), .3, .09, "mattL", 1, 6)


def ninja_leg(s):
    thigh(s, CLOTH, .37)


def ninja_shin(s):
    x = s*KNEE[0]
    rings([(.24, .22, .24), (.5, .27, .27), (.9, .3, .3), (1.24, .33, .33), (1.36, .2, .2)], CLOTH, 9, x)
    for z in (.92, .6):
        with at((x, 0, z), (0, s*9, 0)):
            band((0, 0, 0), .32, .09, "mattL", 1, 6)
    with at((x, 0, 0), (0, 0, s*8)):                                                     # socks with a toe of their own
        rings([(0, .29, .36), (.16, .3, .37), (.36, .22, .25)], "matt", 9)
        ball((s*.09, -.42, .15), (.2, .42, .16), "matt", (0, 0, -s*4), 8), ball((s*-.17, -.4, .15), (.11, .38, .15), "matt", (0, 0, s*7), 7)


def ninja_star():
    """A paper clip that was bent by someone with a lot of time."""
    for k in range(4):
        with at(rot=(0, 0, 90*k)):
            loft([[(-.23, .1, -.1), (.23, .1, -.1), (.23, .1, .1), (-.23, .1, .1)], [(-.15, .5, -.08), (.25, .42, -.08), (.25, .42, .08), (-.15, .5, .08)],
                  [(-.06, .8, -.045), (.1, .76, -.045), (.1, .76, .045), (-.06, .8, .045)]], "chrome", 30)
    lathe([(0, -.13), (.26, -.13), (.3, 0), (.26, .13), (0, .13)], "steel", n=12)
    lathe([(0, 0), (.13, 0), (.13, .16), (0, .16)], "ink", n=8)


MODELS = {
    **figure("Skeleton", skeleton_body, skeleton_head, skeleton_jaw, skeleton_arm, skeleton_fore, skeleton_leg, skeleton_shin),
    **figure("Vampire", vampire_body, vampire_head, vampire_jaw, partial(upper, sleeve="matt", r=.32), vampire_fore, partial(thigh, m="ink", r=.37), partial(shin, m="ink", shoe="leatherL")),
    **figure("Alien", alien_body, alien_head, alien_jaw, partial(upper, sleeve="chrome", r=.22), alien_fore, partial(thigh, m="steel", r=.27), alien_shin),
    **figure("Werewolf", wolf_body, wolf_head, wolf_jaw, wolf_arm, wolf_fore, wolf_leg, wolf_shin),
    **figure("Mummy", mummy_body, mummy_head, mummy_jaw, mummy_arm, mummy_fore, mummy_leg, mummy_shin),
    **figure("Witch", witch_body, witch_head, witch_jaw, witch_arm, witch_fore, witch_leg, witch_shin),
    **figure("Pirate", pirate_body, pirate_head, pirate_jaw, pirate_arm, pirate_fore, pirate_leg, pirate_shin),
    **figure("Ninja", ninja_body, ninja_head, ninja_jaw, ninja_arm, ninja_fore, ninja_leg, ninja_shin),
    "SkeletonHand": skeleton_hand, "VampireBat": bat, "AlienSaucer": saucer, "MummyRoll": mummy_roll, "WitchFlask": lambda: flask((0, 0, -.08)), "FrogHat": frog_hat,
    "PirateBall": pirate_ball, "PirateChest": pirate_chest, "NinjaStar": ninja_star,
}

if __name__ == "__main__":
    run({name: piece(build) for name, build in MODELS.items()})
