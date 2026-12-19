"""Timber shop bays and hipped kawara roofs. The datum is the front sill."""
from studio import *

OAK='553527'
STONE='91806a'
DYE='wood_plank_dye'
TILE='roof_tile_dye'

def build(k,id):
    if id in ('hip','gable','dormer'):
        roof(k,id)
        return
    b=k.box
    b(0,.062,-.842,3.19,.124,1.792,STONE,'stone_wall',.016)
    b(0,1.571,-.824,3.23,.194,1.808,OAK,bevel=.014,wear=.002)
    b(0,1.49,.07,3.121,.046,.061,'9c6c44',wear=.002)
    for side in (-1,1):
        x=1.518*side
        b(x,.842,-.877,.151,1.577,1.681,'d1b892' if id!='shop' else '956544','plaster')
        for z in [-.018,-1.649]:
            b(x,.862,z,.16,1.648,.185,OAK,wear=.003)
            b(x,.109,z,.193,.211,.213,STONE,'stone_wall',.015)
            b(x,1.418,z,.203,.147,.214,'6a412e')
            b(x,1.371,z,.221,.041,.239,'916444')
        for y in [.228,1.042,1.421]:
            b(x,y,-.816,.175,.064,1.645,'724735')
        for j in range(7):
            b(x,.573,-.206-j*.205,.161,.723,.202,col('805333',U(.63,1.24)),wear=.002)
    if id=='shop':
        storefront(k)
        return
    b(0,.837,-.876,2.937,1.57,1.624,'f7f4e9' if id=='plaster' else '493021',
      'plaster_dye' if id=='plaster' else 'wood_plank',wear=.003)
    b(0,.202,-.008,2.945,.137,.158,'5a3827',wear=.002)
    b(0,.855,-.031,.085,1.305,.141,'85543e',wear=.002)
    if id=='lattice':
        for i in range(-21,22):
            b(i*.067,.851,-.01,.037,1.344,.093,col('fff3e0',U(.77,1.19)),DYE,tilt=U(-.002,.002))
        for y in [.267,.392,1.337]:
            b(0,y,.048,2.92,.04,.047,'81543b')
    else:
        for x in [-.716,.716]:
            b(x,.298,.016,1.206,.068,.152,'86553a',wear=.002)
        # Faded vertical drips under the lintel, sporadic hairline cracks.
        for i in range(25):
            x=U(-1.42,1.42)
            h=U(.019,.147)
            b(x,1.466-h*.5,-.06,U(.008,.031),h,.009,'ddcaaa','plaster_dye',0,U(-.042,.042))
        for x,y in [(-1.268,1.462),(1.432,.493),(-1.438,.346)]:
            path=[(x,y,-.051)]
            for i in range(5):
                path.append((path[-1][0]+U(-.041,.035),path[-1][1]-.027,-.051))
            k.rail(path,.003,'907362','plaster',4)
    # The right rain pipe bends around the tie beam.
    k.rail([(1.468,.028,.129),(1.468,1.324,.129),(1.508,1.494,.15),
            (1.51,1.625,.205)],.032,'584235','metal',14)
    for y in [.12,.24,.79,1.304]:
        k.rod((1.468,y,.129),(1.468,y+.028,.129),.043,'986337')

