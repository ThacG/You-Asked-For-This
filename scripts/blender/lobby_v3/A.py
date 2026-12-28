import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from kit3 import *
P1=c_('a1','4B4F8A',.35); P2=c_('a2','6A66AE',.35); P3=c_('a3','F0B95A',.4)
cyl((0,20,-1),200,1.9,c_('a0','3E3F74',.5),b=0,v=96)
for i,r in enumerate(range(12,120,9)):
    n=12+i*8
    for k in range(n): arc(r+.1,r+8.9,-.2,.05+.02*(k%2),360*k/n+.12*20/r,360*(k+1)/n-.12*20/r,P3 if i%4==3 else (P1,P2)[(k+i)%2],0,3,(0,20,0))
def pod(c1,c2,kind,glass=False,shut=False,seat=RED):
    Rr=8.8; lathe([(0,0),(6.4,0),(7.2,1.6),(5.6,2.6)],CH); torus((0,0,1.6),7.0,.3,YE)
    with at((0,0,9.8)):
        dome((0,0,0),Rr,c1,a0=-75,a1=0); dome((0,0,0),Rr,GLS if glass else c2,a0=0,a1=90); torus((0,0,0),Rr,.75,CRM); torus((0,0,.95),Rr-.05,.2,CH); torus((0,0,-.95),Rr-.05,.2,CH)
        for k in range(12): a=k*pi/6+.26; cyl((9.45*math.cos(a),9.45*math.sin(a),0),.4,.5,GOLD,(0,pi/2,a))
        if glass:
            cyl((0,0,.3),8.2,.4,CRM); [crew(p,0,(2.7,2.8),s=.85) for p in ((-3.2,-1,.4),(3.2,-1,.4))]
            for a in (0,pi/2): torus((0,0,0),Rr,.2,CRM,(pi/2,0,a))
        door((0,-7.0,-8.4),6.8,8.4,3.2,seat=seat,shut=shut,rim=RE if shut else ME,fr=NAVY)
        ex=[(s*3.6,-7.55,3.1) for s in (-1,1)]
        if kind=='chick':
            for s in (-1,1): eye((s*3,-7.6,3.7),1.7,(-s*.4,-.1),c2); plate([(0,0),(s*5,3.4),(s*7,2),(s*6.2,.4),(s*6.4,-1.2),(s*4.6,-1.6),(0,-3.2)],1.2,WH,(s*8.4,0,1),(0,0,0),.4)
            cone((0,-8.0,2.6),1.3,2.6,ORG,X90); [ball((0,-2+k*2.4,9.3-abs(k-1)*.4),(.9,1.6,2.1),RED) for k in range(3)]; [box((0,9+k,1+k*1.4),(3-k*.6,4,1),WH,.4,(.7,0,0)) for k in range(3)]
        if kind=='dino':
            for k in range(7): a=-.75+k*.42; plate([(-1.7,0),(1.7,0),(0,3.4)],.8,ORG,(0,8.7*math.sin(a),8.7*math.cos(a)),(-a,0,pi/2) if 0 else (-a,0,0),.15)
            for s in (-1,1): eye((s*3.6,-7.0,5.0),1.9,(-s*.3,-.2),c2); ball((s*1.5,-8.7,2.4),(.35,.25,.45),BLK); horn([(s*8.4,-2,0),(s*11,-4.4,.6),(s*11,-7,-1)],1,.6,c1); [cone((s*11+(k-1)*.5,-7.2,-1.2),.24,1,CRM,(pi*.8,0,0)) for k in range(3)]
            for k in range(8): cone((-3.6+k*1.03,-8.75+abs(k-3.5)*.12,1.75),.45,1.2,WH,(pi,0,0))
            horn([(0,8,-3),(0,14,-5),(4,18,-4),(8,18,-1)],2.8,.4,c1); [ball((8.4*math.cos(a)*.8,8.4*math.sin(a)*.8,6),(1.3,1.3,.8),LIME) for a in (-.4,.6,2.6,3.6)]
        if kind=='shark':
            plate([(-4,0),(4,0),(3.4,5.6),(1.6,6.4)],1,c2,(0,0,8),(0,0,pi/2),.3); [plate([(0,0),(s*6,-3),(s*5,-4.4),(0,-3)],1,c2,(s*8,0,0),b=.3) for s in (-1,1)]; plate([(0,0),(-5,6),(-6.6,5.6),(-4.6,0),(-6.6,-5.6),(-5,-6)],.9,c2,(0,9,1),(0,0,-pi/2),.3)
            for s in (-1,1): eye((s*3.6,-7.4,4.4),1.5,(-s*.5,-.2),c2)
            for k in range(9): cone((-4+k,-8.6+abs(k-4)*.15,2.1),.5,1.4,WH,(pi,0,0))
        if kind=='prop':
            dome((0,0,4.6),7.7,RED,scale=(1,1,.68)); torus((0,0,4.8),7.7,.5,YE); plate([(-6,0),(6,0),(4,4),(-4,4)],.6,YE,(0,-8.2,4.8),(1.4,0,0),.2)
            for k in range(6): a=k*pi/3; horn([(7.6*math.cos(a),7.6*math.sin(a),5),(5.4*math.cos(a),5.4*math.sin(a),8.2),(0,0,9.8)],.3,.2,YE)
            cyl((0,0,11),.4,3,STL); [ball((s*4.4,0,12.6),(4.4,1.1,.25),(BL,YE)[s>0],(.25*s,0,0)) for s in (-1,1)]; ball((0,0,12.7),(.9,.9,.8),RED)
            for s in (-1,1): eye((s*3,-8.1,2.7),1.6,(s*.3,.4),None)
        if kind=='crown':
            torus((0,0,6),6.6,.8,GOLD)
            for k in range(8): a=2*pi*k/8+.2; x,y=6.6*math.cos(a),6.6*math.sin(a); cone((x,y,6.4),1.5,4.6,ORG,r2=.2); lathe([(1.12,0),(.8,1.1)],CRM,(x,y,7.7)); box((x,y,6.4),(3,3,.4),ORG,.1,(0,0,a))
            for s in (-1,1): eye((s*3,-7.7,3.5),1.7,(0,-.4),c2)
            horn([(-2.6,-8.9,1.6),(0,-9.5,2.4),(2.6,-8.9,1.6)],.5,.3,BLK); [ball((s*3.4,-8.9,1.5),(.7,.4,.5),BLK) for s in (-1,1)]
