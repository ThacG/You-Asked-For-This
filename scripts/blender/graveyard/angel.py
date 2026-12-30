"""The stone angel of the graveyard, after assets/previews/Concept_Graveyard_Models1.png: a child that kneels, eyes closed, with wings out of single feathers."""
import os
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *

SKIN, HAIR, DRESS, WING = "gangel:carving", "gangel:carving", "gangel:carving", "gstoneL:carving"


def feather(at_, lean, long, wide, m, thick=.13):
    """Hangs from its upper end in the plane of X and Z, with a quill along its middle. lean: degrees outwards."""
    with at(at_, (0, -lean, 0)):
        loft([[(-wide*w, 0, -long*t), (0, -thick*k, -long*t), (wide*w, 0, -long*t), (0, thick*k*.8, -long*t)] for w, t, k in ((.3, -.04, 1), (.5, .3, 1), (.5, .68, .9), (.42, .9, .7), (.2, 1, .3))], m, 34)


def wing():
    """Points to +X. Three rows of feathers under a bone."""
    edge = curve([(.2, 0, 7.2), (.75, 0, 9), (1.7, 0, 11), (2.7, 0, 12.2), (3.75, 0, 12.35), (4.35, 0, 11.5)], 6)
    S.sculpt(S.limb(edge, np.interp(np.linspace(0, 1, len(edge)), [0, .25, .7, 1], [.55, .46, .42, .26])), (-.6, -.8, 6.4), (5, .8, 13), WING, 160, 90)
    along = lambda t: edge[min(len(edge)-1, int(t*(len(edge)-1)))]
    for row, (n, y, longs, w, a0, a1) in enumerate(((8, .1, (2.4, 3.3, 5.2, 5.9, 5.2), 1.05, -4, 26), (7, -.08, (1.7, 2.3, 3.4, 3.9, 3.4), 1, -6, 24), (5, -.25, (1, 1.4, 1.9, 2.1, 1.8), 1.05, -8, 24))):
        for i in range(n):
            t = (i+.4)/n
            x, _, z = along(.06+.94*t)
            long = float(np.interp(t, np.linspace(0, 1, 5), longs))
            feather((x+.02, y+(.05 if i % 2 else 0), z-.1), a0+(a1-a0)*t, long*u(.95, 1.04), w*u(.92, 1.06), WING if (i+row) % 3 else "gangel:carving")


