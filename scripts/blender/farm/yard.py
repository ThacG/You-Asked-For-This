"""Loaded by models.py with the same timber, roofing and hardware tools."""
def house(home):
    tiles=["tironL:slate"]*7+["tslateD:slate"]
    peak=29.27 if home else 25.55
    half=20.72 if home else 20.68
    light='g_warm'  # its own Neon part, so that the windows are lit in the evening
    for side in range(4):
        with wall(side,38,38):
            for x,w,z,h in ([(-11,16,0,17),(11,16,0,17),(0,6,8.5,8.5)] if side==0 else [(0,38,0,17)]):
                block(x,.5,z+h/2,w,1,h,'twoodD:planks')
                for j in range(round(h/1.33)):
                    dh=h/round(h/1.33)
                    block(x,-.08,z+(j+.5)*dh,w,.17,dh-.036,pick([C,'tplaster:paintwood','tstoneL:paintwood'] if home else reds))
                if not z:
                    for i in range(round(w/4)):
                        step=w/round(w/4)
                        block(x-w/2+(i+.5)*step,-.15,.86,step-.05,.66,1.72,pick(S),.12 if side==0 else 0)
            for s in (-1,1):
                block(s*18.6,-.17,9.3,.86,.62,15.5,C)
                x=s*10.6
                with at((x,-.17,0)):
                    sash(0,7.2,4.7,6.4,light if home or side==0 else K,False)
                    if home:
                        for sign in (-1,1): block(sign*3.49,-.26,7.2,1.72,.32,6.6,'tgreen:paintwood')
            if side%2==int(home):
                plate([(-19,17),(19,17),(0,peak-.43)],1,C if home else R,(0,1,0),(90,0,0),0)
                with at((0,.055,0)): sash(0,19.85,3.5,3.45,light)
    block(0,0,17.53,38,38,1.06,'twoodD:planks')
    block(0,0,-.05,36,36,.1,'twoodL:planks')
    # Keep the entry flush. The stair treads descend outside the threshold.
    for i in range(3):
        block(0,-19.52-i*(.9 if home else .62),-.14-i*.069,8.8,1 if home else .76,.28,W,.045)
    for s in (-1,1):
        block(s*3.39,-19.29,4.28,.78,.69,8.56,C,.06)
        block(s*11.18,-20.32,.37,13.4,2.4,.74,W,.08)
        for x in ([7,17] if home else [17]):
            block(s*x,-21.19,5.84,.72,.74,10.6,C if home else W,.065)
            bar((s*x,-21.19,8.25),(s*(x-2.28),-21.19,10.9),.48,W)
        block(s*4.6,-20.18,11.27,.24,.27,1.33,M)
        for z,r,h,m in [(9.88,.15,2.4,M),(8.93,.55,1.18,light),(9.61,.83,.3,M),(8.3,.61,.18,M)]:
            cyl((s*4.6,-20.18,z),r,h,m,n=8,b=0)
    block(0,-19.22,8.96,7.8,.91,.92,C,.08)
    block(0,-21.12,11.09,36,.89,.68,W,.07)
    for i in range(20):
        x=(i-9.5)*1.85
        m=pick(tiles) if home else ('tbin:cloth' if i%2 else 'tcream:cloth')
        block(x,-20.26 if home else -20.09,12.14,1.85,3.56 if home else 3.22,.34,m,0,(25,0,0))
        if not home: block(x,-21.52,11.03,1.85,.32,1.15,m,.035)
    with at((0,.51 if home else 0,0),rot=(0,0,90 if home else 0)):
        pitch([(0,peak),(19.69 if home else half,17.4)],44 if home else 38.84,7,[4],tiles=tiles)
    if home:
        for s in (-1,1):
            for i in range(8):
                block(s*(7.7+i*1.21),-21.29,2.33,.32,.42,3.27,C)
            block(s*12,-21.29,4.04,10,.64,.45,C,.06)
            for i in range(10):
                ico((s*u(14.3,20.23),u(-20.73,-19.47),u(1.72,2.21)),(1.83,1.22,1.78),pick(['tleaf:foliage','tleafD:foliage']),1,.2,seed=i)
        block(19.82,-10,14,3.18,3.42,28,STONED)
        for j in range(15):
            for x,y in [(20.64,-11.77),(21.15,-10),(20.64,-8.23)]:
                ico((x,y,.94+j*1.84),(1.16,1.27,1.18),pick(S),1,.14,seed=j)
        block(20,-10,28.48,4,4.56,1.04,STONED,.14)
        with at((-3,-13.43,0)):
            block(0,0,19.71,21,13,5.1,C)
            plate([(-10.5,22),(10.5,22),(0,29.31)],13,C,(0,6.5,0),(90,0,0),0)
            pitch([(0,29.24),(11.4,21.85)],15,4,[3],tiles=tiles)
            with at((0,-6.5,0)):
                sash(0,20.96,5.4,6,light)
                for s in (-1,1):
                    block(s*4.14,-.21,20.96,2.31,.39,6.34,'tgreen:paintwood')
                    for j in range(6): block(s*4.14,-.43,18.55+j*.96,2.26,.16,.24,'tbin:paintwood')

