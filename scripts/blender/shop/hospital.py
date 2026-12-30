"""Occupational clinic. Build with boss_desk/make.sh build ../shop/hospital.py."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from kit import *  # noqa: F403
from office import block, label, piece, print_on

from school import panel, wheel, dot, words, basins


def plaster(x, y, z, size):
    """The clinic badge. Orange adhesive strip and a round gauze pad."""
    with at((x, y, z), (0, -32, 0), size):
        dot(0, -.009, 0, 1, "ceramic", 20)
        panel(0, -.012, 0, 1.87, .78, .052, "orange", .37)
        cyl((0, -.084, 0), .299, .066, "warmwall", UPRIGHT, .025, 12)
        for s in (-1, 1):
            for t in (-1, 1):
                for k in (.52, .71):
                    dot(s*k, -.07, t*.116, .044, "woodM", 6)


def bed():
    for s in (-1, 1):
        for t in (-1, 1):
            wheel(1.86*s, 3.49*t, .35)
        block(1.86*s, 0, .79, .35, 7.49, .97, "steel")
        x = s * 2.33
        sweep([(x, -2.59, 1.77), (x, -2.59, 3.5), (x, -2.32, 3.81),
               (x, 2.57, 3.81), (x, 2.87, 3.52), (x, 2.87, 1.77)], .124, "ceramic", 6)
        for y in (-1.33, .09, 1.59):
            block(x, y, 1.91, .17, .185, 1.91, "ceramic")
        block(x, -.03, 2.11, .25, 4.91, .32, "teal")
    rbox((0, 0, 1.64), (4.88, 8.44, .45), "steel", .37, 0, seg=2, bseg=1)
    rbox((0, 0, 2.06), (4.46, 8.19, .69), "snow", .43, .145, seg=2, bseg=1)
    rbox((0, -1.09, 2.27), (4.55, 5.91, .64), "glazeL", .34, .12, seg=2, bseg=1)
    block(0, 1.56, 2.37, 4.58, .77, .65, "noteB", .133)
    box((0, 2.98, 2.95), (3.54, 1.71, .59), "snow", .251, (9, 0, -3), 1)
    for y, h in ((-4.08, 3.74), (4.23, 4.46)):
        panel(0, y+.16, (1.48+h)/2, 4.96, h-1.48, .32, "ceramic", .37, .057)
        panel(0, y-.161, h-.41, 1.69, .35, .021, "teal", .17)
    with at((.29, -4.27, 2.53), (0, 5, 0)):
        block(0, -.06, -.91, 1.64, .13, 1.98, "woodM", .043)
        label(0, -.13, .057, 1.43, 1.69, "snow")
        block(0, -.164, .77, .7, .094, .315, "gunmetal")
        for i in range(4):
            label(-.087, -.143, .44 - i*.27, 1.02 - i*.1, .073, "glazeL")
    sweep([(-1.5, -3.49, 1.56), (-1.5, -4.51, 1.56), (-1.99, -4.51, 1.05),
           (-1.99, -4.92, 1.05)], .105, "gunmetal", 6)
    cyl((-1.99, -4.81, 1.05), .149, .52, "orange", UPRIGHT, 0, 8)


def curtain():
    for x in (-4.79, 4.79):
        for y in (-.56, .56):
            wheel(x, y, .19)
        block(x, 0, .45, .34, 1.5, .21, "teal", .051)
        cyl((x, 0, 4.2), .109, 7.25, "steel", b=0, n=8)
    cyl((0, 0, 7.83), .166, 10, "ceramic", (0, 90, 0), .045, 10)
    for i in range(7):
        x = (i-3)*1.37
        torus((x, 0, 7.63), .259, .053, "steel", (0, 90, 0), 6, 4)
    # Continuous, two-sided cloth with pinched folds and a weighted hem.
    bm = bmesh.new()
    rows = []
    for z, amplitude in ((.48, .31), (.85, .305), (6.73, .253), (7.48, .237)):
        row = [(i * .3425 - 4.795, amplitude * sin(pi*i/2), z + .041*cos(i*1.23)) for i in range(29)]
        outline = row + [(x, y+.087, h) for x, y, h in row[::-1]]
        rows.append([bm.verts.new(v) for v in outline])
    for j, (a, b) in enumerate(zip(rows, rows[1:])):
        for i in range(len(a)):
            face = bm.faces.new((a[i-1], a[i], b[i], b[i-1]))
            face.material_index = int(j == 1)
    for row in (rows[0], rows[-1]):
        for i in range(28):
            bm.faces.new((row[i], row[i+1], row[-i-2], row[-i-1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    emit(bm, ["teal", "mint"], angle=74)


def reception():
    for z, w, d, h, m in ((0, 8.62, 4.37, .33, "gunmetal"), (.29, 8.82, 4.6, .24, "orange"),
                           (.51, 8.73, 4.51, 2.45, "teal"), (2.92, 9, 5, .39, "ceramic")):
        rbox((0, 0, z), (w, d, h), m, 1.03, .06 if m=="ceramic" else 0, seg=3, bseg=1)
    panel(-.56, -2.237, 1.75, 4.82, 2.43, .132, "snow", .17)
    for i, s in enumerate(("TAKE A", "NUMBER")):
        words(s, -.56, -2.38, 2.25 - i*.89, .86, "glaze")
    for x in (2.26, 2.59, 2.92, 3.25):
        block(x, -2.262, .56, .091, .086, 2.36, "noteB")
    with at((-2.81, -1.66, 3.31)):
        block(0, 0, 0, 1.57, 1.49, .18, "gunmetal", .059)
        panel(0, .68, .89, 1.49, 1.61, 1.36, "orange", .51, .13)
        panel(0, -.678, .76, 1.14, .34, .091, "ink", .12)
        loft([[(-.39, y, z), (.39, y, z), (.39, y, z+.047), (-.39, y, z+.047)]
              for y,z in ((-.72,.73), (-1.03,.68), (-1.11,.43), (-1.14,-.35))], "snow")
        words("99", 0, -1.153, .05, .42, "ink")
    with at((2.48, -.45, 3.31)):
        lathe([(0, 0), (.59, 0), (.69, .14), (.69, 1.04), (.51, 1.26), (.55, 1.33),
               (.55, 1.48), (0, 1.48)], ["steel", "noteB", "noteB", "noteB", "teal", "teal", "teal"], n=10)
        for i in range(9):
            a = rad(-41 + 41*(i % 3) + 8*(i // 3))
            ico((.64*sin(a), -.64*cos(a), .27 + .31*(i//3)), (.18, .134, .16),
                ("orange", "pink", "yellow", "snow")[i%4], 1)


def bench():
    for x in (-3.22, 3.22):
        block(x, -.07, 0, .54, 2.57, .22, "gunmetal", .078)
        block(x, 0, .21, .39, .61, 1.17, "steel", .063)
    block(0, .1, 1.16, 8.52, .65, .29, "gunmetal", .084)
    for i, x in enumerate((-3, 0, 3)):
        # One-piece injection moulding with rolled nose and kicked backrest.
        section = [(-1.49, 1.44), (-1.29, 1.36), (.59, 1.36), (1.04, 1.54),
                   (1.24, 1.87), (1.51, 3.33), (1.42, 3.49), (1.16, 3.51),
                   (.98, 3.37), (.69, 2.1), (.42, 1.84), (-1.28, 1.84), (-1.49, 1.72)]
        with at((x-1.4, 0, 0), (90, 0, 90)):
            plate(section, 2.8, "teal" if i != 1 else "noteB", b=.128, seg=2)
        for k in (-1, 0, 1):
            box((x + k*.46, .858, 2.91), (.267, .055, .083), "glaze", .019, (-13, 0, 0), 1)
    for x in (-4.38, 4.38):
        sweep([(x, -.91, 1.51), (x, -.91, 2.24), (x, -.71, 2.38), (x, .77, 2.38)], .12, "steel", 7)


def jar(x, y, z, m, scale=1, caption=None):
    with at((x, y, z), scale=scale):
        lathe([(0, 0), (.44, 0), (.49, .08), (.49, .96), (.37, 1.09), (.42, 1.1),
               (.42, 1.34), (0, 1.34)], ["steel", "snow", "snow", "ceramic", m, m, m], n=6 if not caption else 7)
        label(0, -.497, .54, .72, .49, m)
        if caption:
            words(caption, 0, -.504, .54, .234, "ink")


def supplies(long=False):
    width, d = (18, 4) if long else (5, 3)
    block(0, d/2-.17, 0, width-.17, .34, 7.42, "glaze")
    for x in (-width/2+.15, width/2-.15):
        block(x, 0, 0, .29, d-.12, 7.48, "ceramic", 0 if long else .062)
    block(0, 0, 0, width-.28, d-.24, .41 if long else 2.45, "gunmetal")
    if long:
        # Spare stock left on top. Keep an uneven skyline above the closed back.
        for x, w, h in ((-6.1, 3.6, .89), (-2.68, 2.87, 1.41), (5.22, 4.25, 1.1)):
            block(x, .19, 7.42, w, 2.81, h, "ceramic")
            block(x, .19, 7.42+h, w+.13, 2.92, .22, "teal")
            label(x, -1.224, 7.42+h*.53, 1.12, .29, "orange")
    else:
        cyl((0, -1.453, 7.96), .87, .29, "teal", UPRIGHT, 0, 14)
        plaster(0, -1.605, 7.96, .736)
        for x in (-1.1, 1.1):
            block(x, -1.39, .24, 2.14, .2, 2.13, "teal", 0)
            block(x, -1.57, 1.84, .86, .19, .139, "chrome")
    for j in range(4 if long else 3):
        z = .39 + j*2.26 if long else 2.42 + j*2.38
        block(0, 0, z, width, d, .25, "steel" if long else "ceramic", .047 if long else 0)
        if j == (3 if long else 2):
            break
        if long:
            for i in range(6):
                x = (i-2.5)*2.84
                if (i, j) == (1, 2):
                    for s in (-1, 1):
                        jar(x + .63*s, -.94, z+.25, "teal" if s==1 else "orange", 1.14)
                else:
                    h = 1.04 + .27*((i+j)%4)
                    m = ("ceramic", "teal", "noteB")[i%3]
                    block(x, -.21, z+.25, 2.54, 2.91, h, m)
                    block(x, -.21, z+h+.22, 2.67, 3, .207, "snow" if i%2 else "teal")
                    label(x, -1.674, z+h*.65, 1.32, .49, "noteB" if m == "ceramic" else "white")
                    label(x-.13, -1.68, z+h*.65, .73, .114, "gunmetal")
        else:
            for i, x in enumerate((-1.54, -.46, .62)):
                jar(x, -.69, z+.25, ("noteB", "orange", "mint")[(i+j)%3], 1.06,
                    (("OW", "OOPS", "NAP"), ("OOF", "ICE", "WHY"))[j][i])
            for k in range(3):
                block(1.64, -.27, z+.25+k*.51, .81, 2.13, .49, ("noteB", "cream", "teal")[k])
                label(1.64, -1.343, z+.5+k*.51, .58, .121, "orange")


def scanner():
    # Recessed dark endcap blocks sightlines through the scanner bore.
    block(0, 2.02, 0, 13.71, 3.62, 1.21, "teal", .17)
    panel(0, 3.84, 3.53, 13.72, 6.83, 3.38, "snow", 1.16, .21)
    for s in (-1, 1):
        x = 5.71 * s
        panel(x, .47, 3.9, 1.85, 5.38, .19, "teal", .41)
        for i in range(5):
            label(x, .267, 1.96 + i*.25, 1.17, .1, "glaze")
        panel(x, .26, 5.1, 1.41, 1.31, .14, "charcoal", .19)
        label(x, .114, 5.36, 1.04, .31, "noteB")
        for k in (-1, 1):
            dot(x + k*.31, .105, 4.87, .136, "orange" if k==1 else "mint")
    lathe([(0,-1.12), (4.38,-1.12), (4.56,-.76), (4.56,.21), (4.52,.48),
           (4.52,.78), (4.3,1.18), (3.93,1.37), (2.94,1.37), (2.61,1.12),
           (2.52,.74), (2.52,.51), (2.52,-.89), (0,-.89)],
          ["teal", "steel", "ceramic", "teal", "teal", "snow", "snow", "snow",
           "ceramic", "steel", "g_mint", "gunmetal", "screen"], (0, 1.01, 4.5), UPRIGHT, 20)
    # The counterbore continues through the housing face as a dark printed recess.
    dot(0, .442, 4.5, 2.54, "screen", 20)
    for s in (-1, 1):
        panel(3.63*s, -.361, 4.53, .61, 1.36, .097, "teal", .18)
    dot(0, -.372, 8.13, .572, "yellow", 16)
    for s in (-1, 1):
        dot(.198*s, -.384, 8.25, .084, "ink", 7)
    with at((0, -.388, 8.12), UPRIGHT):
        sector(.251, .347, 203, 337, .012, "ink", b=0, n=7)
    block(0, -2.06, 0, 3.56, 3.24, 2.95, "ceramic", .18)
    block(0, -3.68, .21, 3.02, .31, .47, "orange", .086)
    block(0, -1.93, 2.91, 3.62, 4.58, .42, "steel", .092)
    rbox((0, -1.92, 3.31), (3.51, 4.61, .46), "teal", .43, .114, seg=2, bseg=1)
    for x in (-1.31, 1.31):
        block(x, -1.99, 2.73, .19, 4.17, .24, "glaze")


def surgery():
    rbox((0, .27, 0), (3.82, 5.78, .45), "gunmetal", .45, .094, seg=2, bseg=1)
    rbox((0, .27, .43), (2.47, 3.74, 1.49), "steel", .22, .082, seg=2, bseg=1)
    block(0, .27, 1.9, 2.54, 3.79, .29, "teal", .057)
    block(0, .27, 2.18, 2.01, 3.42, .73, "ceramic", .09)
    block(0, 0, 2.89, 4.74, 7.82, .35, "steel", .096)
    for y, d, m in ((-2.61, 2.71, "teal"), (.42, 3.29, "teal"), (3.09, 1.89, "noteB")):
        rbox((0, y, 3.21), (4.84, d, .69), m, .31, .17, seg=2, bseg=1)
    for x in (-1.17, 1.17):
        sweep([(x, -1.43, 1.03), (x, -3.62, 1.03), (x, -3.62, 0)], .13, "steel", 6)
    block(0, -3.11, 1.05, 3.38, 1.73, .27, "orange", .073)
    for i in range(4):
        block(0, -3.67 + i*.36, 1.32, 3.01, .171, .048, "rubber")
    for s in (-1, 1):
        cyl((2.34*s, 2.01, 3.08), .24, .32, "gunmetal", (0, 90, 0), 0, 8)


def rolling_base(r, count=5):
    for i in range(count):
        with at(rot=(0, 0, 360*i/count + 45)):
            wheel(r, 0, .181)
            sweep([(0, 0, .68), (r, 0, .48)], .14, "teal", 5)
    cyl((0, 0, .63), .26, .33, "gunmetal", b=0, n=8)


def lamp():
    rolling_base(1.79)
    cyl((0, 0, 3.03), .201, 4.96, "steel", b=0, n=9)
    cyl((0, 0, 3.77), .248, .34, "orange", b=0, n=9)
    sweep([(0, 0, 5.32), (0, .88, 7.53), (0, .68, 7.82), (0, -1.21, 7.82),
           (0, -1.47, 7.56), (0, -1.47, 6.97)], .204, "snow", 6)
    for y, z in ((0, 5.39), (.73, 7.67), (-1.41, 7.65)):
        cyl((0, y, z), .301, .51, "teal", (0, 90, 0), 0, 8)
    with at((0, -1.51, 6.44), (121, 0, 0)):
        lathe([(0, -.88), (.49, -.81), (1.37, -.59), (1.85, -.33), (1.93, -.21),
               (1.93, .12), (1.82, .24), (1.61, .24), (1.57, .13), (0, .13)],
              ["steel", "ceramic", "ceramic", "teal", "teal", "snow", "snow", "steel", "gunmetal"], n=16)
        for i in range(5):
            with at(rot=(0, 0, i * 72)):
                lathe([(0,.122), (.488,.122), (.48,.245), (.412,.291), (0,.316)],
                      ["gunmetal", "orange", "cream", "g_yellow"], (0, .99, 0), n=9)
        cyl((0, 0, .28), .239, .32, "teal", b=.063, n=8)


def drip():
    rolling_base(1.16)
    cyl((0, 0, 2.12), .136, 3.18, "steel", b=0, n=8)
    cyl((0, 0, 4.92), .081, 2.72, "chrome", b=0, n=8)
    cyl((0, 0, 3.57), .192, .37, "teal", b=.04, n=8)
    sweep([(-.98, 0, 6.16), (-.95, 0, 5.94), (-.74, 0, 5.92), (-.64, 0, 6.29),
           (.61, 0, 6.29), (.76, 0, 6.03), (.95, 0, 6.05), (1, 0, 6.26)], .069, "steel", 6)
    with at((.81, 0, 0)):
        sweep([(-.21, 0, 5.71), (0, 0, 6.09), (.21, 0, 5.71)], .058, "ceramic", 5)
        panel(0, .214, 4.93, 1.11, 1.77, .428, "snow", .21, .056)
        panel(0, -.212, 4.79, .942, 1.24, .058, "orange", .17)
        dot(0, -.278, 4.81, .374, "cream", 14)
        with at((0, -.284, 4.81), UPRIGHT):
            for i in range(7):
                sector(.055, .317, i*360/7, i*360/7+42, .01, "orange", b=0, n=3)
        cyl((0, 0, 3.96), .14, .26, "orange", b=0, n=7)
        sweep(soft([(0, 0, 3.91), (-.08, -.09, 3.37), (-.39, -.18, 2.15),
               (-.73, -.23, 1.55), (-1.19, -.2, 1.45), (-1.51, -.17, 1.84),
               (-1.51, -.1, 2.71), (-.87, 0, 3.53)], .31, 2), .048, "orange", 5)


def wheelchair():
    for s in (-1, 1):
        with at((1.31*s, .52, 1.24), (0, 90, 0)):
            lathe([(.998, -.14), (1.18, -.14), (1.24, -.067), (1.24, .072),
                   (1.18, .14), (.998, .14), (.998, -.14)], "rubber", n=14)
            cyl((0, 0, 0), .23, .44, "steel", b=0, n=8)
            for a in (0, 60, 120):
                block(0, 0, -.047, 2.16, .116, .094, "steel", turn=a)
        x = s * 1.04
        cyl((x, -1.06, .33), .33, .24, "rubber", (0, 90, 0), 0, 9)
        cyl((x, -1.06, .33), .16, .27, "steel", (0, 90, 0), 0, 7)
        sweep([(x, -1.06, .35), (x, -.79, 1.36), (x, .68, 1.31),
               (x, .98, 3.57), (x, 1.16, 3.72), (x, 1.58, 3.72)], .106, "steel", 6)
        cyl((x, 1.46, 3.73), .148, .61, "orange", UPRIGHT, 0, 8)
        sweep([(x, -.81, 1.34), (x, -.81, 2.38), (x, -.66, 2.55), (x, .88, 2.55)], .083, "steel", 6)
        block(x, .01, 2.49, .35, 1.62, .19, "gunmetal", .065)
        sweep([(x, -.74, 1.36), (.87*x, -1.39, .56), (.47*x, -1.43, .53)], .082, "steel", 5)
        block(.53*x, -1.52, .43, .98, .83, .144, "gunmetal", .057)
    block(0, -.05, 1.37, 2.23, 1.85, .34, "teal", .112)
    box((0, .78, 2.56), (2.1, .24, 1.94), "teal", .103, (-8, 0, 0), 1)


def cart():
    for s in (-1, 1):
        for t in (-1, 1):
            wheel(2.09*s, 1.17*t)
            cyl((2.09*s, 1.17*t, 1.84), .117, 2.61, "chrome", b=0, n=6)
        x = s*2.25
        sweep([(x, -.97, 3.08), (x, -.97, 3.66), (x, -.83, 3.81), (x, .83, 3.81),
               (x, .97, 3.66), (x, .97, 3.08)], .104, "steel", 6)
    for z in (.56, 2.98):
        rbox((0, 0, z), (5, 3, .29), "steel", .27, .047, seg=2, bseg=1)
        rbox((0, 0, z+.28), (4.63, 2.59, .038), "gunmetal", .21, 0, seg=1)
        for x in (-2.27, 2.27):
            block(x, -1.41, z, .47, .29, .32, "orange", .06)
    block(0, 0, 2.27, 3.97, 2.72, .71, "teal", .061)
    block(0, -1.96, 2.31, 3.62, 1.34, .12, "steel")
    for x in (-1.75, 1.75):
        block(x, -1.96, 2.41, .128, 1.34, .39, "steel")
    block(0, -2.61, 2.29, 3.84, .18, .63, "ceramic", .063)
    block(0, -2.76, 2.57, 1.23, .21, .13, "gunmetal")
    for i in range(3):
        block(-.99, -.09, .87+i*.33, 1.67, 2.07, .33, "snow" if i!=1 else "noteB", .11)
    block(.98, -.04, .87, 1.51, 1.94, 1.21, "orange", .06)
    label(.98, -1.018, 1.63, 1.12, .51, "snow")
    lathe([(0,0), (.35,0), (.42,.78), (.36,.78), (.36,.67), (0,.67)],
          ["steel", "chrome", "steel", "gunmetal", "ink"], (1.23,.42,3.29), n=8)
    for s in (-1, 0, 1):
        sweep([(1.23+.17*s,.41,3.94), (1.23+.31*s,.41,4.45)], .055, "steel", 5)
        ico((1.23+.31*s,.41,4.45), (.091,.084,.14), "snow", 1)
    with at((-.86, -.56, 3.31), (0, 0, -14)):
        sweep([(-.99, 0, .61), (-.75, 0, .33), (-.21, 0, .21), (.36, 0, .26),
               (.73, 0, .54), (.83, 0, .83)], [.057,.171,.231,.216,.13,.069], "yellow", 7)
        sweep([(.81, 0, .77), (.91, 0, .97)], .084, "woodD", 5)


def counter():
    block(0, .04, 0, 13.41, 3.63, .31, "gunmetal", .047)
    block(0, .16, .29, 13.68, 3.32, 2.32, "glaze")
    for i in range(6):
        x = (i - 2.5)*2.24
        block(x, -1.61, .34, 2.17, .28, 2.26, "teal", .061)
        block(x, -1.861, 2.03, 1.08, .22, .137, "chrome")
    basins(4, 3)
    for z in (3, 3.77):
        block(0, -.34, z, 3.69, 1.18, .164, "orange", .049)
    for x in (-1.61, 1.61):
        block(x, -.34, 3.15, .131, .94, .63, "steel")
    for i in range(5):
        x = (i-2)*.61
        lathe([(0, 0), (.194, 0), (.194, .95 + i*.083), (.194, 1.43), (.227, 1.44), (.227, 1.56), (0, 1.56)],
              ["glaze", ("teal", "orange", "glazeL")[i%3], "noteB", "snow", "snow", "ceramic"],
              (x, -.34, 3.12), n=7)


def plant():
    lathe([(0, 0), (.72, 0), (.81, .13), (.79, .32), (1.01, 1.45), (1.09, 1.51),
           (1.09, 1.72), (.96, 1.72), (.96, 1.61), (0, 1.61)],
          ["gunmetal", "teal", "teal", "ceramic", "snow", "snow", "snow", "woodD", "soil"], n=12)
    cyl((0, -.893, .93), .409, .174, "teal", UPRIGHT, .034, 14)
    plaster(0, -.985, .93, .39)
    for i in range(11):
        h = 1.42 + i*.197
        with at(rot=(0, 0, i*137.51+33)):
            rings = []
            for t, w, rise in ((0,.04,0), (.24,.132,.54), (.54,.41,.91), (.82,.35,1), (1,.019,.74+i*.02)):
                x, z = t*(1.84 - .094*i), 1.58 + h*rise
                rings.append([(x-.14*w,0,z+.21*w), (x,-w,z), (x+.031,0,z-.074), (x,w,z)])
            loft(rings, ("leafC", "leafB", "leafA")[i%3])
    sweep([(.15,-.18,1.63), (.63,-.71,2.45), (1.12,-1.06,3.17),
           (1.49,-1.13,3.52)], [.069,.144,.266,.05], "leafB", 6)
    for i in range(4):
        cyl((.78+.133*i, -.84-.077*i, 2.62+.164*i), .322, .239, "snow" if i%2 else "ceramic",
            (18, 37, 0), .027, 8)


def call():
    panel(0, 0, .21, 1.6, 1.51, .21, "teal", .24, .056)
    for s in (-1, 1):
        for t in (-1, 1):
            cyl((.612*s, -.224, .21 + t*.561), .069, .051, "chrome", UPRIGHT, 0, 8)
    lathe([(0,.2), (.537,.2), (.548,.267), (.514,.333), (.457,.338),
           (.452,.507), (.402,.567), (.32,.588), (0,.588)],
          ["ink", "glaze", "glaze", "gunmetal", "orange", "orange", "orange", "orange"],
          (0,0,.21), UPRIGHT, n=18)
    panel(0, -.021, 1.064, .74, .38, .273, "gunmetal", .162)
    panel(0, -.291, 1.132, .54, .241, .088, "g_red", .111, .034)
    cyl((0, -.134, -.579), .119, .212, "gunmetal", b=0, n=8)
    sweep([(0,-.131,-.61), (0,-.154,-.83), (-.091,-.171,-1.09), (-.29,-.164,-1.23),
           (-.47,-.114,-1.23), (-.61,-.061,-1.16)], .058, "rubber", 6)
    for i in range(4):
        cyl((-.021*i, -.15, -.714 - .077*i), .082, .046, "gunmetal", b=0, n=6)
    cyl((-.61,-.057,-1.16), .108, .117, "teal", UPRIGHT, 0, 8)


def eye():
    panel(0, 0, 0, 2, 3.2, .081, "teal", .123, .024)
    panel(0, -.079, 0, 1.86, 3.07, .024, "snow", .078)
    for s, z, size in (("E",1,.93), ("F P",.34,.59), ("T O Z",-.19,.41),
                       ("L P E D",-.62,.32), ("O W O W",-1.18,.277)):
        words(s, 0, -.106, z, size, "ink")
    label(0, -.109, -.902, 1.65, .062, "orange")
    for x in (-.79,.79):
        cyl((x,-.109,1.38), .044, .021, "steel", UPRIGHT, 0, 8)


def gloves():
    panel(0, 0, 0, 2.4, 1.46, .177, "teal", .134, .041)
    for x, m in ((-.579, "glazeL"), (.579, "teal")):
        panel(x, -.17, .054, 1.073, 1.29, .32, "snow", .134, .046)
        panel(x, -.49, -.007, .786, .497, .028, "ink", .21)
        label(x, -.503, .463, .701, .094, m)
        with at((x, -.495, .12), (-12, 0, -3)):
            plate([(-.19, 0), (-.25, -.34), (-.35, -.52), (-.31, -.58), (-.2, -.49),
                   (-.21, -.81), (-.15, -.83), (-.11, -.59), (-.09, -.91), (-.02, -.92),
                   (.019, -.62), (.046, -.855), (.11, -.84), (.126, -.58), (.17, -.755),
                   (.231, -.73), (.25, -.41), (.16, 0)], .094, m, rot=UPRIGHT, b=.016, seg=1)


def monitor():
    panel(0, 0, 0, 2.6, 2, .47, "ceramic", .22, .083)
    panel(0, -.463, .077, 2.31, 1.49, .052, "screen", .154)
    trace = [(-.86, 0), (-.57, 0), (-.47, .113), (-.36, 0), (-.23, 0), (-.127, -.21),
             (.02, .563), (.165, -.393), (.26, 0), (.46, 0), (.56, .134), (.68, 0), (.87, 0)]
    sweep([(x-.18, -.538, z+.07) for x, z in trace], .032, "g_mint", 6)
    words("72", .861, -.532, .464, .244, "g_mint")
    for i in range(4):
        label(.89, -.531, .104-i*.126, .279-i*.04, .057, "teal")
    for i in range(3):
        cyl((.46+.23*i, -.49, -.804), .077, .095, "orange" if i==2 else "steel", UPRIGHT, .019, 7)
    panel(0, -.47, -.812, .48, .126, .061, "teal", .058)
    for x in (-.91, -.77, -.63, -.49):
        label(x, -.481, -.806, .071, .147, "gunmetal")


def soap():
    panel(0, 0, 0, .9, 1.4, .167, "teal", .117, .042)
    panel(0, -.156, .12, .831, 1.11, .344, "ceramic", .171, .073)
    panel(0, -.494, .17, .248, .66, .027, "glaze", .122)
    panel(0, -.519, .036, .171, .331, .021, "noteB", .08)
    panel(0, -.314, -.435, .67, .234, .29, "teal", .082, .047)
    for i in (-1,0,1):
        label(0, -.611, -.44 + i*.046, .41, .018, "mint")
    cyl((0, -.419, -.598), .091, .162, "steel", b=.023, n=9)
    ball((0, -.419, -.756), (.064, .064, .106), "noteB", n=7)


def poster():
    panel(0, 0, 0, 2.4, 3.2, .082, "teal", .123, .016)
    panel(0, -.079, 0, 2.27, 3.07, .022, "ceramic", .089)
    for s, z in (("WALK", 1.12), ("IT OFF", .536)):
        words(s, 0, -.11, z, .532, "glaze")
    dot(0, -.113, -.615, .808, "teal", 20)
    plaster(0, -.116, -.615, .714)
    for x in (-.963,.963):
        for z in (-1.35,1.35):
            dot(x,-.109,z,.048,"steel",7)


MODELS = {
    "WardBed": piece(bed, (5, 9, 4.5)),
    "WardCurtain": piece(curtain, (10, 1.5, 8)),
    "ClinicDesk": piece(reception, (9, 5, 3.8)),
    "WaitingBench": piece(bench, (9, 3, 3.5)),
    "MedCabinet": piece(supplies, (5, 3, 7.5)),
    "MedShelf": piece(lambda: supplies(True), (18, 4, 7.5)),
    "Scanner": piece(scanner, (14, 8, 9)),
    "SurgeryTable": piece(surgery, (5, 8, 4)),
    "SurgeryLamp": piece(lamp, (4, 4, 8)),
    "DripStand": piece(drip, (2.5, 2.5, 6.5)),
    "Wheelchair": piece(wheelchair, (3, 3.5, 3.8)),
    "InstrumentCart": piece(cart, (5, 3, 3.8)),
    "ClinicCounter": piece(counter, (14, 4, 4)),
    "PlantCast": piece(plant, (3, 3, 5)),
    "CallButton": piece(call, (1.6, .6, 2.2), "wall"),
    "EyeChart": piece(eye, (2, .12, 3.2), "wall"),
    "GloveBoxes": piece(gloves, (2.4, .6, 1.6), "wall"),
    "WallMonitor": piece(monitor, (2.6, .6, 2), "wall"),
    "SoapBox": piece(soap, (.9, .6, 1.4), "wall"),
    "ClinicPoster": piece(poster, (2.4, .12, 3.2), "wall"),
}

if __name__ == "__main__":
    run(MODELS)

