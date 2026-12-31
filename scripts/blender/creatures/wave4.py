"""BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/wave4.py
Pass a character name to build its bind-space pieces. Bake those, then run whole.py.
Studs, front -Y. PERSON elbows and knees lie inside the rolled biscuit ends.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
from people2 import figure, rings
from school import block, cord

COOKIE, ICING, CHOC = "autumn:food", "cream:ceramic", "coonD:eye"
SIDES = (-1, 1)


def biscuit(outline, depth=.96, bevel=.13):
    plate(outline, depth, COOKIE, (0, depth/2, 0), UPRIGHT, bevel, 3)


def ginger_body():
    half = [(0, 1.96), (.62, 1.9), (.87, 2.12), (.91, 2.38), (.96, 3.04),
            (1.27, 3.45), (1.27, 3.91), (1.08, 4.1), (.54, 4.23)]
    biscuit(half + [(-x, z) for x, z in half[:0:-1]], 1.03)
    for z, m in zip((3.69, 3.02, 2.36), ("red", "frond", "violet")):
        ball((0, -.512, z), (.29, .245, .29), m+":ceramic", n=13)


def ginger_head():
    rim = [(1.44*cos(a), 5.29+1.22*sin(a)) for a in np.linspace(1.07, 6.37, 42)]
    biscuit(rim+[(1.27, 5.37), (1.13, 5.45), (1.1, 5.62), (.93, 5.61),
                 (.81, 5.72), (.85, 5.92), (.71, 5.98), (.65, 6.13)], 1.14, .1)
    for i in range(42):
        a = i*2.4
        r = .81+.09*sin(i*17)
        x, z = 1.4*r*cos(a), 5.29+1.2*r*sin(a)
        if x < .58 or z < 5.3:
            ico((x, -.57, z), (.018+i%3*.009, .013, .023), "woodD:food" if i%3 else "crust:food", 1)
    for s in SIDES:
        ball((s*.46, -.57, 5.38), (.21, .16, .24), CHOC, n=12)
        ball((s*.46-.052, -.713, 5.46), .046, "white", n=6)
        cord([(s*x, -.602, z) for x, z in [(.12, 5.63), (.2, 5.66), (.48, 5.79),
              (.7, 5.84), (.77, 5.8)]], [.05, .102, .115, .095, .03], ICING, 9)


def ginger_jaw():
    path = [(x, 4.88+.16*(x/.68)**2) for x in np.linspace(-.68, .68, 13)]
    path += [(.69*cos(a), 5.01-.54*sin(a)) for a in np.linspace(.08, pi-.08, 17)]
    plate(path, .074, CHOC, (0, -.539, 0), UPRIGHT, .016, 1)
    sweep([(x, -.632, z) for x, z in path], .092, ICING, 8, closed=True)


def stump(s, leg, lower):
    # Rounded overlaps keep a continuous edge as the distal piece flexes.
    # Fore pivots (+/-1.96, 3.23, 0), Shin (+/-.94, 1.19, 0) in Roblox.
    x, z, tilt = (.94, 1.19, 23) if leg else (1.96, 3.23, 44)
    w = .69 if leg else .61
    with at((s*x, 0, z), (0, -s*tilt, 0)):
        if lower:
            end = 1.19 if leg else .96
            outline = [(w*cos(a), .34*sin(a)) for a in np.linspace(0, pi, 9)]
            outline += [(w*cos(a), .44-end+.44*sin(a)) for a in np.linspace(pi, 2*pi, 12)]
            biscuit(outline, .96)
            for edge in SIDES:
                cord([(edge*w, y, -.41+.083*cos(12*y)) for y in np.linspace(-.39, .39, 11)],
                     .08, ICING, 5)
            for face in SIDES:
                cord([(w*t, face*(.48-.105*abs(t)**9), -.41+.087*cos(7.9*t))
                      for t in np.linspace(-1, 1, 21)], .081, ICING, 6)
        else:
            outline = [(w*cos(a),  .03+.31*sin(a)) for a in np.linspace(pi, 2*pi, 10)]
            outline += [(w*cos(a)+s*(.06 if leg else -.27), (.93 if leg else .85)+.49*sin(a)) for a in np.linspace(0, pi, 11)]
            biscuit(outline, .973)


MODELS = figure("Gingerbread_", ginger_body, ginger_head, ginger_jaw,
                *[partial(stump, leg=l, lower=d) for l in (False, True) for d in (False, True)])


def pieces():
    # A snapped-off smile, two cuffs and the last buttons. Broken sides are angular.
    with at((1.17, 1.14, 0), (0, 0, -22)):
        outline = [(1.04*cos(a), .97*sin(a)) for a in np.linspace(-1.25, 3.62, 24)]
        plate(outline+[(-.65,-.36),(-.51,-.61),(-.31,-.54),(-.19,-.8),(.04,-.73)],
              .47, COOKIE, b=.065)
        for s in SIDES:
            cord([(s*.43+.17*cos(a), .14+.15*sin(a), .47) for a in np.linspace(0, pi, 8)], .07, ICING)
        cord([(.41*t, -.34+.22*t*t, .47) for t in np.linspace(-1, 1, 11)], .079, ICING)
    for x, y, turn in [(-1.62, 1.03, 49), (1.68, -1.12, 141)]:
        with at((x, y, 0), (0, 0, turn)):
            rim = [(.67*cos(a), -.14+.65*sin(a)) for a in np.linspace(pi, 2*pi, 13)]
            plate(rim+[(.65,.48),(.37,.36),(.18,.57),(-.03,.39),(-.35,.56),(-.45,.42),(-.67,.5)],
                  .42, COOKIE, b=.07)
            cord([(.66*t, -.11+.082*cos(8*t), .422) for t in np.linspace(-1, 1, 17)], .073, ICING)
    with at((-.64, -.69, 0), (0, 0, -36)):
        plate([(-.91,-1.5),(-1,-1.31),(-.94,-.65),(-.8,.17),(-.97,.65),(-.7,.65),
               (-.57,.95),(-.29,.82),(0,1.1),(.23,.91),(.65,.96),(.8,.64),(.72,.34),
               (.85,.12),(.64,-.18),(.83,-.44),(.5,-.5),(.34,-.74),(.09,-.7),
               (-.16,-.92),(-.17,-1.31),(-.43,-1.57),(-.76,-1.6)], .46, COOKIE, b=.069)
        for y in (.02,.59):
            ball((0,y,.46), (.23,.23,.17), "red:ceramic", n=10)
        cord([(-.59+.43*t, -.98+.081*sin(8*t), .46) for t in np.linspace(-1,1,16)], .071, ICING)
    for cx, cy, r, h in [(1.17,1.14,.79,.47), (-.64,-.69,.53,.46),
                         (-1.62,1.03,.39,.42), (1.68,-1.12,.39,.42)]:
        for j in range(12):
            a = j*2.4
            rad = r*(.88+.12*sin(5*j))
            ico((cx+rad*cos(a),cy+rad*sin(a),h),(.027,.042,.018),
                "woodD:food" if j%3 else "crust:food",1)
    for i,(x,y) in enumerate([(-.48,1.5),(-.27,1.89),(2.31,.14),(2.08,-.21),(.28,-1.75),
                              (.56,-1.94),(-.23,-2.12),(-2.33,-.33),(-2.13,-.13),(.93,-.21)]):
        r=.055+.028*(i%4)
        ico((x,y,r*.84),r,COOKIE,1,bump=.12)


MODELS["Gingerbread_Pieces"] = pieces


BEARD, SKIN, COAT, LEATHER = "cream:fur", "coral2:skin", "army:cloth", "coonD:leather"


def boot(s):
    with at((s*.319,0,0),(0,0,s*13)):
        rings([(0,.283,.4,-.1),(.04,.31,.44,-.1),(.1,.31,.445,-.1),(.128,.3,.43,-.1)],
              "woodM:leather",16)
        rings([(.09,.303,.439,-.1),(.21,.302,.439,-.1),(.3,.269,.397,-.087),
               (.37,.226,.29,-.02),(.48,.214,.237)], LEATHER,16)
        spin([(.233,.39),(.247,.44),(.244,.49),(.203,.51)], "woodD:leather", 14)
        ball((0,0,.576),(.21,.22,.268),"charcoal:cloth",n=10)
        for z in (.307,.352):
            cord([(-.124,-.353,z-.025),(0,-.38,z),(.124,-.353,z+.026)],.021,"crust:leather")


def gnome():
    spin([(.55,.575),(.572,.618),(.511,.83),(.465,.94),(.532,1.25),(.46,1.36),
          (.27,1.47)],COAT,24,lambda a,j,z:.021*cos(7*a) if j<2 else 0,deep=.79)
    spin([(.526,.779),(.525,.812),(.498,.929),(.482,.949)],LEATHER,20,deep=.82)
    block((0,-.423,.87),(.234,.049,.158),"brass:metal",.016)
    block((0,-.452,.87),(.154,.027,.091),LEATHER,.011)
    for s in SIDES:
        cord([(s*.39,0,1.23),(s*.564,-.119,1.19),(s*.648,-.268,1.088),
              (s*.614,-.398,1.085),(s*.532,-.5,1.114)], [.19,.202,.19,.177,.158],COAT,12)
        ball((s*.55,-.491,1.108),(.171,.115,.174),"pine:cloth",n=10)
        ball((s*.465,-.568,1.11),(.16,.145,.164),SKIN,n=10)
        for j in range(3):
            ball((s*(.43+.065*j),-.676,1.135-.034*j),(.052,.06,.081),SKIN,n=7)
        ball((s*.365,-.682,1.167),(.068,.059,.089),SKIN,(0,26*s,0),n=8)
        # Each strand comes down from a fist, crosses and returns through the loop.
        cord([(s*x,y,z) for x,y,z in [(.608,-.569,.54),(.59,-.615,.82),(.501,-.602,1.15),
              (.34,-.617,1.117),(.092,-.66,.895),(-.113,-.692,.87),(-.17,-.647,.951),
              (-.106,-.603,1.016),(.04,-.622,.932),(.171,-.585,.854),(.319,-.56,.881),
              (.433,-.586,1.083)]],.031,"enamel:cloth",6)
        cord([(s*.605,-.572,.589),(s*.62,-.563,.486)],.035,"brass:metal")


def gnome_head():
    ball((0,0,1.658),(.534,.439,.462),SKIN,n=17)
    ball((0,.034,1.475),(.554,.451,.338),BEARD,n=14)
    ball((0,-.295,1.334),(.379,.209,.241),BEARD,n=14)
    for i in range(21):
        a=i*2*pi/21
        f=cos(a)
        tuft((.442*sin(a),-.387*f,1.509),(178,6*sin(3*a),math.degrees(a)),
             .252+.199*max(f,0)**4+.025*cos(i*4),.141,BEARD,-.19,8,.91,4)
    for s in SIDES:
        ball((s*.527,-.03,1.69),(.131,.08,.136),SKIN,(0,s*29,0),n=9)
        ball((s*.56,-.092,1.703),(.075,.032,.076),"woodM:skin",n=8)
        ball((s*.26,-.341,1.601),(.174,.099,.095),SKIN,n=10)
        cord([(s*x,y,z) for x,y,z in [(.027,-.487,1.532),(.136,-.505,1.492),
              (.243,-.449,1.49),(.365,-.366,1.551),(.462,-.294,1.53)]],
             [.064,.083,.079,.047,.008],BEARD,9)
        cord([(s*.06,-.453,1.744),(s*.175,-.44,1.826),(s*.286,-.385,1.838),
              (s*.359,-.322,1.831)],[.033,.065,.049,.009],BEARD,9)
    ball((0,-.467,1.604),(.145,.143,.108),SKIN,n=13)
    ball((.207,-.408,1.704),(.066,.053,.076),CHOC,n=10)
    ball((.192,-.454,1.73),.017,"white",n=6)
    cord([(-.305,-.388,1.676),(-.241,-.456,1.713),(-.187,-.465,1.719),
          (-.111,-.446,1.688)],[.016,.027,.027,.016],CHOC)
    cord([(-.16,-.498,1.484),(0,-.521,1.45),(.16,-.498,1.484)],.018,CHOC)
    hat="red:cloth"
    spin([(.55,1.806),(.594,1.841),(.58,1.883),(.5,1.937),(.434,2.058),(.355,2.237),
          (.295,2.36)],hat,24,lambda a,j,z:(.014*cos(5*a+j*.4),.119*cos(a)/(1+.51*j)),deep=.88)
    skin([(0,0,2.292,.309,.27),(0,0,2.354,.291,.256),(.022,0,2.44,.248,.22),
          (.076,0,2.545,.204,.174),(.141,0,2.621,.168,.144),(.213,0,2.675,.127,.112),
          (.249,0,2.695,.068,.064)],hat,n=24,angle=74)
    cord([(.164,0,2.527),(.275,0,2.561),(.36,-.016,2.532),(.407,-.035,2.467),
          (.438,-.053,2.392),(.441,-.061,2.367)], [.143,.131,.109,.09,.059,.021],hat,16)
    for i in range(22):
        a=-.91+.39*sin(i*17)
        z=2+.021*i
        r=.471-.56*(z-2)
        tuft((r*sin(a),-.88*r*cos(a),z),(28,0,math.degrees(a)),.088,.035,
             "kelpL:moss" if i%2 else "pine:moss",.27,4,.6,2)
    for i in range(28):
        z=1.99+.021*i
        a=-1.02+.34*sin(i*9)+.015*i
        r=.473-.58*(z-1.99)
        ico((r*sin(a),-.88*r*cos(a),z),.045+.022*sin(7*i),
            ("army:moss","frond:moss","kelp:moss")[i%3],1,bump=.23)


MODELS.update(Gnome_Body=gnome, Gnome_Head=gnome_head,
              Gnome_LegL=partial(boot,1), Gnome_LegR=partial(boot,-1))


WIND, STORM, FOAM = "gust:cloth", "gustD:cloth", "gustL:cloth"
GUSTS = (WIND, "gustL:cloth", WIND, "chrome:cloth", STORM, FOAM, WIND, "snow:cloth")
FLARE = ([0, .5, 1.2, 2.42, 3.6, 4.68, 5.8, 6.7, 7.3], [.3, .52, .74, 1.3, 1.95, 2.55, 3.15, 3.55, 3.6])
BANDS = [(0, 2.42), (2.42, 4.68), (4.68, 7.3)]


def flare(z):
    return float(np.interp(z, *FLARE))


def strand(a, span, z, rise, wide, m, lift=.05, fly=0, deep=.1, n=8, inner=None):
    """One lick of wind, thin at both ends, laid around the funnel. fly: how far its end comes loose. inner: on the open top, from this radius to that one."""
    bm, rings_ = bmesh.new(), []
    for i in range(n+1):
        t = i/n
        q, h = a+span*t, z+rise*t+.05*sin(5*t+a*3)
        r = flare(h)+lift+fly*t*t if inner is None else inner[0]+(inner[1]-inner[0])*t
        u, e = Vector((sin(q), -cos(q), 0)), max(.05, sin(pi*(.03+.94*t))**.7)
        c = u*r+Vector((0, 0, h))
        out, up = (u, Vector((0, 0, 1))+u*.42) if inner is None else (Vector((0, 0, 1)), u)
        rings_.append([bm.verts.new(c+out*(deep*e*x)+up*(wide*e*y)) for x, y in [(-.7, 1), (.8, .5), (.8, -.5), (-.7, -1)]])
    loose = fly or inner                                         # the side towards the funnel only shows where it comes off
    for p, q in zip(rings_, rings_[1:]):
        for i in range(4 if loose else 3):
            j = (i+1) % 4
            bm.faces.new((p[i], p[j], q[j], q[i]))
    emit(bm, [m], 80)


def funnel(level):
    # Every band turns on its own around the middle, so all of it stays round and close to its own height.
    lo, hi = BANDS[level]
    rows = [(flare(z)-.1+.07*sin(9*z), z) for z in np.linspace(lo, hi, 7)]
    if level == 2:
        rows += [(3.3, 7.52), (2.6, 7.6), (1.8, 7.42), (1, 7.0), (.35, 6.5)]
    spin(rows, STORM, 18)
    count = (8, 10, 12)[level]
    for i in range(count):
        t = (i+.5)/count
        z = lo+.08+(hi-lo-.3)*t
        big = .2+.07*flare(z)
        strand(i*2.4+level, 3.1+.8*sin(i*1.7), z, .3+.2*sin(i*2.3), big*(1+.3*sin(i*3.1)), GUSTS[(i*5+level) % 8],
               .0+.06*(i % 3), .4 if i % 4 == 1 else 0, .13+.04*(i % 2), 11 if level < 2 else 13)
    for j in range(3):
        q, z = 1.1+2.1*j+level*.8, lo+(hi-lo)*(.3+.22*j)
        with at((0, 0, 0), (0, 0, math.degrees(q))):
            tuft((0, -flare(z)-.16, z), (16, 67+20*j, 0), .5, .17, "kelp:leaf" if j % 2 else "straw:leaf", .09, 5, .4, 2)
    if level == 2:
        for i in range(8):                                       # the open top turns inwards
            strand(i*.7, 2.9, 7.6, -.12 if i % 2 else .04, .3, GUSTS[(i*3+1) % 8], deep=.12, inner=(3.4-.2*(i % 3), 1.2 if i % 2 else 2.5), n=9)
        for i in range(5):                                       # what the wind throws over the edge
            strand(i*1.257+.3, 2, 6.8+.15*(i % 2), .55, .24, GUSTS[(i*3) % 8], .1, .7, .1, 9)
        with at((-2.45, -2.2, 7.42), (12, -19, -28)):
            block((0,0,0),(.98,1.4,.58),"red:paint",.054)
            cyl((0,0,.27),.49,1.39,"red:paint",UPRIGHT,.035,14)
            cyl((0,-.715,.25),.42,.04,"stoneD:metal",UPRIGHT,0,14)
            block((0,-.72,.021),(.83,.037,.52),"stoneD:metal",.01)
            block((0,-.98,-.19),(.91,.56,.066),"red:paint",.02,(14,0,0))
            block((.12,-.9,.1),(.5,.5,.05),"white:paper",.01,(8,0,14))
            block((.514,0,.6),(.068,.085,1),"darkred:paint",.01)
            block((.514,-.116,1.04),(.081,.34,.22),"red:paint",.012)
        with at((2.45,-2.05,7.6),(-13,19,17)):
            wood="woodM:wood"
            block((0,0,0),(1.16,1.08,.155),wood)
            for s in SIDES:
                for y in (-.43,.43):
                    block((s*.475,y,-.24),(.127,.125,.56),wood,.012)
            for x in (-.48,-.16,.16,.48):
                block((x,.43,.5),(.127,.12,1.02),wood,.012)
            block((0,.43,1),(1.2,.175,.22),wood)
    if level==1:
        with at((-1.25, -1.85, 3.35),(15,24,-34)):
            spin([(.223,-.41),(.246,.22),(.319,.27),(.32,.348),(.32,.416),(.32,.49),(.303,.54)],
                 ["cream:cloth","cream","red","cream","red","cream"],12)
            ball((-.119,-.05,-.412),(.389,.253,.209),"cream:cloth",n=10)
    if not level:
        with at((.75,-1.2,1.95),(0,0,32)):
            ball((0,0,-.11),(.41,.465,.294),"yellow",n=11)
            ball((0,-.279,.194),.253,"yellow",n=10)
            ball((0,-.506,.137),(.169,.179,.065),"orange",n=8)
            for s in SIDES:
                ball((s*.145,-.47,.241),.042,"ink",n=6)
                ball((s*.346,0,-.066),(.112,.29,.165),"gold",n=8)


def onface(x, z, lift=0):
    """A point on the still part of the storm that carries the face."""
    r = 2.95+.5*(z-4.9)+lift
    return Vector((r*sin(x/2.9), -r*cos(x/2.9), z))


def cloud_face():
    # A bank of cloud that follows the funnel and does not turn. Its ends sink into the wind.
    grid = []
    for t in np.linspace(0, 1, 7):
        z = 4.35+2.35*t
        half = 2.55+.5*sin(pi*t)+.16*sin(9*t)
        grid.append([onface(half*u, z+.09*sin(4*u+6*t), -.62*abs(u)**5-.42*abs(2*t-1)**4+.05*sin(13*t+2*u)) for u in np.linspace(-1, 1, 11)])
    sheet(grid, .16, WIND, WIND, WIND)
    for i, (x, z, w, h, m) in enumerate([(-1.6, 6.3, 1.5, .15, 1), (.5, 6.52, 1.7, .13, 3), (-2.2, 5.45, 1.05, .13, 3), (1.45, 5.5, 1.2, .13, 1),
                                         (-1.9, 4.95, 1.1, .11, 4), (.95, 4.55, 1.6, .13, 1), (-1.7, 4.5, 1.5, .12, 3)]):
        pts = [onface(x+w*u, z+.1*sin(3*u+i), .08) for u in np.linspace(0, 1, 8)]
        sweep(pts, [max(.012, h*sin(pi*(.04+.92*u))) for u in np.linspace(0, 1, 8)], GUSTS[m], 4)
    # A wide cheeky grin: a dark hollow, a tongue, and lips of cloud.
    up = lambda u: 5.3+.3*u*u
    down = lambda u: 5.3+.3*u*u-.62*(1-abs(u)**2.2)
    sheet([[onface(.92*u, down(u)+(up(u)-down(u))*t, .13) for u in np.linspace(-1, 1, 13)] for t in (0, .5, 1)], .05, "ink")
    sheet([[onface(.46*u, 4.78+.09*u*u+(.24*(1-u*u)+.02)*t, .175) for u in np.linspace(-1, 1, 9)] for t in (0, .5, 1)], .05, "pink")
    rim = [onface(.95*u, up(u)+.02, .16) for u in np.linspace(-1, 1, 9)]+[onface(.95*u, down(u)-.03, .16) for u in np.linspace(.88, -.88, 9)]
    sweep(rim, .075, FOAM, 5, closed=True)
    for s in SIDES:
        c = onface(s*.7, 5.98, .02)
        ball(c, (.68, .46, .7), "white:eye", (0, 0, s*13), n=13)
        ball(c+Vector((-s*.13, -.415, -.02)), (.32, .1, .34), "ink:eye", n=10)
        ball(c+Vector((-s*.13-.1, -.505, .11)), .085, "white", n=6)
        for x, z, big in [(.24, 6.36, .3), (.56, 6.62, .36), (.92, 6.84, .37), (1.29, 6.86, .32), (1.58, 6.68, .23)]:      # brows of cloud, low in the middle
            ball(onface(s*x, z, .36), (big, .28, big*.82), "snow:cloth", (0, -s*28, 0), n=8)
        cord([onface(s*2.25, 5.35, -.12), Vector((s*2.95, -1.85, 5.12)), Vector((s*3.3, -1.95, 4.86)), Vector((s*3.62, -2, 4.75))],
             [.42, .36, .27, .24], WIND, 8)
        for j in range(4):                                       # a cuff of cloud
            q = j*pi/2+.4
            ball((s*3.5, -1.93+.24*cos(q), 4.77+.27*sin(q)), (.24, .19, .23), "snow:cloth", n=6)
        ball((s*3.95, -2, 4.72), (.52, .33, .5), "chrome:cloth", n=9)
        for q in (-.95, -.32, .3, 1.35):
            ball((s*(3.95+.56*cos(q)), -2.1, 4.72+.59*sin(q)), (.34, .24, .22), "chrome:cloth", (0, -s*math.degrees(q), 0), n=7)


MODELS.update(Tornado_Body=partial(funnel,0), Tornado_Mid=partial(funnel,1),
              Tornado_Top=partial(funnel,2), Tornado_Face=cloud_face)


def runner_leg(s):
    x=.42*s
    cord([(x,0,1.56),(x,0,1.18),(x+s*.108,.075,.81),(x+s*.15,0,.413)],.089,"ink:rubber",8)
    with at((x+s*.15,0,0),(0,0,s*14)):
        spin([(.233,0),(.269,.04),(.272,.103),(.255,.135)],"woodD:leather",12,c=(0,-.116,0),deep=1.76)
        rings([(.105,.263,.467,-.116),(.194,.273,.456,-.113),(.262,.249,.408,-.093),
               (.34,.218,.296,-.015),(.435,.178,.208,.032),(.461,.14,.158,.035)],"trunk:leather",12)


def runner_arm(s):
    cord([(1.04*s,0,2.3),(1.409*s,0,2.321),(1.588*s,-.019,2.266),
          (1.683*s,-.054,2.123),(1.71*s,-.14,1.968),(1.72*s,-.212,1.789)],.081,"ink:rubber",8)
    with at((s*1.72,-.21,1.8),(0,0,0)):
        spin([(.125,-.067),(.175,-.032),(.177,.041),(.132,.08)],"white:cloth",10)
        ball((0,-.027,-.193),(.199,.159,.215),"white:cloth",n=9)
        for j in (-1,0,1):
            ball((j*.102,-.084,-.321+.023*j*j),(.088,.108,.125),"white:cloth",n=7)
        ball((-s*.169,-.119,-.183),(.098,.087,.149),"white:cloth",(0,s*31,0),n=8)


def runner(name, body, eyes, lids):
    MODELS.update({name+"_Body":body,name+"_Eyes":eyes,name+"_Lids":lids})
    for s,k in [(1,"L"),(-1,"R")]:
        MODELS[name+"_Wing"+k]=partial(runner_arm,s)
        MODELS[name+"_Leg"+k]=partial(runner_leg,s)


def pumpkin():
    def rind(p):
        x,y,z=p.T
        a=np.arctan2(x,-y)
        r=np.hypot(x,y*1.2)
        return np.hypot(r*(1+.076*np.cos(10*a)),(z-2.355)*1.21)-1.323+.18*np.exp(-6*r*r)
    def carving(p):
        x,y,z=p.T
        x=abs(x)
        eyes=np.maximum(abs(x-.49)+.70*(z-2.664)-.271,2.609-z)
        mouth=np.maximum.reduce([1.917+.681*x*x-z,z-2.275-.28*x*x,np.minimum(.089-x, z-2.145)])
        return np.maximum(np.minimum(eyes,mouth),y+.535)
    clay(S.cut(rind,carving,k=.026),(-1.6,-1.39,1.08),(1.6,1.39,3.62),"orange:food",3000,
         lambda p:"autumn:food" if carving(np.array([p]))[0]<.018 else None,[carving],112)
    ball((0,-.544,2.177),(.81,.331,.344),"g_yellow",n=14)
    for i in range(7):
        with at((0,0,3.451),(0,0,i*360/7)):
            cord([(0,0,0),(0,-.219,.021),(0,-.385,.047),(0,-.538,-.012),(0,-.691,-.168)],
                 [.16,.142,.112,.093,.012],"pine:leaf",7)
    cord([(x,0,z) for x,z in [(0,3.426),(.067,3.715),(.163,3.933),(.136,4.104),
          (.01,4.197),(-.16,4.202),(-.284,4.111),(-.307,3.99),(-.234,3.908),(-.145,3.924),
          (-.102,3.987)]],[.197,.151,.121,.114,.109,.099,.094,.086,.067,.054,.022],"army:leaf",10)


def lantern_eyes():
    for s in SIDES:
        ball((s*.49,-.534,2.751),(.295,.193,.245),"g_yellow",n=11)


def lantern_lids():
    for s in SIDES:
        cord([(s*.204,-.949,2.878),(s*.375,-.9,3.037),(s*.499,-.81,3.075),
              (s*.674,-.631,2.966)],[.018,.056,.049,.024],"autumn:food",6)


runner("Pumpkin",pumpkin,lantern_eyes,lantern_lids)


BRASS, WALNUT, IVORY = "brass:metal", "woodD:wood", "cream:paintwood"


def candle(x,y,z,r):
    with at((x,y,z),(0,0,0),r):
        spin([(.69,0),(1,.12),(1,2.48),(.87,2.69),(.5,2.57)],"cream:ceramic",10)
        for i in range(4):
            a=pi*i/2+.39
            ball((.93*sin(a),-.93*cos(a),2.23),(.207,.207,.45+.24*sin(i*7)),"cream",n=6)
        cyl((0,0,2.78),.104,.63,"ink",b=0,n=5)
        skin([(0,0,2.94,.16,.16),(0,0,3.32,.51,.51),(.035,0,3.66,.457,.45),
              (.138,0,4.24,.196,.18),(.053,0,4.81,.019,.019)],"g_warm",n=9)


def button_eyes(y):
    for s in SIDES:
        ball((s*.413,y,2.75),(.155,.079,.199),CHOC,n=12)
        ball((s*.413-.043,y-.077,2.829),.044,"white",n=7)


def button_lids(y):
    for s in SIDES:
        cord([(s*.229,y,2.892),(s*.322,y-.025,2.99),(s*.44,y-.034,3.02),
              (s*.526,y-.015,2.988),(s*.595,y,2.913)],[.013,.031,.035,.024,.01],WALNUT,6)


def piano():
    block((0,0,2.396),(2.32,1.344,2.43),IVORY,.081)
    for z in (1.21,3.596):
        block((0,0,z),(2.481,1.523,.151),WALNUT,.04)
        block((0,0,z+.061),(2.506,1.535,.054),IVORY,.019)
    for s in SIDES:
        torus((s*.413,-.79,2.75),.225,.023,BRASS,UPRIGHT,18,5)
        for y in (-.666,.666):
            block((s*1.088,y,2.399),(.177,.182,2.327),"woodM:paintwood",.035)
        block((0,.679*s,1.64),(1.838,.079,.541),"woodM:paintwood")
        block((0,.713*s,1.64),(1.768,.073,.445),IVORY)
        block((0,.68*s,3.123),(1.995,.103,.094),"woodM:paintwood")
        block((s*1.023,-.864,2.203),(.197,.524,.556),WALNUT,.081)
        block((s*1.023,-.867,2.213),(.204,.555,.419),"woodM:wood",.061)
        cord([(s*1.096,-.38,2.944),(s*1.342,-.38,2.944),(s*1.477,-.38,3.007),
              (s*1.533,-.38,3.185)],.064,BRASS,8)
        cyl((s*1.533,-.38,3.182),.211,.086,BRASS,b=.029,n=13)
        candle(s*1.533,-.38,3.221,.141)
        torus((s*1.164,0,2.3),.116,.035,BRASS,(0,90,0),12,6)
        for z in (1.344, 3.492):
            for y in (-.755,.755):
                ball((s*1.091,y,z),.042,BRASS,n=7)
        for y in (-.486,.486):
            x=1.063*s
            block((x,y,1.063),(.145,.139,.31),BRASS)
            torus((x,y,.86),.208,.068,BRASS,(0,90,0),16,6)
            cyl((x,y,.86),.161,.093,WALNUT,(0,90,0),.012,13)
            cyl((x,y,.86),.081,.17,BRASS,(0,90,0),.014,10)
        for y in (-.749,.749):
            block((0,y*.94,3.348),(1.98,.097,.403),"enamel:paintwood",.027)
            cord([(s*x,y,z) for x,z in [(.015,3.244),(.15,3.358),(.32,3.427),(.47,3.414),
                  (.544,3.338),(.528,3.281),(.436,3.292),(.423,3.342)]],.028,"woodM:wood",6)
    block((0,-.71,2.755),(1.896,.149,.689),"enamel:paintwood",.034)
    block((0,-.921,2.056),(2.011,.596,.219),WALNUT)
    for j in range(11):
        block(((j-5)*.169,-.984,2.239),(.161,.541,.202),IVORY,.021,(9,0,0))
        if j in (0,1,3,4,5,7,8):
            block(((j-4.5)*.169,-.881,2.385),(.091,.333,.095),"ink:wood",.014,(9,0,0))
    cord([(x,-.774,3.583-.057*cos(x*3.1)) for x in np.linspace(-1.168,1.168,21)],.041,WALNUT,7)
    ball((0,-.748,3.395),(.056,.045,.115),BRASS,n=8)


runner("Piano",piano,partial(button_eyes,-.798),partial(button_lids,-.793))


def train():
    red, blue = "red:paintwood", "navy:paint"
    block((0,.231,1.954),(2.209,2.589,.224),red,.055)
    block((0,.242,1.611),(1.583,2.266,.684),"charcoal:paint",.09)
    block((0,1.001,2.414),(2.174,1.094,.872),red,.056)
    block((0,1.47,3.1),(2.161,.151,1.032),red,.034)
    # Four pillars leave the cab windows open.
    for s in SIDES:
        for y in (.526,1.448):
            block((s*.977,y,3.051),(.224,.19,1.218),red,.034)
        block((s*.982,1,3.555),(.213,1.095,.193),red)
        block((s*.99,.998,2.855),(.24,1.067,.079),"darkred:wood",.017)
        block((s*.969,1.567,2.892),(.132,.073,1.443),"darkred:wood",.021)
        cord([(s*.79,.58,2.299),(s*.966,.396,2.301),(s*1.135,.052,2.305)],.132,red,9)
        for y,r in [(.793,.602),(-.637,.364)]:
            x=s*1.045
            cyl((x,y,1.585),r*.922,.165,"mustard:metal",(0,90,0),.022,18)
            torus((x+s*.091,y,1.585),r*.874,r*.123,"gold:metal",(0,90,0),20,6)
            cyl((x+s*.09,y,1.585),r*.264,.232,BRASS,(0,90,0),.031,12)
            for a in np.arange(4)*pi/4:
                block((x+s*.11,y,1.585),(.089,.081,r*1.701),"gold:metal",.015,(math.degrees(a),0,0))
    block((0,1.554,2.859),(1.732,.055,1.199),"darkred:paintwood",.021)
    for i in range(-2,3):
        block((i*.335,1.591,2.859),(.327,.045,1.142),red,.012)
    for s in SIDES:
        for z in (2.299,3.481):
            ball((s*.968,1.607,z),.042,BRASS,n=7)
    roof=[(x,3.907-.167*x*x) for x in np.linspace(-1.223,1.223,15)]
    plate(roof+[(x,z-.161) for x,z in roof[::-1]],1.574,blue,(0,1.744,0),UPRIGHT,.032,1)
    cyl((0,-.166,2.724),.848,1.606,blue,UPRIGHT,.061,28)
    for y in (-.921,-.422,.213):
        torus((0,y,2.724),.832,.047,BRASS,UPRIGHT,26,6)
    cyl((0,-.971,2.724),.736,.08,"crust:paintwood",UPRIGHT,.03,28)
    for i in range(12):
        a=pi*i/6
        ball((.779*sin(a),-.983,2.724+.779*cos(a)),.043,BRASS,n=6)
    plate([(.247*cos(t),2.501-.248*sin(t)) for t in np.linspace(0,pi,15)]
          +[(-.114,2.464),(0,2.449),(.114,2.464)],.04,CHOC,(0,-1.002,0),UPRIGHT,.012,1)
    ball((0,-1.04,2.328),(.135,.028,.053),"red",n=8)
    for z,y,w in [(1.939,-1.099,1.611),(1.339,-1.418,2.02)]:
        block((0,y,z),(w,.151,.114),red)
    for i in range(-3,4):
        cord([(i*.252,-1.092,1.938),(i*.317,-1.417,1.341)],.069,red,6)
    spin([(.292,3.423),(.259,3.617),(.303,3.944),(.371,3.982),(.371,4.125),(.274,4.154)],
         ["charcoal:paint"]*3+[BRASS,BRASS],16,c=(0,-.556,0))
    smoke=S.join(*[S.ball((x,y,z),r) for x,y,z,r in [(0,-.556,4.219,.235),(-.032,-.432,4.434,.286),
        (.076,-.187,4.612,.317),(-.142,.048,4.706,.313),(.063,.277,4.77,.411),
        (.127,.517,4.612,.266),(-.11,.672,4.745,.339),(0,.98,4.677,.268)]],k=.063)
    clay(S.rough(smoke,.042,.23,17),(-.7,-.98,3.899),(.7,1.41,5.296),"white:cloth",690)


runner("Train",train,partial(button_eyes,-1.023),partial(button_lids,-1.017))


def birthday_hat():
    path=[(.802*sin(a),0,.727+.922*cos(a)) for a in np.linspace(-2.462,2.462,29)]
    cord(path,.091,"darkred:leather",9)
    cord([(x,-.077,z) for x,y,z in path],.024,"woodM:leather",5)
    for p in (path[0],path[-1]):
        ball(p,.091,"woodM:leather",n=8)
    spin([(.163,1.683),(.349,1.728),(.414,1.803),(.36,1.822),(.27,1.788)],
         BRASS,24,lambda a,j,z:(.021*cos(8*a),.022*cos(8*a)) if j==2 else 0)
    candle(0,0,1.761,.205)


MODELS["BirthdayHat"]=birthday_hat


def bubble_horn():
    with at((0,0,0),(0,0,0),(.99618,1.01999,1.01428)):
        music_box()


def music_box():
    mint="awning:paintwood"
    block((-.335,.088,.918),(2.198,1.844,1.484),mint,.084)
    block((-.335,.088,1.619),(2.293,1.949,.232),mint,.056)
    block((-.335,.088,.261),(2.247,1.899,.163),"awning:paint",.021)
    for x in (-1.271,.609):
        for y in (-.686,.854):
            cyl((x,y,.134),.155,.268,BRASS,b=.032,n=6)
        ico((x,-.887,1.63),.085,BRASS,1)
    block((-.335,-.848,.841),(1.394,.078,.756),"coonD:metal",.035)
    for j in range(-3,4):
        block((-.335+j*.204,-.914,.829),(.083,.074,.797),mint,.021)
    cord([(-1.09,-.891,.398),(-1.09,-.891,1.012),(-.94,-.891,1.228),
          (-.634,-.891,1.344),(-.036,-.891,1.344),(.27,-.891,1.228),
          (.42,-.891,1.012),(.42,-.891,.398)],.067,mint,6)
    cyl((.797,0,1.047),.274,.159,BRASS,(0,90,0),.027,10)
    cord([(.816,0,1.043),(1.081,0,1.043),(1.121,0,.662),(1.402,0,.662)],.072,BRASS,7)
    cyl((1.393,0,.662),.124,.274,"trunk:wood",(0,90,0),.039,9)
    cord([(.327,.491,1.68),(.496,.491,2.046),(.473,.411,2.269),
          (.327,.314,2.442),(.123,.213,2.526)],.196,BRASS,10)
    with at((.177,.236,2.489),(59,-31,-28)):
        lathe([(.151,0),(.258,.092),(.318,.534),(.515,.965),(.882,1.359),
               (.921,1.381),(.92,1.446),(.853,1.458),(.818,1.386),(.433,.986),
               (.243,.552),(.126,.154),(.151,0)],BRASS,n=17,angle=64)
        cyl((0,0,.174),.172,.067,"woodD:metal",b=0,n=10)
    for x,y,r,m in [(-.888,.246,.256,"glazeL:ceramic"),(-.357,-.269,.319,"snow:ceramic"),
                    (.086,-.24,.193,"lilac:ceramic"),(-.829,-.249,.184,"pink:ceramic"),(-.52,.3,.23,"snow:ceramic")]:
        ball((x,y,1.773),r,m,n=8)


MODELS["BubbleHorn"]=bubble_horn


def gift():
    ribbon="orange:cloth"
    block((0,0,.936),(2.268,2.268,1.872),"shell:paper",.062)
    block((0,0,2.123),(2.36,2.36,.554),"cream:paper",.048)
    for i in range(4):
        with at((0,0,0),(0,0,i*90)):
            block((0,-1.147,.933),(.426,.049,1.866),ribbon,.021)
            block((0,-1.181,2.118),(.426,.038,.543),ribbon,.016)
            for j,(x,z) in enumerate([(-.72,.38),(.6,1.22),(-.52,1.42),(.8,.34),(.52,2.16)]):
                cyl((x,-1.132 if z<1.85 else -1.179,z),.17 if z>1.85 else .2,.017,
                    ("coral2:paper","glazeL:paper","mustard:paper","pink:paper")[(j+i)%4],UPRIGHT,0,10)
    for s in SIDES:
        block((0,0,2.397),(.423,2.381,.043),ribbon,.019,(0,0,45+s*45))
        outline=[(.034,2.523),(.295,2.76),(.609,2.938),(.745,2.989),(.859,2.976),(.961,2.906),(1.02,2.824),
                 (1.037,2.716),(.987,2.598),(.801,2.514),(.48,2.468),(.088,2.496)]
        sweep([(s*x,0,z) for x,z in outline],1,ribbon,section=[(-.223,-.033),(.223,-.033),
              (.242,0),(.223,.033),(-.223,.033),(-.242,0)])
    box((0,0,2.572),(.42,.575,.348),ribbon,.121,seg=1)


MODELS["PartyGift"]=gift


def build():
    args = sys.argv[sys.argv.index("--")+2:]
    if args:
        sys.argv.extend(k for k in MODELS if k != "Gingerbread_Pieces" and any(k.startswith(a+"_") for a in args))
    run({name: piece(fn) for name, fn in MODELS.items()})


if __name__ == "__main__":
    build()

