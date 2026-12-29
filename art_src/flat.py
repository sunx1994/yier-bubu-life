"""Blender 4.5 -b -t 5 -P art_src/flat.py -- day night mask
Continuous dollhouse. Plan coordinates go right and down, Blender Y points back.
One orthographic camera supplies the game projection used in scripts/flat.gd.
"""
from pathlib import Path
import bpy, sys, random, math
from math import pi,sin,cos,radians
from mathutils import Vector
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'art_src'))
import rooms as b, flat_kitchen
out=root/'assets/flat'
out.mkdir(exist_ok=True)
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['day','night','mask']
cream='fff3df'; oak='dca26d'; walnut='9b6648'; ink='44465c'; teal='5c9993'; gold='ebb455'; ivory='fff8ed'; mint='a2ccc1'; rose='da7867'
def B(x,y,z,w,d,h,c,e=.025,r=(0,0,0),name=None): return b.box(x,-y,z,w,d,h,c,e,r,name)
def S(x,y,z,w,d,h,c,r=(0,0,0)): return b.ball(x,-y,z,w,d,h,c,r)
def T(x,y,z,w,h,c,t=10,r=(0,0,0)): return b.tube(x,-y,z,w,h,c,t,r)
def R(a,z,w,col):return b.rod((a[0],-a[1],a[2]),(z[0],-z[1],z[2]),w,col)
def plant(x,y,z,size=1):b.plant(x,-y,z,size)
def group(name):b.newgroup(name)
def light(x,y,z,power,color='ffbc76',size=.3):
    b.lamp(x,-y,z,power,size,(x,-y,0),color,True)
def frames(x,y,z,w,h,c):
    B(x,y,z,w,.084,h,'b27952',.03)
    B(x,y+.047,z,w-.085,.032,h-.086,cream,.016)
    B(x,y+.065,z,w*.75,.02,h*.72,c,.01)
    S(x-w*.14,y+.084,z+.112,.076,.013,.081,'ffce6b')
    for u in [-1,1]: S(x+w*.115*u,y+.082,z-.111,w*.24,.015,h*.11,'75a691' if u<0 else '416f77',(0,u*.34,0))
def books(x,y,z,n):
    for i in range(n):
        h=random.uniform(.28,.44)
        B(x+.103*i,y,z+h*.5,.098,.25,h,b.COL[i%len(b.COL)],.01)
        B(x+.103*i,y+.129,z+h*.26,.07,.016,.015,'ffe2b3',.004)
        B(x+.103*i,y,z+h,.067,.204,.005,cream,.001)
def window(x,w,z=1.49,h=1.42):
    B(x,.059,z,w,.14,h,'292b5c' if night else 'bde2ff')
    for j in range(6):
        col=['292a52','393674','3a4b73'] if night else ['b6cdd4','99bcc8','c8dadd']
        a=x-w*.414+w*j/6
        ht=[.51,.43,.62,.3,.37,.56][j]
        B(a,.145,z-h*.5+ht/2,w*.16,.04,ht,col[j%3])
        if night:
            for i in range(2):
                B(a,.172,z-h/2+ht-.095-.152*i,.064,.015,.088,'ffcf7e',.004)
    if night and x>11: S(x+w*.25,.128,z+.3,.138,.042,.138,'ffdd91')
    for dx in [-w/2,0,w/2]: B(x+dx,.169,z,.083,.165,h+.09,ivory)
    for dy in [-h/2,h/2]: B(x,.164,z+dy,w+.26,.285,.097,ivory)
    B(x,.158,z+.125,w,.155,.042,ivory)
    R((x-w*.56,.28,z+h/2+.09),(x+w*.56,.28,z+h/2+.09),.032,walnut)
    for side in [-1,1]:
        for j in range(4):
            a=x+side*(w*.49-j*.092)
            S(a,.29+.022*(j%2),z,.082,.087,h*.56,['efbd8a','f7d39e'][j%2])
        B(x+side*(w*.49-.135),.34,z-.16,.37,.084,.085,oak)
