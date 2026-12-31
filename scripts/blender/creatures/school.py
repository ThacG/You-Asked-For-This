"""BOSSDESK=assets/.local/Creatures bash scripts/blender/boss_desk/make.sh build ../creatures/school.py
Rebuild the six composites with whole.py Teacher Scarecrow Crow Balloon Football Magnet.
Bake the individual pieces before assembling. This set exports plain WalkerLegL/R slip-ons.
PERSON bind space. Right index follows casts.Point. Crow shoulders at (+/-.13,0,.29).
"""
import os
import sys
from functools import partial
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
from people2 import figure, rings
import things

SIDES = (-1, 1)
COAT, SKIRT, JEANS = "mustard:cloth", "army:cloth", "navy:canvas"
SKIN, SACK, HAIR = "coral2:skin", "crust:sack", "greyrockD:fur"
BOOT, GOLD, INK = "trunkD:leather", "brass:metal", "ink"
CHECK = ["patch:cloth", "crust:cloth", "darkred:cloth"]


def block(c, size, m, b=.03, rot=(0, 0, 0)):
    box(c, size, m, b, rot, 1)


def cord(points, r=.035, m=INK, k=5):
    sweep(points, r, m, k)


def straw(c, radius, count, length, tilt=.18):
    for i in range(count):
        a = 2*pi*i/count
        u = Vector((sin(a), -cos(a), 0))
        p = Vector(c) + radius*u
        q = p + u*tilt + Vector((.06*sin(5*a), 0, -length*(.84+.25*cos(3*a))))
        cord([p, p.lerp(q,.47)+Vector((0,0,.055)), q], [.038,.032,.009],
             ("straw:hay","bus:hay","sandstoneD:hay")[i%3], 3)


def plaid(rows):
    skin(rows, CHECK, lambda j,f,s: (j%2 + int(round(math.atan2(s,f)*6/pi))%2), 12, angle=62)


def teacher_body():
    # Centre pleat stays under the cardigan while the side panels fan with each leg.
    spin([(.98,.92),(1.02,.98),(.89,1.94),(.83,2.18),(.74,2.28)],SKIRT,32,
         lambda a,i,z:(.03*cos(a*12)*(2.5-z),-.35*abs(cos(a))**6 if i<2 else 0),deep=.64)
    rings([(2.06,.87,.56),(2.14,.91,.61),(2.34,.87,.58),(2.55,.73,.49),
           (3.24,.72,.5),(3.7,.94,.52),(3.87,.85,.46),(3.99,.26,.24)], COAT, 16)
    rings([(2.04,.9,.6),(2.12,.92,.62),(2.24,.9,.61)], "bus:cloth", 16)
    cyl((0,0,4.16),.21,.67,SKIN,n=10,b=.04)
    plate([(-.46,3.91),(0,3.06),(.46,3.91)],.18,"cream:cloth",(0,-.42,0),UPRIGHT,.03,1)
    for s in SIDES:
        cord([(s*.42,-.38,3.9),(s*.25,-.53,3.5),(0,-.57,3.06)],.067,COAT)
        cord([(s*.21,-.15,4.03),(s*.31,-.54,3.73),(s*.18,-.61,3.32),(.09,-.62,3.17)],.028,BOOT)
        ball((s*.14,-.575,3.78),(.175,.085,.105),"patch:cloth",(0,-s*18,0),8)
    for z,y in ((2.26,-.59),(2.56,-.51),(2.84,-.5)):
        ball((0,y,z),(.075,.05,.075),GOLD,n=7)
    cyl((.09,-.66,3.14),.125,.14,"steel:metal",UPRIGHT,.015,10)
    block((.225,-.67,3.17),(.24,.115,.09),"chrome:metal",.018)
    block((.26,-.73,3.18),(.08,.014,.044),INK,.004)


