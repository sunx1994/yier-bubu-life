"""Offline render of the two dollhouses. Run in Blender background from the project root.
Use -- bedroom, -- office, -- bedroom_night, or -- preview after the script to limit the job.
"""
import bpy, bmesh, math, random, sys
from pathlib import Path
from mathutils import Vector
from math import sin, cos, pi
ROOT=Path(__file__).resolve().parents[1]
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
preview='preview' in args
IV='fff7e8'
TEAL='709d9c'
INK='3b4050'
WHITE='fffdf8'
BROWN='755041'
ASH='96867e'
OAK='dca771'
WOOD='bb8052'
GOLD='e6a145'
GREEN='508959'
COL=['ba6160','6fb7ad','f8c658','9fb9d2','d68660','376577','efddbf','8581ac']
def rgb(hex):
    return tuple(((int(hex[i:i+2],16)/255+0.055)/1.055)**2.4 for i in (0,2,4))+(1,)
def material(color):
    if color not in mats:
        m=bpy.data.materials.new(color)
        m.use_nodes=True
        m.diffuse_color=rgb(color)
        node=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        node.inputs['Base Color'].default_value=rgb(color)
        node.inputs['Roughness'].default_value=.63
        node.inputs['Specular IOR Level'].default_value=.23
        if color in ['fff5ae','dcefff','bde2ff','fdfcfb','ffcf7e','ffcc7f','ffdd91']:
            node.inputs['Emission Color'].default_value=rgb(color)
            node.inputs['Emission Strength'].default_value=2.8 if color in ['fff5ae','ffcc7f'] else .66
        mats[color]=m
    return mats[color]

def shape(typ,x,y,z,size,color,edge=0,rot=(0,0,0),name=None):
    a,b,c=size
    key=(typ,size if typ==0 else (),color)
    if key not in meshes:
        bm=bmesh.new()
        if typ==0:
            bmesh.ops.create_cube(bm,size=1)
            bmesh.ops.scale(bm,verts=list(bm.verts),vec=size)
        elif typ==1:
            bmesh.ops.create_uvsphere(bm,u_segments=20,v_segments=14,radius=1)
        else:
            bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=False,segments=28,radius1=1,radius2=typ/10,depth=1)
        data=bpy.data.meshes.new('Craft')
        bm.to_mesh(data)
        bm.free()
        for p in data.polygons:
            p.use_smooth=typ==1 or (typ>1 and len(p.vertices)==4)
        data.materials.append(material(color))
        meshes[key]=data
    o=bpy.data.objects.new(name or ['Block','Dome','Turned'][min(typ,2)],meshes[key])
    group.objects.link(o)
    o.location=x,y,z
    o.rotation_euler=rot
    if typ:
        o.scale=size
    elif edge>0:
        mod=o.modifiers.new('Soft corners','BEVEL')
        mod.width=min(edge,.49*min(size))
        mod.segments=4 if edge>=.08 else 2
        mod.harden_normals=True
        o.modifiers.new('Highlights','WEIGHTED_NORMAL')
    return o
def box(x,y,z,a,b,c,col,e=.025,r=(0,0,0),name=None):
    return shape(0,x,y,z,(a,b,c),col,e,r,name)
def ball(x,y,z,a,b,c,col,r=(0,0,0)):
    return shape(1,x,y,z,(a,b,c),col,0,r)
def tube(x,y,z,w,h,col,taper=10,r=(0,0,0)):
    return shape(taper,x,y,z,(w,w,h),col,0,r)
def rod(p1,p2,w,col):
    d=Vector(p2)-Vector(p1)
    return tube(*(Vector(p1)+Vector(p2))*.5,w,d.length,col,10,d.to_track_quat('Z','Y').to_euler())
def lamp(x,y,z,power,sz,target,color,point=False):
    lamp=bpy.data.lights.new('Practical' if point else 'Softbox','POINT' if point else 'AREA')
    lamp.energy=power
    lamp.color=rgb(color)[:3]
    if point: lamp.shadow_soft_size=sz
    else: lamp.shape='DISK'; lamp.size=sz
    o=bpy.data.objects.new(lamp.name,lamp)
    group.objects.link(o)
    o.location=(x,y,z)
    o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
