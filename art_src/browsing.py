"""North Street trio. Run in Blender background with optional -- books record gallery.
The floor is 20x10, X east, Y down, projected identically to the office in hq.gd.
"""
import random, sys, bpy
from math import sin, cos, pi
from pathlib import Path
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'art_src'))
import hq as h
from hq import B, S, T, R, group, plant, light, b
from random import choice as pick
out=root/'assets/shops'
out.mkdir(parents=True,exist_ok=True)
palette={
 'books':('ad6444','55887e','f1c894','fff1d9','503f3b','edd3ae',['326b79','c77b3d','b95661']),
 'record':('814946','414067','e7aaa0','ffdbbf','353049','c19a94',['5b649c','d24a4c','366a85']),
 'gallery':('bf895b','446764','f0cca0','fffdf5','3a4652','f7e7d3',['547b9a','547c69','c26445'])}
iv='fff2d3';glass='8bc3dc';gold='ecb25c';sun='ffdd91';foam='fff7ed';pink='ef897e';leaf='77a179'
def text(xx,yy,zz,caption,size,col,face_up=False):
    data=bpy.data.curves.new(caption,'FONT')
    if font is not None: data.font=font
    data.body=caption
    data.align_x='CENTER';data.align_y='CENTER'
    data.size=size
    data.extrude=.007
    data.bevel_depth=.003
    obj=bpy.data.objects.new(caption,data)
    b.group.objects.link(obj)
    obj.location=(xx,-yy,zz)
    obj.rotation_euler=(0 if face_up else pi/2,0,0)
    data.materials.append(b.material(col))
    labels.append(obj)
def disc(x,y,z,r,col,depth=.04):
    T(x,y,z,r,depth,col,10,(pi/2,0,0))
def wall_clock(x,y,z):
    for k,(r,col) in enumerate([(.45,dark),(.407,gold),(.37,iv)]): disc(x,y+.022*k,z,r,col)
    for n in range(12):
        S(x+.31*cos(n*pi/6),y+.073,z+.31*sin(n*pi/6),.021,.014,.021,dark)
    for dx,dz in [(.17,.19),(-.15,.07)]:R((x,y+.09,z),(x+dx,y+.09,z+dz),.023,dark)
    disc(x,y+.1,z,.045,pink)
def lamp(x,y,z,power=26):
    T(x,y,z-.02,.31,.36,accent,5)
    T(x,y,z-.166,.317,.037,gold)
    T(x,y,z-.193,.285,.018,'fff5ae')
    T(x,y,z+.17,.096,.111,dark)
    S(x,y,z-.218,.105,.105,.091,sun)
    light(x,y,z-.292,power,'ffb457',.42)
def wall_lamp(x,y,z):
    B(x,y+.025,z+.13,.16,.12,.46,wood)
    R((x,y+.074,z+.29),(x,y+.603,z+.29),.034,dark)
    R((x,y+.603,z+.29),(x,y+.603,z+.15),.026,dark)
    lamp(x,y+.603,z)
def standing_lamp(x,y):
    T(x,y,.066,.36,.117,dark)
    T(x,y,1.134,.052,2.17,gold)
    lamp(x,y,2.2,29)
def rug(x,y,w,d,col):
    for j,c in enumerate([col,iv,col]):
        B(x,y,.007+j*.009,w-j*.106,d-j*.106,.014,c,.01)
