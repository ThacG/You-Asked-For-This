"""Fossil mount, living proportions of the whale, matching suspension points."""
def rex():
    plinth(33,13,1.55)
    for i in range(15):
        x=i%5*5.45-10.9+u(-.87,.87)
        y=i//5*3.33-3.33+u(-.46,.46)
        ico((x,y,1.93),(u(3.34,4.66),u(2.33,3.07),u(1.19,1.98)),rnd.choice(['tslateD:stone','tcorn:stone','tironL:stone']),2,.24,seed=i,flat=True)
    for i in range(17):
        x=u(-14,14)
        y=rnd.choice(sides)*u(3.3,5.2)
        ico((x,y,u(1.61,2.23)),(u(.68,1.97),1.14,u(.57,1.44)),rnd.choice(['tcorn:stone','tslateD:stone']),1,.21,seed=i,flat=True)
    for s in sides:
        for x in (-14,-7,0,7,14):
            disk(x,s*6.24,2.74,.109,2.57,G,8)
            disk(x,s*6.24,1.71,.34,.39,D,8,.21)
            orb((x,s*6.24,4.06),.235,G,6)
        line((-14,s*6.24,4),(14,s*6.24,4),.098)
        line((14*s,-6.24,4),(14*s,6.24,4),.098)
        for t in sides:
            disk(s*14.85,t*4.8,2.07,.51,1.26,N,8,.75)
            disk(s*14.85,t*4.8,2.73,.64,.17,L,8)
    # A slightly turned head presents the openings in both cheeks.
    with at((-10.55,-1.43,22.1),(0,6,18)):
        brain=S.join(S.ball((.7,0,.33),(2.03,1.91,2.16)),S.ball((-1.88,0,.1),(3.28,1.38,1.29)),S.block((-1.63,0,-.45),(6.76,2.75,1.32),.52),
                     *[S.ball((.23,s*1.42,1.45),(1.19,.69,.89)) for s in sides],k=.44)
        voids=[S.ball((x,0,z),(w,3.7,h),(0,a,0)) for x,z,w,h,a in [(-4.06,.18,.47,.39,-19),(-2.19,.26,1.06,.72,-12),(-.06,.72,.68,.92,-16),(1.51,.35,.42,1.02,18)]]
        skull=S.cut(brain,*voids,S.block((-1,0,-1.47),(7.9,1.91,1.83),.42),k=.12)
        S.sculpt(skull,(-5.6,-2.45,-2.35),(3.2,2.45,2.98),B,3330,104)
        for s in sides:
            y=s*1.21
            arc([(-1.19,y,.95),(-.64,y*1.47,1.83),(.34,y*1.65,1.86),(1.24,y*1.47,1.09),(1.87,y,-.79)],.24,B,7)
            arc([(-2.42,y,-.94),(-.87,y*1.31,-.93),(.63,y*1.45,-.61),(1.97,y,-1.39)],.21,A,6)
            arc([(1.64,y,-.34),(2.04,y,-1.41),(.28,y,-2.47),(-2.35,y,-4.24),(-3.87,y*.58,-4.9),(-4.03,0,-4.89)],.39,B,9)
            arc([(1.86,y,-1.28),(.44,y,-1.71),(-.83,y,-2.82)],.23,B,7)
            for j in range(12):
                x=-4.69+j*.424
                h=.46+.39*sin(j*.28)+u(-.12,.12)
                sweep([(x,y,-.76),(x,y,-1.18),(x+.13,y*.94,-1.1-h)],[.172,.158,.016],I,7)
                if j<10:
                    z=-4.92+j*.265
                    x=-3.94+j*.41
                    sweep([(x,y*min(1,.64+.17*j),z),(x+.09,y*.95,z+.36),(x+.21,y*.96,z+.72)],[.154,.115,.015],I,6)
    # Vertebrae follow an S curve with a high counterbalancing tail.
    spine=curve([(-9.41,-1,22),(-7.65,-.5,20.92),(-6.51,0,18.58),(-3,0,17.76),(1,0,17.43),(4,.27,16.95),(7,.72,15.47),(10,1.43,14.25),(13,1.74,14.1),(15.78,1.38,15.57),(17,-.65,17.7)],4)
    sweep(spine,[.47*(1-.84*(i/40)**2) for i in range(41)],A,6)
    for i,(x,y,z) in enumerate(spine):
        r=.94*(1-.88*(i/40)**2.5)
        ico((x,y,z),(.71*r+.19,.91*r,.77*r),B,1)
        sweep([(x,y,z+.28*r),(x+.18*r,y,z+1.11*r),(x+.47*r,y,z+1.55*r)],[.39*r,.3*r,.17*r],B,5)
        if i>=19:
            line((x,y,z-.23*r),(x+.64*r,y,z-1.38*r),[.31*r,.045],B,5)
    def bone(a,b,r):
        p,q=Vector(a),Vector(b)
        sweep([p,p.lerp(q,.12),p.lerp(q,.53),p.lerp(q,.88),q],[r*.82,r,r*.58,r*.98,r*.8],B,9)
        for v in (p,q): ico(v,(r,r*1.09,r*.84),B,2 if r>.45 else 1)
    for s in sides:
        for j in range(10):
            x=-6.53+j*.845
            w=2.06+1.45*sin(j*.324)
            z=18.4-.17*j
            h=3.9+2.54*sin(j*.34)
            pts=curve([(x,0,z),(x-.12,s*w*.69,z-.27),(x+.1,s*w,z-h*.34),(x+.75,s*w*.85,z-h*.78),(x+1.19,s*w*.38,z-h)],3)
            sweep(pts,[.33-.195*i/(len(pts)-1) for i in range(len(pts))],B,7)
        # Pelvis, femur, fibula, elevated hock and three articulated toes.
        y=s*2.06
        hip=(2.8,y,15.97)
        knee=(.72+s*1.33,y*1.29,11.79)
        heel=(3.42+s*2.24,y*1.48,7.66)
        foot=(2.3+s*3.63,y*1.55,4.48)
        ico((2.76,y*.74,16.67),(2.62,1.04,1.32),B,2,.12,rot=(0,12,0))
        arc([(4.35,y*.62,16.58),(2.1,y*.82,15.2),(.77,y*.58,12.94)],.43,B)
        bone(hip,knee,1.04)
        bone(knee,heel,.78)
        arc([knee,(knee[0]+1.21,y*1.67,9.99),heel],.24,A)
        bone(heel,foot,.59)
        ico((foot[0]-1,foot[1],2.71),(3.59,2.12,1.17),'tcorn:stone',2,.2,seed=s+2,flat=True)
        for j in (-1,0,1):
            x,y0,z=foot
            tip=(x-2.31+.58*abs(j),y0+j*1.15,4.14)
            bone(foot,tip,.36)
            sweep([tip,(tip[0]-.53,tip[1]+j*.22,4.13),(tip[0]-.91,tip[1]+j*.36,3.62)],[.34,.25,.024],I,7)
        shoulder=(-6.32,2.03*s,15.65)
        arc([(-3.82,s*3.04,17.13),shoulder,(-5.08,s*2.59,14.72)],.37,B)
        elbow=(-5.48,s*2.49,13.49)
        hand=(-7.16,s*2.84,12.56+s*.35)
        bone(shoulder,elbow,.42)
        bone(elbow,hand,.3)
        for j in sides:
            x,y,z=hand
            arc([hand,(x-.56,y+.29*j,z-.05),(x-.88,y+.34*j,z-.52),(x-.67,y+.35*j,z-.93)],.134,I,5)
models['RexSkeleton']=rex
