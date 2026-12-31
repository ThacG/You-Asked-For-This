"""What the houses and things of the new city have in common: windows, corner stones, cornices, roofs, chimneys, awnings, lamps, plants.
Studs, Z up, front -Y. Everything on a wall is written as seen from outside: x to the right, z up, -y towards the street."""
import os
import sys

sys.dont_write_bytecode = True
here = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [here, os.path.join(here, "../shop"), os.path.join(here, "../boss_desk"), os.path.join(here, "../../materials")]
from coast import *  # noqa: F403
import kit
import tones

tones.add(kit)

BRICK, BRICKD, BROWN, PLASTER = "tbrick:bricks", "tbrickD:bricks", "tbrown:bricks", "tplaster:oldplaster"
STONE, STONED, STONEL, STONEB, STONEC = "tstone:sett", "tstoneD:sett", "tstoneL:sett", "tstoneB:sett", "tstoneC:sett"
SLATE, LEAD = "tslate:slates", "tslateD:coat"
IRON, IRONL, CHROME = "tiron:ironwork", "tironL:ironwork", "tchrome:shiny"
RED, REDD, CREAM = "tred:coat", "tredD:coat", "tcream:coat"
TIMBER, TIMBERD = "twood:paintwood", "twoodD:paintwood"
LEAF = ("tleaf:leaf", "tleafL:leaf", "tleafD:leaf")
GLOW = "g_warm"


ROOMS = []                                                  # boxes (x0, x1, y0, y1, z0, z1) of rooms upstairs: people see them, although no ray from outside gets there


def seen(tris, ground, reach):
    """Leaves out what nobody can ever see, then shades like the beach does."""
    if ground is None:                                      # hangs in the air and turns
        return [(*t, [1, 1, 1]) for t in tris]
    solid = [t for t in tris if t[2] != "glass"]
    tree = kit.BVHTree.FromPolygons([tuple(v) for p, *_ in solid for v in p], [(i, i+1, i+2) for i in range(0, len(solid)*3, 3)])
    rays, out = kit._rays(120), []
    for t in tris:
        p = t[0]
        f = (p[1]-p[0]).cross(p[2]-p[0]).normalized()
        c = (p[0]+p[1]+p[2])/3
        if any(r[0] < c.x < r[1] and r[2] < c.y < r[3] and r[4] < c.z < r[5] for r in ROOMS):
            out.append(t)
            continue
        if max(v.z for v in p) <= 0 or (f.z < -.97 and c.z < .1):
            continue
        k = min(7, 2+int(max((p[1]-p[0]).length, (p[2]-p[1]).length, (p[0]-p[2]).length)/1.6))
        spots = [c]+[c*.012+(p[0]*a+p[1]*b+p[2]*(k-a-b))*(.988/k) for a in range(k+1) for b in range(k+1-a)]
        if t[2] == "glass" or any(d.dot(f) > .05 and d.z > -.75 and tree.ray_cast(q+f*.006, d, 300)[0] is None for q in spots for d in rays):
            out.append(t)
    return desert_big.soft_shade(out, ground, reach)


def run(models):
    kit.shade = seen
    kit.run(models)


class wall(at):
    """The surface of a house: 0 the front, 1 the right side, 2 the back, 3 the left side as seen from the street."""
    def __init__(self, side, w, d, cy=0.):
        super().__init__(((0, -d/2+cy, 0), (w/2, cy, 0), (0, d/2+cy, 0), (-w/2, cy, 0))[side], (0, 0, 90*side))


def quad(x0, x1, z0, z1, y, m):
    one([[(x0, y, z0), (x1, y, z0)], [(x0, y, z1), (x1, y, z1)]], m)


def bar(a, b, w, m, d=None):
    """A straight square bar between two points."""
    a, b = Vector(a), Vector(b)
    q = (b-a).to_track_quat("Z", "Y").to_matrix().to_4x4()
    STACK.append(STACK[-1] @ Matrix.Translation((a+b)/2) @ q)
    box((0, 0, 0), (w, d or w, (b-a).length), m, 0, seg=1)
    STACK.pop()


