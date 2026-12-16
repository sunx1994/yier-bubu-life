"""Build the toy bear and render orthographic sprites, with Blender 4.5 LTS.
Blender -b --factory-startup -t 4 --python-exit-code 1 -P art_src/bear.py
To preview a subset of poses, add -- idle front walk2
Include --save alongside pose names to also regenerate bear.blend.
"""
from pathlib import Path
from math import sin, cos, sqrt, pi, radians, asin
import bpy, random, sys
from mathutils import Vector, Euler, Quaternion

ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / 'assets' / 'bear'
OUTPUT.mkdir(parents=True, exist_ok=True)
PREVIEW = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
SAVE_MODEL = not PREVIEW or '--save' in PREVIEW
if '--save' in PREVIEW: PREVIEW.remove('--save')
bpy.ops.wm.read_factory_settings(use_empty=True)
s = bpy.context.scene
s.render.engine = 'CYCLES'
s.render.resolution_x = s.render.resolution_y = 320
s.render.resolution_percentage = 100
s.render.image_settings.file_format = 'PNG'
s.render.image_settings.color_mode = 'RGBA'
s.render.film_transparent = True
s.render.use_persistent_data = True
s.render.filter_size = 1.15
s.cycles.samples = 12
s.cycles.max_bounces = 3
s.cycles.diffuse_bounces = 2
s.cycles.glossy_bounces = 1
s.cycles.use_denoising = True
s.cycles.use_adaptive_sampling = True
s.view_settings.view_transform = 'AgX'
s.view_settings.look = 'AgX - Medium High Contrast'
s.world = bpy.data.worlds.new('Studio')
s.world.use_nodes = True
s.world.node_tree.nodes['Background'].inputs[0].default_value = (.72,.78,.88,1)
s.world.node_tree.nodes['Background'].inputs[1].default_value = .5
rng = random.Random(36)
def link(obj, name, loc, parent=None, rot=(0,0,0), mat=None):
    s.collection.objects.link(obj)
    obj.name = name
    obj.parent = parent
    obj.location = loc
    obj.rotation_euler = rot
    if mat: obj.data.materials.append(mat)
    return obj
def pivot(name, loc=(0,0,0), parent=None):
    o = link(bpy.data.objects.new(name, None),name,loc,parent)
    o.empty_display_type = 'PLAIN_AXES'
    o.empty_display_size = .08
    return o
def color(hexstr):
    return tuple(((int(hexstr[i:i+2],16)/255+.055)/1.055)**2.4 for i in [0,2,4])+(1,)
