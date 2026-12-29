"""R1 expansion, rendered independently of the original apartment.
blender -b -t 6 -P art_src/terrace.py -- day night mask
"""
import os, sys, random
from pathlib import Path
import bpy
from mathutils import Vector
from math import sin, cos, pi, tau
root = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'art_src'))
import flat as f
from flat import b,B,S,T,R,plant,group,oak,cream,ivory,teal,walnut,rose,mint,ink,gold
out = root/'assets/morning/terrace'
out.mkdir(parents=True,exist_ok=True)
args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['day','night','mask']

def remove(name):
    col=bpy.data.collections[name]
    for ob in list(col.objects): bpy.data.objects.remove(ob,do_unlink=True)
    bpy.data.collections.remove(col)

def floor():
    group('Base')
    B(10,5,-.55,110,110,.2,'29385b' if f.night else '335673',0)
    B(10,5,-.23,20.36,10.35,.36,'ac724f',.099)
    B(10,5,-.062,20.24,10.19,.112,'e7bc8d',.042)
    rng=random.Random(247)
    for j in range(25):
        cuts=[0]+[.65+j%3*.82+2.84*k for k in range(6) if .65+j%3*.82+2.84*k<15.94]+[16]
        for a,d in zip(cuts,cuts[1:]):
            B((a+d)/2,.2+.4*j,-.018,d-a-.009,.393,.04,rng.choice(['ddb38e','e8c49f','e6bc96','dfb98b']),.009)
    for j in range(20):
        for i in range(10):
            if 6<=j<=9:continue
            col=(['bed7d8','dbe7e4'] if j>=10 else ['e6ccae','f4dfbd'])[(i+j)%2]
            B(.26+.52*i,.25+.5*j,.009,.515,.494,.026,col,.008)
    for x,w,c in [(2.64,5.45,'fce6c7'),(8,5.39,'fff1d8'),(13.36,5.48,'f6dfd1')]:
        B(x,-.085,1.115,w,.204,2.53,c,.054)
        B(x,.03,.092,w,.078,.19,'bd8b6c')
        B(x,-.083,2.374,w,.226,.08,ivory)
    for x in [-.067,5.3,10.7,16.065]:
        B(x,.72,1.07,.19,1.69,2.41,cream,.05)
        B(x,1.86,.53,.19,.72,1.15,cream,.046)
        B(x,1.86,1.12,.215,.77,.088,'eabe88')
    for x,a,d in [(-.067,2.2,10),(16.065,2.2,4.03),(16.065,5.,6.45),(16.065,8.45,10)]:
        B(x,(a+d)/2,.145,.186,d-a,.4,cream,.044)
        B(x,(a+d)/2,.358,.21,d-a+.02,.082,'efc997')
    for x in [5.3,10.7]:
        B(x,4.995,.44,.2,1.61,.96,cream,.04)
        B(x,4.995,.92,.235,1.67,.096,'d9a774')
        B(x,8.66,.215,.2,2.67,.51,cream,.04)
        B(x,8.66,.48,.225,2.67,.075,oak)
    # Long runner in the lounge; room behind the sofa stays open.
    for ob in bpy.data.collections['Television'].objects: ob.location.y-=1.28
    for ob in bpy.data.collections['Rug'].objects:
        ob.location.y=-3.58+(ob.location.y+3.58)*1.34
        if ob.dimensions.y>2.: ob.scale.y*=1.34
    for ob in bpy.data.collections['Leaves'].objects:
        if ob.location.x>5: ob.location.y-=1.63

