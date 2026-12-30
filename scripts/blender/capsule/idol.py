"""The golden cat from the pyramid, one piece of loot. Front -Y, 1 unit is 1 stud. Sculpted like the stones of the desert, see ../shop/pyramid.py."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(here, "../shop"), os.path.join(here, "../boss_desk")]
from desert_more import *

GOLD, DEEP = "gold:metal", "brass:metal"


def cat():
    """Sits up straight, has seen every manager since the first pharaoh, and wears a staff pass."""
    both = (-1, 1)
    body = S.join(S.ball((0, .28, .98), (.62, .72, .72)), S.ball((0, -.02, 1.5), (.46, .44, .72)), S.ball((0, -.1, 2.0), (.3, .3, .4)), k=.22)
    legs = [S.block((s*.2, -.42, 1.0), (.29, .36, 1.5), .14) for s in both]
    paws = [S.block((s*.2, -.6, .4), (.32, .54, .26), .1) for s in both]
    hips = [S.ball((s*.5, .2, .72), (.24, .52, .5)) for s in both]+[S.block((s*.5, -.36, .4), (.28, .62, .24), .1) for s in both]
    head = S.join(S.ball((0, -.2, 2.5), (.42, .4, .38)), S.ball((0, -.48, 2.4), (.21, .18, .15)), k=.1)
    ears = [S.block((s*.27, -.1, 2.98), (.3, .17, .62), .06, (0, s*12, 0)) for s in both]
    trim = [S.block((s*.46, -.1, 3.12), (.2, .5, .7), .02, (0, s*-24, 0)) for s in both]+[S.block((s*.1, -.1, 3.14), (.18, .5, .5), .02, (0, s*30, 0)) for s in both]
    inner = [S.ball((s*.27, -.22, 2.94), (.08, .08, .2)) for s in both]
    tail = S.path([(.3, .9, .42), (.75, .6, .4), (.82, .05, .4), (.7, -.42, .4)], .13, .03)
    eyes = [S.ball((s*.18, -.57, 2.57), (.12, .08, .07)) for s in both]
    lines = [S.path([(s*.26, -.56, 2.57), (s*.4, -.4, 2.63)], .03, .01) for s in both]+[S.path([(s*.02, -.65, 2.36), (s*.12, -.6, 2.31)], .025, .01) for s in both]
    shape = S.cut(S.join(body, *legs, *paws, *hips, head, *ears, tail, k=.09), *trim, *inner, *eyes, *lines, k=.03)
    S.sculpt(shape, (-1.05, -1.05, .28), (1.05, 1.15, 3.4), GOLD, 1700, 120)
    for z, w, d, h, m in ((.1, 2, 2.3, .24, DEEP), (.24, 1.8, 2.1, .2, "ink:plastic")):
        plank(0, .05, z, w, d, h, m, .05)
    for s in both:                                         # eyes that follow the meeting
        ico((s*.18, -.545, 2.57), (.1, .06, .062), "mint:plastic", 1)
    torus((0, -.07, 2.06), .36, .07, "teal:plastic", (14, 0, 0), n=18, k=6)
    box((0, -.6, 1.72), (.3, .05, .38), "paper:plastic", .02, (6, 0, 0), 1), box((0, -.63, 1.78), (.18, .04, .14), "red:plastic", .01, (6, 0, 0), 1)
    for s in both:
        sweep([(s*.3, -.3, 2.02), (s*.1, -.59, 1.92)], .035, "red:plastic", 5)


if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    def build():
        cat()
        return {"ground": None, "reach": 1.2}
    kit.run({"CatIdol": build})