def setup():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    global s
    s=b.sc=bpy.context.scene
    b.night=night;b.mats={};b.meshes={};random.seed(247)
    s.render.engine='CYCLES'
    s.cycles.samples=3 if preview else 10
    s.cycles.max_bounces=3;s.cycles.diffuse_bounces=2;s.cycles.glossy_bounces=1
    s.cycles.sample_clamp_indirect=2;s.cycles.use_denoising=True
    s.render.resolution_x=1280 if preview else 1792
    s.render.resolution_y=720 if preview else 1008
    s.render.resolution_percentage=100
    s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGBA'
    s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast'
    s.world=bpy.data.worlds.new('Sky');s.world.use_nodes=True
    bg=next(x for x in s.world.node_tree.nodes if x.type=='BACKGROUND')
    bg.inputs[0].default_value=(.32,.44,.94,1) if night else (.83,.91,1,1)
    bg.inputs[1].default_value=.34 if night else .56
    group('Camera and daylight')
    cam=bpy.data.cameras.new('Whole flat');cam.type='ORTHO';cam.ortho_scale=20
    camera=bpy.data.objects.new('全屋 · 正交',cam)
    b.group.objects.link(camera);s.camera=camera
    yaw,alt=radians(7),radians(38)
    view=Vector((sin(yaw)*cos(alt),-cos(yaw)*cos(alt),sin(alt)))
    target=Vector((8,-4,21/(64*cos(alt))))
    camera.location=target+view*26
    camera.rotation_euler=(-view).to_track_quat('-Z','Y').to_euler()
    if night:
        b.lamp(7,-10,8,460,7,(8,-4,1),'dae2ff')
        b.lamp(13,1,6,330,4,(11,-3,1),'96afff')
        for x,y,z,p in [(2.5,2,2.65,50),(8.4,2.2,2.63,65),(15.06,1,1.52,35),(1.6,5.8,2.5,22),(14.8,6.5,1.7,23)]:
            light(x,y,z,p,'ffb86d',.52)
        b.lamp(10,-3,7,280,6,(11,-5,0),'ffc590')
    else:
        b.lamp(3,-6,9,980,6,(4,-2,.5),'ffebce')
        b.lamp(13.6,-8,8,835,6,(11,-4,.3),'ffe6c2')
        b.lamp(9,1,6,820,5,(9,-4,0),'d6eeff')
        b.lamp(0,-2,4,210,3.6,(4,-4,.5),'fff4e8')
