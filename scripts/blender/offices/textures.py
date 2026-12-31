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


MADE = {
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
