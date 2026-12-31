"""The brass lift, its small sister, the folding gate and the hand of the dial."""
from hotelkit import *  # noqa: F403

PAT, PATD = "hpat:enamel", "hpatD:enamel"


def column(x, y, z0, z1, r, m=BRASS, n=10, rings=True):
    lathe([(r * 1.5, z0), (r * 1.5, z0 + .45), (r * 1.15, z0 + .7), (r, z0 + .9), (r * .86, z1 - .9), (r * 1.1, z1 - .7), (r * 1.45, z1 - .35), (r * 1.45, z1), (0, z1)], m, (x, y, 0), n=n, angle=40)
    for z in (z0 + 1.6, z1 - 1.5) if rings else ():
        torus((x, y, z), r * .98, r * .2, BRASSL, n=n, k=4)


def finial(x, y, z, k=1.0):
    lathe([(.55 * k, z), (.62 * k, z + .3 * k), (.25 * k, z + .55 * k), (.5 * k, z + .95 * k), (.55 * k, z + 1.25 * k), (.2 * k, z + 1.6 * k), (.1 * k, z + 1.75 * k)], BRASS, (x, y, 0), n=8, angle=50)
    ball_((x, y, z + 1.95 * k), .26 * k, BRASSL)


def rosette(x, z, y, r, bevel=.03):
    """A gilt eight-pointed flower on a panel that shows towards -y."""
    pts = [((r if i % 2 == 0 else r * .5) * cos(pi * i / 8), (r if i % 2 == 0 else r * .5) * sin(pi * i / 8)) for i in range(16)]
    plate(pts, .1, BRASS, (x, y, z), (90, 0, 0), bevel, 1)
    ball_((x, y - .12, z), r * .24, BRASSL)


def side_panels(length):
    """One outer wall, written as seen from outside on the plane y 0: two tall arched panes behind brass bars over low panels."""
    half = length / 2
    for s in (-1, 1):
        x = s * half / 2
        w = half - .7
        o = [(x + px, z) for px, z in arched(w, 3.3, 8.3, 1.5, 8)]
        xz(o, -.02, .1, "hblack:ceramic", 0)
        sweep([(px, -.16, z) for px, z in o[1:] + o[:2]], .16, BRASS, 4, caps=False)
        for k in (-.25, 0, .25):
            B((x + k * w, -.15, 6.2), (.09, .08, 5.8), BRASSD, 0)
        for z in (5.0, 8.2):
            B((x, -.15, z), (w, .08, .12), BRASSD, 0)
        for k in range(5):
            a = pi * (k + .5) / 5
            rod((x, -.15, 8.3), (x + cos(a) * w * .47, -.15, 8.3 + sin(a) * 1.4), .05, BRASSD, 3)
        B((x, -.04, 1.6), (w, .14, 2.2), PATD, 0)
        frame(x, 1.6, w + .2, 2.4, -.06, BRASS, .12, .12)
        rosette(x, 1.6, -.12, min(w * .25, .8))


def fan(y, z, r, hood, n=18, inset=0):
    """The half-round dial: cream segments between brass spokes, a brass ring and a thick hood arch. y is its face."""
    at_ = lambda q, a, d=0.: (q * cos(a), y + d, z + q * sin(a))
    for i in range(n):
        a, b = pi * i / n, pi * (i + 1) / n
        face([at_(.55, a), at_(r, a), at_(r, b), at_(.55, b)], "hivory:ceramic" if i % 2 else "hcream:ceramic")
    face([(.55 * cos(pi * i / 8), y - .01, z + .55 * sin(pi * i / 8)) for i in range(9)], BRASSD)
    for i in range(1, 9):
        a = pi * i / 9
        rod(at_(r * .62, a, -.03), at_(r * .97, a, -.03), .05, BRASSD, 3)
    for q, t, m in ((r * .62, .05, BRASSD), (r + .1, .2, BRASSL), (hood, .34, BRASS)):
        sweep([at_(q, pi * i / 20, -.02 if q < r else .05+inset) for i in range(21)], t, m, 6 if t > .1 else 3, caps=t > .1)
    xz([(hood * cos(pi * i / 20), z + hood * sin(pi * i / 20)) for i in range(21)], y + 1.2, 1.17, PATD, 0)


def liftlamp(y, z, r):
    """The warm lamp under the lintel."""
    lathe([(r * 1.25, -.02), (r * 1.05, .2), (r * .35, .34), (0, .36)], BRASS, (0, y, z), n=10)
    ico((0, y, z - .06), (r, r, r * .62), GLOW, 1)


