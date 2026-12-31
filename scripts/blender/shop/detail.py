"""The close-up layer of the older shop models: screws, feet, hinges, handles, seams, cables, price cards and vents.

Everything here only adds to a finished model and stays inside its old box, so names, sizes and pivots do not move.
Coordinates are the ones of the model it dresses (Z up, front -Y). Nothing here draws from kit.rnd.
"""
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../boss_desk"))
from kit import *  # noqa: F403

UP = (90, 0, 0)
FACE = {"-y": 0, "+x": 90, "+y": 180, "-x": -90}


def dressed(fn, extra):
    """The old model, then its details. The old random choices stay as they were.

    A detail on a face that already is the edge of the model is pressed almost flat against it, so the box does not grow.
    """
    def make():
        opts = fn()
        n = len(TRIS)
        lo, hi = (Vector([f(v[i] for p, *_ in TRIS for v in p) for i in range(3)]) for f in (min, max))
        extra()
        for p, *_ in TRIS[n:]:
            for j, v in enumerate(p):
                p[j] = Vector([hi[i] + min((c - hi[i]) * .1, .018) if c > hi[i] else
                               lo[i] - min((lo[i] - c) * .1, .018) if c < lo[i] else c for i, c in enumerate(v)])
        return opts
    return make


# --- small parts -------------------------------------------------------------------------------------

def on(face, x, y, z):
    """Local frame on a wall that faces `face`: X along the wall, Z up, -Y out of it."""
    return at((x, y, z), (0, 0, FACE[face]))


def screw(x, z, r=.09, m="chrome"):
    """Flat head on a -Y face at y = 0."""
    cyl((x, -.03, z), r, .06, m, UP, 0, 6)


def screws(w, h, r=.08, m="chrome"):
    for x in (-w / 2, w / 2):
        for z in (-h / 2, h / 2):
            screw(x, z, r, m)


def hatch(face, x, y, z, w, h, m, d=.07, b=.04):
    """A bolted service cover."""
    with on(face, x, y, z):
        box((0, -d / 2, 0), (w, d, h), m, b, seg=1)
        with at((0, -d, 0)):
            screws(w - .36, h - .36)


def louvres(face, x, y, z, w, h, n=5, m="ink", frame="gunmetal"):
    with on(face, x, y, z):
        box((0, -.03, 0), (w, .06, h), frame, 0)
        for k in range(n):
            box((0, -.075, -h / 2 + h * (k + .5) / n), (w * .84, .05, h / n * .45), m, 0)


def handle(face, x, y, z, length=1.2, upright=True, out=.2, m="chrome", r=.07):
    with on(face, x, y, z):
        a = length / 2
        pts = [(0, 0, -a), (0, -out, -a), (0, -out, a), (0, 0, a)] if upright else [(-a, 0, 0), (-a, -out, 0), (a, -out, 0), (a, 0, 0)]
        sweep(soft(pts, .09, 2), r, m, 5)


def hinge(face, x, y, z, h=.6, m="steel"):
    with on(face, x, y, z):
        cyl((0, -.08, 0), .09, h, m, b=.02, n=6)


def foot(x, y, z=0, r=.22, h=.2):
    cyl((x, y, z + h / 2), r, h, "rubber", b=0, n=6)


def cable(pts, r=.07, m="rubber"):
    sweep(curve(pts, 3), r, m, 5)


def card(face, x, y, z, w=.7, h=.34, m="paper", bar="ink"):
    """A price or goods card: a picture of bars, never letters."""
    with on(face, x, y, z):
        box((0, -.02, 0), (w, .04, h), m, 0)
        box((-w * .14, -.05, h * .14), (w * .55, .02, h * .2), bar, 0)
        box((w * .06, -.05, -h * .2), (w * .7, .02, h * .14), "red" if m != "red" else "paper", 0)


def this_way_up(face, x, y, z, s=1, m="ink"):
    with on(face, x, y, z):
        for dx in (-.24, .24):
            plate([(dx * s - .18 * s, .05 * s), (dx * s + .18 * s, .05 * s), (dx * s, .32 * s)], .02, m, (0, -.01, 0), UP, b=0)
            box((dx * s, -.02, -.1 * s), (.1 * s, .02, .3 * s), m, 0)
        box((0, -.02, -.34 * s), (.85 * s, .02, .07 * s), m, 0)


def stripes(face, x, y, z, w, h, n=4):
    with on(face, x, y, z):
        box((0, -.02, 0), (w, .04, h), "yellow", 0)
        s = w / n
        for k in range(n):
            a = -w / 2 + k * s
            plate([(a, -h / 2), (a + s * .45, -h / 2), (a + s * .9, h / 2), (a + s * .45, h / 2)], .02, "ink", (0, -.04, 0), UP, b=0)


# --- shelves -----------------------------------------------------------------------------------------

def gondola(h, levels):
    r = random.Random(int(h * 10))
    for s in (-1, 1):
        face = "-y" if s < 0 else "+y"
        for x in (-5.9, 0, 5.9):                                   # slotted back board
            box((x, s * .12, h / 2), (.09, .05, h - 1.6), "ink", 0)
        for z in levels:                                           # the lip that stops tins, and bar codes on the cards
            sweep([(-8.7, s * 2.4, z + .1), (8.7, s * 2.4, z + .1)], .05, "chrome", 4)
            for x in (-4.4, 4.6) if z != levels[0] else (-4.4,):
                x, m = x + r.uniform(-.8, .8), r.choice(("paper", "yellow"))
                with on(face, x, s * 2.45, z - .12):
                    box((0, -.02, 0), (.62, .04, .28), m, 0), box((0, -.045, -.02), (.4, .02, .08), "ink", 0)
        if h <= 6:
            for z in levels:                                       # wire dividers between the bays
                for x in (-8.55, -2.95, 2.95, 8.55):
                    sweep([(x, s * .3, z), (x, s * .3, z + .75), (x, s * 2.0, z + .5), (x, s * 2.38, z)], .045, "chrome", 4)
            for x in (-6.5, -2.2, 2.2, 6.5):
                for k in range(4):
                    box((x + k * .34, s * 2.455, .3), (.16, .02, .22), "ink", 0)
        for x in (-8.3, 8.3):                                      # levelling feet
            foot(x, s * 2.15, 0, .16, .14)
    for x in (-9.0, 9.0):
        face = "-x" if x < 0 else "+x"
        sweep([(x * .993, -2.4, .2), (x * .993, -2.4, h - .1), (x * .993, 2.4, h - .1), (x * .993, 2.4, .2)], .08, "chrome", 4)
        if h <= 6:
            card(face, x * 1.004, 1.25, 2.9, 1.3, .8, "cream", "darkgreen")
            with on(face, x * .9985, -.6, 0):
                box((0, -.02, 3.55), (2.0, .04, .12), "steel", 0)
                for j in range(3):
                    for k in range(2):
                        u, z, m = -.68 + j * .68, 2.95 - k * 1.15, ("red", "yellow", "teal", "orange", "violet", "green")[j + k * 3]
                        box((u, -.04, z), (.5, .06, .82), m, 0), box((u, -.08, z - .05), (.34, .02, .3), "cream", 0)
                        box((u, -.05, z + .5), (.08, .04, .16), "chrome", 0)


# --- cold --------------------------------------------------------------------------------------------

