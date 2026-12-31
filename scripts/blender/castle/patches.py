"""Painted pieces of the sheet that many faces share: masonry, flagstones, boards, rugs, banners, leaded windows.

A room as large as the hall of the keep gets four pixels for a stud when every wall has its own place on the sheet. Here one piece of wall
of 12 x 16 studs is painted sharply once, and every wall repeats it. A patch is given to a face as "kstone:p_wall" together with the
corners it shows, see sharp() in stonework.py. install() teaches the baker about it: the patches keep their pixels, everything else shares
what is left. The game shows only the colour, so light and shadow of the joints and folds are painted into it as well.
"""
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
OUT = HERE.parents[2] / "assets/.local/CapsuleRun/Keep"
# name: pixels across and up, studs across and up of one repeat (None: the whole picture belongs on one thing)
# Twelve dressed stones in p_stones, four across and three up, and which of them a colour of stone may use. Three beams in p_beam.
STONE = {"kstone": (0, 1, 2, 3), "kstoneB": (4, 5), "kstoneC": (6, 7), "kstoneW": (8,), "kstoneS": (9,), "kstoneG": (10, 11), "kmortar": (9,)}
BEAM = {"kwood": 0, "kwoodD": 1, "kwoodL": 2}
SHEET = {
    "p_wall": (576, 768, 12, 16), "p_flag": (480, 480, 12, 12), "p_board": (480, 320, 12, 8), "p_runner": (256, 224, 8, 7), "p_mortar": (64, 64, None, None),
    "p_rugred": (512, 456, None, None), "p_rugblue": (512, 456, None, None), "p_banner": (192, 576, None, None), "p_pane": (160, 304, None, None),
    "p_reveal": (64, 96, None, None), "p_map": (320, 176, None, None), "p_weave": (288, 288, None, None),
    "p_stones": (768, 288, None, None), "p_beam": (640, 144, None, None), "p_step": (256, 72, None, None), "p_coins": (176, 176, None, None),
}


def add():
    """The patches are finishes, so the checks of the kit know them. Their photo is never seen."""
    import looks
    for name in SHEET:
        looks.FINISH.setdefault(name, looks.FINISH["stone"])


# How they are painted ------------------------------------------------------------------------------------------------
def _tools():
    import cv2
    import surface
    return cv2, surface


def rgb(code):
    return np.array(list(bytes.fromhex(code)), np.float32)


def grid(w, h):
    """Middles of the pixels, 0 to 1 across and up. The first row is the top of the picture."""
    x, y = np.meshgrid((np.arange(w) + .5) / w, 1 - (np.arange(h) + .5) / h)
    return x.astype("f"), y.astype("f")


def soft(edge, width=.02):
    return np.clip(edge / width + .5, 0, 1)


def smooth(w, h, step, seed):
    """Clouds that repeat at the edges, about -1 to 1."""
    cv2, _ = _tools()
    rng = np.random.default_rng(seed)
    a = rng.normal(size=(h, w)).astype("f")
    a = cv2.GaussianBlur(np.tile(a, (3, 3)), (0, 0), step)[h:2 * h, w:2 * w]
    return a / a.std() * .5