def envelope():
    h.foundation(20,10)
    group('Floor and walls')
    if shop=='books':
        for j in range(17):
            start=0.
            for k in range(8):
                width=(1.2+(j%3)*.8 if k==0 else 3.65)
                width=min(width,20.-start)
                if width<.03:break
                B(start+width*.5,(j+.5)*10/17,-.036,width-.009,10/17-.009,.072,pick(['e4bb95','efcea9','e8c699','eac094']),.006)
                start+=width
    elif shop=='record':
        for i in range(25):
            for j in range(12):
                B((i+.5)*.8,(j+.5)*10/12,-.038,.797,.827,.074,'f6d5ad' if (i+j)%2 else 'aa6472',.005)
    else:
        for i in range(12):
            for j in range(6):
                B((i+.5)*20/12,(j+.5)*10/6,-.036,20/12-.013,10/6-.013,.072,pick(['f1e4d5','eee0ce','f8e7cf','eddcc9']),.006)
    B(10,-.111,1.522,20.38,.211,3.2,wall,.047)
    B(10,.047,3.081,20.4,.235,.133,trim,.042)
    for x in [-.055,20.055]:
        B(x,1.25,1.504,.192,2.829,3.19,wall,.039)
        B(x,6.3,.24,.175,7.35,.57,accent,.03)
        B(x,6.3,.564,.228,7.418,.111,trim,.022)
        B(x,1.28,3.07,.213,2.86,.138,trim,.025)
    B(10,.058,.15,20,.154,.28,wood)
    for x in (.66,19.34):
        plant(x,.858,0,2.44)
        wall_lamp(x,0,2.35)
    for i,x in enumerate([6.75,13.25]):
        B(x,.13,1.52,1.215,.25,2.982,accent,.045)
        for j in range(8): B(x-.519+j*.148,.27,1.52,.077,.086,2.932,wood,.018)
        if i==0: wall_clock(x,.357,2.2)
        else: wall_lamp(x,.32,2.25)
        B(x,.621,.386,1.16,.83,.78,wood,.043)
        B(x,.621,.785,1.204,.86,.118,trim,.047)
        plant(x,.621,.884,1.39)
    rug(10,9.06,3.58,1.589,accent)
    for i in range(2):
        for side in (-1,1):
            B(10+.125*side,9.03+i*.242,.054,.328,.062,.025,iv,.011,(0,0,side*.56))
    # Low side window boxes and a softly striped border.
    for x in [.236,19.76]:
        for y in [6.48,8.8]:
            B(x,y,.336,.319,1.431,.483,wood,.041)
            B(x,y,.575,.403,1.443,.075,trim,.037)
            for j in range(6):
                S(x,y-.539+j*.21,.693,.182,.19,.18,pick(['789b4e','51885d','7eaa61']))
                S(x-.01,y-.54+j*.21,.842,.066,.066,.103,pick([pink,gold,iv]))

def book_laid(x,y,z,col,w=.56,d=.37,angle=0.):
    for i,(height,lift,color) in enumerate([(.027,.013,col),(.079,.065,iv),(.027,.117,col)]):
        B(x,y,z+lift,w-(.026 if i==1 else 0),d-(.03 if i==1 else 0),height,color,.009,(0,0,angle))
    B(x-w*.129*sin(angle),y+(.5*d-.008)*cos(angle),z+.065,w-.01,.033,.12,col,.013,(0,0,angle))
def spine_row(x,y,z,cols,n=7):
    for i in range(n):
        u=x+i*.165
        ht=pick([.49,.56,.58,.57,.53,.62])
        c=pick(cols)
        B(u,y,z+.5*ht,.159,.342,ht,c,.012)
        B(u,y,z+ht,.121,.292,.009,iv,.003)
        for dz in [.083,ht-.096]:
            B(u,y+.172,z+dz,.129,.01,.028,iv,.003)
def illustration(x,y,z,size,index):
    # Little paper cutouts on the covers and framed artwork.
    if index==0:
        disc(x+.046*size,y,z+.119*size,.203*size,gold)
        disc(x+.132*size,y+.021,z+.159*size,.171*size,tones[0])
        for i in range(5):
            ht=[.29,.18,.25,.15,.21][i]*size
            B(x+(i-2)*.148*size,y+.06,z-.325*size+.5*ht,.144*size,.035,ht,dark,.01)
            B(x+(i-2)*.148*size,y+.083,z-.354*size+ht,.041*size,.01,.039*size,sun,.002)
    elif index==1:
        disc(x+.169*size,y,z+.145*size,.141*size,'ffdf89')
        for i,col in enumerate(['769b97','417c7a','35586e']):
            B(x+[-.123,.185,.041][i]*size,y+.04*i+.021,z+[-.093,-.158,-.24][i]*size,.365*size,.029,.365*size,col,.026,(0,pi*.25,0))
    else:
        for t in [-1,1]:
            S(x+.132*size*t,y,z+.162*size,.075*size,.024*size,.204*size,iv,(0,.15*t,0))
            S(x+.132*size*t,y+.022*size,z+.162*size,.03*size,.008*size,.16*size,pink,(0,.15*t,0))
        S(x,y+.016*size,z-.069*size,.297*size,.049*size,.231*size,iv)
        for k in [-1,1]:
            S(x+.127*size*k,y+.07*size,z-.072*size,.031*size,.012*size,.04*size,dark)
        S(x,y+.07*size,z-.099*size,.03*size,.01*size,.019*size,pink)
