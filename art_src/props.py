"""Small animated props, ortho camera, same scale as the shop fronts."""
import math as m
import os
import bpy as b
from mathutils import Vector
p = os.path.dirname(os.path.abspath(__file__))
b.ops.wm.read_factory_settings(use_empty=True)
s = b.context.scene
s.render.engine = 'CYCLES'
s.cycles.samples = 6
s.cycles.use_denoising = True
s.cycles.max_bounces = 3
s.render.resolution_percentage = 100
s.render.film_transparent = True
s.render.image_settings.color_mode = 'RGBA'
s.view_settings.view_transform = 'AgX'
s.view_settings.look = 'AgX - Medium High Contrast'
s.world = b.data.worlds.new('Soft skylight')
s.world.color = (0.65,0.73,0.86)
b.ops.object.camera_add()
cam = s.camera = b.context.object
cam.data.type='ORTHO'
def point(obj,target):
    obj.rotation_euler = (Vector(target)-obj.location).to_track_quat('-Z','Y').to_euler()
def render(name, scale, z, angle, pixels):
    cam.location = (0,-10,z+10*m.tan(m.radians(angle)))
    point(cam,(0,0,z))
    cam.data.ortho_scale=scale
    s.render.resolution_x=s.render.resolution_y=pixels
    s.render.filepath=os.path.join(p,'..','assets','town',name+'.png')
    b.ops.render.render(write_still=True)
for x,y,z,power in [(-4,-5,7,850),(3,2,5,420)]:
    b.ops.object.light_add(type='AREA',location=(x,y,z))
    a=b.context.object
    a.data.energy=power
    a.data.shape='DISK'
    a.data.size=5
    point(a,(0,0,1.2))
materials={}
def mat(c):
    if c not in materials:
        t = b.data.materials.new(c)
        t.diffuse_color=tuple((i/255)**2.2 for i in bytes.fromhex(c))+(1,)
        materials[c]=t
    return materials[c]
def shape(pos,r,c,bevel=None,ang=(0,0,0)):
    if bevel is None: b.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=20,location=pos)
    else: b.ops.mesh.primitive_cube_add(size=2,location=pos)
    o=b.context.object
    o.scale=r
    o.rotation_euler=ang
    o.data.materials.append(mat(c))
    if bevel is not None:
        b.ops.object.transform_apply(location=False,rotation=False,scale=True)
        mo=o.modifiers.new('Corners','BEVEL')
        mo.width=bevel
        mo.segments=5
        mo.harden_normals=True
        o.modifiers.new('Smooth faces','WEIGHTED_NORMAL')
    else:
        for f in o.data.polygons: f.use_smooth = True
    return o
def clean():
    for o in list(s.objects):
        if o.type=='MESH': b.data.objects.remove(o,do_unlink=True)
# Stacked spruce boughs, scalloped hem.
shape((0,0,.54),(.15,.15,.53),'85492D',.11)
for i in range(5):
    t=m.tau*i/5
    shape((.15*m.cos(t),.15*m.sin(t),.1),(.14,.08,.1),'85492D',None,(0,0,t))
for k, c in enumerate(['1E5945','247053','398656','4C985C','64A962','75B86B']):
    r=.92-.108*k
    z=.64+.33*k
    n=120
    verts=[(0,0,z-.06)]
    faces=[]
    rows=[(.69,.0),(.94,.02),(1,.09),(.97,.18),(.64,.45),(.33,.65),(.03,.72)]
    for j,(mult,h) in enumerate(rows):
        for i in range(n):
            t=m.tau*i/n
            ripple=m.cos((12-k)*t+.75*k)
            rr=r*(mult + ripple*.017*(1-j/6))
            verts.append((rr*m.cos(t),rr*m.sin(t),z+h*r**.54+.046*ripple*min(1,(6-j)/4)))
            a=1+j*n+i
            d=1+j*n+(i+1)%n
            faces.append((0,d,a) if not j else (a-n,d-n,d,a))
    faces.append(tuple(range(len(verts)-n,len(verts))))
    me=b.data.meshes.new('Bough')
    me.from_pydata(verts,[],faces)
    tree=b.data.objects.new('Fir',me)
    s.collection.objects.link(tree)
    me.materials.append(mat(c))
    for f in me.polygons:f.use_smooth=True
    tree.modifiers.new('Soft','SUBSURF').render_levels=2
render('fir',3,1.36,22,360)
clean()
# Taxi, facing away from the viewer.
for x in [-1,1]:
    for y in [-1,1]:
        shape((.58*x,.64*y,.23),(.136,.235,.23),'30282B',.10)
shape((0,0,.47),(.68,1.14,.29),'E8A537',.19)
shape((0,.04,.77),(.588,.735,.325),'384C64',.235)
shape((0,.05,1.03),(.482,.514,.087),'F5BA55',.082)
shape((0,.07,1.148),(.167,.105,.061),'FFFAE2',.035)
for x in [-1,1]:
    shape((.44*x,-1.1,.47),(.148,.043,.084),'C52E22',.035)
    shape((.699*x,.4,.8),(.097,.069,.055),'E0AC52')
    shape((.552*x,.03,.83),(.045,.044,.19),'F0BA5D',.035)
shape((0,-1.14,.45),(.135,.02,.06),'FFF8E9',.014)
shape((0,-1.12,.29),(.5,.063,.063),'676169',.046)
render('cab',2.7,.56,41,224)
clean()
for i,(hair,shirt,pants) in enumerate([('704133','E8AA52','615574'),('69605F','449A8D','483744'),('A2542F','CE5958','344C6C')]):
    skin='FAC298'
    for x in [-1,1]:
        shape((x*.112,0,.217),(.098,.11,.14),pants)
        shape((x*.112,-.03+.082*x,.088),(.105,.16,.075),'553733')
        shape((x*.246,-.003,.515),(.075,.083,.14),shirt,None,(x*.5,x*-.16,0))
        shape((x*.258,-x*.076,.365),(.066,.07,.081),skin)
        shape((x*.44,0,1.03),(.086,.085,.09),skin)
    shape((0,0,.496),(.227,.157,.264),shirt)
    shape((0,-.153,.554),(.085,.021,.085),'FFECB6')
    shape((0,0,1.064),(.49,.411,.457),skin)
    shape((0,.042,1.205),(.511,.43,.413),hair)
    for n in range(5):
        x=(n-2)*.156
        shape((x,-.29+x*x*.84,1.36-.61*x*x),(.153,.119,.139),hair,None,(0,.5,0))
    if i!=1: shape((.26,.259,1.528),(.203,.184,.175),hair)
    for x in (-1,1):
        shape((x*.197,-.374,.992),(.039,.021,.055),'3D231D')
        shape((x*.291,-.31,.937),(.058,.022,.03),'F18579')
    shape((0,-.387,.91),(.033,.017,.015),'7B4238')
    root=b.data.objects.new('Stroll',None)
    s.collection.objects.link(root)
    for o in list(s.objects):
        if o.type=='MESH':o.parent=root
    root.rotation_euler.z=-.85
    render('pal'+str(i),1.92,.79,15,180)
    clean()
