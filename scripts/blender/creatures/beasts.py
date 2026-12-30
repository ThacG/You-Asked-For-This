"""Third shift: bear, gorilla, yeti, wizard and devil on the figure's skeleton, and the dragon, the snake and the bees on their own.

Build with boss_desk/make.sh build ../creatures/beasts.py [piece names]. Looks down -Y, feet on z 0. The joints are repeated in
src/run/shared/CrowdArt.luau.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from people import HIP, KNEE, SHOULDER, ELBOW, piece, skin, upper, thigh, shin, torso, neck, tie, eye, ragged
from people2 import figure, front, rings, band, spike, brow, bite, shell, grin, glove, sleeve, SIDES
from kit import at, ball, box, cyl, ico, lathe, plate, run, sweep, UPRIGHT, sin, cos, rad


def tufts(spots, r, mat, side=True):
    """Fur that sticks out: (from, to) for each lock, mirrored."""
    for a, b in spots:
        for s in SIDES if side else (1,):
            spike((s*a[0], *a[1:]), (s*b[0], *b[1:]), r, mat, .03, 5)


def paw(s, mat, pad, claws, size=1.0, x=1.36, z=1.8):
    """A blunt front paw with four claws."""
    with at((s*x, -.06, z), scale=(size*s, size, size)):
        rings([(-.62, .2, .26, -.1), (-.48, .36, .42, -.08), (-.14, .4, .42), (.2, .3, .3)], mat, 9)
        ball((-.1, -.08, -.52), (.2, .26, .16), pad, n=7)
        for k in range(4):
            y = -.36 + k*.2
            spike((.06, y, -.5), (-.04, y - .06, -.86), .085, claws, .02, 5)


def hairy(s, z0, z1, r, mat, x=0, n=8):
    ragged(s, z0, r, mat, n, x)
    if z1:
        ragged(s, z1, r*1.04, mat, n, x)


# ---------------------------------------------------------------- the bear: a bib, a fork and no patience
FUR, FURL, FURD = "woodD", "tan", "bark"


def bear_body():
    rings([(1.72, .62, .56), (1.98, 1.12, .98, -.06), (2.5, 1.32, 1.2, -.12), (3.1, 1.34, 1.12, -.08), (3.65, 1.3, .92), (4.05, 1.0, .74), (4.36, .56, .5)], FUR, 14)
    ball((0, -.62, 2.7), (.92, .66, 1.0), FURL, n=12)
    ball((0, 1.05, 2.05), (.34, .3, .34), FURD, n=8)
    # The bib: he was invited to lunch.
    band((0, -.02, 4.03), .92, .2, "snow", .8, 14)
    front([(-.62, 3.95), (.62, 3.95), (.86, 3.1), (.46, 2.62), (0, 2.5), (-.46, 2.62), (-.86, 3.1)], -1.16, .1, "snow", .03)
    for x, z in ((-.4, 3.55), (0, 3.55), (.4, 3.55), (-.56, 3.2), (-.2, 3.2), (.2, 3.2), (.56, 3.2), (-.36, 2.86), (0, 2.86), (.36, 2.86)):
        box((x, -1.29, z), (.19, .12, .19), "red", 0, seg=1)
    tufts((((1.16, .1, 3.7), (1.62, .1, 3.5)), ((1.22, .1, 2.9), (1.62, .14, 2.55)), ((.6, .8, 3.9), (.9, 1.25, 3.7)), ((.4, 1.0, 3.2), (.62, 1.5, 2.9))), .3, FURD)


def bear_head():
    rings([(4.6, .84, .8), (4.86, 1.08, 1.0), (5.35, 1.12, 1.0), (5.8, .92, .84), (6.1, .48, .46)], FUR, 14)
    for s in SIDES:
        with at((s*.84, .06, 6.02), (0, s*24, 0)):
            cyl((0, 0, 0), .4, .3, FURD, (90, 0, 0), .06, 10)
            cyl((0, -.13, -.02), .24, .1, FURL, (90, 0, 0), .02, 8)
        eye(s*.4, 5.36, .21, .5, "noteY", look=(-s*.15, -.05), y=-.92)
        brow(s, .42, -1.0, 5.66, FURD, -24, .62)
        spike((s*.95, -.2, 4.95), (s*1.42, -.1, 4.6), .3, FURD)
        spike((s*1.0, -.05, 5.3), (s*1.4, .1, 5.1), .28, FUR)
    rings([(4.62, .58, .42, -.95), (4.82, .66, .5, -1.0), (5.06, .5, .42, -.98), (5.18, .3, .3, -.94)], FURL, 11)
    ball((0, -1.42, 5.02), (.27, .18, .19), "ink", n=9)
    bite(True, 5, 1.25, .17, .15, True)


def bear_jaw():
    grin(FURL, .74, 1.24, 4.02)
    bite(False, 4, 1.2, .17, .12, True)


def bear_arm(s):
    upper(s, FUR, .52)
    for i in (0, 1):
        spike((s*1.42, .02, 3.5-i*.36), (s*1.9, .08, 3.16-i*.36), .26, FURD, .03, 5)


def bear_fore(s):
    sleeve(s, FUR, .47)
    spike((s*1.55, .06, 2.62), (s*1.96, .12, 2.2), .24, FURD, .03, 5)
    paw(s, FURD, "pink", "cream", 1.2)


def bear_leg(s):
    thigh(s, FUR, .58)


def bear_shin(s):
    x = s*KNEE[0]
    rings([(.3, .46, .5, .02), (.7, .44, .46), (1.12, .47, .48), (1.36, .34, .34)], FUR, 9, x)
    rings([(0, .42, .7, -.18), (.2, .48, .74, -.2), (.44, .38, .5, -.04)], FURD, 10, x)
    for k in range(4):
        spike((x - .28 + k*.19, -.84, .16), (x - .3 + k*.2, -1.16, .05), .09, "cream", .02, 5)


# ---------------------------------------------------------------- the gorilla: works for a moving company
COAT, HIDE = "charcoal", "gunmetal"


def gorilla_body():
    rings([(1.84, .6, .54), (2.05, .96, .8), (2.5, 1.12, .92, -.04), (3.0, 1.34, .98, -.02), (3.55, 1.56, 1.0, .05), (3.98, 1.4, .86, .1), (4.34, .72, .6, .02)], COAT, 14)
    shell([(2.42, 1.2, 1.0, -.02), (3.0, 1.43, 1.08, 0), (3.55, 1.6, 1.1, .05), (4.05, 1.24, .92, .1)], 24, 336, 14, ["orange", "darkred"], .07)
    for s in SIDES:
        front([(s*.42, 2.44), (s*.72, 2.44), (s*.8, 4.02), (s*.5, 4.02)], -.93, .12, "noteY", .02)
    band((0, -.02, 2.72), 1.3, .17, "noteY", .82, 14)
    for s in SIDES:                                                                     # bare chest
        ball((s*.3, -.9, 3.5), (.36, .22, .3), HIDE, n=7)
    band((0, 0, 2.28), 1.08, .2, "leather", .86, 14)
    box((0, -.96, 2.28), (.34, .12, .28), "gold", .04, seg=1)
    box((1.0, -.28, 2.02), (.34, .5, .46), "tan", 0, seg=1)                             # tape measure and tape
    cyl((-1.02, -.3, 2.02), .3, .22, "yellow", (0, 90, 0), 0, 9)


def gorilla_head():
    rings([(4.42, .74, .74, .05), (4.75, .92, .86, .02), (5.2, .9, .86, .04), (5.6, .74, .8, .12), (5.86, .5, .56, .2)], COAT, 13)
    rings([(4.62, .66, .3, -.72), (4.9, .68, .3, -.74), (5.25, .74, .28, -.72), (5.46, .56, .2, -.7)], HIDE, 11)
    rings([(4.62, .6, .42, -.86), (4.8, .62, .46, -.9), (5.0, .42, .32, -.86)], HIDE, 10)
    for s in SIDES:
        ball((s*.12, -1.22, 4.94), (.09, .07, .07), "ink", n=5)
        eye(s*.31, 5.2, .17, .5, "noteY", look=(-s*.12, 0), y=-.92)
        ball((s*.96, 0, 5.05), (.12, .22, .26), HIDE, n=8)
    box((0, -.98, 5.4), (1.24, .26, .2), COAT, .08, (12, 0, 0), 1)                       # one brow is enough
    with at((0, .1, 5.62), (-7, 4, 0), 1.14):                                            # a hard hat, two sizes too small
        lathe([(.86, 0), (.9, .06), (.86, .12), (.8, .34), (.58, .58), (.24, .7), (0, .72)], "yellow", n=14)
        plate([(-.6, 0), (.6, 0), (.4, .4), (-.4, .4)], .08, "yellow", (0, -.7, .05), (180, 0, 0), .02, 1)
        box((0, 0, .6), (.24, 1.2, .24), "yellow", .06, seg=1)
        box((0, -.8, .34), (.4, .1, .28), "snow", .03, seg=1)
    bite(True, 4, 1.18, .2, .14, True)


def gorilla_jaw():
    grin(HIDE, .72, 1.2, 4.0)
    bite(False, 4, 1.16, .2, .13)


def gorilla_arm(s):
    upper(s, COAT, .56)
    ball((s*1.2, 0, 3.72), (.6, .56, .5), COAT, n=8)
    for i in (0, 1):
        spike((s*1.55, .04, 3.3-i*.3), (s*1.98, .1, 2.92-i*.32), .25, "ink", .03, 5)


def gorilla_fore(s):
    x = ELBOW[0]
    rings([(1.7, .4, .4, -.04), (2.0, .52, .52, -.03), (2.45, .56, .54), (2.85, .48, .46), (3.0, .3, .3)], COAT, 10, s*(x + .1))
    spike((s*1.84, .04, 2.6), (s*2.2, .1, 2.1), .25, "ink", .03, 5)
    band((s*1.41, -.04, 1.72), .5, .2, "orange", 1, 10)
    glove(s, "tan", 1.62, 1.42, 1.36)


def gorilla_leg(s):
    thigh(s, COAT, .52)


def gorilla_shin(s):
    x = s*KNEE[0]
    rings([(.3, .4, .42, .02), (.7, .4, .42), (1.12, .43, .44), (1.36, .32, .32)], COAT, 9, x)
    rings([(0, .34, .62, -.16), (.18, .38, .66, -.18), (.42, .32, .42, -.02)], HIDE, 10, x)
    for k in range(3):
        ball((x + (.22 - k*.2)*s, -.86, .13), (.13, .17, .13), HIDE, n=6)


# ---------------------------------------------------------------- the yeti: dressed for the office air conditioning
SNOWY, ICY, FACE = "snow", "ceramic", "blue"


def yeti_body():
    rings([(1.5, .9, .8), (1.75, 1.2, 1.02), (2.3, 1.3, 1.06, -.04), (3.0, 1.32, 1.0, -.02), (3.6, 1.42, .94, .04), (4.02, 1.16, .8, .06), (4.34, .6, .56)], SNOWY, 14)
    for row, (z, w, d) in enumerate(((1.66, 1.18, 1.0), (2.45, 1.32, 1.08), (3.2, 1.36, 1.02))):
        for i in range(8):
            a = 45*i + 22*(row % 2)
            with at((w*sin(rad(a)), -d*cos(rad(a)), z + .24), (-14, 0, a)):
                front([(-.45, .2), (.45, .2), (.1*(i % 3 - 1), -.56)], .02, .16, ICY if (i + row) % 2 else SNOWY)
    rings([(3.92, .98, .82, 0), (4.1, 1.08, .92, 0), (4.3, .92, .8, 0)], "red", 14)        # knitted by grandma
    with at((.42, -1.16, 3.98), (4, 6, 0)):
        front([(-.24, 0), (.24, 0), (.3, -1.3), (-.18, -1.3)], 0, .16, "red", .03)
        front([(-.23, -.75), (.26, -.75), (.28, -.98), (-.2, -.98)], -.03, .16, "cream")
        for k in range(3):
            front([(-.18+k*.17, -1.28), (-.04+k*.17, -1.28), (-.11+k*.17, -1.52)], 0, .1, "cream")


def yeti_head():
    rings([(4.55, .84, .8, .02), (4.9, 1.1, .96, .02), (5.4, 1.1, .96, .04), (5.85, .84, .78, .08), (6.15, .4, .4, .1)], SNOWY, 13)
    rings([(4.62, .72, .3, -.74), (4.95, .8, .3, -.8), (5.35, .8, .28, -.78), (5.6, .56, .2, -.7)], FACE, 12)
    for s in SIDES:
        eye(s*.36, 5.26, .24, .42, "noteY", look=(-s*.18, -.05), y=-.98)
        brow(s, .4, -1.08, 5.58, ICY, -20, .7)
        sweep([(s*.62, 0, 5.75), (s*1.0, -.05, 6.15), (s*.98, -.15, 6.6)], [.24, .17, .03], "stoneD", 7)
        cyl((s*1.16, 0, 5.12), .44, .34, "red", (0, 90, 0), .06, 9)                       # ear muffs
        spike((s*.94, -.2, 4.8), (s*1.42, -.16, 4.35), .34, ICY)
        spike((s*.7, -.6, 4.75), (s*.98, -.72, 4.3), .26, SNOWY)
    sweep([(-1.18, 0, 5.3), (-.96, .02, 6.0), (0, .04, 6.3), (.96, .02, 6.0), (1.18, 0, 5.3)], .09, "steel", 4)
    ball((0, -1.12, 5.02), (.18, .13, .13), "navy", n=8)
    spike((0, -.2, 6.0), (.22, -.5, 6.5), .3, ICY)
    bite(True, 4, .98, .22, .16, True)


def yeti_jaw():
    grin(FACE, .74, .98, 4.02)
    bite(False, 3, .96, .22, .16, True)
    for x in (-.5, 0, .5):
        spike((x, -.72 + abs(x)*.3, 4.12), (x*1.05, -.86 + abs(x)*.3, 3.62), .24, ICY)


def yeti_arm(s):
    upper(s, SNOWY, .56)
    hairy(s, 3.2, None, .56, ICY, s*1.2)


def yeti_fore(s):
    rings([(1.85, .44, .44, -.05), (2.15, .58, .56, -.03), (2.6, .55, .53), (2.95, .3, .3)], SNOWY, 10, s*1.36)
    hairy(s, 2.3, None, .57, ICY, s*1.36)
    glove(s, FACE, 1.55, 1.4, 1.55)


def yeti_leg(s):
    thigh(s, SNOWY, .54)
    ragged(s, 1.5, .52, ICY, 9, s*.555)


def yeti_shin(s):
    x = s*KNEE[0]
    rings([(.26, .5, .54, .02), (.6, .5, .5), (1.05, .46, .46), (1.36, .32, .32)], SNOWY, 9, x)
    ragged(s, .62, .52, ICY, 9, x)
    rings([(0, .44, .78, -.24), (.18, .5, .84, -.26), (.4, .36, .5, -.06)], FACE, 10, x)
    for k in range(3):
        ball((x + (.28 - k*.27)*s, -1.08 + abs(k-1)*.06, .15), (.16, .2, .15), FACE, n=5)


# ---------------------------------------------------------------- the wizard: retired twice, came back for the magic
ROBE, STAR = "navy", "gold"


def star(c, r, rot=(0, 0, 0), mat=STAR):
    with at(c, rot):
        front([((r if i % 2 == 0 else r*.45)*sin(rad(36*i)), (r if i % 2 == 0 else r*.45)*cos(rad(36*i))) for i in range(10)], 0, .07, mat)


def wizard_body():
    rings([(.62, 1.12, 1.0), (.76, 1.2, 1.06), (1.4, 1.02, .88), (2.4, .78, .62), (3.0, .84, .64), (3.55, .98, .64), (3.95, .78, .52), (4.12, .44, .4)], ROBE, 14)
    band((0, 0, .72), 1.22, .18, STAR, .89, 14)
    band((0, 0, 2.42), .86, .17, "tan", .8, 14)
    sweep([(.3, -.72, 2.4), (.36, -.84, 2.0), (.3, -.94, 1.62)], [.08, .07, .1], "tan", 6)
    for x, z, y, a, r in ((-.55, 1.3, -.86, -30, .2), (.62, 1.05, -.88, 32, .17), (.86, 1.85, -.56, 56, .15)):
        star((x, y, z), r, (-8, 0, a))
    for i in range(8):                                                                  # a short cape
        a = 52 + 256/7*i
        with at((1.04*sin(rad(a)), -.66*cos(rad(a)), 3.7), (-10, 0, a)):
            front([(-.36, .34), (.36, .34), (.3, -.56), (0, -.72), (-.3, -.56)], .04, .09, "violet")
    neck("skin")


def wizard_head():
    rings([(4.62, .74, .78), (4.92, .9, .88), (5.35, .92, .88), (5.75, .78, .76), (5.95, .5, .5)], "skin", 14)
    for s in SIDES:
        eye(s*.34, 5.24, .21, .46, "snow", look=(-s*.1, .05), y=-.8)
        with at((s*.36, -.98, 5.22), (90, 0, 0)):                                         # reading glasses
            lathe([(.24, -.03), (.31, 0), (.24, .03)], STAR, n=9)
        with at((s*.42, -.98, 5.66), (0, s*-16, s*10)):
            front([(-.36, -.1), (.42, -.12), (.62, .14), (.1, .2), (-.32, .14)], 0, .22, "snow", .03)
        spike((s*.84, -.1, 5.0), (s*1.22, .02, 4.5), .3, "snow")
        spike((s*.82, .2, 5.3), (s*1.32, .3, 4.86), .32, "ceramic")
        sweep([(s*.12, -1.0, 4.86), (s*.5, -1.04, 4.76), (s*.92, -.96, 4.95)], [.15, .14, .03], "snow", 4)
    box((0, -1.02, 5.22), (.16, .05, .06), STAR, 0, seg=1)
    ball((0, -1.04, 5.04), (.19, .23, .19), "pink", n=7)
    with at((0, .06, 5.74), (-8, -4, 0)):
        lathe([(0, 0), (1.42, -.1), (1.62, 0), (1.42, .1), (.86, .14)], ROBE, n=16)
        lathe([(.86, .1), (.92, .18), (.84, .4), (.78, .42)], STAR, n=14)
        sweep([(0, 0, .1), (0, .04, .75), (-.06, .16, 1.4), (-.26, .34, 1.98), (-.62, .5, 2.3), (-1.0, .52, 2.16)], [.84, .7, .5, .32, .18, .04], ROBE, 10)
        star((-1.02, .46, 2.02), .24, (0, 0, 20))
        for x, y, z, a, r in ((.3, -.66, .82, 20, .17), (-.36, -.42, 1.3, -30, .14)):
            star((x, y, z), r, (-16, 0, a))


def wizard_jaw():
    grin("skin", .7, .8, 4.1)
    rings([(4.42, .72, .3, -.72), (4.2, .78, .34, -.74), (3.7, .66, .3, -.84), (3.1, .42, .22, -.92), (2.6, .16, .12, -.94), (2.42, .03, .03, -.92)][::-1], "snow", 10)
    for x, z in ((-.34, 3.6), (.34, 3.5)):
        spike((x, -1.04, z), (x*1.3, -1.14, z-.62), .17, "ceramic")


def wizard_arm(s):
    upper(s, ROBE, .33)


def wizard_fore(s):
    rings([(1.9, .54, .54), (2.0, .56, .56), (2.5, .36, .36), (2.86, .3, .3), (2.98, .18, .18)], ROBE, 10, s*1.33)
    band((s*1.33, 0, 1.96), .58, .14, STAR, 1, 10)
    glove(s, "skin", 1.02, 1.34, 1.74)
    if s < 0:                                                                           # the staff, across his palm
        with at((-1.3, -.3, 1.5), (82, 0, 0)):
            sweep([(0, 0, -2.5), (.05, 0, -1), (-.04, 0, .6), (.02, 0, 1.9)], [.09, .11, .1, .13], "woodD", 5)
            for a in (0, 120, 240):
                with at((.02, 0, 1.85), (0, 0, a)):
                    sweep([(.08, 0, 0), (.36, 0, .35), (.14, 0, .92)], [.08, .08, .02], "woodD", 4)
            ico((.02, 0, 2.3), .27, "g_cyan", 1)


def wizard_leg(s):
    thigh(s, ROBE, .3)


def wizard_shin(s):
    x = s*KNEE[0]
    rings([(.35, .22, .24), (.8, .24, .25), (1.24, .26, .27), (1.36, .17, .17)], "cream", 8, x)
    with at((x, 0, 0), (0, 0, s*9)):                                                     # slippers with a star
        rings([(0, .3, .56, -.2), (.14, .33, .6, -.22), (.34, .27, .36, -.02), (.46, .24, .26, .03)], "violet", 10)
        sweep([(0, -.66, .16), (0, -.96, .24), (0, -1.04, .46), (0, -.92, .54)], [.2, .13, .09, .05], "violet", 6)


# ---------------------------------------------------------------- the devil: a lawyer
RED, SUIT = "red", "ink"


def devil_body():
    torso(SUIT, SUIT, 1.0)
    neck(RED)
    front([(-.44, 4.0), (.44, 4.0), (.13, 2.72), (-.13, 2.72)], -.6, .14, "snow")
    tie("darkred", (0, -.74, 3.86), (-3, 0, 0), 1.2, .19)
    for s in SIDES:
        with at(scale=(s, 1, 1)):
            front([(.2, 4.06), (.62, 4.0), (.72, 3.4), (.5, 3.42), (.56, 3.22), (.1, 2.6)], -.66, .12, "charcoal", .02)
    front([(.5, 3.28), (.84, 3.28), (.84, 3.36), (.72, 3.56), (.6, 3.38), (.5, 3.36)], -.72, .06, "gold")
    ball((0, -.68, 2.5), (.07, .05, .07), "gold", n=6)
    sweep([(0, .46, 2.2), (.2, 1.0, 1.7), (.75, 1.4, 1.35), (1.3, 1.5, 1.7), (1.55, 1.46, 2.3)], [.16, .13, .11, .1, .09], RED, 7)
    with at((1.6, 1.46, 2.42), (0, 14, 0)):
        front([(0, .56), (.36, -.04), (.1, .04), (0, -.1), (-.1, .04), (-.36, -.04)], 0, .14, "darkred", .02)
    # A cape that ends in flames.
    shell([(1.5, 1.14, .98, .1), (2.4, 1.06, .84, .08), (3.4, 1.12, .8, .06), (4.0, .82, .66, .04)], 118, 242, 8, ["darkred", "orange"], .07)
    for i in range(6):
        a = 125 + 110/5*i
        with at((1.12*sin(rad(a)), .1 - .96*cos(rad(a)), 1.54), (0, 0, a)):
            front([(-.22, .08), (.22, .08), (.03, -.34 - .14*(i % 2))], .02, .08, "darkred")


def devil_head():
    rings([(4.62, .7, .74), (4.95, .86, .86), (5.4, .9, .86), (5.76, .74, .74), (5.94, .42, .44)], RED, 14)
    for s in SIDES:
        sweep([(s*.5, -.26, 5.72), (s*.86, -.32, 6.06), (s*.96, -.24, 6.5), (s*.74, -.12, 6.92)], [.27, .22, .14, .02], "cream", 8)
        band((s*.6, -.28, 5.83), .27, .1, "gold", 1, 8)
        with at((s*.92, .06, 5.24), (0, s*24, 0)):                                        # ears
            front([(-.12*s, -.24), (.5*s, .32), (-.1*s, .3)], 0, .14, RED, .02)
        eye(s*.34, 5.26, .24, .34, "noteY", look=(-s*.12, 0), y=-.8)
        brow(s, .38, -.9, 5.6, "ink", -30, .68)
    spike((0, -.8, 5.12), (0, -1.2, 4.98), .17, RED)
    lathe([(.66, 0), (.52, .16), (0, .28)], "ink", (0, .1, 5.8), (-16, 0, 0), 12)          # slick hair
    front([(-.3, 5.98), (.3, 5.98), (0, 5.5)], -.72, .12, "ink")
    bite(True, 5, .84, .17, .14, True)
    for s in SIDES:                                                                     # the moustache of a man who reads the small print
        sweep([(s*.05, -.92, 4.86), (s*.36, -.94, 4.8), (s*.66, -.82, 5.02)], [.08, .08, .02], "ink", 5)


def devil_jaw():
    grin(RED, .7, .86, 4.06)
    spike((0, -.82, 4.22), (0, -1.0, 3.5), .25, "ink")


def devil_arm(s):
    upper(s, SUIT, .33)
    spike((s*1.06, 0, 3.86), (s*1.5, .02, 4.24), .28, "charcoal")


def devil_fore(s):
    sleeve(s, SUIT, .3, "snow", RED, 1.08)
    if s < 0:                                                                           # a pitchfork, for signing
        with at((-1.32, -.24, 1.5), (84, 0, 0)):
            cyl((0, 0, -.2), .085, 4.2, "charcoal", n=7, b=0)
            band((0, 0, 1.85), .16, .2, "gold", 1, 8)
            sweep([(-.52, 0, 2.95), (-.52, 0, 2.3), (-.2, 0, 1.98), (.2, 0, 1.98), (.52, 0, 2.3), (.52, 0, 2.95)], .09, "gold", 6)
            sweep([(0, 0, 1.95), (0, 0, 2.95)], .09, "gold", 6)
            for x in (-.52, 0, .52):
                front([(x-.17, 2.88), (x+.17, 2.88), (x, 3.36)], 0, .1, "gold")


def devil_leg(s):
    thigh(s, SUIT, .37)


def devil_shin(s):
    x = s*KNEE[0]
    rings([(.44, .42, .44), (.55, .43, .45), (.9, .34, .35), (1.24, .34, .35), (1.36, .22, .22)], SUIT, 9, x)
    rings([(.24, .22, .26, .02), (.5, .3, .32)], "darkred", 9, x)
    for k in SIDES:                                                                     # hooves
        with at((x + k*.14, -.12, 0), (0, 0, k*-6)):
            rings([(0, .2, .42), (.16, .19, .38), (.36, .13, .22, .06)], "charcoal", 8)


# ---------------------------------------------------------------- the dragon: middle management
SCALE, BELLY, MEMB, HORN = "darkgreen", "noteY", "orange", "gold"


def dragon_body():
    sweep([(0, 2.4, 3.5), (0, 1.5, 3.62), (0, 0, 3.55), (0, -1.3, 3.95), (0, -2.0, 4.5)], [.95, 1.42, 1.6, 1.42, .95], SCALE, 12)
    sweep([(0, 1.9, 2.84), (0, .6, 2.42), (0, -.6, 2.5), (0, -1.7, 3.3), (0, -2.35, 4.2)], [.5, .98, 1.02, .9, .6], BELLY, 10)
    for y, z, h in ((1.7, 4.9, .7), (.75, 5.1, .9), (-.25, 5.12, .95), (-1.15, 5.22, .8)):
        with at((0, y, z), (0, 0, 90)):
            front([(-.46, -.2), (.4, -.2), (.34, h)], 0, .2, MEMB, .03)
    band((0, -2.02, 4.62), .92, .22, "ink", .95, 12)                                      # a collar and a tie. He is middle management.
    with at((0, -2.94, 4.42), (-24, 0, 0), 1.5):
        tie("violet", (0, 0, 0), (0, 0, 0), 1.2, .22)
    box((.86, -1.95, 3.7), (.5, .1, .62), "snow", .03, (10, 0, 32), 1)
    box((.88, -2.02, 3.8), (.3, .05, .22), "teal", 0, (10, 0, 32), 1)


def dragon_neck():
    sweep([(0, -1.7, 4.3), (0, -2.35, 5.1), (0, -2.6, 6.0), (0, -3.0, 6.9)], [.9, .78, .68, .66], SCALE, 11)
    sweep([(0, -2.3, 4.5), (0, -2.85, 5.2), (0, -3.05, 6.0), (0, -3.4, 6.7)], [.5, .5, .44, .38], BELLY, 8)
    for y, z, h in ((-1.55, 5.45, .62), (-1.86, 6.1, .56), (-2.2, 6.75, .5)):
        with at((0, y, z), (0, 0, 90)):
            with at((0, 0, 0), (0, 30, 0)):
                front([(-.36, -.2), (.34, -.2), (.2, h)], 0, .18, MEMB, .02)


def dragon_head():
    rings([(6.86, .72, .82, -3.3), (7.2, 1.0, 1.02, -3.36), (7.7, 1.0, .98, -3.3), (8.1, .74, .76, -3.2), (8.3, .4, .46, -3.1)], SCALE, 13)
    rings([(6.86, .62, .78, -4.4), (7.08, .74, .9, -4.42), (7.36, .66, .82, -4.36), (7.56, .44, .54, -4.2)], SCALE, 11)
    for s in SIDES:
        sweep([(s*.5, -2.95, 8.05), (s*.72, -2.5, 8.55), (s*.78, -1.9, 8.86), (s*.66, -1.25, 8.92)], [.28, .23, .15, .02], HORN, 8)
        with at((s*.98, -2.9, 7.4), (0, s*20, s*-24)):                                     # a fin for an ear
            front([(0, -.4), (s*.95, .05), (s*.5, .12), (s*.8, .6), (0, .42)], 0, .12, MEMB, .02)
        eye(s*.5, 7.72, .3, .3, "noteY", look=(-s*.15, 0), y=-4.05)
        with at((s*.52, -4.16, 8.08), (0, s*-22, s*16)):
            front([(-.4, -.1), (.42, -.1), (.5, .16), (-.34, .12)], 0, .4, SCALE, .03)
        ball((s*.27, -5.14, 7.42), (.17, .16, .14), SCALE, n=7)
        ball((s*.3, -5.27, 7.43), (.07, .05, .06), "ink", n=5)
        for k, (y, h) in enumerate(((-5.02, .34), (-4.66, .22), (-4.3, .28))):
            spike((s*(.4 + .11*k), y, 6.94), (s*(.42 + .11*k), y - .02, 6.94 - h), .1, "cream", .02, 5)
        with at((s*.42, -4.72, 7.62), (74, 0, 0)):                                         # reading glasses, far down the nose
            lathe([(.26, -.03), (.33, 0), (.26, .03)], "ink", n=10)
    box((0, -4.74, 7.66), (.2, .07, .07), "ink", 0, seg=1)


def dragon_jaw():
    rings([(6.46, .4, .7, -4.0), (6.62, .62, .98, -4.2), (6.84, .68, 1.04, -4.24)], SCALE, 11)
    rings([(6.83, .56, .9, -4.2), (6.88, .5, .84, -4.2)], "darkred", 10)
    sweep([(0, -3.7, 6.92), (0, -4.5, 6.95), (0, -5.0, 6.98)], [.24, .22, .08], "pink", 6)
    for s in SIDES:
        for y, x, h in ((-5.06, .3, .28), (-4.6, .5, .2)):
            spike((s*x, y, 6.84), (s*x, y, 6.84 + h), .09, "cream", .02, 5)
    spike((0, -4.6, 6.5), (0, -4.9, 6.05), .2, HORN)


def dragon_wing(s):
    """The arm of the wing and the first sail."""
    sweep([(s*.8, -.5, 5.0), (s*1.8, -.3, 6.1), (s*2.9, -.2, 6.7)], [.3, .24, .2], SCALE, 7)
    front_sail([(s*.8, 5.0), (s*1.8, 6.1), (s*2.9, 6.7), (s*3.1, 5.2), (s*2.5, 4.5), (s*2.2, 4.75), (s*1.5, 3.95), (s*1.1, 4.3)], -.2)
    sweep([(s*2.85, -.2, 6.7), (s*2.9, -.05, 5.6), (s*2.52, .05, 4.5)], [.13, .1, .03], SCALE, 5)
    spike((s*2.9, -.2, 6.7), (s*3.0, -.4, 7.35), .16, HORN)


def front_sail(points, y):
    plate(points, .1, MEMB, (0, y + .1, 0), UPRIGHT, 0, 1)


def dragon_tip(s):
    sweep([(s*2.9, -.2, 6.7), (s*4.0, -.1, 6.9), (s*5.0, .05, 6.4)], [.2, .14, .03], SCALE, 6)
    front_sail([(s*2.9, 6.7), (s*4.0, 6.9), (s*5.0, 6.4), (s*4.7, 5.6), (s*4.3, 5.7), (s*3.9, 4.8), (s*3.5, 5.1), (s*3.1, 5.0)], -.12)
    sweep([(s*4.0, -.1, 6.88), (s*4.08, .02, 5.8), (s*3.9, .05, 4.8)], [.1, .08, .02], SCALE, 5)


def dragon_tail():
    sweep([(0, 2.1, 3.5), (0, 3.2, 3.1), (0, 4.5, 2.35), (0, 5.1, 2.1)], [1.0, .82, .56, .48], SCALE, 10)
    for y, z, h in ((2.7, 4.25, .6), (3.6, 3.55, .52), (4.5, 2.85, .42)):
        with at((0, y, z), (0, 0, 90)):
            with at((0, 0, 0), (0, -24, 0)):
                front([(-.36, -.25), (.32, -.25), (.3, h)], 0, .16, MEMB, .02)


def dragon_tailtip():
    sweep([(0, 4.8, 2.2), (0, 5.8, 1.75), (0, 6.8, 1.7), (0, 7.6, 2.0)], [.5, .38, .26, .16], SCALE, 8)
    with at((0, 7.6, 2.0), (-70, 0, 0)):
        front([(0, 1.1), (.62, .1), (.2, .16), (0, -.12), (-.2, .16), (-.62, .1)], 0, .2, HORN, .03)


def dragon_leg(front_):
    def one(s):
        y, z, x = (-1.35, 3.3, 1.15) if front_ else (1.45, 3.4, 1.2)
        k = 1 if front_ else -1
        sweep([(s*x, y, z), (s*(x+.3), y + .22*k, z - 1.1), (s*(x+.28), y - .12*k, 1.1), (s*(x+.28), y, .5)], [.76, .62, .42, .4], SCALE, 9)
        rings([(0, .52, .7, y - .2), (.24, .56, .74, y - .22), (.62, .4, .46, y - .04)], SCALE, 10, s*(x+.28))
        for i in (-1, 0, 1):
            spike((s*(x+.28) + i*.32, y - .82 + .1*abs(i), .24), (s*(x+.28) + i*.36, y - 1.26 + .1*abs(i), .06), .15, HORN, .03, 5)
        spike((s*(x+.5), y + .5*k, z - 1.2), (s*(x+.72), y + 1.0*k, z - .95), .22, MEMB)
    return one


# ---------------------------------------------------------------- the snake: long hours
SNAKE, LIGHT, MARK = "teal", "noteY", "ink"
WAIST = (.62, .76, .84, .88, .86, .8, .72, .6, .46, .32, .16)                              # half widths, from neck to tail. The last one is the tip.


def coil(i):
    """One piece of the body, 1.5 long, around its own middle."""
    def build():
        a, b = WAIST[i], WAIST[i + 1]
        z = .82
        rows = []
        for k in range(4):
            t = k/3
            rows.append((0, -.95 + 1.9*t, z*(a + (b-a)*t)/.86, (a + (b-a)*t)*(1 if 0 < k < 3 else .9)))
        sweep([(x, y, max(r*.92, h)) for x, y, h, r in rows], [r for *_, r in rows], SNAKE, 10)
        r = (a + b)/2
        box((0, 0, max(r*.92, z*r/.86) - r*.86), (r*1.24, 1.7, r*.34), LIGHT, r*.12, seg=1)
        with at((0, 0, max(r*.92, z*r/.86) + r*.8)):                    # a diamond on its back
            plate([(0, -.62), (r*.74, 0), (0, .62), (-r*.74, 0)], .16, MARK, (0, 0, -.06), (0, 0, 0), .03, 1)
            plate([(0, -.32), (r*.36, 0), (0, .32), (-r*.36, 0)], .1, "orange", (0, 0, .05), (0, 0, 0), .02, 1)
    return build


def snake_neck():
    """From the floor up to its head, with a hood."""
    sweep([(0, .75, .82), (0, -.1, .95), (0, -.6, 1.7), (0, -.55, 2.8), (0, -.35, 3.9), (0, -.5, 4.5)], [.62, .66, .66, .6, .52, .46], SNAKE, 11)
    skin([(0, -.4, 1.9, .5, .4), (0, -.4, 2.6, 1.3, .32), (0, -.38, 3.3, 1.72, .28), (0, -.38, 3.95, 1.3, .3), (0, -.45, 4.4, .55, .36)], SNAKE, None, 14)
    for i in range(7):                                                                  # belly plates
        z = 1.35 + i*.42
        w = (.5, .62, .78, .86, .84, .7, .5)[i]
        box((0, (-.92, -1.13, -1.12, -1.08, -1.02, -.9, -.86)[i], z), (w*1.05, .3, .36), LIGHT, .08, ((-26, -8, 2, 4, 6, 8, 0)[i], 0, 0), 1)
    for s in SIDES:                                                                     # two eyes on the back of the hood
        with at((s*.78, -.06, 3.35), (90, 0, 0)):
            cyl((0, 0, 0), .36, .14, MARK, b=.03, n=10)
            cyl((0, 0, -.06), .19, .14, "orange", b=.02, n=8)
    tie("red", (0, -1.12, 3.98), (-6, 0, 0), 1.5, .22)


def snake_head():
    rings([(4.5, .6, .72, -.62), (4.72, .84, 1.06, -.8), (5.05, .88, 1.08, -.82), (5.34, .66, .8, -.66), (5.48, .36, .46, -.5)], SNAKE, 13)
    for s in SIDES:
        eye(s*.5, 5.22, .31, .28, "noteY", look=(-s*.1, 0), y=-1.42, turn=30, flat=.7)
        with at((s*.46, -1.42, 5.48), (0, s*-14, s*24)):
            front([(-.3, -.07), (.32, -.07), (.32, .09), (-.26, .09)], 0, .46, SNAKE, .03)
        ball((s*.18, -1.84, 4.98), (.05, .05, .05), "ink", n=5)
        spike((s*.36, -1.6, 4.62), (s*.36, -1.62, 4.0), .11, "cream", .015, 6)
    rings([(4.46, .5, .8, -.8), (4.52, .7, .96, -.8)], "darkred", 11)
    with at((0, -.55, 5.42), (-6, 0, 0)):                                                 # a flat cap
        lathe([(0, 0), (.62, 0), (.66, .12), (.6, .3), (0, .34)], "ink", n=12)
        plate([(-.44, 0), (.44, 0), (.3, .34), (-.3, .34)], .07, "ink", (0, -.56, .02), (180, 0, 0), .02, 1)
        box((0, -.64, .18), (.26, .08, .16), "gold", .02, seg=1)


def snake_jaw():
    rings([(4.14, .36, .56, -.72), (4.26, .66, .92, -.84), (4.44, .74, 1.0, -.86)], SNAKE, 11)
    rings([(4.43, .6, .86, -.84), (4.48, .54, .8, -.84)], "darkred", 10)
    for s in SIDES:
        sweep([(0, -1.1, 4.52), (0, -1.9, 4.5), (s*.06, -2.3, 4.5), (s*.24, -2.64, 4.56)], [.1, .08, .06, .015], "red", 5)


def snake_bulge():
    """Whoever is in there."""
    ball((0, 0, 1.22), (1.36, 1.3, 1.22), SNAKE, n=14)
    ball((0, 0, .62), (1.06, 1.12, .62), LIGHT, n=10)


# ---------------------------------------------------------------- the bees: busy
def bee(queen):
    def build():
        n = 9 if queen else 6
        rings_ = [(-.62, .2), (-.4, .46), (-.16, .54), (.12, .54), (.4, .42), (.62, .24), (1.0, .02)]
        for k, ((a, p), (b, q)) in enumerate(zip(rings_, rings_[1:])):                     # yellow and black, down to the sting
            with at((0, 0, 0), (-90, 0, 0)):
                lathe([(p, a), (q, b)], "ink" if k in (1, 3, 5) else "yellow", n=n + 1)
        ball((0, -.68, .06), (.4, .34, .38), "ink", n=n)
        for s in SIDES:
            with at((s*.2, -.95, .15), (0, 0, s*18)):
                front([(.17*sin(rad(45*i)), .19*cos(rad(45*i))) for i in range(8)], 0, .1, "snow")
                front([(-.08, -.09), (.08, -.09), (.08, .07), (-.08, .07)], -.05, .06, "ink")
            with at((s*.2, -1.03, .36), (0, s*-26, s*12)):
                front([(-.17, -.04), (.17, -.04), (.17, .05), (-.17, .05)], 0, .1, "yellow")
            with at((s*.24, .02, .46), (12, s*-34, s*24)):
                plate([(0, 0), (s*.34, .34), (s*.96, .5), (s*1.2, .22), (s*1.0, -.1), (s*.4, -.14)], .05, "ceramic", (0, 0, 0), (0, 0, 0), 0, 1)
        if queen:
            with at((0, -.6, .36), (10, 0, 0)):
                lathe([(.26, 0), (.3, .08), (.26, .14)], "gold", n=10)
                for a in range(0, 360, 72):
                    with at((.24*sin(rad(a)), -.24*cos(rad(a)), .1), (0, 0, a)):
                        front([(-.1, 0), (.1, 0), (0, .3)], 0, .06, "gold")
            tie("red", (0, -.94, -.2), (-22, 0, 0), .62, .12)
    return build


MODELS = {
    **figure("Bear", bear_body, bear_head, bear_jaw, bear_arm, bear_fore, bear_leg, bear_shin),
    **figure("Gorilla", gorilla_body, gorilla_head, gorilla_jaw, gorilla_arm, gorilla_fore, gorilla_leg, gorilla_shin),
    **figure("Yeti", yeti_body, yeti_head, yeti_jaw, yeti_arm, yeti_fore, yeti_leg, yeti_shin),
    **figure("Wizard", wizard_body, wizard_head, wizard_jaw, wizard_arm, wizard_fore, wizard_leg, wizard_shin),
    **figure("Devil", devil_body, devil_head, devil_jaw, devil_arm, devil_fore, devil_leg, devil_shin),
    "DragonBody": dragon_body, "DragonNeck": dragon_neck, "DragonHead": dragon_head, "DragonJaw": dragon_jaw, "DragonTail": dragon_tail, "DragonTailTip": dragon_tailtip,
    **{f"DragonWing{n}": partial(dragon_wing, s) for s, n in ((1, "L"), (-1, "R"))}, **{f"DragonTip{n}": partial(dragon_tip, s) for s, n in ((1, "L"), (-1, "R"))},
    **{f"DragonLeg{e}{n}": partial(dragon_leg(e == "F"), s) for e in "FB" for s, n in ((1, "L"), (-1, "R"))},
    "SnakeNeck": snake_neck, "SnakeHead": snake_head, "SnakeJaw": snake_jaw, "SnakeBulge": snake_bulge, **{f"SnakeCoil{i + 1}": coil(i) for i in range(10)},
    "BeesQueen": bee(True), "BeesOne": bee(False),
}

if __name__ == "__main__":
    run({name: piece(build) for name, build in MODELS.items()})
