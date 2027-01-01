"""The parrots, one of them in management, and the sloth on its break."""
from junglekit import *  # noqa: F403

R_, RD, YE, BL, GN, WH = "jpar:jplume", "jparD:jplume", "jparY:jplume", "jparB:jplume", "jparG:jplume", "jparW:jsmooth"
BEAK, EYE = "jbeak:jsmooth", "jeye:jsmooth"


def feather(p, way, up, L, W, m, n=2):
    """A flat long feather with a round tip, seen from both sides. 8 triangles."""
    p, way, up = Vector(p), Vector(way).normalized(), Vector(up).normalized()
    s = way.cross(up).normalized()
    c = [p, p + way * L * .62 - up * L * .03, p + way * L - up * L * .09]
    q = [((p - s * W * .25, p, c[1] + up * W * .1, c[1] - s * W * .5), up), ((p, p + s * W * .25, c[1] + s * W * .5, c[1] + up * W * .1), up), ((c[1] - s * W * .5, c[1] + up * W * .1, c[2]), up), ((c[1] + up * W * .1, c[1] + s * W * .5, c[2]), up)]
    skin(q, m, 30)
    skin([([v - up * .025 for v in f], -up) for f, _ in q], m, 30)


def birdhead(c, k=1., tilt=0., specs=False):
    """Head, white face, hooked beak, eyes. Looks to the front."""
    with at(c, (tilt, 0, 0), k):
        ico((0, 0, 0), (.4, .43, .41), R_, 2)
        for s in SIDES:
            with at((s * .2, -.24, .02), (0, 0, s * 44)):
                ico((0, 0, 0), (.2, .13, .22), WH, 1)
                ico((0, -.1, .05), (.085, .06, .09), EYE, 1)
                bulb((-.02, -.155, .09), .025, WH)
        sweep([(0, -.32, .12), (0, -.55, .1), (0, -.7, -.07), (0, -.68, -.3)], [.19, .17, .1, .015], "jbeakL:jsmooth", 7, angle=70)
        sweep([(0, -.3, -.14), (0, -.5, -.2), (0, -.56, -.26)], [.13, .09, .03], BEAK, 6, angle=70)


def foot(x, y, z, k=1., m=BEAK):
    bar((x, y, z), (x, y - .03 * k, .05 * k), .1 * k, m)
    for a in (-32, 0, 32, 180):
        d = dirv(a)
        sweep([(x, y, .06 * k), tuple(Vector((x, y, .07 * k)) + d * .15 * k), tuple(Vector((x, y, .02 * k)) + d * .27 * k)], [.05 * k, .045 * k, .012 * k], m, 4)


def parrot():
    """Sits. Its wings are parts of their own."""
    body = S.join(S.ball((0, -.1, 1.0), (.44, .44, .6), (28, 0, 0)), S.ball((0, .3, .68), (.3, .55, .3), (24, 0, 0)), S.ball((0, -.38, 1.38), (.33, .33, .34)), k=.3)
    S.sculpt(body, (-.6, -.9, .2), (.6, 1.0, 1.9), R_, 360, 56, tone=lambda m: RD if m[2] < .62 else R_)
    birdhead((0, -.5, 1.56), .84, 6)
    for i, (x, l, m, z) in enumerate(((0, 1.75, R_, .56), (-.13, 1.5, R_, .54), (.13, 1.5, R_, .54), (-.24, 1.2, BL, .52), (.24, 1.2, BL, .52), (0, 1.0, YE, .64))):
        feather((x * .6, .5, z), (x * .5, 1, -.24), (x * -.4, .24, 1), l, .28, m)
    for s in SIDES:
        foot(s * .2, -.1, .5)
    for i in range(3):
        feather((0, -.34, 1.78 + .01 * i), (0, .9, .5 - i * .25), (0, -.5, 1), .34, .14, R_)


def wing(s, k=1.):
    """Spread to the side, its origin in the shoulder: red, then yellow, then blue."""
    with at((0, 0, 0), (0, 0, 0), (s * k, k, k)):
        sweep([(0, 0, 0), (.5, -.16, .1), (1.0, -.12, .12), (1.45, .06, .08)], [.13, .13, .1, .04], R_, 6, angle=70)
        for i in range(6):                                    # long feathers that fan out
            a = 100 - i * 15
            x = .35 + i * .21
            feather((x, -.06, .05), (cos(rad(a)) * 1.0, sin(rad(a)), -.05), (0, 0, 1), 1.12 + .05 * i, .36, BL)
        for i in range(5):
            a = 100 - i * 15
            feather((.2 + i * .24, -.06, .1), (cos(rad(a)), sin(rad(a)), -.03), (0, 0, 1), .76, .36, YE)
        for i in range(5):
            a = 100 - i * 15
            feather((.14 + i * .25, -.08, .14), (cos(rad(a)), sin(rad(a)), -.02), (0, 0, 1), .46, .36, R_)