def cover(x,y,z,index,size=1.):
    B(x,y,z,.794*size,.123,1.064*size,tones[index],.04)
    B(x-.32*size,y+.069,z,.037*size,.018,.984*size,iv,.005)
    for j in [-1,1]:B(x,y+.079,z+.454*j*size,.669*size,.01,.024,iv,.006)
    illustration(x,y+.093,z,size*.778,index)
def display_base(x,index):
    group('Island %d'%(index+1))
    B(x,2.04,.364,3.416,.853,.684,wood,.045)
    B(x,2.04,.701,3.563,.946,.124,trim,.051)
    for j in range(3):
        B(x+(j-1)*1.082,2.474,.386,.983,.053,.426,tones[index],.021)
        B(x+(j-1)*1.082,2.511,.514,.245,.039,.044,gold,.009)
    rug(x,2.904,3.734,1.914,tones[index])
def rack(x,index):
    cols=[
        ['4f6b7e','385269','497880','608c92','65a8b7','d9875e','d7b489','383946'],
        ['ebb048','bb6846','82afa5','e5bb82','8f5636','ffcd68','7b856b','377770'],
        ['b65568','e38783','fac69f','be7790','ca805c','f0ab84','ad7591','887a98']][index]
    group('Bookshelves %d'%(index+1))
    B(x,.403,1.489,4.853,.628,2.879,wood,.074)
    for i in range(3):
        for j in range(3):
            u=x+(j-1)*1.547;z=.204+i*.816
            B(u,.735,z+.35,1.459,.08,.748,dark,.023)
            B(u,.87,z-.052,1.482,.624,.092,trim,.017)
            if (i+j+index)%4!=1:
                spine_row(u-.589,.985,z,cols,8)
            elif i==2:
                cover(u,1.103,z+.332,index,.61)
            else:
                for k in range(3): book_laid(u-.338,1.009,z+.135*k,pick(cols),.653,.338)
                if i==1: plant(u+.369,.989,z,.854)
                else: spine_row(u+.16,.988,z,cols,3)
    for j in range(4):
        B(x+(j-1.5)*1.547,.72,1.461,.11,.927,2.824,wood,.022)
    B(x,.699,2.653,4.884,1.092,.155,trim,.043)
    B(x,1.102,2.884,4.852,.345,.444,tones[index],.045)
    for side in [-1,1]:
        for off in [.035,-.035]:
            B(x+side*1.278,1.287,2.891+off,1.593,.015,.018,gold,.008)
    text(x,1.289,2.89,'0%d'%(index+1),.322,iv)
    display_base(x,index)
    for j in range(3):
        book_laid(x-1.013,2.113,.772+j*.133,pick(cols),.764,.493)
    cover(x,2.04,1.234,index,.895)
    spine_row(x+.581,2.102,.772,cols,6)

def counter():
    group('Counter and resident clerk')
    rug(3.06,7.513,5.365,4.149,accent)
    group("Front desk")
    B(2.746,8.833,.455,3.733,.79,.84,wood,.064)
    B(5.067,7.74,.461,1.014,3.056,.846,wood,.064)
    B(3.222,8.832,.932,4.831,.964,.142,trim,.074)
    B(5.062,7.306,.932,1.179,2.398,.142,trim,.074)
    for i in range(24):
        B(1.037+.19*i,9.236,.494,.127,.044,.692,trim,.014)
    B(3.21,9.282,.466,2.267,.087,.566,accent,.055)
    text(3.21,9.338,.461,'HELLO!',.31,iv)
    # Register with scanner, receipt reel and screen.
    B(4.785,8.444,1.056,.781,.553,.136,dark,.055)
    B(4.785,8.4,1.151,.724,.428,.077,'90b5b0',.025)
    for i in range(6):
        for j in range(3):
            B(4.508+i*.111,8.29+.117*j,1.205,.091,.082,.042,pink if i==5 else foam,.011)
    B(4.814,8.768,1.414,.821,.108,.465,dark,.04,(.208,0,0))
    B(4.814,8.829,1.432,.686,.028,.331,'74b7c3',.012,(.208,0,0))
    for j in range(2):B(4.814,8.855-.021*j,1.376+j*.093,.482-j*.123,.021,.029,foam,.005)
    T(5.143,7.64,1.041,.172,.057,dark);S(5.143,7.64,1.09,.144,.144,.104,gold)
    T(5.143,7.64,1.208,.031,.083,dark)
    plant(1.247,8.818,1.002,1.22)
    book_laid(2.132,8.781,1.01,accent,.632,.497)

    B(1.378,6.643,.448,1.11,.883,.903,wood,.06)
    B(1.378,6.643,.937,1.194,.942,.121,trim,.057)
    plant(1.378,6.643,1.,1.65)
    h.b.mug(5.09,-6.563,1.005,foam)

