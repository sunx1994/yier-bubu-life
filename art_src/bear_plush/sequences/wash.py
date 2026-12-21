"""Original 3D wash shot, timed to the existing 10 Hz HUD clip. Rebuild in Blender 4.5."""
import bpy,sys,math
from mathutils import Vector
from math import sin,cos,pi
from pathlib import Path
P=Path(__file__).resolve().parents[1];D=P/'local/full'
args=sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.open_mainfile(filepath=str(P/'motion_27/bear_plush_27.blend'),load_ui=False,use_scripts=False)
s=bpy.context.scene;O=bpy.data.objects
s.frame_set(1)
for o in s.objects:o.animation_data_clear()
s.timeline_markers.clear()
s.frame_start=1;s.frame_end=20;s.render.fps=10
s.name='Morning | Brush and wipe'
s.render.resolution_x=808;s.render.resolution_y=352;s.render.resolution_percentage=100
s.render.film_transparent=False;s.render.image_settings.file_format='JPEG'
s.render.image_settings.color_mode='RGB';s.render.image_settings.quality=96
s.cycles.samples=8;s.cycles.adaptive_min_samples=3;s.cycles.max_bounces=3
s.cycles.use_denoising=True;s.cycles.use_animated_seed=False
s.render.use_persistent_data=True
c=s.camera;c.location=(0,-9,2.62);c.rotation_euler=(Vector((0,0,1.83))-c.location).to_track_quat('-Z','Y').to_euler()
c.data.ortho_scale=6.04;c.data.dof.use_dof=False
matcache={}
def mat(hexcode):
    if hexcode in matcache:return matcache[hexcode]
    m=bpy.data.materials.new(hexcode)
    m.use_nodes=True
    bs=m.node_tree.nodes.get('Principled BSDF')
    m.diffuse_color=tuple(((n/255+.055)/1.055)**2.4 for n in bytes.fromhex(hexcode))+(1,)
    bs.inputs['Base Color'].default_value=m.diffuse_color
    bs.inputs['Roughness'].default_value=.36 if hexcode!=cloth else .86
    if hexcode==brass:bs.inputs['Metallic'].default_value=.73
    if hexcode==cloth:bs.inputs['Sheen Weight'].default_value=.5
    matcache[hexcode]=m
    return m
def link(name,p,colour,parent=None):
    o=bpy.context.object;o.name=name;o.parent=parent;o.location=p
    for f in o.data.polygons:f.use_smooth=True
    o.data.materials.append(mat(colour))
    return o
def egg(name,p,r,colour,parent=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=16)
    o=link(name,p,colour,parent);o.scale=r
    return o
def box(name,p,size,colour,bev=.04,parent=None):
    bpy.ops.mesh.primitive_cube_add(size=1)
    o=link(name,p,colour,parent)
    for v in o.data.vertices:
        for i in range(3):v.co[i]*=size[i]
    b=o.modifiers.new('Soft edges','BEVEL');b.width=bev;b.segments=5
    o.modifiers.new('Flat sides','WEIGHTED_NORMAL')
    return o
def cyl(name,p,r,h,colour,parent=None):
    bpy.ops.mesh.primitive_cylinder_add(vertices=40,radius=r,depth=h)
    o=link(name,p,colour,parent)
    b=o.modifiers.new('Rounded rim','BEVEL');b.width=min(.025,r*.23,h*.23);b.segments=3
    o.modifiers.new('Faces','WEIGHTED_NORMAL')
    return o
def pipe(name,points,r,col,parent=None):
    curve=bpy.data.curves.new(name,'CURVE');curve.dimensions='3D';curve.bevel_depth=r;curve.bevel_resolution=4;curve.use_fill_caps=True
    line=curve.splines.new('BEZIER');line.bezier_points.add(len(points)-1)
    for p,v in zip(line.bezier_points,points):p.co=v;p.handle_left_type=p.handle_right_type='AUTO'
    o=O.new(name,curve);s.collection.objects.link(o);o.parent=parent;curve.materials.append(mat(col))
    return o
def pivot(name):
    o=O.new(name,None);s.collection.objects.link(o);return o
