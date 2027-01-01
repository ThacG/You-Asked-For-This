"""What is stone, sand and ice in the zoo: elephants, cave, mound, ice rock and the walls around the enclosures."""
from zookit import *  # noqa: F403

EL, ELD, ELL, ELM = "zel:zcarve", "zelD:zcarve", "zelL:zcarve", "zelM:zcarve"


def elephant():
    """Sits on its plinth, laughs and holds its trunk up. Carved out of one stone, a little moss on it."""
    for w, d, z, h, m in ((9.0, 8.0, 0, .75, ZSD), (8.5, 7.5, .7, .7, ZSC), (7.6, 6.7, 1.35, .7, ZS)):
        c = 1.3
        pts = [(-w / 2 + c, -d / 2), (w / 2 - c, -d / 2), (w / 2, -d / 2 + c), (w / 2, d / 2 - c), (w / 2 - c, d / 2), (-w / 2 + c, d / 2), (-w / 2, d / 2 - c), (-w / 2, -d / 2 + c)]
        plate(pts, h, m, (0, 0, z), b=.13, seg=1)
    fringe((-3.0, -3.75, 1.42), (.4, -3.75, 1.42), .6, .5, ZM, 5, out=(0, -1, 0))
    fringe((1.6, -3.35, 2.06), (3.0, -3.35, 2.06), .5, .6, ZML, 3, out=(0, -1, 0))
    fringe((4.5, -1.5, .78), (4.5, 2.4, .78), .4, .5, ZM, 4, out=(1, 0, 0))
    fringe((-4.25, 1.9, 1.42), (-4.25, -1.2, 1.42), .4, .5, ZML, 4, out=(-1, 0, 0))
    with at((0, .15, 0)):
        elephant_()


def elephant_():
    torso = S.join(S.ball((0, 1.1, 4.7), (2.35, 2.1, 2.9)), S.ball((0, .9, 3.6), (2.5, 2.2, 1.9)), k=.8)
    hind = [S.join(S.ball((s * 2.15, .5, 3.35), (1.3, 1.75, 1.45)), S.ball((s * 2.35, -1.75, 2.65), (.92, 1.15, .72)), k=.5) for s in SIDES]
    fore = [S.join(S.rod((s * 1.25, -.3, 6.0), (s * 1.05, -1.75, 2.7), 1.05, .82), S.ball((s * 1.05, -1.95, 2.5), (.92, .95, .6)), k=.3) for s in SIDES]
    head = S.join(S.ball((0, -1.0, 8.2), (1.85, 1.75, 1.75)), *(S.ball((s * .75, -.9, 9.35), (.95, 1.0, .75)) for s in SIDES), *(S.ball((s * 1.15, -2.0, 7.55), (.8, .75, .75)) for s in SIDES), k=.55)
    trunk = S.path([(0, -2.1, 8.35), (0, -3.0, 8.5), (0, -3.5, 9.15), (0, -3.55, 10.0), (0, -3.25, 10.85), (0, -2.95, 11.6), (0, -3.05, 12.2), (0, -3.6, 12.42)], [1.1, .95, .86, .78, .7, .62, .56, .52], .5)
    jaw = S.join(S.ball((0, -2.15, 6.4), (1.0, 1.0, .5)), S.ball((0, -2.85, 6.4), (.66, .55, .34)), k=.3)
    ears = [S.join(S.ball((s * 2.85, -.25, 8.5), (1.35, .3, 1.55), (0, s * 14, s * 24)), S.ball((s * 2.65, -.35, 7.3), (.95, .28, 1.1), (0, s * -18, s * 24)), k=.5) for s in SIDES]
    dish = [S.ball((s * 2.95, -1.2, 8.25), (1.05, .85, 1.35), (0, s * 10, s * 24)) for s in SIDES]
    tail = S.path([(0, 3.0, 3.6), (.5, 3.35, 2.8), (1.3, 3.2, 2.4)], [.35, .26, .3], .2)
    mouth = S.join(S.ball((0, -2.6, 7.12), (1.0, .85, .5)), S.ball((0, -3.2, 7.05), (.7, .6, .42)), k=.2)
    shape = S.join(S.join(torso, *hind, k=.35), *fore, k=.3)
    shape = S.join(S.join(shape, head, k=.7), S.cut(S.join(*ears, k=.1), *dish, k=.3), k=.25)
    shape = S.cut(S.join(shape, trunk, jaw, tail, k=.3), mouth, k=.15)
    rings = lambda p: .0 * (trunk(p) < .2) * np.clip((p[:, 2] - 9) / .6, 0, 1)
    cloth = lambda p: np.minimum(np.minimum(p[:, 1] - .7 + .12 * np.cos(p[:, 2] * 5), 7.0 - p[:, 2]), p[:, 2] - 3.9 - .5 * np.abs(np.sin(p[:, 0] * 1.3)) - .25 * np.abs(p[:, 0]))      # the carved blanket
    edge = lambda p: np.minimum(cloth(p), .36 - cloth(p))
    carved = lambda p: shape(p) + rings(p) - .09 * np.clip(cloth(p) / .1 + .5, 0, 1) - .08 * np.clip(edge(p) / .08 + .5, 0, 1)
    moss = up_moss(shape, .93, .22, 1.7, 4, lambda p: -.9 * (p[:, 2] > 10.2) - .9 * (p[:, 1] < -1.6) * (p[:, 2] > 5))
    def tone(m):
        if one(mouth, m) < .03:
            return ELM
        if one(moss, m) > 0:
            return ZM
        if one(edge, m) > 0:
            return ELL
        return ELD if one(cloth, m) > 0 else EL
    S.sculpt(carved, (-4.6, -4.5, 1.9), (4.6, 3.8, 13.1), EL, 2420, 150, tone=tone, lines=(cloth, lambda p: cloth(p) - .36), keep=lambda m: m[2] > 2.02)
    for s in SIDES:
        tusk_ = [(s * 1.0, -2.2, 7.65), (s * 1.2, -3.05, 7.45), (s * 1.25, -3.75, 7.8)]
        sweep(tusk_, [.3, .25, .08], ELL, 6, angle=75)
        sweep([(s * .95, -2.55, 8.72), (s * 1.28, -2.47, 9.08), (s * 1.68, -2.05, 8.68)], [.05, .14, .05], ELM, 4, angle=75)       # eyes shut with laughter
        for k in range(3):
            ico((s * 1.05 + (k - 1) * .48, -2.7 + .1 * abs(k - 1), 2.32), (.26, .12, .26), ELL, 1)
            ico((s * 2.4 + (k - 1) * .48, -2.72 + .12 * abs(k - 1), 2.36), (.26, .12, .26), ELL, 1)


MODELS = {"StoneElephant": elephant}
