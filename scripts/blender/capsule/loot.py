"""The things a crew can carry. One mesh each, centred when exported, front -Y. Uses the Boss's Desk kit, 1 unit is 1 stud."""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"))
from kit import *  # noqa: F403


def beans():
    lathe([(0, .03), (.44, .03), (.46, 0), (.5, .03), (.5, .1), (.47, .13), (.47, 1.22), (.5, 1.25), (.5, 1.32), (.46, 1.35), (.44, 1.31), (0, 1.31)],
          ["steel", "chrome", "chrome", "chrome", "steel", "orange", "steel", "chrome", "chrome", "steel", "chrome"], n=18)
    lathe([(.476, .4), (.482, .42), (.482, .98), (.476, 1.0)], "cream", n=18, arc=130, start=205)
    for x, z in ((-.12, .7), (.1, .62), (.02, .84)):
        ball((x, -.475, z), (.09, .03, .06), "darkred", (0, 35, 0), 8)
    ball((.36, .3, .75), (.16, .16, .2), "gunmetal", n=8)                                # the dent
    torus((0, 0, 1.33), .12, .025, "steel", (0, 0, 0), 10, 5)


def mug():
    lathe([(0, .06), (.36, .06), (.38, 0), (.44, .04), (.45, .95), (.42, .99), (.38, .95), (.37, .62), (0, .62)], ["ceramic"] * 7 + ["coffee"], n=18)
    torus((.52, 0, .5), .24, .07, "ceramic", (90, 0, 0), 14, 6)
    lathe([(.452, .3), (.458, .31), (.458, .43), (.452, .44)], "red", n=18)
    text("BOSS", (0, -.47, .66), .2, "ink", depth=.02)


def fish():
    lathe([(0, -.95), (.12, -.85), (.26, -.5), (.33, 0), (.3, .4), (.18, .75), (.06, .9), (0, .92)], "glazeL", (0, 0, 0), (0, 90, 0), 12, scale=(1, .62, 1))
    lathe([(0, -.86), (.12, -.75), (.22, -.45), (.26, 0), (.2, .4), (0, .7)], "snow", (0, 0, -.1), (0, 90, 0), 10, scale=(1, .6, 1))
    for s in (-1, 1):
        plate([(0, 0), (.42, .36 * s), (.34, .02 * s)], .07, "glaze", (.78, .035, 0), (90, 0, 0), b=.02, seg=1)
        ball((-.6, s * .15, .1), (.12, .05, .12), "snow", n=10), ball((-.62, s * .195, .1), (.055, .03, .055), "ink", n=8)
        box((-.56, s * .2, .24), (.22, .04, .05), "ink", 0, (0, 14, 0))                  # suspicious eyebrows
        plate([(0, 0), (.3, -.12), (.26, .1)], .04, "glaze", (-.18, s * .2 + .02, -.05), (90, 0, 0), b=0)
    plate([(-.35, 0), (.35, 0), (.2, .24), (-.1, .28)], .07, "glaze", (0, .035, .27), (90, 0, 0), b=.02, seg=1)


def pizza():
    rbox((0, 0, 0), (1.62, 1.62, .22), "cream", .06, .03, seg=1, bseg=1)
    rbox((0, 0, .2), (1.58, 1.58, .05), "red", .05, .01, seg=1, bseg=1)
    cyl((0, 0, .28), .62, .08, "crust", b=.03, n=20), cyl((0, 0, .33), .52, .04, "cheese", b=.01, n=18)
    for a, r in ((20, .3), (95, .34), (170, .3), (240, .33), (310, .3), (0, 0)):
        cyl((r * cos(rad(a)), r * sin(rad(a)), .36), .1, .04, "tomato", b=.01, n=8)
    for a in (-30, 60, 140, 205):
        box((.62 * cos(rad(a)) * 1.02, .62 * sin(rad(a)) * 1.02, .3), (.16, .16, .12), "snow", .03, (0, 0, a), 1)      # frost


def cheese():
    bm = plate_bm([(-.5, -.72), (.5, -.72), (0, .78)], .72, .05)
    cuts = []
    for c, r in (((-.2, -.76, .4), .15), ((.24, -.74, .22), .11), ((.12, -.74, .56), .08), ((-.36, -.1, .5), .16), ((.3, .05, .25), .14), ((0, .1, .76), .13), ((.1, -.4, .75), .1)):
        b = bmesh.new()
        bmesh.ops.create_icosphere(b, subdivisions=2, radius=r)
        bmesh.ops.translate(b, vec=c, verts=b.verts)
        cuts.append((b, 1))
    emit(carve(bm, cuts), ["cheese", "yellow"])
    with at((0, 0, 0)):
        plate([(-.52, -.74), (.52, -.74), (.52, -.66), (-.52, -.66)], .74, "red", (0, 0, 0), b=.01, seg=1)
    sweep([(0, -.7, .76), (0, -.7, 1.12)], .025, "woodL", 6), plate([(0, 0), (.36, .1), (0, .2)], .03, "blue", (0, -.69, .9), (90, 0, 0), b=0)