def chest():
    for x in (-8.7, -3, 3, 8.7):
        for y in (-2.2, 2.2):
            foot(x, y, 0, .24, .3)
    for x in (-9.0, 9.0):
        for y in (-2.45, 2.45):                                    # rubber bumpers on the corners
            sweep([(x * .99, y * .985, .6), (x * .99, y * .985, 3.2)], .11, "rubber", 6)
    for x, face in ((-9.0, "-x"), (9.0, "+x")):
        louvres(face, x * .992, 0, .8, 2.6, .7, 4)
        handle(face, x * .985, 1.6, 2.7, 1.1, False, .1)
        hatch(face, x * .993, -1.7, 2.55, .9, .7, "steel", .03, 0)
    with on("-y", 0, -2.55, 2.0):                                  # thermometer with a needle
        box((6.9, 0, 0), (1.5, .08, .66), "ink", .03, seg=1), box((6.55, -.05, 0), (.5, .03, .3), "g_cyan", 0), box((7.3, -.05, 0), (.4, .03, .1), "red", 0)
    for x in (-7.3, -1.45, 4.4):
        card("-y", x, -2.56, 2.75, 1.0, .36)
    cable([(8.2, 2.55, .9), (8.6, 2.6, .5), (8.2, 2.55, .1), (6.8, 2.5, .08)], .08)


def fridge():
    for x in (-3.5, 3.5):
        for y in (-2.6, 2.6):
            foot(x, y, 0, .28, .18)
    for s in (-1, 1):
        face = "-y" if s < 0 else "+y"
        louvres(face, -1.6, s * 2.99, .55, 3.2, .62, 4)
        card(face, 1.9, s * 3.02, .55, 1.3, .5)
        for x in (-3.55, 3.55):                                    # hinges of the two doors
            for z in (1.7, 7.1):
                hinge(face, x, s * 2.92, z, .7)
        for z in (1.1, 3.3, 5.5):                                  # price rail on every board
            sweep([(-3.5, s * 2.62, z), (3.5, s * 2.62, z)], .07, "yellow", 4)
            for x in (-2.0, 1.7):
                with on(face, x, s * 2.7, z - .02):
                    box((0, -.02, 0), (.6, .04, .24), "paper", 0)
    for x in (-3.99, 3.99):
        face = "-x" if x < 0 else "+x"
        louvres(face, x * .985, 0, 2.2, 2.4, 1.0, 5)
    for x in (-2.4, 2.4):
        tube((x, 0, 9.0), .6, .78, .09, "steel", b=0, n=12), cyl((x, 0, 9.02), .6, .04, "ink", b=0, n=12)


def cold_rack():
    for x in (-5.72, 5.72):
        for y in (-2.3, 2.3):
            foot(x, y, -.0, .2, .22), cyl((x, y, 8.93), .17, .14, "rubber", b=0, n=6)
    for z in (.7, 3.6, 6.5):
        for y in (-2.42, 2.42):                                    # raised lip of each shelf
            sweep([(-5.8, y, z + .28), (5.8, y, z + .28)], .07, "chrome", 5)
            for x in (-5.8, 5.8):
                box((x * .985, y * .955, z), (.42, .34, .34), "gunmetal", .05, seg=1)
        for x in (-2.9, 2.9):
            card("-y", x, -2.42, z - .02, .9, .3)
    for x in (-5.82, 5.82):
        sweep([(x, -2.3, .9), (x, 2.3, 3.5)], .07, "steel", 4), sweep([(x, 2.3, .9), (x, -2.3, 3.5)], .07, "steel", 4)
    sweep([(-5.7, 2.42, 3.8), (5.7, 2.42, 6.4)], .07, "steel", 4)


# --- tills, counters, ovens --------------------------------------------------------------------------

def counter():
    for k in range(4):                                             # the staff side: sliding doors with grips
        x = -5.85 + k * 3.9
        box((x, 2.03, 1.2), (3.6, .08, 1.6), "stone", 0), handle("+y", x + 1.3, 2.06, 1.2, .8, True, .08)
        screws_at = (x - 1.55, x + 1.55)
        for sx in screws_at:
            with on("+y", sx, 2.07, 1.85):
                screw(0, 0)
    for x in (-7.6, -2.55, 2.55, 7.6):
        foot(x, -1.35, 0, .2, .2), foot(x, 1.65, 0, .2, .2)
    sweep([(-7.95, -1.74, .48), (7.95, -1.74, .48)], .09, "chrome", 5)           # kick rail and its brackets
    for x in (-6, -2, 2, 6):
        box((x, -1.66, .48), (.18, .14, .14), "chrome", 0)
    for k in range(8):                                             # a picture of bars on every second panel
        if k % 2:
            card("-y", -7 + k * 2, -1.67, 1.25, 1.0, .5)
    for x in (-8.04, 8.04):
        face = "-x" if x < 0 else "+x"
        hatch(face, x * .995, .2, 1.15, 2.6, 1.3, "steel")
    for x in (-4.4, -.4, 3.6):                                     # little price flags over the goods
        cyl((x, -.95, 2.85), .03, .55, "chrome", b=0, n=4), card("-y", x, -1.0, 3.12, .6, .3, "yellow")
    with at((-2.6, 1.5, 4.03)):                                    # paper on a roll, and tongs
        cyl((0, 0, .35), .3, 1.3, "paper", (0, 90, 0), .04, 10)
        for s in (-.7, .7):
            box((s, 0, .22), (.08, .4, .45), "gunmetal", 0)
    for y in (1.1, 1.4):
        sweep([(1.2, y, 4.08), (2.6, y + .1, 4.14), (3.0, y + .15, 4.07)], .05, "chrome", 4)
    cable([(5.9, 1.9, 4.45), (6.4, 2.12, 3.8), (6.3, 2.1, 2.5)], .05)


def lane():
    cyl((0, 0, .12), .72, .24, "charcoal", b=.07, n=12)
    for a in range(4):
        with at((0, 0, 0), (0, 0, a * 90 + 45)):
            cyl((.52, 0, .27), .08, .08, "chrome", b=0, n=6)
    for z in (.55, 3.3, 5.6):
        cyl((0, 0, z), .25, .26, "gunmetal", b=.04, n=8)
    for sx in (-.95, .95):                                         # cage bars at the corners of the lamp
        for sy in (-.95, .95):
            box((sx, sy, 6.9), (.17, .17, 2.0), "steel", .04, seg=1)
    cable([(.2, .05, .2), (.24, .08, 2.0), (.18, .05, 4.0), (.22, .08, 5.9)], .05)
    box((0, -.24, 3.9), (.34, .14, .55), "charcoal", .03, seg=1), cyl((0, -.33, 4.02), .08, .06, "red", UP, 0, 6)


def oven():
    for x in (-3.5, 3.5):
        for y in (-2.45, 2.45):
            foot(x, y, 0, .28, .42)
    for x in (-4.0, 4.0):
        face = "-x" if x < 0 else "+x"
        hatch(face, x * .99, 0, 3.0, 3.8, 3.4, "steel")
        louvres(face, x * 1.005, 0, 2.4, 2.6, 1.2, 5)
        louvres(face, x * .995, 0, 6.6, 3.6, 1.4, 6)
        for y in (-2.45, 2.45):
            for z in (1.0, 4.4, 7.8):
                with on(face, x * .998, y, z):
                    screw(0, 0, .11)
    for s in (-1, 1):
        face = "-y" if s < 0 else "+y"
        for x in (-2.9, 1.0):
            with on(face, x * -s, s * 2.82, 7.72):
                cyl((0, -.14, 0), .3, .14, "chrome", UP, .03, 10), box((0, -.23, .1), (.05, .03, .25), "red", 0)
    tube((-2, 0, 13.45), .7, .92, .3, "gunmetal", b=.05, n=10), cyl((-2, 0, 13.9), .95, .18, "charcoal", b=.04, n=10)
    tube((-2, 0, 9.0), .7, 1.05, .2, "gunmetal", b=0, n=10)
    hatch("-y", 2.0, -2.0, 9.05, 1.8, .2, "steel")


# --- bulk goods --------------------------------------------------------------------------------------