def teacher_head():
    ball((0,0,4.98),(.64,.59,.82),SKIN,n=16)
    ball((0,.17,5.37),(.704,.61,.62),HAIR,n=14)
    ball((-.16,.49,5.91),(.56,.49,.5),HAIR,n=14)
    for i in range(4):
        ball((-.39+i*.15,.48,5.94),(.19,.48,.475),"felt:fur",(0,-19,0),9)
    cord([(-.89,.28,6.24),(.44,.56,5.47)],.057,"bus:paint",7)
    cord([(-.98,.26,6.29),(-.84,.29,6.21)],.063,"pink:rubber",7)
    for s in SIDES:
        ball((s*.32,-.32,5.55),(.395,.215,.19),HAIR,(0,s*22,0),11)
        ball((s*.603,-.01,4.85),(.134,.12,.19),SKIN,n=8)
        torus((s*.658,-.078,4.66),.091,.028,GOLD,UPRIGHT,9,4)
        x = s*.286
        ball((x,-.516,5.03),(.18,.098,.15),"snow:eye",n=10)
        ball((x-s*.026,-.61,5.01),(.069,.035,.092),"coffee:eye",n=8)
        ball((x-.04,-.644,5.05),.023,"snow:eye",n=5)
        torus((x,-.659,5.015),.263,.031,"charcoal:metal",UPRIGHT,18,5)
        cord([(s*.54,-.66,5.04),(s*.64,-.34,5.09),(s*.63,.03,5.02)],.026)
        cord([(s*.1,-.585,5.28),(s*.31,-.56,5.37),(s*.51,-.39,5.31)],[.04,.05,.017],HAIR)
    cord([(-.06,-.66,5.05),(.06,-.66,5.05)],.032)
    cord([(0,-.49,5.14),(0,-.675,4.84),(0,-.81,4.75)],[.075,.115,.065],SKIN,9)
    ball((0,-.53,4.56),(.19,.06,.086),"darkred:skin",n=9)


def farm_body():
    plaid([(0,0,2.28+i*.226,w,d) for i,(w,d) in enumerate(
        ((.88,.53),(.9,.56),(.81,.52),(.79,.52),(.84,.55),(.93,.59),(1.07,.59),(.85,.46),(.32,.32)))])
    rings([(2,.93,.57),(2.27,1,.63),(2.66,.89,.58),(2.78,.84,.56)],JEANS,14)
    block((0,-.515,2.99),(1.31,.19,.95),JEANS,.075)
    block((0,-.63,2.93),(.76,.07,.42),"gunmetal:canvas",.03)
    for s in SIDES:
        cord([(s*.52,-.63,3.34),(s*.71,-.43,3.86),(s*.66,.05,3.96),
              (s*.64,.43,3.79),(-s*.53,.55,2.62)],.122,JEANS,6)
        ball((s*.52,-.73,3.36),(.12,.052,.12),GOLD,n=8)
    cyl((0,0,4.07),.36,.56,SACK,b=.025,n=10)
    straw((0,0,4.17),.29,30,.44,.38)


def farm_head():
    ball((0,0,4.89),(.94,.79,.86),SACK,n=18)
    for s in SIDES:
        with at((s*.365,-.714,4.99),(0,0,s*19)):
            cyl((0,0,0),.225,.115,("royal:paint" if s<0 else "red:paint"),UPRIGHT,.024,12)
            torus((0,-.054,0),.194,.025,BOOT,UPRIGHT,12,4)
            for t in SIDES:
                cord([(-.071,-.075,t*.07),(.071,-.075,-t*.07)],.025,BOOT,4)
    def lip(x):
        z=4.52+.49*x*x
        return (x,-.79*math.sqrt(1-(x/.94)**2-((z-4.89)/.86)**2)-.012,z)
    cord([lip(i*.06) for i in range(-10,11)],.032,BOOT)
    for i in range(-4,5):
        x,y,z=lip(i*.121)
        cord([(x-.025,y-.009,z-.065),(x+.025,y+.01,z+.069)],.022,BOOT,4)
    with at((0,.02,5.465),(-5,-10,-6)):
        spin([(.55,-.08),(1.24,-.02),(1.28,.05),(.86,.11),(.8,.26),(.7,.65),(.52,.7)],
             "trunk:leather",24,lambda a,i,z: (.07*sin(5*a),.11*sin(3*a)+(.13 if i in (1,2) and cos(7*a)>.89 else 0)))
        torus((0,0,.21),.827,.065,"straw:hay",n=20,k=5)
        straw((0,0,.02),.76,21,.22,.53)


def jaw(farm):
    ball((0,-.37 if farm else -.31,4.38),(.47,.33,.215) if farm else (.355,.269,.195),SACK if farm else SKIN,n=11)


def upper_arm(farm,s):
    rows=[(s*(1.31-.22*t),0,2.64+1.34*t,w,w) for t,w in
          ((0,.19),(.12,.29),(.28,.32),(.43,.295),(.59,.32),(.74,.36),(.9,.32),(1,.17))]
    if farm:
        plaid(rows)
    else:
        skin(rows,COAT,n=10,angle=60)