put((-39,-20,0),.42,1,lambda:pod(YE,WH,'chick',seat=RED),2,1,11,26.5); put((38,-21,0),-.42,5,lambda:pod(TEAL,LIME,'dino',seat=ORG),0,0,10.5,27)
put((-27,22,0),.2,2,lambda:pod(PNK,CRM,'prop',True,seat=TEAL),4,1,10.5,32); put((27,22,0),-.25,4,lambda:pod(PUR,PNK,'crown',shut=True),6,2,10.5,30)
# launch tube + flying shark
with at((-56,44,0)): pad(3,11,ring=CYE); lathe([(9,0),(9,16),(10.4,17),(10.4,19),(8,19),(8,0)],RED,(0,0,1)); [torus((0,0,z),9.3,.45,YE) for z in (4,9,14)]; torus((0,0,19.6),9.6,.5,CYE); point((0,0,23),15000,(1,.7,.4),4)
smoke((-56,44,18),26,11,2.6,5); [smoke((-55+k*1.0,44,24+k*4),6,3.4,1.6,3) for k in range(7)]
with at((-45,44,58),rot=(.1,.35,.3)): pod(BL,NAVY,'shark',shut=True); nozzle((0,0,0),4,fire=16)
sign((-66,40,50),6,3,1.35)
for k in range(230): a=R.uniform(0,6.28); d=R.uniform(3,24); box((-50+d*math.cos(a),42+R.uniform(-14,8),42+d*math.sin(a)*1.0),(.9,.12,.6),(PKE,CYE,BULB,ME,RE,BES)[k%6],0,(R.random()*3,R.random()*3,R.random()*3))
# giant machine
with at((4,76,0)):
    lathe([(0,0),(27,0),(27,3),(24,5),(22,20),(23,25),(0,25)],RED,n=8,rot=(0,0,pi/8)); lathe([(27.5,2),(27.5,4)],YE,n=8,rot=(0,0,pi/8)); torus((0,0,26),24,1.6,GOLD); torus((0,0,28),23.4,.6,ME)
    lathe([(22.5,0),(24.6,7),(25.4,15),(24.4,24),(20.5,33),(13,39)],GLS,(0,0,27)); torus((0,0,66),13,1.4,GOLD); lathe([(15,0),(12,5),(5,8),(0,9)],RED,(0,0,66)); ball((0,0,77),(3.2,3.2,3.2),BULB)
    for k in range(8): a=k*pi/4+.39; horn([(23*math.cos(a),23*math.sin(a),27),(27*math.cos(a),27*math.sin(a),42),(24*math.cos(a),24*math.sin(a),56),(13*math.cos(a),13*math.sin(a),66)],.6,.6,GOLD)
    q=random.Random(5); C=[RED,TEAL,PUR,BL,ORG,LIME,PNK,YE]; B=[]
    for _ in range(4000):
        a=q.uniform(0,6.28); d=17.5*math.sqrt(q.random()); p=Vector((d*math.cos(a),d*math.sin(a),32+q.uniform(0,25)))
        if p.y<6 and all((p-o).length>7 for o in B): B.append(p)
    for i,p in enumerate(B):
        with at(tuple(p),rot=(q.uniform(-.8,.8),q.uniform(-.8,.8),0)): dome((0,0,0),3.9,C[i%8],a0=-90,a1=0); dome((0,0,0),3.9,CRM if i%3 else C[(i+3)%8]); torus((0,0,0),3.9,.3,CH)
    point((0,-14,60),30000,(1,.9,.75),5)
    box((0,-24,16.6),(30,2,7),NAVY,.8); text('TAKE A JOB',(0,-25.2,16.6),4.6,BULB); [ball((-15+k*30/15,-25.1,20.1),(.45,.4,.45),BULB) for k in range(16)]; [ball((-15+k*30/15,-25.1,13.1),(.45,.4,.45),BULB) for k in range(16)]
    with at((-13,-24,7.4)): cyl((0,0,0),4,1.4,STL,X90,.3); box((0,-1.2,0),(7.4,1.6,2),GOLD,.5,(0,.5,0)); ball((-3.4,-2.4,1.9),(1.2,1.2,1.2),RED)
    robot((-19,-27,0),2.4,1.5,1.2)
    with at((0,-23,0)): door((0,0,.5),10,10,3,shut=False,seat=YE); text('PLEASE STAND CLEAR-ISH',(0,-4.2,11.6),1.0,WH)
    # spiral chute
    pts=[]; n=44
    for k in range(n): t=k/(n-1); a=.95-t*1.95; r=27+t*8; pts.append((r*math.cos(a),r*math.sin(a),50-t*45))
    horn(pts,2.8,2.8,YE); [ball((pts[k][0],pts[k][1],pts[k][2]+4.6),(3.3,3.3,3.3),C[k%8]) for k in (12,17,22,27,32,37)]
