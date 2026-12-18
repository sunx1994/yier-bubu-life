"""Blender 4.5 background build. Positive floor Y points down the plan."""
import sys, math, random, bpy
from pathlib import Path
from math import pi,radians,sin,cos
from mathutils import Vector
from types import SimpleNamespace
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'art_src'))
import rooms as b
dest=root/'assets/hq'
dest.mkdir(exist_ok=True,parents=True)
jobs=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['office','mask','lobby','opened']
cream='fff3df';oak='dca26d';walnut='9b6648';ink='34465c';teal='427e79';gold='f2b968';ivory='fff8ed';mint='a2ccc1';rose='da7867'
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
def setup(lobby,preview):
    global s
    b.night=False
    # Keep the same light response and material library as the house.
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s=b.sc=bpy.context.scene
    b.mats={};b.meshes={};random.seed(651)
    s.render.engine='CYCLES'
    s.cycles.samples=3 if preview else 13
    s.cycles.max_bounces=4;s.cycles.diffuse_bounces=2;s.cycles.glossy_bounces=1
    s.cycles.sample_clamp_indirect=2;s.cycles.use_denoising=True
    s.render.resolution_x=1280 if preview else 1920
    s.render.resolution_y=720 if preview else 1080
    s.render.resolution_percentage=100
    s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGBA'
    s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast'
    s.world=bpy.data.worlds.new('Daylight');s.world.use_nodes=True
    bg=next(x for x in s.world.node_tree.nodes if x.type=='BACKGROUND')
    bg.inputs[0].default_value=(.78,.885,1,1);bg.inputs[1].default_value=.59
    group('Camera and softboxes')
    cam=bpy.data.cameras.new('Dollhouse');cam.type='ORTHO'
    cx,cy,px,dy,yaw,alt=(6,2.8,90,68,0,27) if lobby else (10,5,53,18,5,40)
    yaw,alt=radians(yaw),radians(alt)
    cam.ortho_scale=1280/px
    camera=bpy.data.objects.new('Lobby' if lobby else 'Studio',cam)
    b.group.objects.link(camera);s.camera=camera
    view=Vector((sin(yaw)*cos(alt),-cos(yaw)*cos(alt),sin(alt)))
    target=Vector((cx,-cy,dy/(px*cos(alt))))
    camera.location=target+view*32
    camera.rotation_euler=(-view).to_track_quat('-Z','Y').to_euler()
    if lobby:
        b.lamp(3,-5,8,950,6,(4,-2,.6),'ffefd9')
        b.lamp(10,-4,7,725,5,(7,-1,.5),'ffe4c8')
        b.lamp(6,-.4,5,220,4,(6,-3,.6),'dbf3ff')
    else:
        b.lamp(4,-5.6,10,1470,7,(4,-4,.4),'ffecd5')
        b.lamp(15,-8,10,1320,7,(16,-4,.5),'fff1de')
        b.lamp(10,-1,6,450,5,(9,-5,.6),'e4f5ff')
        b.lamp(0,-1,6,500,5,(7,-7,.6),'c8dcff')
        b.lamp(14,-1,9,540,6,(12,-9,.6),'fff6ea')

def foundation(w,d):
    group('Plinth')
    B(w/2,d/2,-.58,140,140,.2,'284b67',0)
    B(w/2,d/2,-.27,w+.34,d+.28,.36,'a56943',.085)
    B(w/2,d/2,-.087,w+.30,d+.23,.13,'ecc496',.047)

def elevator(x,scale=1):
    def part(dx,z,w,h,col,dep=.24,t=.074,r=.015):
        B(x+dx*scale,dep*scale,z*scale,w*scale,t*scale,h*scale,col,r*scale)
    group('Elevator frame')
    part(0,1.24,2.19,2.5,'45545e',.122,.23,.044)
    part(0,1.14,1.94,2.27,'152a36',.255)
    part(0,2.448,2.04,.065,'e1b77a',.28)
    part(0,2.355,.49,.164,'182539',.282)
    for sign in (-1,1):
        part(sign*1.006,1.15,.105,2.32,'e4b678',.262)
        part(sign*.89,1.11,.075,2.21,'384455',.28)
    part(0,1.07,1.67,2.124,'789399',.27)
    part(0,.255,1.67,.51,'475867',.309)
    part(0,.861,1.66,.04,'e8c99a',.321)
    part(0,2.13,1.61,.075,'fff5ae',.314)
    part(0,.021,2.05,.042,'b89a79',.343,.29)
    part(1.32,1.025,.205,.49,'516572',.144,.115,.026)
    for z in (.944,1.09):
        S(x+1.32*scale,.213*scale,z*scale,.045*scale,.025*scale,.045*scale,'ffdd91' if z>1 else 'fff1dc')
    group('Elevator doors')
    for sign in (-1,1):
        part(sign*.46,1.115,.903,2.174,'97a9b4',.367,.048,.018)
        part(sign*.515,1.115,.743,2.14,'b1c5cf',.401,.019)
        part(sign*.065,1.115,.037,2.13,'cddbd8',.401,.02)
        part(sign*.463,.115,.865,.119,'8396a2',.407,.018)
        for z in (.899,.964):
            part(sign*.46,z,.89,.025,'e6d6b9',.414,.012)