def rack():
    for x in (-9.8, 0, 9.8):
        for y in (-2.93, 2.93):
            for k in range(9):                                     # punched slots up the posts
                box((x, y, 1.9 + k * 1.3), (.16, .03, .34), "ink", 0)
            for z in (4.63, 8.97, 13.2):                           # beam connectors with their bolts
                box((x, y * 1.02, z - .12), (.62, .1, .85), "gunmetal", .03, seg=1)
    for x in (-5, 5):
        for z in (4.63, 8.97):
            card("-y", x, -2.92, z - .1, 1.6, .46)


def pallet_nails(w=8, d=5):
    for k in range(6):
        x = -w / 2 + .5 + k * (w - 1) / 5
        for y in (-d / 2 + .3, d / 2 - .3):
            cyl((x, y, .575), .08, .03, "gunmetal", b=0, n=4)


def load_boxes():
    pallet_nails()
    for x in (-2.55, 0, 2.55):
        this_way_up("+y", x, 2.24, 1.3, .85)
        card("-y", x + .45, -2.28, 1.55, .7, .36)
    for x in (-3.9, 3.9):
        this_way_up("-x" if x < 0 else "+x", x * .965, .4, 1.25, .9)
    for x in (-3.2, 3.2):                                          # two black straps over the load
        sweep([(x, -2.3, .6), (x, -2.34, 1.9)], .05, "ink", 4), sweep([(x, 2.3, .6), (x, 2.34, 1.9)], .05, "ink", 4)


def film(pts, w=.3, m="noteB"):
    sweep(pts, w / 2, m, 4, section=[(1, .12), (-1, .12), (-1, -.12), (1, -.12)])


def load_wrap():
    pallet_nails()
    for y in (-2.3, 2.3):                                          # folds of film wound round the bottom half
        film([(-3.6, y, .72), (-1.2, y * 1.015, .9), (1.3, y, .76), (3.6, y, .95)], .5)
        film([(-3.6, y, 1.5), (-1.0, y, 1.22), (1.4, y * 1.015, 1.55), (3.6, y, 1.34)], .34)
        film([(-3.5, y, 2.3), (-2.0, y * 1.012, 1.55), (-.4, y, .7)], .22)
        film([(1.0, y, .7), (2.3, y * 1.012, 1.7), (3.5, y, 2.5)], .22)
    for x in (-3.6, 3.6):
        film([(x, -2.3, .72), (x * 1.008, 0, .92), (x, 2.3, .95)], .5)
        film([(x, -2.3, 1.5), (x * 1.008, -.4, 1.28), (x, 2.3, 1.34)], .34)
    for x, y, z, s in ((-3.0, -2.32, 1.62, 1), (.4, -2.33, 1.72, .7), (2.0, 2.33, 1.68, -1)):     # torn ends, hanging and standing out
        plate([(0, 0), (.9 * s, .05), (.75 * s, .55), (.5 * s, .3), (.3 * s, .85), (.12 * s, .35)], .025, "snow", (x, y, z - .2), UP, b=0)
    plate([(-3.6, -2.3), (-.9, -2.3), (-1.5, -1.3), (-.6, -.7), (-1.7, .2), (-1.0, 1.2), (-1.9, 2.3), (-3.6, 2.3)], .012, "noteB", (0, 0, 3.472), b=0)
    film([(-3.62, -2.0, 3.3), (-3.66, 0, 3.05), (-3.62, 2.0, 3.3)], .3)
    for x in (-1.25, 2.35):                                        # two straps, with buckles
        sweep([(x, -2.34, .6), (x, -2.34, 3.35), (x, -2.2, 3.47), (x, 2.2, 3.47), (x, 2.34, 3.35), (x, 2.34, .6)], .055, "ink", 4)
        box((x, -2.41, 2.3), (.34, .1, .4), "gunmetal", .02, seg=1)
    this_way_up("-x", -3.62, .3, 2.2, 1.1), this_way_up("+y", .1, 2.31, 2.6, 1.0)


def load_drums():
    pallet_nails()
    for i in range(3):
        for y in (-1.2, 1.2):
            x = -2.6 + i * 2.6
            tube((x, y, 3.38), .96, 1.1, .1, "chrome", b=0, n=12)
            cyl((x + .5, y + .15, 3.47), .2, .1, "chrome", b=.02, n=8), cyl((x - .45, y - .2, 3.46), .12, .08, "ink", b=0, n=6)
            face = "-y" if y < 0 else "+y"
            with on(face, x, y + (1.14 if y > 0 else -1.14), 2.45):
                plate([(0, -.34), (.34, 0), (0, .34), (-.34, 0)], .03, "paper", (0, 0, 0), UP, b=0)
                plate([(-.14, -.1), (0, .18), (.14, -.1)], .02, "red", (0, -.03, 0), UP, b=0)


def load_crates():
    pallet_nails()
    for x, z in ((-2, 1.36), (2, 1.36), (2, 2.88)):
        for dx in (-1.6, 1.6):
            for dz in (-.5, 0, .5):
                cyl((x + dx, -2.29, z + dz), .07, .04, "gunmetal", UP, 0, 6)
        this_way_up("-y", x, -2.21, z, .8)
        this_way_up("+y", x, 2.21, z, .8)
        sweep([(x - 1.25, -2.2, z - .55), (x + 1.25, -2.2, z + .55)], .07, "woodM", 4)
    for k in range(9):                                             # straw round the egg
        a = k * .7
        sweep([(-2 + cos(a) * .25, sin(a) * .25, 2.1), (-2 + cos(a) * 1.0, sin(a) * 1.0, 2.14 + .08 * (k % 2))], .05, "crust", 3)


def load_sacks():
    pallet_nails()
    for i in range(6):
        x, z = -2.5 + i % 3 * 2.5, .95 + i // 3 * .85
        for y in (-2.19, 1.99):                                    # stitched ends and their ears
            sweep([(x - .95, y, z), (x - .3, y - .04, z + .08), (x + .3, y - .04, z - .04), (x + .95, y, z)], .04, "woodD", 3)
            for s in (-1, 1):
                plate([(-.16, 0), (.16, 0), (s * .12, .24)], .07, "tan", (x + s * .93, y + .08, z + .14), UP, b=0)
        if i > 2:
            for k in range(3):
                box((x - .25 + k * .25, .02, z + .44), (.12, .9, .02), "cream", 0)


# --- displays and jacks ------------------------------------------------------------------------------

def display_bin():
    for a in range(4):
        with at((0, 0, 0), (0, 0, a * 90)):
            sweep([(-1.9, -1.9, 2.72), (1.9, -1.9, 2.72)], .09, "chrome", 5)
            box((-1.82, -1.82, 1.5), (.2, .2, 2.45), "steel", .04, seg=1)
            foot(-1.6, -1.6, 0, .2, .16)
    for x, y in ((-.55, -1.99), (.7, -1.99)):
        card("-y", x, y, .28, .9, .36)
    box((0, 1.95, 2.95), (.14, .1, .4), "steel", 0)
    for y, out in ((1.86, -1), (2.0, 1)):                          # a duck's face on both sides of the sign
        for x in (-.95, .95):
            cyl((x, y + out * .01, 3.62), .34, .05, "cream", UP, 0, 10)
            for dx in (-.11, .11):
                box((x + dx, y + out * .045, 3.72), (.08, .02, .1), "ink", 0)
            box((x, y + out * .045, 3.5), (.34, .02, .12), "orange", 0)


def display_cans():
    for x in (-1.85, 1.85):
        for y in (-1.85, 1.85):
            box((x, y, 1.0), (.3, .3, .1), "chrome", .03, seg=1)
    for x, z in ((-1.15, 0), (0, 0), (1.15, 0)):
        card("-y", x, -2.0, .55, .7, .3)
    box((0, 0, .08), (4.0, 4.0, .16), "ink", 0)
    for y in (-.07, .07):
        for k in range(3):
            box((-.6 + k * .6, y, 4.62), (.3, .02, .22), "ink" if k % 2 else "red", 0)


