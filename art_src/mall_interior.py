"""Three cutaway galleries. Blender 4.5, -b -t 2 -P art_src/mall_interior.py [-- 1 2 3].
Same 20 x 10 floor and softbox camera as hq.py. Positive y faces the viewer.
Doors line y=1.90. Ascending tracks run x=15.375..18.875, z=.08..1.82.
"""
import sys, math, bpy, random
from pathlib import Path
from math import pi, sin, cos, radians
root = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'art_src'))
import hq
from hq import B, R, S, T, group, plant, light, books
from retail import mat, ring, mug, bunch, vase
out = root/'assets/mall'
out.mkdir(exist_ok=True,parents=True)
cream='fff3da'; snow='fffaf2'; gold='e0a250'; brass='b37737'; walnut='845735'
sea='246473'; aqua='65bcb9'; coal='203247'; lit='fff5ae'; coral='ef7153'; green='63945e'
rose='f28492'; honey='ffbe4e'; wood='da9b64'; teal='13898b'; whiteblue='dcefff'
shops=[
    [('MUSE','674d79','cb95b1'),('BLOOM','3b795b','f09094'),('MART','216692','68bcab')],
    [('BOOKS','985235','f4c06e'),('VINYL','393853','d5847a'),('STUDIO','196f78','e29154')],
    [('CINEMA','293354','a93447'),('BISTRO','ad3924','faaf5b'),('COFFEE','205845','6ca88b')]
]
def glass(color,opacity):
    m=hq.b.material(color)
    tree=m.node_tree
    n=next(n for n in tree.nodes if n.type=='BSDF_PRINCIPLED')
    n.inputs['Alpha'].default_value=opacity
    n.inputs['Roughness'].default_value=.16
    n.inputs['Specular IOR Level'].default_value=.45
    m.diffuse_color=(*m.diffuse_color[:3],opacity)
def label(x,y,z,text,size,color,spacing=1.05):
    # The built-in Blender font keeps the editable signs portable.
    data=bpy.data.curves.new(text,'FONT')
    data.align_x=data.align_y='CENTER'
    data.body=text;data.size=size;data.space_character=spacing
    data.extrude=.012;data.bevel_depth=.009;data.bevel_resolution=1
    data.materials.append(hq.b.material(color))
    o=bpy.data.objects.new(text,data)
    hq.b.group.objects.link(o)
    o.location=(x,-y,z);o.rotation_euler=(pi*.5,0,0)
def star(x,y,z,r,c):
    vs=[(0,0,0)]
    for i in range(10):
        a=pi*.2*i
        k=r*(.53 if i%2 else 1.)
        vs.append((k*sin(a),0,k*cos(a)))
    m=bpy.data.meshes.new('Golden star')
    m.from_pydata(vs,[],[(0,1+(i+1)%10,1+i) for i in range(10)])
    m.materials.append(hq.b.material(c))
    ob=bpy.data.objects.new('Star',m);ob.location=x,-y,z
    hq.b.group.objects.link(ob)
    ob.modifiers.new('Plush','SOLIDIFY').thickness=r*.24
    mod=ob.modifiers.new('Soft tips','BEVEL');mod.width=.033;mod.segments=3
