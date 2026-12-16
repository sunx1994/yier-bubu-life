"""Home locomotion and the handheld game. Render with Blender 4.5 using -b -t 3 -P."""
from pathlib import Path
from math import sin, cos, pi
from mathutils import Vector
import bpy
root_dir=Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(root_dir/'art_src'/'bear.blend'))
s=bpy.context.scene
obj=bpy.data.objects
s.cycles.samples=6
s.cycles.max_bounces=2
s.render.fps=12
s.render.use_persistent_data=True
root,head=[obj[n] for n in ['Panda','Head']]
arms=[obj['Sleeve '+str(i)] for i in [-1,1]]
out=root_dir/'assets'/'motion'
for action in ['stride','play']:
    (out/action).mkdir(parents=True,exist_ok=True)
# A pocket game console behind which the bear curls both paws.
console=bpy.data.objects.new('Pocket console',None)
s.collection.objects.link(console)
console.parent=root
def part(name,xyz,size,color,r=.045):
    bpy.ops.mesh.primitive_cube_add(size=1)
    ob=bpy.context.object
    ob.name=name
    ob.parent=console
    ob.location=xyz
    ob.dimensions=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    mod=ob.modifiers.new('Corners','BEVEL')
    mod.width=r
    mod.segments=6
    ob.modifiers.new('Normals','WEIGHTED_NORMAL')
    ob.data.materials.append(bpy.data.materials[color])
    return ob
part('Console',(0,0,0),(.755,.098,.361),'Espresso',.045)
for side,mat in [(-1,'Chili flake'),(1,'Jade')]:
    part('Controller',(side*.394,0,0),(.177,.136,.368),mat,.057)
    part('Button',(side*.4,.01,.187),(.12,.07,.038),'Cocoa felt',.017)
for j in range(3):
    part('Speaker',(-.235+j*.035,-.048,.115),(.014,.008,.05),'Pajama piping',.004)
part('Mark',(0,-.049,0),(.138,.017,.078),'Cotton flowers',.009)
for j in [-1,1]: part('Mark',(j*.03,-.059,0),(.015,.008,.038),'Espresso',.003)
s.frame_set(1)
for ob in s.objects:
    if ob.type=='EMPTY':continue
    if ob in console.children:continue
    if ob.name.startswith('Fleece'): continue
def show(group,state,frame):
    for child in group.children_recursive:
        child.hide_render=not state
        child.hide_viewport=not state
        child.keyframe_insert('hide_render',frame=frame)
        child.keyframe_insert('hide_viewport',frame=frame)
def save_pose(ob,frame):
    for prop in ['location','rotation_euler','scale']: ob.keyframe_insert(prop,frame=frame)
# Keep the original stride and remove the street backpack.
for j in range(8):
    show(obj['Satchel'],False,6+j)
    show(console,False,6+j)
s.timeline_markers.clear()
s.timeline_markers.new('Indoor walk',frame=6)
s.timeline_markers.new('Pocket game',frame=14)
for i in range(28):
    f=14+i
    s.frame_set(1)
    for ob in [root,head,obj['Leg -1'],obj['Leg 1']]:save_pose(ob,f)
    show(console,True,f)
    show(obj['Satchel'],False,f)
    for expr in ['Dreaming','Morning stretch','Noodles','Coffee']:
        show(obj[expr],False,f)
    closed=i in (6,7,19,20,21)
    show(obj['Awake'],not closed,f)
    show(obj['Asleep'],closed,f)
    show(obj['Smile'],True,f)
    show(obj['Slurp'],False,f)
    steer=sin((i-1)*pi/6)
    cheer=max(0,sin((i-17)*pi/6)) if 17<=i<=23 else 0
    head.location=(.072*steer,-.04,1.905+.027*cos(i*.92)+.045*cheer)
    head.rotation_euler=(.154-.41*cheer+.058*cos(i*.9),.165*steer,.115*steer)
    save_pose(head,f)
    console.location=(.10*steer,-.752,.843+.048*sin(i*1.7)+.145*cheer)
    console.rotation_euler=(.22-.1*cheer,.29*steer,.11*steer)
    save_pose(console,f)
    for a,sign in zip(arms,[-1,1]):
        a.location=(sign*.421,-.139,.941)
        handle=console.location+console.rotation_euler.to_matrix() @ Vector((sign*.44,.106,.048*sin(i*1.8+sign)))
        reach=handle-a.location
        a.rotation_euler=Vector((0,0,-1)).rotation_difference(reach).to_euler()
        a.scale=(1,1,reach.length/.35)
        save_pose(a,f)
s.frame_start=6
s.frame_end=41
s.frame_set(20)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root_dir/'art_src'/'play_motion.blend'),compress=True)
for f in [18,34]+[j for j in range(6,42) if j not in (18,34)]:
    s.frame_set(f)
    s.render.filepath=str(out/('stride' if f<14 else 'play')/('%02d.png'%(f-6 if f<14 else f-14)))
    bpy.ops.render.render(write_still=True)
