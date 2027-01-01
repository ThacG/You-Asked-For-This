"""Tiled pictures of the office hall: wallpapers and floors to choose from, felt, planks and the wood of the drawer. 512 pixels each, made from the
photos in assets/.local/Materials. Usage: python textures.py <folder> [names]"""
import pathlib
import sys

import cv2
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parents[3]
sys.path.append(str(ROOT/"scripts/quality"))
import gate                                                     # knows where the files outside Git are, also from a worktree

PHOTOS, N = gate.LOCAL/"Materials", 512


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


def lit(high, strength=1.):
    """Light from the top left over a surface of this height in pixels, around 1. Goes around the seams."""
    gx, gy = (np.roll(high, -1, 1)-np.roll(high, 1, 1))/2, (np.roll(high, -1, 0)-np.roll(high, 1, 0))/2
    return 1+strength*(gx*.5+gy*.8)/np.sqrt(gx**2+gy**2+1)


def blurred(a, by):
    return cv2.GaussianBlur(np.tile(a, (3, 3)), (0, 0), by)[N:2*N, N:2*N]


def around(x, y, cx, cy):
    """How far every pixel is from this place, across the seams too."""
    return (x-cx+N/2) % N-N/2, (y-cy+N/2) % N-N/2


def padded():
    """Quilted leather: diamonds with a button at every corner, and folds that run into the buttons."""
    y, x = np.mgrid[0:N, 0:N].astype("f")
    w, h = 128, N/3                                                             # one diamond: 2 studs wide, 2.67 high
    u, v = x/w+y/h, x/w-y/h
    a, b = np.abs(np.sin(np.pi*u)), np.abs(np.sin(np.pi*v))                     # 0 along the folds
    high, fold = 30*(a*b)**.42, np.minimum(a, b)
    i, j = np.round(u), np.round(v)
    bx, by = (i+j)*w/2, (i-j)*h/2                                              # the nearest corner
    r = np.hypot(x-bx, y-by)
    im = colour("A8584A")*(lit(blurred(high, 1.6), .38)*(.76+.2*np.clip(high/24, 0, 1)))[..., None]
    im *= ((1-.34*np.exp(-(fold/.07)**2))*(1-.45*np.exp(-(r/15)**2))*(1+.035*waves(91, 70)))[..., None]*(1+.05*grain("brown_leather"))
    knob = np.clip(8.5-r, 0, 1)[..., None]
    dome = (.98+.3*(-(x-bx)*.5-(y-by)*.8)/8.5)*(1-.2*np.clip((r-5.5)/3, 0, 1))
    return im*(1-knob)+colour("8C4438")*dome[..., None]*knob


def logs():
    """Six round logs on top of each other, with clay in the joints, knots, and places where two logs meet."""
    rng, im, k = np.random.default_rng(17), np.zeros((N, N, 3), "f"), 6
    photo = [grain("oak_veneer_01", turn=True), grain("dark_wood")]
    clay = colour("7C5F4B")*(1+.1*grain("concrete_floor_worn_001"))
    for n in range(k):
        y0, y1 = round(n*N/k), round((n+1)*N/k)
        h = y1-y0
        t = ((np.arange(h)+.5)/h*2-1)[:, None]                                 # -1 at the top of a log, 1 at its bottom
        wave = [waves(200+2*n+s, 90)[0][None]*2.2/h for s in (0, 1)]
        t = t*1.07+np.where(t > 0, wave[0], wave[1])
        body = np.clip((1-np.abs(t))*h/5, 0, 1)[..., None]
        shade = .34+.74*np.sqrt(np.clip(1-t**2, 0, 1))-.30*np.clip(t, -1, 1)     # round, light from above
        log = colour(("9A6238", "A56C40", "8F5932")[n % 3])*shade[..., None]*(1+.16*np.roll(photo[n % 2], int(rng.integers(N)), 1)[y0:y1])
        for _ in range(2):
            cx, cy, r = int(rng.integers(N)), h*rng.uniform(.34, .62), rng.uniform(5, 9)
            d = np.hypot(((np.arange(N)-cx+N/2) % N-N/2)[None]/1.5, np.arange(h)[:, None]-cy)/r
            log *= (1-.42*np.exp(-d**4)-.16*np.exp(-((d-1.5)/.3)**2))[..., None]
        end = np.abs((np.arange(N)-(n*197+60) % N+N/2) % N-N/2)[None, :, None]
        log *= 1-.6*np.exp(-(end/2.2)**2)+.1*np.exp(-((end-6)/2.5)**2)
        im[y0:y1] = log*body+clay[y0:y1]*(.62+.25*np.abs(t)[..., None])*(1-body)
    return im