def building(n):
    group('Limestone and bronze shell')
    base=['2a5168','394462','204659'][n-1]
    B(10,5,-(1.55 if n>1 else .65),120,120,.12,base,0)
    # Leave the mezzanine open around the atrium.
    regions=[(10,5,20,10)] if n==1 else [(10,2.5,20,5),(10,8.5,20,3),(3.25,6,6.5,2),(16.75,6,6.5,2)]
    for x,y,w,d in regions:
        B(x,y,-.28,w,d,.42,base,.04)
    for x in (-.06,20.06):
        B(x,5,-.22,.18,10.2,.49,base,.058)
        B(x,5,-.025,.21,10.2,.105,gold,.04)
        B(x,.96,1.59,.215,2.16,3.27,cream,.061)
        B(x,5.95,.16,.16,8,.35,cream,.036)
        B(x,5.95,.352,.18,8,.08,gold,.023)
        for y in (2.1,4.1,7.63,9.89):
            T(x,y,.33,.097,.66,brass)
            S(x,y,.686,.107,.107,.107,lit)
    # The lower balcony fascia and light band wrap around each block.
    B(10,10.06,-.276,20.28,.154,.536,cream,.065)
    B(10,10.142,-.147,20.22,.046,.058,gold,.018)
    B(10,10.148,-.245,20.23,.05,.074,lit,.02)
    if n>1:
        B(10,9.99,-.86,20.1,.13,.78,coal)
        for i in range(27):
            x=.37+.74*i
            B(x,10.063,-.88,.66,.04,.658,('548395','447489','32505c','9ac0c4')[i%4])
            B(x+.028,10.093,-.644,.524,.027,.043,'ffdd91')
        rail(0,20,9.946,.54)
    else:
        mat(10,9.32,3.42,1.34,sea)
        for i in range(2):
            for sign in [-1,1]:B(10+.146*sign,9.06+i*.32,.049,.39,.084,.017,cream,.006,(0,0,.624*sign))
        for x in [3.94,16.06]: B(x,9.984,.074,7.87,.112,.15,wood)
    group('Terrazzo inlay')
    shades=[('ede2ce','f3e8d6'),('deeaee','f0ece3'),('f3d7bd','f4e4d2')][n-1]
    for i in range(20):
        for j in range(10):
            if n>1 and (6<=i<=13) and j in [5,6]:
                if i in [6,13]:
                    B(6.25 if i==6 else 13.75,j+.5,-.042,.493,.992,.084,shades[0],.007)
                continue
            B(i+.5,j+.5,-.042,.992,.992,.084,shades[(i//2+j//2)%2],.008)
    for y in (2.8,2.89,8.55,8.64):
        B(10,y,.002,19.8,.034,.006,'c99853',0)
    for x in (.8,4.84,10.,14.4,19.2):
        for y in (2.85,8.59):
            B(x,y,.012,.17,.17,.012,brass,.002,(0,0,pi/4))
            B(x,y,.019,.117,.117,.006,cream,0,(0,0,pi/4))
    B(10,-.062,1.585,20.32,.16,3.3,cream,.063)
    B(10,-.018,3.235,20.4,.28,.157,snow,.046)
    for x in [.08,6.03,11.815,17.035,19.92]:
        B(x,1.04,1.55,.228,2.106,3.19,cream,.04)
        B(x,2.087,1.454,.224,.105,2.99,'daceba',.033)
        B(x,2.15,1.47,.041,.025,2.68,lit,.009)
        B(x,2.118,.136,.277,.192,.285,brass,.035)
        B(x,2.118,2.79,.277,.192,.156,gold,.026)
    for x in [.5,5.768,11.68,16.86,19.62]:
        plant(x,2.197,0,1.33)
def rail(x0,x1,y,h):
    # Recessed glass with a slim two-colour rounded cap.
    x=(x0+x1)/2;w=x1-x0
    B(x,y,h/2,w,.049,h,'70c1cf',.013)
    B(x,y,.065,w,.147,.13,sea,.015)
    B(x,y,h,w,.11,.084,brass,.027)
    B(x,y,h+.047,w,.069,.023,'ffde91',.011)
    k=math.ceil(w/1.5)
    for i in range(k+1):
        u=x0+i*w/k
        T(u,y,h/2,.045,h,gold)
        T(u,y,.084,.087,.13,brass)
        if i:
            for q in [0,.091]:
                B(u-w/k*.54+q,y+.031,h*.55,.032,.009,h*.41,'e0fbfd',.002,(0,.42,0))
def toy(x,y,z,r,c,k=0):
    S(x,y,z+r*.76,r*.71,r*.64,r*.86,c)
    S(x,y,z+r*1.83,r,r*.89,r*.893,c)
    for sign in (-1,1):
        S(x+r*.676*sign,y,z+r*2.43,r*.349,r*.252,r*(.67 if k else .35),c)
        S(x+r*.36*sign,y+r*.828,z+r*1.82,r*.079,r*.068,r*.109,'422e28')
        S(x+r*.62*sign,y+r*.641,z+r*1.62,r*.155,r*.114,r*.095,'f28a82')
    S(x,y+r*.86,z+r*1.6,r*.196,r*.103,r*.128,snow)
    S(x,y+r*.969,z+r*1.64,r*.067,r*.047,r*.036,'422e28')
def shopfront(index,x,w,theme):
    title,dark,color=theme
    group(title+'  |  display')
    B(x,.072,1.447,w,.18,2.96,dark)
    B(x,1.032,.014,w,2.02,.058,'d7a878')
    B(x,.243,1.12,1.56,.111,2.159,'263b43',.033)
    for u in (-.82,.82):
        B(x+u,.92,1.182,.096,1.77,2.39,cream,.023)
        B(x+u,1.891,1.117,.117,.22,2.28,dark)
        B(x+u,2.009,1.18,.036,.029,2.234,gold,.008)
    mat(x,2.285,1.681,.687,color)
    for u in (-.338,.338):
        B(x+u,.314,1.14,.623,.074,2.143,'4e7176')
        B(x+u,.372,.664,.62,.062,.062,brass)
        B(x+u*.298,.436,.944,.046,.079,.407,gold)
    # Each window carries merchandise from the corresponding tenant.
    for sign in (-1,1):
        u=x+sign*(w*.25+.44)
        span=w*.5-.932
        B(u,.222,1.232,span,.092,2.358,color)
        B(u,1.077,.216,span,1.69,.428,dark,.034)
        B(u,1.129,.444,span,1.686,.095,'efd2a7',.027)
        B(u,1.925,.215,span-.159,.045,.067,gold,.011)
        # Compress the deep shop displays to fit the sight line underneath
        # the marquee at this camera angle. Keep the plinth fixed.
        group(title+(' left window' if sign<0 else ' right window'))
        display(u,sign,title,dark,color)
        for piece in hq.b.group.objects:
            piece.location.y=.61*piece.location.y-.748
            piece.scale.y*=.61
            piece.location.z=.49+.78*(piece.location.z-.49)
            piece.scale.z*=.78
        group(title+'  |  glass')
        B(u,1.954,1.365,span,.035,1.79,'b0eef8',.01)
        for side in (-1,1):
            B(u+(span*.5-.051)*side,1.966,1.264,.088,.118,2.035,dark)
        for dx in (.37,.475):
            B(u+dx,1.975,1.67,.042,.012,.556,'e0fbfd',.003,(0,.43,0))
        light(u,1.37,2.096,7,'ffe4b5',.35)
    group(title+'  |  lightbox')
    B(x,1.12,2.961,w,2.194,.49,dark,.089)
    B(x,1.09,3.208,w-.069,2.129,.063,color,.028)
    B(x,1.045,3.241,w-.265,1.746,.031,dark,.022)
    for j in range(3):
        B(x, .516+j*.497,3.263,w-.65,.059,.036,color,.017)
    B(x,2.016,2.641,w-.03,.454,.763,dark,.067)
    B(x,2.249,2.666,w-.088,.046,.647,color,.02)
    B(x,2.285,2.673,w-.172,.046,.577,dark,.017)
    label(x,2.327,2.669,title,.491,lit,1.14)
    for s in (-1,1):
        star(x+s*(w*.5-.414),2.323,2.663,.145,honey)
    B(x,2.141,2.292,w,.428,.079,cream)
    if title in ['COFFEE','BLOOM','BISTRO']:
        for j in range(15):
            u=x+(j-7)*w/15
            B(u,2.265,2.253,w/15,.458,.126,color if j%2==0 else cream,.023,(.381,0,0))
            B(u,2.47,2.142,w/15,.112,.208,color if j%2==0 else cream,.052)
    else:
        B(x,2.264,2.289,w-.097,.289,.055,'ffdd91',.012)
        if title=='CINEMA':
            for j in range(21): S(x+(j-10)*.249,2.321,2.995,.041,.038,.045,lit)
def display(u,sign,title,dark,c):
    if title=='MUSE':
        R((u-.82,.93,1.929),(u+.82,.93,1.929),.031,brass)
        for j in (-1,1):
            x=u+j*.394
            col=(rose if sign<0 else '506c9d') if j>0 else (honey if sign<0 else aqua)
            ring(x,.939,1.857,.065,.019,brass,True)
            for a in [-1,1]:
                R((x,.956,1.801),(x+a*.248,.957,1.688),.018,wood)
                B(x+a*.283,1.08,1.378,.19,.241,.59,col,.061,(0,-a*.287,0))
                B(x+a*.089,1.245,1.539,.127,.043,.207,cream,.028,(0,a*.464,0))
            B(x,1.121,1.242,.486,.312,.849,col,.095)
            for k in range(3):S(x,1.283,1.376-k*.134,.026,.023,.028,cream)
            T(x,1.45,.561,.278,.134,col)
            S(x,1.45,.642,.223,.21,.132,col)
    elif title=='BLOOM':
        for j in range(2):
            y=.74+j*.745
            z=.52 if j else 1.
            if not j:B(u,y,.725,1.786,.771,.544,'ddae80')
            for i in range(3):
                x=u+(i-1)*.563
                vase(x,y,z,[honey,'f04d45',rose,snow][(i+j+sign)%4],1.26)
    elif title=='MART':
        for j in range(3):
            z=.494+j*.477
            B(u,.99,z,1.599,1.39,.07,cream)
            for i in range(5):
                x=u+(i-2)*.289
                col=[honey,coral,aqua,'b0d8f1','fecf9b'][((i//2)+j+sign)%5]
                if j==1:
                    T(x,1.35,z+.192,.106,.307,col,9)
                    T(x,1.35,z+.363,.079,.065,dark)
                else:
                    B(x,1.332,z+.199,.246,.274,.333,col)
                B(x,1.469,z+.211,.182,.03,.088,cream,.008)
    elif title=='BOOKS':
        for j in range(3):
            z=.479+j*.467
            B(u,1.183,z,1.765,.951,.058,wood)
            books(u-.79,1.463,z+.024,16)
    elif title=='VINYL':
        B(u,1.22,.663,1.675,1.212,.328,wood)
        for j in (-1,1):
            x=u+.421*j
            B(x,.571,1.343,.764,.117,.834,cream if j>0 else dark)
            T(x,.682,1.343,.322,.061,'211f34',10,(pi/2,0,0))
            T(x,.739,1.343,.115,.065,coral if sign>0 else honey,10,(pi/2,0,0))
            B(x,1.502,1.139,.582,.461,.702,'3a2a33',.051)
            for z,r in [(.988,.161),(1.296,.098)]:
                T(x,1.737,z,r,.069,brass,10,(pi/2,0,0))
                T(x,1.778,z,r*.76,.048,coal,10,(pi/2,0,0))
    elif title=='STUDIO':
        for a in (-1,1):R((u,1.,1.987),(u+.517*a,1.52,.513),.048,wood)
        hq.frames(u,1.415,1.286,1.187,.998,'80bdce' if sign<0 else 'f39880')
        B(u,1.51,.831,1.301,.239,.071,wood)
    elif title=='CINEMA':
        B(u,.728,1.253,1.768,.316,1.684,brass,.068)
        B(u,.906,1.253,1.651,.085,1.561,dark)
        S(u,1.019,1.257,.653,.053,.586,c if sign>0 else sea)
        toy(u,1.211,.53,.486,cream if sign>0 else 'edab6f',sign>0)
        star(u-.607,1.249,1.733,.133,lit)
        star(u+.563,1.251,1.916,.076,lit)
    elif title=='BISTRO':
        for j in [-1,1]:
            x=u+j*.385
            R((x,.89,2.282),(x,.89,1.967),.022,walnut)
            S(x,.89,1.645,.301,.291,.349,'dc4837')
            T(x,.89,1.325,.144,.103,brass)
            T(x,.89,1.985,.144,.091,brass)
            T(x,1.488,.686,.224,.315,cream,14)
            T(x,1.488,.831,.305,.031,coral)
            for k in range(4):
                S(x+.17*cos(k*1.57),1.488+.17*sin(k*1.57),.884,.091,.091,.088,honey if k%2 else green)
            R((x,1.488,.858),(x+.211,1.47,1.328),.023,walnut)
    elif title=='COFFEE':
        for j in range(2):
            z=.499+.666*j
            B(u,1.202,z,1.481,1.115,.084,wood)
            for k in range(3):
                mug(u+(k-1)*.441,1.45,z+.046,cream if (k+j)%2 else dark,1.112)
def elevator(n):
    group('Sky lift')
    x=18.4
    B(x,1.0,1.583,2.624,1.747,3.166,sea,.062)
    B(x,1.876,1.13,1.936,.078,2.274,coal)
    for d in (-1,1):
        B(x+d*1.019,1.936,1.179,.108,.182,2.342,gold)
        B(x+d*.456,1.915,1.121,.892,.041,2.22,'5d94ad')
        B(x+d*.469,1.947,1.261,.754,.017,1.751,'8ebbc8')
        for z in (.639,1.78):
            B(x+d*.463,1.967,z,.871,.042,.067,cream)
        B(x+d*.123,1.991,1.054,.047,.073,.371,brass)
    B(x,1.17,3.127,2.731,2.05,.192,gold)
    B(x,1.936,2.639,2.737,.272,.758,sea,.063)
    B(x,2.091,2.661,1.476,.067,.628,coal,.033)
    label(x,2.148,2.65,str(n)+'F',.563,lit)
    for d in (-1,1):
        B(x+d*.947,2.09,2.65,.069,.054,.409,'ffdd91')
        B(x+d*1.179,1.896,.988,.164,.115,.36,coal)
        S(x+d*1.179,1.981,1.008,.048,.036,.048,lit)
    B(x,2.011,.045,2.107,.291,.09,brass)
    mat(x,2.448,2.021,.552,sea)
def escalator(n):
    group('Twin escalators')
    steel='657d91'
    B(17.217,6.125,.069,4.3,2.393,.137,steel,.057)
    a=math.atan2(1.74,3.5)
    length=math.hypot(1.74,3.5)
    for y in [5.,6.125,7.25]:
        B(17.206,y,.753,length+.053,.131,.411,'374a60',.029,(0,-a,0))
        B(17.124,y,1.359,length,.068,.929,'70c1cf',.015,(0,-a,0))
        B(17.124,y,1.825,length,.113,.137,coal,.044,(0,-a,0))
        B(17.124,y,1.724,length,.109,.042,gold,.018,(0,-a,0))
        for x,z in [(15.325,.511),(18.965,2.257)]:
            B(x,y,z,.438,.123,.793,steel,.061)
            B(x,y,z+.415,.527,.137,.129,coal,.057)
            if y>5.:
                S(x,y+.072,z+.116,.069,.036,.066,'fff5ae')
    for y in [5.565,6.688]:
        for k in range(15):
            x=15.375+k*.25
            z=.08+1.74*k/14
            B(x,y,z-.106,.249,1.062,.213,steel,.01)
            B(x-.111,y,z,.031,1.063,.027,'f7cc7f',.005)
            B(x,y,z+.001,.187,.985,.025,'394e60',.005)
        B(19.074,y,1.66,.341,1.064,.36,steel)
        B(15.166,y,.081,.25,1.067,.063,steel)
def atrium(n):
    group('Atrium')
    if n>1:
        for y in [4.954,7.044]: rail(6.426,13.574,y,.688)
        for x in [6.426,13.574]:
            B(x,6,.36,.059,2.094,.619,'70c1cf')
            B(x,6,.681,.127,2.125,.092,brass)
            B(x,6,.065,.14,2.15,.13,sea)
        # Recessed shops seen through the glass railing on the storey below.
        B(10,4.98,-1.022,7,.11,1.36,sea)
        for k in range(8):
            x=6.976+k*.864
            B(x,5.11,-1.121,.81,.168,1.293,'377380' if k%2==0 else 'c37952')
            B(x,5.198,-.723,.823,.113,.237,'f4e6c3')
            B(x,5.261,-.851,.832,.103,.055,lit)
            B(x,5.198,-1.239,.734,.11,.702,'263344')
        for x in [6.9,8.153,11.847,13.1]:
            T(x,5.663,-.596,.015,1.187,brass)
            S(x,5.663,-.436,.122,.119,.122,lit)
        light(10,5.91,-.11,12,'ffbf72',.34)
        if n==3:
            for x,y,z,r in [(9.07,6,.63,.383),(10.02,6.18,1.263,.597),(10.974,6,.677,.318)]:
                T(x,y,(z-1.5)/2,.026,z+1.5,brass)
                star(x,y,z,r,honey)
                star(x,y+.09,z,r*.709,lit)
            return
    for x in ([7.58,12.42] if n==1 else []):
        for i in range(4):
            B(x,5.73+i*.178,.416,1.883,.147,.134,wood,.024)
        for dx in [-.654,.654]:
            B(x+dx,6,.216,.12,.575,.405,sea,.027)
        plant(x+(-.686 if x<10 else .686),5.32,0,1.61)
    rise=0 if n==1 else -1.739
    for radius,z,thick,col in [(1.2,.1,.2,brass),(1.106,.22,.184,cream),(1.03,.322,.033,'49bdd2'),(.302,.548,.476,gold),(.676,.826,.132,cream),(.609,.907,.063,'78cedc'),(.15,1.157,.528,gold)]:
        T(10,6,z+rise,radius,thick,col)
    for radius,z,col in [(1.041,.338,cream),(.647,.925,gold)]:
        ring(10,6,z+rise,radius,.053,col)
    for j in range(8):
        a=j*pi/4.
        for k in range(6):
            r=.54+k*.072
            r1=r+.072
            def p(d,k):return (10+d*cos(a),6+d*sin(a),rise+1.-.019*k*k+.012*k)
            R(p(r,k),p(r1,k+1),.038,'8cdfe6')
        S(*p(r1,6),.119,.112,.079,'bde2ff')
    star(10,6,1.637+rise,.418,honey)
    star(10,6.083,1.638+rise,.305,lit)
def kiosk(n):
    group('Service island')
    x,y=2.5,6.213
    mat(x,y,2.646,1.966,[aqua,rose,'f3bc6c'][n-1])
    if n==1:
        B(x,y,.428,2.259,1.109,.821,sea,.113)
        B(x,y,.855,2.375,1.162,.136,wood,.067)
        B(x,y+.575,.415,2.03,.036,.546,'2f727a')
        label(x,y+.626,.419,'INFO',.33,lit,1.21)
        B(x-.385,y,1.055,.126,.169,.271,coal)
        B(x-.385,y,1.268,.826,.153,.503,coal,.048,(-.18,0,0))
        B(x-.385,y+.085,1.265,.744,.045,.401,'70bbbe',.024,(-.18,0,0))
        T(x+.261,y+.22,.949,.172,.055,coal)
        S(x+.261,y+.22,.997,.142,.142,.108,gold)
        T(x+.261,y+.22,1.112,.05,.049,brass)
        vase(x+.812,y, .916,rose,1.42)
        for j in range(3):
            B(1.659+j*.564,5.618,1.002,.514,.338,.258,[rose,aqua,honey][j])
            B(1.659+j*.564,5.613,1.134,.088,.347,.018,cream)
    if n==2:
        B(x,y,.447,1.862,1.253,.807,'de667b',.094)
        B(x,y-.56,1.602,1.856,.128,1.592,'63c1c6')
        B(x,y,2.412,1.987,1.338,.421,rose,.088)
        label(x,y+.679,2.439,'LUCKY',.29,snow,1.17)
        B(x,y,.806,1.839,1.26,.135,cream)
        for d in (-1,1):
            B(x+d*.861,y+.59,1.556,.12,.116,1.564,rose)
            B(x+d*.862,y,1.556,.062,1.075,1.509,'b0eef8')
        for j in [0,1]:
            for k in range(3):
                toy(x+(k-1)*.496,y-.257+j*.524,1.088-j*.242,.229,[honey,rose,cream][(j+k)%3],k%2)
        B(x,y+.592,1.55,1.645,.037,1.373,'b0eef8')
        T(x+.152,y,1.988,.041,.482,steel_blue)
        for sign in (-1,1):
            R((x+.152,y,1.8),(x+.152+sign*.145,y,1.607),.041,cream)
        B(x,y+.748,.757,1.816,.428,.159,cream,.063)
        T(x-.523,y+.809,.932,.043,.232,coal)
        S(x-.523,y+.82,1.059,.093,.089,.091,rose)
        T(x+.488,y+.827,.87,.123,.076,honey)
        B(x,y+.632,.367,.716,.072,.38,coal,.033)
    if n==3:
        B(x,y-.57,.934,2.264,.382,1.817,'dd8979',.19)
        for dx,c in [(-.854,honey),(-.383,'ffd299'),(.387,'76babf'),(.851,'ffa898')]:
            B(x+dx,y-.57,1.842,.51,.371,.909,c,.181)
        for j in (-1,1):
            B(x+j*.963,y-.13,.601,.279,1.164,.838,'e88473',.12)
        B(x,y,.348,2.271,1.291,.585,'d56454',.165)
        B(x,y,.658,1.949,1.091,.191,'ffc9aa',.078)
        toy(x-.52,y-.06,.696,.481,cream,1)
        star(x+.503,y-.303,1.213,.49,honey)
        for j in (-1,1):
            R((x+j*.894,y-.394,.758),(x+j*1.02,y-.367,2.307),.018,brass)
            S(x+j*1.02,y-.367,2.393,.284,.254,.351,'e9787f' if j>0 else '79c7de')
        label(x,y+.682,.335,'PHOTO',.276,cream,1.153)
steel_blue='556681'
def render(n):
    hq.setup(False,True)
    sc=hq.s
    sc.cycles.samples=6
    sc.cycles.max_bounces=3
    sc.cycles.transparent_max_bounces=6
    sc.render.threads_mode='FIXED'
    sc.render.threads=2
    glass('70c1cf',.32);glass('b0eef8',.046);glass('e0fbfd',.32)
    building(n)
    for i,(x,w) in enumerate([(3.10,5.756),(9.,5.633),(14.50,4.957)]):
        shopfront(i,x,w,shops[n-1][i])
    elevator(n);atrium(n);escalator(n);kiosk(n)
    group('Hall edge greenery')
    for x in [.512,19.47]:plant(x,9.305,0,1.836)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                v=area.spaces.active
                v.region_3d.view_perspective='CAMERA'
                v.region_3d.view_camera_zoom=10
                v.shading.type='SOLID';v.shading.color_type='MATERIAL'
                v.overlay.show_overlays=False
    sc.render.filepath=f'//../assets/mall/level{n}.png'
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src'/f'mall_level{n}.blend'),compress=True)
    sc.render.filepath=str(out/f'level{n}.png')
    bpy.ops.render.render(write_still=True)
if __name__=='__main__':
    for n in (sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [1,2,3]):
        render(int(n))