def study():
    group('Desk rug')
    for y,w,d,h,col in [(7.29,3.29,2.97,.026,'ca8266'),(7.29,3.2,2.88,.047,'ffdbad'),(7.29,3.02,2.68,.064,'e9af87')]:
        B(14.3,y,h,w,d,.034,col,.016)
    for i in range(11):
        B(12.98+.265*i,8.57,.086,.098,.078,.012,cream,.01,(0,0,.785))
    group('Two desks')
    B(14.31,5.108,.695,3.45,.184,1.4,cream,.064)
    B(14.31,5.12,1.395,3.47,.204,.074,oak)
    B(14.31,5.73,.87,3.47,1.045,.153,oak,.065)
    for x in [12.72,14.29,15.9]: B(x,5.71,.442,.135,.92,.826,'b47a56')
    for i,(x,col,accent) in enumerate([(13.37,'5b8f94','a9d9cd'),(15.16,'d77862','fabd98')]):
        B(x,5.74,.958,1.27,.858,.029,accent,.014)
        B(x,5.51,1.267,1.057,.094,.672,ink,.04,(-.14,0,0))
        B(x,5.567,1.275,.961,.041,.558,col,.019,(-.14,0,0))
        if i==0:
            for j in range(4): B(x-.115*(j==3),5.62-j*.014,1.13+j*.098,.61 if j<3 else .38,.038,.032,ivory if j<3 else gold,.009)
        else:
            # A tiny picture of the hills on Bubu's monitor.
            S(x+.203,5.606,1.394,.092,.017,.093,'ffe2a0')
            for k in [-1,1]: S(x+.155*k,5.633,1.175,.243,.025,.094,'f8bc8f' if k<0 else '934d50',(0,k*.25,0))
        B(x,5.878,.995,1.042,.571,.063,'414358',.03)
        for j in range(3):
            for k in range(9): B(x-.349+k*.087,5.702+j*.092,1.036,.072,.073,.022,'212739',.006)
        B(x,6.056,1.029,.314,.123,.011,'85808d',.004)
        b.mug(x+(.625 if i else -.625),-6.067,.962,col)
        for j in [-1,1]:
            for k in [-1,1]: R((x+j*.2,7.12+k*.205,.489),(x+j*.304,7.12+k*.31,.089),.049,walnut)
        B(x,7.13,.555,.851,.805,.199,oak,.095)
        B(x,7.11,.675,.81,.77,.146,accent,.071)
        B(x,7.467,.901,.864,.178,.748,col,.086,(-.17,0,0))
        B(x,7.552,.995,.768,.109,.369,accent,.052,(-.17,0,0))
        for off in [-.182,.182]: S(x+off,7.61,1.02,.038,.02,.038,ivory)
    b.pens(14.19,-5.89,.949)
    T(14.26,5.424,.991,.219,.074,walnut)
    R((14.26,5.42,1.),(14.26,5.45,1.686),.033,'9d653d')
    T(14.26,5.45,1.71,.257,.326,'ffcc7f' if f.night else 'ffd280',6)
    S(14.26,5.46,1.561,.128,.13,.08,'fff5ae')
    if f.night: f.light(14.27,5.68,1.48,9,'ffb46c',.26)
    # Books and two small brass pulls on the shared cabinet.
    B(14.294,6.08,.418,.384,.218,.723,'b87752',.021)
    for z in [.277,.599]:
        B(14.294,6.194,z,.336,.062,.283,'eab37b',.021)
        S(14.294,6.248,z,.052,.039,.048,gold)
    group('Bench')
    # Shared stack of sketchpads on a low storage chest.
    B(11.59,9.37,.27,1.4,.66,.49,'ae684c',.064)
    B(11.59,9.35,.547,1.48,.72,.105,oak,.045)
    for i in range(3):
        B(11.58,9.325,.656+i*.089,.534,.445,.086,b.COL[i+1],.019,(0,0,i*.1))
    plant(11.127,9.32,.6,.804)
    f.books(11.95,9.354,.606,3)

def laundry():
    group('Laundry')
    B(.814,9.115,.577,1.179,1.124,1.117,'fcf9f2',.105)
    for y,r,col in [(9.69,.411,'8eaeb0'),(9.731,.334,cream),(9.77,.294,'497787')]:
        T(.813,y,.545,r,.056,col,10,(pi/2,0,0))
    S(.73,9.808,.641,.083,.018,.04,'99ced4',(0,-.6,0))
    B(.801,9.679,1.001,.99,.042,.135,mint)
    for i in range(2): S(1.05+i*.134,9.71,1.008,.054,.024,.055,ivory)
    for i,col in enumerate([mint,ivory,rose]):
        B(.773,9.082,1.192+i*.121,.81,.589,.134,col,.061)
    T(1.966,9.213,.329,.389,.563,oak,11)
    for z in [.16,.36,.577]: T(1.966,9.213,z,.413,.044,walnut)
    for i in range(6): S(1.98+.16*cos(i),9.21+.145*sin(i),.633+.049*i,.198,.174,.13,[ivory,mint,'f7bf93'][i%3])
    plant(4.68,9.332,.015,1.52)
    group('Base details')
    for i in range(9): B(3.26,8.19+.147*i,.045,1.47,.148,.04,['89bfc2',ivory,'a7d1cd'][i%3],.018)

