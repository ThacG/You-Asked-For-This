"""Grand hall, stair collision uses the same stations as the tread mesh."""
def stairs():
    b(0,9,11.82,33,8,.36,C,.055)
    for s in sides:
        b(s*10.51,9,10.88,12,8,1.78,C,.07)
        # Elliptical stone arch above the clear rectangle.
        for i in range(9):
            a=i*pi/18
            v=a+pi/18
            def corner(t,r):
                return s*(4.48+r)*cos(t),10+(1.32+r)*sin(t)
            plate([corner(a,0),corner(v,0),corner(v,.52),corner(a,.52)],.58,C if i%2 else 'tstoneL:carved',(0,5.09,0),(90,0,0),0)
        plate([(s*4.5*cos(t),10+1.32*sin(t)) for t in np.linspace(0,pi/2,10)]+[(0,11.75),(s*4.5,11.75)],8,C,(0,13,0),(90,0,0),0)
    for s in sides:
        b(s*10.5,9,5,12,8,10,C,.1)
        b(s*5.22,4.94,5,1.4,.37,10,C,.08)
        for z in (.46,9.56):
            b(s*5.29,4.89,z,1.53,.52,.84,'tstone:carved',.073)
        for t in sides:
            rail=[]
            for x,y,h in steps():
                if x*s<0: continue
                q=x+t*5.09
                rail.append((q,y,h+3.14))
                lathe([(0,0),(.25,0),(.13,.68),(.13,2.68),(.24,3.18),(0,3.18)],G,(q,y,h),n=4)
            sweep(rail,.19,G,6)
        for x,y,h in steps():
            if x*s<0: continue
            b(x,y,(h-.07)/2,11,1.5,h-.07,C)
            b(x,y,h-.036,7.98,1.5,.072,R)
            b(x,y-.749,h-.51,7.98,.033,.98,R)
            for t in sides:
                b(x+t*3.82,y,h-.024,.17,1.5,.048,G)
                b(x+t*3.82,y-.773,h-.5,.17,.05,.99,G)
                b(x+5.08*t,y,h+.23,.83,1.5,.57,C)
        for x,y,h in [(s*6,-12.19,1),(s*16,-12.19,1),(s*6,5.87,12),(s*16,5.87,12)]:
            b(x,y,h+1.34,1.54,1.58,2.85,C,.12)
            for z in (.19,2.66): b(x,y,h+z,1.84,1.62,.39,G)
            orb((x,y,h+3.39),.61,G,8)
        b(s*16,9.28,12.43,1,7.4,1,C,.06)
        line((s*16,5.8,15.1),(s*16,12.79,15.1),.17)
        for j in range(5): disk(s*16,6.7+1.45*j,13.91,.157,2.49,G,6)
    for i in range(-4,5): disk(i*1.22,5.87,13.56,.14,3.12,G,7)
    line((-6,5.87,15.14),(6,5.87,15.14),.18)
    b(0,5.87,12.24,12,1,.48,C,.04)

    b(0,4.61,11.7,.91,.28,.95,G,.08)
models['GrandStairs']=stairs

def roof():
    # A single glass skin, with the night sky above it, seen from below.
    def z(x): return 15.32-11.1*(x/39)**2
    def path(y,d): return [(x,y,z(x)+d) for x in np.linspace(-39,39,25)]
    for off,m in [(0,'glass'),(.32,'tblueD:paint')]:
        loft([[(x,-10,h),(x,10,h),(x,10,h+.17),(x,-10,h+.17)] for x,_,h in path(0,off)],m,64)
    for y in [-9.57,-5,0,5,9.57]:
        r=.4 if y%5 else .24
        sweep(path(y,-.23),r,IRON,8)
        sweep(path(y,-.55),.075,D,5)
        if y in (-9.57,0,9.57): sweep(path(y,.5)[::2],.25,IRON,5)
    for x in np.linspace(-39,39,15):
        b(x,0,z(x)+.05,.36,20,1.21,IRON,.06)
    for s in sides:
        b(39*s,0,3.99,2,20,1.11,IRON,.17)
        b(39*s,0,3.48,1.73,20,.22,G)
        for j in range(5):
            b(39*s,-9.6+j*4.8,1.81,1.55,.8,3.62,IRON,.08)
        for j in range(4):
            y=j*4.8-7.2
            sweep([(s*39,y+2.15*cos(a),.33+2.99*sin(a)) for a in np.linspace(0,pi,13)],.23,IRON,6)
            b(39*s,y,1.4,.45,4.6,2.8,'glass')
    orb((8,2.62,z(8)+.24),(1.83,1.83,.33),F,14)
    for i in range(45):
        x,y=u(-37,37),u(-9,9)
        ico((x,y,z(x)+.32),u(.116,.22),F,1)