def material(name, hexstr, rough=.72, bump=0, sheen=0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = color(hexstr)
    m.use_nodes=True
    nt = m.node_tree
    bs = nt.nodes.get("Principled BSDF")
    bs.inputs['Base Color'].default_value = m.diffuse_color
    bs.inputs['Roughness'].default_value = rough
    bs.inputs['Specular IOR Level'].default_value = .16
    bs.inputs['Sheen Weight'].default_value = sheen
    if bump:
        noise=nt.nodes.new('ShaderNodeTexNoise')
        noise.inputs['Scale'].default_value = bump
        noise.inputs['Detail'].default_value = 1.5
        noise.location=(-640,-350)
        b=nt.nodes.new('ShaderNodeBump')
        b.location=(-340,-350)
        b.inputs['Strength'].default_value=.35
        b.inputs['Distance'].default_value=.009
        nt.links.new(noise.outputs['Fac'],b.inputs['Height'])
        nt.links.new(b.outputs['Normal'],bs.inputs['Normal'])
    return m
fur = material('Warm ivory velvet','fff8ed',.85,74,.23)
head_fur = material('Peach & cream','fff8ed',.83,78,.22)
ear = material('Cocoa felt','312224',.8,44,.08)
ink = material('Espresso','241610',.68)
tongue = material('Tongue','f17584')
blue = material('Blue cotton','84c6e6',.82,56,.10)
trim = material('Pajama piping','42769a')
sky = material('Pajama collar','a7daf0',.78)
daisy = material('Cotton flowers','f8f4e5')
honey = material('Cotton pollen','f8ce76')
candy = material('Rosewater','f3b5d0',.78,42)
sole = material('Pink sole','c27298')
leather = material('Caramel leather','af5f2c',.48,30)
tan = material('Toffee','d78c46',.56,46)
edge = material('Saddle stitch','743a1e',.45)
brass = material('Snap','fad478',.36)
brass.node_tree.nodes['Principled BSDF'].inputs['Metallic'].default_value=.7
# Keep the blush on the curved face, softened towards each edge.
nt=head_fur.node_tree
def shader(node_type, x,y):
    n=nt.nodes.new('ShaderNode'+node_type)
    n.location=(x,y)
    return n
tex=shader('TexCoord',-1400,360)
ab=shader('VectorMath',-1120,360)
ab.operation='ABSOLUTE'
nt.links.new(tex.outputs['Object'],ab.inputs[0])
delta=shader('VectorMath',-910,360)
delta.operation='SUBTRACT'
delta.inputs[1].default_value=(.65,.67,.353)
nt.links.new(ab.outputs[0],delta.inputs[0])
rad=shader('VectorMath',-700,360)
rad.operation='LENGTH'
nt.links.new(delta.outputs[0],rad.inputs[0])
ramp=shader('ValToRGB',-500,360)
ramp.color_ramp.elements[0].position=.154
ramp.color_ramp.elements[0].color=color('f08b89')
ramp.color_ramp.elements[1].position=.232
ramp.color_ramp.elements[1].color=color('fff8ed')
nt.links.new(rad.outputs['Value'], ramp.inputs[0])
# Restrict mirrored blush to the front, lower half.
sep=shader('SeparateXYZ',-1100,60)
nt.links.new(tex.outputs['Object'],sep.inputs[0])
check=shader('Math',-840,55); check.operation='MAXIMUM'
nt.links.new(sep.outputs['Y'],check.inputs[0])
nt.links.new(sep.outputs['Z'],check.inputs[1])
sign=shader('Math',-610,55); sign.operation='LESS_THAN'
nt.links.new(check.outputs[0],sign.inputs[0])
sign.inputs[1].default_value=0
mix=shader('MixRGB',-200,350)
nt.links.new(sign.outputs[0],mix.inputs[0])
mix.inputs[1].default_value=color('fff8ed')
nt.links.new(ramp.outputs[0],mix.inputs[2])
nt.links.new(mix.outputs[0],nt.nodes['Principled BSDF'].inputs['Base Color'])

def mesh(name, pts, faces, mat, parent, loc=(0,0,0), rot=(0,0,0), smooth=True):
    m=bpy.data.meshes.new(name)
    m.from_pydata(pts, [], faces)
    if smooth: m.polygons.foreach_set('use_smooth',[True]*len(m.polygons))
    return link(bpy.data.objects.new(name,m),name,loc,parent,rot,mat)
def box(parent,name,loc,size,mat,bevel=.025,rot=(0,0,0)):
    pts=[(x*size[0]/2,y*size[1]/2,z*size[2]/2) for z in (-1,1) for y in (-1,1) for x in (-1,1)]
    ob=mesh(name,pts,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(3,2,6,7),(0,4,6,2),(1,3,7,5)],mat,parent,loc,rot)
    mod=ob.modifiers.new('Rounded edges','BEVEL')
    mod.width=bevel; mod.segments=5
    ob.modifiers.new('Normals','WEIGHTED_NORMAL')
    return ob
def xyz(v,size,pear):
    x,y,z=v
    return Vector((x*size[0]*(1-pear*z),y*size[1]*(1-pear*z*.45),z*size[2]))
