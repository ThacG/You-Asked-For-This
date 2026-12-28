import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from kit import *
floor(-60,60,-64,48,8,mat('e1','A9A697',.28),mat('e2','C0B9A6',.28))
box((0,50,34),(124,1.2,72),mat('back','53616E',.6),.1)
for s in (-1,1): box((s*61,-8,34),(1.2,116,72),mat('side%d'%s,'5D6B77',.6),.1)
for x in range(-54,55,18): box((x,49,34),(2,1.4,70),GR,.3); box((x,48.2,34),(.3,.2,64),BES if x%4 else MES,0)
box((0,-8,73),(124,116,1),CH2,.1)
for y in range(-56,48,20): [box((x,y,72.2),(18,2.4,.5),LW,.1) for x in (-40,0,40)]; truss((-60,y+8,70.5),(60,y+8,70.5),2.4)
for s in (-1,1):
    for y in range(-56,48,14): box((s*60,y,34),(1.6,1.6,70),GR,.3); box((s*60.2,y+7,12),(.6,11,20),mat('sp%d%d'%(s,y),'71808C',.5),.3); box((s*60.2,y+7,33),(.5,10,9),LWS if y%28 else BES,.3)
# core
for sx in (-1,1):
    for sy in (-1,1): box((sx*11,20+sy*9,36),(3,3,72),CH,.5); box((sx*11,20+sy*9-1.6,36),(.5,.2,68),ME,0)
box((0,20,44),(19,15,48),mat('core','34404A',.5),.6)
for z in (30,40,50,60): box((0,11.6,z),(17,.5,.5),MES,.05); 
for z in (33,43,53):
    for x in (-5.5,0,5.5): box((x,12.1,z+2),(4.4,.4,5),LWS if (x+z)%2 else BES,.2)
for z in (26.5,45,63): torus((0,20,z),17,1,GR2); torus((0,20,z+.9),17,.22,ME); [box((13*math.cos(a),20+13*math.sin(a),z),(8,2,1.4),YE,.3,(0,0,a)) for a in (.78,2.36,3.93,5.5)]
with at((0,7.5,0),0,1.2): lift(3.8)
board((0,4.6,22.2),25)
# helix tubes
for h0,m in ((0,None),(6,None)):
    pts=[]
    for k in range(60): a=k*.36+(pi if h0 else 0); pts.append((19.5*math.cos(a),20+19.5*math.sin(a),27+h0*.5+k*.72))
    tube(pts,.95,0,GL,R=.1)
    for k in range(2,60,3): a=k*.36+(pi if h0 else 0); capsule(pts[k],(-math.sin(a),math.cos(a),.1),1.45); 
    for k in range(0,60,4): a=k*.36+(pi if h0 else 0); cyl(pts[k],1.15,.4,BR,Vector((-math.sin(a),math.cos(a),.1)).to_track_quat('Z','Y'),.04,20)
