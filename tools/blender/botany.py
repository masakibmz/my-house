"""Pinned branch gestures, phyllotactic sprigs, folded leaves and flowers."""
from studio import *


def curl(k,path,radii,c,steps=4,sections=9):
    ctrl=list(map(V,path)); pts=[]; w=[]
    for j in range(len(ctrl)-1):
        a,b,d,e=ctrl[max(0,j-1)],ctrl[j],ctrl[j+1],ctrl[min(j+2,len(ctrl)-1)]
        for t in [i/steps for i in range(steps)]:
            p=(2*b+(-a+d)*t+(2*a-5*b+4*d-e)*t*t+(-a+3*b-3*d+e)*t**3)*.5
            pts.append(p)
            w.append((1-t)*radii[j]+t*radii[j+1])
    k.rail(pts+[ctrl[-1]],w+[radii[-1]],c,'wood_plank',sections,.127)


def flor(k,p,n,rad,c,mat,petals=5,fine=False):
    a,b=frame(n)
    spin=U(0,tau)
    pts=[p]; tones=[.42]; faces=[]
    for j in range(petals):
        phi=spin+j*tau/petals
        t=(a*cos(phi)+b*sin(phi))*rad*U(.8,1.18)
        u=t.cross(n)*(.49 if petals==5 else .635)
        q=len(pts)
        pts.extend([p+t*.67-u+n*rad*.24,p+t+n*rad*U(.24,.63),p+t*.72+u+n*rad*.21])
        tones.extend([.92,1.26,1.05])
        faces.extend([(0,q+1,q),(0,q+2,q+1)])
    k.patch(pts,faces,c,mat,True,tones)
    if fine:
        off=p+n*rad*.21
        k.patch([off-a*.155*rad,off-b*.21*rad,off+a*.19*rad,off+b*.205*rad],[(0,1,2,3)],'ffde99','leaf')


def leaf(k,p,q,n,c,mat='leaf',shape='oval',ratio=.38):
    vec=q-p
    wide=n.cross(vec).normalized()*vec.length*ratio
    norm=vec.cross(wide).normalized()*vec.length
    if shape=='maple':
        edge=[(.18,-.68),(.28,-.38),(.61,-.85),(.48,-.25),(1,0),(.47,.22),
              (.69,.78),(.26,.38),(.13,.79),(.05,0)]
    elif shape=='heart':
        edge=[(.04,-.16),(-.06,-.59),(.17,-.89),(.42,-1),(.38,-.59),(.68,-.52),
              (1,0),(.64,.55),(.38,.61),(.41,.94),(.13,.91),(-.081,.53),(.05,0)]
    else:
        edge=[(.04,0),(.29,-.85),(.61,-.95),(1,0),(.52,.96),(.26,.79)]
    pts=[p+vec*.375+norm*.119]
    tones=[1.23]
    for v,h in edge:
        pts.append(p+v*vec+h*wide+norm*(U(-.046,.048)-.23*v*v))
        tones.append(.68+.34*v+.11*h)
    k.patch(pts,[(0,j+1,(j+1)%len(edge)+1) for j in range(len(edge))],c,mat,True,tones)