def lounge():
    group('Twin chairs')
    rug(16.722,7.541,5.44,4.173,tones[0] if shop!='books' else '8aa497')
    for x in [15.25,17.75]:
        for a in [-1,1]:
            for j in [-1,1]: B(x+.54*a,7.498+.5*j,.196,.165,.164,.396,wood,.046)
        B(x,7.5,.46,1.484,1.409,.347,accent,.149)
        B(x,7.487,.657,1.202,1.161,.176,trim,.085)
        B(x,6.96,.96,1.464,.376,1.186,accent,.181)
        B(x,7.136,1.116,1.185,.207,.647,accent,.092)
        for a in [-1,1]: B(x+.682*a,7.617,.771,.211,1.233,.608,accent,.112)
    T(16.507,8.137,.121,.282,.114,dark)
    T(16.507,8.137,.439,.077,.62,dark)
    T(16.507,8.137,.758,.477,.106,trim)
    T(16.507,8.137,.82,.429,.027,iv)
    plant(19.,8.8,.068,1.94)
    standing_lamp(19.013,6.688)
    if shop=='books':
        book_laid(16.35,8.138,.84,tones[2],.399,.287)
        h.b.mug(16.759,-8.102,.84,tones[1])
        for x in [14.65,17.8]:
            for j in range(3):book_laid(x,8.835,.05+j*.134,tones[j],.691,.507)
def album(x,y,z,r,color,vertical=True):
    for i,(rad,paint) in enumerate([(1.,'2f2834'),(.85,'4b4151'),(.81,'2b2836'),(.74,'554d68'),(.718,'302b39'),(.46,'423750'),(.335,color),(.078,iv)]):
        if vertical:disc(x,y+i*.009,z,rad*r,paint,.025)
        else:T(x,y,z+i*.008,r*rad,.024,paint)
def speaker(x,y,z,r):
    B(x,y,z+.7*r,.823*r,.655*r,1.388*r,'353046',.07)
    B(x,y+.346*r,z+.699*r,.732*r,.073*r,1.264*r,'262332',.04)
    for hgt,rad in [(.451,.319),(1.035,.162)]:
        for j,(mul,col) in enumerate([(1.,trim),(.94,'2c2738'),(.82,'564d6b'),(.62,dark),(.361,'888096')]):
            disc(x,y+.4*r+.017*j,z+hgt*r,rad*r*mul,col)
def deck(x,y,z,k):
    B(x,y,z+.075,1.08*k,.784*k,.154*k,'614c4d',.055)
    B(x,y,z+.157,.987*k,.715*k,.066*k,accent,.032)
    album(x-.07*k,y,z+.202,.278*k,pink,False)
    T(x+.306*k,y-.225*k,z+.232,.069,.142,iv)
    R((x+.306*k,y-.225*k,z+.315),(x+.238*k,y+.072*k,z+.325),.017,iv)
    R((x+.238*k,y+.072*k,z+.325),(x+.098*k,y+.112*k,z+.325),.017,iv)
    T(x+.364*k,y+.193*k,z+.19,.058,.041,gold)