def base():
    group('Base')
    B(8,4,-.55,110,110,.2,'29385b' if night else '335673',0)
    B(8,4,-.23,16.36,8.35,.36,'ac724f',.099)
    B(8,4,-.062,16.24,8.19,.112,'e7bc8d',.042)
    for j in range(20):
        cuts=[0]+[.65+j%3*.82+2.84*k for k in range(6) if .65+j%3*.82+2.84*k<15.94]+[16]
        for a,d in zip(cuts,cuts[1:]):
            B((a+d)/2,.2+.4*j,-.018,d-a-.009,.393,.04,random.choice(['ddb38e','e8c49f','e6bc96','dfb98b']),.009)
    for j in range(16):
        for i in range(10):
            if 6<=j<=9:continue
            wet=j>=10
            col=(['bed7d8','dbe7e4'] if wet else ['e6ccae','f4dfbd'])[(i+j)%2]
            B(.26+.52*i,.25+.5*j,.009,.515,.494,.026,col,.008)
    for x,w,c in [(2.64,5.45,'fce6c7'),(8,5.39,'fff1d8'),(13.36,5.48,'f6dfd1')]:
        B(x,-.085,1.115,w,.204,2.53,c,.054)
        B(x,.03,.092,w,.078,.19,'bd8b6c')
        B(x,-.083,2.374,w,.226,.08,ivory)
    for x in [-.067,5.3,10.7,16.065]:
        B(x,.72,1.07,.19,1.69,2.41,cream,.05)
        B(x,1.86,.53,.19,.72,1.15,cream,.046)
        B(x,1.86,1.12,.215,.77,.088,'eabe88')
    for x in [-.067,16.065]:
        B(x,5.08,.145,.186,5.85,.4,cream,.044)
        B(x,5.08,.358,.21,5.91,.082,'efc997')
    for x in [5.3,10.7]:
        B(x,4.995,.44,.2,1.61,.96,cream,.04)
        B(x,4.995,.92,.235,1.67,.096,'d9a774')
        B(x,7.69,.215,.2,.63,.51,cream,.04)
    group('Entry')
    x=6.45
    B(x,.075,1,1.35,.105,2.13,'689997',.04)
    B(x,.132,1,1.17,.071,2.04,'98c6b9',.05)
    for xx in [x-.67,x+.67]: B(xx,.135,1,.095,.14,2.18,ivory)
    B(x,.135,2.06,1.45,.14,.125,ivory)
    B(x,.19,1.52,.77,.053,.53,'477d7c')
    for i in range(3):B(x-.235+i*.235,.221,1.52,.198,.031,.441,'bde2ff',.02)
    B(x,.19,.588,.88,.054,.641,'72a99d')
    S(x-.44,.253,.964,.085,.082,.085,gold)
    B(x,1,.029,1.73,.971,.052,'a86945',.026)
    B(x,1,.059,1.63,.88,.024,'d59364')
    for j in [-1,1]:
        S(x+j*.182,1,.075,.145,.112,.011,cream)
        for i in range(3):
            S(x+j*.182+(i-1)*.114,.822-.03*(i%2),.079,.052,.057,.015,cream)
    window(8.95,2.44)
    B(8.9,.43,.6,2.56,.633,.125,oak)
    B(8.9,.43,.32,2.41,.591,.54,walnut)
    for j in [-1,0,1]:
        B(8.9+.78*j,.744,.33,.763,.075,.416,'e2b48a')
        S(8.9+.78*j,.815,.35,.059,.039,.041,walnut)
    plant(8,.417,.659,.96);books(9.28,.48,.67,5)
    T(8.82,.56,.748,.209,.136,'e39056',12)
    for i in range(4): S(8.74+i*.058,.56,.84,.081,.079,.075,[gold,rose][i%2])
def dining():
    group('Table')
    x,y=2.44,3.37
    for side in [-1,1]:
        a=x+side*1.22
        for t in [-1,1]:
            for u in [-1,1]: R((a+t*.2,y+u*.25,.49),(a+t*.28,y+u*.32,.028),.052,walnut)
        B(a,y,.507,.722,.754,.169,oak,.084)
        B(a,y,.612,.675,.7,.125,'e59b57',.057)
        B(a+side*.316,y,.79,.114,.772,.712,walnut,.054)
        B(a+side*.311,y,1.049,.165,.797,.238,oak,.071)
    T(x,y,.362,.28,.72,walnut,6)
    T(x,y,.084,.531,.115,oak)
    T(x,y,.75,.912,.14,oak)
    T(x,y,.822,.897,.042,'f0bb82')
    for a in [-1,1]:
        T(x+a*.452,y,.862,.27,.039,ivory)
        T(x+a*.452,y,.889,.213,.021,'eedcc3')
        R((x+a*.452,y+.334,.875),(x+a*.212,y+.334,.875),.018,'c48040')
    b.mug(2.65,-2.871,.858,teal)
    T(2.28,2.892,1.038,.113,.37,ivory,7)
    for a in range(3):
        R((2.28,2.892,1.18),(2.193+a*.102,2.89,1.41+.07*(a%2)),.012,teal)
        S(2.193+a*.102,2.89,1.41+.07*(a%2),.08,.069,.1,[rose,gold,rose][a])
