"""The five Scrapyard capsules as game models. Usage: blender -b --factory-startup -P capsules.py -- <out> <name>"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from gamekit import *
def trolley(shut=False):
    steps(-12.4,3.5)
    with at((0,0,2.6)):
        box((0,0,1),(12,15,1),STL,.3); plate([(-7,0),(7,0),(8.2,8),(-8.2,8)],14.5,BL,(0,0,1.4),b=.4)
        for z in (2.6,4.6,6.6,8.6):
            w=6.9+z*.16; [box((s*w,0,z),(.35,15.6,.35),STL,.1) for s in (-1,1)]; box((0,-7.7,z),(2*w,.35,.35),STL,.1)
        for k in range(8): y=-7+k*2; [box((s*7.75,y,5.4),(.3,.3,8),STL,.08,(0,s*.15,0)) for s in (-1,1)]
        for k in range(9):
            if abs(k-4)>2: box((-7.2+k*1.8,-7.75,5.4),(.3,.3,8),STL,.08)
        torus((0,0,9.6),7.9,.55,RED); dome((0,0,9.6),7.6,GLS); arc(7.45,7.7,0,.5,-4,4,YE,0)
        for a in (0,pi/3,2*pi/3): torus((0,0,9.6),7.6,.16,YE,(pi/2,0,a))
        pass
        with at((0,8,9)): cyl((0,2.2,3.2),.8,16,RED,(0,pi/2,0),.3); [box((s*6.4,1,1.4),(.6,.6,4.6),STL,.15,(-.5,0,0)) for s in (-1,1)]
        door((0,-7.6,1.3),6.6,7.6,2.2,seat=YE)
        for s in (-1,1): booster((s*10.4,3,1.5),2.1,9,CRM); box((s*8.8,3,5),(2.4,1.6,1.2),CH,.2); eye((s*3.1,-8.4,10.6),1.55,(-s*.5,-.3),RED)
    for x in (-5,5):
        for y in (-6,6): cyl((x,y,2.6),1.6,1,BLK,(0,pi/2,0),.2); cyl((x,y,2.6),.7,1.2,YE,(0,pi/2,0)); box((x,y,4),(1.5,1.6,1.4),STL,.2)
def bread(c,rot=(0,0,0),mood=0):
    with at(c,rot=rot):
        P=[(-3.2,0),(3.2,0),(3.2,4.4),(4,5.4),(3.7,7),(2,7.8),(-2,7.8),(-3.7,7),(-4,5.4),(-3.2,4.4)]; plate(P,1.5,CRUST,b=.35); plate([(x*.86,.5+z*.87) for x,z in P],1.7,TOAST,b=0)
        for s in (-1,1): eye((s*1.4,-.95,4.4),.85,(s*.2,.3))
        ball((0,-1,2.6),(.9,.25,.75),BLK); ball((0,-1.15,2.3),(.5,.2,.3),PNK)
def toaster(shut=False):
    for x in (-6,6):
        for y in (-3.4,3.4): cyl((x,y,1.8),.8,3.4,STL); torus((x,y,1.6),1,.24,STL)
    steps(-11.4,3.6)
    with at((0,0,3.4)):
        box((0,0,6),(18.5,12.5,12),RED,3,); box((0,0,.7),(19.2,13.2,1.7),CH,.7); box((0,0,6.2),(18.9,8,1.1),CRM,.3)
        for y in (-2.6,2.6): box((0,y,12),(13.5,2.6,.6),CH,.25); box((0,y,12.25),(12.4,1.7,.35),AM,0)
        bread((-2.4,-2.6,10.4),(0,-.12,0)); bread((2.8,2.6,11.8),(0,.16,0)); point((0,-1,15),1500,(1,.5,.2))
        door((0,-6.2,.6),7,8,2.4,seat=TEAL,shut=shut,rim=RE if shut else ME)
        for s in (-1,1): eye((s*6.4,-6.2,8.4),1.7,(-s*.4,.1),CH)
        for k in range(3): cyl((6.6,-6.4,4.6-k*1.5),.55,.5,(YE,CRM,TEAL)[k],X90)
        cyl((-6.6,-6.5,3.4),1.5,.6,CRM,X90); box((-6.6,-6.9,3.9),(.3,.2,1.3),RED,0)
        box((10,0,7),(1.6,3,1.4),BLK,.4); box((9.4,0,6),(.3,.8,8),CH,0); booster((-10.6,1,1),1.7,7.5,YE,tip=CH); booster((10.9,3.6,1),1.7,7.5,YE,tip=CH)
        horn([(-6,6,2),(-12,9,1),(-15,4,3),(-13,0,-2.6),(-17,-5,-2.8)],.35,.35,BLK)
def sub(shut=False):
    steps(-11.2,2.3)
    for x in (-7,0,7):
        for y in ((1,) if x==0 else (-1,1)): horn([(x,y*3,6),(x+(x/7)*2,y*8,8),(x+(x/7)*3,y*9,1)],.65,.5,YE); ball((x+(x/7)*3,y*9,1),(1.3,1.5,.7),CH); ball((x+(x/7)*1.6,y*7,7.3),(1,1,1),CH)
    with at((0,0,9.2)):
        lathe([(0,-13),(3.4,-12.4),(5.4,-10),(6.4,-6),(6.6,0),(6.4,6),(5.2,10.5),(3.2,13),(0,14)],TEAL,rot=(0,pi/2,0)); [torus((x,0,0),r,.3,YE,(0,pi/2,0)) for x,r in ((-8,5.95),(0,6.6),(8,6.05))]
        for x,z,m,a in ((-4.6,3.4,ORG,.2),(5.6,-2.6,CRM,-.3),(10.4,1.2,RST,.4)):
            box((x,-math.sqrt(max(0,(6.4-abs(x)*.14)**2-z*z))-.0,z),(3.2,.4,2.6),m,.1,(math.asin(z/6.6)*-1,a,0))
        box((-1,0,7.6),(8,5,5),TEAL,1.6); box((-1,0,10),(8.5,5.5,.8),YE,.3); horn([(-1,0,9),(-1,0,15),(-1,-.6,16.4),(-1,-3.2,16.4)],.65,.65,STL); eye((-1,-3.6,16.4),1.4,(.4,-.3),YE); text('S.S. PROBABLY',(-1,-2.62,7.6),.8,CRM)
        for x in (-8.6,8): torus((x,-5.7,1.2),1.7,.4,BR,X90); cyl((x,-5.5,1.2),1.6,.5,INT,X90);

        door((0,-5.6,-6.6),6.6,8.4,3,seat=ORG)
        for k in range(4):
            with at((15,0,0),rot=(k*pi/2,0,0)): box((0,0,3),(.5,2,4.4),BR,.3,(0,0,.6))
        ball((15,0,0),(1.2,1.1,1.1),RED); plate([(0,0),(-6,5),(-7.5,5),(-7,0)],.6,YE,(15,0,3)); plate([(0,0),(-6,-5),(-7.5,-5),(-7,0)],.6,YE,(15,0,-3))
        eye((-12.6,-3.0,2.4),1.3,(-.4,0),TEAL,(0,0,-.7)); horn([(-13.6,-2,-1.8),(-12.4,-3.8,-2.6),(-10.4,-5,-2)],.18,.18,BLK)
def egg(shut=False):
    steps(-11.4,1.7)
    for k in range(46): a=k*2.4; r=R.uniform(6.3,9); box((r*math.cos(a),r*math.sin(a),R.uniform(1.4,4.2)),(R.uniform(4,8),.55,.55),R.choice([RST,WD,YE,STL,CRUST]),.1,(R.uniform(-.3,.3),R.uniform(-.35,.35),a+pi/2+R.uniform(-.4,.4)))
    with at((0,0,2)):
        E=[(0,0),(3.6,.6),(6.2,3),(7.3,6.4),(7.1,9.6),(6.1,12)]; lathe(E,CRM)
        for k in range(14): a=2*pi*k/14; plate([(-1.4,-.2),(1.4,-.2),(0,2.2)],.5,CRM,(6.05*math.cos(a),6.05*math.sin(a),11.9),(0,0,a+pi/2),0)
        for a,z,s in ((-.5,8,1.1),(3.6,8.6,1.2),(4.1,3.6,.8),(-.9,3.8,.8),(.2,5,1.3),(2.8,5,1.1)): r=7.0 if z<9 and z>5 else 6.4; ball((r*math.cos(a),r*math.sin(a),z),(s,s,s),ORG)
        ball((0,.4,13.6),(5,5,5.4),WH);
        for k in range(3): ball((0,-1.6+k*2.4,19.2-abs(k-1)*.5),(.9,1.7,2),RED)
        cone((0,-4.2,13.8),1.5,3.4,ORG,X90); ball((0,-5,11.9),(.8,.8,1.5),RED); [eye((s*2.2,-3.9,15.6),1.6,(-s*.35,-.1),WH) for s in (-1,1)]; [box((s*2.3,-5.2,17.3),(2.6,.5,.5),BLK,.1,(0,s*.4,0)) for s in (-1,1)]
        torus((0,.4,17),4.35,.4,CRUST); [cyl((s*1.9,-3.9,18.1),1.3,.8,GOLD,(pi/2-.5,0,0)) for s in (-1,1)]; [cyl((s*1.9,-4.3,18.25),.95,.3,CYE,(pi/2-.5,0,0)) for s in (-1,1)]
        door((0,-6.4,0),6.6,7.8,2.4,seat=RED)
        for s in (-1,1): plate([(0,0),(s*5,3),(s*6.4,1.2),(s*5.6,-.4),(s*5.2,-2),(s*3.6,-2.2),(0,-3.6)],1.1,WH,(s*6.6,0,9.4),(0,0,0),.4); booster((s*7.6,5,1),1.8,8,RED,tip=YE)
def vend():
    with at((0, 0, 3.4)):
        box((0,0,12),(14,11,24),PUR,1.4); box((0,0,22),(14.8,11.8,4.4),YE,.9); text('SNACKS-ISH',(0,-6.05,22),1.75,RED)
        box((0,-5.3,13.9),(12,.9,8.6),CH,.3); box((-1.6,-5.6,13.9),(7.8,.5,7.8),INT,.1)
        for z in range(3):
            box((-1.6,-6.0,10.6+z*2.5),(7.8,.6,.24),STL,0)
            for k in range(6): cyl((-4.7+k*1.25,-6.1,11.55+z*2.5),.47,1.55,SH[(k*3+z*4)%10])
        box((4.4,-5.8,14.6),(2.6,.6,4.6),NAVY,.2); box((4.4,-6.15,16),(2,.2,1),CYE,0); [box((3.8+(k%3)*.6,-6.15,14.4-(k//3)*.75),(.42,.2,.5),CRM,0) for k in range(9)]; box((4.4,-6.2,11.6),(2.2,.3,.5),BLK,0)
        door((0,-5.2,0),7,8.6,2.8,seat=PNK,fr=NAVY)
        for s in (-1,1):
            booster((s*9.6,0,0),2.7,16,RED,tip=CRM); box((s*7.4,0,5),(2.4,3.4,1.6),CH,.2); box((s*7.4,0,13),(2.4,3.4,1.6),CH,.2); eye((s*3,-3.8,25.6),2,(-s*.3,.1),YE)
            plate([(0,0),(s*4.6,-3.4),(s*4.6,-6),(0,-3)],.6,YE,(s*12.2,0,5),b=0)
            box((s*5.6,-4,-1.7),(1.2,1.2,3.6),CH,.15); box((s*5.6,4,-1.7),(1.2,1.2,3.6),CH,.15)
        nozzle((0,1,0),2.2)
        for x in (-3,0,3): cyl((x,1,24.8),.14,3,GR); ball((x,1,26.6),(.45,.45,.45),RED)
    steps(-9.2,3.3)
def steps(y, top, w=7, bottom=0):
    n = max(1, round((top-bottom)/1.15)); h = (top-bottom)/n
    for k in range(n): box((0, y-k*1.25, bottom+(n-k)*h/2-.12), (w+.8, 1.6, (n-k)*h-.1), CH, .15); box((0, y-k*1.25-.6, bottom+(n-k)*h-.13), (w+.6, .3, .12), YE, 0)
NAMES = {'CapsuleTrolley': trolley, 'CapsuleToaster': toaster, 'CapsuleSub': sub, 'CapsuleEgg': egg, 'CapsuleVending': vend}
if __name__ == '__main__':
    out, *names = sys.argv[sys.argv.index('--')+1:]
    for n in names or NAMES:
        random.seed(7); R.seed(11); group(n, NAMES[n]); export(n, out)