def coop():
    for s in (-1,1):
        for t in (-1,1):
            block(4*s,t*2.6,1,.66,.7,2,O,.08)
            block(4*s,t*2.6,.27,1.22,1.2,.54,STONE,.09)
            bar((4*s,t*2.6,.68),(3*s,t*2.6,1.98),.36,W)
        block(4.63*s,0,4.02,.45,6,4.35,R)
        with at((4.86*s,0,0),(0,0,90*s)):
            sash(0,4,4.3,2.83,'g_warm')
            for j in range(7): block(-1.8+j*.6,-.35,4,.085,.15,2.8,IRON)
        block(s*3.12,-2.83,4,3.42,.45,4.2,R)
        for j in range(4): block(s*(1.93+j*.81),-3.11,4,.78,.21,4.13,pick(reds))
        block(s*1.55,-3.29,3.64,.35,.4,3.64,C,.04)
        block(s*3,-3.4,3.46,2.51,.31,3.05,O,.06)
        for z in (2.6,4.3): block(s*2.19,-3.6,z,1.36,.15,.24,IRON)
    block(0,0,1.86,9.65,6,.48,W,.06)
    block(0,2.85,4,9.48,.45,4.5,R)
    block(0,-2.97,5.67,3.3,.55,1,R)
    block(0,-3.24,5.35,3.52,.55,.39,C)
    for y in (-2.65,3):
        plate([(-4.85,6),(4.85,6),(0,8.96)],.43,R,(0,y,0),(90,0,0),0)
    pitch([(0,9),(5.27,5.83)],7,5,[3])
    with at((0,-4.82,1.04),(29,0,0)):
        block(0,0,0,2.8,4.3,.22,W)
        for j in range(5): block(0,j*.79-1.55,.16,2.6,.21,.18,O)
    block(0,0,2.25,4,5,.43,Y,.18)
    for i in range(9):
        block(i-4,3.11,4.1,.965,.19,4,pick(reds))
    with at((0,3.22,0),(0,0,180)): sash(0,4.3,2.4,2,'g_warm')
    for s in (-1,1):
        block(s*1.3,-3.17,6.81,.23,.3,1.13,C)
        block(0,-3.17,6.81+s*.6,2.81,.3,.19,C)
    block(0,-3.12,6.81,2.48,.25,1.11,K)
    for j in range(5): block(j*.44-.88,-3.26,6.8,.095,.12,1.1,W)