def wet():
    group('Wash')
    B(1.66,5.03,.66,3.43,.168,1.35,'87b7b2',.044)
    for j in range(3):
        for i in range(8): B(.216+.411*i,5.12,.25+.425*j,.401,.035,.41,['aeccca','b9dddb'][int((i+j)%3==1)],.016)
    B(1.66,5,1.35,3.5,.227,.106,ivory)
    # oval mirror with a brass rim, vanity and towels
    S(2.46,5.19,1.44,.499,.062,.524,'bb8456')
    S(2.46,5.24,1.44,.439,.053,.466,'abcad1')
    R((2.28,5.293,1.315),(2.534,5.293,1.67),.021,ivory)
    R((2.406,5.293,1.306),(2.547,5.293,1.52),.011,ivory)
    B(2.49,5.59,.444,1.564,.826,.841,'6d9e9e',.088)
    B(2.49,5.61,.877,1.658,.951,.132,ivory,.049)
    for x in [2.119,2.86]:
        B(x,6.02,.438,.703,.079,.656,'94bcbb')
        S(x,6.081,.568,.055,.052,.047,gold)
    S(2.463,5.724,.963,.427,.313,.115,ivory)
    S(2.463,5.724,1.035,.331,.225,.046,'bddfe6')
    R((2.464,5.366,.934),(2.464,5.366,1.257),.029,walnut)
    R((2.464,5.366,1.257),(2.464,5.592,1.257),.031,walnut)
    T(3.105,5.71,1.044,.083,.241,'d87e6b')
    T(3.105,5.71,1.191,.046,.077,ivory)
    plant(1.928,5.49,.944,.56)
    R((.3,5.24,1.157),(1.442,5.24,1.157),.029,walnut)
    for x,c in [(.621,'fff1d6'),(1.132,'de8767')]:
        B(x,5.284,.84,.407,.123,.695,c,.052)
        B(x,5.351,.613,.391,.026,.077,'ebba70')
    group('Bath')
    # oval bath with a rubber duck
    B(.91,6.56,.397,1.339,2.13,.774,'e9ece2',.266)
    B(.91,6.56,.786,1.398,2.205,.161,ivory,.079)
    B(.91,6.56,.852,1.153,1.939,.069,'8ccbd2',.034)
    for i in range(17):
        S(.465+random.random()*.895,5.79+random.random()*.5,.911,.117,.115,random.uniform(.05,.13),'e6f6ef')
    S(.87,6.892,1.001,.19,.143,.141,gold)
    S(.814,6.992,1.115,.128,.121,.128,'ffcb51')
    S(.778,7.102,1.098,.096,.085,.041,'df662a')
    S(.871,7.093,1.145,.021,.025,.024,ink)
    for j in range(8):
        B(2.648,6.522+.127*j,.042,1.323,.123,.053,['53999e','94c5bb'][j in (1,6)],.022)
def lounge():
    group('Rug')
    B(8,5.29,.036,4.478,3.426,.064,'fef0cd',.031)
    B(8,5.29,.072,4.24,3.18,.026,'83b7b2')
    B(8,5.29,.092,4.072,3.015,.027,'65a7a6')
    for x in [6.16,9.84]:
        for j in range(7):B(x,4.074+.407*j,.11,.109,.109,.01,'f8dfaf',.01,(0,0,.785))
    for x in [5.73,10.27]:
        for j in range(17): B(x,3.751+j*.19,.035,.225,.048,.045,ivory)
    group('Sofa')
    for x in [6.98,9.048]:
        for y in [3.642,4.53]:T(x,y,.15,.089,.242,walnut)
    B(8,4.06,.398,3.123,1.376,.43,'bd6951',.155)
    B(8,3.561,.921,3.09,.433,1.328,'cf7657',.181)
    for x in [7.36,8.64]:
        B(x,4.278,.688,1.268,.965,.329,'f4a470',.155)
        B(x,3.816,1.092,1.27,.449,.884,'e69064',.192,(.132,0,0))
    for x in [6.582,9.418]:
        B(x,4.076,.784,.41,1.403,.732,'e58b60',.177)
    group('Coffee')
    for x in [7.422,8.578]:
        for y in [5.757,6.211]: T(x,y,.338,.066,.49,walnut)
    B(8,5.99,.614,1.848,.975,.168,oak,.083)
    B(8,5.99,.703,1.8,.952,.026,'edc28f')
    b.mug(7.515,-5.947,.733,ivory)
    b.notebook(8.337,-6.04,.726)
    group('Television')
    B(8,7.643,.277,2.327,.528,.451,'b87f5c',.061)
    B(8,7.636,.529,2.414,.582,.094,oak,.033)
    B(8,7.76,.619,.767,.22,.074,ink)
    B(8,7.792,.956,1.706,.156,.722,'485567',.057)
    B(8,7.687,.969,1.58,.071,.61,'344660')
    B(8,7.88,.89,.643,.045,.256,'3c4653')
    for x in [7.78,8,8.22]: B(x,7.91,.937,.135,.023,.035,'687585')
    plant(7.006,7.552,.579,.58)
