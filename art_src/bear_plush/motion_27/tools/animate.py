"""Retarget the actual 27 poses of bear.blend onto the approved plush model."""
from pathlib import Path
exec(Path(__file__).with_name('runtime.py').read_text())
assert Path(bpy.data.filepath).name=='bear_plush_static.blend'
root=O['Panda'];neck=O['Head'];pack=O['Satchel']
legs=[O[f'Leg {i}'] for i in (-1,1)]
arms=[O[f'Sleeve {i}'] for i in (-1,1)]
pivots=[root,neck,pack,*legs,*arms]
rest={o.name:[o.location.copy(),o.rotation_euler.copy(),o.scale.copy()] for o in pivots}
names=sum(data['parts'].values(),[])
with bpy.data.libraries.load(str(P.parents[1]/'bear.blend'),link=False) as (src,dst):
    dst.objects=names[:]
old=dict(zip(names,dst.objects))
for name,o in old.items():
    o.animation_data_clear()
    o.hide_viewport=o.hide_render=False
    s.collection.objects.link(o)
for n in data['parts']:
    old[n].parent=root if n in ('Noodles','Coffee') else neck
# Keep one game camera and the approved soft boxes. No visible backdrop, ground or shadow.
for ob in [O['Warm grey • contact'],O['Camera • L45']]:bpy.data.objects.remove(ob,do_unlink=True)
cam=s.camera
cam.location=data['camera']['loc'];cam.rotation_euler=data['camera']['rot']
cam.data.ortho_scale=3.335
cam.data.name='Game 320 • Y300'
cam.data.passepartout_alpha=.85
s.name='Bear | 27 poses'
s.render.resolution_x=s.render.resolution_y=320
s.render.resolution_percentage=100;s.render.film_transparent=True
s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGBA'
s.render.image_settings.color_depth='8';s.render.image_settings.compression=30
s.render.filepath='//work/preview_'
s.render.fps=12;s.cycles.samples=48;s.cycles.adaptive_min_samples=12
s.cycles.use_animated_seed=False
s.cycles.adaptive_threshold=.016
s.render.use_persistent_data=True
s.frame_start=1;s.frame_end=len(keys)
s.timeline_markers.clear()
# Fit the original eye and mouth variants on the new cheek surface, in Head space.
mesh=O['Creamy cheeks'].data
tree=BVHTree.FromPolygons([v.co for v in mesh.vertices],[p.vertices[:] for p in mesh.polygons])
def skin(x,z):
    return tree.ray_cast((x,-2,z),(0,1,0))[0].y
ink=M['Embroidery • cocoa'];pink=M['Berry • velvet']
def embroidered(o,path,radius):
    sp=o.data.splines[0]
    assert len(path)==len(sp.bezier_points)
    o.data.materials[0]=ink;o.data.use_fill_caps=True;o.data.bevel_depth=radius
    for idx,(pt,(x,z)) in enumerate(zip(sp.bezier_points,path)):
        pt.co=(x,skin(x,z)-.009,z)
        pt.radius=.74 if idx in (0,len(path)-1) else 1
        pt.handle_left_type=pt.handle_right_type='AUTO'
def oval(o,z,w,h,t,offset,mat):
    o.data.materials[0]=mat;o.rotation_euler=(0,0,0)
    o.location=(0,skin(0,z),z)
    X,Y,Z=[max(v.co[i] for v in o.data.vertices) for i in range(3)]
    for v in o.data.vertices:
        x,y,d=v.co
        x=x/X*w;d=d/Z*h
        v.co=(x,skin(x,z+d)-o.location.y+y/Y*t-offset,d)
    o.data.update()
for suffix,i in (('',-1),('.001',1)):
    embroidered(old['Lashes'+suffix],[(i*.514+dx,-.262+4.1*dx*dx) for dx in (-.097,-.052,0,.052,.097)],.016)
    embroidered(old['Happy eye'+suffix],[(i*.514+dx,-.262-3.8*dx*dx+.035) for dx in (-.093,0,.093)],.0185)
    embroidered(old['Sleepy eye'+suffix],[(i*(.514+x),-.222+z) for x,z in [(.102,.079),(-.027,.024),(-.056,.001),(-.024,-.017),(.101,-.061)]],.021)
    embroidered(old['Smile.002' if i<0 else 'Smile.004'],[(i*x,z) for x,z in ((0,-.269),(.052,-.302),(.096,-.268))],.0147)
