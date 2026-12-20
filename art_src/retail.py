"""Blender 4.5. Run -b --factory-startup -t 3 -P art_src/retail.py [-- cafe ...].
Coordinates are projected by HQ.screen; x right and y toward the camera.
Each independently editable file is saved before rendering.
"""
from pathlib import Path
import math,sys,random
from math import sin,cos,pi
import bpy
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'art_src'))
import hq
from hq import B,S,T,R,group,plant,light
dest=root/'assets/shops'
dest.mkdir(parents=True,exist_ok=True)
# Dark joinery, painted cabinets, glass or fabric accent, striped valances, plaster, floor.
themes={
    'cafe':       ('246461','7eb1a0','f5c175','ae6f42','faead2','ebc79c'),
    'restaurant': ('833c2b','c35c44','f6b246','a6533b','fce4c2','e9bb89'),
    'mart':       ('2a6386','5e9cc2','f2c052','5e9cc2','e9f3ef','dedfd5'),
    'cloth':      ('634a88','ab8eca','f4a8ad','be8ccc','fbebe4','eeddd1'),
    'snackbar':   ('9d411f','e18c44','72aea6','d95538','fee8c7','e6c298'),
    'flower':     ('7a4759','c88095','8eb88c','e7829d','f9ead8','ebd3bf'),
    'bakery':     ('9c5631','d59857','ba5654','dc8240','fff1cf','ecc494'),
}
iv='fff6e5';gold='f3c879'; brass='ce9043';paper='f9e2bc';peach='ef9977'
oak='c38653';brown='77442c';cocoa='583023';ink='293e49';rubber='353341';char='462a24'
green='6da359';sage='81b6a0';coral='ed6761';shell='ffefce';milk='fffaf0'
pick=random.choice
def ring(x,y,z,r,t,color,tilt=False):
    # Smooth turned tube for handles, glaze and rims.
    vs=[];faces=[];n=24;k=8
    for i in range(n):
        a=i*2*pi/n
        for j in range(k):
            b=j*2*pi/k
            xx=cos(a)*(r+t*cos(b)); yy=sin(a)*(r+t*cos(b));zz=t*sin(b)
            vs.append((xx,zz,-yy) if tilt else (xx,yy,zz))
            u=i*k+j;v=i*k+(j+1)%k
            faces.append((u,(u+k)%(n*k),(v+k)%(n*k),v))
    m=bpy.data.meshes.new('Rim');m.from_pydata(vs,[],faces);m.materials.append(hq.b.material(color))
    for f in m.polygons:f.use_smooth=True
    o=bpy.data.objects.new('Rim',m);o.location=x,-y,z;hq.b.group.objects.link(o)
def mat(x,y,w,d,c):
    B(x,y,.014,w,d,.024,c,.012)
    B(x,y,.029,w-.12,d-.12,.012,iv,.005)
    B(x,y,.039,w-.22,d-.22,.01,c,.005)
