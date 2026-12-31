"""Gallery exhibits. Each display has its own foot or plinth."""
def coffin():
    plinth(4.9,3.8,1.48)
    blue='tblue:shiny'
    def shell(z,w,d):
        return [(w*cos(a),d*sin(a),z) for a in np.arange(16)*pi/8]
    loft([shell(z,w,d) for z,w,d in [(1.4,1.3,1.2),(2,1.47,1.34),(2.51,1.18,1),(6.85,1.94,1.35),(7.92,2.11,1.25),(8.72,1.85,1.15),(9.13,1.42,1.11)]],G,58)
    for i in range(8):
        z=2.64+i*.51
        b(0,-1.01-i*.046,z,.68,.16,.46,R if i%3==0 else blue)
        b(0,-1.1-i*.046,z,.17,.07,.28,G)
    for s in sides:
        for j in range(3):
            line((s*(.39+j*.3),-1,2.3),(s*(.63+j*.47),-1.11,6.98),.086,blue,5)
        sweep([(1.39*s,-.58,8.84),(1.84*s,-.74,7.47),(-.53*s,-1.54,8.08)],[.53,.42,.37],G,9)
        orb((-.54*s,-1.59,8.08),.47,G)
    for s in sides:
        for j in range(6):
            b(s*(.85+.037*j),-1.03-.042*j,2.84+.67*j,.43,.17,.12,G,0,(0,s*20,0))
    # Nemes, bands, cheeks, brows, smile and false beard.
    orb((0,0,9.59),(2.14,1.37,2.41),G,14)
    orb((0,-1.06,9.85),(1.25,.87,1.62),G,12)
    for s in sides:
        for j in range(8):
            z=8.34+j*.385
            x=1.73-.049*(j-3)**2
            b(s*x,-1.08,z,.83,.36,.36,blue if j%2 else G,.054)
        orb((s*.51,-1.86,10.16),(.28,.098,.127),N,8)
        arc([(s*.22,-1.83,10.47),(s*.51,-1.76,10.56),(s*.86,-1.59,10.45)],.063,N,5)
    orb((0,-1.93,9.88),(.17,.14,.28),G)
    arc([(-.39,-1.86,9.54),(0,-1.94,9.4),(.39,-1.86,9.54)],.054,D,6)
    disk(0,-1.87,8.82,.16,1.06,D,8,.24)
    orb((0,-1.63,11.41),(.21,.3,.45),blue)
def jackal():
    plinth(6,5.9,2.14)
    onyx='tblack:shiny'
    orb((0,.59,4.08),(1.66,1.82,2.29),onyx,14)
    sweep([(0,.82,3.84),(0,-.31,5.75),(0,-.56,7.81)],[1.55,1.46,1.01],onyx,14)
    for s in sides:
        orb((s*1.21,.63,3.39),(.89,1.58,1.42),onyx,10)
        sweep([(s*.82,-.69,5.41),(s*1.06,-1.27,3.56),(s*1.07,-1.61,2.52)],[.66,.42,.37],onyx,9)
        for i in range(3): orb((s*1.07+.28*(i-1),-1.95,2.39),(.22,.69,.34),onyx)
        sweep([(s*.89,-.26,8.33),(s*1.12,-.04,9.39),(s*1.28,.29,11.54)],[.77,.61,.051],onyx,10)
        sweep([(s*.99,-.81,8.73),(s*1.1,-.61,9.54),(s*1.28,.2,11.4)],[.33,.27,.024],G,7)
    orb((0,-.62,8.21),(1.4,1.31,1.22),onyx,12)
    sweep([(0,-1.06,8.15),(0,-1.94,8.08),(0,-3.52,8.23)],[.92,.73,.42],onyx,12)
    for s in sides:
        orb((s*.81,-1.69,8.47),(.34,.16,.19),G)
        orb((s*.76,-1.81,8.5),.11,N)
    for i in range(4): disk(0,-.44,6.35+i*.24,1.59-i*.087,.24,G if i!=2 else D,16)
    orb((0,-1.88,6.05),(.37,.19,.68),G)