def tieparrot():
    """Stands upright like somebody with a meeting in five minutes."""
    body = S.join(S.ball((0, .05, 1.35), (.72, .64, .95), (10, 0, 0)), S.ball((0, -.1, 2.25), (.52, .5, .5)), S.ball((0, .5, .85), (.42, .6, .4), (35, 0, 0)), k=.4)
    S.sculpt(body, (-.95, -.9, .25), (.95, 1.3, 2.95), R_, 420, 60, tone=lambda m: "jparW:jplume" if m[1] < -.2 and m[2] < 2.1 and abs(m[0]) < .46 - (m[2] - 1.2) ** 2 * .3 else RD if m[2] < .7 else R_)
    birdhead((0, -.18, 2.78), 1.22, 4)
    for i in range(4):                                        # combed back
        feather((0, -.3 + .1 * i, 3.24 - .03 * i), (0, 1, .55 - .22 * i), (0, -.5, 1), .5, .2, R_ if i % 2 else YE)
    # collar and tie
    for s in SIDES:
        skin([(((0, -.6, 2.26), (s * .36, -.42, 2.42), (s * .34, -.5, 2.2), (s * .12, -.68, 2.04)), Vector((s * .2, -1, .2)))], WH, 30)
    T, TL = "jtie:jcloth", "jtieL:jcloth"
    skin([(((-.12, -.69, 2.2), (.12, -.69, 2.2), (.085, -.72, 2.03), (-.085, -.72, 2.03)), Vector((0, -1, .1)))], T)
    pts = [(.085, -.715, 2.03), (.13, -.72, 1.75), (.17, -.715, 1.5), (.2, -.7, 1.22), (0, -.68, .98)]
    for j, (p, q) in enumerate(zip(pts, pts[1:])):
        a = [Vector((-p[0], p[1], p[2])), Vector(p), Vector(q), Vector((-q[0], q[1], q[2]))]
        skin([(a, Vector((0, -1, 0)))], TL if j % 2 else T)
    for i, (x, l, m) in enumerate(((0, 1.5, R_), (-.16, 1.35, BL), (.16, 1.35, BL), (-.3, 1.1, R_), (.3, 1.1, R_))):
        feather((x * .7, .75, .72), (x * .5, 1, -.4), (x * -.3, .4, 1), l, .34, m)
    for s in SIDES:
        foot(s * .32, -.1, .6, 1.6)


def tiewing(s):
    """Folded at the side, its origin in the shoulder."""
    with at((0, 0, 0), (0, 0, 0), (s, 1, 1)):
        with at((.02, 0, -.08), (16, 7, 0)):
            ico((.0, 0, -.32), (.13, .42, .56), R_, 1)
            for i, (y, l, m) in enumerate(((-.2, 1.25, BL), (.02, 1.5, BL), (.24, 1.45, BL))):
                feather((.12 - .02 * i, y, -.35), (-.08, .22, -1), (1, 0, 0), l, .38, m)
            for y, l in ((-.18, .85), (.06, .95), (.26, .85)):
                feather((.18, y, -.3), (-.06, .16, -1), (1, 0, 0), l, .36, YE)


FUR, FURL, FURD, FURM = "jfur:jfurry", "jfurL:jfurry", "jfurD:jfurry", "jfurM:jfurry"