def fore(farm,s):
    x=s*1.3
    rows=[(x,0,z,w,w) for z,w in ((1.93,.23),(2.08,.3),(2.28,.29),(2.48,.26),(2.67,.29),(2.85,.28),(3.04,.17))]
    if farm:
        plaid(rows)
    else:
        skin(rows,COAT,n=10,angle=62)
    cyl((x,0,2.065),.32,.24,SACK if farm else "bus:cloth",b=.03,n=10)
    if farm:
        straw((x,0,2.05),.19,17,.49,.26)
    m=SACK if farm else SKIN
    ball((x,-.035,1.824),(.225,.26,.28),m,n=9)
    for i in range(3):
        long=not farm and s<0 and i==0
        bar((x,-.19+i*.145,1.8),(x-.032*s,-.24+i*.15,1.05 if long else 1.51+.035*i),.085,m,6)
    bar((x-s*.11,-.15,1.91),(x-s*.205,-.24,1.67),.103,m)
    if not farm and s==1:
        with at((1.18,-.389,2.39),(0,-9,0)):
            for i,colour in enumerate(("navy","darkred")):
                y=-i*.18
                block((0,y,0),(.78,.165,1.12),colour+":leather")
                block((.036,y,.008),(.748,.11,1.05),"cream:paper",.01)
                block((0,y-.078,0),(.78,.032,1.13),colour+":leather",.012)
            bar((.13,-.24,-.42),(.28,-.34,-.27),.09,SKIN)
            block((0,-.284,.19),(.46,.022,.27),"tan:paper",.006)


def thigh_piece(farm,s):
    x=.52*s
    if farm:
        rings([(1.01,.38,.38),(1.24,.455,.48),(1.85,.48,.48),(2.32,.5,.51),(2.51,.34,.38)],JEANS,12,x)
        patch((x,1.58),.47,.39,"patch:cloth" if s>0 else SKIRT,
              lambda a,b: -.48*math.sqrt(1-((a-x)/.48)**2),tilt=s*12)
    else:
        # Overlapping flared gores, rounded over both pivots.
        rings([(.93,.49,.52),(1.15,.53,.57),(1.96,.445,.468),(2.27,.41,.45),(2.49,.32,.33)],SKIRT,14,x*.88)


def lower(farm,s):
    x=.56*s
    if farm:
        rings([(.71,.46,.48),(.88,.49,.5),(1.1,.43,.45),(1.33,.43,.44),(1.5,.29,.3)],JEANS,12,x)
        cyl((x,0,.83),.5,.145,"gunmetal:canvas",b=.02,n=12)
        straw((x,0,.83),.36,14,.34,.17)
    else:
        rings([(.58,.56,.537),(.68,.58,.56),(1.21,.501,.51),(1.52,.38,.38)],SKIRT,14,x*.84)
        cyl((x,0,.5),.18,.56,SKIN,b=.02,n=9)
    with at((x,0,0),(0,0,s*8),1 if farm else .8):
        ball((0,-.245,.292),(.399,.635,.28),BOOT,n=11)
        cyl((0,.035,.516),.347,.66 if farm else .32,BOOT,b=.07,n=10)
        spin([(.36,0),(.415,.04),(.418,.15),(.39,.18)],"coffee:rubber",12,c=(0,-.235,0),deep=1.57)
        for i in range(2):
            cord([(-.19,-.34,.54+i*.08),(0,-.39,.56+i*.08),(.19,-.34,.54+i*.08)],.027,"tan:leather",4)


def crow():
    ico((0,.04,.26),(.184,.315,.187),"charcoal:feathers")
    ico((0,-.197,.39),(.168,.186,.17),"ink:feathers")
    cord([(0,-.302,.377),(0,-.395,.37),(0,-.548,.326)],[.084,.073,.009],"bus:paint",6)
    for s in SIDES:
        ico((s*.109,-.315,.431),.056,"snow",1)
        ico((s*.12,-.346,.433),.036,INK,1)
        cord([(s*.065,0,.16),(s*.07,0,.023),(s*.07,-.103,.02)],.019,"trunkD:skin",4)
    for i in (-1,0,1):
        ico((i*.069,.3877,.25),(.07,.19,.048),INK,1,rot=(0,0,-i*12))
    cord([(0,-.327,.339),(0,-.479,.269)],[.056,.008],"bus:paint",6)