def newgroup(name):
    global group
    group=bpy.data.collections.new(name)
    sc.collection.children.link(group)
def setup(room):
    global sc,mats,meshes,night
    night=room=='bedroom_night'
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc=bpy.context.scene
    mats={}; meshes={}; random.seed(324)
    sc.render.engine='CYCLES'
    sc.cycles.samples=3 if preview else 12
    sc.cycles.max_bounces=3
    sc.cycles.diffuse_bounces=2
    sc.cycles.glossy_bounces=1
    sc.cycles.sample_clamp_indirect=2
    sc.cycles.use_denoising=True
    sc.render.resolution_x=1440
    sc.render.resolution_y=810
    sc.render.resolution_percentage=50 if preview else 100
    sc.render.image_settings.file_format='PNG'
    sc.render.image_settings.color_mode='RGBA'
    sc.view_settings.view_transform='AgX'
    sc.view_settings.look='AgX - Medium High Contrast'
    sc.world=bpy.data.worlds.new('Skylight')
    sc.world.use_nodes=True
    bg=next(n for n in sc.world.node_tree.nodes if n.type=='BACKGROUND')
    bg.inputs[0].default_value=(.37,.48,1,1) if night else (.73,.84,1,1)
    bg.inputs[1].default_value=.20 if night else .52
    newgroup('Lighting')
    # Perspective, close to the reference dollhouse: the near floor grows and the back wall shrinks.
    # Same 3/4 dollhouse angle as the reference video: mild height, little lens distortion.
    cam=bpy.data.cameras.new('Dollhouse')
    cam.type='ORTHO'
    cam.ortho_scale=1280/(64*math.sqrt(2))
    camera=bpy.data.objects.new('Camera',cam)
    group.objects.link(camera)
    sc.camera=camera
    target=Vector((3.15,3.35,.95))
    d=Vector((math.sqrt((1-.52**2)/2),-math.sqrt((1-.52**2)/2),.52))
    camera.location=target+d*18
    camera.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
    camera.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
    if night:
        lamp(3.4,-3.0,6,88,4,(2.7,2.8,1),'ffbb81')
        lamp(7.5,4.7,7,96,3,(3.1,3.9,1.2),'859dff')
        lamp(-1,5,6,100,4,(2,3,.5),'aaafff')
        lamp(4.5,5.9,2.4,16,1.8,(3,3,1),'99aaff')
        lamp(1.4,2.45,2.93,23,1.8,(2,3,1),'ffb359')
    else:
        lamp(3.4,-3.0,7.4,530,4,(2.7,2.8,1),'ffe4c5')
        lamp(7.5,5.2,6.2,440,3.4,(3.1,3.9,1.2),'e4f1ff')
        lamp(-2,4,6,310,3,(2,3,.5),'fff5e2')
    newgroup('Backdrop')
    box(3,3,-.36,130,130,.2,'283552' if night else '334e66',0)
    newgroup('Dollhouse')
    box(3.2,3.2,-.161,6.46,6.46,.19,'ac7754',.06)
    box(-.10,3.23,1.27,.22,6.84,3.02,'eee0cd',.062)
    box(3.18,6.5,1.262,6.83,.22,3.02,'f8ecda',.062)
    box(.03,3.20,.07,.08,6.41,.15,'dec5ae')
    box(3.21,6.37,.07,6.42,.08,.15,'dec5ae')
    if room.startswith('bedroom'):
        for y in range(16):
            xx=[0,1.1+(y%3)*.91,4.28+(y%3)*.91,6.4]
            for a,b in zip(xx,xx[1:]):
                box((a+b)*.5,.2+y*.4,-.046,b-a-.006,.398,.09,random.choice(['d9ae88','dbb591','e1bd99','d7ac87']),.009)
    else:
        for i in range(8):
            for j in range(8):
                box(.4+i*.8,.4+j*.8,-.045,.79,.79,.09,random.choice(['ddd0bb','e8dccb','e7d9c6']),.012)