def window(x, z, w=4.4, h=6.2, trim=STONE, sash=TIMBERD, blind=None, lit=GLOW, arch_=False, plain=False, bars=(1, 1), head=.9, soft=.1):
    """A window on a wall, x its middle and z its lower edge."""
    quad(x-w/2, x+w/2, z, z+h, -.05, lit)
    t = .3
    for s in sides2:
        plank(x+s*(w/2-t/2), -.13, z+h/2, t, .3, h, sash)
        plank(x, -.13, z+h/2+s*(h/2-t/2), w-2*t, .3, t, sash)
    for i in range(bars[0]):
        plank(x+w*((i+1)/(bars[0]+1)-.5), -.12, z+h/2, .2, .22, h-2*t, sash)
    for i in range(bars[1]):
        plank(x, -.14, z+h*(i+1)/(bars[1]+1), w-2*t, .26, .22, sash)
    if lit == GLOW and not plain and soft:                      # curtains, so that no window is an empty light
        for s in sides2:
            a, b = x+s*(w/2-t), x+s*w*.2
            p = [(a, z+t), (x+s*w*.36, z+t), (x+s*w*.3, z+h*.5), (b, z+h-t), (a, z+h-t)]
            plate(p if s < 0 else p[::-1], .02, "tcurtain:cloth", (0, -.06, 0), (90, 0, 0), 0)
    if blind:
        plank(x, -.07, z+h*.86, w-2*t, .08, h*.28, blind)
    if plain:
        plank(x, -.2, z+h+.35, w+.9, .4, .7, trim)
        plank(x, -.25, z-.2, w+.9, .5, .4, trim)
        return
    for s in sides2:
        plank(x+s*(w/2+.32), -.16, z+h/2, .64, .44, h, trim)
    box((x, -.24, z+h+head/2), (w+2, .62, head), trim, soft, seg=1)
    if soft:
        box((x, -.24, z+h+head/2+.05), (.95, .86, head+.3), trim, 0, seg=1)
    box((x, -.36, z-.26), (w+2, .9, .52), trim, 0, seg=1)


def corners(w, d, z0, z1, m, cy=0., step=2.05, long=2.7, short=1.75, out=.28, sides=((-1, -1), (1, -1), (1, 1), (-1, 1))):
    """Corner stones, long and short in turn."""
    n = max(1, round((z1-z0)/step))
    h = (z1-z0)/n
    for sx, sy in sides:
        for i in range(n):
            a, b = (long, short) if i % 2 else (short, long)
            o = out+u(-.05, .05)
            box((sx*(w/2-a/2+o), cy+sy*(d/2-b/2+o), z0+(i+.5)*h), (a, b, h-.07), m, .12 if sy < 0 and z0+i*h < 13 else 0, seg=1)


def band(w, d, z, h, out, m, cy=0., b=.1):
    """A course of stone that runs all the way around."""
    box((0, cy, z+h/2), (w+2*out, d+2*out, h), m, b, seg=1)


def cornice(w, d, z, m, cy=0., out=1., h=2., teeth=1.7, sides=(0, 1, 3)):
    """Steps outwards, with brackets underneath. Its top is at z+h."""
    box((0, cy, z+h*.42), (w, d, h*.8), m, 0, seg=1)          # closes what is behind the brackets
    band(w, d, z, h*.22, out*.3, m, cy, .06)
    band(w, d, z+h*.6, h*.22, out*.78, m, cy, .08)
    band(w, d, z+h*.8, h*.2, out, m, cy, .08)
    for s in sides:
        l = w if s % 2 == 0 else d
        n = max(2, round(l/teeth))
        with wall(s, w, d, cy):
            for i in range(n):
                plank(-l/2+(i+.5)*l/n, -out*.36, z+h*.41, l/n*.45, out*.72, h*.4, m)