def cells(seed, count, warp=0.):
    """A plane cut into pieces, without a seam: which piece, how far to the nearest border in pixels, and a number from 0 to 1 for each piece."""
    rng = np.random.default_rng(seed)
    p = rng.uniform(0, N, (count, 2))
    for _ in range(12):                                                        # pushed apart, so that they are about equally large
        d = (p[:, None]-p[None]+N/2) % N-N/2
        r = np.linalg.norm(d, axis=2)+np.eye(count)*1e9
        p = (p+(d/r[..., None]*np.clip(N/count**.5-r, 0, None)[..., None]*.25).sum(1)) % N
    y, x = np.mgrid[0:N, 0:N].astype("f")
    if warp:
        x, y = x+warp*waves(seed+1, 22), y+warp*waves(seed+2, 22)
    d = np.stack([np.hypot(*around(x, y, *q)) for q in p])
    two = np.sort(np.partition(d, 1, 0)[:2], 0)
    who = d.argmin(0)
    return who, (two[1]-two[0])/2, rng.uniform(0, 1, count)[who]


def glacier():
    """Ice in large, soft pieces, with white lines inside and a few bubbles that have waited for a long time."""
    who, edge, _ = cells(5, 11)
    rng = np.random.default_rng(6)
    y, x = np.mgrid[0:N, 0:N].astype("f")
    way = rng.uniform(0, 2*np.pi, 11)[who]                                      # every piece is cut another way, and a little lighter to one side
    px, py = (np.sin(2*np.pi*x/N+way), np.cos(2*np.pi*y/N+way))
    im = colour("CDE6F0")*(1+.055*px*np.cos(way)+.055*py*np.sin(way)+.10*(rng.uniform(0, 1, 11)[who]-.5))[..., None]
    layer = np.clip(.5+.5*np.sin(2*np.pi*2*y/N+1.6*waves(7, 70)), 0, 1)*np.clip(.5+.5*waves(8, 85), 0, 1)     # years of snow, pressed blue
    im = im*(1-.5*layer[..., None])+colour("8DBFDC")*.5*layer[..., None]
    _, fine, _ = cells(15, 38)
    line = np.exp(-(edge/1.3)**2)*(.3+.45*np.clip(.5+waves(9, 40), 0, 1))+.16*np.exp(-(edge/9)**2)
    for a in (np.clip(line, 0, .8), .34*np.exp(-(fine/.9)**2)*np.clip(waves(10, 45), 0, 1), .22*veins(51, 70, .03)):
        im = im*(1-a[..., None])+colour("F3FBFF")*a[..., None]
    for _ in range(26):
        cx, cy, r = rng.uniform(0, N), rng.uniform(0, N), rng.uniform(1.6, 4.6)
        d, spark = np.hypot(*around(x, y, cx, cy)), np.hypot(*around(x, y, cx-r*.35, cy-r*.35))
        ring = (.5*np.exp(-((d-r)/.9)**2)+.5*np.exp(-(spark/(r*.3))**2))[..., None]
        im = im*(1-ring)+colour("FBFFFF")*ring
    return im*(1+.02*grain("white_plaster_02"))


def sand():
    """A beach after the tide: low ripples, grains, three shells and a starfish."""
    y, x = np.mgrid[0:N, 0:N].astype("f")
    phase = (y*14/N+x*2/N)*2*np.pi+3.6*waves(61, 75)+.9*waves(62, 24)
    ripple = (np.sin(phase)+.28*np.sin(2*phase+.9))*np.clip(.55+.6*waves(63, 80), .08, 1)
    dust = blurred(np.random.default_rng(66).normal(size=(N, N)).astype("f"), .6)
    im = colour("E6C88C")*(lit(ripple*3.1, .17)*(1+.03*waves(64, 90))*(1+.045*dust/dust.std()))[..., None]*(1+.055*grain("coast_sand_01"))
    big = 4                                                                    # drawn four times as large, for soft edges

    def lay(cx, cy, r, turn, tone, dark, star=False):
        s = int(r*2.8)
        m, R = s*big/2, r*big
        put_ = lambda a, q: (m+R*q*np.sin(a+turn), m-R*q*np.cos(a+turn))
        top, mask = np.ones((s*big, s*big, 3), "f")*colour(tone), np.zeros((s*big, s*big), "f")
        if star:
            pts = [put_(i*np.pi/5, .42 if i % 2 else 1) for i in range(10)]
        else:
            pts = [put_(a, .96+.05*np.cos(a*9)) for a in np.linspace(-1.15, 1.15, 40)]+[put_(np.pi+a, .42) for a in (-.4, .4)]
        cv2.fillPoly(mask, [np.array(pts).round().astype("i4")], 1, cv2.LINE_AA)
        if star:
            mask = np.clip((cv2.GaussianBlur(mask, (0, 0), R*.09)-.42)*5, 0, 1)
            for i in range(5):
                for q in (.2, .38, .56, .74):
                    cv2.circle(top, tuple(int(v) for v in put_(i*2*np.pi/5, q)), int(R*.045), colour(dark).tolist(), -1, cv2.LINE_AA)
        else:
            for a in np.linspace(-.95, .95, 6):
                cv2.line(top, tuple(int(v) for v in put_(np.pi, .3)), tuple(int(v) for v in put_(a, .9)), colour(dark).tolist(), 5, cv2.LINE_AA)
        top, mask = (cv2.resize(a, (s, s), interpolation=cv2.INTER_AREA) for a in (top, mask))
        at_ = np.ix_(np.arange(cy, cy+s) % N, np.arange(cx, cx+s) % N)
        shadow = np.roll(cv2.GaussianBlur(mask, (0, 0), 2.2), (2, 2), (0, 1))
        im[at_] = im[at_]*(1-.34*shadow[..., None])*(1-mask[..., None])+top*mask[..., None]
    lay(74, 92, 13, .5, "F6E4D2", "D9B49C"), lay(330, 200, 11, -1.9, "EFC9B4", "CF9A84"), lay(200, 402, 12, 2.6, "F8EEDF", "D8BFA0")
    lay(404, 380, 19, .3, "DE8A5C", "F4B98A", True)
    return im