def plant(x,y,z,s=1):
    tube(x,y,z+.12*s,.126*s,.24*s,'bd6948',13)
    tube(x,y,z+.235*s,.17*s,.055*s,'da8455')
    tube(x,y,z+.263*s,.14*s,.012*s,'4e3934')
    for i in range(11):
        a=2*pi*i/11
        h=(.18 if i%2 else .11)*s
        t=x+h*cos(a); u=y+h*sin(a)
        ball(t,u,z+.28*s+(.1 if i%2 else .24)*s,.22*s,.069*s,.046*s,random.choice(['468852','69b56b','80ba6c','418356']),(0,-.53 if i%2 else -1.14,a))
def pens(x,y,z):
    tube(x,y,z+.12,.096,.24,'4f918f')
    for i in range(5):
        a=2*pi*i/5
        rod((x,y,z+.13),(x+.09*cos(a),y+.09*sin(a),z+.41+random.random()*.1),.018,COL[i])
def books(x,y,z,n=5):
    for i in range(n):
        h=random.uniform(.3,.5)
        co=random.choice(COL)
        box(x,y+i*.098,z+h/2,.28,.09,h,co,.01)
        box(x+.14,y+i*.098,z+h*.25,.006,.065,.018,IV,.001)
        box(x,y+i*.098,z+h,.235,.06,.008,IV,.002)
def mug(x,y,z,col=IV):
    tube(x,y,z+.093,.108,.19,col)
    tube(x,y,z+.19,.094,.008,'593629')
    ball(x,y-.127,z+.105,.03,.059,.051,col)
def notebook(x,y,z):
    box(x,y,z+.025,.47,.36,.05,'3c7169')
    box(x,y,z+.059,.45,.35,.034,IV)
    box(x,y,z+.084,.47,.36,.02,'64a899')
    box(x,y,z+.097,.12,.2,.01,'fff7cc')
def computer(x,y,z,sign=1):
    box(x,y,z+.04,.53,.78,.072,'454653',.03)
    for i in range(4):
        for j in range(10):
            box(x+sign*(i*.062-.048),y+j*.068-.306,z+.081,.049,.055,.011,'222c3d',.004)
    box(x-.174*sign,y,z+.078,.116,.22,.009,'6b6c77')
    box(x+.292*sign,y,z+.293,.054,.78,.49,'363942',.023,(0,.2*sign,0))
    box(x+.26*sign,y,z+.298,.02,.73,.436,'344e66',.009,(0,.2*sign,0))
    for i in range(4):
        box(x+(.271-.015*i)*sign,y-.04,z+.437-i*.079,.012,.38 if i%2==0 else .53,.028,'f6c36f' if i==0 else '7fc6c8',.005,(0,.2*sign,0))
    ball(x+.33*sign,y,z+.29,.014,.061,.062,'9595a0',(0,.2*sign,0))
def note(y,z,col,left=True):
    def rect(x,y,z,a,b,c,col):
        if left: box(x,y,z,a,b,c,col,.004)
        else: box(y,6.4-x,z,b,a,c,col,.004)
    rect(.121,y,z,.02,.32,.41,col)
    rect(.14,y,z+.17,.02,.07,.049,'d0584b')
    for i in range(4):
        rect(.135,y-.018,z+.089-i*.052,.012,.21 if i%2 else .16,.012,ASH)
