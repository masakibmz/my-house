"""Rough-cut granite, tidal staining and ribbed paper lanterns."""
from studio import *

def revetment(k):
    # Section repeats every ten metres. Allow a little mortar at both ends.
    k.box(0,-.342,1.825,9.998,.518,.091,'393731','stone_wall',.004)
    for row in range(4):
        start=-5
        while start<4.998:
            w=U(.239,.487) if row else U(.328,.521)
            if start+w>4.776:
                w=5-start
            deep=U(1.894,1.918)
            c=col(['baae98','857f75','746d60','545442'][row],U(.731,1.178))
            base=-.142*row
            # Sandstone blocks have a cut perimeter, a rubbed lip and a broad
            # irregular central field with mineral speckling.
            h=.14 if row else .137
            cy=base-h*.5
            corner=U(.06,.206)
            outline=[(-.46+corner,-.5),(.5-corner,-.5),(.499,-.317),(.499,.321),
                     (.5-corner,.496),(-.5+corner,.5),(-.495,.261),(-.499,-.334)]
            outline=[(x*w+U(-.008,.008),y*h+U(-.008,.008)) for x,y in outline]
            x=start+w*.5;pts=[]; faces=[];tones=[]
            for j,(sx,sy,z,tone) in enumerate([(.967,.933,1.721,.49),(1.,1.,deep-.026,.81),
                                              (.943,.918,deep-.009,1.03),(.823,.723,deep,1.037),
                                              (.464,.465,deep+.001,.956)]):
                for i,(u,v) in enumerate(outline):
                    pts.append((x+u*sx,cy+v*sy,z+U(-.005,.005)))
                    tones.append(tone*U(.865,1.15))
                    if j:
                        q=j*8+i; a=j*8+(i+1)%8
                        faces.append((q-8,a-8,a,q))
            pts.append((x,cy,deep+.003));tones.append(1.)
            faces.extend((32+i,32+(i+1)%8,40) for i in range(8))
            k.patch(pts,faces,c,'stone_wall',True,tones)
            if row==0:
                k.box(x,-.073,1.814,w-.005,.126,.16,c,'stone_wall',.013,wear=.004)
            if row>0 and (row==3 or R()<.32):
                moss(k,x+U(-.05,.05),base-.133,deep+.008,w*U(.22,.62))
            if row in [2,3] and R()<.62:
                moss(k,start,cy+.023,deep,.038)
            start+=w

def moss(k,x,y,z,rad):
    for j in range(int(141*rad)+4):
        start=V((x+U(-rad,rad),y+U(-.016,.018),z+U(-.017,.006)))
        c=pick(['39462d','566031','66682f','485229','7b7b3b','856c2d'])
        d=U(.008,.031)
        pts=[start+Z*d*.56]
        for i in range(7):
            a=tau*i/7.
            pts.append(start+V((cos(a),sin(a)*.717,-.44))*d*U(.67,1.48))
        k.patch(pts,[(0,i+1,1+(i+1)%7) for i in range(7)],c,'leaf',True,[1.2]+[U(.51,.91) for i in range(7)])

def lantern(k):
    # Alternating bamboo ribs and gently stretched paper.
    profile=[]
    for i in range(24):
        y=.158+i*.0216
        rad=.205*sqrt(1-((y-.406)/.284)**2)
        profile.extend([(0,y,0,rad),(0,y+.006,0,rad+.004)])
        if i%2==0:
            k.loft([(0,y-.002,0,rad+.002),(0,y+.003,0,rad+.006)],'7f4129','paint',30)
    k.loft(profile,'fee5cb','lantern_dye',36)
    for y in [.108,.654]:
        k.loft([(0,y,0,.111),(0,y+.008,0,.132),(0,y+.049,0,.134),
                (0,y+.063,0,.124)],'352321','wood_plank')
        k.rod((0,y+.012,0),(0,y+.02,0),.134,'c78f54','metal',26)
    k.rail([(.093*cos(a*pi/16),.708+.101*sin(a*pi/16),0) for a in range(17)],.008,
           '34221f','metal',8)
    k.rod((0,.796,0),(0,.912,0),.008,'492920')
    for j in range(11):
        k.rod((0,.132,0),(U(-.029,.031),U(.011,.028),U(-.022,.021)),.006,'984325','cloth',6)