FOOD=('restaurant','cafe','snackbar','bakery')
def build():
    hq.foundation(20,10)
    group('Parquet and threshold')
    if shop in ('mart','restaurant','cloth'):
        for i in range(20):
            for j in range(10):
                c=floor if (i+j)%2 else ('edd1a8' if shop=='restaurant' else 'f6ead9')
                B(i+.5,j+.5,-.036,.993,.993,.071,c,.017)
    else:
        for j in range(20):
            joints=[0]+[.65+(j%3)*1.036+3.24*k for k in range(6)]+[20]
            for a,b in zip(joints,joints[1:]):
                B((a+b)/2,j*.5+.25,-.038,b-a-.009,.493,.072,pick([floor,floor,'efcfac','f1d9b6']),.009)
    group('Rear wall')
    B(10,-.078,1.36,20.30,.19,2.81,plaster,.047)
    B(10,-.07,2.79,20.37,.233,.125,iv,.04)
    B(10,.034,.12,20,.101,.235,oak,.022)
    for x in (-.061,20.061):
        B(x,.938,1.38,.176,2.18,2.84,plaster,.05)
        B(x,5.98,.215,.156,8.124,.496,tone,.042)
        B(x,6.02,.487,.196,8.15,.112,iv,.022)
    for x,w in [(4,7.92),(16,7.92)]:
        B(x,9.96,.033,w,.071,.104,oak,.01)
    mat(10,9.254,3.52,1.415,dark)
    for j in range(2):
        for sign in [-1,1]:
            B(10+sign*.124,9.14+j*.296,.055,.32,.073,.016,iv,.006,(0,0,.62*sign))
    for x in (6.75,13.25):
        group('Window')
        B(x,.042,1.624,1.925,.164,2.017,dark,.048)
        B(x,.128,1.604,1.776,.057,1.819,'bde2ff',.022)
        S(x+.455,.17,2.122,.196,.034,.19,'ffe494')
        for j in range(5):
            h=[.65,.82,.52,.92,.50][j]
            u=x+(j-2)*.345
            B(u,.177,.707+h*.5,.347,.033,h,['9cc5d2','80a9b6','97c4d4'][j%3],.005)
            for q in range(2):
                for t in range(2):B(u+(q-.5)*.148,.198,.86+.219*t,.081,.01,.095,iv,.004)
        for u in (-.85,0,.85):B(x+u,.209,1.606,.074,.09,1.846,iv)
        B(x,.21,1.748,1.826,.091,.078,iv)
        B(x,.249,.676,2.075,.432,.1,oak,.035)
        B(x,.231,2.531,2.018,.168,.122,iv,.02)
        for j in range(3):B(x,.29,2.432-j*.081,1.915,.19,.058,lightwood,.014,(.12,0,0))
        plant(x+.395,.318,.747,.893)
        plant(x-.326,.311,.742,.672)
        B(x,.887,.034,1.69,.853,.067,tone)
    for x in [3.5,10.,16.5]:
        B(x,2.064,.017,3.52,1.47,.033,tone,.01)
        B(x,2.107,.038,3.34,1.28,.012,iv,.005)
        B(x,2.107,.048,3.20,1.14,.01,tone,.004)
    for x in [.591,19.409]:
        plant(x,.826,0,1.675)
        plant(x,1.43,0,1.141)
    group('Table mat')
    if shop in FOOD:
        for y in (4.75,8.125): mat(16.375,y,4.04,2.28,tone)
    else: mat(16.374,7.29,4.132,2.764,tone)
    # A flat woven rug, with embroidered border and a clover monogram.
    group('Inlaid wayfinding')
    base={'cafe':'c2d3ba','cloth':'ddc4dd','mart':'b8d2d0','restaurant':'edb594','snackbar':'f3c68f','flower':'efd1c6','bakery':'efd3a3'}[shop]
    T(10,5.838,.016,1.74,.027,base)
    ring(10,5.838,.031,1.635,.023,iv)
    ring(10,5.838,.032,1.509,.017,iv)
    for k in range(12):
        a=k*pi/6
        B(10+1.284*cos(a),5.838+1.284*sin(a),.036,.128,.128,.012,iv,.005,(0,0,.785-a))
    for k in range(4):
        a=k*pi/2
        S(10+.421*cos(a),5.838+.421*sin(a),.032,.472,.233,.015,iv,(0,0,-a))
    T(10,5.838,.049,.229,.014,accent)
    T(10,5.838,.058,.155,.005,iv)
def mug(x,y,z,c=iv,k=1):
    T(x,y,z+.029*k,.236*k,.052*k,iv)
    T(x,y,z+.176*k,.147*k,.252*k,c,11)
    T(x,y,z+.305*k,.138*k,.012*k,cocoa)
    S(x-.021*k,y,z+.315*k,.079*k,.06*k,.004*k,'edd6ae')
    ring(x+.166*k,y,z+.194*k,.067*k,.022*k,c,True)
def bunch(x,y,z,c,k=1):
    for j in range(6):
        a=j*2*pi/6
        S(x+k*.084*cos(a),y,z+k*.084*sin(a),k*.076,k*.034,k*.076,c)
    S(x,y+.034*k,z,.064*k,.034*k,.064*k,brass if c==gold else gold)
def vase(x,y,z,c,scale=1):
    S(x,y,z+.136*scale,.123*scale,.123*scale,.145*scale,iv)
    T(x,y,z+.239*scale,.064*scale,.093*scale,iv)
    for i in range(3):
        xx=x+(i-1)*.133*scale; zz=z+(.495+.105*sin(i*1.6))*scale
        R((x,y,z+.24*scale),(xx,y,zz),.009*scale,green)
        bunch(xx,y,zz,c,.71*scale)
