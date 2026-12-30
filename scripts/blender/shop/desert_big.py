"""The big pieces of the desert, built after assets/previews/Concept_Desert_Models1.png."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from nature import *
import sculpt as S

BONE, STONE, RED = "cream:stone", "crust:stone", "copper:stone"


def ribs():
    """A tunnel of seven pairs, tall enough to run through."""
    parts = []
    for i in range(7):
        y = (i-3)*3.9
        t = 1-abs(i-2.4)*.075
        w, h = 8.3*t, 12.2*t
        S.sculpt(S.rough(S.join(S.boulder((0, y, h+.2), (2.6, 2.7, 2.2), 8, .5, .6), S.block((0, y, h+1.7), (1, 1.8, 1.6), .4), k=.5), .06, 1.2, i),
                 (-1.8, y-1.9, h-1.4), (1.8, y+1.9, h+2.9), BONE, 130, 26)
        for s in sides2:
            pts = [(s*.7, y, h), (s*w*.5, y-.2, h*.985), (s*w*.86, y-.4, h*.77), (s*w, y-.3, h*.48), (s*w*.97, y+.1, h*.22), (s*w*.84, y+.4, -.3)]
            S.sculpt(S.rough(S.path(pts, [1, 1.12, 1.17, 1.08, .95, .88], .8), .07, 1.8, i*2+s), (-9.8 if s < 0 else .2, y-2, -.4), (-.2 if s < 0 else 9.8, y+2, h+1.4), BONE, 220, 40)
            for a, b, r in ((.3, -.9, 1.5), (-1.1, .7, 1.15)):
                S.sculpt(S.boulder((s*(w*.86+a), y+b+.3, .1), (r*1.5, r*1.3, r*1.25), 8, .25), (s*(w*.86+a)-1.6, y+b-1.3, -.4), (s*(w*.86+a)+1.6, y+b+1.9, 1.6), STONE, 36, 16)


def at_tooth(x, y, z, up):
    return at((x, y, z), (180, 0, 0) if up else (0, 0, 0))


def skull():
    """The jaws stand open, somebody fits between them."""
    top = S.join(S.ball((0, 4.4, 9), (6.2, 5.6, 4.9)), S.ball((0, -1.6, 9), (4.9, 6, 3.7)), S.ball((0, -7.3, 8), (3.9, 3.8, 2.9)),
                 S.block((0, -2, 6.9), (8.4, 14.4, 2.6), 1.1), k=1.9)
    extra = [S.ball((s*4.1, .8, 11.9), (1.9, 2.8, 1.4), (0, s*24, 0)) for s in sides2]+[S.ball((s*5.4, 5.6, 5.7), (1.5, 2.9, 2.6)) for s in sides2]
    top = S.join(top, *extra, k=1.1)
    holes = [S.ball((s*5, 1.1, 9.4), (2.2, 2.35, 2), (0, 0, s*-12)) for s in sides2]
    holes += [S.ball((s*4.5, -3.6, 9.2), (2.3, 1.8, 1.4), (18, 0, 0)) for s in sides2]
    holes += [S.ball((s*1.75, -10.4, 9.1), (.95, 1.9, .85), (34, 0, s*16)) for s in sides2]
    holes += [S.ball((s*5.6, 6.6, 9.2), (2.5, 1.9, 2.4)) for s in sides2]
    holes += [S.ball((0, .4, 4.3), (4.4, 12, 2.7)), S.ball((0, 1, 8.6), (3, 3.8, 2.2))]
    top = S.cut(top, *holes, k=.6)
    jaw = S.join(S.block((0, -8.4, 1.4), (6.6, 4.4, 2.9), 1.2), *[S.path([(s*3, -8.6, 1.3), (s*4.8, -2, 1.1), (s*5.7, 4.4, 1.6), (s*5.6, 6.9, 4.3)], [1.35, 1.35, 1.5, 1.25], .9) for s in sides2], k=1.2)
    jaw = S.cut(jaw, S.ball((0, -4.6, 3.1), (3.2, 6.4, 2.1)), k=.6)
    S.sculpt(S.rough(top, .1, 2.6, 4), (-8, -12, 2.6), (8, 11, 15), BONE, 2300, 110)
    S.sculpt(S.rough(jaw, .09, 2.4, 9), (-8, -12, -.4), (8, 9, 6.4), BONE, 800, 90)
    def tooth(x, y, z, r, h, lean):
        lathe([(r*.92, 0), (r, h*.2), (r*.72, h*.58), (r*.28, h*.9), (0, h)], "snow:ceramic", (x, y, z), (0, lean, 0), n=8)
    def gum(shape, x, y, up):        # the middle of the bone above or below the open mouth
        ways = [S.touch(shape, (side*9, y, 6.6 if up else 2.2), (-side, 0, 0)) for side in sides2]
        return ways[1 if x > 0 else 0]
    for i in range(6):
        y, big = -8.7+i*2, 1.2 if i in (1, 3) else .92
        for s in sides2:
            for up in (True, False):
                spot = gum(top if up else jaw, s, y+(0 if up else .7), up)
                x = spot[0]-s*.75
                edge = S.touch(top if up else jaw, (x, spot[1], 4.4), (0, 0, 1 if up else -1), 5)
                if edge:
                    with at_tooth(x, spot[1], edge[2], up):
                        tooth(0, 0, -.35, .56*big, (2.35 if up else 2.1)*big, -s*5 if up else s*5)
    for x in (-1.15, 1.15):
        for up in (True, False):
            shape = top if up else jaw
            lip = S.touch(shape, (x, -16, 6.9 if up else 1.9), (0, 1, 0))
            edge = S.touch(shape, (x, lip[1]+.8, 4.6), (0, 0, 1 if up else -1), 5)
            if edge:
                with at_tooth(x, lip[1]+.8, edge[2], up):
                    tooth(0, 0, -.35, .56, 2.2 if up else 1.8, 0)
    for i in range(6):
        x, y = (-7.4, -5.8, 6.3, 7.6, -8, 5)[i], (-7, -10, -9, -3, 3, 9)[i]
        S.sculpt(S.boulder((x, y, .1), (u(1.4, 2.3), u(1.3, 2), u(.9, 1.6)), 8, .25), (x-1.4, y-1.4, -.4), (x+1.4, y+1.4, 1.3), STONE, 40, 16)


def head():
    """A stone face with a headset, still waiting for somebody to answer."""
    body = S.join(S.ball((0, 1.2, 8.4), (6.9, 5.9, 8.6)), S.block((0, 1.5, 2.6), (14, 11.6, 7), 2.6), k=3.4)
    body = S.both(body, S.block((0, .6, 8.4), (15, 11.4, 17.5), 1.6, (6, 0, 0)), .9)
    face = [S.block((s*2.9, -4.35, 11.1), (4.1, 1.9, 1.15), .42, (6, s*(9 if s < 0 else -4), s*8)) for s in sides2]
    nose = S.join(S.rod((0, -4.4, 10.3), (0, -5.75, 7.6), .55, 1.02), S.ball((0, -5.6, 7.45), (1.2, .85, .72)), k=.6)
    body = S.join(body, nose, *face, k=.42)
    skin = body
    eyes = [S.ball((s*2.75, S.touch(skin, (s*2.75, -12, 9.2), (0, 1, 0))[1], 9.2), (1.1, 1.05, 1.18)) for s in sides2]
    line = [S.touch(skin, (x, -12, z), (0, 1, 0)) for x, z in ((-3, 3.9), (-2.2, 4.7), (-1, 5.2), (0, 5.3), (1, 5.2), (2.2, 4.65), (2.9, 3.8))]
    body = S.cut(body, *eyes, S.path(line, [.26, .33, .37, .38, .37, .33, .26], .15), k=.2)
    S.sculpt(S.rough(body, .08, 2.6, 3), (-8, -8, -.4), (8, 8.4, 17.6), STONE, 2500, 128)
    for s in sides2:
        y = S.touch(skin, (s*2.75, -12, 9.2), (0, 1, 0))[1]+.62
        S.sculpt(S.ball((s*2.75, y, 9.2), (1.04, .8, 1.12)), (s*2.75-1.3, y-1, 7.9), (s*2.75+1.3, y+1, 10.5), "ink:ceramic", 90, 20)
    # What is behind it has not been cut free from the rock.
    S.sculpt(S.join(S.boulder((-2.6, 5.6, 4.6), (8, 5, 10.6), 14, .5, .5, (0, 5, 8)), S.boulder((3, 5.6, 6.6), (6.6, 5.4, 14.4), 14, .5, .5, (0, -4, -6)), S.boulder((6.6, 4.9, 2.8), (5, 6, 6.6), 10, .4), k=.25), (-7.5, 1.6, -.4), (9.6, 9.6, 15), STONE, 620, 64)
    # The band lies on the head and ends in the ear cups.
    band = []
    for i in range(17):
        a = i*pi/16
        way = (-cos(a), 0, sin(a))
        hit = S.touch(skin, (way[0]*16, .2, 9+way[2]*16), (-way[0], 0, -way[2]))
        band.append((hit[0]+way[0]*.36, .2, hit[2]+way[2]*.36))
    side = {s: S.touch(skin, (s*16, -.1, 8.7), (-s, 0, 0))[0]+s*.5 for s in sides2}
    sweep(band, 1, "ink:plastic", section=[(-.42, -.95), (.42, -.95), (.5, 0), (.42, .95), (-.42, .95)])
    for s in sides2:
        with at((side[s], -.1, 8.7), (0, 90, 0)):
            lathe([(0, -1), (2, -1), (2.35, -.62), (2.35, .3), (2.05, .75), (1.5, .86), (1.4, .7), (0, .7)], ["charcoal:rubber", "charcoal:rubber", "ink:plastic", "ink:plastic", "gunmetal:metal", "ink:plastic", "ink:plastic"], scale=1, n=18) if s > 0 else \
                lathe([(0, -.7), (1.4, -.7), (1.5, -.86), (2.05, -.75), (2.35, -.3), (2.35, .62), (2, 1), (0, 1)], ["ink:plastic", "ink:plastic", "gunmetal:metal", "ink:plastic", "ink:plastic", "charcoal:rubber", "charcoal:rubber"], n=18)
    sweep(curve([(side[1]+.5, -.9, 7), (side[1]+.35, -3.4, 4.9), (5.9, -6.2, 3.7), (3.7, -7.1, 3.6)], 5), .19, "ink:plastic", 7)
    ico((3.1, -7.15, 3.6), (1.05, .62, .62), "ink:rubber", 2)
    for i in range(13):
        a = -1.1+i*.44
        r, x, y = u(1.2, 2.9), 8.4*cos(a+pi), 7.4*sin(a+pi)
        if abs(x) > 3 or y > 0 or i % 2:
            S.sculpt(S.boulder((x, y, r*.12), (r*1.2, r, r), 8, .28), (x-r, y-r, -.4), (x+r, y+r, r), STONE if i % 3 else "tan:stone", 44, 16)


BIG = {"GiantRibs": ribs, "DinoSkull": skull, "StoneHead": head}

if __name__ == "__main__":
    import kit
    kit.run(BIG)