# town
W=[RED,TEAL,PUR,ORG,BL,PNK];
for i,(x,y,w,h) in enumerate(((-92,46,20,46),(-78,74,18,58),(-58,96,20,44),(-38,108,18,62),(94,40,20,50),(80,70,18,42),(62,94,20,64),(42,108,18,48),(-100,14,18,38),(100,8,18,40))):
    rz=math.atan2(-x,y+90)*.8*-1
    with at((x,y,0),-math.atan2(x,y+82)):
        box((0,0,h/2),(w,14,h),W[i%6],.8); box((0,-.4,h*.0+9.4),(w+1.6,15,1.2),CRM,.3); [cone((0,0,h),w*.72,h*.32,W[(i+2)%6],(0,0,pi/4),n=4),box((0,0,h+1),(w+2,16,2),CRM,.4)][0]
        for z in range(13,int(h)-4,8):
            for k in (-1,0,1): box((k*w*.29,-7.1,z+2),(w*.2,.5,5),WIN if R.random()<.6 else NAVY,.1); box((k*w*.29,-7.6,z-.8),(w*.25,1.2,.6),CRM,.1)
        n=8
        for k in range(n): box((-w/2+w*(k+.5)/n,-9,8),(w/n,5,.4),(W[(i+1)%6],CRM)[k%2],.05,(.45,0,0))
        box((0,-7.1,3.6),(w*.8,.5,6),INT,.1)