def egg(parent,name,loc,size,mat,pear=0,rot=(0,0,0),n=32,tufts=0):
    nm=n//2
    points=[(0,0,-size[2])]
    faces=[]
    for j in range(1,nm):
        p=pi*(j/nm-.5)
        for i in range(n):
            a=2*pi*i/n
            points.append(xyz((cos(a)*cos(p),sin(a)*cos(p),sin(p)),size,pear))
    last=len(points)
    points.append((0,0,size[2]))
    for i in range(n):
        a=i+1;b=(i+1)%n+1
        faces.append((0,b,a))
        for j in range(nm-2):
            faces.append((a,b,b+n,a+n));a+=n;b+=n
        faces.append((a,b,last))
    o=mesh(name,points,faces,mat,parent,loc,rot)
    if tufts:
        # Short overlapping fibres at the silhouette. Custom normals blend the pile into the base.
        pts=[]; fs=[]; normals=[]
        for k in range(tufts):
            z=rng.uniform(-1,1); a=rng.uniform(0,2*pi); r=sqrt(1-z*z)
            d=Vector((cos(a)*r,sin(a)*r,z))
            p=xyz(d,size,pear)
            if mat is head_fur and p.y<0 and p.z<.025 and abs(p.x)<.84: continue
            normal=Vector((d.x/size[0],d.y/size[1],d.z/size[2]+pear*d.x*d.x)).normalized()
            sideways=normal.orthogonal().normalized()
            sideways.rotate(Quaternion(normal,rng.uniform(0,2*pi)))
            direction=Vector((-.45*p.x,0,-.45))
            direction-=direction.dot(normal)*normal
            length=rng.uniform(.009,.020)
            tip=p+length*(normal+direction+sideways*.34)
            base=p-.003*normal
            j=len(pts)
            pts.extend([base-.003*sideways,base+.003*sideways,tip])
            normals.extend([normal,normal,normal])
            fs.append((j,j+1,j+2))
        e=mesh('Fleece',pts,fs,mat,o)
        e.data.normals_split_custom_set_from_vertices(normals)
    return o
def line(parent,name,coords,radius,mat,loop=False):
    curve=bpy.data.curves.new(name,'CURVE')
    curve.dimensions='3D'
    curve.resolution_u=8; curve.bevel_depth=radius;curve.bevel_resolution=3
    spline=curve.splines.new('BEZIER')
    spline.bezier_points.add(len(coords)-1)
    for bp,co in zip(spline.bezier_points,coords):
        bp.co=co;bp.handle_left_type=bp.handle_right_type='AUTO'
    spline.use_cyclic_u=loop
    return link(bpy.data.objects.new(name,curve),name,(0,0,0),parent,mat=mat)

root=pivot('Panda')
neck=pivot('Head',(0,-.03,1.92),root)
headsize=(1.08,.88,.917)
skull=egg(neck,'Creamy cheeks',(0,0,0),headsize,head_fur,pear=.124,n=96,tufts=41500)
def face(x,z,y_offset=.012):
    u=z/headsize[2];w=x/(headsize[0]*(1-.124*u))
    return (x,-headsize[1]*(1-.062*u)*sqrt(max(0,1-u*u-w*w))-y_offset,z)
opened=pivot('Awake',parent=neck)
closed=pivot('Asleep',parent=neck)
smiling=pivot('Smile',parent=neck)
sleeping=pivot('Dreaming',parent=neck)
yawning=pivot('Morning stretch',parent=neck)
slurping=pivot('Slurp',parent=neck)
for i in (-1,1):
    egg(neck,'Chocolate ear',(.681*i,.012,.69),(.229,.186,.232),ear,rot=(0,.5*i,0),n=48,tufts=2100)
    eye=egg(opened,'Bead',face(.458*i,-.106,.004),(.098,.032,.110),ink,rot=(.09,0,i*.365),n=40)
    egg(eye,'Sparkle',(-.031,-.029,.037),(.011,.007,.011),daisy,n=16)
    line(closed,'Lashes',[face(.42*i+u,-.133+4.2*u*u) for u in (-.085,-.047,0,.047,.085)],.016,ink)
    line(smiling,'Smile',[face(x*i,z,.026) for x,z in [(0,-.112),(.008,-.146),(.053,-.182),(.102,-.168),(.124,-.125)]],.015,ink)
    line(sleeping,'Smile',[face(x*i,z,.025) for x,z in [(0,-.16),(.04,-.19),(.087,-.154)]],.014,ink)
    line(yawning,'Sleepy eye',[face(.46*i+u*i,v) for u,v in [(.094,-.027),(-.032,-.094),(-.057,-.112),(-.032,-.121),(.092,-.166)]],.022,ink)
    line(slurping,'Happy eye',[face(.46*i+u,-.123-4.7*u*u) for u in (-.081,0,.081)],.019,ink)