def body():
    face_c, r = np.array((0, -.25, 10.25)), 1.42
    gown = S.limb([(0, .3, 3.3), (0, .3, 4.3), (0, .3, 5.4), (0, .2, 6.6), (0, .15, 7.9)], [2.15, 1.98, 1.62, 1.16, .92], 11, .2, .16)
    knees = S.limb([(0, -.5, 3.4), (0, -.75, 4.4), (0, -.5, 5.3)], [1.5, 1.25, .8], 9, .16, .1)
    dress = S.join(gown, knees, S.ball((0, .1, 8), (1.18, .78, .62)), k=.35)
    arms = [S.limb([(s*1.02, .05, 8.05), (s*1.5, -.55, 7), (s*.52, -1.3, 7.35)], [.48, .64, .62], 5, .14, 1.6) for s in sides2]
    cuffs = [S.ball((s*.42, -1.42, 7.42), (.5, .42, .5)) for s in sides2]
    shape = S.join(dress, *arms, *cuffs, k=.12)
    S.sculpt(shape, (-2.4, -2.5, 3.6), (2.4, 2.6, 8.9), DRESS, 1500, 130)
    collar = curve([(-.6, -.55, 8.45), (0, -.72, 8.3), (.6, -.55, 8.45)], 4)
    sweep(collar, .1, DRESS, 6)
    for s in sides2:                                                              # hands, laid together
        S.sculpt(S.join(S.block((s*.15, -1.72, 8.05), (.27, .42, .95), .12, (-14, 0, s*4)), S.rod((s*.17, -1.95, 7.8), (s*.1, -2.02, 8.3), .1), S.ball((s*.24, -1.5, 7.62), (.24, .3, .3)), k=.1), (-.6, -2.4, 7.1), (.6, -1, 8.8), SKIN, 120, 44)
    neck = S.rod((0, .05, 8.2), (0, -.05, 9.2), .46)
    head = S.join(S.ball(face_c, (r, r*.95, r)), S.ball((0, -.75, 9.75), (1, .72, .72)), S.ball((0, -1.66, 10.02), (.17, .16, .15)), neck, k=.22)
    S.sculpt(head, (-1.6, -2, 8.2), (1.6, 1.3, 11.8), SKIN, 600, 80)
    on = lambda x, z: S.touch(head, (x, -4, z), (0, 1, 0), 6)
    for s in sides2:
        eye = [on(s*(.55+.3*cos(t)), 10.32-.17*sin(t)) for t in np.linspace(0, pi, 7)]        # closed, asleep or thinking
        sweep([(x, y-.015, z) for x, y, z in eye], [.03, .05, .055, .055, .055, .05, .03], "gstoneD:carving", 5)
        for k in (0, 1):
            x, y, z = eye[(1, 0)[k]] if s > 0 else eye[(1, 0)[k]]
            sweep([(x, y-.02, z), (x+s*.13, y+.02, z-.09+.05*k)], [.035, .012], "gstoneD:carving", 4)
        brow = [on(s*(.3+.55*t), 10.82+.1*sin(pi*t)) for t in np.linspace(0, 1, 5)]
        sweep([(x, y+.01, z) for x, y, z in brow], [.03, .05, .055, .05, .03], "gangel:carving", 5)
    smile = [on(x, 9.66+.42*x*x) for x in np.linspace(-.32, .32, 7)]
    sweep([(x, y-.01, z) for x, y, z in smile], [.02, .04, .045, .045, .045, .04, .02], "gstoneD:carving", 5)
    # Hair: a cap with a parting, and thick locks that swing outwards at their ends
    cap = S.cut(S.ball((0, .1, 10.5), (1.62, 1.55, 1.56)), S.ball((0, -1.7, 9.7), (1.22, 1.5, 1.5)), k=.2)
    cap = S.cut(cap, S.path([(0, -1.6, 11.5), (0, -.6, 12.1), (0, .8, 12)], .07, .02), k=.12)
    waves = lambda p: cap(p)+.055*np.sin(np.arctan2(p[:, 0], np.abs(p[:, 2]-11.9)+.3)*9+p[:, 1]*1.6)
    S.sculpt(waves, (-1.8, -1.7, 8.8), (1.8, 1.8, 12.3), HAIR, 520, 90)
    for s in sides2:
        locks = [([(.12, -1.35, 11.55), (.85, -1.4, 11.2), (1.42, -.95, 10.4), (1.35, -.75, 9.6), (1.75, -.85, 9.05), (2.02, -.8, 9.3)], .34),
                 ([(.5, -.6, 11.95), (1.45, -.45, 11.2), (1.72, -.2, 10.2), (1.55, -.1, 9.3), (1.95, -.15, 8.75), (2.25, -.2, 9.05)], .42),
                 ([(.5, .5, 11.9), (1.5, .5, 11), (1.6, .6, 9.9), (1.4, .7, 9), (1.7, .75, 8.45), (2, .7, 8.7)], .44),
                 ([(.2, 1.1, 11.6), (.9, 1.35, 10.8), (.85, 1.4, 9.6), (.7, 1.35, 8.7), (.95, 1.45, 8.2)], .46)]
        for line, w in locks:
            line = [(s*x, y, z) for x, y, z in line]
            fine = curve(line, 4)
            S.sculpt(S.limb(fine, np.interp(np.linspace(0, 1, len(fine)), [0, .3, .75, 1], [w*.55, w, w*.92, w*.3]), 3, .22, .8), tuple(np.array(fine).min(0)-.6), tuple(np.array(fine).max(0)+.6), HAIR, 128, 56)


def statue():
    """She has read every contract. She is still smiling."""
    rnd.seed(12)
    hewn((0, 0, .7), (6.3, 5.5, 1.9), TOMB, 260, 100, 0, .14, 1, chips=7, cracks=0, seed=5)
    hewn((0, 0, 2.15), (5.3, 4.6, 1.3), TOMB, 230, 90, 0, .13, 1, chips=6, cracks=0, seed=6)
    hewn((0, 0, 3), (4.5, 3.9, .58), TOMBL, 160, 80, 0, .1, 1, chips=4, seed=7)
    with at((0, -.2, -1.06), scale=(1.24, 1.12, 1.15)):
        body()
    for s in sides2:
        with at((s*.3, 1, -.75), (0, 0, s*19), (s*.6, .9, 1.06)):
            wing()
    with plants():
        heather(-1.6, -3, 2, 15, 1.2), grass(-3.1, -1.4, 2.3, 9, .6), grass(3.1, -1.2, 2.3, 9, .6), grass(-2.6, 2.4, 1.8, 6, .5)
        rock(2.2, -2.8, .6, tris=80)
        fallen_leaves(((.4, -3.2), (1.3, -3.1), (-3, -2.7), (3.2, .3)), .45)


ALL = {"StoneAngelStatue": statue}

if __name__ == "__main__":
    kit.shade = shade
    kit.run({n: fit(f, n) for n, f in ALL.items()})
