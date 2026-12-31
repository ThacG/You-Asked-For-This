"""Finds and errands, front -Y. Build and compare with go.py."""
import sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE),str(HERE.parent/"creatures")]
from go import BOOK
from clay import *
import traps

W,D,T = "woodM:wood","trunkD:wood","woodL:wood"
G,M,F = "brass:metal","gunmetal:metal","steel:metal"
R,C,K = "darkred:cloth","cream:ceramic","ink:paint"
J,P,U = "enamelG:paint","violet:cloth","army:leaf"
A,L,H = "sandstoneD:stone","castle:stone","greyrock:stone"
PAPER = "tan:paper"
S2=(-1,1)


def b(x,y,z,w,d,h,m,e=.055,r=(0,0,0)):
    box((x,y,z),(w,d,h),m,e,r,1)


def disc(x,y,z,r,h,m,n=14,rot=(0,0,0),edge=.03):
    cyl((x,y,z),r,h,m,rot,b=edge,n=n)


def orb(x,y,z,rx,ry,rz,m,n=9,rot=(0,0,0)):
    ball((x,y,z),(rx,ry,rz),m,rot,n)


def line(p,r,m,k=6):
    sweep(p,r,m,k)


def circle(x,y,z,r,t,m,n=16,rot=UPRIGHT):
    torus((x,y,z),r,t,m,rot,n,5)


def face(points,y,d,m,e=.02):
    plate(points,d,m,(0,y,0),UPRIGHT,e,1)


def rivet(x,y,z,r=.085,m=F):
    disc(x,y,z,r,.083,m,8,UPRIGHT,.012)


def crystal():
    for z,h,w,d,m in ((.22,.44,7.9,5.7,W),(1.21,1.77,7.47,5.33,P),(2.15,.32,7.9,5.8,G)):
        b(0,0,z,w,d,h,m,.12)
    b(0,2.34,4.667,7.31,.56,5.08,"wall:cloth")
    for i in range(9):
        x=(i-4)*.8
        b(x,-2.68,1.21,.76,.08,1.49,P if i%2 else "straw:cloth",.015)
        face([(x-.39,1.97),(x,1.58),(x+.39,1.97)],-2.742,.07,G)
    for s in S2:
        b(s*3.49,0,4.75,.48,5.34,5.31,P)
        for j in range(4):
            b(s*3.73,(j-1.5)*1.21,4.71,.06,.59,5,"straw:cloth",.02)
        for i in range(5):
            a=i/4
            line([(s*(2.45+.88*a),-2.39,2.19),(s*(2.68+.49*a),-2.37,3.2),
                  (s*(2.81+.32*a),-2.25,4.28),(s*(1.61+a*1.47),-2.25,6.01),
                  (s*(.17+2.97*a),-2.12,6.962)],[.33,.29,.225,.39,.399],R if i%2 else "patch:cloth",8)
        circle(s*2.96,-2.31,4.25,.453,.116,G,14,(0,0,0))
        for i in S2:
            x=s*2.96+.21*i
            line([(x,-2.65,4.26),(x,-2.83,3.49)],.057,G)
            cyl((x,-2.83,3.29),.17,.5,"bus:cloth",n=8,r2=.07,b=.025)
        orb(s*3.56,-2.46,7.8,.3,.3,.33,G)
    with at((0,0,7.12),scale=(1,.72,1)):
        for i in range(24):
            lathe([(3.96,0),(3.74,.46),(3.08,1.01),(2.16,1.48),(1.09,1.76),(0,1.83)],
                  P if i%2 else "straw:cloth",n=2,arc=15,start=i*15)
    b(0,0,7.076,7.76,5.54,.293,P,.12)
    b(0,2.62,4.66,6.64,.126,4.8,"wallL:cloth")
    for i in range(9):
        x=(i-4)*.86
        face([(x-.43,7.27),(x+.43,7.27),(x+.43,6.57),(x+.27,6.35),(x,6.28),
              (x-.31,6.37),(x-.43,6.57)],-2.54,.37,P if i%2 else "straw:cloth",.06)
    disc(0,-1.29,2.46,1.37,.28,G,20)
    orb(0,-1.29,2.85,1.26,1.12,.45,R,14)
    circle(0,-1.29,3.07,.89,.085,G,18,(0,0,0))
    orb(0,-1.29,4.0,.955,.955,.955,"g_cyan",20)
    orb(-.31,-2.145,4.27,.15,.094,.19,"g_warm",8)


def chute():
    for i in range(7):
        for j in range(7):
            x,z=(i-3)*.708,(j+.5)*1.055
            b(x,.72,z,.705,.58,1.049,("enamelG:ceramic" if j in (0,5) else "shell:ceramic"),.034)
    b(0,.31,3.62,3.65,.35,4.77,K)
    for s in S2:
        b(s*1.805,-.019,3.59,.37,.64,4.98,F,.081)
        b(0,-.019,3.59+s*2.31,3.58,.65,.41,F,.086)
        for t in S2:
            rivet(s*1.798,-.36,3.59+t*2.24,.117,M)
        line([(s*1.57,-.25,4.03),(s*1.57,-1.23,5.35)],.081,M)
        rivet(s*1.59,-.367,4.03,.123,G)
    with at((0,-.31,5.63),(-68,0,0)):
        b(0,0,-1.068,3.395,.218,2.25,F,.083)
        b(0,-.112,-1.068,3.07,.067,1.963,M,.04)
    with at((-.11,-.687,2.45),(26,-14,6)):
        orb(0,0,0,1.51,1.316,.77,"cream:cloth",20)
        outline=[]
        for i in range(36):
            a=2*pi*i/36
            power=lambda x: math.copysign(abs(x)**.64,x)
            outline.append((1.405*power(sin(a)),1.192*power(cos(a)),.069*sin(4*a)))
        sweep(outline,.044,"shell:cloth",5,closed=True)
        for s in S2:
            for t in S2:
                line([(s*.64,t*.59,0),(s*1.09,t*.9,0),(s*1.337,t*1.161,.09)],[.432,.283,.037],"cream:cloth",9)