def wing(s):
    outline=[(.105,-.117),(.37,-.197),(.64,-.15),(.86,-.068),(.93,.014),(.68,.017),(.853,.11),
             (.793,.157),(.58,.12),(.715,.22),(.644,.242),(.41,.19),(.473,.273),(.27,.219),(.105,.12)]
    plate([(s*x,y) for x,y in outline],.061,"ink:feathers",(0,0,.29),b=0)
    for i in range(4):
        ico((s*(.35+.123*i),.108-i*.014,.321),(.178,.082,.035),"charcoal:feathers",1,rot=(0,0,s*(45-12*i)))
    ico((s*.351,0,.32),(.285,.157,.038),"charcoal:feathers",1)


def balloon():
    red = "red:plastic"
    spin([(.06,1.06),(.28,1.12),(.62,1.26),(.92,1.57),(1.1,2),(1.18,2.51),
          (1.13,2.96),(.968,3.32),(.7,3.58),(.37,3.73),(.04,3.79)],red,26,deep=.82)
    spin([(.18,.91),(.23,.97),(.09,1.09),(.16,1.21)],red,12)
    torus((0,0,1.11),.15,.054,"darkred:plastic",n=12,k=5)
    cord(curve([(0,0,.99),(0,.49,.85),(.28,.86,.7),(-.28,1.12,.47),(.25,1.38,.24),(0,1.5,.09)],4),.038,"cream:cloth")
    things.mouth(-.939,2.16,.275)
    for s in SIDES:
        ball((s*.61,-.818,2.24),(.18,.037,.094),"pink:plastic",(0,0,s*27),9)
    for a,z,t,r in ((46,3.23,23,1.01),(-67,1.91,-29,1.08)):
        with at((r*sin(rad(a)),-.82*r*cos(rad(a)),z),(-32 if z>3 else 19,0,a)):
            block((0,0,0),(.59,.067,.207),"tan:canvas",.032,(0,t,0))
            block((0,-.037,0),(.23,.046,.24),"shell:cloth",.017,(0,t,0))


def football():
    # Truncate an icosahedron. Its vertices make twelve pentagons, its faces twenty hexagons.
    bm=bmesh.new()
    bmesh.ops.create_icosphere(bm,subdivisions=1,radius=1)
    with at((0,0,2.35),scale=(1.25,1,1.25)):
        ball((0,0,0),.978,"woodD:leather",n=20)
        def panel(c,points,m):
            u=c.orthogonal().normalized()
            v=c.cross(u)
            points.sort(key=lambda p: math.atan2(p.dot(v),p.dot(u)))
            face=bmesh.new()
            mid=face.verts.new(c)
            rows=[[face.verts.new(c.lerp(p.normalized(),k).normalized()*r) for p in points]
                  for k,r in ((.52,1),(.947,1),(.99,.978))]
            for i in range(len(points)):
                face.faces.new([mid,rows[0][i-1],rows[0][i]])
                for a,b in zip(rows,rows[1:]):
                    face.faces.new([a[i-1],b[i-1],b[i],a[i]])
            emit(face,m,65)
        for v in bm.verts:
            panel(v.co.normalized(),[v.co.lerp(e.other_vert(v).co,1/3) for e in v.link_edges],"charcoal:leather")
        for f in bm.faces:
            panel(f.calc_center_median().normalized(),[a.co.lerp(b.co,1/3) for a in f.verts for b in f.verts if a!=b],"cream:leather")
    bm.free()
    things.mouth(-.991,2.195,.235,"worry")
    for s in SIDES:
        cord([(s*.1,-1.06,2.946),(s*.32,-1.07,3.052),(s*.603,-.764,3.117)],.051,BOOT)