def column(x, y, r, n=10):
    """A round column with a square plinth, two ring collars and a moulded capital, up to the cornice."""
    B((x, y, .28), (r * 2, r * 2, .56), BRASSD, 0)
    lathe([(r * .98, .56), (r * .98, .8), (r * .78, 1.0), (r * .82, 1.25), (r * .72, 9.9), (r * .85, 10.0), (r * .76, 10.2), (r, 10.5), (r, 10.65)], BRASS, (x, y, 0), n=n, angle=35)
    for z in (3.65, 7.3):
        lathe([(r * .76, z - .26), (r * .98, z - .1), (r * .98, z + .1), (r * .76, z + .26)], BRASSL, (x, y, 0), n=n, angle=35)
    B((x, y, 10.8), (r * 2, r * 2, .3), BRASSL, 0)


def urn(x, y, z):
    """The tall finial over a cluster."""
    lathe([(.6, z), (.62, z + .25), (.25, z + .5), (.62, z + 1.0), (.68, z + 1.35), (.28, z + 1.7), (.16, z + 2.0), (.34, z + 2.25), (.1, z + 2.55), (.06, z + 2.9)], BRASS, (x, y, 0), n=8, angle=45)
    ball_((x, y, z + 3.0), .2, BRASSL)


def cornice(x, y, z0, z1, m):
    """One step of the cornice. It comes forward over the corner clusters and steps back between them."""
    inx, iny, b = .35, .35, 2.7
    q = [(x - inx, y - b), (x, y - b), (x, y - .5), (x - .5, y), (x - b, y), (x - b, y - iny)]     # one corner, from the side to the front
    pts = q + [(-a, c) for a, c in q[::-1]] + [(-a, -c) for a, c in q] + [(a, -c) for a, c in q[::-1]]
    plate(pts, z1 - z0, m, (0, 0, z0), b=0)


def chamfered(x, y, c):
    """The plan of the lift with its corners taken off."""
    return [(-x + c, -y), (x - c, -y), (x, -y + c), (x, y - c), (x - c, y), (-x + c, y), (-x, y - c), (-x, -y + c)]


def shaft(x, y, z1, r, m=BRASS):
    """A slim column with rings."""
    lathe([(r * 1.6, 0), (r * 1.6, .5), (r, .8), (r * .85, z1 - .7), (r * 1.6, z1 - .2), (r * 1.6, z1)], m, (x, y, 0), n=8, angle=40)
    for z in (2.9, 7.6):
        cyl((x, y, z), r * 1.45, .3, BRASSL, b=0, n=8)