def spoon(x,y,z,angle,size=1):
    with at((x,y,z),(8,angle,0),size):
        orb(0,0,.42,.25,.091,.406,"chrome:metal",10)
        line([(0,0,.19),(0,0,-.35),(0,0,-1.23),(0,0,-1.37)],[.086,.046,.084,.045],F,6)


def tunnel():
    rr=random.Random(74)
    bricks=("hullred:brick","patch:brick","trunk:brick")
    b(0,.655,3.24,4.86,.56,6.48,"trunk:brick",0)
    for j in range(9):
        for i in range(5):
            x=(i-2)*.99
            z=(j+.5)*.71
            if (x-.32)**2+(z-2.19)**2 < 1.51**2:
                continue
            b(x,rr.uniform(.26,.34),z,.978,.65,.686,rr.choice(bricks),.047)
    b(-.84,.33,6.65,2.11,.65,.49,bricks[0],.048)
    disc(.32,.31,2.19,1.45,.12,K,22,UPRIGHT,0)
    lathe([(1.14,-.36),(1.14,.24),(1.22,.31),(1.53,.31),(1.63,.21),(1.63,-.39),(1.14,-.36)],
          "trunkD:rust",(.32,0,2.19),UPRIGHT,20)
    for i in range(11):
        a=2*pi*i/11
        disc(.32+1.39*cos(a),-.326,2.19+1.39*sin(a),.083,.09,"copper:metal",6,UPRIGHT,0)
    # Bias-cut torn hem. Tension radiates from the higher tack.
    cloth=[]
    for i in range(22):
        u=i/21
        top=5.84+.41*u-.24*sin(pi*u)
        hem=1.42+2.85*u+rr.uniform(-.31,.28)
        row=[]
        for j in range(6):
            t=j/5
            fold=.23*sin(15*u+5*t)+.115*cos(27*u-5*t)
            row.append((-1.83+3.46*u+.16*t*sin(5*u+3*t),
                        -.12-.54*sin(t*1.65)+t*fold-.15*sin(pi*u),
                        top+(hem-top)*t))
        cloth.append(row)
    sheet(cloth,.046,"tarp:canvas")
    for i in (1,20):
        x,y,z=cloth[i][0]
        disc(x,y-.018,z-.09,.119,.19,M,9,UPRIGHT,.022)
    for i in range(15):
        x,z=rr.choice([(-2,.65),(-2,1.47),(2,4.91),(-1,6.44),(2,.72)])
        ico((x+rr.uniform(-.3,.3),-.045,z+rr.uniform(-.12,.12)),(.39,.115,.147),"moss:leaf",1)
    for s in S2:
        b(s*1.77,-.49,.34,1.15,.89,.66,bricks[0],.062,(0,0,s*15))
    for i,a in enumerate((-53,40,74,-83)):
        spoon((i-1.5)*.41,-.74-.15*i,1.27*abs(cos(rad(a)))+.026,a,.94)



def lamp(x,y,z):
    line([(x,y,z-.48),(x,y-.23,z+.19),(x,y-.6,z+.41),(x,y-.86,z+.36),(x,y-1,z+.12)],.097,J,8)
    with at((x,y-1,z)):
        lathe([(.63,-.39),(.601,-.27),(.39,-.17),(.28,.089),(.132,.164),(0,.164)],J,n=16)
        orb(0,0,-.404,.321,.321,.19,"g_warm",10)


def exit_door():
    b(0,.868,3.47,5.31,.174,6.94,M)
    b(0,.68,3.47,5.28,.21,6.94,"g_warm")
    for s in S2:
        b(s*2.65,.29,3.47,.666,.96,6.94,M,.079)
        b(s*2.65,.29,.498,.79,1.14,.996,F,.074)
        for z in (.54,6.83):
            rivet(s*2.65,-.313,z,.149,M)
    b(0,.3,6.847,5.88,.93,.604,F)
    with at((2.32,.003,0),(0,0,14)):
        b(-2.29,0,3.334,4.53,.334,6.66,J,.085)
        b(-3.19,-.188,4.586,1.22,.125,2.449,G)
        b(-3.19,-.263,4.586,1,.067,2.153,"g_yellow")
        for i in range(3):
            for s in S2:
                b(-3.19,-.31,3.944+.65*i,.042,.032,1.18,M,0,(0,s*54,0))
        b(-3.941,-.244,2.832,.36,.184,1.014,F)
        line([(-3.94,-.31,2.86),(-3.94,-.5,2.86),(-3.05,-.5,2.86)],.104,F,9)
        for z in (1.012,5.676):
            disc(0,-.1,z,.158,.788,"copper:metal",10)
    lamp(0,-.076,7.53)


def ivy(x,y,z,a,r):
    with at((x,y,z),(0,a,0),r):
        face([(-.15,.1),(-.47,-.06),(-.29,-.1),(-.37,-.39),(-.14,-.31),
              (0,-.68),(.16,-.33),(.37,-.41),(.28,-.13),(.45,-.07),(.12,.1)],0,.066,U,0)
        line([(0,-.069,.04),(0,-.086,-.52)],[.026,.008],"moss:leaf",3)