stall((-64,-14,0),1.1,'HAT SHOP',PUR,CRM,1,13); stall((63,-14,0),-1.1,'NOODLES',RED,CRM,0,13)
for p,q in (((-70,0,38),(-24,50,46)),((70,0,38),(32,50,46)),((-60,-30,52),(0,-24,47)),((0,-24,47),(60,-30,52)),((-92,40,44),(-30,60,52)),((92,40,44),(36,60,52))): bulbs(p,q,5,16)
console((-22.5,-33,0),.35,4,1.05); crew((-21.2,-38.5,0),pi+.25,(1.5,.2),shirt=RED,hat=True); crew((-27,-37,0),2.6,(2.8,2.8),shirt=TEAL); crew((-31,-35,0),2.9,(.6,-.6),shirt=PNK); console((21.5,-34,0),-.35,6,.95)
crew((9,-44,0),pi-.7,(2.9,.2),shirt=PUR); crew((13.4,-46,0),pi-.4,(.3,1.6),shirt=ORG,hat=False); crew((2,-22,0),pi,(2.8,2.8),shirt=BL); crew((-5,-17,0),2.4,(2.9,.1),shirt=YE); crew((7,-12,0),pi-.1,(.1,2.8),shirt=RED); crew((-9,0,0),2.9,(2.7,2.9)); crew((10,8,0),3.4,(2.8,.2)); crew((0,24,0),3.1,(2.7,.2)); crew((-4,30,0),3,(.2,2.7)); crew((-44,-6,0),4,(.8,-.8)); crew((45,-4,0),2,(.8,-.8)); chicken((3,-37,0),1.2,.95); robot((14,-24,0),.4,1.1,.9); drone((14,-8,27),-.4,'EGG?',.95,.15); plant((-12,-52,0),1);
guide([(0,-78),(0,-14)],1.0,MES); [arrow((0,y,.12),1.5) for y in (-62,-50,-28)]; guide([(0,-40),(-19,-40),(-28,-34)],.7); guide([(0,-40),(19,-40),(27,-35)],.7)
stars(170); ball((190,430,230),(34,34,34),mat('starmoon','FFE2A0',1,0,.95)); [cloud((x,380,z),s,m=mat('cloudn%d'%x,'8E78D8',1,0,.18)) for x,z,s in ((-240,60,10),(-90,110,9),(120,120,10),(270,60,11))]
key(1.6,(.6,.6,1),(48,0,-45)); area((0,-70,50),50,20000,(1,.85,.7),(0,0,8)); area((0,40,70),50,26000,(1,.72,.5),(0,10,0)); point((-50,0,30),12000,(1,.6,.75),6); point((50,0,30),12000,(1,.7,.4),6)
finish3('A',(0,-84,25),(0,6,23.5),21.3,[(0,'FF8FA0'),(.12,'C45FB8'),(.3,'5E3FA8'),(.6,'25246E'),(.9,'141848')],.65,.15,('7A5FC0',90,460,.45))
