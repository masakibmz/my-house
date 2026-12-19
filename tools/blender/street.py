"""The Enoshima line, hand-dyed noren, a copper lightbox and a step-through bicycle."""
from studio import *

BRASS='b48b50'
IRON='373839'
M='metal'
DARK='433029'
PAINT='paint_dye'

def build(k,id):
    if id=='train':
        tram(k)
    elif id=='cycle':
        bicycle(k)
    elif id in ('noren','cloth'):
        curtain(k,id)
    else:
        sign(k,id)

def sign(k,id):
    cafe=id=='cafe'; neon=id=='neon'
    w,h={'cafe':(1.92,.52),'neon':(.55,1.828),'sign':(.57,1.482)}[id]
    b=k.box
    b(0,h*.5,0,w,h,.167,'edddca' if cafe else '482d20','wood_plank_dye' if cafe else 'wood_plank',
      .021,wear=.004)
    for side in [-1,1]:
        x=side*(w/2-.033)
        b(x,h*.5,.094,.072,h-.011,.053,'785036','wood_plank',.007,wear=.002)
        b(x,h*.5,.127,.014,h-.059,.014,BRASS,M,.004)
        b(0,h/2+side*(h-.055)*.5,.092,w-.032,.063,.044,'805339',wear=.001)
        if not cafe:
            b(-.199,h*(.5+side*.325),-.199,.142,.062,.379,IRON,M)
            b(-.248,h*(.5+side*.325),-.369,.277,.142,.056,BRASS,M)
        for d in [-1,1]:
            y=h/2+d*(h/2-.033)
            k.rod((x,y,.123),(x,y,.143),.018,BRASS,M,12)
    if cafe:
        b(0,h/2,.106,w-.119,h-.1,.042,'ffd998','paper')
        b(.691,.227,.138,.124,.132,.01,'b14327','paint',.002,-.045)
        for i in range(3):
            b(-.703,.244+.03*i,.133,.047+i*.018,.013,.008,'93462e','paint',.002,-.16)
        k.rod((-.707,.32,.128),(-.707,.32,.136),.047,'af321c','paint',12)
    else:
        b(0,h*.5,.089,w-.096,h-.095,.068,'fff3dc',PAINT)
        if neon:
            b(0,h*.5,.131,w-.152,h-.148,.044,'4e1c19','neon')
            for j in [-1,1]:
                b(j*.224,h*.5,.138,.014,h-.164,.017,'fc9854','paper')
        else:
            for y in [.188,.691]:
                b(0,y,.128,.303,.014,.018,'dda952',M)
        for i in range(55):
            x=pick([-1,1])*(w/2-U(.019,.066))
            b(x,U(.043,h-.043),.136,U(.002,.014),U(.003,.021),.004,
              pick(['795e4b','cdaa7f','c78c5c']),'paint',0,U(-.4,.4))

def curtain(k,id):
    n=4 if id=='cloth' else 2
    w=1.4 if n==4 else 1.24
    k.rod((-w*.556,.64,0),(w*.556,.64,0),.021,'523721','wood_plank',12)
    for j in range(n):
        mid=w*((j+.5)/n-.5)
        bottom=U(.003,.045)
        pts=[]; faces=[];tones=[]
        for a in range(9):
            y=a/8
            for b in range(21):
                x=b/20
                depth=.017*cos(4*pi*x+y*.82+j*1.62)+.023*sin(x*tau+.29*j)-.008+y*y*.012
                pts.append((mid+(x-.5)*(w/n-.015)+.017*y*y*sin(j+4),.577*(1-y)+bottom*y+
                            y**3*(.012*sin(5*x+j)+.006*sin(9*x+j)),depth))
                tones.append(.887+.136*cos(4*pi*x+j)+U(-.063,.063))
                if a and b:
                    q=a*21+b
                    faces.append((q-21,q-22,q-1,q))
        k.patch(pts,faces,'fff6ed','cloth_dye',True,tones)
        for side in [-1,1]:
            x=mid+side*.298*w/n
            k.box(x,.612,0,.037,.123,.058,'fff0d9','cloth_dye',.012)
        for i in [1,19]:
            k.rail([V(pts[a*21+i])+Z*.004 for a in range(9)],.0027,'f5c5aa','cloth_dye',4)
        if n==2:
            k.rail([V(p)+Z*.004 for p in pts[-21:]],.006,'d6b083','cloth',5)

def wheel(k,x,y,z,rad):
    for thickness,radius,color in [(.017,rad,'332c28'),(.008,rad-.018,'a5977d')]:
        k.rail([(x+radius*cos(i*tau/40),y+radius*sin(i*tau/40),z) for i in range(41)],thickness,color,M,7)
    for i in range(18):
        a=i*tau/18
        k.rod((x,y,z),(x+rad*cos(a),y+rad*sin(a),z),.0029,'aa9c84',M,4)
    k.rod((x,y,z-.028),(x,y,z+.033),.023,BRASS,M,10)