def window(x,w):
    y=6.34; z=1.59
    box(x,y,z,w,.1,1.9,'2b3264' if night else 'bde2ff')
    for i in range(5):
        h=random.uniform(.35,1.02)
        cx=x-w*.4+i*w*.2
        box(cx,y-.059,.69+h/2,w*.19,.03,h,random.choice(['151738','20264f','101433'] if night else ['9abbd4','85aec7','a6c2cf']))
        if night:
            for j in range(int(h/.196)):
                for k in range(2):
                    if (i*2+j+k)%3:
                        box(cx+(k-.5)*w*.083,y-.077,.69+h-.119-j*.196,w*.055,.025,.086,'ffcf7e',.007)
    if night:
        ball(x+.747,y-.076,1.84,.128,.026,.128,'ffdd91')
        for j in range(7):
            ball(x-1.03+.30*j,y-.073,1.82+.098*sin(j*4),.018,.009,.018,'fff5ae')
    for dx in [-w/2,0,w/2]:
        box(x+dx,y-.092,z,.081,.12,1.91,WHITE)
    for dz in [-.93,.93]: box(x,y-.135,z+dz,w+.14,.27,.092,WHITE)
    for i in range(7):
        box(x,y-.162,2.48-i*.066,w+.04,.11,.067,'e4d5c0',.018,(.31,0,0))

def cushion(x,y,z,a,b,c,col):
    # Subdivide a rounded pillow and tuck the center of the four edges.
    mesh=bpy.data.meshes.new('Linen')
    bm=bmesh.new()
    bmesh.ops.create_cube(bm,size=2)
    bmesh.ops.subdivide_edges(bm,edges=list(bm.edges),cuts=22,use_grid_fill=True)
    for v in bm.verts:
        u,w,h=v.co
        v.co.x=u*a*.5*(.963+.047*w*w-.062*h*h)
        v.co.y=w*b*.5*(.975+.035*u*u-.039*h*h)
        v.co.z=h*c*.5*(1.11-.453*(u*u+w*w))-.051*u
        v.co.z+=.009*(u**6*sin(w*21)+w**6*sin(u*24))
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    for p in mesh.polygons: p.use_smooth=True
    mesh.materials.append(material(col))
    o=bpy.data.objects.new('Pillow',mesh)
    group.objects.link(o)
    o.location=(x,y,z)
    mod=o.modifiers.new('Soft edge','SUBSURF')
    mod.levels=1; mod.render_levels=1