def breaksloth():
    """Sits on a crate with a mug. The arm that hands something over is a part of its own."""
    with at((.1, .55, 0), (0, 0, 6)):
        box((0, 0, .6), (2.3, 1.7, 1.15), "jwd:jplank", .05, seg=1)
        for z in (.16, 1.06):
            plank((0, 0, z), (2.42, 1.82, .22), "jwdL:jlog", 0)
        for s in SIDES:
            plank((s * 1.0, -.88, .6), (.24, .08, 1.0), "jwdL:jlog", 0)
    head_c = Vector((0, -.15, 3.12))
    body = S.join(S.ball((0, .35, 1.95), (.95, .78, 1.0)), S.ball((0, .1, 2.45), (.68, .6, .55)), k=.4)
    legs = [S.path([(s * .5, .1, 1.45), (s * .72, -.85, 1.3), (s * .78, -1.05, .45), (s * .8, -1.4, .2)], [.42, .36, .28, .24], .25) for s in SIDES]
    arm = S.path([(.72, .1, 2.45), (1.1, -.35, 1.85), (.55, -.92, 1.95)], [.32, .27, .24], .25)
    head = S.join(S.ball(tuple(head_c), (.84, .68, .68)), S.ball((0, -.72, 2.98), (.42, .26, .28)), k=.3)
    shape = S.join(S.join(body, *legs, arm, k=.12), head, k=.12)
    disc_ = S.ball((0, -.62, 3.14), (.68, .5, .5))
    masks = S.join(*(S.ball((s * .42, -.68, 3.1 - .05), (.3, .4, .15), (0, s * 24, 0)) for s in SIDES), k=.02)
    line, line2 = (lambda p: -disc_(p)), (lambda p: -masks(p))
    one_ = lambda f, m: f(np.array([m], np.float32))[0] > 0
    S.sculpt(shape, (-1.5, -1.8, .0), (1.6, 1.3, 3.95), FUR, 760, 80, tone=lambda m: (FURD if one_(line2, m) and m[1] < -.5 else FURL if one_(line, m) and m[1] < -.4 else FURM if m[2] < 2.9 and m[1] > .1 else FUR), lines=(line, line2))
    ico((0, -.99, 3.06), (.15, .1, .1), "jnose:jsmooth", 1)
    for s in SIDES:                                           # eyes that are nearly closed, and a smile
        c = Vector((s * .38, -.86, 3.14))
        sweep([c + Vector((s * .14 * k, .05 * abs(k) + .03 * k, -.05 + .05 * k * k - .03 * k)) for k in (-1, 0, 1)], [.012, .032, .012], "jeye:jsmooth", 4)
        for i in range(3):
            sweep([(s * .8 + (i - 1) * .13, -1.5, .25), (s * .8 + (i - 1) * .15, -1.72, .2), (s * .8 + (i - 1) * .15, -1.82, .06)], [.07, .06, .015], "jtooth:jsmooth", 4)
    sweep([(-.28, -.9, 2.86), (-.12, -.98, 2.79), (.12, -.98, 2.79), (.28, -.9, 2.86)], [.01, .025, .025, .01], "jeye:jsmooth", 4)
    for i in range(5):                                        # hair that falls to both sides
        a = (i - 2) * 30
        leaf((sin(rad(a)) * .2, -.12, 3.78), a * 1.6 + 180 * (abs(i - 2) < 1), 10, .55, .3, FUR, 90, 2, .25, .4)
    lathe([(.18, 0), (.22, .04), (.23, .5), (.19, .51), (.17, .42), (0, .4)], ["jmint:ceramic"] * 4 + ["jcof:jsmooth"], (.4, -1.16, 1.78), n=9, angle=50)
    torus((.66, -1.2, 2.03), .12, .035, "jmint:ceramic", (90, 0, 0), n=6, k=3)
    for i in range(3):
        sweep([(.68, -1.08, 1.92 + i * .1), (.45, -1.42, 1.9 + i * .1), (.24, -1.33, 1.9 + i * .1)], [.055, .05, .015], "jtooth:jsmooth", 4)
    # a badge on a band
    sweep([(-.42, -.28, 2.62), (-.16, -.52, 2.35), (0, -.56, 2.16), (.16, -.52, 2.35), (.42, -.28, 2.62)], .035, "jparB:jcloth", 3)
    plank((0, -.58, 2.0), (.34, .05, .42), "jparW:jsmooth", 0, (-8, 0, 0))
    plank((-.05, -.615, 2.04), (.14, .03, .16), "jfurD:jsmooth", 0, (-8, 0, 0))
    plank((0, -.6, 1.87), (.24, .03, .05), "jparB:jsmooth", 0, (-8, 0, 0))


def breakslotharm():
    """Stretched out to the front, its palm up. The origin is the shoulder."""
    arm = S.path([(0, .1, 0), (-.18, -.75, -.3), (-.12, -1.55, -.18), (-.1, -1.85, -.16)], [.33, .28, .24, .24], .25)
    S.sculpt(arm, (-.65, -2.3, -.75), (.5, .5, .5), FUR, 210, 44)
    ico((-.1, -1.95, -.06), (.2, .24, .12), "jfurL:jsmooth", 1)
    for i in range(3):
        x = -.1 + (i - 1) * .15
        sweep([(x, -2.0, -.14), (x * 1.1, -2.3, -.14), (x * 1.1, -2.46, .04)], [.075, .065, .015], "jtooth:jsmooth", 4)


MODELS = {"Parrot": parrot, "ParrotWingL": lambda: wing(1), "ParrotWingR": lambda: wing(-1), "TieParrot": tieparrot, "TieParrotWingL": lambda: tiewing(1), "TieParrotWingR": lambda: tiewing(-1),
          "BreakSloth": breaksloth, "BreakSlothArm": breakslotharm}