def frustum(w, d, z0, z1, inset, m, cy=0., inset_y=None):
    """A roof with four steep sides."""
    iy = inset if inset_y is None else inset_y
    a = [(-w/2, cy-d/2, z0), (w/2, cy-d/2, z0), (w/2, cy+d/2, z0), (-w/2, cy+d/2, z0)]
    b = [(-w/2+inset, cy-d/2+iy, z1), (w/2-inset, cy-d/2+iy, z1), (w/2-inset, cy+d/2-iy, z1), (-w/2+inset, cy+d/2-iy, z1)]
    for i in range(4):
        j = (i+1) % 4
        one([[a[i], a[j]], [b[i], b[j]]], m)
    one([[b[0], b[1]], [b[3], b[2]]], LEAD)
    for i in range(4):
        bar(a[i], b[i], .5, LEAD)


def dormer(x, y, z, w=4.6, h=5.4, m=STONEL, depth=5.):
    """A little gabled window that looks out of the roof. y is its front."""
    with at((x, y, z)):
        box((0, depth/2, h*.36), (w, depth, h*.72), m, .1, seg=1)
        plate([(-w/2, h*.7), (w/2, h*.7), (w/2, h*.74), (0, h*1.08), (-w/2, h*.74)], depth*.9, m, (0, depth*.9, 0), (90, 0, 0), 0)
        window(0, .7, w*.62, h*.62, m, plain=True)
        for s in sides2:
            with at((0, 0, h*1.16), (0, s*34, 0)):
                box((s*w*.33, depth/2-.35, 0), (w*.78, depth+.7, .36), SLATE, .06, seg=1)
        plank(0, depth/2-.35, h*1.2, .5, depth+.8, .4, LEAD)


def chimney(x, y, z, w=4.2, d=2.8, h=6., m=BRICK, pots=3):
    with at((x, y, z)):
        box((0, 0, h/2-.8), (w, d, h+1.6), m, .08, seg=1)
        box((0, 0, h*.72), (w+.4, d+.4, .5), STONE, .08, seg=1)
        box((0, 0, h+.1), (w+.8, d+.8, .7), STONE, .12, seg=1)
        for i in range(pots):
            px = (i-(pots-1)/2)*w/pots*1.02
            lathe([(.48, h+.4), (.42, h+1.5), (.56, h+1.55), (.56, h+1.9), (.34, h+1.9), (.3, h+1.2), (0, h+1.2)], ["tclay:ceramic"]*4+["tblack:ceramic"]*2, (px, 0, 0), n=8)


def awning(x0, x1, z, m, y=0., out=2.8, drop=2.2, n=None, hang=.95):
    """Striped cloth over a shop window, with a scalloped edge. m is a pair of colours, or one."""
    m = m if isinstance(m, tuple) else (m, m)
    n = n or max(5, round((x1-x0)/1.7))
    n += 1-n % 2
    s = (x1-x0)/n
    for i in range(n):
        a = x0+i*s
        rows = [[(a, y, z), (a+s, y, z)], [(a, y-out*.55, z-drop*.42), (a+s, y-out*.55, z-drop*.42)], [(a, y-out, z-drop), (a+s, y-out, z-drop)]]
        both(rows[::-1], m[i % 2], 70, .04)
        e, k = z-drop, hang
        fall = [(a, y-out, e-k*.55), (a+s*.25, y-out-.03, e-k*.92), (a+s*.5, y-out-.03, e-k), (a+s*.75, y-out-.03, e-k*.92), (a+s, y-out, e-k*.55)]
        both([fall, [(a+s*t, y-out, e) for t in (0, .25, .5, .75, 1)]], m[i % 2], 70, .04)
    sweep([(x0, y-out, z-drop), (x1, y-out, z-drop)], .13, IRON, 5)
    for x in (x0, x1):                                      # the triangle at the side
        pts = [(y-.02, z), (y-out*.55, z-drop*.42), (y-out, z-drop), (y-.02, z-drop)]
        both([[(x, pts[0][0], pts[0][1]), (x, pts[1][0], pts[1][1])], [(x, pts[3][0], pts[3][1]), (x, pts[2][0], pts[2][1])]], m[0], 70, .02)


def gooseneck(x, z, out=1.7, m=IRON):
    """A lamp on a bent arm over a shop sign."""
    cyl((x, -.12, z), .34, .26, m, (90, 0, 0), .04, 8)
    sweep([(x, -.1, z), (x, -out*.55, z+.75), (x, -out*.95, z+.55), (x, -out, z)], .11, m, 5, caps=False)
    lathe([(.16, .15), (.3, -.05), (.82, -.62), (.82, -.72)], m, (x, -out, z), n=10)
    lathe([(0, -.64), (.76, -.64)], GLOW, (x, -out, z), n=10, inside=True)