def silo():
    steel=['silo:metal','silo:metal','siloL:metal','siloD:metal']
    seam='siloband:metal'
    lathe([(0,2),(8.55,2),(8.55,38.6),(8.2,40.6),(7.3,42.34),(5.8,44.18),(3.6,45.45),(1.5,46.1),(0,46.12)],['silo:metal']+['siloL:metal']*7,n=24)
    cyl((0,0,1),9.05,2,STONE,b=.2,n=24)
    levels=[2.2,9.5,16.8,24.1,31.4,38.6]
    def arc(a,b,z0,z1,r,m):
        loft([[(q*cos(t),q*sin(t),z) for q,z in [(8.45,z0),(r,z0),(r,z1),(8.45,z1)]] for t in np.linspace(a,b,3)],m,40)
    for k,(low,high) in enumerate(zip(levels,levels[1:])):
        for i in range(12):
            a=(i+k*.5)*pi/6
            arc(a+.008,a+pi/6-.008,low,high,8.68+(i%2)*.04,pick(steel))
            for z in (low+1.8,high-1.8):
                block(8.82*cos(a),8.82*sin(a),z,.3,.3,.3,seam,0,(0,0,degrees(a)))
        # rust that has run down from the band above
        for i in range(9):
            a=i*2*pi/9+k*.71+u(-.2,.2)
            w,long=u(.35,1.1),u(1.6,5.6)
            with at((8.74*cos(a),8.74*sin(a),high-.2),(0,0,degrees(a))):
                loft([[(0,-w/2,0),(.06,-w/2,0),(.06,w/2,0),(0,w/2,0)],
                      [(0,-w*.36,-long),(.05,-w*.36,-long),(.05,w*.1,-long),(0,w*.1,-long)]],pick(['trust:rust','trust:rust','tbrick:rust']),30)
    for z in levels:
        lathe([(8.6,z-.34),(9.0,z-.24),(9.0,z+.24),(8.6,z+.34),(8.6,z-.34)],seam,n=24)
        for i in range(24):
            a=(i+.5)*pi/12
            block(9.04*cos(a),9.04*sin(a),z,.24,.3,.3,'siloL:metal' if i%3 else 'trust:rust',0,(0,0,degrees(a)))
    for i in range(10):
        with at(rot=(0,0,i*36+9)):
            sweep([(8.6,0,38.9),(8.3,0,40.7),(7.4,0,42.45),(5.9,0,44.3),(3.7,0,45.6),(1.4,0,46.25)],.2,seam,4)
    cyl((0,0,46.52),1.6,1.23,IRON,b=.1,n=12)
    cyl((0,0,47.42),2.25,.87,IRONL,b=.18,n=12,r2=1.3)
    with at(rot=(0,0,42)):
        for s in (-1,1):
            sweep([(s*1.6,-9.55,.1),(s*1.6,-9.55,39),(s*1.6,-9.55,43.4),(s*1.6,-9.1,44.8),(s*1.6,-8,45.2),(s*1.6,-7,44.5),(s*1.6,-6.3,43)],.33,IRON,6)
            for z in (9.5,24.1,38.6): block(s*1.6,-9.05,z,.4,1.1,.45,IRON)
        for i in range(17): block(0,-9.55,1.6+i*2.5,3.1,.34,.3,IRONL)
    for i in range(14):
        a=i*2*pi/14+u(-.1,.1)
        x,y=8.95*cos(a),8.95*sin(a)
        for j in range(3):
            sweep([(x+u(-.5,.5),y+u(-.5,.5),.02),(x+u(-.8,.8),y+u(-.8,.8),u(.8,2))],[.16,.02],pick(LEAF),3)

def trailer():
    for i in range(9): block(i-4,1,2.97,.989,12,.46,pick(wood),.055)
    for s in (-1,1):
        block(s*2.71,1,2.48,.68,11.9,.62,D)
        bar((s*2.9,-3.2,2.57),(0,-6.64,2),.51,O)
        for j in range(3):
            block(s*4.21,1,3.64+.91*j,.45,11.98,.89,pick(wood),.05)
            block(0,1+s*5.74,3.64+.91*j,8,.47,.89,pick(wood),.05)
        for y in (-4.61,1,6.57):
            block(s*4.42,y,4.47,.32,.5,3.05,M,.05)
            for z in (3.55,5.47): ico((s*4.57,y,z),.129,IRONL,1)
        with at((s*3.78,2.36,1.62),(0,90*s,0)):
            lathe([(0,-.71),(1.45,-.71),(1.63,-.55),(1.63,.54),(1.43,.73),(.89,.73),(.79,.52),(.44,.52),(.3,.82),(0,.82)],[B]*5+[M,R,M,M],n=14)
            for j in range(12):
                with at(rot=(0,0,j*30)): block(1.6,0,0,.14,.33,1.23,'tcorn:rubber',0,(14,0,0))
        for y in (-4.88,6.88):
            block(s*3.5,y,4.48,.51,.36,2.96,IRONL,.04)
            for z in (3.6,4.5,5.4): ico((s*3.5,y+(.19 if y>0 else -.19),z),.146,M,1)
    cyl((0,2.36,1.62),.32,7,IRON,(0,90,0),0,8)
    torus((0,-6.69,2),.41,.16,M,n=10,k=4)
    cyl((0,-6.26,1.01),.17,2.05,IRON,b=0,n=6)

models.update(FarmHouse=lambda:house(True),ChickenCoop=coop,GrainSilo=silo,FarmTrailer=trailer)

