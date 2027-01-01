"""The two finds that only turn up in one way: the crystal of a fallen meteor and the egg of the warm nest. After assets/previews/Concept_Items_Extra.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bits import *


def lit(c, r, h, rot, ms, turn=.3, tip=.24, glow="g_cyan", squash=.9):
    """A crystal whose light shines through the middle of its sides."""
    n = 6
    ring_ = lambda k, z: [Vector((r*k*cos(2*pi*i/n+turn), r*k*squash*sin(2*pi*i/n+turn), z)) for i in range(n)]
    low, mid, top = ring_(.78, 0), ring_(1, h*(1-tip)), ring_(.2, h)
    low = [v for v in low]
    mid = [v+Vector((0, 0, h*.06*sin(i*2.1))) for i, v in enumerate(mid)]
    with at(c, rot):
        bm = bmesh.new()
        A, M, O = ([bm.verts.new(v) for v in q] for q in (low, mid, top))
        for i in range(n):
            j = (i+1) % n
            bm.faces.new((A[i], A[j], M[j], M[i])).material_index = i % 2
            bm.faces.new((M[i], M[j], O[j], O[i])).material_index = 2 if i % 2 else 0
        bm.faces.new(O)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        emit(bm, ms, 1)
        for i in range(n):
            a, b_, p, q = low[i], low[(i+1) % n], mid[i], mid[(i+1) % n]
            out = (b_-a).cross(p-a).normalized()
            at_ = lambda s, t: tuple((a*(1-s)+b_*s)*(1-t)+(p*(1-s)+q*s)*t+out*.006)
            pts = [at_(s, t) for s, t in ((.22, .05), (.78, .05), (.83, .42), (.7, .68), (.46, .76), (.24, .6), (.17, .3))]
            bm = bmesh.new()
            bm.faces.new([bm.verts.new(v) for v in pts])
            bm.normal_update()
            if sum(f.normal.dot(out) for f in bm.faces) < 0:
                bmesh.ops.reverse_faces(bm, faces=bm.faces)
            emit(bm, glow, 1)


def crystal():
    with at(scale=.88):
        crystal_()


def crystal_():
    f = S.both(S.rough(S.join(S.ball((0, 0, .1), (.5, .46, .2)), S.ball((.14, -.2, .2), (.26, .22, .16)), S.ball((-.2, .12, .16), (.26, .26, .14)), k=.08), .018, .12), lambda p: .003-p[:, 2], .01)
    pits = [((.2, -.37, .27), .1), ((-.25, -.37, .18), .07), ((-.05, -.46, .1), .045), ((.4, -.2, .2), .06), ((-.45, -.05, .17), .06), ((.1, .42, .2), .09), ((-.25, .36, .2), .06), ((.42, .15, .17), .06), ((.02, -.42, .24), .03)]
    f = S.cut(f, *[S.ball(c, r) for c, r in pits], k=.02)
    S.sculpt(f, (-.6, -.6, 0), (.6, .6, .5), "vmoonrock:stone", 1500, 100)
    ms = ["vcrysB:gloss", "vcrysC:gloss", "vcrysA:gloss"]
    lit((-.02, .06, .18), .2, 1.24, (2, -3, 0), ms), lit((.2, .0, .2), .145, .78, (4, 24, 0), ms, .8), lit((-.26, -.06, .16), .125, .62, (6, -19, 0), ms, .1)


def egg():
    c, zc = (0, 0), .9
    def body(p):
        z = p[:, 2]-zc
        k = np.where(z > 0, .88, .7)                                                 # pointed above
        w = 1-.1*np.clip(z/.88, 0, 1)
        q = np.sqrt((p[:, 0]/w)**2+(p[:, 1]/w)**2+(z*.58/k)**2)
        return (q-.58)*.8
    g = np.random.default_rng(8)
    v = g.normal(size=(27, 3))
    v /= np.linalg.norm(v, axis=1, keepdims=True)
    size = g.uniform(.09, .22, 27)
    def speck(p):
        d = (p-np.array((0, 0, zc)))*np.array((1, 1, .74))
        d = d/np.maximum(np.linalg.norm(d, axis=1, keepdims=True), 1e-6)
        wob = .03*np.sin(d[:, 0]*13+d[:, 2]*9)+.03*np.sin(d[:, 1]*12-d[:, 2]*14)
        return (np.linalg.norm(d[:, None]-v[None], axis=2)-size).min(axis=1)+wob
    S.sculpt(body, (-.65, -.65, .25), (.65, .65, 1.95), "vegg:plaster", 1850, 150, tone=lambda p: "veggD:plaster" if speck(p[None])[0] < 0 else None, lines=(speck,))
    for i in range(54):                                                              # the small ones
        a, z = 137.5*i, .5+1.15*((i*.618) % 1)
        d = Vector((sin(rad(a)), -cos(rad(a)), 0))
        p = S.touch(body, tuple(d*2+Vector((0, 0, z))), tuple(-d), 4)
        if p is not None and speck(np.array([p], "f"))[0] > .03:
            n = Vector((p[0], p[1], (p[2]-zc)*.5)).normalized().to_track_quat("Z", "Y").to_euler()
            with at(tuple(Vector(tuple(p))*1.0), tuple(degrees(v_) for v_ in n)):
                flat([(x, y, .006) for x, y in disc(float(g.uniform(.024, .05)), 7)], "veggD:plaster")
    def crack(pts, r, lift, m):
        out = []
        for a, z in pts:
            d = (-sin(rad(a))*-1, -cos(rad(a)))
            p = S.touch(body, (d[0]*2, d[1]*2, z), (-d[0], -d[1], 0), 4)
            n = Vector((d[0], d[1], .25 if z > 1.2 else 0)).normalized()
            out.append(tuple(Vector(tuple(p))+n*lift))
        W(out, [r*(.45+.55*sin(pi*(.15+.7*i/(len(out)-1)))) for i in range(len(out))], m, 4)
    main = [(-34, 1.5), (-26, 1.36), (-32, 1.22), (-12, 1.13), (-4, .98), (8, .86), (2, .74), (-14, .62), (-20, .46)]
    others = [[(8, .86), (30, .84), (40, .76), (54, .82)], [(-12, 1.13), (8, 1.24), (16, 1.38), (26, 1.42), (20, 1.58)], [(26, 1.42), (44, 1.3), (48, 1.12), (62, 1.0)], [(-32, 1.22), (-52, 1.16), (-62, 1.0)],
              [(150, 1.4), (165, 1.22), (158, 1.06), (178, .92), (172, .74)], [(178, .92), (200, .98), (214, .86)], [(165, 1.22), (190, 1.32), (206, 1.24)]]
    for p in [main]+others:
        crack(p, .034, .0, "veggD:plaster"), crack(p, .019, .024, "g_fire")
    g = np.random.default_rng(3)
    n = 13
    for i in range(n):                                                               # the nest
        a = 2*pi*i/n
        q, r = float(g.uniform(.5, .55)), float(g.uniform(.15, .21))
        ico((q*cos(a), q*sin(a), r*.86), (r*1.1, r, r*.95), "vlavaR:stone" if i in (1, 5, 9, 11) else "vlava:stone", 2 if i % 3 == 0 else 1, .16, 2.2, rot=(0, 0, 40*i), seed=i, flat=True)
    for i in range(6):
        a = 2*pi*i/6+.3
        r = float(g.uniform(.1, .13))
        ico((.44*cos(a), .44*sin(a), .34), r, "vlava:stone", 1, .2, 2, seed=i+20, flat=True)


if __name__ == "__main__":
    models({"MoonCrystal": crystal, "WarmEgg": egg})
