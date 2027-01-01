"""Tiled pictures of the office hall: wallpapers and floors to choose from, felt, planks and the wood of the drawer. 512 pixels each, made from the
photos in assets/.local/Materials. Usage: python textures.py <folder>"""
import pathlib
import sys

import cv2
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[3]
PHOTOS, N = ROOT/"assets/.local/Materials", 512


def colour(h):
    return np.array([int(h[i:i+2], 16) for i in (4, 2, 0)], np.float32)


def grain(name, blur=0, turn=False):
    """The light and dark of a photo around 0, about -1 to 1."""
    im = cv2.resize(cv2.imread(str(PHOTOS/f"{name}_diff.jpg"), 0), (N, N), interpolation=cv2.INTER_AREA).astype("f")
    im = im.T if turn else im
    im -= cv2.GaussianBlur(np.tile(im, (3, 3)), (0, 0), 90)[N:2*N, N:2*N]
    return np.clip(im/(im.std()*2.2), -1.6, 1.6)[..., None]


def cloth(base, name="velour_velvet", k=.10):
    return colour(base)*(1+k*grain(name))


def wood(base, dark, boards=4, name="oak_veneer_01", k=.16, seam=2):
    """Boards that run along V, each one a little different."""
    g, out = grain(name), np.zeros((N, N, 3), "f")
    rng, w = np.random.default_rng(5), N//boards
    for i in range(boards):
        part = np.roll(g[:, i*w:(i+1)*w], int(rng.integers(N)), 0)
        tone = colour(base)*(1+rng.uniform(-.09, .09))
        out[:, i*w:(i+1)*w] = tone*(1+k*part)
        out[:, i*w:i*w+seam] = colour(dark)
        out[:, i*w+seam:i*w+seam+2] = out[:, i*w+seam:i*w+seam+2]*1.12
        y = int(rng.integers(N))
        out[y:y+seam, i*w:(i+1)*w] = colour(dark)
    return out


def paper(base, other, kind):
    """Wallpaper: calm, with a small pattern that has something of an office."""
    im = np.ones((N, N, 3), "f")*colour(base)
    if kind == "stripe":
        for x in range(0, N, 64):
            im[:, x:x+30] = colour(other)
            im[:, x+34:x+36] = colour(other)
    else:
        big = np.zeros((N*2, N*2), np.uint8)
        for i in range(4):
            for j in range(4):
                c = (j*256+128, i*256+(128 if j % 2 else 0)+64)
                for wrap in (0, 2*N):
                    p = (c[0], c[1]-wrap)
                    if kind == "clip":
                        cv2.ellipse(big, (p[0], p[1]-34), (24, 24), 0, 180, 360, 255, 9, cv2.LINE_AA)
                        cv2.ellipse(big, (p[0], p[1]+34), (24, 24), 0, 0, 180, 255, 9, cv2.LINE_AA)
                        cv2.line(big, (p[0]-24, p[1]-34), (p[0]-24, p[1]+34), 255, 9), cv2.line(big, (p[0]+24, p[1]-10), (p[0]+24, p[1]+34), 255, 9)
                        cv2.ellipse(big, (p[0]+2, p[1]-20), (11, 14), 0, 180, 360, 255, 8, cv2.LINE_AA), cv2.line(big, (p[0]-9, p[1]-20), (p[0]-9, p[1]+26), 255, 8)
                    else:
                        cv2.circle(big, p, 26, 255, -1, cv2.LINE_AA)
        mask = cv2.resize(big, (N, N), interpolation=cv2.INTER_AREA).astype("f")[..., None]/255
        im = im*(1-mask)+colour(other)*mask
    return im*(1+.035*grain("white_plaster_02"))


def check(a, b):
    im = np.zeros((N, N, 3), "f")
    for i in range(4):
        for j in range(4):
            im[i*128:i*128+128, j*128:j*128+128] = colour((a, b)[(i+j) % 2])
    for k in range(0, N, 128):
        im[k:k+3], im[:, k:k+3] = colour("4A3546"), colour("4A3546")
    return im*(1+.05*grain("concrete_floor_worn_001"))


def waves(seed, size, wide=N):
    """Soft noise without a seam, about -1 to 1. size: how many pixels one cloud takes."""
    f = np.fft.fft2(np.random.default_rng(seed).normal(size=(wide, wide)))
    x = np.fft.fftfreq(wide)[:, None]
    f *= np.exp(-((x**2+x.T**2)*(size*2)**2))
    im = np.fft.ifft2(f).real
    return (im/(im.std()*2)).astype("f")


def veins(seed, size=90, thin=.05):
    """The lines in marble, 0 to 1: where bent noise crosses zero."""
    im = waves(seed, size)+.35*waves(seed+1, size/3)+.12*waves(seed+2, size/9)
    return np.exp(-(im/thin)**2)*np.clip(.55+.6*waves(seed+3, size*1.2), 0, 1)