def pod(c,rz,col,label,kind,w=24,h=14,d=16,rot=None):
    with at(c,rz,1,rot):
        for z in (0,h): box((0,0,z),(w,d,1.6),IV,.7)
        for s in (-1,1): box((s*(w/2-.5),0,h/2),(1.4,d,h),IV,.6); box((s*(w/2+.1),-d/2+1,h/2),(.6,1.4,h-3),col,.2)
        box((0,d/2-.5,h/2),(w-1,1,h),IV2,.2); box((0,-d/2-.05,.1),(w-3,.3,.4),BE,.05); box((0,-d/2-.05,h),(w-3,.3,.4),BE,.05)
        box((0,-d/2-.2,h+1.9),(w*.62,1,2.4),col,.4); text(label,(0,-d/2-.8,h+1.9),1.35,WH if col is not YE else CH); box((0,0,h-1),(w-6,d-6,.3),LW,.1); area((0,-1,h-1.5),w*.5,1500,(1,.88,.68),s2=d*.5)
        for x in (-w*.3,w*.3): box((x,0,-1.4),(3,d*.8,1.4),CH,.3)
        if kind=='shop':
            for z in (4,7.5): box((0,d/2-2,z),(w-5,2.4,.3),WD,.1); [(ball((x,d/2-2,z+.2),(.9,.9,.75),mm),cyl((x,d/2-2.1,z+.25),1.1,.12,mm)) for x,mm in zip((-7,-3.5,0,3.5,7),(YE,BL,OR,GN,YE))]
            avatar((-6,-2,.8),.2,OR,.1); avatar((5,-3.5,.8),pi*.9,GN,(0,1.5),skin=SK2)
        if kind=='lounge':
            box((-3,3.5,2),(11,3.4,2.2),BL,.6); box((-3,5.2,3.8),(11,1.4,3.4),BL,.5); avatar((-5,2.8,1.6),0,YE,.7,sit=True); plant((7.5,3,.8),.9); box((-2,-1.6,1.9),(6,2.6,.4),WD,.1); cyl((-2,-1.6,1.3),.4,1.2,CH); cyl((-3,-1.6,2.5),.35,.8,YE)
            box((7.5,-3,4),(3,2.4,6.4),CH,.3); box((7.5,-4.25,4.4),(2.3,.1,3.6),BES,.1)
        if kind=='trophy':
            for x,hh in ((-6.5,2.4),(0,3.8),(6.5,2.4)): box((x,1,.8+hh/2),(4,4,hh),CH,.3); box((x,-1.05,.8+hh*.6),(2.4,.1,.7),BR,.05)
            chicken((0,1,4.6),0,1.35); cyl((-6.5,1,4.4),.4,2,BR); ball((-6.5,1,6.1),(1.3,1.3,1.2),BR); ball((6.5,1,4.5),(1.5,1.5,1.9),WH)
        if kind=='desk':
            box((1,-1,3),(9,3.6,.5),WD,.15); [box((1+x,-1,1.8),(.5,3,2.2),CH,.1) for x in (-4,4)]; box((2.6,-.8,4.7),(3,.4,2.2),BLK,.15); box((2.6,-1.05,4.7),(2.6,.1,1.8),BES,0); box((-1.6,3.2,2),(2.8,2.6,.5),CH,.2); box((-1.6,4.4,4),(2.8,.5,4),CH,.2); avatar((-1.6,2.9,1.4),0,BL,1.1,sit=True); box((-7,4,4),(3,3,6.6),GR,.2); cyl((-2,-1.6,3.7),.35,.8,YE)
        if kind=='shut':
            n=9
            for k in range(n): box((0,-d/2+.6,h*(k+.5)/n),(w-3,.6,h/n*.94),YE if k%2 else CH,.1)
def dock(z,s,y=20,x1=60):
    for yy in (-5,5): box((s*(11+x1)/2,y+yy,z),(x1-11,1.4,1.8),GR,.2); box((s*(11+x1)/2,y+yy,z+1),(x1-11,.5,.3),YE,.05)
    box((s*x1,y,z),(2,14,4),CH,.4)
for z,s in ((17.5,-1),(17.5,1),(39.5,-1),(39.5,1)): dock(z,s)
pod((-36,18,19.8),0,BL,'STAFF SHOP','shop',26); pod((37,18,19.8),0,GN,'LOUNGE','lounge',26)
pod((37,18,41.8),0,YE,'COMING SOON-ISH','shut',26)
with at((-37,17,41)): pod((7.5,0,12),0,OR,'ACCOUNTS','desk',22,14,15,(0,-pi/2,0))
box((-37,17,40.6),(17,14,1),CH,.3)
# travelling pod with gantry
for y in (-2,4): truss((-60,y,64),(60,y,64),2)
pod((0,-3,40),.12,BR,'TROPHIES','trophy',20,12,12)
for x in (-7,7):
    for y in (-5,2): cyl((x,y-1,58),.18,14,BLK,b=0)