def wall_lamp(x, z, m=IRON, k=1.):
    """An old lantern on a bracket."""
    with at((x, 0, z), scale=k):
        plank(0, -.1, .1, .5, .2, 1.3, m)
        bar((0, -.1, .5), (0, -.9, .75), .16, m)
        lathe([(.24, -.9), (.42, .2)], GLOW, (0, -.95, 0), n=6)
        lathe([(0, -1.1), (.2, -1.05), (.32, -.9), (.3, -.85)], m, (0, -.95, 0), n=6)
        lathe([(.62, .2), (.5, .38), (.16, .75), (.1, 1.05), (0, 1.1)], m, (0, -.95, 0), n=6)
        lathe([(.2, .2), (.62, .2)], m, (0, -.95, 0), n=6, inside=True)
        for i in range(6):
            a = rad(i*60)
            bar((.26*cos(a), -.95+.26*sin(a), -.9), (.44*cos(a), -.95+.44*sin(a), .2), .07, m)


def leaves(x, y, z, r, m=None, sub=1, bump=.35, seed=1):
    """A clump of leaves with an uneven outline."""
    ico((x, y, z), r, m or rnd.choice(LEAF), sub, bump, 1.4, (u(0, 90), u(0, 90), u(0, 90)), 30, seed=seed)


def sprig(x, y, z, r, n, m=LEAF, flat=1.):
    """Thick folded leaves that stand out of a clump all around."""
    for i in range(n):
        h = 1-1.7*(i+.5)/n
        a, k = i*137.5, max(.1, 1-h*h)**.5
        p = Vector((x+r[0]*k*cos(rad(a)), y+r[1]*k*sin(rad(a)), z+r[2]*h))
        way = Vector((k*cos(rad(a)), k*sin(rad(a)), h*flat+.15)).normalized()
        q = way.to_track_quat("X", "Z").to_matrix().to_4x4()
        STACK.append(STACK[-1] @ Matrix.Translation(p) @ q)
        s = r[2]*u(.42, .6)
        lathe_leaf(s, m[i % len(m)])
        STACK.pop()


def lathe_leaf(s, m):
    """One leaf as a flat little body: four sides above, two below."""
    bm = bmesh.new()
    v = [bm.verts.new(p) for p in ((-.25*s, 0, 0), (.35*s, -.5*s, .05*s), (.35*s, .5*s, .05*s), (1.15*s, 0, -.12*s), (.35*s, 0, .24*s), (.3*s, 0, -.1*s))]
    for f in ((0, 1, 4), (0, 4, 2), (1, 3, 4), (4, 3, 2), (1, 0, 5), (0, 2, 5), (3, 1, 5), (2, 3, 5)):
        bm.faces.new([v[i] for i in f])
    emit(bm, m, 60)


def flower_box(x, z, w=4.8, blooms=None):
    """Hangs under a window sill."""
    box((x, -.85, z), (w, 1.1, .95), TIMBER, .08, seg=1)
    n = 4
    for i in range(n):
        leaves(x+(i-(n-1)/2)*w/n, -.9+u(-.1, .1), z+.72+u(-.08, .1), (w/n*.62, .68, .55), seed=i+int(x*3+z))
    for i in range(7 if blooms else 0):
        ico((x-w/2+.35+(w-.7)*i/6, -1.25+u(-.25, .3), z+1.1+u(-.15, .35)), .44, blooms[i % len(blooms)], 0, angle=80)


def pot_plant(x, y, r=1., h=4.6, z=0.):
    """A round clipped bush in a clay pot."""
    lathe([(r*.62, z), (r*.86, z+1.5), (r, z+1.55), (r, z+1.95), (r*.8, z+1.95), (0, z+1.8)], ["tclay:ceramic"]*4+["soil"], (x, y, 0), n=10)
    c = z+1.7+(h-1.7-z)*.55
    ico((x, y, c), (r*1.25, r*1.25, (h-c)), LEAF[0], 2, .16, 1.6, angle=30, seed=int(x*3))