def stone(base, line, seed, cloud=.05, size=1):
    thick, fine = veins(seed, 95*size, .05)[..., None], veins(seed+10, 48*size, .03)[..., None]
    im = colour(base)*(1+cloud*waves(seed+20, 60)[..., None])
    a = np.clip(.62*thick+.3*fine, 0, 1)
    return im*(1-a)+colour(line)*a


def bevel(h, w, soft, up=.16):
    """Lighter at the top and left, darker at the bottom and right."""
    y, x = np.arange(h, dtype="f")[:, None], np.arange(w, dtype="f")[None]
    edge = lambda d: np.clip(1-d/soft, 0, 1)
    return 1+up*(np.maximum(edge(y), edge(x)*.7)-np.maximum(edge(h-1-y), edge(w-1-x)*.7))


def put(im, x, y, piece):
    """Across the seams too."""
    h, w = piece.shape[:2]
    im[np.ix_(np.arange(y, y+h) % N, np.arange(x, x+w) % N)] = piece


def brick():
    rng, im = np.random.default_rng(8), np.ones((N, N, 3), "f")*colour("8C6A62")
    rough = grain("concrete_floor_worn_001")
    tones = [colour(c) for c in ("B4674A", "A95B45", "C07553", "9C5443", "BA6D50")]
    for r in range(12):
        y, yy = round(r*N/12), round((r+1)*N/12)
        for c in range(4):
            x, w, h = c*128+(64 if r % 2 else 0), 128-7, yy-y-7
            tone = tones[int(rng.integers(5))]*(1+rng.uniform(-.06, .06))
            put(im, x+3, y+3, tone*bevel(h, w, 6, .2)[..., None]*np.ones((h, w, 3), "f"))
    return im*(1+.07*rough)


