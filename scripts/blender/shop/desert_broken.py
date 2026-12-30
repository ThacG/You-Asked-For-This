"""What is left of the things in the desert, built after assets/previews/Concept_DesertBroken_A.png.

Chunk* fly through the air, so they are small and turn around their middle. Wreck* stay lying where something broke and are kept low,
because everybody walks over them."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../boss_desk")]
from desert_more import *

CLAYPOT, FLESH, WOODY = "brick:adobe", "rot:food", "crust:wood"
RED_, CREAM_ = "brick:canvas", "cream:canvas"


def shard(c, r, z0, z1, a0, a1, rot=(0, 0, 0), band=False, m=CLAYPOT, thick=.2, k=7, lift=0):
    """A curved piece out of the belly of a jar with torn edges. Between the angles a0 and a1, the heights z0 and z1."""
    tear = [[u(-.12, .12) for _ in range(k+1)] for _ in range(2)]
    def ringat(i, inner):
        a = rad(a0+(a1-a0)*i/k)
        rows = []
        for t in (0, .3, .52, .74, 1):
            z = z0+(z1-z0)*t
            if t in (0, 1):
                z += tear[int(t)][i]*(z1-z0)*1.3
            q = r*(1-.42*((z/r)**2))-(thick if inner else 0)
            rows.append((cos(a)*q, sin(a)*q, z))
        return rows
    with at(c, rot):
        with at((-r*.8, 0, 0)):
            outer, inner = [ringat(i, False) for i in range(k+1)], [ringat(i, True) for i in range(k+1)]
            def skin(rows, m_, out):
                for j in range(4):
                    bm = bmesh.new()
                    for i in range(k):
                        q = [rows[i][j], rows[i+1][j], rows[i+1][j+1], rows[i][j+1]]
                        bm.faces.new([bm.verts.new(v) for v in (q if out else q[::-1])])
                    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
                    emit(bm, "cream:adobe" if band and out and j in (1, 2) else m_, 60)
            skin(outer, m, True), skin(inner, CLAYPOT, False)
            rim = [(outer[i][0], inner[i][0]) for i in range(k+1)]+[(outer[k][j], inner[k][j]) for j in range(1, 5)]+[(outer[i][4], inner[i][4]) for i in range(k-1, -1, -1)]+[(outer[0][j], inner[0][j]) for j in range(3, -1, -1)]
            bm = bmesh.new()                                        # the broken edge is lighter all the way round
            for (a, b), (c_, d) in zip(rim, rim[1:]):
                bm.faces.new([bm.verts.new(v) for v in (a, b, d, c_)])
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
            emit(bm, "tan:adobe", 40)
            if band:                                                # a zigzag of blue tiles
                n = 6
                for i in range(n):
                    a = rad(a0+(a1-a0)*(i+.5)/n)
                    z = z0+(z1-z0)*.52
                    q = r*(1-.42*((z/r)**2))+.015
                    with at((cos(a)*q, sin(a)*q, z), (0, 0, math.degrees(a)+90)):
                        w = r*rad(abs(a1-a0))/n
                        for s, x in ((1, -.25), (-1, .25)):
                            box((x*w, 0, 0), (w*.66, .04, r*.06), "glazeL:adobe", 0, (0, -s*42, 0), seg=1)


def chunk_shard(i):
    spec = [(1.5, -.55, .75, -34, 34, True), (1.4, -.2, .8, -28, 26, False), (1.3, -.6, .35, -36, 28, False)][i]
    return lambda: shard((0, 0, 0), *spec[:5], (0, 8, 0), spec[5], k=6)


def log(length, r, folds=10, tris=520, both_=True):
    """A piece of cactus trunk, standing up."""
    skin = lambda p: S.pipe((0, 0, 0), r, length+3, 2)(p)+r*.16*np.abs(np.sin(np.arctan2(p[:, 1], p[:, 0])*folds/2))
    chopped = lambda p: np.maximum(skin(p), np.abs(p[:, 2]+p[:, 0]*.12)-length/2)
    S.sculpt(chopped, (-r-.2, -r-.2, -length/2-.2), (r+.2, r+.2, length/2+.2), GREEN, tris, 60,
             tone=lambda mid: FLESH if abs(mid[2]+mid[0]*.12) > length/2-.04 else None)
    for s in sides2 if both_ else (1,):
        cyl((0, 0, s*length/2), r*.36, .07, WOODY, (0, 7, 0), .02, 9)
    spots = [((cos(a)*r*2, sin(a)*r*2, z), (-cos(a), -sin(a), 0)) for i in range(folds) for a in [i*2*pi/folds] for z in ((-.24*length, .18*length) if i % 2 else (-.02*length,))]
    spines(chopped, spots, .3)


def chunk_log(big):
    return lambda: log(2.3 if big else 1.25, .72 if big else .68, 10, 520 if big else 380)


def chunk_carved(big):
    def make():
        if big:
            hewn((0, 0, 0), (2.5, 1.5, 1.35), STONE, 420, 60, 3, .05, .97, chips=3, low=False, seed=3)
            box((0, -.74, .5), (2.1, .26, .16), "tan:carved", .03, seg=1)
            for x in (-.55, .55):
                torus((x, -.76, -.45), .4, .11, "tan:carved", (90, 0, 0), n=9, k=5, arc=180)
        else:
            hewn((0, 0, 0), (1.4, 1.2, 1), STONE, 240, 40, 6, .05, .8, chips=2, low=False, seed=8)
    return make


def wreck_pots():
    """Half of the belly still stands."""
    bowl = S.cut(S.ball((.7, .4, 1.05), (1.75, 1.7, 1.55)), S.ball((.7, .4, 1.15), (1.5, 1.45, 1.35)), S.block((.7, .4, 3), (5, 5, 2.4), .1, (6, -10, 0)),
                 *[S.boulder((.7+cos(a)*1.6, .4+sin(a)*1.6, 1.75), (.9, .9, w), 5, .03, .4, (u(0, 60), u(0, 60), 0)) for a, w in ((.2, 1.1), (1.5, .7), (2.7, 1.3), (3.9, .8), (5, 1.2))], k=.03)
    inside = lambda q: np.linalg.norm((q-np.array([.7, .4, 1.15]))/np.array([1.5, 1.45, 1.35])) < 1.02
    S.sculpt(bowl, (-1.4, -1.6, -.3), (2.8, 2.4, 2.6), CLAYPOT, 1500, 120, tone=lambda q: CLAYPOT if inside(q) else "tan:adobe" if 1.02 <= np.linalg.norm((q-np.array([.7, .4, 1.15]))/np.array([1.5, 1.45, 1.35])) < 1.08 and q[2] > 1.5 else "cream:adobe" if .72 < q[2] < 1.42 else None)
    for i in range(11):                                              # the zigzag round the belly
        a = rad(178+i*18)
        with at((.7+cos(a)*1.76, .4+sin(a)*1.71, 1.06), (0, 0, math.degrees(a)+90)):
            for s, x in ((1, -.13), (-1, .13)):
                box((x, 0, 0), (.4, .06, .14), "glazeL:adobe", 0, (0, -s*46, 0), seg=1)
    with at((-1.95, -.35, .62), (90, 0, 62)):                        # the neck with its handles
        lathe([(.95, -.75), (.62, -.2), (.55, .3), (.78, .62), (.66, .66), (.42, .3), (.48, -.2), (.8, -.72), (.95, -.75)], [CLAYPOT]*3+["tan:adobe"]+[CLAYPOT]*3+["tan:adobe"], n=16)
        for s in sides2:
            sweep(curve([(s*.55, 0, .42), (s*1.15, 0, .5), (s*1.35, 0, .05), (s*1.02, 0, -.42), (s*.72, 0, -.4)], 3), .15, CLAYPOT, 7)
    for x, y, a, tip, b in ((-.6, -2, 200, 84, False), (1.7, -1.9, 285, 76, True), (-2.7, 1.5, 120, 88, False), (3, .9, 20, 80, False)):
        with at((x, y, .2), (0, 0, a)):
            shard((0, 0, 0), 1.15, -.5, .6, -34, 34, (0, -tip, 0), b, k=5)
    for x, y, q in ((-.9, -.95, .3), (.4, -2.3, .2), (2.9, -.9, .24), (-1.4, 1.9, .26)):
        hewn((x, y, q*.35), (q*1.5, q*1.1, q), CLAYPOT, 26, 12, 4, .04, .8, (0, 0, u(0, 90)), 0)


def snapped(x, y, z, long, w, h, m, rot):
    """A board whose ends broke off in splinters."""
    with at((x, y, z), rot):
        for part in sides2:
            n = 4
            for i in range(n):
                out = u(.05, .55) if long > 2 else u(.05, .25)
                a = -w/2+(i+.5)*w/n
                loft([[(part*long*.5-part*.02, a+dy*w/n*.5, dz*h/2) for dy, dz in ((-1, -1), (1, -1), (1, 1), (-1, 1))][::part],
                      [(part*(long*.5+out*.6), a+dy*w/n*.46, dz*h*.42) for dy, dz in ((-1, -1), (1, -1), (1, 1), (-1, 1))][::part],
                      [(part*(long*.5+out), a+dy*.02, dz*.02) for dy, dz in ((-1, -1), (1, -1), (1, 1), (-1, 1))][::part]], pale, 30)
        box((0, 0, 0), (long, w, h), m, min(w, h)*.1, seg=1)


def draped(nx, ny, at_, mat, torn=(), thick=.05):
    """Cloth that lies over things. at_(i/nx, j/ny) gives the point, mat(i, j) the colour, torn are squares that are missing."""
    P = [[Vector(at_(i/nx, j/ny)) for j in range(ny+1)] for i in range(nx+1)]
    kinds = {mat(i, j) for i in range(nx) for j in range(ny)}
    for m in kinds:
        for up in (1, -1):
            bm = bmesh.new()
            for i in range(nx):
                for j in range(ny):
                    if (i, j) in torn or mat(i, j) != m:
                        continue
                    q = [P[i][j], P[i+1][j], P[i+1][j+1], P[i][j+1]]
                    f = bm.faces.new([bm.verts.new(v+Vector((0, 0, thick*up))) for v in q])
                    f.normal_update()
                    if (f.normal.z > 0) != (up > 0):
                        f.normal_flip()
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0005)
            emit(bm, m, 70)


def oranges(spots):
    for x, y, z, r in spots:
        ico((x, y, z), r, "orange:food", 2)
        cyl((x+.03, y, z+r*.97), r*.12, r*.12, "moss:leaf", b=0, n=5)


def wreck_stall():
    """The roof came down on the oranges."""
    for x, y, z, long, w, h, m, r in ((-1.6, -.9, .3, 8.6, .95, .5, wood, (0, 1, 14)), (1.8, .5, .32, 9, .9, .48, dark, (0, -1, -11)), (-.4, 1.9, .34, 7.4, 1, .5, wood, (0, 1.5, 3)), (2.8, -2, .26, 5.6, .85, .42, wood, (0, 0, 24)), (-3.6, 2.4, .3, 4.6, .8, .46, dark, (0, 0, -36)),
                                      (-4.4, -.4, .62, 6.4, .62, .62, dark, (0, -9, 68)), (4.5, .6, .74, 6, .62, .62, wood, (0, 10, 77))):
        snapped(x, y, z, long, w, h, m, r)
    def cloth(s, t):
        x, y = -4.6+9.2*s, 3.3-5.4*t
        lump = 1.35*math.exp(-((x+1.2)/1.7)**2-((y-1)/1.4)**2)+.95*math.exp(-((x-2.7)/1.3)**2-((y-.2)/1.3)**2)
        fold = .16*sin(x*2.5+y)+.1*sin(y*3.1-x)
        ragged = (.45*sin(s*31)+.3*sin(s*17+2))*(t > .99)
        return (x+.25*sin(y*1.4), y+ragged, max(.5, .74+lump+fold*(1 if .03 < t < .97 else .4)-1*(t > .99)*.35))
    draped(27, 9, cloth, lambda i, j: RED_ if (i//3) % 2 == 0 else CREAM_, {(4, 8), (5, 8), (5, 7), (12, 8), (13, 8), (13, 7), (13, 6), (20, 8), (21, 8), (22, 8), (21, 7), (25, 0), (26, 0), (26, 1), (9, 8)})
    with at((-2.7, -2.6, 0), (0, 0, 18)):                            # the crate they fell out of
        for s in sides2:
            box((s*.95, 0, .62), (.16, 1.8, 1.15), wood, .03, seg=1)
            box((0, s*.88, .6), (1.95, .14, 1.1), pale if s < 0 else wood, .03, seg=1)
        box((0, 0, .16), (1.9, 1.7, .16), dark, 0, seg=1)
        oranges(((-.45, -.35, .8, .44), (.42, -.3, .84, .46), (0, .4, .86, .45), (.1, -.05, 1.35, .42)))
    oranges(((-.6, -3.4, .42, .44), (.9, -3.9, .4, .42), (-4.7, -3.2, .42, .43), (3.9, -3.3, .4, .42)))
    for s in sides2:
        for z in (-.25, 0, .25):
            torus((s*4.45, .5*s, .85), .62, .1, rope, (90, 0, 72+z*40), n=9, k=4)


def wreck_tent():
    """The pole gave up, the cloth lies where it fell."""
    CORNERS = (22, 78, 150, 205, 262, 318)
    def cloth(s, t):
        a, r = 2*pi*s, t
        near = min(abs((a-rad(c)+pi) % (2*pi)-pi) for c in CORNERS)      # pulled out to the corners, hollow between them
        reach = 4.9+2.6*math.exp(-(near/.2)**2)+.8*math.exp(-(near/.5)**2)
        x, y = cos(a)*r*reach*1.06, sin(a)*r*reach*.8
        ridge = 2.35*math.exp(-abs((y-.12*x)/1.25)**1.25)*math.exp(-((x+1.4)/3.3)**2)
        fold = (.42*math.exp(-(near/.16)**2)+.16*sin(a*13)+.08*sin(a*23+r*3))*r*(1-r*.55)
        return (x, y, max(.1, .16+ridge+fold))
    draped(66, 8, cloth, lambda i, j: "tan:canvas" if j == 7 else CREAM_, {(52, 4), (52, 5), (53, 4), (53, 5), (54, 5), (53, 3), (18, 5), (19, 5), (19, 6), (43, 6), (44, 6), (44, 5)}, .05)
    with at((-.4, .1, 2.12), (0, 7, 7)):
        snapped(-1.4, 0, 0, 5.6, .5, .5, wood, (0, 0, 0))
    snapped(4.2, -2.5, .55, 5, .5, .5, dark, (0, 4, -34))
    for z in (-.24, 0, .24):
        torus((-3.2+z, -.25, 2.45), .46, .1, rope, (0, 90, 7), n=9, k=4)
    for x, y, x2, y2 in ((-6.6, 3, -8, 3.4), (7, 2.3, 8.3, 2.7), (-7, -2.6, -8.2, -3.2), (5.6, -4, 6.7, -4.9)):
        sweep(curve([(x*.86, y*.86, .4), (x, y, .13), ((x+x2)/2+.5, (y+y2)/2-.4, .1), (x2, y2, .3)], 4), .1, rope, 5)
        with at((x2, y2, 0), (18, 14, 0)):
            cyl((0, 0, .35), .16, 1, iron, b=.02, n=7)
            cyl((0, 0, .86), .34, .14, iron, b=.03, n=9)


def wheel(r=2.1):
    """A wheel that lost a piece of its rim."""
    k = 13
    for i in range(k):
        if i in (8, 9):
            continue
        a = i*360/k
        sector(r-.36, r, a+.6, a+360/k-.6, .46, wood, -.23, .03, 3)
        sector(r, r+.08, a, a+360/k, .5, iron, -.25, 0, 3)
    for i in range(9):
        a = i*40+9
        with at(rot=(0, 0, a)):
            long = r-.3 if i not in (5,) else r*.55
            box((long/2+.2, 0, 0), (long-.1, .26, .26), pale if i % 2 else wood, .03, seg=1)
    cyl((0, 0, 0), .46, .8, dark, b=.08, n=12)
    cyl((0, 0, .1), .27, .85, iron, b=.05, n=10)


def wreck_cart():
    for x, y, z, long, w, h, m, r in ((-.6, 1.5, .3, 8.4, 1, .42, wood, (0, 1, 8)), (.5, .3, .34, 8.8, 1.05, .42, dark, (0, -1, -6)), (-.9, -1.1, .3, 7.6, 1, .42, wood, (0, 1, 13)), (.9, 1.1, .8, 6.6, .95, .4, pale, (0, 4, 27)),
                                      (-1.6, .3, .78, 6, .9, .38, wood, (3, -4, -24)), (3.3, -2.1, .26, 3.4, .8, .4, dark, (0, 0, 40)), (-3.7, -2.5, .24, 2.2, .7, .36, pale, (0, 0, -18)), (1, -3, .24, 1.7, .6, .36, wood, (0, 0, 12)), (-4.2, 1.7, .7, 3.6, .6, .6, dark, (0, 14, 82))):
        snapped(x, y, z, long, w, h, m, r)
    for x, y in ((-2.2, 1.35), (2.4, 1.9), (2.1, .12), (-2.6, -1.5)):
        cyl((x, y, .56), .14, .12, iron, b=.02, n=7)
    with at((1.5, -.9, 1.18), (13, -9, 20)):
        wheel()


def wreck_drums():
    """Squashed, but still a barrel."""
    hull = lambda p: S.pipe((0, 0, 1.25), 1.42, 4.3, 0)(p)-.1*np.exp(-((np.abs(p[:, 0])-.72)/.1)**2)-.08*np.exp(-((np.abs(p[:, 0])-2.05)/.12)**2)
    dented = S.cut(hull, S.boulder((-.1, -.3, 2.95), (1.7, 3.4, 1.7), 7, .3, .5, (0, 14, 24)), S.boulder((1.1, -1.75, 1.7), (1.3, 1.3, 1.6), 6, .25, .5, (20, 0, 0)), k=.12)
    room, bite = S.pipe((.4, 0, 1.25), 1.27, 5.2, 0), S.boulder((2.5, -.7, .4), (1, 1, .9), 5, .05, .5)
    can = S.cut(lambda p: np.maximum(dented(p), -np.maximum(room(p), dented(p)+.17)), bite, k=.03)    # a dent goes inwards, it makes no hole
    with at((-.2, .5, -.12), (0, 0, 204)):
        S.sculpt(can, (-2.5, -1.8, -.4), (2.5, 1.8, 3), BODY, 1700, 110, tone=lambda q: "woodD:rustpaint" if dented(np.array([q], np.float32))[0] < -.09 else None)
        cyl((-2.02, 0, 1.25), 1.3, .12, BODY, (0, 90, 0), .02, 18)
    with at((2.7, -2, .16), (7, -5, 0)):
        lathe([(0, -.1), (1.4, -.1), (1.5, .02), (1.5, .16), (1.38, .2), (1.3, .08), (0, .08)], BODY, n=20)
        tube((.55, .3, .16), .16, .3, .2, iron, b=.03, n=10)
    for x, y, a in ((-2.4, -1.7, 30), (.6, -2.5, -20)):
        plate([(-.5, -.22), (.4, -.34), (.55, .16), (-.2, .36)], .1, BODY, (x, y, .08), (5, -7, a), .02, seg=1)


BROKEN = {"ChunkShardA": chunk_shard(0), "ChunkShardB": chunk_shard(1), "ChunkShardC": chunk_shard(2), "ChunkCactusA": chunk_log(True), "ChunkCactusB": chunk_log(False), "ChunkCarvedA": chunk_carved(True), "ChunkCarvedB": chunk_carved(False),
          "WreckPots": wreck_pots, "WreckStall": wreck_stall, "WreckTent": wreck_tent, "WreckCart": wreck_cart, "WreckDrums": wreck_drums}

if __name__ == "__main__":
    import kit
    kit.shade = soft_shade
    kit.run({k: (lambda f=f: (f(), {"ground": None})[1]) for k, f in BROKEN.items()})