def walls():
    group('Envelope')
    B(10,-.087,1.32,20.33,.20,2.82,'f1e3cb',.057)
    B(10,.022,.086,20,.092,.18,'cba37c',.02)
    for x in [-.071,20.071]:
        B(x,1.62,1.32,.18,3.47,2.82,'e9ddc8',.055)
        B(x,6.69,.189,.18,6.73,.44,'eee0ca',.045)
        B(x,6.69,.441,.205,6.77,.084,ivory,.024)
    for x in [5.75,9.8,14.25]:
        B(x,1,1.31,.164,2.04,2.74,cream,.042)
        B(x,3.16,.437,.164,2.37,.89,'e0cfb9',.027)
        B(x,3.16,.886,.204,2.39,.102,ivory,.024)
        B(x,2.00,1.345,.178,.105,2.68,'cb9f72')
        B(x,4.30,.52,.2,.2,1.055,'d5ab82')
    group('Low screens')
    for x1,x2,color in [(.04,3.94,'82b6ba'),(11.72,14.25,'a7c7b2'),(16.15,19.97,'8aa9b2')]:
        x=(x1+x2)/2;w=x2-x1
        B(x,4.28,.347,w,.117,.69,color)
        B(x,4.28,.086,w,.167,.17,'be9069')
        B(x,4.28,.71,w+.028,.174,.09,ivory)
        for dx in [-.491,0,.491]: B(x+dx*w,4.28,.395,.082,.144,.766,cream)
    group('Arrival')
    B(7.77,.04,1.34,3.84,.088,2.67,'c89163',.01)
    for j in range(29): B(5.935+j*.131,.103,1.32,.091,.062,2.64,'dfb383',.012)
    B(7.74,1.112,.022,2.38,1.27,.041,'608880',.012)
    B(7.74,1.11,.049,2.18,1.10,.018,'85afa6',.006)
    plant(6.19,.586,0,1.61)
    B(9.18,.56,.41,.65,.65,.82,'ffe8c0',.034)
    B(9.18,.56,.838,.71,.68,.065,walnut)
    plant(9.18,.56,.878,1.03)
    elevator(7.67)