egg(smiling,'Mouth',face(0,-.221,.006),(.061,.025,.087),ink,rot=(.216,0,0))
egg(smiling,'Tongue',face(0,-.229,.026),(.043,.012,.059),tongue,rot=(.214,0,0))
egg(yawning,'Yawn',face(0,-.241,.012),(.089,.039,.122),ink,rot=(.24,0,0))
egg(yawning,'Tongue',face(0,-.288,.044),(.060,.012,.048),tongue,rot=(.245,0,0))
egg(slurping,'Mouth',face(0,-.202,.016),(.039,.018,.048),ink,rot=(.2,0,0))

body=pivot('Suit',(0,0,.8),root)
egg(body,'Cotton top',(0,0,0),(.502,.428,.535),blue,.10,n=56)
line(body,'Hem',[(.447*cos(a*pi/12),.373*sin(a*pi/12),-.285) for a in range(24)],.014,trim,True)
line(body,'Button edge',[(.048,-.431*sqrt(1-(z/.535)**2)*(1-.045*z/.535),z) for z in (-.29,-.18,-.08,0,.1,.23)],.009,trim)
for z in (-.205,0,.189):
    y=-.43*sqrt(1-(z/.535)**2)*(1-.045*z/.535)
    egg(body,'Button',(0,y-.013,z),(.034,.019,.035),daisy,n=18)
    for i in (-1,1):
        egg(body,'Thread',(i*.011,y-.032,z),(.005,.004,.006),trim,n=8)
for i in (-1,1):
    tie=egg(body,'Collar',(i*.133,-.367,.24),(.157,.071,.112),sky,rot=(.39,-i*.45,0))
    line(body,'Collar edge',[(i*.012,-.434,.22),(i*.139,-.454,.14),(i*.24,-.424,.19),(i*.295,-.354,.27)],.012,trim)
def flower(parent,loc,rot,scale=1):
    f=pivot('Daisy',loc,parent);f.rotation_euler=rot
    f.scale=(scale,)*3
    for j in range(5):
        a=2*pi*j/5
        egg(f,'Petal',(.022*sin(a),0,.022*cos(a)),(.011,.009,.019),daisy,rot=(0,a,0),n=10)
    egg(f,'Pollen',(0,-.006,0),(.012,.01,.012),honey,n=12)
for i in (-1,1):
    for a,z in [(.62,-.157),(.385,.023),(1.16,-.094),(.93,.13),(1.59,-.23)]:
        sc=sqrt(1-(z/.535)**2)
        flower(body,(i*.502*sin(a)*sc*(1-.1*z/.535),-.427*cos(a)*sc*(1-.045*z/.535),z),(-asin(z/.535),0,i*(a-.08)))
arms=[];legs=[]
for i in (-1,1):
    arm=pivot('Sleeve '+str(i),(i*.421,0,.941),root)
    arms.append(arm)
    egg(arm,'Short sleeve',(0,0,-.092),(.161,.165,.24),blue,n=40)
    egg(arm,'Cuff seam',(0,0,-.211),(.153,.151,.049),trim)
    egg(arm,'Cuff',(0,0,-.232),(.148,.147,.053),sky)
    egg(arm,'Paw',(0,0,-.339),(.153,.153,.226),fur,n=40,tufts=510)
    flower(arm,(i*.157,0,-.078),(0,0,i*pi/2))
    flower(arm,(i*.023,-.164,-.098),(0,.4,0),.72)
    leg=pivot('Leg '+str(i),(i*.220,0,.447),root)
    legs.append(leg)
    egg(leg,'Trouser',(0,0,-.075),(.201,.24,.249),blue,n=40)
    egg(leg,'Cuff',(0,0,-.247),(.168,.199,.065),sky)
    egg(leg,'Sole',(0,-.068,-.384),(.179,.278,.058),sole,n=40)
    egg(leg,'Slipper',(0,-.069,-.327),(.182,.281,.094),candy,n=40)
    for j in (-1,1):
        egg(leg,'Toe',(j*.053,-.29,-.275),(.039,.046,.021),daisy,n=16)
    flower(leg,(.14*i,-.172,-.104),(.16,.1,i*.67),.86)
    flower(leg,(0,-.239,-.065),(0,.6,0),.74)