def knight():
    disk(0,0,.42,2.62,.84,W,18,e=.11)
    disk(0,0,.83,2.6,.14,G,18)
    steel=CHROME
    for s in sides:
        x=s*.89
        orb((x,-.39,1.33),(.68,1.14,.44),steel)
        for z,r,t in [(1.52,.4,.57),(3.47,.54,.71)]: disk(x,0,z+.94,r,1.93,steel,10,t,.089)
        orb((x,-.47,3.48),(.56,.42,.66),steel)
        sweep([(s*1.66,.04,8.21),(s*1.96,-.26,6.85),(s*.33,-1.34,6.05)],[.61,.51,.43],steel,10)
        orb((s*1.71,0,8.19),(1.01,1.04,.92),steel,10)
        disk(s*1.78,0,7.94,1.01,.17,G,10)
        orb((s*.34,-1.43,6.08),.49,steel)
        loft([[(s*(2.87-.88*t),.7,2.39+t*6.03),(s*(2.71-.88*t),1.1,2.39+t*6.03),(0,1.61,2.68+t*6.01),(0,1.28,2.68+t*6.01)] for t in (0,.54,1)],R,42)
    lathe([(0,4.8),(1.76,4.8),(1.25,6.21),(1.81,7.88),(1.46,8.6),(.91,8.92),(0,8.92)],steel,n=14,scale=(1,.77,1))
    disk(0,0,8.99,.82,.5,D)
    lathe([(0,9.16),(.99,9.21),(1.21,10.18),(1.22,10.62),(.96,11.23),(.54,11.53),(0,11.68)],steel,n=14)
    for s in sides:
        orb((s*1.26,-.78,8.53),.29,G)
        arc([(0,-1.33,7.16),(s*.96,-1.16,7.54),(s*1.31,-.77,8.45)],.09,D,5)
        for j in range(3):
            x=s*(.54+.78*j)
            sweep([(x,1.36,2.65),(x*.83,1.26,5.98),(x*.66,.93,8.23)],[.32,.29,.17],R,6)
        disk(s*.89,0,1.78,.51,.16,G,8)
        orb((s*.87,-.77,3.43),(.39,.14,.44),D)
    disk(0,0,10.81,1.22,.104,D,14)
    sweep([(0,-1.22,10.81),(0,-.84,11.37),(0,0,11.78),(0,1.24,11.01)],.119,G,6)
    b(0,-1.12,10.49,1.57,.32,.29,N,.078)
    for i in range(5): b((i-2)*.25,-1.155,9.94,.085,.19,.44,N)
    b(0,-1.6,5.58,2.21,.31,.22,G,.081)
    disk(0,-1.62,6.26,.19,1.49,G,8)
    sweep([(0,-1.61,5.53),(0,-1.61,1.49),(0,-1.61,.93)],[.45,.29,.111],steel,4,angle=12)
def rocket():
    disk(0,0,.35,3,.7,W,20,e=.08)
    disk(0,0,.78,2.44,.24,G,18)
    lathe([(0,.83),(1.06,.83),(.75,1.72),(1.09,2.28),(1.58,4.97),(1.58,6.69),(1.24,8.51),(.77,9.69),(.15,10.91),(0,11)], [IRON]*3+[F]*3+['tred:paint']*3,n=18,angle=60)
    for i in range(3):
        with at(rot=(0,0,i*120-90)):
            plate([(1,2.51),(1.33,4.78),(2.49,3.12),(2.74,1.14),(2.44,1.14),(1.61,2.52)],.34,'tred:paint',(0,.17,0),(90,0,0),.052,1)
    cyl((0,-1.52,6.31),.84,.36,'tglass:shiny',(90,0,0),.083,18)
    torus((0,-1.73,6.31),.79,.14,G,(90,0,0),18,6)
    for i in range(12):
        a=i*pi/6
        ico((.81*cos(a),-1.86,6.31+.81*sin(a)),.065,CHROME,1)
        for z in (4.91,6.72): ico((1.58*cos(a),1.58*sin(a),z),.071,D,1)