def plush():
    ball((0, 0, .95), (.52, .5, .56), "lilac", n=16)
    for k in range(7):
        a = rad(k * 360 / 7 + 12)
        x, y = cos(a), sin(a)
        sweep(curve([(x * .25, y * .25, .62), (x * .46, y * .46, .3), (x * .66, y * .66, .12), (x * .74, y * .74, .24)], 3), [.15] * 5 + [.12, .11, .1, .08, .06], "violet", 7)
    for s in (-1, 1):
        cyl((s * .2, -.46, 1.02), .13, .06, "ink", (84, 0, 0), .02, 12), cyl((s * .2 + .04, -.5, 1.06), .04, .04, "snow", (84, 0, 0), .01, 8)
        ball((s * .36, -.4, .84), (.09, .04, .06), "pink", n=8)
        plate([(0, 0), (.34, .2), (.06, .42)], .08, "violet", (s * .36 - (0 if s > 0 else 0), .04, 1.1), (90, 0, 0) if s > 0 else (90, 0, 180), b=.02, seg=1)
    sweep([(-.08, -.49, .86), (0, -.52, .83), (.08, -.49, .86)], .018, "ink", 5)
    box((.5, .2, .55), (.03, .24, .3), "paper", 0, (0, 0, 20))                             # price tag


def pineapple():
    lathe([(0, 0), (.3, .03), (.5, .25), (.56, .55), (.5, .88), (.3, 1.08), (0, 1.12)], "glazeL", n=16)
    for r in range(4):
        z, R = .2 + r * .24, (.5, .575, .565, .46)[r]
        for k in range(9):
            a = rad(k * 40 + r * 20)
            with at((R * cos(a), R * sin(a), z), (0, 0, k * 40 + r * 20)):
                ico((0, 0, 0), (.07, .13, .13), "noteB", 1, flat=True)
    for r, (n, h, t) in enumerate(((6, .5, 48), (5, .62, 26), (3, .7, 8))):
        for k in range(n):
            with at((0, 0, 1.06), (0, 0, k * 360 / n + r * 30)):
                with at((.06, 0, 0), (0, t, 0)):
                    plate([(-.11, 0), (.11, 0), (.07, h * .6), (0, h), (-.07, h * .6)], .04, "teal" if r % 2 else "darkgreen", (0, 0, 0), (90, 0, 90), b=0)
    for k in range(5):
        a = rad(k * 72 + 9)
        lathe([(0, -.22), (.05, 0), (0, .02)], "snow", (.54 * cos(a), .54 * sin(a), .3), n=5)


def briefcase():
    rbox((0, 0, 0), (1.62, .5, 1.1), "woodD", .1, .07, seg=2)
    box((0, 0, .72), (1.65, .53, .05), "brass", .01, seg=1)
    for x in (-.76, .76):
        for z in (.06, 1.04):
            box((x, 0, z), (.18, .55, .18), "brass", .04, seg=1)
    for x in (-.45, .45):
        rbox((x, -.27, .62), (.2, .08, .24), "brass", .03, .02, seg=1)
    sweep(soft([(-.28, 0, 1.08), (-.28, 0, 1.3), (.28, 0, 1.3), (.28, 0, 1.08)], .12, 3), .055, "leather", 7)
    box((.86, -.1, .5), (.24, .05, .3), "paper", 0, (0, 0, 0)), box((-.3, -.262, .32), (.42, .03, .26), "noteY", 0, (0, 8, 0))


def meat():
    for z in (.12, .62, 1.12):
        for s in (-1, 1):
            box((0, s * .85, z), (2.4, .1, .36), "woodL", .03, seg=1), box((s * 1.15, 0, z), (.1, 1.62, .36), "woodM", .03, seg=1)
    box((0, 0, .06), (2.3, 1.7, .1), "woodD", 0)
    for x in (-1.1, 1.1):
        for y in (-.8, .8):
            box((x, y, .68), (.2, .2, 1.34), "woodD", .03, seg=1)
    with at((-.5, .1, 1.2), (0, 14, 20)):
        lathe([(0, -.62), (.3, -.56), (.44, -.2), (.4, .25), (.2, .55), (.1, .62)], "tomato", (0, 0, 0), (0, 90, 0), 12)
        sweep([(.5, 0, 0), (1.0, 0, 0)], .09, "ceramic", 8), ball((1.05, .07, 0), .13, "ceramic", n=8), ball((1.05, -.07, 0), .13, "ceramic", n=8)
    with at((.62, -.28, 1.2), (8, 0, -12)):
        rbox((0, 0, -.1), (.9, .72, .34), "darkred", .28, .1, seg=3), sweep(curve([(-.4, .2, .22), (-.1, -.1, .26), (.2, .12, .26), (.42, -.12, .22)], 3), .045, "snow", 5)
    with at((.35, .5, 1.26), (0, 0, 70)):
        for k in range(3):
            ball((-.4 + k * .42, 0, .02 + .05 * (k % 2)), (.24, .13, .13), "copper", n=8)
    text("?", (0, -.92, .64), .8, "ink", depth=.03)


