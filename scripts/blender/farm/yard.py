"""Loaded by models.py with the same timber, roofing and hardware tools."""
def house(home):
    peak=29.55 if home else 25.55
    half=20.72 if home else 20.68
    light='twarmL:ceramic'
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
                    sash(0,7.2,4.7,6.4,light if home or side==0 else K)
                    if home:
                        for sign in (-1,1): block(sign*3.49,-.26,7.2,1.72,.32,6.6,'tgreen:paintwood')
            if side%2==int(home):
                plate([(-19,17),(19,17),(0,peak-.43)],1,C if home else R,(0,1,0),(90,0,0),0)
                with at((0,-.12,0)): sash(0,19.85,3.5,3.45,light)
    block(0,0,17.53,38,38,1.06,'twoodD:planks')
    block(0,0,-.05,36,36,.1,'twoodL:planks')
    for s in (-1,1):
        block(3.39*s,-19.22,4.28,.78,.76,8.56,C,.07)
        block(10*s,-20,5.4,.76,.85,10.8,W,.09)
        block(17*s,-20,5.4,.76,.85,10.8,W,.09)
        for i in range(6): block(s*(10.8+i*1.08),-20,1.7,.33,.4,3.4,C)
        block(s*13.5,-20,3.5,7,.62,.45,C,.07)
    block(0,-19.22,8.96,7.8,.91,.92,C,.08)
    block(0,-19.82,10.93,36,1.93,.76,O,.08)
    for i in range(12):
        block(i*3-16.5,-19.77,11.6,3,1.92,.49,pick(roof),0,(16,0,0))
    with at(rot=(0,0,90 if home else 0)):
        pitch([(0,peak),(half,16.76)],44 if home else 40.6,9,[5])

    if home:
        for s in (-1,1):
            cyl((s*7,-20,1.08),1.03,2.16,'tclay:ceramic',b=.11,n=9,r2=1.21)
            for j in range(4):
                a=j*pi/2
                ico((s*7+.64*cos(a),-20+.64*sin(a),2.29),(.77,.69,.71),'tleaf:foliage',1)
                ico((s*7+.65*cos(a),-20+.65*sin(a),2.89),.31,'tpink:leaf',1)
        for j in range(14):
            block(19.99,2,1+j*2,3.34+(j%2)*.35,4,2,pick(S),.12)
        block(20,2,28.48,4,4.56,1.04,STONED,.14)
        with at((-6,-12.9,0)):
            block(0,0,20.25,9,7,5.8,C)
            plate([(-4.5,23),(4.5,23),(0,26.7)],6,C,(0,2.5,0),(90,0,0),0)
            pitch([(0,26.78),(5.2,22.83)],8,4,[2])
            with at((0,-3.52,0)): sash(0,21,3.8,4.2,light)
    else:
        for i in range(6):
            block(0,-19.2,22+i*.35,4.3-.3*i,.5,.22,D)
        for s in (-1,1):
            bar((s*17,-20,7.5),(s*13.8,-20,10.8),.52,W)
            block(s*6,-19.57,1.54,4,1.8,3,Y,.23)
            for t in (-1,1): block(s*6+t,-19.57,1.54,.18,1.89,3.12,O)

def coop():
    for s in (-1,1):
        for t in (-1,1):
            block(4*s,t*2.6,1,.66,.7,2,O,.08)
            block(4*s,t*2.6,.27,1.22,1.2,.54,STONE,.09)
            bar((4*s,t*2.6,.68),(3*s,t*2.6,1.98),.36,W)
        block(4.63*s,0,4.02,.45,6,4.35,R)
        with at((4.86*s,0,0),(0,0,90*s)):
            sash(0,4,4.3,2.83)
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
    with at((0,3.22,0),(0,0,180)): sash(0,4.3,2.4,2)
    for s in (-1,1):
        block(s*1.3,-3.17,6.81,.23,.3,1.13,C)
        block(0,-3.17,6.81+s*.6,2.81,.3,.19,C)
    block(0,-3.12,6.81,2.48,.25,1.11,K)
    for j in range(5): block(j*.44-.88,-3.26,6.8,.095,.12,1.1,W)

def silo():
    skin='tchrome:metal'
    lathe([(0,0),(8.65,0),(8.65,39),(8.29,40.6),(7.38,42.34),(5.88,44.18),(3.65,45.45),(1.55,46.1),(0,46.12)],skin,n=32)
    cyl((0,0,1),9,2,STONE,b=.21,n=32)
    for k in range(5):
        h=2.5+9*k
        cyl((0,0,h),8.85,.36,M,b=0,n=32)
        for i in range(16):
            with at(rot=(0,0,i*22.5)):
                ico((8.85,0,h),.27,IRONL,1)
    for i in range(12):
        with at(rot=(0,0,i*30)):
            sweep([(8.65,0,1),(8.65,0,39),(8.3,0,40.6),(7.4,0,42.34),(5.91,0,44.2),(3.7,0,45.51),(1.4,0,46.2)],.115,M,5)
    cyl((0,0,46.52),1.45,1.23,IRON,b=.1,n=16)
    cyl((0,0,47.42),2.11,.87,IRONL,b=.18,n=16,r2=1.32)
    with at(rot=(0,0,42)):
        for s in (-1,1):
            sweep([(s*1.42,-9.4,.1),(s*1.42,-9.4,43),(s*1.42,-9,44.2),(s*1.42,-7.9,44.6),(s*1.42,-7,44),(s*1.42,-6.5,42.3)],.19,IRONL,8)
            for j in range(5):block(s*1.42,-8.81,2.5+j*9,.34,1.51,.42,M)
        for i in range(21):bar((-1.48,-9.4,1+i*2),(1.48,-9.4,1+i*2),.23,CHROME)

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