def tower(mill):
    high=22 if mill else 11
    radius=5.59 if mill else 4.51
    def leg(t):return radius*(1-(.59 if mill else .25)*t)
    for i in range(4):
        with at(rot=(0,0,i*90)):
            block(radius,radius,.69,1.8,1.8,1.38,STONE,.15)
            bar((radius,radius,1),(leg(1),leg(1),high),1.06,W)
            for t in ([.12,.55,1] if mill else [1]):
                r=leg(t)
                block(0,-r,high*t,r*2+1.41,1.24,.92,O,.08)
                for s in (-1,1):ico((s*r,-r-.61,high*t),.237,IRON,1)
            for low,top in ([(.12,.55),(.55,1)] if mill else [(.075,1)]):
                for s in (-1,1):
                    bar((s*leg(low),-leg(low),high*low),(-s*leg(top),-leg(top),high*top),.61,O)
    if mill:
        for i in range(4):
            with at(rot=(0,0,i*90)):
                bar((0,0,28.5),(2.46,2.46,22.4),.39,O)
        block(0,0,22.41,6,6,.66,D,.1)
        cyl((0,0,26),.97,7.8,IRONL,b=.15,n=12)
        cyl((0,-1.3,29.5),.68,8.76,M,(90,0,0),.07,12)
        bar((0,0,29.5),(5.72,5.81,29.5),.46,IRON)
        with at((0,0,29.5),(0,0,45)):
            plate([(4,-.68),(8.7,-2.05),(8.7,2.05),(4,.68)],.22,M,(0,.11,0),(90,0,0),.08,1)
            for s in (-1,1):bar((4,0,s*.68),(8.7,0,s*2.05),.17,IRONL)
    else:
        block(0,0,11.46,11,11,.84,W,.12)
        cyl((0,0,16.48),5,9.32,O,b=0,n=20)
        for i in range(20):
            with at(rot=(0,0,i*18)):
                block(5,0,16.52,.34,1.59,9.19,pick(wood))
        for z in (12.6,17.5,20.74):
            cyl((0,0,z),5.39,.46,IRONL,b=0,n=20)
            for i in range(12):
                with at(rot=(0,0,i*30)):ico((5.37,0,z),.16,M,1)
        lathe([(0,21),(5.64,21),(5.58,21.35),(.62,23.63),(0,23.63)],M,n=20)
        cyl((0,0,23.69),.75,.56,IRON,b=0,n=10)
        for i in range(8):
            with at(rot=(0,0,i*45)):bar((.35,0,23.79),(5.6,0,21.33),.12,IRONL)
        sweep([(4.8,-1,16),(6,-1,16),(6.51,-1,15.5),(6.51,-1,9.84)],.32,M,8)
        for z in (10,14.7):cyl((6.51,-1,z),.47,.42,IRON,b=0,n=8)

def fan():
    for j in range(16):
        with at(rot=(0,22.5*j,0)):
            bar((0,0,0),(0,0,6.34),.145,M)
            plate([(-.31,2.14),(.38,2.14),(.96,6.38),(-.84,6.38)],.146,
                  'tvanD:metal' if j%3 else CHROME,(0,.11,0),(90,0,12),.04,1)
            block(0,0,6.26,1.86,.54,.16,M,0,(0,0,12))
    for r in (2.26,5.15):
        lathe([(r+.095,0),(r,.095),(r-.095,0),(r,-.095),(r+.095,0)],M,(0,.09,0),(90,0,0),n=32)
    cyl((0,0,0),.75,1.24,IRONL,(90,0,0),.12,16)
    cyl((0,-.7,0),.41,.34,M,(90,0,0),.06,12)

def well():
    for j in range(3):
        for i in range(11):
            with at(rot=(0,0,(i+j*.5)*360/11)):
                block(3.42,0,.617+j*1.22,1.34,2.16,1.24,pick(S),.17)
    for s in (-1,1):
        block(3.39*s,0,6.13,.85,1,5.68,O,.08)
        bar((3.39*s,0,7.5),(3.39*s,1.95,8.66),.45,W)
        bar((3.39*s,0,7.5),(3.39*s,-1.95,8.66),.45,W)
    cyl((0,0,6.97),.41,8.81,W,(0,90,0),.07,10)
    for j in range(5):cyl((j*.24-.48,0,6.97),.56,.22,H,(0,90,0),0,8)
    bar((0,-.41,7),(0,-.41,5),.115,O)
    cyl((0,-.41,4.4),.75,1.35,W,b=0,n=10,r2=1)
    for z in (3.9,4.93):cyl((0,-.41,z),1,.14,IRON,b=0,n=10)
    cyl((0,-.41,5.086),.83,.059,D,b=0,n=10)
    sweep([(-.94,-.41,5),(-.61,-.41,5.68),(0,-.41,5.88),(.61,-.41,5.68),(.94,-.41,5)],.082,IRON,5)
    for j in range(8):
        with at(rot=(0,0,j*45)):ico((3.96,0,.38),(.57,.66,.43),'tleafD:moss',1)
    with at(rot=(0,0,90)):pitch([(0,11),(3.34,8.36)],9.5,5,[3],W)