def jack():
    for s in (-1, 1):
        sweep([(s * .75, -3.75, .3), (s * .75, -3.9 + .05, .22)], .12, "charcoal", 6)
        box((s * .75, -1.6, .49), (.28, 4.2, .05), "steel", 0)
        for y in (-3.4, .2):
            cyl((s * .75, y, .5), .1, .08, "chrome", b=0, n=6)
    cyl((0, 1.42, 1.0), .28, .9, "gunmetal", b=.05, n=10), cyl((0, 1.42, 1.6), .14, .5, "chrome", b=.02, n=8)
    hatch("-y", 0, .5, .9, 1.5, .7, "charcoal")
    for x in (-1.0, 1.0):
        cyl((x, 1.2, .3), .24, .18, "rubber", (0, 90, 0), .03, 8), box((x * .9, 1.2, .55), (.14, .3, .45), "gunmetal", 0)
    sweep([(0, 1.3, 1.6), (.35, 1.9, 2.4)], .06, "chrome", 5)


# --- cabinets ----------------------------------------------------------------------------------------

def back_and_sides(w, y, h, m="stone", ribs=True, depth=4.6):
    """A plain back gets covers, vents and screws."""
    hatch("+y", 0, y, h * .34, w * .78, h * .34, m)
    louvres("+y", 0, y, h * .74, w * .6, h * .16, 5)
    if ribs:
        for x in (-w / 2 + .18, w / 2 - .18):
            box((x, y, h / 2), (.14, .05, h - .5), "gunmetal", 0)


def lockers():
    back_and_sides(5, 2.47, 8, "stoneD")
    for i in range(3):
        x = -1.66 + i * 1.66
        for z in (1.6, 4.3, 7.0):
            hinge("-y", x - .73, -2.4, z, .5)
        cyl((x + .5, -2.46, 3.7), .1, .08, "gunmetal", UP, 0, 8)
        box((x, -2.43, 1.0), (1.1, .05, .06), "ink", 0), box((x, -2.43, 1.2), (1.1, .05, .06), "ink", 0)
        foot(x, -1.9, 0, .2, .16)
    for x in (-2.48, 2.48):
        face = "-x" if x < 0 else "+x"
        for y in (-1.8, 1.8):
            with on(face, x, y, 7.4):
                screw(0, 0)
            with on(face, x, y, .8):
                screw(0, 0)


def server_rack():
    back_and_sides(4.6, 2.38, 8, "charcoal", False)
    for k, m in enumerate(("blue", "yellow", "rubber", "rubber", "red")):
        x = -1.6 + k * .8
        cable([(x, 2.3, 6.4), (x + .2, 2.5, 5.0), (-.2 + k * .1, 2.55, 3.6), (-.3 + k * .15, 2.45, 1.2)], .07, m)
    for x in (-2.33, 2.33):
        face = "-x" if x < 0 else "+x"
        hatch(face, x * .99, 0, 4.4, 3.6, 6.4, "charcoal", .05)
        louvres(face, x * 1.01, 0, 2.2, 2.6, 1.2, 5)
    for k in range(8):
        z = .9 + k * .88
        for x in (-1.85, 1.85):
            box((x, -2.52, z), (.12, .08, .42), "chrome", 0)
    for x in (-1.9, 1.9):
        for y in (-1.9, 1.9):
            cyl((x, y, 8.0), .2, .02, "gunmetal", b=0, n=6)


def filing():
    back_and_sides(4.9, 2.3, 5.6, "stone")
    for x in (-1.28, 1.28):
        for k in range(4):
            out_ = 1.1 if (x < 0 and k == 2) else 0
            sweep(soft([(x - .42, -2.34 - out_, .93 + k * 1.34), (x - .42, -2.52 - out_, .93 + k * 1.34), (x + .42, -2.52 - out_, .93 + k * 1.34), (x + .42, -2.34 - out_, .93 + k * 1.34)], .07, 1), .05, "chrome", 4)
        cyl((x + .85, -2.34, 5.32), .11, .1, "brass", UP, 0, 8)
        for y in (-1.7, 1.9):
            foot(x, y, 0, .2, .1)
    for x in (-2.48, 2.48):
        hatch("-x" if x < 0 else "+x", x * .97, .1, 2.8, 3.4, 4.6, "stone", .05)


def safe():
    for z in (1.2, 4.0):
        hinge("-y", 1.95, -2.3, z, .9, "chrome")
    for x in (-1.65, 1.65):
        for z in (.75, 4.45):
            cyl((x, -2.38, z), .14, .1, "chrome", UP, .02, 8)
    for x in (-1.8, 1.8):
        for y in (-1.7, 1.7):
            box((x, y, .12), (.6, .6, .24), "gunmetal", .05, seg=1)
    back_and_sides(4.4, 2.18, 5.2, "gunmetal", False)
    for x in (-2.29, 2.29):
        face = "-x" if x < 0 else "+x"
        hatch(face, x * .98, 0, 2.6, 3.2, 3.8, "gunmetal", .05)
        with on(face, x * .99, 0, 2.6):
            for dx in (-1.2, 0, 1.2):
                screw(dx, 1.65, .11), screw(dx, -1.65, .11)
    for k in range(3):
        a = k * 2 * pi / 3 + .3
        box((.2 + cos(a) * .55, -2.62, 3 + sin(a) * .55), (.1, .1, .1), "brass", 0)


def switchgear():
    back_and_sides(5, 2.3, 8, "gunmetal")
    for z in (1.2, 4.0, 6.8):
        hinge("-y", -2.33, -2.32, z, .8)
    handle("-y", 2.0, -2.4, 3.2, 1.3, True, .2, "chrome")
    for x in (-2.48, 2.48):
        face = "-x" if x < 0 else "+x"
        louvres(face, x * .97, 0, 6.2, 3.0, 1.6, 6)
        hatch(face, x * .97, 0, 2.6, 3.2, 3.0, "gunmetal", .06)
    for x in (-2.0, 2.0):
        for y in (-1.8, 1.8):
            box((x, y, .15), (.7, .7, .3), "charcoal", .05, seg=1)
    for x, y in ((-1.5, 0), (-.5, 0), (.5, 0), (1.5, 0)):
        cyl((x, y, 8.12), .34, .26, "steel", b=.04, n=8)
    stripes("-y", 0, -2.33, .55, 4.2, .5, 6)


def sinks():
    for k in range(3):                                             # cupboard doors under the basins
        x = -3 + k * 3
        box((x, -1.64, 1.55), (2.7, .1, 2.4), "glazeL", .04, seg=1), handle("-y", x + .9, -1.7, 2.0, .8, True, .14)
        for z in (.85, 2.25):
            hinge("-y", x - 1.33, -1.68, z, .35)
    box((0, .4, .18), (8.6, 3.7, .36), "ink", 0)
    for x in (-4.1, -1.4, 1.4, 4.1):
        foot(x, -1.3, 0, .2, .14)
    sweep([(-4.3, 2.42, 4.55), (4.3, 2.42, 4.55), (4.3, 2.42, 8.25), (-4.3, 2.42, 8.25), (-4.3, 2.42, 4.55)], .09, "chrome", 5)
    for x in (-3.4, 3.4):                                          # what carries the mirror, seen from behind
        box((x, 2.55, 5.6), (.3, .1, 4.4), "gunmetal", 0)
        with on("+y", x, 2.6, 4.6):
            screw(0, 0), screw(0, 2.6)
    box((-4.2, -1.3, 3.75), (.45, .45, .8), "pink", .1, seg=1), cyl((-4.2, -1.3, 4.25), .06, .25, "chrome", b=0, n=6), box((-4.2, -1.45, 4.35), (.12, .35, .08), "chrome", 0)
    cable([(-3, 2.4, 3.3), (-3, 2.55, 1.8), (0, 2.55, 1.2), (3, 2.55, 1.8), (3, 2.4, 3.3)], .14, "steel")