def stair():
    # Fan out from the newel. Clip the outer edge to the inside of the masonry.
    stone="greyrockD:stone"
    def tread(a,r=None):
        if r is None:
            r=min(4.11/max(.001,cos(a)),3.19/max(.001,sin(a)))
        return -1.94+r*cos(a),-1.56+r*sin(a)
    for j in range(8):
        a,d=j*pi/16,(j+1)*pi/16
        rim=[tread(a),tread(d)]
        corner=math.atan2(3.19,4.11)
        if a<corner<d:
            rim.insert(1,tread(corner))
        plate([tread(a,.08)]+rim+[tread(d,.08)],.352*(j+1),"oldwood:stone" if j%3 else "trunk:stone",b=0 if j==3 else .041,seg=1)
    spin([(.46,0),(.46,.37),(.335,.49),(.335,3.59),(.46,3.73),(.46,4.17)],H,10,c=(-1.94,-1.56,0))
    for j in range(5):
        b(-1.49,-1.44+.685*j,4.02,1.29,.69,.45,H,.046)
    face([(-2.33,0),(2.33,0)]+[(2.33*cos(i*pi/14),4.21+2.33*sin(i*pi/14)) for i in range(15)],
         2,.39,stone,0)
    for j in range(8):
        for i in range(3):
            b((i-1)*1.41,1.49,.63+j*.75,1.41,.145,.747,"oldwood:stone" if (i+j)%3 else "trunk:stone",.024)
    for s in S2:
        for j in range(3):
            b(2.77*s,0,.705+1.41*j,1.31,3.94,1.407,H if (s+j)%3 else "mossrockD:stone",.085)
        for i in range(4):
            ivy(s*2.9+.155*(i-1.5),-1.99,.41+.11*i,-102+i*55,.91)
    for i in range(9):
        a,d=pi*i/9,pi*(i+1)/9
        face([(r*cos(t),4.23+r*sin(t)) for r,t in ((2.14,a),(3.46,a),(3.46,d),(2.14,d))],
             1.97,3.94,H if i%4 else "mossrockD:stone",.061)
    vine=[(3*cos(1.97+.133*i),-1.981,4.23+3*sin(1.97+.133*i)) for i in range(10)]
    vine += [(-3.1,-1.98,3.65),(-3.19,-1.982,3.15)]
    line(vine,.053,"moss:leaf",4)
    for i,(x,y,z) in enumerate(vine):
        ivy(x,y-.038,z,(-53 if i%2 else 32)+i*2,.68+.19*sin(i*4))
    with at((-.24,-.62,0)):
        torch()


def torch():
    b(2.35,-.52,3.59,.18,.38,.93,M,.048)
    line([(2.35,-.52,3.57),(1.61,-.52,3.57)],.076,M)
    line([(1.81,-.52,3.02),(1.45,-.52,4.29)],.095,D)
    spin([(.15,4.05),(.33,4.36),(.35,4.49)],M,10,c=(1.42,-.52,0))
    for dx in (-1,0,1):
        x=1.42+.13*dx
        line([(x,-.52,4.42),(x+.04*dx,-.52,4.7),(x+.16*dx-.086,-.52,4.95),
              (x+.19*dx+.04,-.52,5.61-.43*abs(dx))],[.108,.159,.082,.007],"orange:paint",6)
    line([(1.42,-.66,4.45),(1.44,-.7,4.67),(1.36,-.66,5.09)],[.09,.154,.009],"g_torch",7)



def desk(m,knobs):
    b(0,0,2.872,7.91,3.1,.412,W,.126)
    for s in S2:
        x=2.61*s
        b(x,0,1.414,2.05,2.769,2.654,m,.099)
        b(x,0,.156,1.947,2.622,.312,D)
        for z in (.91,2.038):
            b(x,-1.426,z,1.831,.182,1.018,T if m==W else "shell:paint",.07)
            line([(x-.376,-1.48,z+.14),(x-.376,-1.651,z+.14),(x+.376,-1.651,z+.14),(x+.376,-1.48,z+.14)],.073,knobs)
    b(0,1.188,1.989,3.72,.275,1.657,D)


def chair(wheels):
    b(0,-2.091,1.551,1.641,1.309,.291,R,.138)
    b(0,-2.71,2.443,1.397,.29,.97,"patch:leather" if wheels else W,.134)
    if wheels:
        line([(0,-2.091,.21),(0,-2.091,1.429),(0,-2.72,1.601),(0,-2.72,2.386)],.179,M)
        for i in range(5):
            a=2*pi*i/5
            x,y=.972*sin(a),-2.091-.972*cos(a)
            line([(0,-2.091,.533),(x,y,.274)],.085,F)
            orb(x,y,.173,.173,.157,.173,M,7)
    else:
        for s in S2:
            for t in S2:
                line([(s*.708,-2.091+t*.556,.055),(s*.536,-2.091+t*.442,1.489)],.111,D)
            line([(s*.515,-2.497,1.466),(s*.515,-2.815,2.879)],.097,W)


