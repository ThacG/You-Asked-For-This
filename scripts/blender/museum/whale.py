"""Long tapered flippers, ventral pleats and the paired flukes."""
def whale():
    # y, jaw line, half breadth, dorsal height, throat depth
    stations=[(-19,7.8,.52,.44,.5),(-18.52,7.87,1.94,.87,1.24),(-17,7.86,3.21,1.59,2.26),(-14,7.46,4.35,2.52,3.56),(-10,6.65,4.99,3.58,4.39),(-6,5.74,5.12,4.52,4.49),(-2,5.11,4.88,4.84,4.18),(2,4.71,4.31,4.48,3.18),(6,4.6,3.54,3.31,2.39),(9,5.29,2.51,2.32,1.84),(12,6.95,1.65,1.62,1.28),(14,8.81,1.26,1.23,1.07),(16,10.07,1.09,.85,.83),(17.3,10.49,.66,.41,.43)]
    def point(row,a,k=1):
        y,z,w,h,d=row
        return (w*cos(a)*k,y,z+sin(a)*(h if sin(a)>0 else d)*k)
    for s in sides:
        rings=[]
        for row in stations:
            ring=[point(row,s*a) for a in np.linspace(0,pi,17)]
            rings.append(ring)
        loft(rings,U if s>0 else 'tstoneC:skin',82)
    for a in np.linspace(-2.93,-.21,13):
        sweep([point(row,a,1.001) for row in stations[:9]],[.023,.049,.078,.12,.135,.145,.118,.082,.009],'tstoneL:skin',5)
    for s in sides:
        pts=[(s*w,y,z) for y,z,w,h,d in stations[:7]]
        sweep(pts,[.041,.092,.145,.18,.26,.22,.04],'tglass:skin',7)
        for i in range(3):
            for j,row in enumerate(stations[1:5]):
                x,y,z=point(row,.19+.23*i)
                ico((s*x,y,z),(.19,.32,.25),'tslate:skin',2 if i==1 else 1)
        orb((s*4.86,-10,6.97),(.48,.83,.65),'tslate:skin',10)
        orb((s*5.16,-10.22,7),(.31,.47,.42),'tblack:shiny',10)
        orb((s*5.4,-10.43,7.17),.106,F,6)
        fin=[(3.98,-7.4,5.96,1.86,.88),(5.44,-6.58,5.38,2.3,.81),(6.86,-4.83,4.03,2.48,.66),(8.34,-2.22,2.71,2.46,.56),(9.59,.59,1.78,2,.4),(10.69,3.22,1.1,1.32,.27),(11,4.66,.93,.24,.12)]
        loft([[(s*x,y+d*cos(a),z+h*sin(a)) for a in np.arange(12)*pi/6] for x,y,z,d,h in fin],'tslate:skin',78)
        for x,y,z,d,h in fin[1:-1]:
            ico((s*x,y-d,z),(.31,.41,.34),'tstoneC:bone',2,.12)
        fluke=[(.14,16.5,10.24,1.27,.52),(1.48,16.34,10.52,2.01,.57),(3.46,16.27,11.07,2.16,.51),(5.45,16.91,11.71,1.56,.35),(7.37,18.13,12.38,.89,.23),(8.18,18.92,13,.09,.055)]
        loft([[(s*x,y+d*cos(a),z+h*sin(a)) for a in np.arange(10)*pi/5] for x,y,z,d,h in fluke],U,72)
    sweep([(0,4,7.2),(0,5,8.21),(0,6.38,8.72)],[1.21,.84,.06],U,9,section=[(.31*cos(a),1.32*sin(a)) for a in np.arange(10)*pi/5])
    for x,y,z in [(-1.5,-10,9.84),(1.5,-2,9.46),(0,9,7.39)]:
        for s in sides:
            line((x+s*.74,y,z-.23),(x,y,10.56),.123,D)
        torus((x,y,10.49),.32,.112,G,(90,0,0),10,5)
    for y,z,w,h,d in (stations[4],stations[6],stations[9]):
        sweep([point((y,z,w,h,d),a,1.006) for a in np.linspace(.58,pi-.58,15)],.16,D,7)

def ropes():
    for x,y in [(-1.5,-9),(1.5,-1),(0,10)]:
        disk(x,y,4,.125,7.61,W,9)
        disk(x,y,7.88,.47,.24,G,10)
        disk(x,y,.37,.21,.74,D,9)
        for i in range(6): disk(x,y,.98+i*1.19,.154,.16,D,7)
models.update(HangingWhale=whale,Ropes=ropes)