def bedroom():
    group('Rest')
    window(13.626,2.257)
    B(11.567,.569,1.085,1.22,.955,2.15,'b77e54',.085)
    for x in [11.284,11.852]:
        B(x,1.055,1.085,.55,.115,2.033,'dda879',.054)
        B(x+(.168 if x<11.5 else -.168),1.145,1.084,.055,.085,.335,'8c6246')
    B(15.407,.579,.431,.891,.886,.759,walnut,.046)
    B(15.407,.579,.835,1.023,.965,.126,oak,.055)
    for z in [.262,.594]:
        B(15.407,1.03,z,.844,.071,.29,'dda97c')
        S(15.407,1.104,z,.074,.038,.046,gold)
    T(15.277,.75,1.137,.212,.179,ink,10,(pi/2,0,0))
    T(15.277,.845,1.137,.18,.032,ivory,10,(pi/2,0,0))
    R((15.277,.879,1.137),(15.22,.879,1.251),.014,ink)
    R((15.277,.879,1.137),(15.389,.879,1.127),.014,ink)
    for x in [15.105,15.449]:S(x,.752,1.318,.098,.081,.055,ink)
    plant(15.644,.421,.9,.628)
    group('Bed')
    for x in [12.242,15.406]:
        for y in [1.508,3.464]:T(x,y,.169,.108,.327,walnut)
    B(13.791,2.495,.347,3.948,2.487,.282,'bd8864',.121)
    B(13.791,2.495,.535,4.013,2.549,.166,'dea176',.081)
    B(15.736,2.495,.792,.22,2.597,1.461,oak,.099)
    B(15.573,2.495,.947,.159,2.293,.854,'c18c70',.072)
    B(13.791,2.495,.766,3.814,2.426,.31,cream,.148)
    b.cushion(15.076,-2.495,1.015,1.046,1.785,.38,ivory)
    B(13.112,2.495,.94,2.617,2.531,.321,'999ecc',.157)
    B(14.227,2.495,.978,.352,2.553,.341,'f6ede4',.165)
    for i in range(4):
        for j in range(4):
            x=12.15+i*.508;y=1.663+j*.504+.135*(i%2)
            for a in [0,pi/2,pi,pi*1.5]: S(x+.054*cos(a),y+.054*sin(a),1.101,.064,.036,.013,'ded8fa',(0,0,-a))
            T(x,y,1.11,.032,.017,'ffc966')
    B(13.718,4.236,.035,3.041,.793,.055,'b79082')
    B(13.718,4.236,.069,2.931,.679,.019,'f2d3b0')
    group('Study')
    B(14.439,5.124,.651,3.103,.193,1.375,cream,.067)
    B(14.439,5.124,1.363,3.123,.237,.071,oak)
    B(14.454,5.711,.859,2.892,1.005,.144,oak,.066)
    for x in [13.189,15.702]: B(x,5.71,.421,.121,.885,.828,'b47a56')
    plant(13.379,5.687,.936,1.091)
    B(14.419,5.806,.969,1.025,.584,.073,ink,.031)
    B(14.419,5.498,1.308,1.043,.077,.685,'374655',.035,(-.18,0,0))
    B(14.419,5.55,1.324,.934,.028,.543,'508891',.006,(-.18,0,0))
    for j in range(4):
        B(14.32,5.599-j*.017,1.169+j*.096,.545 if j!=3 else .351,.049,.029,ivory if j!=3 else gold)
        for i in range(9): B(14.072+i*.085,5.653+j*.091,1.012,.068,.061,.016,'222435',.005)
    b.pens(15.056,-5.684,.944)
    b.mug(15.5,-5.881,.936,rose)
    B(14.415,7.018,.037,2.17,1.342,.062,'cf967e')
    B(14.415,7.018,.069,1.991,1.206,.04,'f0b58e')
    group('Leaves')
    for x,y in [(.613,4.51),(5.813,7.413),(15.4,7.36)]:
        plant(x,y,.023,1.73)