def radar():
    desk("lagoon:paint",F)
    chair(True)
    b(0,0,4.454,7.065,2.592,2.793,"patch:paint",.38)
    b(0,-1.245,4.443,6.736,.347,2.564,"shell:paint",.123)
    with at((-.341,-1.426,4.623)):
        disc(0,0,0,1.604,.447,M,28,UPRIGHT,.091)
        disc(0,-.24,0,1.37,.083,"g_mint",32,UPRIGHT)
        for r in (.46,.886,1.31):
            circle(0,-.289,0,r,.026,J,24)
        for i in range(12):
            a=pi*i/6
            line([(0,-.291,0),(1.318*sin(a),-.291,1.318*cos(a))],.012,J,4)
            b(1.224*sin(a),-.301,1.224*cos(a),.047,.036,.141,K,0,(0,i*30,0))
        face([(0,0),(.773,1.033),(1.19,.51)],-.321,.021,"g_yellow",0)
        for x,z in ((-.51,-.59),(.63,.351),(-.294,.81)):
            rivet(x,-.327,z,.067,"g_warm")
    for i in range(3):
        x=1.707+.57*i
        b(x,-1.46,3.766,.386,.176,.761,M)
        line([(x,-1.555,3.612),(x,-1.91,4.125)],.058,F)
        orb(x,-1.91,4.127,.176,.176,.176,"red:paint")
    b(2.242,-1.451,5.083,1.72,.18,.773,M)
    b(2.242,-1.548,5.083,1.5,.035,.595,C,.012)
    for i in range(7):
        b(1.649+.2*i,-1.579,5.227,.041,.035,.134,K,0)
    line([(2.22,-1.586,4.854),(2.591,-1.59,5.192)],.027,"red:paint")
    for z in (4.46,5.147):
        rivet(-2.729,-1.491,z,.259,M)
        rivet(-2.729,-1.56,z,.168,"g_yellow")
    for i in range(5):
        rivet(-3.074+.229*i,-1.46,3.628,.097,M)
    for s in S2:
        for i in range(6):
            b(3.53*s,.09,3.721+i*.23,.072,1.165,.092,M,.019)
    b(0,1.291,4.407,4.97,.117,1.912,M)
    for i in range(8):
        b(-1.687+i*.486,1.371,4.423,.191,.101,1.283,K,.027)
    disc(2.227,0,6.144,.252,1.008,M)
    with at((2.233,0,6.447),(24,46,0)):
        lathe([(0,-.131),(.566,-.062),(1.004,.261),(1.211,.651),(1.121,.737),(.971,.446),(.54,.177),(0,.104)],
              ["hullred:paint"]*4+[C]*3,n=17)
        disc(0,0,.73,.083,1.356,F,8)
        orb(0,0,1.39,.205,.205,.205,"red:paint")


def tea():
    disc(0,0,1.102,.298,2.14,D)
    for i in range(4):
        with at(rot=(0,0,90*i)):
            line([(0,0,.822),(.442,0,.461),(1.09,0,.43),(1.32,0,.182)],[.316,.282,.243,.192],W,8)
            orb(1.29,0,.182,.27,.26,.19,T)
    disc(0,0,2.065,2.241,.193,W,24)
    spin([(2.431,1.285),(2.484,1.377),(2.413,2.078),(2.314,2.229),(.055,2.232)],
         "cream:cloth",56,lambda a,i,z:(.062*cos(14*a),.083*cos(14*a) if i<2 else 0))
    for i in range(28):
        with at(rot=(0,0,i*360/28)):
            for side in S2:
                ico((side*.082,-2.424,1.731),(.049,.086,.109),"tarp:cloth",1,rot=(0,side*38,0))
            circle(0,-2.465,1.424,.107,.026,"tarp:cloth",7)
    with at((-1.221,-.05,2.221),(0,0,-47)):
        lathe([(0,0),(.511,.02),(.746,.213),(.878,.624),(.742,1.013),(.493,1.211),(0,1.215)],C,n=18)
        disc(0,0,1.231,.519,.112,"patch:ceramic")
        orb(0,0,1.371,.163,.163,.147,"hullred:ceramic")
        line([(.604,0,.397),(.981,0,.618),(1.097,0,1.157),(1.414,0,1.423)],[.236,.199,.121,.099],C,9)
        circle(-.833,0,.815,.413,.093,"patch:ceramic",12)
        for i in range(6):
            a=pi*i/3
            orb(.184*sin(a),-.855,.667+.182*cos(a),.116,.062,.124,"patch:ceramic",7)
        rivet(0,-.891,.665,.105,G)
        for s in S2:
            orb(s*.483,-.699,.538,.105,.055,.207,U,8,(0,45*s,s*31))
    with at((1.12,-.149,2.236)):
        lathe([(0,0),(.655,.011),(1.136,.165),(1.16,.232),(.61,.129),(0,.119)],"patch:ceramic",n=18)
        lathe([(0,.111),(.517,.14),(.85,.544),(.963,1.163),(.978,1.389),(.86,1.389),(.758,.666),(0,.484)],
              [C,C,C,"patch:ceramic",G,C,C],n=22)
        disc(0,0,1.201,.866,.048,"trunk:food",20)
        circle(1.043,0,.862,.414,.108,C)
        for i in range(4):
            orb(.342*cos(2*i),.367*sin(2*i),1.235,.189,.079,.023,U,7,(0,0,75*i))