def steel():
    """Chequer plate: raised bars that lie across each other, rubbed bright on top, in plates of four studs with a screw in every corner."""
    y, x = np.mgrid[0:N, 0:N].astype("f")
    high = np.zeros((N, N), "f")
    for i in range(16):
        for j in range(16):
            dx, dy = around(x, y, j*32+16, i*32+16)
            s = 1 if (i+j) % 2 else -1
            high = np.maximum(high, np.clip(1-((dx*s+dy)/20.5)**2-np.abs(dx-dy*s)/5.8, 0, 1)**.6)
    edge = np.minimum(np.minimum(x % 256, 256-x % 256), np.minimum(y % 256, 256-y % 256))
    high *= np.clip((edge-9)/3, 0, 1)
    im = colour("98A1AA")*((lit(high*3.4, .34)+.13*np.clip(high*1.5, 0, 1))*(1+.05*waves(81, 46))*(1+.09*np.clip(waves(82, 30)-.35, 0, 1)))[..., None]
    im *= 1+.07*grain("metal_plate_02")
    for cx in (22, 234, 278, 490):
        for cy in (22, 234, 278, 490):
            dx, dy = x-cx, y-cy
            r = np.hypot(dx, dy)
            a = np.clip(8.5-r, 0, 1)[..., None]
            head = colour("B4BCC3")*(1-.22*(dx*.5+dy*.8)/8.5-.5*(np.abs(dx*.8+dy*.6) < 1.1)*(r < 6)-.25*np.clip((r-6.5)/2, 0, 1))[..., None]
            im = im*(1-.3*np.exp(-((r-9.5)/2)**2))[..., None]*(1-a)+head*a
    return im*(1-.5*np.exp(-(edge/1.6)**2)+.1*np.exp(-((edge-4)/1.4)**2))[..., None]


def crust():
    """Lava that has cooled: dark plates with a little warmth left in the cracks, so that whatever stands on it can still be seen."""
    _, edge, tone = cells(23, 24, 15)
    wide = 1.6+2.0*np.clip(.5+waves(25, 60), 0, 1)
    high = np.clip(edge/20, 0, 1)**.5*13+1.5*waves(24, 7)+2.2*waves(26, 18)
    im = colour("51444A")*(lit(blurred(high, .9), .30)*(.90+.24*tone))[..., None]*(1+.16*grain("burned_ground_01"))
    heat = np.clip(.45+.75*waves(27, 75), .1, 1)
    crack = np.clip((wide-edge)/1.6, 0, 1)
    for much, tone_ in ((.38*heat*np.exp(-(edge/(wide*3.2))**2), "B4472A"), (crack, "4A2420"), (crack*(.35+.65*heat), "E8632F"), (.8*heat*np.clip((wide*.5-edge)/1.4, 0, 1), "FFB25C")):
        im = im*(1-np.clip(much, 0, 1)[..., None])+colour(tone_)*np.clip(much, 0, 1)[..., None]
    return im


MADE = {
    "OfficeWallPadded": padded, "OfficeWallLogs": logs, "OfficeWallIce": glacier, "OfficeFloorSand": sand, "OfficeFloorSteel": steel, "OfficeFloorLava": crust,
    "OfficeWallBoxes": boxes, "OfficeWallBrick": brick, "OfficeWallMarble": panels, "OfficeFloorLawn": lawn, "OfficeFloorPool": pool, "OfficeFloorMarble": slabs,
    "OfficeWallPlum": lambda: paper("83487A", "935488", "clip"), "OfficeWallStripe": lambda: paper("7A4D9A", "885BA8", "stripe"), "OfficeWallTeal": lambda: paper("3F7F86", "4C8F95", "dot"),
    "OfficeFloorOak": lambda: wood("B9773F", "5F3620"), "OfficeFloorPlum": lambda: cloth("7E4E8C"), "OfficeFloorCheck": lambda: check("E9D7C2", "8E5E86"),
    "OfficeFelt": lambda: cloth("52A892", k=.13), "OfficePlanks": lambda: wood("C98249", "6E3C28", 4, k=.2), "OfficeWood": lambda: wood("7E4648", "43212C", 2, "dark_wood", .2, 3),
    "OfficeCover": lambda: cloth("7557B8", k=.08),
}


def main(out, names=()):
    out = pathlib.Path(out)
    out.mkdir(parents=True, exist_ok=True)
    for name in names or MADE:
        cv2.imwrite(str(out/f"{name}.png"), np.clip(MADE[name](), 0, 255).astype("uint8"))
    print(len(names or MADE), "tiled pictures")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