cream='fff4db';brass='c99957';cloth='fbecd3';teal='4b9691';yellow='ffb529';foam='e5f9ff'
box('Grout',(0,2.15,1.75),(8,.2,4.5),'e8ebde')
for ix in range(-6,7):
    for j in range(7):
        box('Jade tile',(ix*.56,1.99,j*.485),(.551,.108,.478),['94c7bf','97c9c3','9bccc5','91c5bd'][(ix*5+j*j)%4],.019)
# Narrow frosted window and oak shelf.
box('Window frame',(-2.88,1.81,2.33),(1.48,.18,1.81),cream,.08)
box('Glass',(-2.88,1.696,2.33),(1.25,.05,1.6),'d9f6ff')
box('Glazing bar',(-2.88,1.65,2.41),(1.35,.1,.065),cream,.02)
box('Window ledge',(-2.77,1.66,1.443),(1.79,.46,.106),cream,.035)
box('Vanity shelf',(2.12,1.672,1.826),(1.71,.492,.113),'d4a674')
for x,col in [(1.66,'ffad85'),(1.97,cream)]:
    cyl('Lotion',(x,1.617,2.071),.13,.38,col)
    cyl('Wood cap',(x,1.617,2.304),.084,.09,brass)
cyl('Planter',(2.538,1.609,2.046),.203,.324,'f9e7c6')
for j in range(7):
    leaf=egg('Leaf',(2.535+sin(j*2.4)*.159,1.598+.1*cos(j*2.4),2.367+.024*j),(.09,.065,.262),['429276','79b264','5caa88'][j%3])
    leaf.rotation_euler.y=sin(j*2.4)*1.08
for x in [-1.988,-1.302]:
    egg('Mount',(x,1.803,2.584),(.081,.181,.086),brass)
bar=cyl('Brass rail',(-1.643,1.609,2.584),.034,.77,brass);bar.rotation_euler.y=pi/2
box('Folded hand towel',(-1.646,1.579,2.238),(.49,.161,.793),'fff3de',.078)
box('Ribbon',(-1.646,1.489,1.988),(.464,.022,.046),teal,.01)
# Basin and toiletries in the foreground.
box('Oak vanity',(0,-1.54,.55),(7,1.05,.47),'e4bf93',.07)
box('Countertop',(0,-1.545,.788),(7,1.11,.093),cream,.039)
egg('Basin',(0,-1.588,.82),(1.408,.553,.197),'f8fcfa')
egg('Bowl well',(0,-1.539,.944),(1.201,.526,.096),'bfdee0')
pipe('Tap',[(0,-1.91,.862),(0,-1.91,1.211),(0,-1.847,1.299),(0,-1.49,1.305),(0,-1.403,1.219)],.074,brass)
cyl('Collar',(0,-1.901,.935),.104,.164,brass)
water=cyl('Water',(0,-1.4,1.104),.046,.245,'b8f0fc')
for x in [-.272,.272]:
    cyl('Handle',(x,-1.936,.984),.082,.178,brass)
    cyl('Top',(x,-1.936,1.083),.072,.031,cream)
cyl('Mug',(-1.88,-1.529,1.06),.234,.468,teal)
cyl('Mug well',(-1.88,-1.529,1.294),.195,.014,'36655e')
for x,d,col in [(-1.927,-.27,'ff9460'),(-1.782,.154,cream)]:
    b=box('Spare brush',(x,-1.544,1.48),(.057,.062,.636),col,.028)
    b.rotation_euler.y=d
    b=box('Bristles',(x+.304*sin(d),-1.548,1.789),(.112,.084,.167),'fcf5e4',.033)
    b.rotation_euler.y=d