def quiet():
    stone, hair, shade = "tarp:carved", "tarpD:carved", "greyrockD:stone"
    for z,w,h in ((.15,5,.3),(.61,4.73,.66),(1.05,4.98,.25)):
        b(0,0,z,w,w,h,H,.072)
    def folds(a,i,z):
        return (.262*sin(9*a+.28*z)+.055*cos(5*a))*(5.25-z)/4,.053*cos(9*a)*max(0,2-z)
    spin([(2.1,1.12),(2.14,1.34),(1.86,2.21),(1.62,3.75),(1.84,4.28),
          (1.45,4.87),(.76,5.22)],stone,48,folds,deep=.78)
    # A single rounded cap with swept locks framing the cheeks.
    orb(0,.32,6.15,1.82,1.35,1.52,hair,14)
    orb(0,.4,7.53,.79,.71,.58,hair,14)
    orb(0,-.56,6.05,1.48,1.11,1.21,L,21)
    for s in S2:
        line(curve([(-.18,-1.16,7.04),(s*.64,-1.16,7.12),(s*1.45,-.74,6.65),
                    (s*1.58,-.28,6.04),(s*1.34,.1,5.59)],2),
             [.16,.24,.3,.32,.36,.36,.37,.33,.23],hair,7)
        orb(s*1.31,-.92,5.88,.225,.22,.31,L,7)
        sweep([(s*.56+.472*cos(i*pi/8),-1.701,6.23+.435*sin(i*pi/8)) for i in range(16)],
              .047,shade,4,closed=True)
        line([(s*1.02,-1.69,6.2),(s*1.39,-.73,6.2)],.045,shade,4)
        line([(s*(.56+.25*t),-1.62+.104*t,6.21+.105*(1-t*t)) for t in (-1,-.5,0,.5,1)],.046,shade,4)
    for s in S2:
        line(curve([(s*.12,-1.21,7.1),(s*.69,-1.35,7.16),(s*1.25,-1.1,6.91),
                    (s*1.58,-.74,6.87)],3),[.04,.06,.08,.1,.12,.13,.12,.11,.08,.035],stone,6)
    line([(-.11,-1.7,6.24),(.11,-1.7,6.24)],.043,shade,4)
    orb(0,-1.64,5.99,.206,.221,.176,L,9)
    line([(t*.51,-1.615+.065*t*t,5.64+.143*t*t) for t in (-1,-.66,-.33,0,.33,.66,1)],.04,shade,5)
    with at((.69,-1.48,3.82),(7,16,-9)):
        b(0,0,0,1.49,.39,1.83,L,.035)
        for s in S2:
            b(0,.23*s,0,1.59,.1,1.95,H,.035)
        b(-.72,0,0,.2,.58,1.94,hair,.073)
        b(-.53,-.29,0,.048,.045,1.83,stone,0)
    line([(1.22,0,4.4),(1.68,-.54,3.97),(1.79,-1,3.36),(1.36,-1.68,3.24)],
         [.55,.57,.55,.5],stone,9)
    orb(.98,-1.85,3.2,.55,.33,.33,L,9)
    line([(1.11,-1.97,3.32),(.59,-2.03,3.53)],.121,L,6)
    line([(-1.27,0,4.32),(-1.67,-.69,3.84),(-1.61,-1.25,3.72),(-.85,-1.69,4.49)],
         [.58,.62,.61,.51],stone,9)
    line([(-.88,-1.69,4.46),(-.31,-1.78,5.01)],[.37,.269],L,8)
    orb(-.23,-1.79,5.01,.36,.29,.4,L,9)
    line([(-.12,-1.86,5.07),(-.045,-1.73,5.61),(0,-1.693,5.74)],[.155,.117,.079],L,8)
    for i in range(3):
        orb(-.05,-2.01,4.89+i*.124,.215,.113,.094,L,6)
    for x,y,z in ((1.55,-1.19,1.22),(-1.26,-1.52,1.21),(-1.67,-.73,4.244),(0,1.66,1.19)):
        for i in range(4):
            ico((x+.19*i-.3,y+.077*sin(i),z+.06*cos(i)),(.31,.29,.176),"moss:leaf",1)



def lion():
    fur,mane="crust:fur","trunk:fur"
    # Low, rolled music-box shell and a plump piped velvet pad.
    spin([(2.47,.24),(2.59,.33),(2.49,.46),(2.49,1.18),(2.57,1.26),(2.48,1.35)],R,22)
    for z in (.34,1.25):
        spin([(2.56,z-.086),(2.63,z-.054),(2.63,z+.05),(2.56,z+.087)],G,20)
    for i in range(8):
        with at(rot=(0,0,i*45)):
            line([(.74*cos(j*pi/6),-2.502+.113*cos(j*pi/6)**2,.41+.61*sin(j*pi/6))
                  for j in range(7)],.044,G,4)
            ico((0,-2.52,1.045),(.087,.072,.094),G,1)
            if i%2:
                face([(-.5,.39),(.5,.39),(.45,.67),(.26,.84),(0,.92),(-.26,.84),(-.45,.67)],
                     -2.42,.085,"tan:paint",0)
    for s in S2:
        for t in S2:
            orb(1.56*s,1.39*t,.169,.34,.34,.174,G,7)
    orb(0,0,1.32,2.46,2.46,.393,"patch:velvet",13)
    # Turn the double bow into the viewing plane and compensate for the fitted height.
    line([(2.4,0,.82),(3.06,0,.82)],.13,G,8)
    with at((3.13,0,.82),scale=(1,1,.72)):
        for s in S2:
            circle(0,0,s*.355,.338,.121,G,15)
    orb(.28,.47,1.929,1.816,1.385,.597,fur,11)
    orb(1.314,-.26,1.906,.815,.97,.571,fur,9)
    line(curve([(1.63,.43,1.95),(2.01,-.56,1.84),(1.58,-1.15,1.72),
                (.59,-1.6,1.698)],3),.143,fur,6)
    orb(.57,-1.662,1.74,.47,.241,.194,mane,8,(0,-13,21))
    with at((-.864,-.524,2.102),(9,-21,9),(1.05,1,.65)):
        orb(0,0,0,1.19,.93,1.15,mane,10)
        for i in range(11):
            a=2*pi*i/11
            orb(.93*sin(a),-.44,.88*cos(a),.361,.483,.52,mane,7,(0,360*i/11+34,0))
        orb(0,-.819,.052,.837,.605,.785,fur,12)
        for s in S2:
            orb(s*.682,-.897,.642,.251,.17,.26,fur,8)
            orb(s*.682,-1.036,.642,.14,.072,.143,mane,7)
            orb(s*.176,-1.339,-.199,.287,.215,.228,"cream:fur",9)
            line([(s*.14,-1.422,.197),(s*.313,-1.383,.104),(s*.519,-1.276,.189)],.039,K,5)
        orb(0,-1.537,-.045,.151,.104,.12,K,8)
    for x in (-1.21,-.216):
        orb(x,-1.58,1.701,.407,.481,.192,fur,7)
        for j in (-1,0,1):
            orb(x+j*.19,-1.891,1.68,.145,.194,.135,fur,6)