def detail(name, w, h, size, seed=0):
    """Grain of a photo: colour detail, and which way it leans."""
    _, surface = _tools()
    _, tile = surface.photo(name, size)
    k = np.roll(np.tile(tile, (h // size + 2, w // size + 2, 1)), (seed * 37 % size, seed * 53 % size), (0, 1))[:h, :w]
    return k


def masonry(w, h, studs, rows, wide, colours, seed, joint=.09, light=1.):
    """Dressed stones in courses, each with its own cut, colour and wear, and shaded joints between them."""
    cv2, surface = _tools()
    rng = np.random.default_rng(seed)
    px, (sw, sh) = w / studs[0], studs
    x, y = np.meshgrid((np.arange(w) + .5) / px, (np.arange(h) + .5) / px)       # y runs down here
    wobble = smooth(w, h, px * .22, seed + 1) * .035 + smooth(w, h, px * .06, seed + 2) * .016
    size = (w // 32) * 32
    rock = detail("rock_face_03", w, h, min(768, size), seed)
    far = np.full((h, w), -1., "f")                          # distance to the nearest edge of its stone, inside is positive
    base = np.zeros((h, w, 3), "f")
    lean = np.zeros((h, w, 2), "f")
    high = sh / rows
    for r in range(rows):
        cuts, at = [], rng.uniform(0, wide)
        first = at
        while at < first + sw - wide * .6:
            cuts.append(at)
            at += wide * rng.uniform(.62, 1.4)
        for a, b in zip(cuts, cuts[1:] + [first + sw]):
            mid, half = (a + b) / 2, (b - a) / 2
            dx = (x - mid + sw / 2) % sw - sw / 2
            dy = y - (r + .5) * high
            corner = .16
            qx, qy = np.abs(dx) - half + corner, np.abs(dy) - high / 2 + corner
            d = corner - np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) - np.minimum(np.maximum(qx, qy), 0) - joint / 2 + wobble
            here = d > far
            far[here] = d[here]
            c = rgb(colours[rng.integers(len(colours))]) * rng.uniform(.88, 1.1)
            base[here] = c
            edge = np.dstack((np.where(qx > qy, np.sign(dx), 0), np.where(qy >= qx, np.sign(dy), 0)))
            lean[here] = edge[here]
    stone = np.clip(far / .03, 0, 1)
    rim = np.clip(1 - far / .13, 0, 1) * stone                # the bevel around every stone
    colour = base * (1 + smooth(w, h, px * .7, seed + 3) * .07)[:, :, None]
    colour += rock[:, :, :3].mean(2, keepdims=True) * 9.5 + rock[:, :, :3] * 1.6
    colour += rock[:, :, 6:7] * 8
    lit = -lean[:, :, 1] * .30 - lean[:, :, 0] * .12          # light from above and a little from the left
    colour *= 1 + (rim * lit * light)[:, :, None]
    chips = np.clip((smooth(w, h, px * .075, seed + 5) - .75) * 3, 0, 1) * np.clip(1 - far / .5, 0, 1) * stone
    colour *= 1 - .24 * chips[:, :, None]
    mortar = rgb("4C463F") * (1 + rock[:, :, :3].mean(2, keepdims=True) * .09)
    under = np.clip(-lean[:, :, 1], 0, 1)
    mortar = mortar * (.82 + .25 * under)[:, :, None]
    colour = mortar + (colour - mortar) * stone[:, :, None]
    normal = np.dstack((lean[:, :, 0] * rim * .5 + rock[:, :, 3] * .35, -lean[:, :, 1] * rim * .5 + rock[:, :, 4] * .35))
    return colour, normal, .72 + .16 * rock[:, :, 5] - .05 * stone, None


def p_wall(w, h):
    return masonry(w, h, (12, 16), 8, 2.9, ["958C7F", "8B8377", "A2988A", "80796E", "9C8D78", "8E8B80"], 11)


def p_stones(w, h):
    """The stones of the outside, one by one. Their edges slant away, so the rim of each picture lies on the slant."""
    out, lean, rough = np.zeros((h, w, 3), "f"), np.zeros((h, w, 2), "f"), np.zeros((h, w), "f")
    pw, ph = w // 4, h // 3
    for i, code in enumerate(("A8A092", "A29A8C", "ADA597", "9F988B", "978F83", "918A7F", "BBB2A1", "B5AC9B", "B5A183", "847C72", "939573", "8C8F78")):
        x, y = grid(pw, ph)
        sx, sy = x * 7.2, y * 3.3
        edge = np.minimum(np.minimum(sx, 7.2 - sx), np.minimum(sy, 3.3 - sy)) + smooth(pw, ph, 5, i + 40) * .05 + smooth(pw, ph, 1.6, i + 60) * .02
        rock = detail("rock_face_03", pw, ph, 224, i * 3 + 1)
        c = rgb(code) * (1 + smooth(pw, ph, 18, i + 80) * .10 + smooth(pw, ph, 5, i + 90) * .05)[:, :, None]
        c += rock[:, :, :3].mean(2, keepdims=True) * 8 + rock[:, :, :3] * 1.6 + rock[:, :, 6:7] * 7
        rim = np.clip(1 - edge / .3, 0, 1)
        c *= (1 + rim * (np.where(sy > 3.3 - .34, .13, 0) - np.where(sy < .34, .20, 0) - np.where((sx < .34) | (sx > 6.86), .07, 0)))[:, :, None]
        worn = np.clip(1 - np.abs(edge - .33) / .07, 0, 1) * np.clip(smooth(pw, ph, 7, i + 20) * 1.5 + .5, 0, 1)
        c += (rgb("E4DAC4") - c) * (worn * .24)[:, :, None]
        pits = np.clip((smooth(pw, ph, 1.7, i + 5) - .95) * 4, 0, 1)
        c *= (1 - .3 * pits)[:, :, None]
        crack = np.abs(smooth(pw, ph, 13, i + 7) - .15) + np.clip(.35 - smooth(pw, ph, 22, i + 8) * 2, 0, 9)
        c *= (1 - .34 * np.clip(1 - crack / .028, 0, 1))[:, :, None]
        c *= (1 - .55 * np.clip(1 - edge / .07, 0, 1))[:, :, None]
        if i > 9:                                             # damp ones carry moss along their foot
            moss = np.clip((1.25 + smooth(pw, ph, 6, i) * .9 - sy) * 2, 0, 1)
            c += (rgb("6F8038") * (1 + smooth(pw, ph, 1.2, i + 1) * .22)[:, :, None] - c) * (moss * .72)[:, :, None]
        a, b = i // 4 * ph, i % 4 * pw                        # number 0 lies at the foot on the left
        a = h - a - ph
        out[a:a + ph, b:b + pw], lean[a:a + ph, b:b + pw], rough[a:a + ph, b:b + pw] = c, rock[:, :, 3:5] * .4, .78 + .12 * rock[:, :, 5]
    return out, lean, rough, None


def p_beam(w, h):
    """Hewn beams: long grain, a few splits and light edges."""
    out, high = np.zeros((h, w, 3), "f"), h // 3
    for i, code in enumerate(("8F5C33", "5E3A22", "B57C45")):
        x, y = grid(w, high)
        grain = np.transpose(detail("rough_wood", high, w, 320, i * 7 + 2), (1, 0, 2))
        streak = smooth(high, w, 1, i + 3).T
        cv2, _ = _tools()
        streak = cv2.blur(streak, (61, 1), borderType=cv2.BORDER_REFLECT) * 5
        c = rgb(code) * (1 + streak * .14 + smooth(w, high, 30, i) * .06)[:, :, None] + grain[:, :, :3].mean(2, keepdims=True) * 9
        split = np.abs(y - .5 - .22 * np.sin(x * 9 + i) - smooth(w, high, 26, i + 9) * .09)
        c *= (1 - .5 * np.clip(1 - split / .03, 0, 1) * np.clip(np.sin(x * 23 + i * 2) * 3, 0, 1))[:, :, None]
        side = np.minimum(y, 1 - y)
        c += (rgb("E0B27C") - c) * (.30 * np.clip(1 - np.abs(side - .07) / .05, 0, 1) * np.clip(.6 + smooth(w, high, 9, i + 2), 0, 1))[:, :, None]
        c *= (1 - .3 * np.clip(1 - side / .035, 0, 1))[:, :, None]
        out[h - (i + 1) * high:h - i * high] = c
    return out, np.zeros((h, w, 2), "f"), np.full((h, w), .75, "f"), None


def p_step(w, h):
    """The top of a step. Its front edge, at the foot of the picture, is pale from many feet."""
    x, y = grid(w, h)
    rock = detail("rock_face_03", w, h, 224, 6)
    c = rgb("9C9486") * (1 + smooth(w, h, 14, 2) * .08)[:, :, None] + rock[:, :, :3].mean(2, keepdims=True) * 8
    edge = y + smooth(w, h, 7, 4) * .05
    c += (rgb("E6DDC8") - c) * (.85 * np.clip((.27 - edge) / .07, 0, 1))[:, :, None]
    c *= (1 - .3 * np.clip((y - .82) / .18, 0, 1) - .25 * soft(.03 - np.abs(edge - .3), .03))[:, :, None]
    return c, rock[:, :, 3:5] * .3, np.full((h, w), .8, "f"), None


def p_coins(w, h):
    """A heap of coins from above, one over the other."""
    rng = np.random.default_rng(12)
    y, x = np.mgrid[0:h, 0:w].astype("f")
    c = np.zeros((h, w, 3), "f") + rgb("7A4E12")
    for i in range(620):
        px, py, r, flat, turn = rng.uniform(0, w), rng.uniform(0, h), rng.uniform(8, 10.5), rng.uniform(.62, 1), rng.uniform(0, 3.2)
        dx, dy = x - px, y - py
        d = np.hypot(dx * np.cos(turn) + dy * np.sin(turn), (dy * np.cos(turn) - dx * np.sin(turn)) / flat) / r
        c *= (1 - .45 * np.clip((1.28 - d) / .28, 0, 1) * (d > 1))[:, :, None]       # its shadow on those below
        tone = rgb("E9AE2C") * rng.uniform(.84, 1.12)
        light = 1 + .16 * (-dx - dy) / r / 1.4
        face = tone * np.where(np.abs(d - .8) < .1, .74, np.where(d > .88, 1.14, 1))[:, :, None] * light[:, :, None]
        face = face * np.where(d < .3, 1.12, 1)[:, :, None]
        c += (face - c) * np.clip((1 - d) * r, 0, 1)[:, :, None]
    return c, np.zeros((h, w, 2), "f"), np.full((h, w), .35, "f"), None


def p_flag(w, h):
    return masonry(w, h, (12, 12), 4, 3.1, ["8A8276", "7D766C", "938A7C", "767067"], 23, joint=.1, light=.6)


def p_mortar(w, h):
    c = np.full((h, w, 3), rgb("5A544C"), "f")
    return c * (1 + smooth(w, h, 3, 5) * .1)[:, :, None], np.zeros((h, w, 2), "f"), np.full((h, w), .9, "f"), None


def p_board(w, h):
    """Six broad boards with staggered ends, nails and a worn middle."""
    rng = np.random.default_rng(7)
    px = w / 12
    x, y = np.meshgrid((np.arange(w) + .5) / px, (np.arange(h) + .5) / px)
    colour, normal = np.zeros((h, w, 3), "f"), np.zeros((h, w, 2), "f")
    n, wide = 6, 8 / 6
    for i in range(n):
        row = (y // wide).astype(int) == i
        grain = np.transpose(detail("rough_wood", h, w, 192, i * 5 + 1), (1, 0, 2))
        ends = (rng.uniform(0, 5) + np.array([0, 6 * rng.uniform(.85, 1.15)])) % 12
        dy = np.minimum(y % wide, wide - y % wide)
        dx = np.min([np.abs((x - e + 6) % 12 - 6) for e in ends], axis=0)
        gap = np.minimum(dy, dx)
        part = ((x - ends.min()) % 12 < np.ptp(ends))
        tone = np.where(part, rng.uniform(.86, 1.12), rng.uniform(.86, 1.12))
        c = rgb("835636")[None, None] * tone[:, :, None] + grain[:, :, :3].mean(2, keepdims=True) * 13
        c *= (1 - .75 * np.clip(1 - gap / .055, 0, 1) - .13 * np.clip(1 - gap / .17, 0, 1))[:, :, None]
        c *= (1 + .14 * np.clip(1 - np.abs(y % wide - .12) / .06, 0, 1))[:, :, None]
        nail = np.hypot(dx - .24, np.abs(y % wide - wide / 2) - .36)
        c = c * (1 - .7 * soft(.065 - nail, .03))[:, :, None]
        colour[row] = c[row]
        normal[:, :, 1][row] = (np.where(y % wide < wide / 2, 1, -1) * np.clip(1 - dy / .1, 0, 1) * .4)[row]
    return colour, normal, np.full((h, w), .68, "f"), None


def weave(colour, sx, sy, threads=.11, seed=3):
    """Warp and weft over a painted pattern. sx and sy are the studs of every pixel."""
    h, w = sx.shape
    over = np.sin(sx / threads * np.pi * 2) * np.sin(sy / threads * np.pi * 2)
    colour = colour * (1 + over * .10)[:, :, None]
    return colour * (1 + smooth(w, h, 1.1, seed) * .09 + smooth(w, h, 24, seed + 1) * .06)[:, :, None]


def diamond(x, y, w, h):
    return 1 - np.abs(x) / w - np.abs(y) / h


def put(colour, mask, code):
    colour += (rgb(code) - colour) * np.clip(mask, 0, 1)[:, :, None]


def rug(w, h, field, dark, second):
    """A knotted rug, 18 studs across: fringe, two borders, a field of small diamonds and a medallion with a star."""
    x, y = grid(w, h)
    sw, sh = 18., 18. * h / w
    sx, sy = (x - .5) * sw, (y - .5) * sh
    ex, ey = sw / 2 - np.abs(sx), sh / 2 - np.abs(sy)         # how far it is to the edges
    edge = np.minimum(ex - .55, ey)
    c = np.zeros((h, w, 3), "f") + rgb(field)
    put(c, soft(diamond((sx + 1.1) % 2.2 - 1.1, (sy + 1.1) % 2.2 - 1.1, .55, .55), .12), dark)
    put(c, soft(diamond((sx + 1.1) % 2.2 - 1.1, (sy + 1.1) % 2.2 - 1.1, .22, .22), .2), "E4B65A")
    m = diamond(sx, sy, 6.2, 5.2)                             # the medallion
    for at, code in ((0, "E4B65A"), (.05, dark), (.2, second), (.24, "E4B65A"), (.29, field)):
        put(c, soft(m - at, .02), code)
    r, a = np.hypot(sx, sy), np.arctan2(sy, sx)
    put(c, soft(1.9 * (.62 + .38 * np.cos(a * 8)) - r, .1), "EBD9AE")
    put(c, soft(.62 - r, .08), dark)
    for sgx in (-1, 1):                                       # a quarter flower in every corner
        for sgy in (-1, 1):
            k = np.hypot(sx - sgx * (sw / 2 - 2.6), sy - sgy * (sh / 2 - 2))
            put(c, soft(2.6 - k, .08), dark), put(c, soft(2.35 - k, .08), second), put(c, soft(1.2 - k, .08), "E4B65A"), put(c, soft(.8 - k, .08), field)
    put(c, soft(1.9 - edge, .06), "E4B65A"), put(c, soft(1.75 - edge, .06), dark)
    along = np.where(ex - .55 < ey, sy, sx)
    band = np.abs(edge - 1.05)
    clear = np.clip((np.abs(ex - .55 - ey) - .5) * 9, 0, 1)    # no half diamonds where two sides meet
    put(c, soft(1 - np.abs((along + .6) % 1.2 - .6) / .42 - band / .42, .15) * clear, "EBD9AE")
    put(c, soft(1 - np.abs(along % 1.2 - .6) / .2 - band / .2, .2) * clear, field)
    put(c, soft(.42 - edge, .05), "E4B65A"), put(c, soft(.28 - edge, .05), field)
    c = weave(c, sx, sy, .13)
    fold = np.sin(sx * .55 + sy * .35 + np.sin(sy * .6) * .9) * .055 + np.sin(sx * 1.3 - sy * .5) * .025        # it does not lie quite flat
    c *= (1 + fold)[:, :, None]
    c *= (1 - .28 * np.clip(1 - np.maximum(edge, 0) / .16, 0, 1))[:, :, None]
    strand = .5 + .5 * np.sin(sy * 26 + np.sin(sx * 9) * .8)
    fringe = rgb("4A3222") + (rgb("E2CFA2") - rgb("4A3222")) * soft(strand - .38, .3)[:, :, None]
    c = np.where((ex < .55)[:, :, None], fringe, c)
    return c, np.dstack((fold * 2, fold)), np.full((h, w), .93, "f"), None


def p_rugred(w, h):
    return rug(w, h, "A52A22", "5C1518", "27406F")


def p_rugblue(w, h):
    return rug(w, h, "2C4E8C", "172A52", "9C2B25")


def p_runner(w, h):
    """The long carpet of the hall, 8 across. It repeats every 7."""
    x, y = grid(w, h)
    sx, sy = np.where(x < .5, x, x - 1) * 8, y * 7        # its middle lies on x = 0, where two repeats meet
    edge = 4 - np.abs(sx)
    c = np.zeros((h, w, 3), "f") + rgb("A52A22")
    m = diamond(sx, (sy % 7) - 3.5, 2.3, 3.2)
    for at, code in ((0, "E4B65A"), (.06, "5C1518"), (.26, "E4B65A"), (.32, "27406F"), (.62, "EBD9AE"), (.75, "A52A22")):
        put(c, soft(m - at, .03), code)
    put(c, soft(diamond(np.abs(sx) - 1.75, (sy + 3.5) % 7 - 3.5, .55, .8), .1), "E4B65A")
    put(c, soft(1.45 - edge, .05), "E4B65A"), put(c, soft(1.32 - edge, .05), "5C1518")
    put(c, soft(1 - np.abs(sy % 1 - .5) / .36 - np.abs(edge - .82) / .34, .15), "EBD9AE")
    put(c, soft(.36 - edge, .05), "E4B65A"), put(c, soft(.22 - edge, .05), "A52A22")
    c = weave(c, sx, sy, .125, 9)
    fold = np.sin(sy / 7 * 2 * np.pi * 2 + sx * .5) * .05
    c *= (1 + fold - .3 * np.clip(1 - edge / .14, 0, 1))[:, :, None]
    return c, np.dstack((fold * 0, fold)), np.full((h, w), .93, "f"), None


def p_banner(w, h):
    """Red cloth with a woven gold border, a crown and a tower. The folds hang from the pole."""
    x, y = grid(w, h)
    sx, sy = (x - .5) * 6.4, y * 23.
    tail = sy - (6.6 - np.abs(sx) * 2.06)                      # over this line there is cloth, see hanging() in stonework.py
    edge = np.minimum(3.2 - np.abs(sx), np.minimum(tail * .42, 23 - sy))
    c = np.zeros((h, w, 3), "f") + rgb("B3261F")
    put(c, soft(sx - .75, .04), "E2A32F")                   # red and gold side by side, as in the picture
    lattice = diamond((sx + .8) % 1.6 - .8, (sy + 1.2) % 2.4 - 1.2, .8, 1.2)
    put(c, soft(.09 - np.abs(lattice), .05) * .55 * np.where(sx > .75, .5, 1), "8A1A18")
    put(c, soft(diamond((sx + .8) % 1.6 - .8, (sy + 1.2) % 2.4 - 1.2, .2, .3), .3) * .8 * (sx < .6), "D8A23C")
    disc = np.hypot(sx, sy - 14.6)
    put(c, soft(2.2 - disc, .06), "E8B544"), put(c, soft(1.98 - disc, .06), "7D1517")
    tower = (np.abs(sx) < .85) & (sy > 13.4) & (sy < 15.4) | (np.abs(sx) < 1.1) & (sy >= 15.2) & (sy < 15.7) | (np.abs(sx) < 1.1) & (sy >= 15.6) & (sy < 16.05) & (np.abs(np.abs(sx) - .42) > .17)
    tower &= ~((np.abs(sx) < .32) & (sy < 14.2) | (np.hypot(sx, sy - 14.2) < .32))
    put(c, tower.astype("f"), "F0C65E")
    crown = (np.abs(sx) < 1.15) & (sy > 18.6) & (sy < 19 + .95 * np.abs(np.cos(sx * np.pi / .77)))
    put(c, crown.astype("f"), "F0C65E"), put(c, (crown & (sx > .72)).astype("f"), "7D1517")
    put(c, soft(.62 - edge, .04), "E0A838"), put(c, soft(.44 - edge, .04), "7D1517")
    put(c, soft(1 - np.abs(sy % .8 - .4) / .3 - np.abs(edge - .27) / .22, .2), "F0C65E")
    put(c, soft(.1 - edge, .04), "E0A838")
    c = weave(c, sx, sy, .16, 13)
    k = 1 - (y - .3).clip(0) * .5                              # deeper towards the foot
    fold = np.sin(x * np.pi * 6 + np.sin(y * 5) * .5) * k
    c *= (1 + fold * .17 - .22 * soft(y - .985, .02))[:, :, None]
    return c, np.dstack((np.cos(x * np.pi * 6) * .4, fold * 0)), np.full((h, w), .9, "f"), None


def p_pane(w, h):
    """An arched window with small leaded panes, set back into the wall. Its middle is the brightest."""
    rng = np.random.default_rng(4)
    x, y = grid(w, h)
    sw, sh = 2.4, 2.4 * h / w
    sx, sy = (x - .5) * sw, y * sh
    r = sw / 2
    inside = np.where(sy > sh - r, r - np.hypot(sx, sy - (sh - r)), r - np.abs(sx))
    inside = np.minimum(inside, sy)
    glass = inside - .17
    u, v = (sx / .62 + sy / .84), (sx / .62 - sy / .84)
    tone = rng.uniform(.9, 1.12, (64, 64))[(np.floor(u).astype(int) % 64, np.floor(v).astype(int) % 64)]
    glow = np.exp(-(sx / 1.25) ** 2 - ((sy - sh * .45) / (sh * .55)) ** 2)
    c = rgb("E08A34") + (rgb("FFF4CC") - rgb("E08A34")) * glow[:, :, None]
    c = c * tone[:, :, None]
    c *= (1 + .10 * ((u % 1) - (v % 1)))[:, :, None]
    lead = np.minimum(np.abs((u + .5) % 1 - .5), np.abs((v + .5) % 1 - .5))
    c += (rgb("2B2620") - c) * soft(.075 - lead, .05)[:, :, None]
    c += (rgb("2B2620") - c) * soft(.05 - np.minimum(np.abs(sx), np.abs(sy - sh * .5)), .02)[:, :, None]
    c *= (1 - .55 * np.clip(1 - np.maximum(glass, 0) / .3, 0, 1) ** 2)[:, :, None]                            # the wall shades the rim of the glass
    c += (rgb("332C25") - c) * soft(-glass, .03)[:, :, None]
    c += (rgb("6A5F50") - c) * (soft(.05 - np.abs(inside - .1), .03) * .7)[:, :, None]
    c += (rgb("1E1A17") - c) * soft(-inside, .03)[:, :, None]
    return c, np.zeros((h, w, 2), "f"), np.where(glass > 0, .25, .8).astype("f"), None


def p_reveal(w, h):
    """The side of a window niche: warm light next to the glass, plain stone at the edge of the wall."""
    x, y = grid(w, h)
    rock = detail("rock_face_03", w, h, 128, 3)
    c = rgb("8F877B") + rock[:, :, :3].mean(2, keepdims=True) * 9
    near = np.exp(-y * 2.4)
    c = c * (.78 + .1 * y)[:, :, None] + (rgb("FFD07E") - c * .3) * (near * .85)[:, :, None]
    joint = np.minimum(np.abs(x - .34), np.abs(x - .7))
    c *= (1 - .5 * soft(.018 - joint, .02))[:, :, None]
    return c, np.zeros((h, w, 2), "f"), np.full((h, w), .85, "f"), None


def p_map(w, h):
    """The chart on the table of the chamber: a coast, hills, a wood, a river and the way to a cross."""
    cv2, _ = _tools()
    x, y = grid(w, h)
    c = rgb("D9BE88") * (1 + smooth(w, h, 14, 2) * .09 + smooth(w, h, 1.2, 3) * .05)[:, :, None]
    edge = np.minimum(np.minimum(x, 1 - x) * w, np.minimum(y, 1 - y) * h)
    c *= (1 - .42 * np.clip(1 - edge / 13, 0, 1) ** 1.6)[:, :, None]
    coast = x * .9 + smooth(w, h, 15, 8) * .11 - .25
    put(c, soft(-coast, .02) * .55, "6E93A6")
    put(c, soft(.008 - np.abs(coast), .008), "4A3521")
    put(c, soft(.004 - np.abs(coast + .03), .008) * .7, "4A3521")
    img = np.ascontiguousarray(c.clip(0, 255).astype("uint8"))
    ink, red = (74, 50, 32), (168, 38, 28)
    for a, b in ((150, 40), (166, 34), (184, 42), (201, 36), (216, 46)):
        cv2.polylines(img, [np.array([(a - 10, b + 13), (a, b - 6), (a + 10, b + 13)])], False, ink, 2, cv2.LINE_AA)
        cv2.line(img, (a, b - 6), (a + 3, b + 9), ink, 1, cv2.LINE_AA)
    for a, b in ((232, 110), (244, 102), (252, 116), (264, 107), (241, 124), (272, 121)):
        cv2.circle(img, (a, b), 6, (92, 112, 60), -1, cv2.LINE_AA), cv2.circle(img, (a, b), 6, ink, 1, cv2.LINE_AA), cv2.line(img, (a, b + 6), (a, b + 11), ink, 1)
    cv2.polylines(img, [np.array([(190, 54), (180, 74), (196, 92), (178, 112), (150, 124), (110, 130)])], False, (88, 122, 142), 3, cv2.LINE_AA)
    way = [(96, 60), (120, 74), (142, 84), (166, 96), (196, 108), (214, 134), (246, 146), (276, 150)]
    for p, q in zip(way, way[1:]):
        p, q = np.array(p), np.array(q)
        for t in (.1, .6):
            cv2.line(img, tuple(int(v) for v in p + (q - p) * t), tuple(int(v) for v in p + (q - p) * (t + .28)), red, 2, cv2.LINE_AA)
    for s in (-1, 1):
        cv2.line(img, (283, 150 - 7 * s), (297, 150 + 7 * s), red, 3, cv2.LINE_AA)
    cv2.rectangle(img, (84, 46), (100, 60), ink, 2), cv2.rectangle(img, (88, 38), (96, 46), ink, 2)
    cv2.circle(img, (38, 134), 17, ink, 1, cv2.LINE_AA)
    cv2.fillPoly(img, [np.array([(38, 113), (43, 134), (38, 155), (33, 134)])], ink, cv2.LINE_AA), cv2.line(img, (17, 134), (59, 134), ink, 2, cv2.LINE_AA)
    cv2.rectangle(img, (6, 6), (w - 7, h - 7), ink, 1, cv2.LINE_AA)
    c = img.astype("f")
    for a in (1 / 3, 2 / 3):                                  # it has been folded
        c *= (1 - .16 * np.clip(1 - np.abs(x - a) / .008, 0, 1) + .08 * np.clip(1 - np.abs(x - a - .012) / .008, 0, 1))[:, :, None]
    return c, np.zeros((h, w, 2), "f"), np.full((h, w), .85, "f"), None


def p_weave(w, h):
    """A tapestry: a castle on a hill under the evening sun, in a border of leaves."""
    cv2, _ = _tools()
    x, y = grid(w, h)
    sx, sy = x * 9, y * 9
    c = rgb("27406F") + (rgb("D98F4A") - rgb("27406F")) * np.clip(1.25 - y * 1.3, 0, 1)[:, :, None]
    r, a = np.hypot(x - .69, y - .66), np.arctan2(y - .66, x - .69)
    put(c, soft(.17 * (.72 + .28 * np.cos(a * 12)) - r, .01), "E8B544"), put(c, soft(.095 - r, .01), "F3DA8E")
    for lift, code, k in ((.40, "6F7D4B", 5), (.31, "4F6B3E", 7.5), (.2, "35502F", 6)):
        put(c, soft(lift + .055 * np.sin(x * k + lift * 30) - y, .01), code)
    def tower(cx, half, foot, top):
        body = (np.abs(x - cx) < half) & (y > foot) & (y < top)
        teeth = (np.abs(x - cx) < half * 1.2) & (y >= top - .02) & (y < top + .035) & ~((y > top + .012) & (np.abs((x - cx) / half * 2.5 % 2 - 1) < .42))
        put(c, (body | teeth).astype("f"), "CDBB94")
        put(c, (body & (x > cx + half * .4)).astype("f") * .5, "8C7A5C")
        put(c, ((np.abs(x - cx) < half * .2) & (y > top - .11) & (y < top - .06)).astype("f"), "3B2A22")
    tower(.34, .13, .33, .56), tower(.2, .055, .33, .66), tower(.48, .055, .33, .7)
    put(c, ((np.abs(x - .34) < .04) & (y < .42) & (y > .33)).astype("f"), "3B2A22")
    for cx, cy, s in ((.8, .3, .07), (.89, .26, .06), (.7, .24, .055), (.12, .2, .06)):
        put(c, soft(1 - np.abs(x - cx) / (s * np.clip((cy + s * 2.4 - y) / (s * 2.4), .001, 1)) , .2) * (y > cy) * (y < cy + s * 2.4), "24402C")
    edge = np.minimum(np.minimum(x, 1 - x), np.minimum(y, 1 - y)) * 9
    along = np.where(np.minimum(x, 1 - x) < np.minimum(y, 1 - y), sy, sx)
    put(c, soft(1.05 - edge, .04), "E0A838"), put(c, soft(.93 - edge, .04), "7D1D1B")
    put(c, soft(.24 - np.abs(np.hypot((along % .9) - .45, (edge - .55) * 1.4) - .12), .1) * soft(.9 - edge, .05), "E8C877")
    put(c, soft(.18 - edge, .04), "E0A838")
    c = weave(c, sx, sy, .125, 21)
    fold = np.sin(x * np.pi * 7 + np.sin(y * 4) * .4)
    c *= (1 + fold * .07)[:, :, None]
    return c, np.dstack((np.cos(x * np.pi * 7) * .25, fold * 0)), np.full((h, w), .93, "f"), None


def picture(name):
    """Colour, normal, roughness and metal as eight channels. The first row is the foot, as in the sheet."""
    w, h, *_ = SHEET[name]
    colour, lean, rough, metal = globals()[name](w, h)
    nz = np.sqrt(np.maximum(1 - (lean ** 2).sum(2), .2))
    n = np.dstack((lean, nz))
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    out = np.dstack((colour, n * 127.5 + 127.5, rough * 255, np.zeros((h, w)) if metal is None else metal * 255))
    return out.round().clip(0, 255).astype("uint8")[::-1]


# What the baker has to know ---------------------------------------------------------------------------------------------
class Shared(list):
    """Faces that show the same pixels."""


def install():
    import atlas
    import bake
    import cv2
    import surface
    add()
    start, project, paint, digest = atlas.Model.__init__, atlas.Model.project, surface.paint, bake.digest

    def gutter(models):
        return 2 if any(m.shared for m in models) else atlas.PAD

    def corners(model, name, ids):
        """Finds the corners that sharp() has written down, by where they are."""
        if model.known is None:
            with np.load(OUT / f"patches/{model.name}.npz") as z:
                model.known = z["name"], z["p"], z["uv"]
        names, p, uv = model.known
        mine = np.flatnonzero(names == name)
        q = model.points[ids] + model.meta["parts"]["Body"]["centre"]
        out = np.empty((len(ids), 3, 2))
        for k, tri in enumerate(q):
            gap = np.linalg.norm(p[mine][:, None] - tri[None, :, None], axis=3)                             # quad, corner of the triangle, corner of the quad
            best = gap.min(2).max(1).argmin()
            assert gap.min(2).max(1)[best] < .02, (name, tri)
            out[k] = uv[mine[best]][gap[best].argmin(1)]
        return out

    groups = atlas.groups

    def begin(self, path):
        self.known, self.shared = None, {}
        if (OUT / f"patches/{path.stem}.npz").exists():       # a dressed stone stays one piece with its slanting edges, five would cost their gutters
            atlas.groups = lambda order, adj, normals=None, tags=None, turn=.735: groups(order, adj, normals, tags, .45 if turn == .735 else turn)
        try:
            start(self, path)
        finally:
            atlas.groups = groups
        for name, ids in self.shared.items():
            ids = Shared(ids)
            size = np.array(SHEET[name][:2], float)
            shown = corners(self, name, ids)
            a, b = shown[:, 1] - shown[:, 0], shown[:, 2] - shown[:, 0]
            if (a[:, 0] * b[:, 1] <= a[:, 1] * b[:, 0]).any():  # the baker would quietly turn them into one pixel
                raise ValueError(f"{self.name}: {name} is shown mirrored")
            self.uv[ids] = shown * size
            self.charts.append((ids, size))
            self.shared[name] = (ids, self.uv[ids].copy())

    def place(self, ids, adj=None, tags=None, turn=.735):
        name = tags[ids[0]].partition(":")[2] if tags else ""
        if name in SHEET:
            self.shared.setdefault(name, []).extend(ids)
        else:
            project(self, ids, adj, tags, turn)

    def layout(models, scale=1, side=atlas.SIDE):
        pad, rects = gutter(models), []
        for m in models:
            for ids, size in m.charts:
                w, h = (size if isinstance(ids, Shared) else np.ceil(size * m.density * scale).clip(2)).astype(int) + pad * 2
                rects.append((int(w), int(h), m, ids, size))
        rects.sort(key=lambda r: (-r[1], -r[0]))
        rows, used, plan = [], 0, []                          # a row: how far it is filled, its foot, its height
        for w, h, m, ids, size in rects:
            for row in rows:                                  # stacks low charts in what is left beside a high one
                if row[0] + w <= side and h <= row[2]:
                    break
            else:
                if w > side or used + h > side:
                    return None
                row = [0, used, h]
                rows.append(row)
                used += h
            if row[0] and h * 2 <= row[2] and row[2] > 60:
                rows.insert(rows.index(row), [row[0], row[1] + h, row[2] - h])
                rows[rows.index(row)][2] = h
            plan.append((m, ids, (row[0] + pad, row[1] + pad), np.array([w, h]) - pad * 2, size))
            row[0] += w
        return plan

    def finish(model, bake_, out):
        spots, keep = [], model.uv.copy()
        for name, (ids, local) in model.shared.items():
            x, y = np.round((model.uv[ids] - local).reshape(-1, 2).min(0)).astype(int)
            spots.append((name, x, y))
            model.uv[ids] = np.array([(x + 1, y + 1), (x + 3, y + 1), (x + 1, y + 3)])                          # nobody has to paint them one by one
        ys, xs = paint(model, bake_, out)
        model.uv = keep
        ys, xs = [ys], [xs]
        for name, x, y in spots:
            w, h, repeat, _ = SHEET[name]
            pad = gutter([model])
            whole = np.pad(picture(name), ((pad, pad), (pad, pad), (0, 0)), mode="wrap" if repeat else "edge")
            out[y - pad:y + h + pad, x - pad:x + w + pad] = whole
            a, b = np.mgrid[y - pad:y + h + pad, x - pad:x + w + pad]
            ys.append(a.ravel()), xs.append(b.ravel())
        return np.concatenate(ys), np.concatenate(xs)

    def sums(*paths):
        more = [p for q in paths for p in (OUT / f"patches/{q.stem}.npz",) if q.suffix == ".npz" and p.exists()]
        return digest(*paths, *more, *([Path(__file__)] if more else []))

    atlas.Model.__init__, atlas.Model.project, atlas.layout, surface.paint, bake.digest = begin, place, layout, finish, sums


if __name__ == "__main__":                                    # python patches.py out.png: all of them side by side
    import sys
    sys.path[:0] = [str(HERE.parents[1] / "materials"), str(HERE.parent / "boss_desk")]
    import cv2
    pics = [picture(n)[::-1, :, 2::-1] for n in SHEET]
    high = max(p.shape[0] for p in pics)
    cv2.imwrite(sys.argv[1], np.hstack([np.pad(p, ((0, high - p.shape[0]), (0, 8), (0, 0))) for p in pics]))