models.update(GoldCoffin=coffin,JackalStatue=jackal,PlateKnight=knight,RocketExhibit=rocket)

def gems():
    for i in range(12):
        a=i*pi/6
        ico((2.43*cos(a),1.51*sin(a),.86),(1.04,1.03,1.23),'tslateD:stone',2,.23,flat=True,seed=i)
    ico((0,0,.95),(2.83,2,1.23),'tcorn:stone',2,.2,flat=True)
    for i in range(11):
        a=i*2.4
        with at((1.61*cos(a),1.22*sin(a),1.06),(0,0,degrees(a))):
            h=(4.6-i*.25) if i else 6.39
            with at(rot=(0,9+i*3.85,0)):
                lathe([(0,0),(.49,0),(.87,h*.17),(.74,h*.83),(.16,h),(0,h+.1)],['tpurple:shiny','tblue:shiny','tpurple:shiny','tpink:shiny','tpurple:shiny'],n=6,angle=14)
def planet():
    disk(0,0,.34,2.58,.68,W,20,e=.11)
    lathe([(0,.56),(1.79,.56),(1.79,.91),(.88,1.04),(.51,1.39),(.26,2.83),(0,2.83)],G,n=16)
    with at((0,0,5.12),(13,-24,0)):
        hues=[C,'tamber:ceramic','tstone:ceramic','tclay:ceramic','twarmL:ceramic']
        lathe([(2.63*sin(a),-2.63*cos(a)) if j not in (0,16) else (0,(-1 if not j else 1)*2.63) for j,a in enumerate(np.linspace(0,pi,17))],[hues[j] for j in [1,2,4,0,3,4,2,0,4,1,0,4,2,1,3,2]],n=24,angle=75)
        for r,m in [(2.98,G),(3.28,D),(3.55,G)]:
            tube((0,0,-.08),r-.31,r,.16,m,b=.027,n=26)
        lathe([(3.08+.113*cos(j*pi/3),.113*sin(j*pi/3)) for j in range(6)]+[(3.08+.113,0)],D,rot=(90,0,0),n=28,angle=75)
        for s in sides:
            disk(0,0,s*2.93,.12,.82,G,8)
            orb((0,0,s*3.24),.23,G)
def ammonite():
    plinth(5.48,3,1.41)
    b(0,0,1.61,2.34,.98,.76,D,.09)
    pts=[]
    widths=[]
    for i,a in enumerate(np.linspace(0,4.34*pi,117)):
        r=.122*math.exp(.223*a)
        pts.append((r*cos(a+3.97),0,4.63+r*sin(a+3.97)))
        widths.append(r*(.602+.082*cos(a*14)))
    sweep(pts,widths,'tbread:bone',8,angle=32)
    for j in range(28,115,4):
        a=Vector(pts[j])
        q=Vector(pts[j+1])
        line(a,q,[widths[j]*1.028,widths[j+1]*1.023],'tbreadD:bone',8)
    b(0,0,2.17,1.1,.67,1.93,D,.09)
def tusks():
    plinth(7,3,1)
    for s in sides:
        disk(2*s,0,1.49,.32,1.28,D,8)
        path=curve([(-.04*s,0,2.08),(1.54*s,0,2.26),(2.72*s,0,3.31),(2.89*s,0,4.91),(2.26*s,0,6.44),(1.59*s,0,7.06)],4)
        sweep(path,[.64*(1-(i/20)**1.67)+.014 for i in range(21)],I,12)
        for i in (4,5): line(path[i],path[i+1],.672,G if i==4 else D,12)