def table(x,y):
    group('Refreshment nook')
    T(x,y,.105,.474,.146,dark)
    T(x,y,.48,.121,.839,brass)
    T(x,y,.884,.846,.132,brown)
    T(x,y,.968,.864,.104,iv if shop in ('cafe','flower','cloth','mart') else lightwood)
    for side in [-1,1]:
        u=x+side*1.25
        T(u,y,.313,.383,.503,dark,11)
        T(u,y,.584,.448,.11,tone)
        T(u,y,.657,.436,.071,accent)
        if shop in FOOD:
            # Bent wooden chair backs with upholstered cushions.
            for v in (-.245,.245):
                R((u+side*.31,y+v,.39),(u+side*.405,y+v,1.062),.042,brown)
            B(u+side*.39,y,.967,.149,.819,.362,dark,.069,(0,side*.12,0))
            B(u+side*.32,y,.985,.105,.724,.288,tone,.049)
            B(x+side*.397,y+.063,1.025,.694,.83,.011,iv,.004)
            B(x+side*.397,y+.063,1.034,.643,.777,.011,paper,.004)
            for i in (-1,1):B(x+side*.397,y+.063+i*.321,1.042,.633,.024,.008,tone,.003)
    if shop in FOOD:
        # Keep two clear landing areas for plates.
        T(x,y-.5,1.035,.178,.026,oak)
        for i in (-1,1):
            T(x+i*.082,y-.51,1.139,.064,.192,iv if i==-1 else dark)
            T(x+i*.082,y-.51,1.244,.067,.045,brass)
    elif shop=='flower':vase(x,y,1.022,coral,1.32)
    elif shop=='cloth':
        for j in range(3):B(x-.127,y,1.082+j*.12,.705,.492,.12,[dark,accent,tone][j],.058)
        B(x+.352,y-.032,1.224,.369,.396,.42,iv)
        ring(x+.352,y-.032,1.434,.104,.021,brass,True)
    elif shop=='mart':
        B(x,y,1.252,.738,.55,.48,'efa34f',.062)
        for j in range(3):
            S(x+(j-1)*.187,y+.067,1.527,.146,.168,.117,[green,gold,coral][j])
        for s in [-1,1]:ring(x,y+s*.221,1.54,.208,.032,dark,True)
    else:
        mug(x-.374,y+.184,1.021,dark,.89)
        mug(x+.407,y-.155,1.021,tone,.9)
        vase(x-.049,y-.406,1.021,coral,.814)
    if y<6: return
    group('Corner plant')
    plant(19.26,9.043,0,1.577)
    plant(18.77,9.418,0,1.081)

def service():
    group('Cash register')
    x=3.2;y=7.777
    B(x,y,.43,4.786,1.22,.838,dark,.07)
    B(x,y+.597,.487,4.528,.084,.617,tone,.027)
    for j in range(29):
        B(x+(j-14)*.15,y+.642,.454,.071,.064,.528,lightwood if shop in ('cafe','bakery','restaurant') else tone,.018)
    B(x,y,.956,4.934,1.375,.207,oak,.055)
    B(x,y,1.068,4.947,1.388,.067,lightwood,.027)
    # Keep the right 90 cm free for handing drinks across the side of the counter.
    B(x+.67,y+.154,1.199,.574,.367,.136,ink)
    B(x+.667,y+.153,1.541,.789,.143,.576,ink,.047,(.16,0,0))
    B(x+.667,y+.235,1.535,.684,.016,.463,'9bd5ce',.01,(.16,0,0))
    for j in range(3):B(x+.585,y+.261+j*.017,1.66-j*.094,.395 if j!=2 else .274,.02,.031,dark,.008,(.16,0,0))
    B(x+1.25,y+.357,1.21,.302,.412,.173,ink,.047)
    B(x+1.25,y+.306,1.311,.224,.156,.041,'ace2d9')
    for j in range(3):B(x+1.179+j*.073,y+.443,1.307,.049,.053,.037,[coral,gold,green][j])
    # Receipt holder and small shopping bags
    for j in range(0 if shop=='cafe' else 2):
        u=x-1.216+j*.565
        B(u,y+.013,1.445,.521,.381,.687,iv if j==0 else tone,.029)
        for sign in [-1,1]:
            ring(u,y+sign*.114,1.807,.113,.021,brown,True)
        bunch(u,y+.217,1.427,accent,.68)
    # Bell
    T(x-.17,y+.26,1.144,.149,.09,ink)
    S(x-.17,y+.26,1.198,.124,.124,.106,gold)
    T(x-.17,y+.26,1.313,.042,.063,brown)
    T(x-.17,y+.26,1.354,.059,.043,gold)
    plant(x-1.929,y,1.107,.941)
    plant(.887,9.087,0,1.624)
    B(x,y+.704,.535,1.42,.126,.529,dark,.054)
    for i in [-1,1]:S(x+i*.467,y+.777,.534,.05,.041,.05,gold)
    bunch(x,y+.772,.526,accent,1.119)
    if shop=='cafe':
        from counter_layers import espresso
        espresso()