box((0,0,64.5),(20,12,2),YE,.5)
# counter with tubes to the core
counter((43,-15,0),-1.05)
for k in range(3): tube([(45+k*1.6,-13-k*2.4,4),(45+k*1.6,-13-k*2.4,13+k),(27,-2-k,13+k),(16.5+k*.5,3,13+k),(14+k*1.0,6,26)],.85,4,R=4)
# contract table
with at((-15,-23,0)):
    cyl((0,0,1.6),7.4,3.2,CH,b=.5,v=48); cyl((0,0,3.4),8,.6,IV,b=.2,v=48); torus((0,0,3.7),7.3,.2,BE); cyl((0,0,3.75),7,.1,BES,b=0,v=48); cyl((0,0,8),6.6,8.4,mat('beam','3C8BFF',.4,0,.5,.1),b=0,r2=7.4,v=48)
    HB=mat('hb','7DBBFF',.4,0,1.6,.6); HB2=mat('hb2','65F5BE',.4,0,1.6,.6)
    box((0,0,6.2),(9.6,8,.3),HB,0); box((0,4,8),(9.6,.25,3.6),HB,0); box((-4.8,0,8),(.25,8,3.6),HB,0)
    for x in (-2.8,0,2.8):
        for y in (-1.4,1.8): box((x,y,7.2),(1.2,2.4,1.8),HB2,.05); 
    chicken((1.6,-3,6.4),.7,.75); text('SUPERMARKET',(0,-4.3,11.3),1.25,HOL); text('1 CHICKEN. LOOSE.',(0,-4.3,10),.72,ME)
avatar((-24,-27,0),1.9,OR,(.3,1.6)); avatar((-10.5,-34,0),pi*.85,BL,.9,skin=SK2); avatar((-4.6,-24,0),-1.7,GN,(1.5,.2))
desk((21,-26,0),-.25)
guide([(3,-60),(3,-30),(0,-16),(0,3)],1.2); 
for y in (-46,-34): arrow((3,y,.12),1.3)
arrow((0,-9,.12),1.3); guide([(8,-60),(8,-36),(33,-20)],.4,BES); arc(13,13.4,0,.08,0,360,BES,0,c=(-15,-23,0))
robot((9.5,-10,0),-.4,1.3,1.4); robot((-38,-14,0),.7,1.2); avatar((-3.5,-6,0),pi*.92,YE,.2,look=-.35); avatar((4,-1.5,0),pi,BL,(0,2.7),look=-.3,skin=SK2)
stairs((-36,-4,0),14,17,0,1.1,1.05); box((-36,14,18),(14,2,1),GR,.1)
holo((12,-14,14),7,4.8,['LIFT READY','TAKE 6'],-.3,HOM,ME); holo((-31,-22,13),6.6,4.6,['ROOMS MOVE','SO DO YOU'],.45)
drone((25,-20,27),.5,'NEW\nWALL?',1.4,.22); drone((-19,-14,36),-.4,None,1.3); drone((20,2,38),.3,None,1.2)
crate((35,-33,0),4,'ONE (1)\nSOFA',-.4); crate((40,-30,0),3,None,.2); plant((-32,-36,0),1.3); plant((29,-9,0),1.2); plant((-20,1,0),1.2)
for y in (-52,-24): [box((x,y,69),(16,3,.6),LW,.1) for x in (-40,0,40)]
area((0,-20,66),60,46000,(1,.94,.86),(0,0,0)); area((-14,-62,40),40,20000,(1,.92,.82),(0,14,22)); area((40,-40,50),24,9000,(.72,.86,1),(0,10,30)); area((0,-12,30),12,4500,(1,.94,.86),(0,6,16))
finish('E',(-10,-65,15),(1,12,26),18.6,'9DB6CC',.5,.12)