def office():
    desk(W,G)
    chair(False)
    for s in S2:
        for i in range(11):
            x=s*(.667+.306*i)
            z=2.969-.715*sin(pi*i/10)
            with at((x,-1.656,z),(0,s*32*cos(pi*i/10),0),(1.63,1,1)):
                circle(0,0,0,.144,.044,("pink:paper","bus:paper","teal:paper")[i%3],8,(90 if i%2 else 42,0,0))
    b(.134,.847,3.319,.914,.774,.581,J,.036)
    b(.134,.847,3.601,.975,.821,.125,"hullred:paper",.023)
    b(.134,.847,3.358,.146,.852,.638,"bus:cloth",.014)
    for i,m in enumerate(("pink:paper","marine:paper")):
        x=-3.196+i*.762
        cyl((x,0,3.59),.4,1.051,m,n=12,r2=.033,b=.008)
        orb(x,0,4.141,.124,.124,.124,G,7)
        for a in range(5):
            orb(x+.217*sin(2*a),-.201,3.398+.16*(a%3),.059,.064,.065,"yellow:paper",6)
    disc(-.791,0,3.259,.836,.121,C,18)
    disc(-.791,0,3.126,.304,.147,G)
    disc(-.791,0,3.642,.763,.721,"pink:food",18)
    for i in range(14):
        a=i*pi/7
        orb(-.791+.663*cos(a),.663*sin(a),3.963,.151,.151,.159,"cream:food",7)
    for x in (-1.106,-.793,-.479):
        disc(x,0,4.22,.059,.516,R,7)
        orb(x,0,4.579,.079,.079,.162,"g_warm",7)
    for i,m in enumerate(("pink:plastic","yellow:plastic","blue:plastic")):
        x=1.526+.746*i
        z=4.996+.598*(i%2)
        line([(2.224,.605,3.044),(x,.599,z-.53)],.023,"cream:cloth",4)
        orb(x,.599,z,.479,.493,.631,m,11)
    cyl((3.357,0,3.34),.223,.581,J,n=10,r2=.302)
    for i in range(5):
        line([(3.357,0,3.328),(3.119+i*.119,0,3.833+i*.061)],.047,("red:paint","blue:paint",G)[i%3],5)



def hoard():
    b(0,.7,1.554,6.861,3.72,2.832,W,.143)
    for i in range(4):
        b(0,-1.174,.692+.603*i,6.733,.113,.568,W if i%2 else T,.027)
    for z in (.351,2.886):
        b(0,.7,z,7.135,4.032,.452,M,.085)
    for s in S2:
        for t in S2:
            b(3.217*s,.7+t*1.791,1.581,.523,.572,2.779,M)
            for z in (.361,2.846):
                b(3.243*s,.7+t*1.826,z,.713,.637,.629,G)
        for z in (.366,2.842):
            rivet(3.247*s,-1.47,z,.129,"copper:metal")
    b(0,-1.432,2.676,1.337,.322,1.244,G,.117)
    rivet(0,-1.623,2.784,.218,D)
    b(0,-1.627,2.481,.208,.07,.397,D)
    with at((0,2.489,2.998),(21,0,0)):
        for i in range(5):
            b(0,-.073*i,.32+i*.58,6.996,.427,.602,W if i%2 else D,.048)
        for x in (-3.178,0,3.178):
            b(x,-.117,1.502,.465,.724,3.118,M)
            b(x,-.207,2.946,.625,.825,.466,G)
            rivet(x,-.667,2.905,.127,M)
        b(0,-.268,2.96,7.062,.42,.315,T)
    rr=random.Random(37)
    for i in range(48):
        a=i*2.39996
        r=math.sqrt(i/48)
        x,y=2.834*r*cos(a),.5+1.441*r*sin(a)
        disc(x,y,3.162+.563*(1-r*r),.473,.173,G if i%3 else "gold:metal",9,rot=(i%4*7,i%3*8,i*31),edge=0)
    orb(0,.54,3.085,3.12,1.72,.482,"brass:metal",12)
    for i in range(59):
        x=rr.uniform(-5.62,5.62)
        y=rr.uniform(-3.807,-1.874) if abs(x)<4 else rr.uniform(-3.017,2.433)
        for j in range(1 if i%8 else 4):
            disc(x,y,.092+.18*j,.435,.184,"gold:metal" if i%2 else G,9,edge=0)
    for x,y,z,m in ((-1.26,-.067,3.891,"red:plastic"),(1.587,-.392,3.729,"blue:plastic"),(2.95,-3.36,.44,"green:plastic"),(-2.968,-2.877,.41,"violet:plastic")):
        lathe([(0,-.394),(.611,.033),(.407,.314),(0,.314)],m,(x,y,z),(13,12,22),7,angle=20)