def generator():
    for x in (-4.2, 4.2):
        for y in (-2.0, 2.0):
            foot(x, y, .0, .3, .22)
    sweep(soft([(-2.0, -2.3, .4), (-2.0, -2.3, 3.75), (4.45, -2.3, 3.75), (4.45, -2.3, .4)], .5, 3), .13, "charcoal", 6)     # the guard frame
    sweep(soft([(-2.0, 2.2, .4), (-2.0, 2.2, 3.75), (4.45, 2.2, 3.75), (4.45, 2.2, .4)], .5, 3), .13, "charcoal", 6)
    for x in (-2.0, 4.45):
        sweep([(x, -2.3, 3.75), (x, 2.2, 3.75)], .11, "charcoal", 6)
    hatch("+y", .2, 2.1, 1.9, 2.8, 2.2, "yellow"), louvres("+y", 3.0, 2.12, 2.0, 1.7, 1.9, 7)
    hatch("+x", 4.3, 0, 1.9, 2.6, 2.0, "gunmetal"), louvres("+x", 4.38, 0, 1.9, 1.8, 1.3, 5)
    cyl((-.8, .4, 3.55), .42, .3, "red", b=.05, n=10), cyl((-.8, .4, 3.74), .2, .1, "chrome", b=0, n=8)
    tube((2.6, 2.0, 8.8), .34, .46, .18, "charcoal", b=0, n=10)
    for z in (4.2, 6.9):
        tube((2.6, .6 if z < 5 else 2.0, z), .32, .44, .14, "gunmetal", b=0, n=10)
    stripes("-y", -.2, -2.12, .62, 2.4, .34, 5)


# --- under the roof and in the walls -----------------------------------------------------------------

def cooler():
    for x in (-3.55, 3.55):
        for z in (-3.5, -1.3):
            with on("-y", x, -2.5, z):
                screw(0, 0, .13)
    for x in (-2, 2):
        for k in (-.6, 0, .6):
            sweep([(x - 1.1, -2.72, -2.4 + k), (x + 1.1, -2.72, -2.4 + k)], .035, "chrome", 4)
    louvres("+y", -1.8, 2.5, -2.4, 3.4, 1.9, 7)
    hatch("+y", 2.1, 2.5, -2.4, 2.8, 2.0, "steel")
    hatch("-x", -4.0, 0, -2.4, 3.2, 2.0, "steel")
    box((0, 0, -.92), (7.4, 4.4, .1), "steel", 0)
    for x in (-3.4, 3.4):
        for y in (-1.8, 1.8):
            box((x, y, -.82), (.55, .55, .16), "gunmetal", .03, seg=1), box((x, y, -.03), (.5, .5, .12), "gunmetal", 0)
    cable([(3.9, -1.4, -2.0), (4.5, -1.6, -1.4), (4.4, -1.2, -.4), (4.2, -1.2, 0)], .09)


def high_window():
    for x in (-2.5, 2.5):
        for z in (.72, 6.3):
            plate([(-.6, 0), (.6, 0), (.18, .46 if z < 1 else -.46), (-.18, .46 if z < 1 else -.46)], .14, "steel", (x, -.28, z - .2 if z < 1 else z + .2), UP, b=0)
            for dx in (-.34, .34):
                with on("-y", x + dx, -.44, z):
                    screw(0, 0, .09)
    for x in (-4.93, 4.93):
        box((x, 0, 3.62), (.14, .7, 5.9), "gunmetal", .03, seg=1)
    for x, w in ((-3.72, 2.05), (0, 4.6), (3.72, 2.05)):           # rubber seals round the panes
        for z0, z1 in ((.55, 3.48), (3.72, 6.55)):
            a, b = x - w / 2, x + w / 2
            sweep([(a, 0, z0), (b, 0, z0), (b, 0, z1), (a, 0, z1), (a, 0, z0)], .06, "rubber", 4)
    for s in (-1, 1):
        for k in range(8):
            with on("-y" if s < 0 else "+y", -4.4 + k * 1.25, s * .555, 6.82):
                screw(0, 0, .09)


def frame_door():
    for x in (-3.05, 3.05):
        for z in (.9, 3.0, 5.2, 7.6):
            for y in (-.85, .85):
                with on("-y" if y < 0 else "+y", x, y, z):
                    screw(0, 0)
        foot(x * 1.02, 0, 0, .34, .2)
    for x in (-2.72, 2.72):
        box((x, 0, 4.25), (.14, .5, 8.2), "rubber", 0)
    with at((5.95, -.75, 0)):                                      # the back of the open leaf is a door too
        box((0, .19, 1), (4.9, .08, 1.5), "steel", .02, seg=1), box((0, .2, 4.4), (4.4, .07, 2.2), "darkgreen", .03, seg=1)
        tube((0, .15, 6), .78, 1.0, .12, "charcoal", (-90, 0, 0), .03, 14), cyl((0, .2, 6), .78, .04, "screen", UP, 0, 14)
        handle("+y", 2.1, .16, 4.1, 1.3)
        for x, z in ((-2.3, 7.9), (2.3, 7.9), (-2.3, .4), (2.3, .4)):
            with on("+y", x, .17, z):
                screw(0, 0, .1)
        for z in (1.2, 4.4, 7.4):
            hinge("-y", -2.75, -.12, z, .8, "chrome")
    cable([(-4.1, -.6, 5.3), (-4.0, -.55, 6.8), (-3.5, -.6, 8.3), (-3.1, -.7, 8.8)], .06)


def arrow_to_dark(x, y, z):
    plate([(-.5, -.13), (.05, -.13), (.05, -.32), (.5, 0), (.05, .32), (.05, .13), (-.5, .13)], .02, "darkgreen", (x, y, z), UP, b=0)


def frame_wide():
    for s in (-1, 1):
        for z in (4.4, 8.8):
            for y in (-1.25, 1.25):
                with on("-y" if y < 0 else "+y", s * 13.1, y, z):
                    screw(-.42, 0, .14), screw(.42, 0, .14)
        for y in (-1.3, 1.3):
            foot(s * 13.6, y, 0, .18, .16)
        sweep([(s * 13.9, .5, .4), (s * 13.9, .5, 12.9), (s * 13.4, .5, 13.4)], .11, "rubber", 6)
    for y in (-1.76, 1.76):
        face = "-y" if y < 0 else "+y"
        for x in (-9, -4.6, 4.6, 9):
            with on(face, x, y, 14.3):
                box((0, -.04, 0), (4.0, .08, 1.7), "gunmetal", .04, seg=1)
        stripes(face, 0, y * .645, 12.5, 6.0, .62, 7)
    for x in (-10, -3.4, 3.4, 10):
        box((x, 0, 12.0), (.5, 2.26, .2), "steel", .04, seg=1)
    for s in (-1, 1):
        for y in (-.9, .9):
            plate([(0, 0), (s * -1.5, 0), (0, -1.5)], .14, "gunmetal", (s * 12.4, y + .07, 11.9), UP, b=0)   # corner gussets
        for y in (-1.62, 1.62):                                    # yellow guard hoops in front of the posts
            sweep(soft([(s * 13.55, y, 0), (s * 13.55, y, 2.6), (s * 12.75, y, 2.6), (s * 12.75, y, 0)], .3, 2), .14, "yellow", 6)
        box((s * 13.55, 0, 13.4), (.7, 1.4, .6), "charcoal", .08, seg=1)
        cyl((s * 13.55, -.85, 13.4), .24, .2, "red" if s < 0 else "yellow", UP, .03, 8)
    for y in (-1.79, 1.79):
        face = "-y" if y < 0 else "+y"
        with on(face, 0, y, 14.3):
            box((0, -.04, 0), (3.6, .08, 1.9), "cream", .03, seg=1)
            for x, w in ((-.9, .95), (.1, .75)):                   # a stack of cartons: goods come this way
                box((x, -.1, -.35), (w, .03, .7), "tan", 0), box((x, -.12, -.35), (.14, .02, .7), "woodD", 0)
            box((-.45, -.1, .38), (.85, .03, .68), "crust", 0)
            arrow_to_dark(1.15, -.11, 0)
    for x in (-12.3, -11.9):                                       # the hand chain of the shutter
        sweep([(x, -.4, 11.9), (x, -.4, 7.6), (-12.1, -.4, 7.2)], .06, "steel", 4)