def case(red=False):
    plinth(5,4,1.58)
    b(0,0,1.68,4.72,3.78,.21,G,.065)
    box((0,0,2.11),(3.78,2.92,.83),R,.36,seg=2)
    for s in sides:
        for t in sides:
            disk(2.16*s,1.66*t,4.06,.082,4.69,D,6)
            line((2.16*s,1.66*t,6.38),(1.63*s,1.13*t,6.97),.1,G)
        for z,w,d in [(6.38,4.4,3.4),(6.97,3.36,2.36)]:
            b(s*w/2,0,z,.14,d,.13,G)
            b(0,s*d/2,z,w,.14,.13,G)
    loft([[(-w,-d,z),(w,-d,z),(w,d,z),(-w,d,z)] for z,w,d in [(1.73,2.16,1.66),(6.38,2.16,1.66),(6.97,1.63,1.13)]],'glass')
    disk(0,0,2.91,.062,.91,G,6)
    shades=['tredD:shiny','tred:shiny','tpink:shiny'] if red else ['tblue:shiny','taqua:shiny','tskyw:shiny']
    lathe([(0,3.21),(1.29,4.72),(1.31,4.82),(.84,5.34),(0,5.34)],[shades[0],shades[2],shades[1],shades[2]],n=9,angle=8)
def frame(small):
    w,h=(5,6) if small else (9,7)
    b(0,0,h/2,w-.4,.34,h-.4,'tblueD:paint',.06)
    for s in sides:
        for j,m in enumerate((D,G)):
            b(s*(w/2-.21-.22*j),-.06,h/2,.36-.13*j,.58,h-.24,m,.049)
            b(0,-.06,h/2+s*(h/2-.21-.22*j),w-.24,.58,.36-.13*j,m,.049)
        for t in sides:
            ico((s*(w/2-.36),-.39,h/2+t*(h/2-.36)),(.36,.21,.39),G,1)
    if small:
        # Two pears in evening dress waiting for a third.
        b(0,-.21,1.25,4,.12,1.69,W)
        for x,z,m in [(-.72,2.54,'tleafL:paint'),(.69,2.74,'twarm:paint')]:
            lathe([(0,-.58),(.53,-.49),(.7,0),(.38,.61),(.23,1.04),(0,1.06)],m,(x,-.31,z),n=8,scale=(1,.23,1))
            b(x,-.38,z+1.06,1.17,.16,.14,N)
            b(x,-.38,z+1.39,.72,.16,.61,N)
    else:
        # Alpine lake under two moons, with a single reflection.
        for x,z,r in [(1.62,5.27,.52),(2.61,5.42,.24)]:
            cyl((x,-.2,z),r,.09,I,(90,0,0),0,12)
        for j,(x,z) in enumerate([(-2.36,4.53),(-.68,5.47),(1.26,4.14),(2.76,3.89)]):
            y=-.24-.038*j
            plate([(max(-4,x-2.29),1.21),(min(4,x+2.33),1.21),(x,z)],.056,'tslate:paint',(0,y,0),(90,0,0),0)
            plate([(x-.46,z-.83),(x,z-.58),(x+.46,z-.83),(x,z)],.044,F,(0,y-.04,0),(90,0,0),0)
        b(0,-.45,1.32,8,.09,1.59,'taquaD:paint')
        for j in range(3): b(1.63,-.51,1.17+.28*j,1.08-j*.25,.04,.06,I)
        for j in range(6):
            x=-3.53+.46*j
            plate([(x-.44,.54),(x+.44,.54),(x,2.61+.72*cos(j))],.121,'tgreenS:paint',(0,-.47,0),(90,0,0),0)
models.update(GemCluster=gems,RingedGlobe=planet,GiantAmmonite=ammonite,TuskStand=tusks,GemCaseBlue=case,GemCaseRed=lambda:case(True),PaintingLarge=lambda:frame(False),PaintingSmall=lambda:frame(True))