def bicycle(k):
    for x in [-.438,.438]:
        wheel(k,x,.274,0,.254)
        k.rail([(x+.281*cos(t*pi/21),.274+.281*sin(t*pi/21),0) for t in range(1,21)],.012,
               'fff9cd',PAINT,6)
    for path in [
        [(-.439,.274),(-.144,.586),(-.052,.254),(-.438,.274)],
        [(-.052,.254),(.134,.308),(.301,.621)],
        [(-.086,.346),(.076,.375),(.275,.699)],
        [(.438,.274),(.352,.344),(.26,.742),(.162,.827),(.117,.813)]
    ]:
        k.rail([(x,y,.006) for x,y in path],.016,'fffae4',PAINT,8)
    k.rod((-.142,.553,.006),(-.18,.719,.006),.017,'9c8770')
    k.rod((.119,.813,-.163),(.119,.813,.161),.014,'513125')
    k.box(-.195,.713,0,.211,.067,.149,'633522','wood_plank',.028,.054)
    for j in range(7):
        k.box(.438,.603+j*.023,0,.213+j*.009,.014,.223+j*.007,'aa6c39','wood_plank',.006)
    for i in range(6):
        k.box(.317+i*.048,.669,.136,.011,.161,.014,'6d482e')
    k.rod((-.047,.259,-.018),(-.047,.259,.057),.067,IRON,M,20)
    k.rail([(-.44,.273,.035),(-.147,.315,.045),(-.051,.26,.048),(-.41,.233,.038)],
           .027,'fff1bb',PAINT)
    k.rod((-.047,.26,.077),(.026,.173,.077),.011,'b59b67')
    k.box(.025,.18,.085,.069,.027,.081,IRON,M)
    k.box(-.434,.588,0,.413,.026,.146,'675a43',M)
    k.rod((-.427,.274,.036),(-.536,.576,.036),.009,IRON)
    k.rod((-.033,.24,.0),(-.13,.023,.151),.011,IRON)

def tram(k):
    b=k.box
    green='135a4c'; jade='1f6751'; cream='f6dfb1'; black='262931'
    b(0,.539,0,4.655,.547,1.017,green,'paint',.087)
    b(0,1.051,0,4.653,.687,1.014,cream,'paint',.068)
    b(0,.711,0,4.641,.087,1.033,jade,'paint',.021)
    for y in [.357,.67,1.37]:
        b(0,y,0,4.648,.021,1.049,'c39859',M,.008)
    b(0,1.422,0,4.683,.097,1.079,'304239',M,.033)
    b(0,1.482,0,4.607,.185,1.039,'83877a',M,.081)
    for x in [-1.61,-.81,.805,1.608]:
        b(x,1.58,0,.418,.068,.458,'989589',M,.027)
        for j in range(6):
            b(x+(j-2.5)*.054,1.62,.009,.029,.031,.418,'494c49',M,.009)
    for dx in [-.124,.124]:
        for s in [-1,1]:
            k.rail([(s*.271,1.59,dx),(-s*.112,1.783,dx),(.266*s,1.972,dx)],.015,IRON,M)
        b(0,1.972,dx,.68,.022,.064,IRON,M)
    b(0,.287,0,4.281,.171,.835,black,M,.021)
    for x in [-1.827,-1.287,1.287,1.827]:
        k.rod((x,.179,-.432),(x,.179,.432),.179,IRON,M,22)
        k.rod((x,.179,.429),(x,.179,.463),.119,'25292c',M,22)
        k.rod((x,.179,.462),(x,.179,.487),.046,'8d7562',M,14)
    for x in [-1.564,1.564]:
        b(x,.214,.446,.948,.102,.094,'363538',M,.026)
        for j in range(4):
            b(x,.118+.029*j,.481,.26,.019,.042,'897866',M)
    for i in range(5):
        b((i-2)*.415,.158,.21,.391,.156,.387,pick(['443c38','292a28','594739']),M)
    for i,x in enumerate([-2.057,-1.624,-1.101,-.661,-.222,.222,.661,1.101,1.624,2.057]):
        door=(i in [1,8])
        if door:
            b(x,.89,.535,.517,1.061,.052,'164c3f','paint',.019)
            b(x,.478,.567,.42,.206,.022,jade,'paint',.012)
            b(x,.328,.555,.513,.042,.121,'726052',M)
        w=.384 if i not in (0,9) else .303
        b(x,1.064,.564,w,.502,.041,'463b30',M,.021)
        b(x,1.064,.587,w-.043,.457,.013,'7a634a','room',.006)
        b(x,1.193,.599,w-.062,.057,.018,'f0dfc2','paper',.005)
        if i in [2,4,5,7]:
            k.loft([(x+.037,y,.599,d) for y,d in [(.908,.026),(.958,.06),(.997,.051),(1.019,.025)]],black,'paint',10)
            k.loft([(x+.032,y,.592,d) for y,d in [(.837,.091),(.897,.085),(.925,.047)]],'3c342f','paint',10)
        b(x,1.069,.62,w-.031,.451,.013,'97a8b2','glass',.004)
        b(x,1.144,.637,w,.019,.024,'785939',M)
        if door:
            b(x,1.063,.637,.021,.486,.024,IRON,M)
            b(x,.858,.627,.047,.077,.041,BRASS,M)
        for j in [-1,1]:
            k.rod((x+j*.101,.398,.512),(x+j*.101,.398,.529),.009,BRASS,M,6)
    for sign in [-1,1]:
        x=2.246*sign
        b(x,.884,.508,.026,1.034,.036,'e2cca1',M)
        k.rod((x,.535,.499),(x,.535,.552),.063,BRASS,M,16)
        k.rod((x,.535,.553),(x,.535,.562),.042,'ffcf77','bulb',16)
        b(sign*2.332,1.074,0,.015,.448,.83,'4c594d',M)
        b(sign*2.354,.326,0,.143,.125,.949,IRON,M,.025)