def tree(k,pink):
    bark=['584033','523731','694b38','48322b']
    # The trunk bends towards the bay, then grows back towards the light.
    spine=[(0,-.041,0),(-.087,.29,-.014),(-.151,.66,.008),(.08,1.075,-.069),
           (.166,1.43,-.092),(.026,1.799,.039),(.28,2.287,.009),(.23,2.76,-.159),(.019,3.22,-.23)]
    if not pink:
        spine=[(x*1.15-.09*y,y*.844,z+.14*x) for x,y,z in spine]
    curl(k,spine,[.213,.139,.117,.129,.105,.083,.061,.038,.018],bark[0],6,15)
    for i in range(9):
        a=i*tau/9
        d=V((cos(a),0,sin(a)))
        curl(k,[V(spine[1])+d*.069,d*.152+Y*.079,d*U(.266,.405)-Y*.012],[.073,.066,.012],pick(bark),4)
    # Broken lateral branches leave windows of sky between tiers.
    branches=[
      (3,(-.347,1.44,.019),(-.998,1.6,.195),(-1.593,2.012,.045)),
      (3,(-.154,1.558,-.292),(-.393,2.08,-.55),(-1.266,2.456,-.46)),
      (4,(.58,1.69,.03),(.901,1.751,-.143),(1.57,2.489,-.22)),
      (4,(.41,1.967,.273),(.745,2.258,.51),(1.461,2.46,.473)),
      (5,(-.314,2.23,.193),(-.764,2.365,.081),(-1.123,2.99,.083)),
      (5,(-.065,2.295,.396),(-.61,2.65,.539),(-.697,3.168,.546)),
      (6,(.615,2.68,-.079),(.939,3.193,.016),(1.337,3.362,.007)),
      (6,(.475,2.55,.444),(.341,2.849,.743),(.516,3.16,.88)),
      (6,(.31,2.83,-.58),(.683,3.04,-.78),(.97,3.375,-.701)),
      (7,(-.116,3.05,-.024),(-.388,3.479,-.007),(-.929,3.663,-.02)),
      (7,(.455,3.09,.064),(.543,3.462,.336),(.766,3.819,.224)),
      (8,(.06,3.531,-.117),(-.078,3.713,-.197),(.166,3.955,-.228))]
    for ix,(base,p1,p2,p3) in enumerate(branches):
        ctrl=[V(spine[base])]+list(map(V,(p1,p2,p3)))
        if not pink:
            for p in ctrl[1:]:
                p.x=p.x*.924-p.y*.09
                p.y=p.y*.817+sin(ix)*.139
                p.z*=.886
        a,b,d,e=ctrl
        rad=.076-.0038*ix
        curl(k,ctrl,[rad,rad*.73,rad*.44,.009],pick(bark),5,9)
        for j in range(10):
            start=b.lerp(d,min(1,j*.19+.17)) if j<5 else d.lerp(e,(j-5)*.19)
            angle=j*2.4+ix*.655
            out=V((cos(angle)*.52,U(-.044,.422),sin(angle)*.467))
            tip=start+out+(e-d)*.23
            elbow=(start+tip)*.5-Y*.08
            k.rail([start,elbow,tip],[.024,.016,.004],pick(bark),'wood_plank',6,.12)
            for spray in range(8):
                phi=angle+spray*2.4
                spray_dir=V((cos(phi)*.27,U(-.19,.266),sin(phi)*.224))
                centroid=tip+spray_dir
                k.rod(tip,centroid,.0056,'69422c','wood_plank',4)
                bloom=U(.82,1.13)
                for bud in range(11 if pink else 12):
                    w=bud*2.4
                    ax=V((cos(w),U(-1,1),sin(w))).normalized()
                    loc=centroid+ax*U(.03,.154)
                    n=(ax*.49+V((U(-.85,.85),U(-.39,.86),U(.18,1.1)))).normalized()
                    if pink:
                        c=col(pick(['fffdfd','ffebf0','fff2f0','fff3ec','ffd9dc']),bloom*U(.88,1.55))
                        flor(k,loc,n,U(.027,.061),c,'leaf_dye',5)
                        if bud==1 and spray%3==0:
                            leaf(k,loc,loc+ax*.14,n,'92513e')
                    else:
                        c=col(pick(['e8ffbb','bfd977','b5ee93','ffe579','afdfcd']),bloom*U(.83,1.42))
                        leaf(k,loc,loc+ax*U(.108,.189),n,c,'leaf_dye','maple',.72)
    # Horizontal lenticels and slight bark scarring on the old trunk.
    for j in range(84):
        i=r.randrange(1,5)
        t=R()
        p=V(spine[i]).lerp(V(spine[i+1]),t)
        p.z+=[0,.13,.115,.103,.088][i]
        p.x+=U(-.054,.054)
        k.rod(p,p+V((U(.011,.062),U(-.007,.005),0)),.004,pick(['8c6548','312323','997b5c']),'wood_plank',4)


def vine(k):
    # Forked runners, leaf pairs and a few naked whip tips.
    for j,h in enumerate([.263,.458,.876,.543,.337,.219,.614,.39,.852,.748,.372,.284,.148]):
        x=j*.103-.619+U(-.028,.028)
        rows=int(h/.034)
        path=[]
        for s in range(rows+2):
            t=s/(rows+1)
            p=V((x+.052*sin(6*t+j)+.06*t*sin(j*3),.86-h*t,.048+.047*cos(4*t+j)+U(-.013,.013)))
            path.append(p)
            if s>rows or R()<.1:
                continue
            side=1 if s%2 else -1
            end=p+V((side*U(.017,.092),-.022,U(.015,.063)))*(.9-t*.39)
            k.rod(p,end,.004,'806546','wood_plank',4)
            norm=V((U(-.65,.65),U(-.16,.64),1)).normalized()
            leaf(k,end,end+V((side*U(.016,.124),-U(.068,.155),U(-.016,.069)))*(1-t*.435),
                norm,col(pick(['cbdd9a','b6d68b','f6f696','d4edbd']),U(.91,1.47)),'leaf_dye','heart',.59)
        k.rail(path,.006,'725c36','wood_plank',5)

def hydrangea(k,pot):
    if pot:
        k.loft([(0,y,0,d) for y,d in [(0,.175),(.048,.178),(.244,.241),(.252,.264),
             (.313,.265),(.33,.255),(.33,.237),(.312,.234)]],'f4d7bb','stone_wall_dye')
        k.rod((0,.303,0),(0,.326,0),.231,'463431','stone_wall',22)
    scale=.69 if pot else 1.045
    off=.305 if pot else 0
    for i in range(12 if pot else 24):
        x=U(-.172,.172) if pot else U(-.438,.438)
        base=V((x*.807,off,U(-.115,.093)))
        tip=V((x,off+scale*U(.197,.545),U(-.141,.133)))
        k.rod(base,tip,.008,'556637','wood_plank',6)
        for j in range(17):
            a=2.399*j+1.138*i
            n=V((cos(a),U(-.12,.225),sin(a)))
            p=base.lerp(tip,.18+j*.041)
            dest=p+n*U(.092,.191)*scale
            leaf(k,p,dest,V((n.x*.82,.676,n.z*.82)),pick(['395632','769542','637e34','567535','85984f']),
                'leaf','oval',.399)
        if i%4==3 or (i>15 and not pot):
            continue
        rad=U(.096,.155)*scale
        for j in range(47):
            a=j*2.3999
            y=(j+.5)/47*1.45-.45
            v=V((cos(a)*sqrt(1-y*y),y,sin(a)*sqrt(1-y*y)))
            p=tip+v*rad*U(.81,1.09)
            c=pick(['ef8868','ffe8bb','fff2d4','f3b979']) if pot else pick(['ffdcff','eed9ff','b0daff','ffffee'])
            flor(k,p,(v+V((0,.21,.36))).normalized(),rad*U(.248,.433),col(c,U(.92,1.52)),
                 'leaf' if pot else 'leaf_dye',4,True)