def storefront(k):
    b=k.box
    b(0,.792,-1.679,3.038,1.422,.083,'9b6748','room')
    b(0,.436,-1.013,2.891,.654,.396,'754734')
    b(0,.781,-1.01,2.926,.082,.536,'c08149')
    for y in [1.,1.23]:
        b(0,y,-1.478,2.976,.049,.282,'56331e')
        for i in range(19):
            x=(i-9)*.135+U(-.011,.011)
            rad=U(.022,.057)
            k.loft([(x,y+.026,-1.42,rad),(x,y+.124,-1.42,rad),
                    (x,y+.146,-1.42,rad*.55),(x,y+.177,-1.42,rad*.55)],
                    pick(['794331','956339','64362e','486056','eed09a']),'paint',8)
    for x in [-1.04,-.19,.88]:
        k.rod((x,.126,-.562),(x,.504,-.562),.034,'493e39')
        k.rod((x,.476,-.56),(x,.54,-.56),.151,'875638','wood_plank',19)
        k.rod((x,1.172,-.62),(x,1.492,-.62),.009,'3d3028')
        k.loft([(x,1.164,-.62,.158),(x,1.187,-.62,.158),(x,1.254,-.62,.063),
                (x,1.301,-.62,.052)],'936039','metal')
        k.loft([(x,1.065,-.62,.018),(x,1.089,-.62,.051),(x,1.141,-.62,.067),
                (x,1.185,-.62,.057)],'ffebbd','bulb',16)
        k.rod((x,.82,-.943),(x,.906,-.943),.062,'e8dac2','paint')
    b(0,.801,-.094,2.914,1.278,.015,'def1ef','glass',0)
    for i in range(-5,6):
        w=.035 if i%2 else .057
        b(i*.284,.807,-.018,w,1.353,.099,col('fff5df',U(.72,1)),DYE,wear=.001)
    for y in [.163,.416,1.121,1.438]:
        b(0,y,-.002,2.877,.054,.102,'ffead1',DYE,wear=.002)
    for i in range(31):
        b((i-15)*.093,.292,.012,.091,.226,.059,col('efdfc7',U(.71,1)),DYE,wear=.001)
        b((i-15)*.093,1.27,.013,.02,.265,.036,'663c27')
    for side in [-1,1]:
        x=side*1.302
        b(x,.825,.014,.14,1.28,.083,'79513b')
        for y in [.206,1.3]:
            k.rod((x,y,.043),(x,y,.072),.018,'be9257')

def roof(k,id):
    b=k.box
    w=1.848; length=1.174; z=-1.022
    hip=id=='hip'
    ridge=.709 if hip else 1.848
    ht=.931 if hip else (.688 if id=='dormer' else .746)
    b(0,.069,z,3.553,.13,2.127,OAK,wear=.003)
    for j in range(-14,15):
        x=j*.122
        b(x,.042,.043,.065,.074,.416,'654231',wear=.002)
        b(x,.044,.249,.059,.056,.013,'bf955b',bevel=.004)
    b(0,.088,.156,w*2,.089,.126,'77492d',wear=.002)
    b(0,.132,.163,w*2+.015,.048,.14,'976745',wear=.001)
    b(0,.147,z,w*2,.06,length*2,'423633')
    def bend(u,t):
        return .17+ht*(t*.689+.311*t*t)+.064*(abs(u)/w)**4*(1-t)**2
    # Clipped S-section pans with flared overlapping lips, individually fired tones.
    def slope(side,across):
        edge=length if across else w
        dx=.145
        n=round(2*edge/dx)
        dx=2*edge/n
        def surface(x,t):
            if across: return V((side*(w-(w-ridge)*t),bend(w,t),z+x))
            return V((x,bend(x,t),z+side*length*(1-t)))
        def limit(x):
            if not hip: return 1.
            return min(1,(1-abs(x)/length) if across else (w-abs(x))/(w-ridge))
        for i in range(n):
            u=(i+.5)*dx-edge
            end=min(1, max(limit(u-dx*.5),limit(u+dx*.5))+.017)
            for j in range(9):
                low=j/9-.011
                if low>end: continue
                pts=[]; faces=[];tones=[]
                for row,(t,lift) in enumerate([(low,.0),(low,.026),(low+.008,.032),((j+1)/9,.002)]):
                    for m in range(9):
                        x=u+(m/8-.5)*dx
                        maxi=max(0.,limit(x)+.017)
                        p=surface(x,min(maxi,t))
                        p.y+=lift+.022*(cos(m*pi/4)+1)+U(-.002,.002)
                        pts.append(p)
                        tones.append([.57,1.01,1.15,.8][row])
                        if row and m:
                            q=row*9+m
                            f=(q-10,q-9,q,q-1)
                            faces.append(f if (side>0) != across else f[::-1])
                k.patch(pts,faces,col(pick(['fffdf7','eef3fd','ebedf4','e6e9eb']),U(.69,1.25)),TILE,True,tones)
            face=surface(u-dx*.5,-.012)+Y*.047
            axis=(X if across else Z)*side
            k.rod(face-axis*.073,face+axis*.019,.058,'f6f6fc',TILE,12)
            k.rod(face+axis*.018,face+axis*.025,.038,'b9b9b9',TILE,12)
            k.rod(face+axis*.024,face+axis*.028,.013,'fff8ed',TILE,8)
    for side in (-1,1):
        slope(side,False)
        if hip:
            slope(side,True)
            for d in (-1,1):
                ridge_line=[]
                for j in range(17):
                    t=j/16
                    ridge_line.append(V((side*(w-(w-ridge)*t),bend(w,t)+.089,z+d*length*(1-t))))
                k.rail(ridge_line,.081,'dde0df',TILE,14)
                for a,e in zip(ridge_line,ridge_line[1:]):
                    k.rod(a,e,.094,'f5f5f5',TILE,12)
                    k.rod(a,a.lerp(e,.19),.103,'fff7ec',TILE,12)
        else:
            # Inset timber gable return closes the roof at the sides.
            x=side*1.781
            for d in (-1,1):
                path=[(side*w,bend(w,i/14)+.032,z+d*length*(1-i/14)) for i in range(15)]
                k.rail(path,.059,'e5e8e9',TILE,12)
                for q,v in zip(path,path[1:]):
                    k.rod(q,v,.071,'fff7ef',TILE,12)
                k.rail([(x,y-.087,zz) for xx,y,zz in path],.067,OAK,'wood_plank',8)
            pts=[(x,.143,z-length),(x,.143,z+length),(x,.18+ht,z)]
            k.patch(pts,[(0,1,2) if side<0 else (0,2,1)],'985d38','wood_plank')
    b(0,.225+ht,z,2*ridge+.14,.185,.182,'c4c7cd',TILE)
    for j in range(3):
        b(0,.178+ht+j*.048,z,2*ridge+.19,.035,.201,'fdfdf9',TILE)
    for i in range(round((ridge+.141)*10)):
        x=-ridge-.117+i*.2
        k.rod((x,ht+.334,z),(x+.205,ht+.334,z),.089,'ebedec',TILE,14)
    for side in [-1,1]:
        b((ridge+.065)*side,ht+.25,z,.103,.278,.227,'d4d7db',TILE,.024)
    if id=='dormer':
        b(-.514,.549,z+.809,.847,.545,.498,'c28b55')
        b(-.514,.552,.054,.713,.35,.096,'78583a','room')
        for i in range(5): b(-.514+(i-2)*.143,.547,.118,.031,.351,.032,OAK)
        b(-.514,.386,.11,.823,.047,.187,OAK)
        b(-.514,.804,-.13,1.056,.088,.745,'efeef1',TILE)