pack=pivot('Satchel',(0,.492,.872),root)
box(pack,'Satchel',(0,.044,0),(.781,.375,.62),leather,.121)
box(pack,'Lid',(0,.086,.143),(.793,.343,.32),tan,.092)
line(pack,'Handle',[(-.123,.074,.293),(-.089,.073,.379),(.089,.073,.379),(.123,.073,.293)],.034,edge)
for i in (-1,1):
    box(pack,'Tab',(i*.205,.26,.037),(.077,.029,.372),leather,.014)
    egg(pack,'Stud',(i*.205,.282,-.054),(.03,.015,.03),brass,n=22)
    box(pack,'Side pocket',(i*.377,.032,-.083),(.107,.245,.277),tan,.047)
    box(pack,'Pocket flap',(i*.394,.032,.003),(.088,.238,.124),leather,.041)
    egg(pack,'Stud',(i*.442,.026,-.021),(.017,.028,.028),brass,n=22)
    line(pack,'Strap',[(i*.256,-.022,.229),(i*.341,-.424,.235),(i*.348,-.736,.147),(i*.39,-.763,-.113),(i*.447,-.588,-.252),(i*.418,-.322,-.222),(i*.303,-.05,-.198)],.033,leather)
egg(pack,'Tail',(0,-.124,-.416),(.127,.148,.128),fur,tufts=400)

# Hand props are constrained to fixed camera-friendly positions. The drinking
# straw and noodles connect the props to the mouth, above the short paws.
def pot(parent,name,profile,mat):
    pts=[];faces=[]
    n=48
    for j,(r,z) in enumerate(profile):
        for i in range(n):
            a=2*pi*i/n
            pts.append((r*cos(a),r*sin(a),z))
            if j:
                a=(j-1)*n+i;b=(j-1)*n+(i+1)%n
                faces.append((a,b,b+n,a+n))
    return mesh(name,pts,faces,mat,parent)
orange=material('Miso','f89630',.58)
red=material('Chili flake','c94025',.55)
noodle=material('Ramen','ffdc70',.7)
green=material('Basil','34904b',.75)
mint=material('Jade','327563',.55)
bowl=pivot('Noodles',(0,-.778,.923),root)
pot(bowl,'Soup bowl',[(0,-.226),(.199,-.226),(.225,-.209),(.336,.102),(.328,.12),(0,.109)],orange)
pot(bowl,'Paper lip',[(.33,.079),(.347,.086),(.35,.113),(.336,.124),(.323,.12),(.323,.102)],daisy)
pot(bowl,'Belt',[(.242,-.154),(.258,-.136),(.301,-.014),(.299,-.005)],red)
for x in (-.094,0,.094):
    y=-sqrt(.283**2-x*x)
    line(bowl,'Soup rays',[(x-.03,y,-.098),(x+.004,y-.01,-.051),(x+.022,y-.029,-.073)],.011,honey)
for j in range(5):
    r=.04+.056*j
    line(bowl,'Noodle',[(r*cos(a*.2*pi),r*sin(a*.2*pi),.135+rng.uniform(-.011,.012)) for a in range(10)],.026,noodle,True)
for j in range(13):
    x=rng.uniform(-.204,.204)
    y=rng.uniform(-.214,.183)
    box(bowl,'Garnish',(x,y,.155),(.067,.048,.034),green if j%3 else red,.013,rot=(.2,.2,j))
for i in (-1,1):
    line(bowl,'Loose noodles',[(.015*i,-.149,.707),(.019*i,-.195,.45),(.05*i,-.207,.27),(.038*i,-.151,.14)],.013,noodle)