def record_rack(x,index):
    cols=['df705e','f3c879','7fafad','437997','d3648f','ba91ae','9495ca','c15457']
    group('Audio wall %d'%(index+1))
    B(x,.224,1.478,5.057,.437,2.894,dark,.05)
    for j in range(27):
        B(x-2.354+j*.181,.47,1.5,.129,.081,2.63,'4f435c',.012)
    for dx in (-1,1):
        speaker(x+dx*2.017,.735,.35,.954)
        speaker(x+dx*2.017,.735,1.675,.755)
    for z in [.224,1.454,2.638]:
        B(x,.691,z,4.98,.846,.112,trim,.037)
    for j in range(3):
        dx=x+(j-1)*1.01
        for k in range(2):
            z=.923+k*1.157
            if k==1 and j==1: album(dx,.643,z,.499,tones[index])
            else:
                col=cols[(j+3*k+index)%len(cols)]
                B(dx,.721,z,.921,.086,.924,col,.023)
                album(dx,.79,z,.357,pick([gold,iv,pink]))
                B(dx,.86,z-.411,.655,.024,.049,foam,.009)
    B(x,.785,2.864,4.938,.196,.404,tones[index],.047)
    for j in range(18):
        ht=.086+.213*abs(cos(j*.661))
        for side in [-1,1]:
            B(x+side*(.472+j*.105),.895,2.876,.051,.028,ht,'ffcc7f',.009)
    text(x,.89,2.87,'0%d'%(index+1),.32,iv)
    display_base(x,index)
    for j in [-1,0,1]:
        xx=x+j*1.11
        for n in range(6):
            cy=1.791+.093*n;shade=cols[(j*4+index+n)%len(cols)]
            B(xx,cy,1.135-n*.038,.879,.065,.685,shade,.01,(-.13,0,0))
            if n==5: album(xx,cy+.071,1.018,.263,gold)
        B(xx,2.443,.871,.995,.091,.214,trim,.029)
def museum(x,index):
    group('Exhibit %d'%(index+1))
    c=tones[index]
    B(x,.053,1.474,4.76,.086,2.773,['e4b599','c0cfbc','e6c9bd'][index],.041)
    for y,w,ht,col in [(.16,3.569,2.172,wood),(.194,3.467,2.082,'efd6a9'),(.221,3.344,1.988,foam),(.259,3.15,1.838,c)]:
        B(x,y,1.617,w,.05,ht,col,.019)
    z=1.706
    if index==0:
        illustration(x-.45,.32,z,2.173,index)
        for n in range(24):
            dx=random.uniform(-1.44,1.468)
            dz=random.uniform(-.196,.694)
            if -.742<dx<.009 and dz>.02:continue
            S(x+dx,.401,z+dz,.023,.021,.023,'ffcc7f')
        for j in range(5):
            ht=.222+.08*(j%3)
            B(x+.596+j*.214,.411,.736+ht*.5,.18,.051,ht,dark,.01)
            B(x+.596+j*.214,.461,.657+ht,.061,.037,.054,sun,.009)
        B(x,.461,.832,3.118,.032,.226,'3e586d',.008)
        for j in range(18):
            B(x+random.uniform(-1.4,1.4),.5,.808+random.uniform(-.057,.057),.095,.042,.012,pick([iv,'809aac']),.001)
    elif index==1:
        B(x,.296,1.632,3.135,.037,1.81,'b7d4bf',.01)
        disc(x+.675,.359,2.018,.337,'ffc96a')
        for i,(dx,dy,wid,col) in enumerate([(-.808,.282,.735,'769b97'),(.869,.246,.823,'598b79'),(-.191,.342,1.085,'4a7d7e'),(.353,.076,.864,'35586e')]):
            B(x+dx,.393+.039*i,1.04+dy,wid,.058,wid,col,.009,(0,pi/4.,0))
        B(x,.566,.918,3.105,.061,.392,'71a2a8')
        for i in range(15):
            B(x+random.uniform(-1.34,1.34),.612,.952+random.uniform(-.112,.113),.18,.015,.017,iv,.006)
        for j in [-1,1]:
            for k in range(4):
                S(x+j*(1.406-k*.093),.635,.935+k*.078,.125,.042,.236,leaf,(0,.54*j,0))
    else:
        illustration(x,.318,1.466,1.584,index)
        for side in [-1,1]:
            for i in range(3):
                dx=side*(.909+.21*i)
                B(x+dx,.372,1.213,.035,.042,.891,'9aba68')
                for k in range(5):
                    S(x+dx+.096*cos(2*pi*k/5),.417,1.658+.279*cos(2*i)+.096*sin(2*pi*k/5),.073,.037,.066,'fbcbc4')
                disc(x+dx,.438,1.658+.279*cos(2*i),.065,gold)
    B(x,.336,2.865,1.37,.341,.276,dark,.03)
    text(x,.515,2.873,'0%d'%(index+1),.252,iv)
    for sign in [-1,1]:
        cylx=x+sign*1.5
        T(cylx,.781,2.856,.129,.261,dark)
        T(cylx,.781,2.72,.116,.022,sun)
        light(cylx,.805,2.634,13,'ffdbaa',.24)
    # Miniature sculptures, brass stanchions and velvet ropes.
    B(x,2.022,.307,1.227,.863,.643,'e8d1b1',.054)
    B(x,2.013,.655,1.392,.984,.103,'fff2d1',.035)
    B(x,2.453,.433,.69,.029,.196,c,.02)
    for dz in [-.026,.026]:B(x,2.479,.441+dz,.536,.016,.018,iv,.002)
    if index==0:
        for i,co in enumerate([c,gold,'338697']):
            S(x+(.1 if i==1 else -.036),2.01,.851+i*.226,.391-i*.056,.279-i*.032,.161,co,(0,.24-.17*i,0))
    elif index==1:
        for i in range(14):
            t=2*pi*i/14.
            S(x+.371*cos(t),2.015,1.121+.348*sin(t),.124,.124,.111,gold)
        S(x,2.015,1.123,.141,.146,.148,c)
    else:
        S(x,2.031,.956,.246,.226,.265,iv)
        S(x,2.06,1.184,.276,.222,.237,iv)
        for d in [-1,1]:
            S(x+.132*d,2.051,1.458,.073,.071,.227,iv,(0,.18*d,0))
            S(x+.121*d,2.271,1.171,.027,.015,.027,dark)
        S(x,2.293,1.121,.028,.012,.021,pink)
    for d in [-1,1]:
        for j in range(2):
            dx=x+d*(1.401+j*.46)
            T(dx,2.321,.053,.144,.094,dark)
            T(dx,2.321,.334,.037,.618,gold)
            S(dx,2.321,.649,.075,.075,.075,gold)
        for k in range(6):
            def point(n): return (x+d*(1.401+.46*n/6),2.321,.601-.128*sin(pi*n/6))
            R(point(k),point(k+1),.022,c)