def carton():
    for s in S2:
        b(.886*s,0,.589,.052,1.552,1.178,PAPER,.012)
        b(0,.764*s,.589,1.803,.049,1.178,PAPER,.011)
        b(0,.793*s,.59,.307,.02,1.169,"bus:paper",.003)
        with at((0,s*.764,1.173),(s*10,0,0)):
            b(0,s*.309,0,1.802,.629,.046,PAPER,.011)
            b(0,s*.309,.028,.307,.632,.019,"bus:paper",.003)
            for i in range(18):
                b((i-8.5)*.093,s*.626,0,.046,.009,.019,"trunk:paper",0)
        with at((.885*s,0,1.168),(0,-s*22,0)):
            b(s*.289,0,0,.598,1.47,.053,PAPER,.012)
    b(0,0,.043,1.79,1.512,.086,PAPER)
    # A compressed lower layer supports the loose folds above it.
    ico((0,0,.357),(.816,.687,.317),"tarp:paper",2,.031,1.9,angle=20,flat=True)
    for i in range(7):
        a=i*2.399
        ico((.397*sin(a),.29*cos(a),.555+i*.055),(.34,.277,.419),"shell:paper",2,.19,1.98,angle=18,flat=True)


def parcel():
    # The wrapper itself carries the corner creases. Layers share the box surface.
    kraft,fold,twine="crust:paper","tan:paper","cream:canvas"
    b(0,0,.858,2.09,2.008,1.676,kraft,.056)
    for side in S2:
        with at(rot=(0,0,90*side)):
            for top in S2:
                rows=[]
                for i in range(9):
                    u=(i-4)/4
                    z=.86+top*(.72*abs(u)-.13+.048*sin(u*4))
                    rows.append([(u*.98,-1.039, .86+top*.777),
                                 (u*.98,-1.058,.86+top*.714),
                                 (u*.98,-1.046,(z+.86+top*.73)/2),
                                 (u*.98,-1.063+.007*sin(i),z+top*.047),
                                 (u*.98,-1.052,z)])
                sheet(rows,.016,kraft)
            for s in S2:
                line([(s*.94,-1.039,.23),(s*.83,-1.056,.52),(s*.69,-1.048,.64)],
                     [.005,.012,.002],fold,3)
        with at(rot=(0,0,90+90*side)):
            # Corrugate the continuous front skin along diagonal compression folds.
            rows=[]
            for i in range(9):
                u=(i-4)/4
                row=[]
                for j in range(9):
                    v=(j-4)/4
                    f=max(0,abs(u)+abs(v)-.64)
                    crease=.039*f*math.exp(-65*(abs(u)-abs(v))**2)
                    roll=.02*max(abs(u),abs(v))**14                                      # more, and the box shows through
                    row.append((u*1.027,-1.054+roll+crease-.015*sin(8*u+5*v)*f,.858+v*.823))
                rows.append(row)
            sheet(rows,.014,kraft)
    for angle in (0,90):
        with at(rot=(0,0,angle)):
            # Two twisted strands following the same rounded corners.
            path=[]
            for y,z,a in ((-.93,.136,180),(-.93,1.57,90),(.93,1.57,0),(.93,.136,-90)):
                for j in range(4):
                    t=rad(a+90-30*j)
                    path.append(Vector((0,y+.144*cos(t),z+.144*sin(t))))
            for s in S2:
                rope=[]
                for i,p in enumerate(path):
                    q=path[(i+1)%len(path)]
                    outward=(q-p).cross(Vector((1,0,0))).normalized()
                    steps=1 if i%4!=3 else 11
                    for j in range(steps):
                        t=j/steps
                        a=(i//4*14+min(3,i%4)+j)*pi/2
                        rope.append(p.lerp(q,t)+s*.014*(Vector((cos(a),0,0))+outward*sin(a)))
                sweep(rope,.029,twine,3,closed=True)
    for s in S2:
        line(curve([(0,0,1.779),(s*.29,.21,1.891),(s*.526,.263,1.938),(s*.565,.048,1.88),
                    (s*.27,-.04,1.792),(0,0,1.777),(-s*.36,-.397,1.726)],3),.044,twine,5)
    orb(0,0,1.78,.131,.119,.094,twine,9)
    with at((0,-1.083,1.414),(90,0,0)):
        spin([(.225,-.039),(.287,.011),(.273,.091),(.223,.107)],"hullred:plastic",27,
             lambda a,i,z:.017*cos(9*a))
        circle(0,0,.107,.195,.021,"darkred:plastic",18,(0,0,0))
        disc(0,0,.106,.168,.016,"hullred:plastic",16,edge=0)



def bench():
    b(0,0,2.824,6,3,.352,W,.061)
    b(0,0,.516,5.754,2.778,.282,D)
    for s in S2:
        for t in S2:
            b(2.634*s,1.173*t,1.445,.362,.414,2.674,M)
            for z in (.15,2.82):
                b(2.634*s,1.173*t,z,.601,.632,.3,"bus:paint",.041)
                if t<0:
                    rivet(2.634*s,-1.497,z,.075,F)
    for z in (1.133,2.141):
        b(-1.461,0,z,1.797,2.338,.921,J)
        line([(-1.743,-1.144,z),(-1.699,-1.338,z+.077),(-1.241,-1.338,z+.077),(-1.192,-1.144,z)],.061,F,5)
    b(.212,0,1.1,1.188,2.014,.877,"bus:paint")
    b(.212,0,1.553,1.281,2.139,.156,"mustard:paint",.031)
    b(.212,-1.021,1.321,.578,.065,.169,D,.015)
    for s in S2:
        b(2.689*s,-1.457,2.823,.608,.122,.337,"bus:paint",.028)
        rivet(2.689*s,-1.533,2.823,.083,F)
    b(1.62,0,1.336,1.334,2.084,1.315,D)
    b(1.62,0,1.812,1.418,2.179,.17,F)
    b(1.62,-1.116,1.594,.26,.129,.385,M)
    for i in range(4):
        b(0,1.32,3.25+.48*i,5.25,.26,.476,W,.032)
    for s in S2:
        b(2.552*s,1.282,4,.223,.376,2,J)
    b(0,1.282,4.895,5.254,.378,.21,J)
    for i in range(5):
        x=(i-2)*.839
        rivet(x,1.088,4.512,.087,G)
        if i==0:
            line([(x,.979,3.365),(x,.979,4.494)],.091,T,8)
            disc(x,.951,4.444,.156,.672,M,9,(0,90,0))
        elif i==1:
            line([(x,1,3.599),(x,1,4.318)],.084,F)
            for s in S2:
                line([(x-.163,1,3.949+s*.647),(x-.119,1,3.949+s*.437),(x,1,3.949+s*.35),
                      (x+.133,1,3.949+s*.437),(x+.163,1,3.949+s*.647)],.061,F,5)
        elif i==2:
            for s in S2:
                line([(x+.167*s,1,3.44),(x+.115*s,1,3.795),(x,1,4.105)],.067,"red:rubber")
                line([(x,1,4.105),(x-.106*s,1,4.488)],.055,F)
        elif i==3:
            disc(x,1,4.363,.113,.501,"bus:paint",8)
            disc(x,1,3.852,.036,.571,F,6)
        else:
            b(x,.985,4.128,.555,.263,.591,M,.081)
            rivet(x,.842,4.128,.198,G)
    b(0,-.264,3.019,2.56,1.482,.038,J,.014)
    b(0,-.264,3.041,2.37,1.297,.017,T,.006)
    b(-2.213,-.38,3.123,1.11,.814,.244,J)
    for s in S2:
        b(-2.219+s*.306,-.38,3.421,.274,.71,.624,M)
        b(-2.219+s*.306,-.38,3.699,.324,.756,.126,F)
    line([(-1.649,-.38,3.404),(-2.918,-.38,3.404)],.093,F)
    line([(-2.879,-.38,3.689),(-2.879,-.38,3.131)],.049,M)
    for i in range(4):
        b(1.86+(i%2)*.454,-.61+(i//2)*.572,3.166,.428,.553,.33,J)
        b(1.86+(i%2)*.454,-.61+(i//2)*.572,3.335,.337,.443,.024,"darkgreen:paint",.01)


def clock():
    b(0,0,.149,1.459,1.244,.298,M,.049)
    b(0,0,.753,.705,.753,1.285,M)
    for s in S2:
        disc(.537*s,0,.32,.126,.109,F,8)
    b(0,0,1.433,1.159,1.249,.783,M,.097)
    b(0,-.667,1.428,.964,.136,.509,F)
    for x in (-.424,.424):
        for z in (1.236,1.616):
            rivet(x,-.746,z,.043,G)
    b(0,-.745,1.453,.802,.068,.121,K,.016)
    disc(0,0,2.543,.944,1.094,M,28,UPRIGHT,.084)
    disc(0,-.573,2.543,.887,.193,J,28,UPRIGHT)
    disc(0,-.685,2.543,.741,.071,C,28,UPRIGHT)
    for i in range(12):
        a=i*pi/6
        b(.61*sin(a),-.731,2.543+.61*cos(a),.045,.037,.167 if i%3==0 else .113,D,.008,(0,i*30,0))
    for a,r in ((-52,.427),(55,.569)):
        line([(0,-.766,2.543),(r*sin(rad(a)),-.766,2.543+r*cos(rad(a)))],[.072,.036],M,7)
    rivet(0,-.817,2.543,.118,G)
    disc(.652,0,1.44,.276,.342,F,12,(0,90,0))
    line([(.792,0,1.427),(1.349,-.29,2.139)],.075,F,8)
    orb(1.349,-.29,2.139,.167,.167,.167,"bus:paint",10)


def fitted(name, build):
    """Fit the complete assembly once, preserving shared pivots and correcting normals."""
    def make():
        build()
        points=np.array([tuple(v) for vs,*_ in TRIS for v in vs])
        lo,hi=points.min(0),points.max(0)
        origin=Vector(((lo[0]+hi[0])/2,(lo[1]+hi[1])/2,lo[2]))
        scale=Vector(BOOK[name]["size"]/(hi-lo))
        for i,(vs,ns,m,g) in enumerate(TRIS):
            TRIS[i]=([(p-origin)*scale for p in vs],
                     [Vector(tuple(n[j]/scale[j] for j in range(3))).normalized() for n in ns],m,g)
        return {"ground":0,"reach":1.3}
    return make


if __name__ == "__main__":
    builders = {
        "FindCrystalBall": crystal, "FindLaundryChute": chute, "FindSpoonTunnel": tunnel,
        "FindActualExit": exit_door, "FindSecretStair": stair, "FindStarRadar": radar,
        "FindTeaLeaves": tea, "FindQuietRoom": quiet, "FindLionLullaby": lion,
        "FindOfficeParty": office, "FindCavernHoard": hoard, "TaskBox": carton,
        "TaskParcel": parcel, "TaskBench": bench, "TaskClock": clock, **traps.MODELS,
    }
    run({n: fitted(n, fn) for n, fn in builders.items()})