for d in (-1,1):
    line(bowl,'Chopsticks',[(.146,.044,.105),(.444+d*.041,.173,.506)],.017,leather)
cup=pivot('Coffee',(0,-.728,.942),root)
pot(cup,'Takeaway',[(0,-.253),(.128,-.253),(.143,-.248),(.195,.182),(.195,.202),(0,.202)],daisy)
pot(cup,'Sleeve',[(.16,-.119),(.165,-.127),(.19,.063),(.182,.076)],mint)
pot(cup,'Cup lid',[(.192,.163),(.218,.171),(.218,.199),(.196,.206),(.187,.248),(.156,.261),(0,.261)],ink)
line(cup,'Paper straw',[(0,-.048,.211),(0,-.094,.394),(0,-.187,.53),(0,-.185,.69)],.019,tan)
egg(cup,'Logo',(0,-.178,-.029),(.055,.009,.065),daisy,rot=(.124,.36,0))
line(cup,'Coffee bean',[(-.013,-.184,-.082),(-.011,-.193,-.046),(.012,-.197,-.011),(.013,-.204,.012)],.007,mint)
cam=bpy.data.cameras.new('Sprite camera')
cam.type='ORTHO'
cam.ortho_scale=3.285
cx=radians(12)
s.camera=link(bpy.data.objects.new('Camera',cam),'Camera',(0,-9*cos(cx),1.442+9*sin(cx)),rot=(pi/2-cx,0,0))

def softbox(name,loc,energy,size,col,target=(0,0,1.4)):
    a=bpy.data.lights.new(name,'AREA')
    a.energy=energy
    a.shape='DISK'
    a.size=size
    a.color=col
    o=link(bpy.data.objects.new(name,a),name,loc)
    o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
softbox('Daylight',(-3.5,-4.2,6.2),597,4.2,(1,.935,.873))
softbox('Skylight',(3.5,2.2,5.2),528,3.1,(1,.91,.79))
softbox('Bounce',(4,-4,2.3),160,3.9,(.806,.898,1))
softbox('Reflected floor',(-1,-3.6,-1.6),41,3.7,(1,.774,.594))
def visibility(o,flag,frame):
    for c in o.children_recursive:
        c.hide_render=not flag
        c.hide_viewport=not flag
        c.keyframe_insert('hide_render',frame=frame)
        c.keyframe_insert('hide_viewport',frame=frame)