def bedroom():
    newgroup('Entry and coat rack')
    box(.04,.734,1.16,.082,1.33,2.32,'ddc8b1')
    for y in [.12,1.35]: box(.082,y,1.17,.135,.106,2.36,'fbf2e1')
    box(.087,.736,2.343,.138,1.34,.129,'fbf2e1')
    for z,h in [(.6,.73),(1.62,1.12)]:
        box(.091,.736,z,.039,.91,h,'f7e9d6')
        box(.113,.736,z,.016,.8,h-.11,'e7d6c3')
    rod((.11,.36,1),(.24,.36,1),.035,GOLD)
    ball(.236,.36,1,.064,.066,.062,GOLD)
    rod((.135,.24,2.155),(.135,1.28,2.155),.028,INK)
    for y,col in [(.55,'f5e6d3'),(1.03,'719997')]:
        rod((.14,y,2.15),(.26,y,2.16),.026,INK)
        ball(.232,y,1.762,.129,.152,.432,col)
        for s in [-1,1]:
            ball(.217,y+s*.129,1.81,.084,.083,.28,col,(s*.21,0,0))
        box(.365,y,1.69,.03,.027,.61,'e7d8bf')
    newgroup('Calendar and lamp')
    rod((.165,.22,2.586),(.165,5.13,2.586),.025,INK)
    for y in [.24,2.71,5.11]:
        rod((0,y,2.586),(.185,y,2.586),.045,INK)
    rod((.15,2.71,2.59),(.63,2.71,2.59),.03,INK)
    rod((.63,2.71,2.59),(.63,2.71,2.42),.025,INK)
    tube(.63,2.71,2.355,.234,.222,'ffcf7e' if night else 'e4ba66',5)
    ball(.63,2.71,2.244,.164,.164,.072,'fff5ae')
    lamp(.63,2.71,2.105,41 if night else 28,.24,(0,2.7,1),'ffb351' if night else 'ffcd77',True)
    box(.06,2,1.63,.104,.69,.878,IV)
    box(.12,2,1.944,.028,.68,.172,'78aeaa')
    for i in range(5):
        for j in range(6):
            box(.119,1.769+j*.09,1.33+i*.113,.024,.055,.051,'be7761' if j==5 else '736a65',.005)
    box(.051,3.4,1.57,.09,1.65,.83,'b78c6a')
    for j,col in enumerate(['f4c875','fff1cf','95c2bb','fffef5']):
        note(2.82+j*.383,1.53+.07*(j%2),col)
    box(.066,3.89,2.279,.091,.54,.441,WOOD)
    box(.12,3.89,2.279,.035,.46,.36,'80abc0')
    ball(.14,3.97,2.34,.015,.079,.079,'ffda88')
    ball(.14,3.813,2.164,.017,.146,.068,'688c62')
    newgroup('Nightstand')
    box(.683,1.768,.39,.94,.97,.72,WOOD,.061)
    box(.682,1.76,.787,1.05,1.1,.115,OAK,.038)
    for z in [.248,.563]:
        box(1.159,1.751,z,.065,.893,.294,OAK,.03)
        box(1.224,1.751,z,.09,.17,.045,'b1783a')
    plant(.53,1.537,.843,.83)
    tube(.921,1.84,.865,.176,.043,INK)
    tube(.892,1.84,1.044,.177,.128,INK,10,(0,pi/2,0))
    tube(.961,1.84,1.044,.147,.019,IV,10,(0,pi/2,0))
    for end in [(1.005,1.93,1.098),(1.002,1.84,1.159)]:
        rod((.995,1.84,1.045),end,.012,INK)
    newgroup('Wardrobe and window')
    box(1.21,5.665,1.275,2.27,1.318,2.53,'bc8757',.083)
    for dx in [-.54,.54]:
        box(1.21+dx,4.981,1.275,1.051,.117,2.35,'e0b681',.04)
        box(1.21+dx*.277,4.876,1.25,.077,.099,.569,'976439')
    window(4.57,2.46)
    box(4.55,5.373,.872,2.794,1.15,.14,OAK,.048)
    for x in [3.301,5.73]:
        box(x,5.381,.434,.133,1.088,.826,'ad784d')
    plant(3.53,5.54,.945)
    computer(4.544,5.309,.942,-1)
    if night:
        lamp(4.52,5.27,1.28,1.9,.28,(4.54,5.309,.94),'82bfff',True)
    noodles(5.372,5.267,.944)
    newgroup('Duvet and pillow')
    box(3.57,1.273,.02,2.4,1.7,.051,'adb6c6')
    box(3.57,1.273,.046,2.236,1.54,.014,'959eb8')
    for x in [.54,5.294]:
        for y in [2.42,4.634]:
            box(x,y,.215,.186,.179,.38,WOOD,.043)
    box(.292,3.46,.706,.31,2.61,1.397,OAK,.143)
    box(.415,3.46,.78,.18,2.267,1.131,'c38c5c',.087)
    box(2.926,3.46,.374,5.34,2.63,.22,'b17c4d',.07)
    box(2.926,3.46,.53,5.45,2.732,.18,OAK,.072)
    box(2.984,3.46,.72,5.241,2.488,.3,'fff2d7',.138)
    cushion(1.164,3.46,.969,1.261,1.858,.392,'fff6df')
    box(3.949,3.46,.889,3.31,2.548,.332,'969acb',.161)
    box(2.405,3.46,.918,.399,2.568,.336,'f8f0e4',.148)
    for i in range(4):
        for j in range(4):
            u=2.91+i*.74; v=2.565+j*.566+i%2*.108
            for k in range(4):
                ang=k*pi*.5+.1
                ball(u+.059*cos(ang),v+.059*sin(ang),1.055,.066,.035,.006,'c6c7e7',(0,0,ang))

def spot(name, p):
    from bpy_extras.object_utils import world_to_camera_view
    bpy.context.view_layer.update()
    ndc=world_to_camera_view(sc, sc.camera, Vector(p))
    print('SPOT', name, round(ndc.x*1280), round((1-ndc.y)*720))