oval(old['Yawn'],-.351,.09,.113,.010,.005,ink)
oval(old['Tongue.001'],-.397,.061,.044,.006,.015,pink)
oval(old['Mouth.001'],-.305,.041,.049,.011,.006,ink)
# Bring the straw and noodles to the centre of the new pursed mouth after head tilt.
for n in ('eat','sip'):
    group=old['Noodles' if n=='eat' else 'Coffee']
    group.location.y-=.047 if n=='eat' else .092
    group.location.z-=.021 if n=='eat' else .017
    pos,angles,_=next(k for k in keys if k['name']==n)['channels']['Head']
    face=Vector(pos)+Euler(angles).to_matrix()@Vector((0,skin(0,-.305)-.022,-.316))
    local=face-group.location
    if n=='eat':
        for j,name in enumerate(['Loose noodles','Loose noodles.001']):
            sp=old[name].data.splines[0]
            sp.bezier_points[0].co=local+Vector((.011*(2*j-1),0,0))
            sp.bezier_points[1].co=(.024*(2*j-1),local.y-.055,local.z-.181)
            sp.bezier_points[2].co.y=local.y-.073
    else:
        sp=old['Paper straw'].data.splines[0]
        sp.bezier_points[-1].co=local
        sp.bezier_points[-2].co=(0,local.y-.02,local.z-.099)
        sp.bezier_points[1].co=(0,-.087,.33)
bpy.context.view_layer.update()
visible={n:list((old[n] if n in old else O[n]).children_recursive) for n in keys[0]['flags']}
heel=[x for l in legs for x in l.children if x.name.startswith('Sole')]
# A seated foot can relax at the ankle, instead of forcing the toes up to the desktop.
ankles=[]
for leg in legs:
    ankle=O.new('Ankle '+leg.name.split()[-1],None)
    s.collection.objects.link(ankle)
    ankle.parent=leg;ankle.location=(0,0,-.234)
    ankle.empty_display_size=.055
    for ob in list(leg.children):
        if ob.name.startswith(('Toe','Slipper','Sole')):
            ob.parent=ankle
            ob.location.z+=.234
    ankles.append(ankle)
import numpy as np
def samples(ob):
    v=np.empty((len(ob.data.vertices),3),dtype='f')
    ob.data.vertices.foreach_get('co',v.ravel());return v
outlines={o:samples(o) for o in [*heel,O['Creamy cheeks'],O['Chocolate ear'],O['Chocolate ear.001'],O['Paw'],O['Paw.001']]}
def extent(o):
    transform=cam.matrix_world.inverted()@o.matrix_world
    t=np.array(transform)
    q=outlines[o]@t[:2,:3].T+t[:2,3]
    xy=160+q*np.array([1,-1])*320/cam.data.ortho_scale
    return [round(float(v),3) for v in [*xy.min(axis=0),*xy.max(axis=0)]]
def touches():return max(extent(o)[3] for o in heel)
def key(o,field,frame):
    o.keyframe_insert(data_path=field,frame=frame)