def pose(name,frame):
    straight=name.startswith('down') or (name.startswith('back') and len(name)>4)
    walking=name.startswith('walk') or straight
    n=int(name[4:]) if walking else 0
    phase=n*pi*(.5 if straight else .25)
    swing=cos(phase) if walking else 0
    bounce=sin(phase)**2*.064 if walking else 0
    root.location=(0,0,bounce)
    root.rotation_euler=(0,0,radians({'front':0,'idle':-45,'back':180,'sit':46,'type':46,'sleep':92,'yawn':0,'eat':0,'sip':-28}.get(
        'back' if name.startswith('back') else ('front' if name.startswith('down') else name.replace('_blink','')),-69)))
    neck.location=(0,-.085 if walking else -.03,1.92)
    neck.rotation_euler=(.015 if walking else -.06,-.028*swing,.090 if walking else (.1 if name.startswith('idle') else 0))
    pack.location=(0,.492,.872+bounce*.61)
    pack.rotation_euler=(.13 if walking else 0,0,0)
    for a,l,i in zip(arms,legs,(-1,1)):
        a.location=(i*.421,0,.941)
        a.scale=(1,1,1)
        l.location=(i*.220,0,.447)
        a.rotation_euler=(-.116+i*swing*1.02,-i*.306,0)
        l.rotation_euler=(-i*swing*.818,-i*.028,0)
        if walking:
            l.rotation_euler.x += .55*max(0,-i*sin(phase))
            l.location.y=-i*.088*swing
            l.location.z+=.053*max(0,-i*swing)-.023*max(0,i*swing)
    if name in ['sit','type']:
        root.location.z=-.128
        neck.location=(0,-.104,1.888)
        neck.rotation_euler=(.167,-.04,.04)
        for a,l,i in zip(arms,legs,(-1,1)):
            a.rotation_euler=(-1.30,0,-i*.22)
            if name=='type':
                a.location.y=-.118
                a.scale.z=1.29
                a.rotation_euler=(-1.35+i*.16,0,-i*.27)
            l.rotation_euler=(-1.03,-i*.03,0)
    if name=='yawn':
        neck.rotation_euler=(-.221,.099,.021)
        for a,i in zip(arms,(-1,1)):
            a.location.y=-.091
            a.rotation_euler=(0,-i*1.718,0)
            a.scale.z=1.24
    if name in ['eat','sip']:
        neck.rotation_euler=(.091,0,0)
        for a,i in zip(arms,(-1,1)):
            a.location.y=-.184
            a.scale.z=1.45
            a.rotation_euler=(-1.53,0,-i*(.099 if name=='eat' else .324))
    if name=='sleep':
        root.location=(-1.254,0,.449)
        root.rotation_euler=(pi*.5,0,pi*.5)
        neck.location=(0,.489,1.622)
        neck.rotation_euler=(root.rotation_euler.to_matrix().inverted() @ Euler((.227,.16,.409)).to_matrix()).to_euler()
        for a,l,i in zip(arms,legs,(-1,1)):
            a.rotation_euler=(-2.38,-i*.34,0)
            a.location=(i*.674,-.059,1.048)
            l.rotation_euler=(-.142+i*.08,-i*.154,0)
    asleep=name=='sleep' or name.endswith('_blink')
    visibility(opened,not asleep and name not in ['yawn','eat','sip'],frame)
    visibility(closed,asleep,frame)
    visibility(smiling,name not in ['sleep','yawn','eat','sip'],frame)
    visibility(sleeping,name=='sleep',frame)
    visibility(pack,name in ['idle','idle_blink','back','sip'] or walking,frame)
    visibility(yawning,name=='yawn',frame)
    visibility(slurping,name in ['eat','sip'],frame)
    visibility(bowl,name=='eat',frame)
    visibility(cup,name=='sip',frame)
    for ob in [root,neck,pack,*arms,*legs]:
        ob.keyframe_insert('location',frame=frame)
        ob.keyframe_insert('rotation_euler',frame=frame)
        ob.keyframe_insert('scale',frame=frame)
    s.timeline_markers.new(name,frame=frame)
poses=['front','idle','back','sit','sleep']+['walk%d'%n for n in range(8)]
poses+=['front_blink','idle_blink','type','yawn','eat','sip']+['back%d'%n for n in range(4)]
poses+=['down%d'%n for n in range(4)]
for idx,name in enumerate(poses,1): pose(name,idx)
s.frame_end=len(poses)
s.frame_set(2)
s.render.fps=12
s.render.filepath='//../assets/bear/preview.png'
# Match the exported sprite framing when the .blend is opened interactively.
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type != 'VIEW_3D': continue
        view=area.spaces.active
        view.region_3d.view_perspective='CAMERA'
        view.region_3d.view_camera_zoom=8
        view.shading.type='SOLID'
        view.shading.color_type='MATERIAL'
        view.shading.show_cavity=True
        view.overlay.show_overlays=False
notes=bpy.data.texts.new('角色动作说明')
notes.write('小熊的一天   /   角色动作库\n\n')
notes.write('选择对应帧按 F12 渲染。默认导出 320 × 320，透明背景，脚底约 (160,300)。\n')
notes.write('Panda 为空对象总控。通过 Head、Sleeve、Leg、Satchel 等节点编辑姿势。\n')
notes.write('脚本根据几何和关键帧重新构建整个模型，执行前请将手工调整后的工程另存。\n\n')
notes.write('\n'.join(f'{index:02}    {name}' for index,name in enumerate(poses,1)))
bpy.context.preferences.filepaths.save_version=0
if SAVE_MODEL:
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'art_src'/'bear.blend'),compress=True)
for name in PREVIEW or poses:
    s.frame_set(poses.index(name)+1)
    s.render.filepath=str(OUTPUT/(name+'.png'))
    bpy.ops.render.render(write_still=True)