def saveimage(room):
    sc.render.filepath=str(Path('/tmp')/(room+'_preview.png') if preview else ROOT/'assets'/(room+'.png'))
    if not preview and room in ('bedroom','office'):
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'art_src'/(room+'.blend')))
    bpy.ops.render.render(write_still=True)

def file_drawers(x,y,h=.83):
    box(x,y,h/2,.836,.652,h,'b58c69')
    for i in range(3):
        z=(i+.5)*(h-.05)/3+.043
        box(x+.427,y,z,.068,.618,h*.297,'d6b189',.028)
        box(x+.481,y,z+.039,.063,.198,.031,'906443')

def chair(x,y,reverse=False):
    sign=-1 if reverse else 1
    for i in range(5):
        a=pi*i*2/5
        dx,dy=.405*cos(a),.405*sin(a)
        rod((x,y,.182),(x+dx,y+dy,.098),.04,INK)
        ball(x+dx,y+dy,.075,.062,.064,.075,'292c32')
    tube(x,y,.313,.082,.35,INK)
    box(x,y,.54,.838,.85,.19,'495061',.093)
    box(x-.431*sign,y,.965,.168,.885,.878,'424655',.081,(0,-.136*sign,0))
    for dy in [-.422,.422]:
        rod((x,y+dy,.528),(x,y+dy,.79),.036,INK)
        box(x,y+dy,.796,.516,.108,.092,INK,.042)

def partition(x,y,size,along_y=True):
    a,b=(.112,size) if along_y else (size,.112)
    box(x,y,.65,a,b,1.3,'e4e4df',.048)
    for s in [-1,1]:
        X=x+(.058*s if along_y else 0)
        Y=y+(.058*s if not along_y else 0)
        da,db=(.023,size-.106) if along_y else (size-.106,.023)
        box(X,Y,.49,da,db,.862,'a59e98',.01)
        box(X,Y,1.078,da,db,.321,'70b4ba',.01)

def noodles(x,y,z):
    bowl='f7bf52'
    tube(x,y,z+.151,.203,.296,bowl,13)
    tube(x,y,z+.288,.274,.055,IV)
    tube(x,y,z+.15,.243,.087,'d66549',11)
    ball(x+.177,y-.175,z+.147,.049,.061,.061,IV)
    tube(x,y,z+.312,.232,.013,'c67231')
    for j in range(18):
        a=j*.997*pi
        rad=.132*random.random()**.5
        ball(x+cos(a)*rad,y+sin(a)*rad,z+.323+random.random()*.013,.079,.021,.015,'fbd270',(0,.1,a))
    for j in range(11):
        a=j*.567*pi
        rad=random.random()*.169
        ball(x+cos(a)*rad,y+sin(a)*rad,z+.356,.037,.026,.019,random.choice(['649659','eb7142','a3c055']))
    for j in (0,.06):
        rod((x,y-.087+j,z+.27),(x-.175,y-.302+j,z+.65),.013,'6c4e37')
def blackboard(y,z,w,left=True):
    rect=lambda x,y,z,a,b,c,col: box(x,y,z,a,b,c,col) if left else box(y,6.4-x,z,b,a,c,col)
    rect(.046,y,z,.09,w,.972,'9a7157')
    rect(.091,y,z,.019,w-.111,.857,'c99766')
    for j in range(4):
        note(y+(j-1.5)*.414,z+.16*(.5-j%2),['fdf3dc','b3d9d3','fff0c1','fafafd'][j],left)