log={}
for entry in keys:
    j,n,ch=entry['frame'],entry['name'],entry['channels']
    walking=n.startswith(('walk','down')) or (n.startswith('back') and n!='back')
    seated=n in ('type','sit')
    # Evaluate the pose before key insertion, using the approved proportions and pivot deltas.
    s.frame_set(j)
    for o in pivots:
        pos,rot,scale=ch[o.name]
        o.location=pos;o.rotation_euler=rot;o.scale=scale
    for i,a,l in zip([-1,1],arms,legs):
        aloc,arot,ascale=rest[a.name];lloc,lrot,lscale=rest[l.name]
        l.location.x=lloc.x;l.scale=lscale
        l.rotation_euler.y=lrot.y
        l.rotation_euler.z=lrot.z if not walking else i*.042
        if seated:l.rotation_euler.x=-1.10;l.rotation_euler.z=i*.199
        if n=='sleep':l.rotation_euler.z=i*.036
        a.scale.x=ascale.x;a.scale.y=ascale.y
        a.scale.z*=ascale.z
        if walking:
            a.location=aloc
            a.rotation_euler.x-=.048
            a.rotation_euler.y=arot.y
        elif n=='sleep':
            a.location.x=i*.672
            a.location.z=1.016
        elif n in ('eat','sip'):
            a.location.x=i*(.459 if n=='eat' else .447)
            a.location.y=-.21
            a.rotation_euler.z=-i*(.12 if n=='eat' else .39)
            a.rotation_euler.x=-1.492
            a.scale.z=1.53
        elif n=='yawn':
            a.location.x=aloc.x;a.location.z=.946
        elif seated:
            a.location.x=aloc.x
            a.location.z=.919
            a.location.y-=.039
        else:
            a.location=aloc;a.rotation_euler=arot
    for ankle in ankles:
        ankle.rotation_euler.x=.835 if seated else 0
        key(ankle,'rotation_euler',j)
    if walking:
        # World.gd also adds a four-pixel bob. Keep the contact foot planted through that cycle.
        root.location.z*=.53
        pack.location.z=.872+root.location.z*.41
    bpy.context.view_layer.update()
    adjust=(touches()-300.35)*cam.data.ortho_scale/(320*sin(cam.rotation_euler.x))
    if walking:
        for leg in legs:leg.location.z+=adjust
    elif seated:
        # Preserve seat contact. Put only the lower body through the anchor correction.
        for l in legs:l.location.z+=adjust
    else:root.location.z+=adjust
    bpy.context.view_layer.update()
    log[n]={ob.name:extent(ob) for ob in outlines}
    log[n]['correct_z']=round(adjust,5)
    for o in pivots:
        for field in ['location','rotation_euler','scale']:key(o,field,j)
    for name,flag in entry['flags'].items():
        for ob in visible[name]:
            ob.hide_render=ob.hide_viewport=not flag
            key(ob,'hide_render',j);key(ob,'hide_viewport',j)
    s.timeline_markers.new(n,frame=j)
for ob in s.objects:
    if ob.animation_data and ob.animation_data.action:
        for c in ob.animation_data.action.fcurves:
            for k in c.keyframe_points:k.interpolation='CONSTANT'
for t in list(bpy.data.texts):bpy.data.texts.remove(t)
for im in list(bpy.data.images):
    if im.packed_file:bpy.data.images.remove(im,do_unlink=True)
notes=bpy.data.texts.new('27 帧 · 短绒小熊')
notes.write('以原 27 个时间轴标记为准，选择一帧后按 F12。\n使用透明背景，正交相机固定，320 × 320。游戏锚点 (160, 300)。\n毛绒在编辑视口默认隐藏，正式渲染可见。动画为分帧姿态库，保留原分组和命名。\n\n'+'\n'.join(f'{i:02}    {n}' for i,n in enumerate(labels,1)))
for screen in bpy.data.screens:
    for a in screen.areas:
        if a.type=='VIEW_3D':a.spaces.active.region_3d.view_camera_zoom=8
        if a.type=='TEXT_EDITOR':a.spaces.active.text=notes
s.frame_set(2)
bpy.context.view_layer.update()
for o in s.objects:
    if o.type=='CURVES':o.hide_set(True)
bpy.data.orphans_purge(do_recursive=True)
(P/'work/extent.json').write_text(json.dumps(log,indent=1))
for n,d in log.items():print('POS',n,min(v[1] for k,v in d.items() if k.startswith(('Chocolate','Creamy'))),d['correct_z'],max(d['Sole'][3],d['Sole.001'][3]),flush=True)
bpy.ops.wm.save_as_mainfile(filepath=str(P/'bear_plush_27.blend'),compress=True,relative_remap=False)
if argv:export('work/test',argv,10)