box('Soap', (1.927,-1.426,1.165),(.449,.394,.674),'e99970',.116)
box('Label',(1.927,-1.633,1.18),(.299,.015,.26),cream,.022)
egg('Drop',(1.927,-1.648,1.193),(.064,.015,.077),teal)
cyl('Pump',(1.927,-1.426,1.56),.075,.163,brass)
box('Nozzle',(1.843,-1.426,1.663),(.304,.105,.077),cream,.036)
# Toothbrush, bubbles and flannel are separate animated meshes.
brush=pivot('Toothbrush')
box('Bamboo yellow',(-.352,0,0),(.989,.076,.08),yellow,.037,brush)
box('Grip',(-.518,-.035,0),(.368,.038,.042),cream,.014,brush)
box('Brush head',(0,0,.023),(.246,.098,.124),yellow,.044,brush)
for j in range(7):box('Tuft',(-.09+j*.03,.083,.041),(.026,.109,.071),cream,.01,brush)
clothrig=pivot('Drying towel')
box('Cotton towel',(0,0,0),(.422,.174,.717),cloth,.083,clothrig)
for j in range(4):egg('Terry fold',(-.165+.111*j,-.051,-.037),(.083,.056,.35-.011*(j%2)),cloth,clothrig)
for z in [-.23,-.276]:box('Mint stitching',(0,-.109,z),(.413,.016,.019),teal,.008,clothrig)
froth=pivot('Foam')
for j in range(14):
    rad=.055+.027*(.5+.5*cos(7*j))
    egg('Bubble',(.217*sin(j*2.42),-.024*cos(j*1.29),.063*cos(j*2.197)),(rad,rad*.876,rad),foam if j%3 else 'ffffff',froth)
def key(o,t,attrs=('location','rotation_euler','scale')):
    for k in attrs:o.keyframe_insert(k,frame=t+1)
def smooth(x):
    x=max(0.,min(1.,x));return x*x*(3.-2.*x)
h=O['Head']
for f,name in [(1,'Lift brush'),(5,'Brush'),(13,'Rinse'),(16,'Wipe')]:s.timeline_markers.new(name,frame=f)
for n in range(20):
    s.frame_set(n+1)
    brushing=smooth((n-2)/2.8)*(1-smooth((n-11)/3))
    wipe=smooth((n-13)/3)
    h.location=(.019*sin(2*n),-.049,1.915-.053*brushing+.037*wipe)
    h.rotation_euler=(-.012+.076*brushing,.028*cos(n*1.76)-.061*wipe,.038*sin(n))
    key(h,n)
    for group,on in [('Awake',n not in (4,11) and n<15),('Asleep',n in (4,11)),('Smile',n<15),('Morning stretch',n>=15)]:
        for o in O[group].children_recursive:
            o.hide_render=o.hide_viewport=not on;key(o,n,('hide_render','hide_viewport'))
    foampos=h.location+h.rotation_euler.to_matrix()@Vector((0,-1.022,-.316))
    froth.location=foampos
    froth.scale=(.31+.76*brushing+.4*wipe,)*3
    key(froth,n)
    brush.location=Vector((-.926,-1.128,1.835)).lerp(foampos+Vector((.126*sin(2.58*n),-.135,.038*cos(2.58*n))),brushing)
    brush.rotation_euler=(0,-1.257+.945*brushing+.084*sin(2.58*n),0)
    key(brush,n)
    clothrig.location=Vector((.93,-.841,1.309)).lerp(Vector((.583+.124*sin(n*1.76),-1.128,1.674+.128*cos(1.81*n))),wipe)
    clothrig.rotation_euler=(.062,-.092+.358*wipe+.06*sin(n),0)
    key(clothrig,n)
    water.scale.z=.022+.958*smooth((n-10)/3);key(water,n)
    l=brush.location+brush.rotation_euler.to_matrix()@Vector((-.616,-.035,0))
    right=clothrig.location+Vector((.081,-.162,-.047))
    for i,target in [(-1,l),(1,right)]:
        a=O['Sleeve '+str(i)]
        a.location=(i*.413,-.203,.991)
        d=target-O['Panda'].location-a.location
        a.rotation_euler=Vector((0,0,-1)).rotation_difference(d.normalized()).to_euler()
        a.scale=(1.11,1.11,1)
        key(a,n)
        for ob in a.children:
            if ob.name.startswith('Short sleeve'):
                ob.location.z=(.162-d.length)*.5;ob.scale.z=(d.length+.094)/.48
            elif ob.name.startswith('Paw'):
                ob.location.z=-d.length;ob.scale=(1.,1.,.939)
            elif ob.name.startswith('Cuff'):ob.location.z=.144-d.length+(.021 if 'seam' in ob.name else 0)
            else:ob.location.z=-d.length*.46
            key(ob,n)
s.frame_set(7)
s.render.filepath='//local/full/frames/clips/wash'
if args[0]=='save':
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(P/'wash.blend'),compress=True)
for n in map(int,args[1:]):
    s.frame_set(n+1)
    s.render.filepath=str(D/'frames/clips'/('wash%02d.jpg'%n))
    bpy.ops.render.render(write_still=True)