def extras():
    # Optional upgrades are separate layers so existing purchases stay meaningful.
    group('sofa')
    for x,col,ang in [(7.024,'fff0c7',.22),(8.956,'fcd084',-.21)]:
        B(x,4.15,1.149,.653,.326,.625,col,.145,(.19,ang,0))
        S(x,4.339,1.126,.078,.044,.072,'d57e54')
    group('shelf')
    B(11.645,5.217,.689,1.432,.56,1.36,'8c593c',.041)
    for x in [10.942,12.348]:B(x,5.296,.718,.106,.611,1.396,oak)
    for z in [.12,.738,1.378]: B(11.645,5.306,z,1.534,.627,.088,oak)
    books(11.156,5.468,.167,10);books(11.033,5.468,.784,6)
    plant(12.012,5.434,.785,.651)
    group('plant')
    plant(5.802,.746,0,1.66)
    group('lamp')
    T(11.35,3.488,.06,.273,.097,'704d3f')
    T(11.35,3.488,.934,.032,1.774,'bc8344')
    T(11.35,3.488,1.775,.402,.473,'ffcc7f',6)
    S(11.35,3.488,1.568,.202,.198,.11,'fff5ae')
    group('lease')
    frames(15.398,.13,1.875,.702,.679,'7fb8bc')
    group('kitchen')
    T(3.795,.395,1.169,.174,.204,rose)
    T(3.795,.395,1.287,.186,.084,'b44535')
    T(3.795,.395,1.356,.053,.061,ink)
def snapshot(tag):
    s.render.filepath=str(out/(tag+'.png'))
    bpy.ops.render.render(write_still=True)
def save():
    for screen in bpy.data.screens:
        for a in screen.areas:
            if a.type=='VIEW_3D':
                v=a.spaces.active;v.region_3d.view_perspective='CAMERA'
                v.region_3d.view_camera_zoom=9;v.shading.type='SOLID';v.shading.color_type='MATERIAL'
                v.overlay.show_overlays=False
    s.render.filepath='//../assets/flat/day.png'
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src/flat.blend'),compress=True)
def masks():
    # Integer IDs allow clipping the feet behind a sofa or table in the game.
    ids={'Table':1,'Wash':2,'Bath':3,'Sofa':4,'Coffee':5,'Television':6,'Study':7,'Bed':8,'Leaves':9}
    override=bpy.data.materials.new('Occluder IDs');override.use_nodes=True
    n=override.node_tree
    em=n.nodes.new('ShaderNodeEmission')
    info=n.nodes.new('ShaderNodeObjectInfo')
    n.links.new(info.outputs['Color'],em.inputs[0])
    n.links.new(em.outputs[0],next(x for x in n.nodes if x.type=='OUTPUT_MATERIAL').inputs[0])
    bpy.context.view_layer.material_override=override
    for ob in s.objects:
        ii=ids.get(ob.users_collection[0].name,0)
        ob.color=(ii/10,0,0,1)
    s.view_settings.view_transform='Raw';s.view_settings.look='None'
    s.cycles.use_denoising=False;s.cycles.samples=1
    snapshot('groups')
for mode in (args if __name__ == '__main__' else []):
    night=mode in ('night','preview_night')
    preview=mode.startswith('preview')
    setup();base();flat_kitchen.furnish(b);dining();wet();lounge();bedroom();extras()
    upgrades=['lamp','plant','shelf','sofa','kitchen','lease']
    if mode=='day': save()
    if not preview:
        for g in upgrades:bpy.data.collections[g].hide_render=True
    if mode=='mask': masks()
    elif mode=='open':
        bpy.data.collections['Fridge door'].hide_render=True
        s.render.use_border=True
        s.render.border_min_x=.07;s.render.border_max_x=.222;s.render.border_min_y=.61
        snapshot('fridge')
    elif mode=='upgrades':
        for g in upgrades:bpy.data.collections[g].hide_render=False
        for ob in s.objects:
            if ob.type=='MESH' and ob.users_collection[0].name not in upgrades:ob.is_holdout=True
        s.render.film_transparent=True
        s.cycles.samples=6
        snapshot('upgrades')
    else:snapshot(mode)