def boxes():
    """Moving boxes up to the ceiling, with tape, arrows and a label here and there."""
    rng, im = np.random.default_rng(21), np.zeros((N, N, 3), "f")
    tones, ink = [colour(c) for c in ("C79A62", "BD8F58", "D0A56E", "B98A55")], colour("6E4A2E")
    rows = [(0, 150, (190, 150, 172)), (150, 202, (140, 232, 140)), (352, 160, (214, 128, 170))]
    for k, (y, h, widths) in enumerate(rows):
        x = (40, 110, 0)[k]
        for j, w in enumerate(widths):
            box = tones[int(rng.integers(4))]*bevel(h, w, 7, .22)[..., None]*np.ones((h, w, 3), "f")
            box *= (1+.035*np.sin(np.arange(h)*.9)[:, None, None])  # the waves inside the cardboard
            box = np.ascontiguousarray(box)
            band, m = 26, w//2
            box[2:h-2, m-band//2:m+band//2] = box[2:h-2, m-band//2:m+band//2]*.35+colour("E2C795")*.65
            what = (j+k*2) % 4
            big = cv2.resize(np.zeros((1, 1), "f"), (w*4, h*4))
            if what == 0:  # this way up
                for s in (0, 1):
                    cx, cy = (m//2-15+s*30)*4, int(h*.58)*4
                    cv2.fillPoly(big, [np.array([[cx-44, cy], [cx, cy-60], [cx+44, cy]])], 1, cv2.LINE_AA), cv2.rectangle(big, (cx-16, cy), (cx+16, cy+64), 1, -1, cv2.LINE_AA)
                cv2.line(big, (int(m*.5-32)*4, int(h*.58+24)*4), (int(m*.5+32)*4, int(h*.58+24)*4), 1, 14, cv2.LINE_AA)
            elif what == 2:  # a glass
                cx, cy = int(m*1.5+4)*4, int(h*.5)*4
                cv2.ellipse(big, (cx, cy-50), (46, 62), 0, 0, 180, 1, -1, cv2.LINE_AA), cv2.line(big, (cx, cy), (cx, cy+62), 1, 14, cv2.LINE_AA), cv2.line(big, (cx-34, cy+66), (cx+34, cy+66), 1, 14, cv2.LINE_AA)
            elif what == 1:  # a label nobody can read any more
                lx, ly, lw, lh = int(m*1.5-24), int(h*.34), 54, 38
                box[ly:ly+lh, lx:lx+lw] = colour("F1E8D6")
                for n in range(3):
                    box[ly+8+n*9:ly+11+n*9, lx+7:lx+lw-7-n*8] = colour("8E7A92")
            mark = cv2.resize(big, (w, h), interpolation=cv2.INTER_AREA)[..., None]*.8
            box = box*(1-mark)+ink*mark
            box[:2], box[-2:], box[:, :2], box[:, -2:] = ink, ink, ink, ink
            put(im, x % N, y, box)
            x += w
    return im*(1+.045*grain("white_plaster_02"))


def lawn():
    """Mown in two directions, with a few daisies."""
    rng = np.random.default_rng(4)
    im = np.zeros((N, N, 3), "f")
    for i, c in enumerate(("6FAE4E", "62A046")):
        im[:, i*256:(i+1)*256] = colour(c)
    im *= (1+.07*waves(3, 26)+.05*waves(6, 7))[..., None]
    for _ in range(5200):
        x, y, n = int(rng.integers(N)), int(rng.integers(N)), int(rng.integers(6, 14))
        way = 1 if x < 256 else -1
        shade = colour(("86C45F", "578F3D", "98D06C", "4D8437")[int(rng.integers(4))])
        for dx in (0, N, -N):
            for dy in (0, N, -N):
                if -20 < x+dx < N+20 and -20 < y+dy < N+20:
                    cv2.line(im, (x+dx, y+dy), (x+dx+int(rng.integers(-3, 4)), y+dy-way*n), shade.tolist(), 1, cv2.LINE_AA)
    for _ in range(11):
        x, y = int(rng.integers(14, N-14)), int(rng.integers(14, N-14))
        for k in range(7):
            a = k*np.pi*2/7
            cv2.ellipse(im, (int(x+6*np.cos(a)), int(y+6*np.sin(a))), (4, 3), np.degrees(a), 0, 360, colour("F6F1E6").tolist(), -1, cv2.LINE_AA)
        cv2.circle(im, (x, y), 4, colour("F2C23C").tolist(), -1, cv2.LINE_AA)
    return im


def pool():
    """Small tiles with the light of water that is still in the post."""
    rng, im = np.random.default_rng(12), np.ones((N, N, 3), "f")*colour("DDF1F2")
    tones = [colour(c) for c in ("7CCBD8", "6FC0D0", "8AD5DF", "62B3C7", "7CCBD8", "93DCE4")]
    for i in range(16):
        for j in range(16):
            put(im, j*32+2, i*32+2, tones[int(rng.integers(6))]*bevel(28, 28, 5, .13)[..., None]*np.ones((28, 28, 3), "f"))
    light = np.clip(veins(31, 42, .16)+.6*veins(37, 30, .12), 0, 1)[..., None]
    return im*(1-.3*light)+colour("FFFFFF")*.3*light


def slabs():
    """Large slabs of two marbles with a thin line of brass between them."""
    a, b = stone("EDE6EA", "A795AE", 41), stone("CDB9CD", "F4ECF2", 61)
    im = np.zeros((N, N, 3), "f")
    for i in range(2):
        for j in range(2):
            piece = np.rot90(a if (i+j) % 2 == 0 else b, i+2*j)[:256, :256]
            im[i*256:i*256+256, j*256:j*256+256] = piece*bevel(256, 256, 5, .1)[..., None]
    for k in (0, 256):
        im[k:k+4], im[:, k:k+4] = colour("C9A25C"), colour("C9A25C")
    return im


def panels():
    """Two tall slabs of marble beside each other, cut from the same stone."""
    im = stone("F0E8E4", "A391A0", 74, .03, 1.7)
    im[:, 256:] = im[:, 256:][:, ::-1]
    for x in (0, 256):
        im[:, x:x+3] = im[:, x:x+3]*.72
        im[:, x+3:x+5] = np.minimum(im[:, x+3:x+5]*1.08, 255)
    return im


MADE = {
    "OfficeWallBoxes": boxes, "OfficeWallBrick": brick, "OfficeWallMarble": panels, "OfficeFloorLawn": lawn, "OfficeFloorPool": pool, "OfficeFloorMarble": slabs,
    "OfficeWallPlum": lambda: paper("83487A", "935488", "clip"), "OfficeWallStripe": lambda: paper("7A4D9A", "885BA8", "stripe"), "OfficeWallTeal": lambda: paper("3F7F86", "4C8F95", "dot"),
    "OfficeFloorOak": lambda: wood("B9773F", "5F3620"), "OfficeFloorPlum": lambda: cloth("7E4E8C"), "OfficeFloorCheck": lambda: check("E9D7C2", "8E5E86"),
    "OfficeFelt": lambda: cloth("52A892", k=.13), "OfficePlanks": lambda: wood("C98249", "6E3C28", 4, k=.2), "OfficeWood": lambda: wood("7E4648", "43212C", 2, "dark_wood", .2, 3),
    "OfficeCover": lambda: cloth("7557B8", k=.08),
}


def main(out):
    out = pathlib.Path(out)
    out.mkdir(parents=True, exist_ok=True)
    for name, f in MADE.items():
        cv2.imwrite(str(out/f"{name}.png"), np.clip(f(), 0, 255).astype("uint8"))
    print(len(MADE), "tiled pictures")


if __name__ == "__main__":
    main(sys.argv[1])