models.update(FarmHouse=lambda:house(True),FeedStore=lambda:house(False),ChickenCoop=coop,GrainSilo=silo,FarmTrailer=trailer)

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

def bale():
    with at((0,0,4.22),(90,0,-31)):
        lathe([(0,-3.71),(3.72,-3.71),(4.06,-3.42),(4.15,3.42),(3.89,3.7),(0,3.7)],'tbread:hay',n=20)
        for s in (-1,1):
            cyl((0,0,s*1.8),4.23,.25,'tcream:straw',b=0,n=20)
            sweep([((.13+t*.131+u(-.085,.085))*cos(t),(.13+t*.131+u(-.085,.085))*sin(t),s*3.71) for t in np.linspace(0,28,53)],.088,'twarmL:straw',3)
        for j in range(18):
            with at(rot=(0,0,j*20)):
                sweep([(3.75,0,3.51),(4.21,u(-.81,.81),u(3.59,4.14))],[.125,.04],H,3)
        for i in range(32):
            with at(rot=(0,0,i*11.25)):
                bar((4.01,0,-3.49),(4.11,u(-.37,.37),3.61),u(.08,.19),pick([H,Y]))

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
              [IRON,M,M,'twarmL:ceramic',M,IRON,IRON],(6.29,0,0),n=8)
        for s in (-1,1):block(6.29+s*.39,-.29,3.91,.091,.12,.91,M)
    else:
        for s in (-1,1): block(s*4.89,0,4.64,1.09,1.24,.21,M)
    for s in (-1,1):
        for i in range(11):
            sweep([(4.85*s,-.49,.01),(4.85*s+u(-1,1),-.86,u(.46,1))],[.15,.019],pick(LEAF),3)

models.update(WindMill=lambda:tower(True),Fan=fan,WaterTank=lambda:tower(False),StoneWell=well,
              BigHayBale=bale,RailFence=lambda:fence(False),RailFenceLantern=lambda:fence(True),CornStubble=lambda:corn(True))

def apple():
    bark='tbark:oldbark'
    sweep([(0,0,0),(.19,0,1.85),(-.51,.4,5.8),(.46,0,10.4),(1,0,14.5)],[2,1.41,1.05,.94,.45],bark,9)
    for i in range(8):
        with at(rot=(0,0,i*45)):
            sweep([(0,0,2.5),(1.55,0,.87),(3.74,.45,.13)],[.91,.74,.14],bark,5)
            z=u(10,13)
            sweep([(0,0,5.5),(3.72,0,8.1),(5.31,0,z)],[.84,.62,.26],bark,6)
            sweep([(3.1,0,7.78),(3.78,1.41,10.04),(3.2,2.21,12)],[.55,.35,.17],bark,5)
            ico((5.12,0,z),(3.49,3.31,2.91),pick(['tleafD:foliage','tbin:foliage']),2,.18,seed=i)
            for j in range(4):
                ico((u(5.7,7.13),u(-1.68,1.68),z+u(-1,1.85)),(1.86,1.54,1.49),pick(['tleaf:foliage','tleafD:foliage']),1,.13,seed=i+j)
            for y in (-1.23,1.23):
                ico((8.03,y,z+u(-1.11,.29)),(.83,.81,.92),'tred:food',1)
    for j in range(11):
        with at(rot=(0,0,j*360/11)):
            ico((6.25,0,14.05),(.96,1.12,.82),'tleafL:foliage',1,.14,seed=j)
    for j in range(5):
        with at(rot=(0,0,j*72)):
            ico((2.93,0,14.04),(4.16,3.74,2.87),'tleaf:foliage',2,.19,seed=j)

def pumpkins():
    for x,y,r in [(0,.69,1.59),(-1.86,-1.24,1.11),(1.93,-1.22,.94)]:
        with at((x,y,r*.88),scale=r):
            rings=[]
            for radius,z in [(.28,-.85),(.77,-.79),(1,-.46),(1.06,.07),(.92,.55),(.64,.82),(.25,.74)]:
                rings.append([(radius*(1 if j%2 else 1.16)*cos(j*pi/10),radius*(1 if j%2 else 1.16)*sin(j*pi/10),z) for j in range(20)])
            loft(rings,'pumpkinD:food' if x>0 else 'pumpkin:food',47)
            sweep([(0,0,.48),(0,0,1),(.22,.04,1.24),(.35,.13,1.25)],[.22,.17,.13,.09],'tbin:leaf',6)
            for s in (-1,1):
                sweep([(0,0,.76),(.73*s,.34,.91),(1.12*s,.44,.55),(1.55*s,.51,.32)],.059,'tleafD:leaf',4)
                ico((1.51*s,.48,.35),(.53,.37,.15),'tleaf:leaf',1,rot=(0,25*s,0))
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
