"""What hangs on the walls of the yard and the lever of the searchlight."""
from prisonkit import *  # noqa: F403
from prtower import horn


def arch(half, spring, top, z0, n=14):
    """An outline with straight sides and a round head, anticlockwise from the bottom right."""
    pts = [(half, z0), (half, (z0 + spring) / 2)]
    pts += [(half * cos(rad(180 * i / n)), spring + (top - spring) * sin(rad(180 * i / n))) for i in range(n + 1)]
    pts += [(-half, (z0 + spring) / 2), (-half, z0)]
    return pts


def barwindow():
    """14 x 2 x 12. The game puts a warm morning plate 0.6 behind the pivot."""
    frame_xz(arch(7, 7.0, 12, 0), arch(5.55, 6.7, 10.75, 1.25), 1.35, STONE, .5, .16)
    frame_xz(arch(5.75, 6.75, 10.92, 1.05), arch(5.4, 6.65, 10.6, 1.4), .45, STONED, -.55, .08)
    box((0, -.45, .65), (13.6, 1.1, .75), STONEL, .18)
    for x in (-3.3, -1.1, 1.1, 3.3):
        k = 6.7 + 4.05 * (1 - (x / 5.55) ** 2) ** .5
        pill((x, -.15, 1.2), (x, -.15, k + .1), .24, DARK, 8)
    pill((0, -.16, 1.2), (0, -.16, 10.8), .24, DARK, 8)
    for z in (3.9, 6.8):
        box((0, -.2, z), (11.3, .34, .38), DARK, .09, seg=1)
    for x, z, r, m in ((-4.4, 2.0, 1.25, "pleaf:leaf"), (-2.6, 1.6, 1.0, "pleafD:leaf"), (-1.0, 1.5, .8, "pleaf:leaf"), (4.4, 2.3, 1.35, "pleaf:leaf")):
        ico((x, .28, z), (r, .2, r), m, 2, bump=.18, seed=int(x * 3 + 20))
    # joints between the stones of the frame
    for s in (-1, 1):
        for z in (2.6, 4.9, 7.0):
            box((s * 6.28, -.86, z), (1.38, .06, .12), STONED, 0)
    for i in (1, 2, 3, 5, 6, 7):
        a = rad(22.5 * i)
        p, q = (5.6 * cos(a), 6.75 + 4.08 * sin(a)), (6.95 * cos(a), 7.0 + 4.95 * sin(a))
        bar((p[0], -.86, p[1]), (q[0], -.86, q[1]), .12, STONED)


def hornlamp():
    """3 x 3 x 4: a grey plate on the wall, the red light and the horn beside it."""
    box((0, 0, .5), (3.1, 2.4, 1.0), STONED, .28)
    for x in (-1.15, 1.15):
        cyl((x, -1.2, .5), .2, .14, STONEL, UPRIGHT, 0, 8)
    box((0, 1.3, 1.1), (2.4, .35, 2.2), DARKD, .1, seg=1)
    lathe([(0, 0), (1.05, 0), (1.05, .95), (.92, 1.15), (0, 1.15)], DARKD, (-.5, 0, 1.0), n=14)
    torus((-.5, 0, 2.18), .93, .12, DARK, n=14, k=3)
    lathe([(.9, 0), (.92, .45), (.84, .9), (.63, 1.22), (.33, 1.42), (0, 1.5)], "g_red", (-.5, 0, 2.18), n=16, angle=75)
    box((.95, .1, 1.3), (.6, .6, .7), DARK, .12, seg=1)
    with at((1.05, -.05, 1.05), (0, 0, -30), .68):
        horn((0, 0, 0), 0, 1.0, 8)


def towerlever():
    """3 x 2 x 6: a lever plate on a short post, since it stands free in the yard."""
    box((0, .2, .22), (2.4, 1.6, .44), DARKD, .12, seg=1)
    box((0, .3, 1.6), (1.1, .8, 2.6), DARK, .2, seg=1)
    box((0, .3, 2.6), (1.5, 1.05, .35), DARKD, .1, seg=1)
    box((0, .3, 4.3), (3.0, .8, 3.4), STONED, .28, seg=1)
    box((0, -.14, 4.3), (2.4, .14, 2.8), STONE, .06, seg=1)
    for x in (-1.0, 1.0):
        for z in (3.15, 5.45):
            cyl((x, -.25, z), .24, .14, STONEL, UPRIGHT, 0, 8)
    box((-.1, -.24, 4.15), (1.2, .12, 2.1), BLACK, .05, seg=1)
    cyl((-.3, -.5, 3.6), .48, .55, DARKD, (0, 90, 0), .08, 8)
    sweep([(-.3, -.6, 3.6), (.62, -.8, 5.35)], [.26, .36], YELLOW, k=8)
    ico((.74, -.82, 5.6), .68, RED, 2)


YARD = {"BarWindow": barwindow, "HornLamp": hornlamp, "TowerLever": towerlever}