def bay(x,j):
    group('Shop display '+str(j+1))
    # Shelf frame, tiled wall inset and painted drawers.
    B(x,.072,1.389,4.327,.15,2.727,dark,.044)
    B(x,.166,1.407,4.137,.083,2.457,plaster if shop!='cloth' else 'eadbed',.03)
    for i in [-1,1]:
        B(x+i*2.096,.56,1.404,.105,.97,2.667,tone)
    B(x,.343,2.706,4.389,.764,.121,lightwood,.031)
    B(x,.54,.281,4.295,1.131,.567,dark,.041)
    for i in range(4):
        u=x+(i-1.5)*1.042
        B(u,1.099,.319,1.016,.103,.452,tone)
        B(u,1.172,.422,.296,.077,.073,gold)
    B(x,.762,.638,4.391,1.403,.177,lightwood,.034)
    # Tailored awnings or flush valance
    shade=shop in ('bakery','restaurant','snackbar','flower')
    if shade:
        for i in range(13):
            u=x+(i-6)*.338
            col=valance if i%2==0 else iv
            # Keep the upper row visible from the high viewing angle.
            if shop in ('bakery','flower'):
                B(u,.617,2.723,.34,.43,.106,col,.026,(.4,0,0))
                B(u,.824,2.588,.34,.129,.175,col,.055)
            else:
                B(u,.781,2.648,.34,.57,.106,col,.026,(.4,0,0))
                B(u,1.035,2.468,.34,.129,.205,col,.055)
    else:
        B(x,.72,2.606,4.422,.229,.242,dark,.044)
        B(x,.776,2.491,4.357,.086,.052,gold,.011)
        for i in [-1,0,1]:S(x+i*1.43,.823,2.621,.073,.051,.07,'ffdd91')
    light(x,1.04,2.23,5.,'ffc481',.548)
    if shop=='restaurant' and j==1:
        group('Open kitchen')
        for i in range(7):
            for h in range(4):
                B(x+(i-3)*.558,.273,1.053+h*.361,.547,.062,.354,'f0c191' if (h+i)%2 else iv,.014)
        for side in (-1,1):
            u=x+side*1.628
            R((u,.58,2.7),(u,.58,2.248),.026,brass)
            T(u,.58,2.155,.211,.197,dark,5)
            S(u,.58,2.064,.132,.132,.105,'fff1a6')
            for i in range(3): T(u+(i-1)*.29,.692,1.03,.124,.544,[tone,iv,sage][i])
        return
    if shop=='cloth': clothes(x,j)
    elif shop=='flower': florist(x,j)
    else:
        if shop in ('cafe','restaurant','snackbar'):
            B(x,.417,1.7,4.069,.539,.087,lightwood)
            for i in range(8):
                u=x+(i-3.5)*.442
                col=[dark,paper,tone,accent][i%4]
                T(u,.423,1.919,.138,.352 if i%2 else .29,col)
                T(u,.423,2.112 if i%2 else 2.08,.154,.058,brown)
                B(u,.551,1.919,.143,.034,.102,iv,.018)
        else:
            B(x,.576,1.491,4.071,.855,.093,lightwood)
        product(x,j)
    for i in [-1,1]:
        B(x+i*1.452,1.476,.658,.476,.035,.206,dark,.008)
        for q in [0,1]:B(x+i*1.452,1.499,.691-q*.062,.284 if q==0 else .208,.01,.021,iv,.005)