def straw(a,b,w,m):
    """One stalk: four faces, thick at a and pointed at b."""
    import bmesh
    a,b=Vector(a),Vector(b)
    d=(b-a).normalized()
    s=d.orthogonal().normalized()
    t=d.cross(s)
    bm=bmesh.new()
    v=[bm.verts.new(p) for p in (a+s*w,a-s*w*.5+t*w*.87,a-s*w*.5-t*w*.87,b)]
    for f in ((0,2,1),(0,1,3),(1,2,3),(2,0,3)): bm.faces.new([v[i] for i in f])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    kit.emit(bm,m,20)

def bale():
    """Lying on its side: rings of packed straw on the ends, two twines, loose stalks everywhere."""
    light=['straw:hay','strawL:straw','straw:hay','strawD:hay','strawL:straw','strawD:hay']
    with at((0,0,4.05),(90,0,-31)):
        rings=[(0,-3.82),(.55,-3.68),(1.1,-3.86),(1.65,-3.68),(2.2,-3.86),(2.75,-3.68),(3.3,-3.86),(3.75,-3.66)]
        lathe(rings+[(4.05,-3.15),(4.05,3.15)]+[(r,-z) for r,z in rings[::-1]],
              ['strawD:hay','straw:hay','strawD:hay','straw:hay','strawD:hay','straw:hay','strawD:hay','straw:hay','straw:hay','straw:hay','straw:hay','straw:hay','strawD:hay','straw:hay','strawD:hay','straw:hay','strawD:hay'],n=14)
        for s in (-1,1): torus((0,0,s*1.55),4.14,.17,'twine:straw',n=14,k=4)
        # stalks round the roll, crossing each other
        for i in range(92):
            a=i*2.39996
            z=u(-3.5,3.5)
            turn=u(.22,.34)*(1 if i%3 else -1)
            r=4.12
            straw((r*cos(a),r*sin(a),z),((r+u(.1,.45))*cos(a+turn),(r+u(.1,.45))*sin(a+turn),z+u(-1.3,1.3)),.17,pick(light))
        for s in (-1,1):
            for i in range(22):
                a=i*2.39996
                r=u(.8,3.5)
                turn=u(1.1,2)/max(r,1.4)
                straw((r*cos(a),r*sin(a),s*3.93),(r*cos(a+turn),r*sin(a+turn),s*u(3.98,4.22)),.15,pick(light))
            for i in range(14):
                a=i*2*pi/14+u(-.15,.15)
                straw((3.95*cos(a),3.95*sin(a),s*3.3),(4.35*cos(a+.15),4.35*sin(a+.15),s*u(3.7,4.3)),.12,pick(light))
    for p,*_ in kit.TRIS:                      # stalks that reach under the floor are pressed flat on it
        for v in p: v.z=max(v.z,0)
    # what has fallen off, flat on the ground
    for i in range(30):
        a=i*2.39996
        x,y=3.9*cos(a)*u(.7,1.1),3.4*sin(a)*u(.7,1.15)
        t=u(0,2*pi)
        straw((x,y,.1),(x+1.3*cos(t),y+1.3*sin(t),u(.06,.4)),.13,pick(light))

def fence(lamp):
    for s in (-1,1):
        block(s*4.89,0,2.5,1.05,1.15,5,O,.15)
        for z in (1.39,3.37):
            ico((s*4.89,-.56,z),.19,IRONL,1)
    for j,z in enumerate((1.42,3.34)):
        loft([[(x,y,z+dz+k) for y,k in [(0,-.39),(.49,-.39),(.49,.39),(0,.39)]] for x,dz in
              [(-6.9,.05),(-3.7,.12),(1,-.13),(6.9,.07)]],wood[j])
    if lamp:
        sweep([(5.2,0,4),(5.49,0,4.78),(5.9,0,5),(6.29,0,4.89),(6.29,0,4.61)],.101,M,5)
        lathe([(0,3.29),(.56,3.29),(.57,3.49),(.47,3.53),(.49,4.3),(.61,4.3),(.29,4.63),(0,4.63)],
              [IRON,M,M,'g_warm',M,IRON,IRON],(6.29,0,0),n=8)
        for s in (-1,1):block(6.29+s*.39,-.29,3.91,.091,.12,.91,M)
    else:
        for s in (-1,1): block(s*4.89,0,4.64,1.09,1.24,.21,M)
    for s in (-1,1):
        for i in range(11):
            sweep([(4.85*s,-.49,.01),(4.85*s+u(-1,1),-.86,u(.46,1))],[.15,.019],pick(LEAF),3)