def brasslift():
    """Continuous bowed glazing from one jamb around the car to the other."""
    def rim(r, z):
        line = [(4, -4.7-r, z)]
        for j, (x,y) in enumerate(((6.7,-4.7),(6.7,4.7),(-6.7,4.7),(-6.7,-4.7))):
            for i in range(9):
                a = (j-1+i/8)*pi/2
                line.append((x+r*cos(a),y+r*sin(a),z))
        return line+[(-4,-4.7-r,z)]

    def ribbon(r, bottom, top, mat):
        line = rim(r,bottom)
        for a,b in zip(line,line[1:]):
            verts = [a,b,(*b[:2],top),(*a[:2],top)]
            face(verts[::-1] if mat==WAL else verts,mat)

    plate([p[:2] for p in rim(2.93,0)]+[(-4,-7.63),(-4,-6),(4,-6),(4,-7.63)],.08,WAL,b=0)
    ribbon(2.9,.08,2.94,WAL)
    for i in range(6):
        for j in range(6):
            span(-6+i*2,-4+i*2,-6+j*2,-4+j*2,0,.14,MARB if (i+j)%2 else MARBD,0)
    for i in range(2):
        edge = [(4.2*cos(pi*k/24),-6-(2-.74*i)*sin(pi*k/24)) for k in range(25)]
        plate(edge,.075,BRASSD if not i else BRASS,(0,0,.07*i),b=0)
        sweep([(x*.99,y+.04,.055+.07*i) for x,y in edge],.04,BRASSL,4)
    # Recessed enamel apron with a rolled brass foot and sill.
    ribbon(2.92,0,2.94,PAT)
    ribbon(2.94,2.94,10.65,'glass')
    for z,r,t,m in ((.26,3.01,.28,BRASSD),(.54,3,.13,BRASSL),(.81,2.96,.07,BRASS),
                    (2.56,2.96,.07,BRASSL),(2.85,3,.19,BRASS),(3.1,3,.065,BRASSL),
                    (8.98,2.97,.07,BRASS),(10.43,3,.19,BRASS)):
        sweep(rim(r,z),t,m,6)
    for z,h,r,m in ((10.5,.33,3.12,BRASS),(10.83,.69,2.98,PATD),(11.52,.23,3.15,BRASSL),
                    (11.75,.36,3.3,BRASS)):
        plate([p[:2] for p in rim(r,z)[1:-1]],h,m,(0,0,z),b=0)
    for z in (10.87,11.44,12.03):
        sweep(rim(3.15,z)[1:-1],.08,BRASSL,5,closed=True)
    # The four corner drums are divided by turned stanchions.
    for s in (-1,1):
        for t in (-1,1):
            for i in range(5):
                a = pi*i/8
                r = 2.98 if i%2 else 2.86
                x,y = s*(6.7+r*cos(a)),t*(4.7+r*sin(a))
                if i%2:
                    rod((x,y,2.85),(x,y,10.55),.075,BRASSL,5)
                    continue
                lathe([(.44,0),(.44,.65),(.32,.93),(.32,2.6),(.43,2.88),(.29,3.26),
                       (.26,9.88),(.44,10.33),(.44,10.55)],BRASS,(x,y,0),n=8)
                for z in (.68,2.94,9.94):
                    cyl((x,y,z),.40,.17,BRASSL,b=0,n=8)
                if i==2:
                    urn(x,y,12.1)
        for j in range(-3,4):
            x = s*9.66
            rod((x,j*1.18,2.88),(x,j*1.18,10.6),.085,BRASS,6)
        for j in (-1,1):
            with at((s*9.63,j*2.35,0),(0,0,s*90)):
                frame(0,1.67,4.38,1.5,0,BRASS,.09,.08)
                rosette(0,1.67,-.09,.61,0)
        with at((s*5.42,-7.64,0)):
            rosette(0,1.65,-.04,.68,0)
            rod((0,0,2.85),(0,0,10.55),.14,BRASS,6)
        shaft(s*4.49,-7.46,10.6,.3)
        B((s*4.15,-6.86,4.52),(.3,1.42,9.04),BRASSD,.06)
    for i in range(-5,6):
        rod((i*1.12,7.66,2.9),(i*1.12,7.66,10.6),.08,BRASS,5)
    for i in range(-1,2):
        with at((i*4.42,7.63,0),(0,0,180)):
            frame(0,1.68,4.24,1.5,0,BRASS,.09,.08)
            rosette(0,1.68,-.08,.65,0)
    span(-4.4,4.4,-7.63,-6,9,10.55,WAL,.06)
    frame(0,9.8,8.4,1.27,-7.64,BRASS,.16,.18)
    for side in (-1,1):
        for k in range(3):
            B((side*2.18,-7.75,9.8+.21*(k-1)),(3.1-.52*abs(k-1),.09,.068),BRASSL,0)
        for k in range(7):
            a = (k+1)*pi/16
            ball_((side*4.17*cos(a),-7.92,12.45+4.17*sin(a)),.078,BRASSL)
    rosette(0,9.8,-7.74,.51,0)
    liftlamp(-5.3,10.22,.98)
    # Elliptical lantern, capped at the north pole.
    def dome(i,j):
        a,b = 2*pi*i/32,pi*j*.075                                                 # seven rows up to the cap
        return (9.18*cos(a)*cos(b),7.08*sin(a)*cos(b),12.09+7.5*sin(b))
    for i in range(32):
        for j in range(6):
            face([dome(i,j),dome(i+1,j),dome(i+1,j+1),dome(i,j+1)],PATD if j<3 else PAT)                                   # dark panels, as in the picture
        if not i%2:
            sweep([dome(i,j) for j in range(7)],.175,BRASS,6)
    for j in (0,3,6):
        sweep([dome(i,j) for i in range(32)],.13,BRASSL,5,closed=True)
    lathe([(1.55,19.41),(1.58,19.62),(.9,19.8),(.56,19.96),(0,19.96)],BRASS,n=20)
    finial(0,0,19.94)
    fan(-7.91,12.45,3.81,4.47,24,.24)
    for r,y,t,m in ((4.1,-7.73,.25,BRASSD),(4.32,-7.84,.105,BRASSL),(4.69,-7.59,.27,BRASSD),
                    (4.89,-7.74,.085,BRASSL)):
        sweep([(r*cos(i*pi/32),y,12.45+r*sin(i*pi/32)) for i in range(33)],t,m,6)
    for i in range(1,36):
        a = pi*i/36
        rod((3.52*cos(a),-7.96,12.45+3.52*sin(a)),(3.76*cos(a),-7.96,12.45+3.76*sin(a)),.034,BRASSD,4)
    span(-5,5,-8,-6.5,12.06,12.45,BRASS,.08)
    finial(0,-7.4,17.15,.86)