def flowers(x,y,z,n):
    for i in range(n):
        u=x+.261*i
        h=.31+.122*sin(i*1.7)
        R((u,y,z),(u,y,z+h),.018,'488351')
        for side in [-1,1]: S(u+side*.089,y,z+h*.46,.139,.073,.044,'75aa57',(0,-side*.61,0))
        for j in range(5):
            a=tau*j/5
            S(u+.071*cos(a),y+.058*sin(a),z+h+.053*sin(a),.07,.065,.068,[ivory,'f78470','ffbc47'][i%3])
        S(u,y+.047,z+h+.03,.056,.046,.043,gold)

def rail(x,y,w,n):
    for i in range(n+1):
        a=x+w*i/n
        B(a,y,.441,.071,.076,.889,ivory,.02)
    for z in [.135,.881]: B(x+w/2,y,z,w+.077,.12,.106,ivory)
    B(x+w/2,y,.955,w+.114,.161,.081,'4e887f')

def canopy():
    # Alternating canvas gores with a scalloped hem.
    x,y=17.98,2.23
    for k in range(12):
        vs=[];fs=[]
        for j,(r,h) in enumerate([(.015,2.76),(.48,2.705),(1.09,2.509),(1.526,2.278),(1.53,2.217)]):
            for i in range(9):
                a=tau*(k+i/8)/12
                z=h-(.144*sin(i*pi/8) if j==4 else 0)
                vs.append((x+r*cos(a),-y+r*sin(a),z))
                n=len(vs)-1
                if j*i: fs.append((n-10,n-1,n,n-9))
        m=bpy.data.meshes.new('Awning'); m.from_pydata(vs,[],fs);m.update()
        m.materials.append(b.material(cream if k%2 else 'f4a34a'))
        o=bpy.data.objects.new('Summer cotton',m)
        b.group.objects.link(o)
        o.modifiers.new('Piping','SOLIDIFY').thickness=.021
        for face in m.polygons: face.use_smooth=True
        a=tau*k/12
        S(x+1.53*cos(a),y-1.53*sin(a),2.213,.042,.042,.065,'c97b39')
    T(x,y,2.776,.087,.121,walnut)
    T(x,y,1.385,.048,2.74,walnut)

def terrace():
    group('Deck')
    for i in range(25):
        B(18,.2+.4*i,-.003,3.99,.38,.068,['b77a53','c88761','cf926e','cc8455'][i%4],.015)
    for x in [16.18,19.87]:
        B(x,5,.039,.12,9.986,.075,oak)
    for y in [4.52,7.436]:
        B(16.056,y,.048,.328,1.81,.076,ivory)
        for x in [16.025,16.126]: B(x,y,.095,.022,1.806,.031,walnut)
    # Thresholds to the bedroom and study, kept free.
    for y in [2.08,3.756,5.24,6.44,8.57]:
        B(16.059,y,.58,.135,.12,1.18,ivory)
    for y,d in [(2.95,1.746),(5.84,1.22)]:
        B(16.065,y,1.149,.148,d,.137,ivory)
        B(16.065,y,.68,.148,d,.061,ivory)
    rail(16.09,0,3.93,12)
    for i in range(31): B(20.,i/3,.453,.071,.069,.891,ivory)
    for z in [.125,.892]: B(20,5,z,.135,10.08,.096,ivory)
    B(20,5,.959,.155,10.1,.082,'4e887f')
    # Overhead string lights, kept on the far edges of the deck.
    for i in range(4):
        y=i*3.28
        B(19.997,y,1.144,.087,.094,2.304,walnut)
        if i==3:break
        for j in range(12):
            a=(19.992,y+j*.2733,2.27-.397*sin(j*pi/12))
            d=(19.992,y+(j+1)*.2733,2.27-.397*sin((j+1)*pi/12))
            R(a,d,.017,'5b4942')
            if j%2==1:
                T(a[0],a[1],a[2]-.044,.035,.106,walnut)
                S(a[0],a[1],a[2]-.14,.079,.079,.108,'ffcc7f' if f.night else cream)
                if f.night and j in [3,9]: f.light(a[0]-.128,a[1],a[2]-.201,4,'ffab58',.147)
    group('Cafe')
    for radius,col,h in [(1.689,'eedba2',.066),(1.602,'4b9290',.075),(1.47,'81bfaf',.088)]:
        T(17.986,2.502,h,radius,.024,col)
    for side,col in [(-1,'84b6ab'),(1,'ea9472')]:
        x,y=17.98+side*1.041,2.773
        for i in [-1,1]:
            for j in [-1,1]: R((x+.244*i,y+.249*j,.529),(x+.319*i,y+.293*j,.086),.038,ivory)
        T(x,y,.544,.487,.132,ivory)
        T(x,y,.648,.46,.11,col)
        for i in range(10):
            a=i*.258-1.161
            u=x+.464*side*cos(a);v=y+.464*sin(a)
            R((u,v,.55),(u,v,1.073),.022,ivory)
            if i>0:R(prev,(u,v,1.073),.052,ivory)
            prev=(u,v,1.073)
        S(x+side*.32,y,.838,.181,.311,.273,col)
    T(17.98,2.406,.158,.426,.112,walnut)
    T(17.98,2.406,.5,.103,.75,walnut)
    T(17.98,2.406,.889,.729,.142,oak)
    T(17.98,2.406,.966,.712,.06,'ffe2b7')
    for side,col in [(-1,teal),(1,rose)]: b.mug(17.98+.406*side,-2.547,.994,col)
    T(17.986,2.751,1.022,.197,.051,ivory)
    S(17.986,2.751,1.109,.148,.127,.087,'e49139')
    canopy()
    for x in [16.516,19.534]:
        plant(x,.524,.06,1.48)
    group('Citrus')
    x,y=19.312,5.98
    T(x,y,.407,.404,.744,'cb7050',13)
    T(x,y,.739,.539,.133,'e79a6b')
    T(x,y,.822,.448,.048,'694533')
    R((x,y,.789),(x,y,2.14),.091,walnut)
    for i in range(9):
        a=i*2.399
        u=x+.381*cos(a);v=y+.354*sin(a);z=1.725+i*.089
        S(u,v,z,.42,.401,.403,['599c51','85b856','6ead4e'][i%3])
        S(u+.401*cos(a),v+.404*sin(a),z+.17,.134,.137,.144,'ff9c23')
    S(x,y,2.475,.445,.421,.413,'9cbe5d')
    group('Balustrade')
    rail(16.055,9.968,3.936,12)
    for x in [16.862,19.185]:
        B(x,9.434,.317,1.4,.633,.539,'bf6945',.055)
        B(x,9.434,.57,1.513,.734,.141,'e69973',.045)
        B(x,9.434,.655,1.371,.613,.042,'604336')
        for shift in [-.107,.097]: flowers(x-.556+shift,9.434+shift,.657,5)
    plant(19.541,8.43,.07,1.35)
    group('Air')
    b.lamp(18,-6.5,7,340 if f.night else 796,5,(18,-4,0),'99baff' if f.night else 'ffe9ce')
    if f.night: f.light(17.95,2.65,1.93,42,'ffb456',.347)