def toast(x,y,z):
    B(x,y,z+.096,.65,.475,.146,iv,.053)
    for i in range(2):B(x,y,z+.208+i*.125,.496,.32,.114,oak,.041)
    B(x,y,z+.401,.467,.286,.033,'fcdc96',.012)
    B(x+.058,y+.027,z+.44,.148,.137,.043,'fff0ae',.014)
def cake(x,y,z):
    T(x,y,z+.024,.344,.055,iv)
    T(x,y,z+.218,.279,.343,'f1bf8b')
    for h in [.175,.369]:
        T(x,y,z+h,.29,.084,iv)
    for i in range(5):
        a=2*pi*i/5
        S(x+.17*cos(a),y+.17*sin(a),z+.405,.078,.08,.057,iv)
    S(x,y,z+.511,.092,.083,.116,coral)
    S(x+.02,y,z+.607,.054,.046,.026,green)
def coffee(x,j):
    if j==0:
        u=x-.882
        B(u,.567,1.203,1.543,.665,.948,dark,.086)
        B(u,1.042,1.489,1.543,.402,.343,ink,.063)
        B(u,1.029,.81,1.625,.526,.148,ink,.042)
        for i in [-1,1]:
            v=u+.333*i
            T(v,1.066,1.29,.167,.133,brass)
            mug(v,1.147,.873,iv,.935)
            S(v,1.26,1.502,.096,.059,.097,iv)
        for i in range(3):
            v=x+.52+.534*i
            mug(v,1.063,.734,[iv,accent,dark][i])
            T(v,.546,1.065,.187,.651,[tone,cocoa,iv][i])
            T(v,.546,1.396,.2,.083,brass)
    else:
        for i in range(4):
            u=x+(i-1.5)*.867
            B(u,.78,.813,.758,.949,.139,oak,.032)
            if j==1:cake(u,.824,.887)
            else:
                B(u,.518,1.129,.621,.382,.443,'cf8445',.165)
                toast(u,1.038,.885)

def product(x,j):
    if shop=='cafe':coffee(x,j)
    else:other_goods(x,j)

def render(key):
    global shop,dark,tone,accent,valance,plaster,floor,lightwood
    shop=key
    dark,tone,accent,valance,plaster,floor=themes[shop]
    lightwood=['e5b78e','efbb83','f0ce93','e8c396','d8ab80','e8ba8b','f1c892'][list(themes).index(shop)]
    hq.setup(False,True)
    sc=hq.s
    sc.cycles.samples=6;sc.cycles.max_bounces=3
    build()
    for j,x in enumerate([3.5,10.,16.5]):bay(x,j)
    if shop in FOOD:
        table(16.375,4.75)
        table(16.375,8.125)
    else: table(16.375,7.375)
    service()
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                v=area.spaces.active
                v.region_3d.view_perspective='CAMERA'
                v.region_3d.view_camera_zoom=10
                v.shading.type='SOLID';v.shading.color_type='MATERIAL'
                v.overlay.show_overlays=False
    sc.render.filepath='//../assets/shops/'+shop+'.png'
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src'/('retail_'+shop+'.blend')),compress=True)
    sc.render.filepath=str(dest/(shop+'.png'))
    bpy.ops.render.render(write_still=True)
    from counter_layers import foreground
    foreground(sc,shop,{'Cash register','Lever espresso machine'})