def runner(x, y, z, s=1.0, m="g_mint"):
    """Somebody on the way out, running to the right: flat shapes, one head, four limbs."""
    cyl((x + .14 * s, y, z + .36 * s), .12 * s, .05, m, UP, 0, 8)
    for a, b in (((.08, .2), (-.08, -.1)), ((.05, .15), (.32, .02)), ((.32, .02), (.46, .14)), ((.05, .15), (-.24, .14)), ((-.24, .14), (-.34, -.02)),
                 ((-.08, -.1), (.18, -.2)), ((.18, -.2), (.16, -.44)), ((-.08, -.1), (-.24, -.3)), ((-.24, -.3), (-.46, -.32))):
        sweep([(x + a[0] * s, y, z + a[1] * s), (x + b[0] * s, y, z + b[1] * s)], .065 * s, m, 4)


def arrow_to(x, y, z, s=1.0):
    plate([(-.5, -.13), (.05, -.13), (.05, -.32), (.5, 0), (.05, .32), (.05, .13), (-.5, .13)], .05, "g_mint", (x, y, z), UP, b=0) if s > 0 else \
        plate([(.5, -.13), (-.05, -.13), (-.05, -.32), (-.5, 0), (-.05, .32), (-.05, .13), (.5, .13)], .05, "g_mint", (x, y, z), UP, b=0)


def push_bar(x, y, z, w):
    for dx in (-w / 2, w / 2):
        box((x + dx, y, z), (.16, .2, .46), "gunmetal", .03, seg=1)
    box((x, y - .1, z), (w, .14, .22), "chrome", .05, seg=1), box((x, y - .18, z), (w * .6, .04, .1), "red", 0)


def exit_door():
    for s in (-1, 1):
        box((s * 3.2, -.22, 4.3), (.42, .44, 8.6), "steel", .08, seg=1)                # the reveal of the portal
        box((s * 2.98, -.2, 4.3), (.06, .24, 8.5), "rubber", 0)
        for z in (1.2, 4.4, 7.4):
            box((s * 3.2, -.45, z), (.3, .06, .7), "gunmetal", 0), cyl((s * 3.02, -.42, z), .09, .6, "chrome", b=0, n=6)
        box((s * 3.7, -.3, .35), (.6, .4, .7), "charcoal", .08, seg=1)
        push_bar(s * 3.38, -.3, 3.6, .66)
    box((0, -.22, 9.15), (6.9, .44, 1.2), "steel", .1, seg=1)                           # the head of the frame
    box((0, -.45, 9.2), (3.4, .06, .98), "darkgreen", .03, seg=1)
    runner(-.55, -.485, 9.2, .95), arrow_to(.75, -.5, 9.2)
    for x in (-2.9, -2.1, 2.1, 2.9):
        with on("-y", x, -.44, 9.15):
            screw(0, 0, .1)
    box((0, -.25, .04), (6.0, .48, .08), "gunmetal", 0)                                 # floor edge strip
    for k in range(9):
        box((-2.68 + k * .67, -.25, .085), (.32, .4, .02), "yellow", 0)
    cable([(3.7, -.1, 9.2), (3.6, -.1, 9.7), (3.4, -.1, 9.5)], .05)


def exit_wide():
    for s in (-1, 1):
        box((s * 13.55, -.3, 6.2), (.66, .7, 12.4), "steel", .1, seg=1)
        box((s * 13.19, -.28, 6.2), (.08, .4, 12.2), "rubber", 0)
        for z in (1.6, 6.2, 10.8):
            box((s * 13.55, -.67, z), (.46, .06, .9), "gunmetal", 0), cyl((s * 13.24, -.64, z), .12, .8, "chrome", b=0, n=6)
        box((s * 14.3, -.45, .45), (.9, .6, .9), "charcoal", .1, seg=1)
        push_bar(s * 13.95, -.45, 3.8, 1.5)
        for z in (7.6, 8.4, 9.2):                                                      # arrows up both posts, pointing in
            arrow_to(s * 14.3, -.75, z, -s)
    box((0, -.3, 12.75), (29.4, .66, 1.1), "steel", .12, seg=1)                         # the head of the portal
    for x in (-12.6, -8.4, -4.2, 4.2, 8.4, 12.6):
        with on("-y", x, -.64, 12.75):
            screw(0, .25, .13), screw(0, -.25, .13)
    box((0, -.66, 12.75), (5.0, .08, .94), "darkgreen", .03, seg=1)
    runner(-.8, -.72, 12.75, .92), arrow_to(.8, -.73, 12.75)
    box((0, -.3, .05), (26.4, .7, .1), "gunmetal", 0)
    for k in range(24):
        box((-12.65 + k * 1.1, -.3, .1), (.52, .6, .02), "yellow", 0)
    for x in (-4.6, 4.6):
        box((x, -.72, 16.6), (.34, .14, 2.2), "gunmetal", .04, seg=1)
    for s in (-1, 1):
        runner(s * 2.4 - .5, -.76, 16.6, 1.9), arrow_to(s * 2.4 + 1.1, -.77, 16.6)
        sweep(soft([(s * 14.3, -.2, 13.2), (s * 14.3, -.2, 16.6), (s * 6.0, -.2, 16.6)], 1.0, 3), .14, "steel", 6)
        for x, z in ((13.0, 16.6), (8.0, 16.6), (14.3, 14.6)):
            box((s * x, -.14, z), (.45, .28, .45), "gunmetal", 0)


def dock_gate():
    for k in range(13):
        for x in (-7.9, -2.6, 2.6, 7.9):
            with on("-y", x, -.35, .6 + k * .95):
                cyl((0, -.02, 0), .1, .05, "chrome", UP, 0, 5)
    box((0, -.3, .12), (16.6, .5, .24), "rubber", .05, seg=1)
    for x in (-2.6, 2.6):
        handle("-y", x, -.36, 1.5, 1.6, False, .3, "yellow", .1)
    for s in (-1, 1):
        for z in (4.4, 6.6, 8.8, 11.0):
            with on("-y", s * 8.7, -.8, z):
                screw(-.3, 0, .13), screw(.3, 0, .13)
        for k in range(4):
            box((s * 5.6, -1.44, .4 + k * .48), (1.62, .1, .16), "charcoal", 0)
    sweep([(7.6, -.6, 12.6), (7.6, -.55, 3.4)], .07, "steel", 4), sweep([(7.2, -.6, 12.6), (7.2, -.55, 3.4), (7.4, -.55, 3.0), (7.6, -.55, 3.4)], .05, "steel", 4)
    box((-7.4, -.55, 5.0), (.8, .4, 1.3), "yellow", .08, seg=1), cyl((-7.4, -.78, 5.3), .17, .1, "green", UP, 0, 8), cyl((-7.4, -.78, 4.75), .17, .1, "red", UP, 0, 8)
    cable([(-7.4, -.5, 5.7), (-7.6, -.5, 9), (-8.0, -.6, 12.4)], .08)