def liftdoor():
    for s in (-1, 1):
        span(*sorted((s * 4.5, s * 6.0)), -1.75, 2.0, 0, 9.0, PAT, .08)
        with at((s * 5.25, -1.75, 0)):
            B((0, -.02, 5.0), (1.1, .1, 6.4), PATD, 0)
            frame(0, 5.0, 1.2, 6.6, -.03)
        shaft(s * 4.75, -1.8, 9.0, .24)
        B((s * 4.3, -1.4, 4.5), (.22, .5, 9.0), BRASSD, .04)
        for z in (.35, 2.4):
            B((s * 5.3, -1.8, z), (1.35, .2, .24), BRASS, 0)
        lathe([(.3, 0), (.34, .2)], BRASS, (s * 5.4, -1.75, 7.2), (90, 0, 0), n=8)
        ball_((s * 5.4, -1.98, 7.2), .24, GLOW)
        lathe([(.34, 9.4), (.18, 9.65), (.3, 9.95), (0, 10.25)], BRASS, (s * 5.3, -1.4, 0), n=6)
    span(-4.5, 4.5, 1.65, 2.0, 0, 9.0, WALD, 0)
    for x in (-2.25, 2.25):
        frame(x, 5.6, 3.8, 5.6, 1.65, BRASSD, .1, .08)
        frame(x, 1.5, 3.8, 2.0, 1.65, WALL, .14, .08)
    rod((-4.5, 1.35, 3.3), (4.5, 1.35, 3.3), .09)
    ico((0, 1.5, 8.1), .42, GLOW, 1)
    span(-4.2, 4.2, -1.6, 1.7, 0, .12, MARBD, .02)
    span(-6, 6, -1.9, 1.95, 9.0, 9.45, BRASS, .06)
    span(-4.6, 4.6, -.8, 1.8, 9.45, 10.7, PAT, .08)
    span(-4.9, 4.9, -1.0, 2.0, 10.7, 11.0, BRASS, .08)
    fan(-2.0, 9.55, 3.2, 3.6, 18)


def liftgate():
    """Centred on its middle: 8 wide, 9 high."""
    n = 8
    for i in range(n + 1):
        x = -3.9 + 7.8 * i / n
        B((x, 0, 0), (.2, .22, 9.0), BRASS, .05)
    for i in range(n):
        x0, x1 = -3.9 + 7.8 * i / n, -3.9 + 7.8 * (i + 1) / n
        for r in range(4):
            z0, z1 = -4.3 + r * 2.15, -4.3 + (r + 1) * 2.15
            for a, b, y in (((x0, z0), (x1, z1), -.1), ((x0, z1), (x1, z0), .1)):
                d = Vector((b[0] - a[0], 0, b[1] - a[1]))
                with at(((a[0] + b[0]) / 2, y, (a[1] + b[1]) / 2), (0, degrees(math.atan2(d.x, d.z)), 0)):
                    box((0, 0, 0), (.11, .08, d.length), BRASSL, 0, seg=1)
    for z in (-4.35, 4.35):
        B((0, 0, z), (8.0, .34, .3), BRASSD, .06)
    B((3.5, -.2, -.2), (.4, .16, 1.2), BRASSD, .05)


def lifthand():
    """Turns around its origin. At zero it points left (-X), 3 long."""
    m = "hwalD:walnut"
    xz([(-2.3, -.1), (.55, -.13), (.55, .13), (-2.3, .1)], .06, .12, m, 0)
    xz([(-3.0, 0), (-2.25, -.3), (-2.25, .3)], .07, .14, m, 0)
    torus((.62, 0, 0), .17, .06, m, (90, 0, 0), 8, 4)
    cyl((0, 0, 0), .3, .24, BRASSL, (90, 0, 0), .04, 10)


import math
from math import degrees
LIFT = {"BrassLift": brasslift, "LiftDoor": liftdoor, "LiftGate": liftgate, "LiftHand": lifthand}