def extra_details():
    if shop=='record':
        speaker(14.807,8.844,.037,.641)
        speaker(18.202,8.844,.037,.641)
        deck(16.507,8.137,.857,.709)
        deck(2.955,6.701,.035,1.09)
    else:
        T(16.507,8.126,.966,.093,.364,'338697')
        for i in range(5):
            a=2*pi*i/5
            x,y=16.507+cos(a)*.144,8.126+sin(a)*.129
            R((16.507,8.126,1.027),(x,y,1.44+.086*cos(a)),.016,leaf)
            S(x,y,1.44+.086*cos(a),.11,.11,.088,[pink,gold,iv,pink,iv][i])
        for x in [14.771,18.16]:
            B(x,8.84,.077,.629,.483,.068,wood,.022)
            B(x,8.84,.117,.566,.44,.024,iv,.011)
            for i in range(4):T(x-.193+i*.134,8.811,.151,.051,.024,tones[i%3])

def build(mode):
    global wood,accent,trim,wall,dark,floor,tones,font,shop,labels
    shop=mode
    wood,accent,trim,wall,dark,floor,tones=palette[shop]
    h.setup(False,False)
    face=Path('/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf')
    font=bpy.data.fonts.load(str(face)) if face.is_file() else None
    labels=[]
    scene=bpy.context.scene
    scene.render.resolution_x=1280;scene.render.resolution_y=720
    scene.cycles.samples=7
    scene.cycles.max_bounces=3
    envelope()
    for i,x in enumerate([3.5,10.,16.5]):
        if shop=='books': rack(x,i)
        elif shop=='record': record_rack(x,i)
        else: museum(x,i)
    counter();lounge()
    if shop!='books': extra_details()
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action='DESELECT')
    for ob in labels:ob.select_set(True)
    bpy.context.view_layer.objects.active=labels[0]
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.select_all(action='DESELECT')
    for screen in bpy.data.screens:
        for a in screen.areas:
            if a.type=='VIEW_3D':
                v=a.spaces.active;v.region_3d.view_perspective='CAMERA'
                v.region_3d.view_camera_zoom=10;v.shading.type='SOLID';v.shading.color_type='MATERIAL'
                v.overlay.show_overlays=False
    scene.render.filepath='//../assets/shops/'+shop+'.png'
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src'/('browsing_'+shop+'.blend')),compress=True)
    scene.render.filepath=str(out/(shop+'.png'))
    bpy.ops.render.render(write_still=True)
    from counter_layers import foreground
    foreground(scene,shop,{'Front desk'})

if __name__=='__main__':
    for mode in (sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else palette): build(mode)