def office():
    newgroup('Memos and books')
    blackboard(1.311,1.926,2.062)
    blackboard(4.815,1.966,2.129,False)
    tube(.098,3.406,2.033,.332,.122,'9a7157',10,(0,pi/2,0))
    tube(.165,3.406,2.033,.291,.02,IV,10,(0,pi/2,0))
    for i in range(12):
        a=i*pi/6
        ball(.183,3.406+.244*cos(a),2.033+.244*sin(a),.014,.021,.021,BROWN)
    for a in [pi*.77,pi*.19]:
        rod((.19,3.406,2.033),(.19,3.406+.192*cos(a),2.033+.192*sin(a)),.016,INK)
    box(.355,5.422,1.208,.657,1.806,2.397,'a17960')
    for i in range(3):
        box(.709,5.42,.192+i*.357,.068,1.693,.32,'c3976e')
        for y in [5.01,5.88]:
            box(.767,y,.211+i*.357,.06,.198,.037,'906541')
    for z in [1.125,1.722]:
        box(.703,5.443,z,.456,1.826,.086,'c69870')
        books(.739,4.686,z+.043,16)
    window(2.216,2.589)
    newgroup('Other cubicles')
    # Rear staff desks run along the left wall.
    for y in [1.699,4.354]:
        box(.781,y,.883,1.385,2.492,.132,'e1b781',.049)
        file_drawers(.963,y-0.819)
        box(.824,y+.998,.447,1.157,.114,.884,'ae8866')
        chair(2.026,y+.063,True)
    plant(.631,.571,.95,1.09)
    books(.551,1.771,.95,6)
    notebook(1.098,1.51,.953)
    pens(.817,2.575,.955)
    computer(.901,3.858,.952,-1)
    mug(1.131,4.549,.952)
    plant(1.084,5.177,.953,.745)
    partition(1.515,3.017,2.98,False)
    partition(3.056,3.315,5.997)
    partition(4.688,3.671,3.238,False)
    # Opposite office, at right.
    box(3.84,5.085,.881,1.408,2.566,.132,'deb384',.052)
    box(3.881,4.01,.452,1.246,.134,.868,'be9774')
    file_drawers(3.832,5.804)
    books(3.515,4.022,.954,6)
    computer(3.994,4.989,.954,-1)
    pens(3.612,5.597,.954)
    plant(3.864,5.995,.954,.847)
    mug(4.295,4.227,.95)
    chair(5.166,5.01,True)
    plant(5.958,5.798,.02,2.311)
    newgroup('Staff chair')
    chair(4.365,2.353)
    # A short book ledge attached to the end of the cubicle.
    box(3.397,1.437,.435,.584,1.994,.813,'c09774')
    box(3.429,1.433,.86,.656,2.019,.091,'e2b88a')
    books(3.385,.609,.908,7)
    notebook(3.469,1.844,.911)
    newgroup('Desk')
    box(5.427,2.157,.987,1.417,2.848,.163,'dfb37f',.061)
    box(5.945,2.152,.451,.174,2.651,.925,'bc9c7e',.047)
    box(5.4,.904,.46,1.145,.112,.911,'bb946b',.042)
    file_drawers(5.373,3.04,.894)
    computer(5.279,2.589,1.073)
    pens(5.801,3.147,1.073)
    mug(5.69,1.277,1.073)
    noodles(5.123,1.276,1.073)
    ball(5.069,2.01,1.12,.112,.076,.049,INK)
    box(5.83,2.47,1.082,.149,.476,.018,'ab7f57')
    ball(5.836,2.467,1.103,.054,.052,.016,'f9d27c')
    plate=group
    partition(4.251,.377,2.414,False)
    newgroup('Foreground edging')
    plant(2.391,.433,.007,1.517)
    return plate

if __name__ == "__main__":
    jobs=set(args) & {'bedroom','bedroom_night','office'}
    for room_name in ('bedroom','bedroom_night'):
        if not jobs or room_name in jobs:
            setup(room_name)
            bedroom()
            spot('bed', (3.15, 3.46, 1.05))
            spot('rug', (2.35, 1.55, 0.08))
            spot('alarm', (0.92, 1.84, 1.12))
            spot('door', (0.12, 0.74, 1.35))
            spot('table', (4.9, 5.25, 1.15))
            saveimage(room_name)

    if not jobs or 'office' in jobs:
        setup('office')
        desk=office()
        spot('chair', (4.36, 2.35, 1.05))
        spot('desk', (5.2, 1.7, 1.15))
        saveimage('office')
        for ob in sc.objects:
            if ob.type=='MESH' and ob.name not in desk.objects:
                ob.visible_camera=False
        sc.render.film_transparent=True
        saveimage('desk')