def dinner(x,j):
    for i in range(4):
        u=x+(i-1.5)*.973
        y=.933 if i%2==0 else .71
        c=[iv,tone,iv,shell][i]
        B(u,y,.79,.913,.839,.111,brown,.055)
        T(u,y,.88,.378,.077,iv)
        if j==0:
            T(u,y,1.043,.221,.267,c,15)
            T(u,y,1.18,.303,.014,'ca632e')
            for k in range(8):
                a=k*.785
                S(u+.182*cos(a),y+.146*sin(a),1.195,.072,.064,.041,[green,coral,iv][k%3])
            for t in (0,.083):R((u-.085+t,y,1.157),(u+.175+t,y-.268,1.536),.017,ink)
        elif j==1:
            T(u,y,.944,.343,.065,'bc6226')
            S(u+.102,y,1.021,.199,.294,.112,iv)
            S(u+.121,y,1.132,.095,.106,.049,gold)
            for t in range(4):
                B(u-.158+cos(t*1.43)*.08,y+.259*sin(t*1.43),1.019,.101,.115,.094,[green,gold,coral][t%3],.043)
        else:
            T(u,y,1.015,.236,.176,c,14)
            for t in range(13):
                a=t*2*pi/13
                S(u+.219*cos(a),y+.168*sin(a),1.136,.12,.063,.124,'77ad47' if t%2 else green,(.24,.38,a))
            for t in range(5):
                S(u+.113*cos(t*1.25),y+.117*sin(t*1.25),1.241,.066,.081,.066,[coral,gold,iv][t%3])
def convenience(x,j):
    for row in range(2):
        z=.754+row*.786
        for i in range(6):
            u=x+(i-2.5)*.653
            y=.869 if row==0 else .612
            col=['fbaf4b','95c8c0','d58081','e8d8a9','9a89bd','abcecd'][i]
            if j==0:
                # Rice triangles w seaweed wrapping and a tiny colored flavor seal.
                B(u,y,z+.055,.592,.366,.103,col)
                S(u,y,z+.313,.247,.173,.253,iv)
                B(u,y+.118,z+.212,.227,.172,.291,'36413e',.045)
                S(u,y+.185,z+.441,.057,.024,.055,col)
                if row==0:
                    S(u,y-.343,z+.313,.254,.161,.235,iv)
                    B(u,y-.197,z+.162,.225,.102,.304,ink)
            elif j==1:
                if row==0:
                    for z1 in range(3):
                        B(u,y,z+.125+z1*.216,.553,.554,.209,col,.061)
                        B(u,y+.279,z+.125+z1*.216,.277,.022,.102,iv,.014)
                else:
                    B(u,y,z+.232,.424,.344,.434,col,.096)
                    T(u,y,z+.488,.1,.104,dark)
                    B(u+.044,y,z+.561,.227,.152,.064,gold,.028)
                    B(u,y+.178,z+.209,.262,.021,.168,iv,.008)
            elif i%3==0:
                T(u,y,z+.041,.178,.055,dark)
                T(u,y,z+.208,.036,.396,brass)
                T(u,y,z+.422,.252,.318,col,6)
                S(u,y,z+.613,.049,.049,.066,brass)
            elif i%3==1:plant(u,y,z,.777)
            else:
                for k in range(2):B(u,y,z+.154+k*.244,.557,.541,.258,[accent,col][k],.106)
def treats(x,j):
    if j==1:
        for i in range(6):
            u=x+(i-2.5)*.612
            c=[sage,'c28552','e8c099','e39773','bc8d7f',gold][i]
            T(u,.843,1.087,.173,.618,c,13)
            for k in range(5):S(u+.156*cos(k*1.26),.843+.153*sin(k*1.26),.866,.046,.041,.049,cocoa)
            T(u,.843,1.415,.245,.078,iv)
            T(u,.843,1.522,.028,.241,dark)
            B(u,1.065,1.128,.211,.033,.133,iv)
        return
    for i in range(3):
        u=x+(i-1)*1.287
        B(u,.877,.8,1.136,.919,.142,ink,.054)
        if j==0:
            for k in range(4):
                T(u,.877,.933+k*.104,.39,.099,('d59445','fbc867')[k%2])
            for k in range(3):S(u+.209*cos(k*2.074),.877+.165*sin(k*2.074),1.309,.097,.064,.03,[green,iv,coral][k])
        else:
            for k in range(3):
                xx=u+(k-1)*.325
                R((xx,1.419,.942),(xx,.471,.958),.021,oak)
                for t in range(3):S(xx,.58+t*.242,.991,.134,.147,.139,['ac6033','d28948','b66533'][t])