def render(mode):
    f.night=mode in ('night','preview_night')
    f.preview=mode.startswith('preview')
    f.setup()
    sc=f.s
    sc.camera.data.ortho_scale=25.
    # Overscan 48 left, 50 top at 64 logical pixels per metre. Preserve all
    # original bed, sink, sofa, acting and optional prop screen coordinates.
    sc.camera.location += sc.camera.rotation_euler.to_matrix() @ Vector((112/64,-40/64,0))
    sc.render.resolution_x,sc.render.resolution_y=(1600,900) if f.preview else (2240,1260)
    f.base();f.flat_kitchen.furnish(b);f.dining();f.wet();f.lounge();f.bedroom()
    remove('Base');remove('Study')
    floor();study();laundry();terrace()
    if mode=='day':
        bpy.context.preferences.filepaths.save_version=0
        sc.render.filepath='//../assets/morning/terrace/day.png'
        bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src/terrace.blend'),compress=True)
    if mode=='mask':
        # Front layers packed by tests/bake_terrace.gd.
        ids=['Table','Wash','Bath','Sofa','Coffee','Television','Two desks','Bed','Leaves',
             'Cafe','Citrus','Balustrade','Laundry','Bench']
        for ob in sc.objects:
            name=ob.users_collection[0].name
            code=ids.index(name)+1 if name in ids else 0
            ob.color=(code/16,0,0,1)
        m=bpy.data.materials.new('Occluder IDs');m.use_nodes=True
        n=m.node_tree
        em=n.nodes.new('ShaderNodeEmission')
        n.links.new(n.nodes.new('ShaderNodeObjectInfo').outputs['Color'],em.inputs[0])
        n.links.new(em.outputs[0],next(x for x in n.nodes if x.type=='OUTPUT_MATERIAL').inputs[0])
        bpy.context.view_layer.material_override=m
        sc.view_settings.view_transform='Raw';sc.view_settings.look='None'
        sc.cycles.use_denoising=False;sc.cycles.samples=1
    sc.render.filepath=str((out if mode in ('day','night') else Path(os.environ.get('TERRACE_SCRATCH',str(out))))/(mode+'.png'))
    bpy.ops.render.render(write_still=True)

for mode in args: render(mode)