models.update(WindMill=lambda:tower(True),Fan=fan,WaterTank=lambda:tower(False),StoneWell=well,
              BigHayBale=bale,RailFence=lambda:fence(False),RailFenceLantern=lambda:fence(True),CornStubble=lambda:corn(True))

def apple():
    """A stout old trunk that forks low, a wide crown out of real leaves, and apples that hang where one can see them."""
    import bmesh, sculpt as S
    bark='tbark:oldbark'
    J=S.join
    parts=[S.rod((0,0,-.2),(.2,0,3.2),1.75,1.25),S.rod((.2,0,3.2),(0,.1,5.4),1.25,1.35)]
    for i in range(7):
        a=i*2*pi/7+.2*(i%2)
        parts.append(S.path([(cos(a)*.9,sin(a)*.9,1.5),(cos(a)*2,sin(a)*2,.55),(cos(a)*3.5,sin(a)*3.5,.02)],[.72,.55,.2]))
    ends=[]
    for i in range(6):
        a=i*pi/3+.25
        r=5.2+.8*(i%2)
        mid=(cos(a)*2.4,sin(a)*2.4,7.2+.5*(i%3))
        end=(cos(a)*r,sin(a)*r,9.3+.8*(i%2))
        parts.append(S.path([(cos(a)*.4,sin(a)*.4,4.7),mid,end],[.9,.62,.34]))
        ends.append(end)
    parts.append(S.path([(0,0,5),(.3,.2,8),(0,0,11)],[1,.7,.4]))
    S.sculpt(J(*parts,k=.5),(-7,-7,0),(7,7,11.5),bark,1500,110)
    lumps=[(Vector((x*1.08,y*1.08,z+.9)),Vector((3.3,3.3,2.2))) for x,y,z in ends]+[(Vector((0,0,12.6)),Vector((4.7,4.7,2.7))),(Vector((2.2,1.4,11.4)),Vector((4,4,2.4))),(Vector((-2.4,-1.2,11.2)),Vector((4,4,2.4)))]
    for i,(c,r) in enumerate(lumps): ico(tuple(c),tuple(r*.86),'tleafD:foliage',1,.18,seed=i)
    def inside(p,but):
        return any(k!=but and sum(((p[j]-c[j])/(r[j]*.9))**2 for j in range(3))<1 for k,(c,r) in enumerate(lumps))
    sets={}
    for k,(c,r) in enumerate(lumps):
        n=46
        for i in range(n):
            z=1-2*(i+.5)/n
            a=i*2.39996+k
            way=Vector((cos(a)*(1-z*z)**.5,sin(a)*(1-z*z)**.5,z))
            at_=c+Vector((way[j]*r[j]*.9 for j in range(3)))
            if inside(at_,k): continue
            side=way.cross(Vector((0,0,1)))
            side=side.normalized() if side.length>.05 else Vector((1,0,0))
            up=side.cross(way).normalized()
            for j in range(6):
                q=j*pi/3+i
                d=(side*cos(q)+up*sin(q)).normalized()
                e=way.cross(d).normalized()
                long=u(1.05,1.45)
                base=at_+way*.12
                tip=base+d*long+way*u(.05,.55)
                m=base+d*long*.5+way*.42
                name=pick(['tleaf:leaf','tleafL:leaf','tleafL:leaf','tleafD:leaf','pasture:leaf'])
                bm=sets.setdefault(name,bmesh.new())
                v=[bm.verts.new(x) for x in (base,m-e*long*.3,tip,m+e*long*.3)]
                for tri in ((0,1,2),(0,2,3)):
                    f=[v[t] for t in tri]
                    if (f[1].co-f[0].co).cross(f[2].co-f[0].co).dot(way)<0: f.reverse()
                    bm.faces.new(f)
    for name,bm in sets.items(): kit.emit(bm,[name],20)
    for k,(c,r) in enumerate(lumps[:6]):
        for j,(turn,low) in enumerate(((-.45,-.25),(.5,.15),(.05,-.75))):
            a=math.atan2(c.y,c.x)+turn
            x,y,z=c.x+cos(a)*r.x*1.02,c.y+sin(a)*r.y*1.02,c.z+low*r.z
            lathe([(0,-.55),(.42,-.52),(.72,-.05),(.66,.4),(.3,.62),(0,.5)],'tred:food',(x,y,z),n=8,angle=80)
            sweep([(x,y,z+.5),(x+.05,y,z+.95)],[.07,.05],bark,4)