def pillar(tall=False):
    h=44 if tall else 17
    lathe([(0,0),(2.25,0),(2.32,.17),(2.26,.57),(1.97,.71),(1.86,1.18),(2,1.33),(2,1.56),(0,1.56)],G,n=16)
    disk(0,0,h/2-.22,1.65,h-3.13,C,18,1.43,.085)
    lathe([(0,h-2.32),(1.6,h-2.32),(1.79,h-2.18),(1.64,h-1.95),(1.77,h-1.44),(2.15,h-.62),(0,h-.38)],G,n=16)
    b(0,0,h-.25,5,5,.5,G,.09)
    for i in range(8):
        with at(rot=(0,0,45*i)):
            sweep([(0,-1.56,h-2.07),(0,-1.92,h-1.27),(0,-2.12,h-.84)],[.095,.29,.36],G,6)
            cyl((0,-2.09,h-.94),.36,.68,D,(0,90,0),0,7)
            for t in sides: cyl((t*.35,-2.09,h-.94),.18,.05,G,(0,90,0),0,5)
def rail():
    b(0,0,.23,10,1,.46,C,.06)
    b(0,0,3.77,10,.55,.46,G,.09)
    for j in range(9):
        lathe([(0,.4),(.24,.4),(.11,1.34),(.13,2.74),(.24,3.62),(0,3.62)],G,((j-4)*1.16,0,0),n=5)
def reception(chair=True):
    # Faceted D-shaped desk with inset walnut panels and two brass reading lamps.
    for z,r,h,m in [(.21,7.77,.42,W),(.49,7.68,.14,G),(1.89,7.49,2.73,W),(3.26,7.63,.19,G),(3.56,7.99,.43,C)]:
        lathe([(0,-h/2),(r-.09,-h/2),(r,-h/2+.065),(r,h/2-.065),(r-.09,h/2),(0,h/2)],m,(0,0,z),n=24,scale=(1,.56,1))
    for i in range(12):
        a=i*pi/6
        x,y=7.49*sin(a),-4.19*cos(a)
        disk(x,y,1.87,.103,2.69,G,6)
        for z in (.79,3.06):
            p=[(7.52*sin(t),-4.22*cos(t),z) for t in np.linspace(a,a+pi/6,3)]
            sweep(p,.058,G,4)
    for x in (-5.47,5.47):
        lathe([(0,3.7),(.88,3.7),(.88,3.93),(.34,4.05),(.15,4.24),(.14,5.59),(1.21,5.59),(1.14,5.91),(.89,6.32),(.51,6.57),(.13,6.62),(.12,6.87),(0,6.87)],G,(x,-1,0),n=15)
        disk(x,-1,5.54,1.09,.14,L,12)
    if chair:
        b(0,1.77,4.38,3.82,1.3,2.52,'tbrownD:leather',.56)
        for x in (-.76,0,.76): orb((x,1.08,4.72),.108,D,6)
    disk(2.57,-2.69,3.86,.68,.24,W)
    orb((2.57,-2.69,4.03),(.55,.55,.44),G)
    disk(2.57,-2.69,4.49,.14,.18,D)
    b(-2.17,-2.89,4.11,2.08,.41,.83,W,.09)
    b(-2.17,-3.11,4.11,1.77,.09,.55,G,.03)
models.update(HallRoof=roof,MarbleColumn=pillar,PillarTall=lambda:pillar(True),GalleryRail=rail,ReceptionDesk=reception)