def pantry():
    group('Coffee bar')
    for j in range(7):
        for i in range(4):
            B(10.217+j*.615,.065,1.135+i*.256,.595,.069,.241,['86bab2','a2c9b9','9bc8c7'][(j+i)%3],.011)
    for j in range(4):
        x=10.336+.764*j
        B(x,.614,.444,.758,1.01,.874,'94b9ab',.026)
        B(x,1.107,.463,.708,.044,.728,'a4cec0',.018)
        B(x,1.161,.705,.24,.061,.052,'986439',.014)
    B(11.49,.619,.935,3.12,1.107,.123,'f2bf88',.046)
    # Sink, faucet, espresso machine and cups
    B(10.52,.66,1.006,.84,.683,.018,'536d74')
    B(10.52,.66,1.019,.739,.56,.014,'95b6b7')
    R((10.52,.282,1),(10.52,.282,1.492),.036,ink)
    R((10.52,.282,1.492),(10.52,.566,1.492),.036,ink)
    R((10.52,.566,1.492),(10.52,.566,1.40),.036,ink)
    B(11.657,.575,1.404,.918,.643,.805,'30475a',.075)
    B(11.657,.916,1.65,.884,.185,.269,'b75341',.05)
    B(11.657,.941,1.109,.84,.27,.098,ink)
    for x in [11.42,11.62,11.83]:S(x,1.017,1.666,.04,.015,.04,'ffdd91')
    T(11.697,.973,1.25,.11,.167,ivory,12)
    for j in range(2):T(12.38+j*.302,.635,1.135,.124,.279,['638a78','efddac'][j])
    B(11.49,.344,2.03,3.08,.548,.097,walnut)
    for i in range(5):
        T(10.879+.277*i,.386,2.188,.102,.232,[ivory,teal,rose,gold,ivory][i],12)
    plant(10.29,.345,2.065,.72)
    # Full-height retro refrigerator with magnets
    B(13.64,.66,1.093,1.003,1.048,2.16,'f6e6c9',.106)
    for z,h in [(.642,1.223),(1.735,.901)]:
        B(13.64,1.139,z,.979,.208,h,'fff1d6',.059)
        B(13.316,1.282,z+.03,.062,.081,.379,'bd8558')
    for j in range(3):S(13.55+.167*j,1.245,1.913-j*.113,.07,.029,.07,[teal,rose,gold][j])
    group('Lunch table')
    x,y=12.95,3.045
    T(x,y,.046,.344,.079,ink);T(x,y,.412,.062,.74,ink)
    T(x,y,.859,.741,.124,'cd945f');T(x,y,.931,.719,.046,'f2ce95')
    for sx in [-.887,.887]:
        T(x+sx,y,.31,.31,.545,'507a72',9)
        T(x+sx,y,.59,.335,.11,'eda65e')
    T(x-.139,y,1.073,.113,.237,'588f84',8)
    T(x+.239,y,1.062,.119,.215,ivory,11)
    T(x+.239,y,1.17,.11,.012,'724533')
    for j in [-1,1]: S(x-.14+j*.087,y,1.29,.126,.077,.11,'6eab72',(0,j*.56,0))

def studio():
    import hq_rooms, hq_desks
    a=SimpleNamespace(**{k:globals()[k] for k in 'B S T R plant frames books group light'.split()})
    foundation(20,10)
    group('White oak and stone')
    for j in range(20):
        cuts=[0]+[.8+(j%3)*1.04+3.28*k for k in range(7) if .8+(j%3)*1.04+3.28*k<19.89]+[20]
        for u,v in zip(cuts,cuts[1:]):
            B((u+v)/2,j*.5+.25,-.039,v-u-.011,.495,.073,random.choice(['ebd0a9','e5c59e','e5cba8','e8cfac']),.009)
    for i in range(10):
        for j in range(5):
            B(6.18+.843*i,.452+j*.852,.001,.841,.849,.019,'dcdcd2' if i<5 else 'e6dfcd',.006)
    walls();pantry();hq_rooms.meeting(a);hq_rooms.director(a);hq_desks.desks(a)
def save(name):
    for screen in bpy.data.screens:
        for a in screen.areas:
            if a.type=='VIEW_3D':
                v=a.spaces.active;v.region_3d.view_perspective='CAMERA'
                v.region_3d.view_camera_zoom=10;v.shading.type='SOLID';v.shading.color_type='MATERIAL'
                v.overlay.show_overlays=False
    s.render.filepath='//../assets/hq/'+name+'.png'
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src'/('hq_'+name+'.blend')),compress=True)

def masks():
    ids=['MeetingTable','DirectorDesk','Lunch table','Low screens','Seats0','Seats1','Seats2','Desks0','Desks1','Desks2']
    override=bpy.data.materials.new('Depth groups');override.use_nodes=True
    n=override.node_tree
    em=n.nodes.new('ShaderNodeEmission')
    info=n.nodes.new('ShaderNodeObjectInfo')
    n.links.new(info.outputs['Color'],em.inputs[0])
    n.links.new(em.outputs[0],next(x for x in n.nodes if x.type=='OUTPUT_MATERIAL').inputs[0])
    bpy.context.view_layer.material_override=override
    for ob in s.objects:
        name=ob.users_collection[0].name
        ob.color=((ids.index(name)+1)/10 if name in ids else 0,0,0,1)
    s.view_settings.view_transform='Raw';s.view_settings.look='None'
    s.cycles.use_denoising=False;s.cycles.samples=1
