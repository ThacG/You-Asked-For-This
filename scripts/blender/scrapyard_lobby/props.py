"""Hangar props and modules. Usage: blender -b --factory-startup -P props.py -- <out> yard|modules"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from gamekit import *
import kit, kit3
CONC = c_('conc', '8A8490', .7); CONC2 = c_('conc2', '6B6674', .7)
def pad():
    lathe([(0,1.2),(9.6,1.2),(9.9,.95),(12.1,.95),(12.5,.6),(12.5,0)], CH, n=32); cyl((0,0,1.22),9.4,.12,GR)
    for k in range(20):
        a = 2*pi*(k+.5)/20
        box((11*math.cos(a),11*math.sin(a),1.0),(1.3,1.9,.14),YE if k%2 else BLK,0,(0,0,a))
    for k in range(6): a = 2*pi*k/6+.3; box((6.4*math.cos(a),6.4*math.sin(a),1.3),(4.4,.8,.12),CH2,0,(0,0,a)); cyl((3.4*math.cos(a),3.4*math.sin(a),1.3),.4,.16,STL)
    torus((0,0,1.32),2.6,.22,YE); arc(9.62,9.9,1.1,1.32,0,360,ME,0,28)
    for a in (40,140,220,320): r = math.radians(a); x,y = 12.3*math.cos(r),12.3*math.sin(r); cyl((x,y,1.7),.55,3.4,GR); lathe([(.75,0),(.75,.9),(.4,1.3),(0,1.4)],ME,(x,y,3.4)); torus((x,y,3.4),.8,.14,CH)
def deck():
    box((0,0,.25),(14.6,10.6,.5),CH,.12); box((0,0,.52),(13.4,9.4,.1),GR,0)
    for i in range(3):
        for j in range(2): box((-4.4+i*4.4,-2.3+j*4.6,.58),(4.1,4.3,.06),GR2,0); [cyl((-4.4+i*4.4+sx*1.7,-2.3+j*4.6+sy*1.8,.62),.16,.06,CH) for sx in (-1,1) for sy in (-1,1)]
    for s in (-1,1):
        box((s*6.95,0,.6),(.34,9.8,.14),ME,0); box((0,s*4.95,.6),(13.6,.34,.14),ME,0)
        for t in (-1,1): box((s*6.7,t*4.7,.75),(1.3,1.3,.4),YE,.1)
    for s in (-1,1):                                                       # six standing marks
        for k in range(3): torus((-4.2+k*4.2,s*2.2,.63),1.25,.09,YE)
def console():
    cyl((0,0,.25),1.2,.5,CH,b=.15); box((0,.1,1.7),(1.1,1,3),GR,.18); box((0,-.45,1.9),(.6,.2,1.4),YE,0); horn([(.5,.4,.4),(1.6,1.2,.2),(3,1.6,.15)],.16,.16,BLK)
    with at((0,-.1,4.1),rot=(-.42,0,0)):
        box((0,.1,0),(5,.7,3.5),YE,.35); box((0,-.28,0),(4.5,.14,3),NAVY,0); cyl((2.05,.1,2.1),.3,.8,GR); ball((2.05,.1,2.7),(.42,.42,.42),RED); cyl((-1.7,.1,2.0),.12,1.4,STL); ball((-1.7,.1,2.8),(.25,.25,.25),YE)
        for x in (-2.2,2.2): [cyl((x,-.36,z),.13,.1,STL,X90) for z in (-1.35,1.35)]
def sign():
    box((0,0,0),(10.4,1.1,6),CH,.6); box((0,-.5,0),(9.6,.2,5.2),NAVY,0)
    for z in (-2.75,2.75): box((0,-.5,z),(9.2,.4,.26),ME,0)
    for x in (-4.95,4.95): box((x,-.5,0),(.26,.4,4.8),ME,0); cyl((x*.84,0,3.5),.18,1.3,GR); torus((x*.84,0,4.2),1.7,.14,YE); box((x*.84,0,4.2),(3.2,.34,.08),GR2,0,(0,0,.5)); box((x*.84,0,4.2),(3.2,.34,.08),GR2,0,(0,0,.5+pi/2)); cyl((x*.84,0,4.25),.35,.5,CH)
    for x in (-3,0,3): box((x,.6,0),(1.4,.3,3.6),GR,0)
def stall(m1, m2, goods):
    w = 13
    box((0,0,1.9),(w,3.4,3.8),WD,.2); box((0,-.1,3.95),(w+.8,4.4,.4),CRM,.12); [box((-w/2+.8+k*1.63,-1.82,1.9),(1.3,.2,3),(m1,CRM)[k%2],0) for k in range(8)]
    for x in (-w/2,w/2): box((x,1.6,5.6),(.55,.55,11.2),CRUST,.1); box((x,-1.7,5),(.42,.42,10),CRUST,0)
    for k in range(8): x = -w/2+w*(k+.5)/8; box((x,-1,10.4),(w/8,6.8,.35),(m1,m2)[k%2],0,(.3,0,0)); cyl((x,-4.2,9.3),w/16,.3,(m1,m2)[k%2],X90,v=10)
    box((0,-1.6,13.2),(w*.94,.8,2.8),NAVY,.3); [ball((-5.8+k*2.32,-2.1,14.8),(.3,.3,.3),BULB) for k in range(6)]; box((0,1.9,6.4),(w-.6,.3,5),CRM,0); box((0,1.4,7),(w-1,1,.2),WD,0)
    for k in range(5):
        x = -w/2+1.6+k*(w-3.2)/4
        if goods == 0: ball((x,-.5,4.95),(.75,.75,.6),(TOAST,ORG)[k%2]); cone((x,-.5,4.15),.55,.8,CRM,r2=.8,n=8); cyl((x,1.4,7.75),.45,1.2,SH[k])
        else: cyl((x,-.5,4.75),.62,1.2,SH[k]); torus((x,-.5,5.35),.6,.1,STL); cyl((x,1.4,7.7),.5,1.1,SH[(k+4)%10])
    if goods == 0:
        with at((4.6,.4,4.1)): cyl((0,0,1),1,2,STL); cone((0,0,2),1,.7,RED,r2=.3,n=12)
    else: box((4.9,.4,4.7),(1.6,1.6,1.2),RED,.1); horn([(4.9,-.4,5),(5.6,-1.8,5.2),(5.9,-2.6,4.4)],.18,.14,BLK)
def scrap(seed, n=26):
    q = random.Random(seed)
    for k in range(n):
        d = q.random()**.7; a = q.random()*2*pi; x, y, z = 6.5*d*math.cos(a), 4.6*d*math.sin(a), .5+4.6*(1-d)*q.uniform(.6,1); m = q.choice([RST,STL,YE,TEAL,CH,ORG,CONC2]); t = q.randrange(5); rt = (q.random(),q.random(),q.random()*3)
        if t == 0: box((x,y,z),(q.uniform(2.4,5),q.uniform(1.2,3),q.uniform(1,2.4)),m,.16,rt)
        elif t == 1: cyl((x,y,z),q.choice([1.2,1.6]),2.8,m,(q.random()*2,q.random()*2,0))
        elif t == 2: torus((x,y,z),1.7,.62,BLK,rt)
        elif t == 3: horn([(x-2.6,y,z),(x,y+.8,z+1.6),(x+2.4,y,z+.5)],.38,.38,m)
        else: gear((x,y,z),2,m,rot=(q.random()*2,q.random(),0),teeth=9)
def drums():
    for k,(x,y,m) in enumerate(((-1.7,0,RED),(1.4,.6,TEAL),(-.1,-2.4,YE))): cyl((x,y,2),1.45,3.9,m,b=.15); [torus((x,y,z),1.48,.12,CH) for z in (1.3,2.7)]; cyl((x+.5,y,4),.28,.2,STL)
    cyl((3.6,-1.4,1.45),1.45,3.9,ORG,(pi/2,0,.5),.15); box((3.6,-3.1,.3),(1,.8,.6),WD,0,(0,0,.5))
def tank():
    lathe([(0,-9),(2.6,-8.6),(4,-7),(4.2,-5),(4.2,5),(4,7),(2.6,8.6),(0,9)],CRM,(0,0,6.6),(0,pi/2,0)); [torus((x,0,6.6),4.25,.28,RED,(0,pi/2,0)) for x in (-5,0,5)]
    for x in (-5.4,5.4): box((x,0,1.6),(1.6,7.4,3.2),CH,.2); box((x,0,3.2),(1.4,5.8,1),GR,0)
    box((0,-4.1,6.6),(8,.5,2.6),YE,.1); text('ROCKET JUICE',(0,-4.4,6.6),1.0,CH); cyl((0,0,11.4),1.1,1.2,GR); torus((0,0,12.2),1.2,.2,RED); horn([(6,-3,3),(8,-6,1),(4,-9,.4),(8,-12,.4),(6,-15,.4)],.45,.45,BLK); box((8.6,-2.4,4),(2.2,1.6,4),RED,.15); cyl((8.6,-3.3,5),.6,.2,CRM,X90)
    for z in range(5): box((-8.2,-1.4,1+z*1.9),(.2,2,.22),STL,0)
    [box((-8.2,-1.4+s,5),(.24,.24,9.4),STL,0) for s in (-1,1)]
def crate_hook():
    box((0,0,4),(8,8,8),CB,.2)
    for s in (-1,1): [box((s*3.7,t*4.05,4),(.8,.3,8),WD,0) for t in (-1,1)]; [box((t*4.05,s*3.7,4),(.3,.8,8),WD,0) for t in (-1,1)]
    for z in (.4,7.6): [box((0,t*4.05,z),(8,.3,.8),WD,0) for t in (-1,1)]
    box((0,-4.15,4),(5.4,.2,3.6),CRM,0); text('MORE',(0,-4.3,4.8),1.3,CH); text('PODS',(0,-4.3,3.3),1.3,CH)
    for s in (-1,1): [horn([(s*3.6,t*3.6,8),(0,0,12.4)],.14,.14,BLK) for t in (-1,1)]
    torus((0,0,13.2),1.1,.32,STL,X90); cyl((0,0,28),.18,29,BLK)
def tyres(): [torus((.2*(k%2),0,.62+k*1.2),1.7,.62,BLK) for k in range(4)]; torus((3.3,.6,.62),1.7,.62,BLK); lathe([(.9,0),(.7,1.4),(.35,2.6),(0,2.8)],ORG,(3.3,.6,.9)); torus((3.3,.6,2.3),.66,.14,CRM)
def cone3(): box((0,0,.15),(2,2,.3),ORG,0); lathe([(.8,.2),(.5,1.5)],ORG); lathe([(.52,1.4),(.36,2.1)],CRM); lathe([(.37,2.05),(.15,3),(0,3.05)],ORG)
def lead():
    box((0,0,9),(17,1.6,14),CH,.6); box((0,-.85,8),(15.6,.2,10.6),NAVY,0); box((0,-.4,17),(14,1.6,3),YE,.5); [cyl((x,.3,2),.5,4.4,GR) for x in (-6.6,6.6)]; [box((x,0,.25),(3,4,.5),CH,.1) for x in (-6.6,6.6)]; gear((-8.6,-.3,17),2,BR,rot=X90,teeth=10); gear((8.4,-.3,15.6),1.5,GR2,rot=X90,teeth=9)
    ball((0,-.5,20.4),(1.5,1.2,1.3),GOLD); lathe([(1.2,0),(.4,.9),(.5,1.6)],GOLD,(0,-.5,18.4)); [torus((s*1.6,-.5,20.5),.7,.16,GOLD,X90) for s in (-1,1)]
def bench():
    for x in (-3,3): torus((x,0,1),1,.45,BLK,X90)
    box((0,0,2.2),(9,2.4,.4),WD,.08); box((0,1.2,3.8),(9,.35,1.5),WD,0,(-.2,0,0)); [box((x,1.1,3),(.35,.3,2.6),STL,0,(-.2,0,0)) for x in (-3.6,3.6)]
def chick(): kit3.chicken((0,0,0),0,.9)
def bot(): kit3.robot((0,0,0),0,1,.35)
def dro(): kit3.drone((0,0,0),0,None,1)
def shut():
    w, h = 24, 15
    for k in range(12): box((0,0,h*(k+.5)/12),(w,.5 if k%2 else .7,h/12),YE if k%2 else CH,0)
    for s in (-1,1): box((s*(w/2+.8),0,h/2+.6),(1.8,2,h+1.2),GR,.25); cyl((s*(w/2+.8),-1.2,h+.2),.6,.5,RED,X90)
    box((0,0,h+1.8),(w+3.6,2.4,3.2),CH,.4); text('COMING SOON-ISH',(0,-1.26,h+1.8),1.7,YE)
YARD = dict(Pad=pad, Deck=deck, Console=console, SignFrame=sign, StallFood=lambda: stall(RED,CRM,0), StallPaint=lambda: stall(TEAL,CRM,1), ScrapA=lambda: scrap(3), ScrapB=lambda: scrap(8), Drums=drums, FuelTank=tank, HangingCrate=crate_hook, Tyres=tyres, Cone=cone3, CrewBoard=lead, Bench=bench, Chicken=chick, Robot=bot, Drone=dro, Shutter=shut)
# modules: one colour each, tinted in Studio
def truss20():
    w = 3.4
    for y in (-w/2,w/2): [box((0,y,z),(20,.42,.42),GR,0) for z in (-w/2,w/2)]
    for k in range(5):
        x = -8+k*4; a = math.atan2(w,4)*(1 if k%2 else -1)
        for y in (-w/2,w/2): box((x,y,0),(math.hypot(4,w),.24,.24),GR,0,(0,a,0)); box((x,0,y),(math.hypot(4,w),.24,.24),GR,0,(0,0,a))
    for x in (-9.9,9.9): [box((x,0,z),(.3,w+.5,.5),GR,0) for z in (-w/2,w/2)]; [box((x,y,0),(.3,.5,w+.5),GR,0) for y in (-w/2,w/2)]
def rib():
    box((0,0,24),(2.2,4.4,48),GR,.2); [box((s*1.7,0,24),(1.2,6,47),GR,.15) for s in (-1,1)]
    for k in range(6): box((0,-2.6,4+k*8),(4.8,1,.9),GR,.1); [cyl((s*1.6,-3.15,4+k*8),.3,.3,GR,X90) for s in (-1,1)]
    box((0,0,1.2),(6.6,8.4,2.4),GR,.3); [cyl((s*2.6,t*3.4,2.6),.4,.5,GR) for s in (-1,1) for t in (-1,1)]
def panel():
    n = 7
    for k in range(n): plate([(-.72,0),(-.42,.42),(.42,.42),(.72,0)],11.8,GR,(-4.3+k*1.433,0,0),(-pi/2,0,0),0)
    [box((0,-.25,z),(10,.5,.6),GR,0) for z in (-5.6,5.6)]
def wire():
    P = [(-20+4*i,0,-5*4*(i/10)*(1-i/10)) for i in range(11)]; horn(P,.1,.1,BLK); [cyl((x,0,z-.35),.22,.5,BLK,v=6) for x,_,z in P[1:-1]]
    for x,_,z in P[1:-1]: lathe([(.2,-.55),(.5,-.95),(.42,-1.4),(0,-1.6)],ME,(x,0,z),n=6)
def mesa(): rock((0,0,0),(10,8,7),ROCK,4,2)
MODULES = dict(Truss=truss20, Rib=rib, Panel=panel, BulbString=wire, Mesa=mesa)
if __name__ == '__main__':
    out, what = sys.argv[sys.argv.index('--')+1:]
    for n, f in (YARD if what == 'yard' else MODULES).items(): random.seed(7); R.seed(11); group(n, f)
    export('Yard' if what == 'yard' else 'Modules', out, tint=what != 'yard')