def register():
    rbox((0, 0, 0), (2.2, 1.9, .62), "steel", .12, .07, seg=2)
    rbox((0, -.97, .1), (1.9, .1, .4), "gunmetal", .05, .03, seg=1, bseg=1), box((0, -1.04, .3), (.5, .06, .08), "chrome", .02, seg=1)
    bm = plate_bm([(-.9, .58), (.9, .58), (.9, 1.12), (.1, 1.5), (-.0, 1.5), (-.9, .84)], 1.9, .06)
    with at((.95, 0, 0), (90, 0, -90)):
        emit(bm, "red")
    a = 27
    for r in range(4):
        for k in range(5):
            y = -.72 + r * .2
            box((-.72 + k * .24, y, .93 + (y + .9) * .66 + .05), (.18, .15, .12), ("ceramic", "ceramic", "noteY", "noteG")[r] if k < 4 else "orange", .03, (a, 0, 0), 1)
    rbox((0, .5, 1.45), (1.5, .3, .42), "charcoal", .08, .05, seg=2), box((0, .34, 1.68), (1.3, .03, .28), "screen", 0)
    text("$0.01", (0, .32, 1.68), .26, "mint", depth=.02)
    sweep([(1.02, -.2, .9), (1.2, -.2, .9), (1.28, -.5, 1.2)], .05, "chrome", 7), ball((1.3, -.55, 1.24), .1, "ink", n=8)
    box((.52, .1, 1.5), (.4, .02, .5), "paper", 0, (-20, 0, 0))


def parcel():
    rbox((0, 0, 0), (2.2, 2.0, 1.55), "woodL", .08, .05, seg=2)
    for x in (-.62, .62):                                                                 # yellow and black straps
        box((x, 0, .78), (.26, 2.05, 1.6), "yellow", .03, seg=1)
        for k in range(3):
            box((x, -1.03, .3 + k * .48), (.27, .03, .16), "ink", 0, (0, 28, 0))
    for x in (-1.06, 1.06):
        for y in (-.96, .96):
            box((x, y, .78), (.22, .22, 1.62), "gunmetal", .04, seg=1)
    box((0, -1.02, .82), (.66, .05, .62), "paper", .01, seg=1), text("URGENT", (0, -1.06, .96), .15, "red", depth=.02)
    for k in range(3):
        box((-.16 + k * .16, -1.055, .72), (.06, .01, .2), "ink", 0)
    rbox((0, .1, 1.55), (.82, .62, .28), "charcoal", .08, .05, seg=2)                     # the tracker that will not shut up
    cyl((.2, .1, 1.84), .12, .1, "red", b=.03, n=12), box((-.14, -.03, 1.835), (.34, .22, .02), "mint", 0)
    sweep([(-.32, .32, 1.8), (-.36, .34, 2.35)], .03, "chrome", 6), ball((-.36, .34, 2.4), .08, "red", n=8)


def egg():
    lathe([(0, 0), (.2, .02), (.36, .16), (.43, .4), (.4, .66), (.27, .9), (.12, 1.02), (0, 1.05)], "cream", n=18)
    for a, z, r in ((20, .3, .05), (95, .62, .06), (150, .42, .04), (230, .7, .05), (300, .35, .06), (335, .8, .04)):   # freckles
        w = .42 if z < .5 else .36
        ball((w * cos(rad(a)), w * sin(rad(a)), z), (r, r, r), "crust", n=6)
    sweep([(-.2, -.39, .62), (-.1, -.42, .55), (-.02, -.41, .64), (.08, -.42, .55), (.17, -.4, .63)], .018, "ink", 5)      # a worried crack
    for x in (-.13, .13):
        ball((x, -.4, .42), (.05, .03, .07), "ink", n=8)


def cash():
    for k, turn in enumerate((-5, 4, -2)):
        rbox((0, 0, .02 + k * .15), (1.3, .72, .13), "leafB" if k % 2 else "green", .04, .02, (0, 0, turn), seg=1, bseg=1)
        rbox((0, 0, .06 + k * .15), (1.34, .76, .03), "cream", .04, .01, (0, 0, turn), seg=1, bseg=1)
    box((0, 0, .24), (.3, .8, .5), "paper", .02, seg=1), cyl((0, 0, .48), .2, .05, "yellow", b=.01, n=14), text("$", (0, -.02, .54), .28, "ink", (0, 0, 0), depth=.02)
    for s in (-1, 1):                                                                     # tiny wings
        plate([(0, 0), (.34, .22), (.3, .06), (.4, .04), (.26, -.08)], .05, "snow", (s * .62, .1, .34), (90, 0, 0 if s > 0 else 180), b=.01, seg=1)


def of(make):
    def build():
        make()
        return {"ground": None, "reach": 1.2}
    return build


if __name__ == "__main__":
    run({k: of(f) for k, f in {"Beans": beans, "Mug": mug, "Fish": fish, "Pizza": pizza, "Cheese": cheese, "Plush": plush, "Pineapple": pineapple,
                               "Briefcase": briefcase, "Meat": meat, "Register": register, "Parcel": parcel, "Egg": egg, "Cash": cash}.items()})