def lobby():
    foundation(12,5.6)
    group('Atrium')
    B(6,-.081,1.892,12.29,.181,3.908,'f3e1c3',.041)
    for x in [-.04,12.04]:
        B(x,1.442,1.89,.148,3.1,3.86,cream,.035)
        B(x,4.27,.218,.15,2.66,.46,ivory,.041)
    for i in range(12):
        for j in range(6):
            B(.5+i,(j+.5)*.933,-.031,.996,.927,.065,['e6dbca','e3d7c6','e8ddcc'][(i+j)%3],.008)
    for i in range(24): B(4.15+.161*i,.055,1.87,.12,.102,3.77,'d9a16d',.017)
    for x in [4.02,7.98]:
        B(x,.093,1.892,.083,.135,3.796,'ba8055')
        B(x,.116,1.902,.045,.132,3.673,'fff5ae')
    # Lobby bench, city skyline, potted palms and a department directory.
    B(2,.063,2.348,3.48,.078,2.236,'98c4d4')
    B(2,.11,2.39,3.257,.068,2.039,'bde2ff')
    for i in range(9):
        h=[1.13,.713,1.51,.74,.59,1.0,1.36,.82,1.36][i]
        x=.558+i*.358
        B(x,.16,1.313+h/2,.347,.045,h,['87bcc8','c0d5d2','9dbec0'][i%3])
        for j in range(2):
            for k in range(3):
                B(x-.07+j*.14,.19,1.275+h-.151*k,.057,.023,.098,'e4e1c9',.005)
    for x in [.34,1.46,2.54,3.66]:B(x,.215,2.377,.076,.08,2.116,ivory)
    for z in [1.317,3.435]:B(2,.223,z,3.54,.226,.104,cream)
    for x in [1.24,2.85]:
        for y in [.51,1.112]:B(x,y,.228,.11,.105,.451,walnut)
    B(2.05,.81,.49,2.234,.936,.161,oak,.066)
    B(2.05,.831,.65,2.174,.901,.226,'67a49b',.107)
    B(2.05,.434,1.02,2.123,.264,.681,'84baa5',.09)
    B(1.36,.652,1.029,.605,.324,.565,'ffcb72',.133,(.14,.095,0))
    plant(.61,1.599,0,1.915)
    B(9.934,.068,2.139,2.861,.094,2.019,walnut,.04)
    B(9.934,.146,2.139,2.738,.077,1.889,'224a52',.03)
    for z in [1.805,2.229,2.642]:
        B(9.934,.192,z,2.338,.042,.016,'dbbc8b',.002)
    B(9.88,.61,.387,2.765,1.028,.774,'a36b49',.049)
    B(9.88,.61,.806,2.84,1.09,.108,oak,.04)
    for j in range(3):
        x=8.985+j*.893
        B(x,1.114,.403,.875,.061,.657,'c58c5d',.018)
        T(x,1.175,.613,.04,.057,gold,10,(pi/2,0,0))
    books(9.506,.575,.859,5)
    plant(11.285,1.247,0,2.274)
    T(8.927,.683,1.015,.139,.31,teal,8)
    for i in range(4):
        x=8.927+(i-1.5)*.113
        z=1.35+.137*sin(i)
        R((8.927,.683,1.076),(x,.683,z),.015,teal)
        S(x,.683,z,.076,.068,.095,[gold,rose,ivory,rose][i])
    # Standing marks and up arrow on the entrance mat.
    B(6,1.457,.018,3.47,1.63,.026,teal,.012)
    B(6,1.457,.038,3.31,1.486,.018,'639d90',.008)
    for j in range(2):
        for sign in [-1,1]:B(6+.097*sign,1.487+j*.29,.056,.27,.063,.013,cream,.004,(0,0,-sign*.584))
    for j in range(4):
        x=7.866+j*1.016
        T(x,3.19,.015,.236,.024,'ab8b63')
        T(x,3.19,.033,.209,.018,'f3dcaa')
        for sign in [-1,1]: S(x+sign*.075,3.19,.048,.046,.119,.009,'b7814f')
    elevator(6,1.413)
    light(6,2.22,4.22,41,'ffeec9',.72)

def run():
    for mode in jobs:
        foyer=mode in ['lobby','opened','test_lobby']
        setup(foyer,mode.startswith('test'))
        if foyer: lobby()
        else: studio()
        if mode in ['office','lobby']: save(mode)
        if mode=='mask': masks()
        if mode=='opened':
            bpy.data.collections['Elevator doors'].hide_render=True
            s.render.use_border=True
            s.render.border_min_x=.35;s.render.border_max_x=.65;s.render.border_min_y=.45
        s.render.filepath=str((root/'docs' if mode.startswith('test') else dest)/(mode+'.png'))
        bpy.ops.render.render(write_still=True)
if __name__=='__main__': run()