def bread(x,j):
    for row in range(2):
        z=.743+row*.809
        for i in range(5):
            u=x+(i-2)*.774
            y=.948 if not row else .652
            B(u,y,z+.034,.72,.711,.067,oak)
            if j==0:
                B(u,y,z+.254,.61,.594,.379,'d78539',.167)
                for n in range(3):
                    S(u-.152+.155*n,y,z+.389,.114,.271,.076,'f1b466')
                B(u,y,z+.47,.153,.115,.061,iv,.026)
            if j==1:
                for k in range(-3,4):
                    t=k*pi/7
                    S(u+.264*sin(t),y+.171-.229*cos(t),z+.225,.101,.192-abs(k)*.024,.166-abs(k)*.024,'d6924f' if k%2 else 'f2b45f',(.16,0,-t))
            if j==2:
                ring(u,y,z+.171,.205,.103,'d18b51')
                ring(u,y,z+.239,.205,.089,['f6a2a5','a85b38','f19e9a','fff3df','efa393'][i])
                for k in range(8):
                    a=k*.785
                    B(u+.187*cos(a),y+.187*sin(a),z+.326,.049,.028,.021,[iv,gold,coral][k%3],.006,(0,0,a))
def clothes(x,j):
    cols=['bb7051','61948d','e79891','f3be68','708bb0']
    if j==0:
        R((x-2,.531,2.147),(x+2,.531,2.147),.047,brass)
        for i in range(4):
            u=x+(i-1.5)*.952
            c=cols[i]
            ring(u,.533,2.096,.097,.025,brown,True)
            for sign in [-1,1]:
                R((u,.531,2.017),(u+sign*.331,.561,1.836),.021,oak)
                B(u+sign*.32,.671,1.504,.208,.269,.697,c,.072,(0,sign*-.328,0))
                B(u+sign*.107,.811,1.731,.118,.053,.219,iv,.026,(0,sign*.41,0))
            B(u,.642,1.389,.572,.337,.872,c,.094)
            for k in range(3):S(u,.817,1.487-k*.156,.036,.026,.037,iv)
    if j==1:
        B(x,.553,1.427,4.076,.977,.1,lightwood)
        for r in [0,1]:
            for i in range(4):
                y=.843 if not r else .656; z=.747+r*.738
                u=x+(i-1.5)*.953;c=cols[i+r]
                T(u,y,z+.068,.382,.113,c)
                S(u,y,z+.192,.31,.275,.233,c)
                S(u,y,z+.455,.081,.081,.086,iv)
    if j==2:
        R((x-2,.524,2.223),(x+2,.524,2.223),.04,brass)
        for i in range(6):
            u=x+(i-2.5)*.617
            c=cols[(i+1)%5]
            ring(u,.533,2.131,.125,.038,oak,True)
            B(u-.074,.611,1.501,.278,.117,1.143,c,.029)
            B(u+.072,.737,1.631,.244,.12,.856,c,.03)
            for zz in [1.357,1.284]:B(u+.072,.793,zz,.248,.029,.041,iv,.009)
            for k in range(4):T(u-.177+k*.068,.611,.897,.018,.123,c)
def florist(x,j):
    B(x,.516,1.461,4.078,.846,.115,lightwood)
    for row in range(2):
        z=.756+row*.759
        for i in range(5):
            u=x+(i-2)*.786
            y=.913 if not row else .592
            if j==2:
                plant(u,y,z,.847 if row else 1.0)
            else:
                T(u,y,z+.145,.169,.298,[iv,sage,tone][(i+row)%3],14)
                T(u,y,z+.267,.244,.089,iv)
                for t in [-1,0,1]:
                    xx=u+t*.177;zz=z+.633-.101*abs(t)
                    R((u,y,z+.168),(xx,y,zz),.021,green)
                    S(xx-.07,y,z+.42,.106,.032,.044,green,(0,.6,0))
                    if j==0:bunch(xx,y,zz,gold,.853)
                    else:
                        S(xx,y,zz,.122,.109,.131,[coral,'f59191','ca4458'][i%3])
                        ring(xx,y+.104,zz,.065,.024,'ae3e42',True)
def other_goods(x,j):
    {'bakery':bread,'restaurant':dinner,'snackbar':treats,'mart':convenience}[shop](x,j)

if __name__=='__main__':
    for key in sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else themes:
        render(key)