def pillar():
    for x in (-1.15, 1.15):
        for y in (-1.15, 1.15):
            cyl((x, y, .56), .17, .14, "chrome", b=.02, n=6)
    for x in (-1.22, 1.22):
        for y in (-1.22, 1.22):
            sweep([(x, y, .5), (x, y, 3.4)], .14, "yellow", 6)
    for s in (-1, 1):
        for z in (4.6, 9.6, 11.6, 16.0, 19.6):
            with on("-y" if s < 0 else "+y", 0, s * 1.12, z):
                screw(-.85, 0, .11), screw(.85, 0, .11)
    hatch("-y", -.4, -1.12, 5.6, 1.1, 1.6, "stone")
    cable([(-.4, -1.2, 6.4), (-.6, -1.22, 9), (-.4, -1.18, 14), (-.8, -1.2, 20.8)], .08)
    box((0, 0, 20.75), (2.7, 2.5, .5), "charcoal", .08, seg=1)


def cubicle():
    for x in (-2.4, 2.4):
        for y in (-2.3, 2.3):
            cyl((x * .995, y, .3), .09, .6, "chrome", b=0, n=6), cyl((x * .995, y, .06), .085, .12, "rubber", b=0, n=6)
        sweep([(x, -2.45, 7.32), (x, 2.45, 7.32)], .08, "chrome", 5)
        for z in (2.0, 6.0):
            box((x * .99, 2.2, z), (.1, .45, .35), "chrome", .02, seg=1)
    sweep([(-2.4, 2.42, 7.75), (2.4, 2.42, 7.75)], .05, "chrome", 5)
    for z in (1.6, 4.6, 7.0):                                      # the back wall in panels
        box((0, 2.48, z), (4.7, .04, .08), "stone", 0)
    with at((-2.2, -2.4, 0), (0, 0, 24)):
        for z in (1.6, 6.4):
            hinge("-y", .1, -.02, z, .7)
        box((3.75, -.1, 3.6), (.5, .08, .7), "chrome", .03, seg=1), cyl((3.75, -.17, 3.7), .1, .06, "green", UP, 0, 8)
        handle("-y", 3.45, -.08, 4.6, .8)
    cyl((2.1, .7, 2.6), .34, .5, "paper", UP, .05, 10), box((2.36, .7, 2.6), (.08, .12, .12), "chrome", 0)
    box((1.6, 2.3, 4.6), (.5, .14, .14), "chrome", 0)


# --- staff rooms -------------------------------------------------------------------------------------

def desk_security():
    for i in range(3):
        for k in range(2):
            with at((-2.8 + i * 2.8, 1.5, 4.5 + k * 2), (8 if k else 0, 0, (1 - i) * -14)):
                louvres("+y", 0, .26, 0, 1.7, 1.0, 4, "gunmetal", "charcoal")
                box((1.05, -.3, -.66), (.12, .03, .08), "red", 0)
    for x in (-2.8, 0, 2.8):
        sweep([(x, 1.9, 3.38), (x, 1.9, 5.6)], .14, "gunmetal", 6)
        cable([(x, 1.85, 4.4), (x + .3, 2.3, 3.6), (x * .5, 2.4, 2.2), (x * .4, 2.3, .15)], .06)
    for x in (-3.3, 3.3):                                          # drawer unit and desk trim
        box((x, -.2, 2.55), (1.2, 3.6, .9), "gunmetal", .05, seg=1), handle("-y", x, -2.02, 2.55, .7, False, .12)
    sweep([(-4.4, -2.5, 3.2), (4.4, -2.5, 3.2)], .06, "chrome", 4)
    box((-4.0, .5, 3.55), (.7, .8, .34), "red", .08, seg=1), sweep([(-4.25, .5, 3.82), (-3.75, .5, 3.82)], .1, "rubber", 6)
    for k in range(3):
        box((3.2 + k * .06, .5 - k * .05, 3.41 + k * .05), (1.0, 1.3, .04), "paper", 0, (0, 0, k * 9))


def desk_manager():
    for x in (-2.6, 0, 2.6):                                       # panelled front
        box((x, -2.07, 1.6), (2.2, .08, 2.2), "woodD", .04, seg=1), box((x, -2.13, 1.6), (1.7, .06, 1.7), "woodM", .03, seg=1)
    box((0, -.3, .1), (8.6, 3.9, .2), "woodD", .05, seg=1)
    sweep([(-4.4, -2.42, 3.2), (4.4, -2.42, 3.2)], .08, "brass", 5)
    with at((2.8, .4, 3.4), (0, 0, 24)):
        for k in range(4):
            box((0, -.16, 1.25 + k * .22), (1.9, .03, .08), "ink", 0)
        cable([(0, .1, .4), (.3, .8, .1), (.2, 1.7, .05)], .05)
    with at((-1.9, 1.3, 3.4)):                                     # pens, a photo and a telephone
        cyl((0, 0, .3), .28, .6, "leather", b=.04, n=10)
        for a, m in ((0, "blue"), (2.1, "red"), (4.2, "yellow")):
            sweep([(cos(a) * .1, sin(a) * .1, .4), (cos(a) * .25, sin(a) * .25, 1.1)], .04, m, 4)
    with at((1.3, 1.4, 3.4), (-10, 0, -16)):
        box((0, 0, .55), (.9, .12, 1.1), "brass", .03, seg=1), box((0, -.07, .55), (.7, .02, .9), "noteB", 0), box((0, -.09, .42), (.34, .02, .34), "woodM", 0)
    with at((-2.9, -1.2, 3.4), (0, 0, -18)):
        box((0, 0, .18), (1.2, .9, .36), "red", .1, seg=1), sweep(soft([(-.6, .1, .45), (-.5, .1, .66), (.5, .1, .66), (.6, .1, .45)], .15, 2), .13, "red", 6)
        for i in range(3):
            for j in range(3):
                box((-.2 + i * .2, -.35 + j * .16, .37), (.12, .1, .03), "cream", 0)


def feed():
    for k in range(7):                                             # stitches along the closed end of the sack
        with at((.95, 1.05, .52), (0, 0, -38)):
            box((1.36, -.24 + k * .08, .19), (.05, .03, .12), "woodD", 0)
    r = random.Random(11)
    height = lambda d: .6 - d * .2 if d < .5 else .5 - (d - .5) * .44 if d < .95 else .3 - (d - .95) * .5 if d < 1.35 else max(.1 - (d - 1.35) * .5, 0)
    with at((-.35, -.5, 0), (0, 0, 20), (1, .85, 1)):              # loose kernels all over the heap
        for k in range(62):
            d, a = 1.5 * ((k + .5) / 62) ** .55, k * 2.4
            ico((cos(a) * d, sin(a) * d, height(d) + .035), (.13, .085, .07), ("yellow", "cheese", "orange", "cheese")[k % 4], 1, rot=(0, 0, r.uniform(0, 180)))
    for x, y, t in ((-1.25, -1.6, 30), (.55, -1.35, -55)):         # two cobs with their leaves
        with at((x, y, .17), (0, 0, t)):
            lathe([(0, -.5), (.16, -.38), (.18, .15), (.06, .5), (0, .52)], "cheese", rot=(0, 90, 0), n=8)
            for s in (-1, 1):
                sweep([(-.55, s * .05, 0), (-.2, s * .2, .02), (.2, s * .16, .06)], [.1, .08, .02], "leafB", 4)
    with at((-1.3, 1.2, .14), (0, 0, 35)):                         # the scoop
        cyl((0, 0, 0), .24, .55, "steel", (0, 90, 0), .04, 10), cyl((.28, 0, 0), .19, .04, "yellow", (0, 90, 0), 0, 10)
        sweep([(-.28, 0, .02), (-.75, 0, .08)], .06, "woodM", 6)