def magnet():
    red, silver = "red:paint", "steel:metal"
    # Two concentric arches with straight shanks. Ends sit over the shoe pivots.
    def arch(r,h):
        return [(r*cos(pi*i/28),2.75+h*sin(pi*i/28)) for i in range(29)]
    outline=[(1.94,1.97)]+arch(1.94,2.09)+[(-1.94,1.97),(-.76,1.97)]
    outline += arch(.76,.48)[::-1]+[(.76,1.97)]
    plate(outline,1.44,red,(0,.72,0),UPRIGHT,.105,3)
    mouth = [(.38*cos(i*pi/16),3.70-.36*sin(i*pi/16)) for i in range(17)]
    plate(mouth+[(0,3.67)],.065,"ink",(0,-.69,0),UPRIGHT,.017,1)
    ball((0,-.755,3.44),(.205,.036,.088),"pink",n=12)
    for s in SIDES:
        cord(curve([(s*.25,-.72,4.47),(s*.43,-.72,4.53),(s*.68,-.72,4.4)],4),
             [.016,.029,.043,.05,.052,.05,.043,.029,.016])
        x=1.35*s
        box((x,0,1.5),(1.2,1.46,1.04),silver,.092,seg=3)
        block((x,0,2.015),(1.17,1.455,.045),"chrome:metal",.018)
    for x,z,t in ((-1.68,1.36,-31),(-1.43,1.98,27),(-1.04,1.58,-15)):
        with at((x,-.744,z),(0,t,0)):
            cord(curve([(-.128,0,-.075),(-.128,0,.215),(0,0,.357),(.128,0,.215),
                        (.128,0,-.2),(0,0,-.344),(-.055,0,-.234),(-.055,0,.145),
                        (.047,0,.145),(.047,0,-.12)],3),.031,"chrome:metal",6)
    with at((-1.29,-.752,1.23),(56,-64,0)):
        cord([(0,0,-.17),(0,-.04,.21)],.071,"gunmetal:metal",9)
        for i in range(5):
            cyl((0,-.02,-.14+i*.066),.087,.023,silver,b=0,n=9)
        cyl((0,-.053,.21),.145,.086,silver,b=.014,n=12)
        for a in (0,90):
            block((0,-.055,.26),(.19,.038,.014),INK,0,(0,0,a))
    with at((1.56,-.754,2.01),(0,29,0)):
        cord([(0,0,-.64),(0,0,-.45),(0,0,.34)],[.079,.064,.043],"chrome:metal",9)
        ball((0,0,.56),(.213,.085,.327),"chrome:metal",n=15)
        ball((0,-.046,.56),(.167,.043,.265),"gunmetal:metal",n=12)
        sweep([(.194*cos(i*pi/12),-.045,.56+.303*sin(i*pi/12)) for i in range(24)],
              .019,"chrome:metal",5,closed=True)
    with at((1.43,-.855,1.17),(0,-11,0)):
        block((0,0,0),(.88,.33,.116),"royal:paint",.047)
        block((.295,0,.157),(.19,.26,.29),"gunmetal:metal")
        block((0,0,.213),(.79,.257,.095),silver,.016,(0,10,0))
        box((0,0,.327),(.92,.33,.18),"royal:paint",.075,(0,10,0),2)
        cyl((.3,-.164,.203),.052,.036,silver,UPRIGHT,.007,10)


def shoe(s):
    # Plain slip-ons with a rolled sock and one continuous sole.
    x=.42*s
    cord([(x,0,1.54),(x,.04,.51)],.11,"ink:rubber",8)
    spin([(.155,.38),(.2,.52),(.175,.62),(.222,.71),(.18,.78),(.21,.87),(.16,.915)],"white:cloth",10,c=(x,.04,0))
    with at((x,0,0),(0,0,s*10)):
        spin([(.272,0),(.315,.048),(.32,.14),(.297,.181)],"cream:rubber",14,c=(0,-.17,0),deep=1.91)
        rings([(.12,.296,.56,-.17),(.25,.303,.55,-.17),(.33,.274,.47,-.14),(.47,.247,.321,.013),(.549,.2,.237,.05)],"red:canvas",14)


MODELS = {
    **figure("Teacher_",teacher_body,teacher_head,partial(jaw,False),*[partial(f,False) for f in (upper_arm,fore,thigh_piece,lower)]),
    **figure("Scarecrow_",farm_body,farm_head,partial(jaw,True),*[partial(f,True) for f in (upper_arm,fore,thigh_piece,lower)]),
    "Crow_Body":crow, "Crow_WingL":partial(wing,1), "Crow_WingR":partial(wing,-1),
    "BalloonBody":balloon, "FootballBody":football, "MagnetBody":magnet,
    "WalkerEyes":things.eyes, "WalkerLids":things.lids, "WalkerWingL":things.arm(1), "WalkerWingR":things.arm(-1),
    "WalkerLegL":partial(shoe,1), "WalkerLegR":partial(shoe,-1),
}
if __name__ == "__main__":
    run({name:piece(build) for name,build in MODELS.items()})