def pumpkins():
    for x,y,r in [(0,.69,1.59),(-1.86,-1.24,1.11),(1.93,-1.22,.94)]:
        with at((x,y,r*.88),scale=r):
            rings=[]
            for radius,z in [(.28,-.85),(.77,-.79),(1,-.46),(1.06,.07),(.92,.55),(.64,.82),(.25,.74)]:
                rings.append([(radius*(1-.071*cos(8*a))*cos(a),radius*(1-.071*cos(8*a))*sin(a),z) for a in np.arange(40)*pi/20])
            loft(rings,'pumpkinD:food' if x>0 else 'pumpkin:food' if x==0 else 'tamber:food',85)
            sweep([(0,0,.48),(0,0,1),(.22,.04,1.24),(.35,.13,1.25)],[.22,.17,.13,.09],'tbin:leaf',6)
            for s in (-1,1):
                sweep([(0,0,.76),(.73*s,.34,.91),(1.12*s,.44,.55),(1.55*s,.51,.32)],.059,'tleafD:leaf',4)
                for j in range(5):
                    a=j*1.257
                    ico((1.51*s+.33*cos(a),.48+.33*sin(a),.35),(.47,.24,.093),'pasture:leaf',1,rot=(0,16,degrees(a)))
            sweep([(.31+.32*sin(a),.13,1.56-.32*cos(a)) for a in np.linspace(0,5.63,12)],.045,'tbin:leaf',4)
    for s in (-1,1):
        sweep([(0,0,.18),(s*1.45,.4,.17),(s*2.87,.61,.23),(s*3,-.64,.46)],.105,'tbin:leaf',5)

def scarecrow():
    blue='tblueD:cloth2'
    scarf='tred:cloth'
    sack='tstoneC:cloth2'
    bar((0,.21,0),(0,.21,8.84),.38,O)
    bar((-4,.16,6.88),(4,.16,6.88),.31,D)
    lathe([(0,3.24),(1.52,3.24),(1.02,5.22),(1.26,6.98),(.67,7.59),(0,7.59)],blue,n=10)
    for i in range(18):
        with at(rot=(0,0,i*20)):
            sweep([(1.14,0,4.23),(1.48,.07,u(2.51,3.22))],[.24,.03],Y,3)
    for s in (-1,1):
        sweep([(s*.54,0,6.67),(s*1.39,0,6.8),(s*2.97,0,6.89)],[.85,.78,.63],blue,8)
        cyl((s*2.78,0,6.87),.72,.24,O,(0,90,0),0,8)
        for i in range(10):
            sweep([(s*2.82,0,6.86),(s*u(3.45,4),u(-.49,.49),u(6.08,7.48))],[.18,.02],pick([H,Y]),3)
        block(s*1.91,-.685,6.78,.61,.13,.64,H,.04,(0,18*s,0))
    ico((0,0,8.59),(1.38,1.29,1.46),sack,3)
    for s in (-1,1):
        ico((s*.47,-1.18,8.79),.163,B,2)
        ico((s*.45,-1.32,8.84),.055,C,1)
    ico((0,-1.27,8.49),(.21,.19,.19),A,2)
    sweep([(-.58,-1.12,8.25),(-.28,-1.19,8.04),(0,-1.21,7.99),(.28,-1.19,8.04),(.58,-1.12,8.25)],.057,D,5)
    for i in range(-2,3):
        block(i*.202,-1.22+.017*i*i,8+.028*i*i,.046,.11,.21,D)
    with at((0,0,9.39),(3,-10,0)):
        lathe([(0,0),(2.03,0),(2.14,.11),(1.14,.25),(.98,.94),(.71,1.28),(0,1.28)],H,n=19)
        cyl((0,0,.47),1.14,.26,D,b=0,n=18)
        for j in range(18):
            with at(rot=(0,0,j*20)):bar((1.88,0,.11),(u(2.19,2.46),0,u(-.23,.08)),.089,Y)
    cyl((0,0,7.4),1.04,.44,scarf,b=.1,n=12)
    for s in (-1,1):bar((0,-.91,7.46),(s*.55,-1.12,6.21),.37,scarf,.16)
    cyl((0,0,5.16),1.15,.18,H,b=0,n=12)
    for s in (-1,1):
        block(s*.73,-1.08,4.24,.66,.18,.7,H if s<0 else scarf,.055,(0,s*13,s*31))
        for j in range(6):
            sweep([(0,0,.07),(s*u(.31,1.2),u(-.48,.48),u(.25,.86))],[.137,.016],pick(LEAF),3)
        bar((0,-1.11,5.16),(s*.31,-1.46,3.52),.12,H)
    for i in range(3):ico((0,-1.21,5.5+i*.36),.127,Y,1)