def porch(k):
    # Fan-cut bargeboards and separate cedar boards below a copper drip edge.
    for i in range(36):
        x=(i-17.5)*.085
        color=col('ffefde',U(.713,1.1))
        pts=[];faces=[]
        for j in range(11):
            t=j*.1
            end=.432-.327*t+.062*t*t+.003*R()
            for dx in [-.042,.042]:
                pts.append((x+dx,end,t*.652-.248))
            if j:
                a=2*j
                faces.append((a-2,a,a+1,a-1))
        k.patch(pts,faces,color,'wood_plank_dye')
        k.box(x,.099,.334,.049,.064,.09,'613e28',wear=.002)
    k.box(0,.119,.401,3.076,.056,.063,'443329','metal')
    k.rod((-1.54,.123,.422),(1.54,.123,.422),.023,'925939','metal',12)
    for x in [-1.282,-.789,.412,1.281]:
        k.rod((x,.011,-.116),(x,.101,.342),.023,'5a3c2b')
        k.box(x,.078,.32,.073,.071,.14,'8f5d37')
    for x in [-1.034,.701]:
        k.box(x,.221,.372,.061,.346,.086,'513427')
    k.box(-.163,.29,.431,2.133,.373,.063,'452b1f',wear=.003)
    k.box(-.163,.29,.468,2.044,.307,.041,'724025',wear=.003)
    for sy in [-1,1]:
        y=.288+sy*.147
        k.box(-.153,y,.496,2.062,.014,.012,'bc8955','metal',.003)
        for x in [-1.16,.834]:
            k.rod((x,y,.489),(x,y,.514),.016,'e3af72')
    k.box(.718,.271,.497,.114,.138,.011,'b53c27','paint',.002,tilt=-.065)
    # Gold-leaf bowl crest.
    for i in range(4):
        k.box(-1.006,.248-.016*i,.503,.161-.028*i,.014,.01,'ecca83','paint',.002)
    for i in range(3):
        k.rail([(-1.039+.036*i+.009*sin(j*.885+i),.276+j*.012,.502) for j in range(8)],
               .005,'edc886','paint',6)