def brick_patch(x, z, w, h, m="tbrickP:bricks", seed=3):
    """Where the plaster came off."""
    n = max(3, round(h/.62))
    left, right = [], []
    for i in range(n):
        k = sin(pi*(i+.6)/(n+.2))**.6*w/2
        a, b = -k*u(.5, 1.1), k*u(.5, 1.1)
        z0, z1 = -h/2+i*h/n, -h/2+(i+1)*h/n
        left += [(a, z0), (a, z1)]
        right += [(b, z0), (b, z1)]
    plate(right+left[::-1], .07, m, (x, 0, z), (90, 0, 0), 0)


def panel_door(x, z, w, h, m, glass=True, knob=1):
    """A shop door on a wall: frame, window above, panel below."""
    box((x, -.16, z+h/2), (w, .3, h), m, .05, seg=1)
    if glass:
        quad(x-w*.3, x+w*.3, z+h*.42, z+h*.9, -.34, GLOW)
        for s in sides2:
            plank(x+s*w*.32, -.38, z+h*.66, .2, .2, h*.5, m)
            plank(x, -.38, z+h*.66+s*h*.25, w*.68, .2, .2, m)
        plank(x, -.36, z+h*.66, .16, .16, h*.48, m)
    box((x, -.34, z+h*.21), (w*.62, .16, h*.26), m, .06, seg=1)
    ico((x+knob*w*.4, -.48, z+h*.42), .18, "tgold:metal", 1)


def stairs(x0, x1, y0, y1, z0, z1, n, m, side, dark=None):
    """Steps that rise from x0 to x1 (either way), with a closed flank to the front. People walk on the line from (x0, z0) to (x1, z1)."""
    go, rise, s = (x1-x0)/n, (z1-z0)/n, 1 if x1 > x0 else -1
    face = lambda pts: one([[pts[0], pts[1]], [pts[3], pts[2]]], m if pts[0][2] == pts[2][2] else side)
    for i in range(n):
        a, b, z = x0+i*go, x0+(i+1)*go, z0+i*rise
        riser = [(a, y1, z), (a, y0, z), (a, y0, z+rise), (a, y1, z+rise)]
        tread = [(a, y0, z+rise), (b, y0, z+rise), (b, y1, z+rise), (a, y1, z+rise)]
        flank = [(a, y0, z0), (b, y0, z0), (b, y0, z+rise), (a, y0, z+rise)]
        for pts in (riser, tread, flank):
            face(pts if s > 0 else [pts[1], pts[0], pts[3], pts[2]])


def holed(outline, hole, z, m, up=True):
    """A flat floor with an opening in it."""
    from mathutils.geometry import tessellate_polygon
    loops = [[Vector((x, y, z)) for x, y in outline], [Vector((x, y, z)) for x, y in hole]]
    flat = [v for l in loops for v in l]
    bm = bmesh.new()
    vs = [bm.verts.new(v) for v in flat]
    for t in tessellate_polygon(loops):
        a, b, c = (flat[i] for i in t)
        t = t if ((b-a).cross(c-a).z > 0) == up else t[::-1]
        if (b-a).cross(c-a).length > 1e-6:
            bm.faces.new([vs[i] for i in t])
    emit(bm, m, 30)


def railing(a, b, h=3., m=IRON, step=.75, ball=True):
    """Iron bars with points, between two spots on the ground."""
    a, b = Vector(a), Vector(b)
    n = max(2, round((b-a).length/step))
    for t in (.16, .86):
        bar(a+Vector((0, 0, h*t)), b+Vector((0, 0, h*t)), .16, m)
    for i in range(n+1):
        p = a+(b-a)*(i/n)
        thick = i in (0, n)
        plank(p.x, p.y, p.z+h/2, .3 if thick else .13, .3 if thick else .13, h, m)
        if thick and ball:
            ico((p.x, p.y, p.z+h+.15), .28, m, 1)
        elif not thick:
            lathe([(.14, 0), (0, .4)], m, (p.x, p.y, p.z+h), n=4, angle=5)