def trough():
    pink='peachPig:skin'
    dark='tclay:skin'
    for s in (-1,1):
        with at((s*2.83,.72,0),(0,0,-s*29)):
            ico((0,.48,1.93),(1.66,2.35,1.6),pink,2)
            ico((0,-1.21,1.98),(1.53,1.46,1.39),pink,2)
            for t in (-1,1):
                for y in (-.54,1.54):
                    cyl((t*.87,y,.81),.37,1.36,pink,b=0,n=7,r2=.54)
                    cyl((t*.87,y,.23),.39,.46,D,b=0,n=7)
                ico((t*.55,-2.53,2.22),.156,B,1)
                ico((t*.53,-2.646,2.28),.056,C,1)
                sweep([(t*.66,-1.54,2.75),(t*1.09,-1.64,3.33),(t*1.48,-1.95,2.66)],[.38,.47,.11],pink,6)
            ico((0,-2.61,1.88),(.72,.32,.44),'snoutPig:skin',2)
            for t in (-1,1):ico((t*.29,-2.9,1.88),(.107,.055,.15),dark,1)
            sweep([(0,2.16,2.39),(-.193,2.57,3.042)]+[(.31*sin(a),2.62,3.29-.28*cos(a)) for a in np.linspace(0,5.7,10)],.066,pink,5,angle=28)
    block(0,-2.55,.26,9.06,2.21,.45,D)
    for s in (-1,1):
        for z in (.57,1.09):block(0,-2.55+s*.97,z,9.33,.29,.5,pick(wood),.055)
        block(s*4.44,-2.55,.76,.36,2.29,1.42,W,.08)
        block(s*3.89,-3.72,.77,.51,.24,1.51,IRONL,.05)
        for z in (.33,1.23):ico((s*3.89,-3.86,z),.119,M,1)
    block(0,-2.56,1,8.6,1.72,.42,Y)
    for j in range(22):ico((u(-4,4),u(-3.26,-1.89),1.21),(.27,.25,u(.17,.41)),pick([Y,H]),1)

def hill(orchard):
    # A continuous closed bank. The same height field seats the rails and rocks.
    def h(x,y):
        r=(x/22)**2+(y/10)**2
        return .5+11*max(0,1-r)**.65*(1+.18*sin(x*.36+(2 if orchard else 0))+.08*cos(y*.65))
    rings=[]
    for j in range(12):
        r=1 if j==0 else (12-j)/11
        ring=[]
        for i in range(28):
            a=i*pi/14
            x,y=22*r*cos(a),10*r*sin(a)
            ring.append((x,y,h(x,y) if j else 0))
        rings.append(ring)
    loft(rings,'pastureD:foliage' if orchard else 'pasture:moss',66)
    for i in range(11):
        x,y=u(-15,15),u(-7,-4)
        ico((x,y,h(x,y)-.76),(u(1.36,2.64),1.59,1.88),pick(S),1,.16,seed=i)
    last=None
    for x in range(-15,16,5):
        z=h(x,-1)
        block(x,-1,z+1.61,.61,.62,4.72,O,.07)
        if last:
            for dz in (1.56,3.21): bar((x-5,-1,last+dz),(x,-1,z+dz),.49,W)
        last=z
    for x in ([-11,8] if orchard else [-13,-7,11,15]):
        z=h(x,2.5)
        if orchard:
            with at((x,2.5,z-.9),scale=.42):
                sweep([(0,0,0),(0,0,7),(2,0,12)],[1.55,1.11,.47],'tbark:bark',7)
                for j in range(5):
                    with at(rot=(0,0,j*72)):
                        ico((3.14,0,11.85),(4.61,4.46,4.38),'tleaf:foliage',2,.15,seed=j)
                        ico((6.51,0,10.71),.93,'tred:food',1)
        else:
            for j in range(3):
                a=x+j-.9
                b=h(a,2.5)-.55
                bar((a,2.5,b),(a,2.5,b+5.63),.21,H)
                for k in range(3):blade(a,2.5,b+1.49*k,k*150,1.6,2.43,.49,pick(LEAF))

models.update(AppleTree=apple,PumpkinPatch=pumpkins,StrawScarecrow=scarecrow,PigTrough=trough,FarmHillA=lambda:hill(True),FarmHillB=lambda:hill(False))