# --- office ------------------------------------------------------------------------------------------

def office_copier():
    for x in (-1.9, 1.35):
        for y in (-.75, 1.6):
            cyl((x, y, .14), .2, .2, "rubber", (0, 90, 0), .03, 8)
    for x in (-1.6, .6):                                           # hinges of the lid
        box((x, 1.82, 3.5), (.5, .2, .24), "stoneD", .04, seg=1)
    box((-1.5, -1.3, 3.53), (.6, .4, .03), "screen", 0), box((-1.5, -1.3, 3.55), (.42, .26, .02), "g_cyan", 0)
    for i in range(3):
        for j in range(2):
            box((.75 + i * .16, -1.38 + j * .17, 3.53), (.11, .11, .05), "cream" if j else "stone", 0)
    hatch("+x", 1.57, .45, 1.2, 1.9, 1.8, "tan", .05)
    hatch("-x", -2.19, .45, 1.6, 2.2, 2.2, "tan", .05)
    louvres("+y", -1.2, 1.94, 1.9, 1.2, .9, 5, "woodD", "tan")
    cable([(.5, 1.95, .6), (.8, 2.1, .25), (1.5, 2.05, .1), (2.1, 1.7, .08)], .07)
    for x in (-1.0, .4):
        box((x, -1.33, 1.66), (.34, .06, .14), "paper", 0)
    for z in (3.0, 3.06, 3.12):
        box((1.95, .42, z - .62), (.9, 1.8, .03), "white" if z != 3.06 else "cream", 0, (0, -15, 0))


def office_chair():
    for z in (.86, 1.0):                                           # bellows on the gas spring
        tube((0, 0, z), .2, .3, .09, "rubber", b=0, n=10)
    sweep([(.5, -.4, 1.58), (1.05, -.75, 1.48)], .06, "steel", 5), ball((1.08, -.77, 1.47), .11, "rubber", n=6)
    box((0, 0, 1.56), (1.1, 1.0, .18), "gunmetal", .05, seg=1)
    sweep([(-.98, -1.2, 1.9), (.98, -1.2, 1.9)], .055, "rubber", 5)                   # piping and stitched seams
    for x in (-1.0, 1.0):
        sweep([(x, -1.15, 2.02), (x, .95, 2.02)], .04, "charcoal", 4)
    with at((0, 1.09, 3.41), (-6, 0, 0)):
        for z in (-.45, .35):
            sweep([(-.8, -.01, z), (.8, -.01, z)], .035, "charcoal", 4)
        box((0, .5, .05), (.7, .1, 1.1), "charcoal", .05, seg=1)
        with on("+y", 0, .56, .05):
            screw(0, .34), screw(0, -.34)


def office_desk():
    with at((1.05, -1.2, 3.4)):                                    # mouse on a mat
        box((0, 0, .015), (.95, .9, .03), "navy", 0), box((.02, .02, .12), (.32, .48, .18), "cream", .08, seg=1), box((.02, .18, .22), (.02, .14, .02), "stoneD", 0)
        cable([(.02, .26, .1), (.0, .6, .08), (-.4, 1.0, .06), (-.9, 1.5, .1)], .035, "tan")
    with at((-3.55, -.8, 3.4)):                                    # a mug, a pen pot and yesterday's paper
        lathe([(0, 0), (.26, 0), (.3, .05), (.32, .62), (.27, .62), (.26, .5), (0, .5)], ["red", "red", "red", "cream", "red", "coffee"], n=10)
        sweep([(.28, 0, .48), (.47, 0, .46), (.47, 0, .18), (.29, 0, .14)], .055, "red", 5)
    with at((-3.5, .8, 3.4), (0, 0, 14)):
        cyl((0, 0, .34), .3, .68, "gunmetal", b=.03, n=10)
        for a, m in ((0, "blue"), (2.1, "red"), (4.2, "yellow")):
            sweep([(cos(a) * .1, sin(a) * .1, .4), (cos(a) * .25, sin(a) * .25, 1.2)], .045, m, 4)
    for k in range(3):
        box((2.0 + k * .03, -1.4, 3.41 + k * .02), (1.1, 1.4, .02), "paper" if k % 2 else "white", 0, (0, 0, -8 + k * 6))
    box((2.0, -1.0, 3.48), (.8, .08, .01), "stoneD", 0), box((2.0, -1.3, 3.48), (.8, .06, .01), "stone", 0)
    cable([(-.9, 2.0, 3.5), (-.7, 2.3, 3.45), (-.6, 2.3, 1.4), (.6, 2.2, .12)], .07)
    for x in (2.3, 3.7):
        foot(x, -.9, 0, .16, .1)


def office_cooler():
    cyl((1.12, -.4, 1.95), .13, .9, "white", b=.02, n=8), cyl((1.12, -.4, 2.45), .15, .08, "steel", b=0, n=8)     # cups
    for k in range(5):
        box((-.66 + k * .33, -1.03, 1.57), (.09, .34, .03), "steel", 0)
    lathe([(0, 0), (.12, 0), (.17, .4), (.14, .4), (0, .05)], "paper", (-.42, -1.05, 1.59), n=8)
    for s, m in ((-1, "red"), (1, "blue")):
        box((s * .42, -1.17, 2.82), (.3, .12, .12), m, .02, seg=1)
    for s in (-1, 1):
        hatch("-x" if s < 0 else "+x", s * 1.19, .15, 1.5, 1.6, 2.0, "cream", .05)
    for z, r in ((4.18, .9),):
        tube((0, 0, z), r - .02, r + .05, .07, "steel", b=0, n=12)
    cable([(.6, 1.2, .7), (.9, 1.24, .25), (1.2, 1.1, .08)], .06)


# --- the tanks of the capsule ------------------------------------------------------------------------

def hull(paint, trim):
    for s in (-1, 1):
        x = s * 15.6
        for dx in (-3.1, 3.1):                                     # riveted seams up the front
            for k in range(3):
                cyl((x + dx, -8.85, 3.6 + k * 3.2), .13, .1, "chrome", UP, 0, 5)
        for k in range(3):
            cyl((x - 2.2 + k * 2.2, -8.93, 10.45), .11, .08, "chrome", UP, 0, 5)
        stripes("-y", x, -9.19, .45, 6.2, .52, 4)
        # ladder on the outer half, a gauge and a lamp on the other
        lx = x + s * 2.75
        for dx in (-.38, .38):
            sweep([(lx + dx, -8.9, 4.9), (lx + dx, -9.35, 5.1), (lx + dx, -9.35, 9.0), (lx + dx, -8.9, 9.2)], .09, "steel", 4)
        for k in range(4):
            box((lx, -9.35, 5.6 + k * 1.0), (.78, .11, .11), "steel", 0)
        gx = x - s * 2.6
        cyl((gx, -9.0, 8.4), .55, .34, "gunmetal", UP, 0, 10), cyl((gx, -9.2, 8.4), .42, .04, "cream", UP, 0, 10)
        box((gx + .12, -9.24, 8.52), (.06, .03, .42), "red", 0, (0, 45, 0))
        sweep(curve([(gx, -8.9, 7.8), (gx - s * .1, -9.25, 6.4), (gx + s * .2, -9.2, 4.9), (gx, -8.9, 2.9)], 2), .14, "rubber", 4)
        box((gx, -9.0, 5.6), (.6, .4, .24), "steel", .04, seg=1)
        for y in (-6.6, -3.6, -.6):                                # panel joints on the outer flank and on top
            box((x + s * 3.93, y, 6.6), (.05, .1, 7.2), "charcoal", 0)
