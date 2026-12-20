"""Blender 4.5 -b -t 2 -P art_src/table_bite.py. Seated spoon action.
Shares the head, body, clothing anchors and camera of the bread clip.
The plate is rendered independently so the same reach works for all dishes.
"""
from pathlib import Path
from mathutils import Vector
import bpy
base=Path(__file__).resolve().parent
dest=base.parent/'assets'/'diner'
dest.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=str(base/'food_motion.blend'),load_ui=False)
s=bpy.context.scene
s.frame_set(45)
s.render.use_persistent_data=True
s.cycles.samples=6
s.render.threads_mode='FIXED'
s.render.threads=2
o=bpy.data.objects
root=o['Panda']
head=o['Head']
for child in [*o['Milk bread'].children_recursive,*[obj for obj in s.objects if obj.name.startswith('Crumb')]]:
    child.animation_data_clear()
    child.hide_render=True
arms=[]
for side in (-1,1):
    leg=o['Leg '+str(side)]
    leg.animation_data_clear()
    leg.rotation_euler=(-1.11,-side*.1,0)
    arm=o['Sleeve '+str(side)]
    arm.animation_data_clear()
    mitten=next(x for x in arm.children if x.name.startswith('Paw'))
    mitten.animation_data_clear()
    arms.append((arm,mitten,side))
def ellipsoid(size,color):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12)
    x=bpy.context.object
    x.parent=root
    x.scale=size
    m=bpy.data.materials.new('Spoon')
    m.diffuse_color=tuple((n/255)**2.2 for n in bytes.fromhex(color))+(1.,)
    x.data.materials.append(m)
    for f in x.data.polygons:f.use_smooth=True
    return x
spoon=ellipsoid((.104,.154,.046),'a2bed0')
bite=ellipsoid((.091,.091,.067),'ffa840')
shaft=ellipsoid((.029,.029,.29),'5a7e83')
def smooth(t):
    x=max(0,min(1,t));return x*x*(3-2*x)
for t in range(20):
    s.frame_set(45+t)
    k=smooth((t-1)/6)*(1-smooth((t-10)/7))
    lip=head.location+head.rotation_euler.to_matrix()@Vector((0,-.92,-.212))
    tip=Vector((-.212,-1.19,.92)).lerp(lip+Vector((0,-.04,-.056)),k)
    grip=tip+Vector((.43,.194,.077-.23*k))
    spoon.location=tip
    spoon.rotation_euler=(.1,.13*k,-.72)
    bite.location=tip+Vector((0,0,.062))
    bite.hide_render=t>=8
    shaft.location=tip.lerp(grip,.58)
    shaft.rotation_euler=(grip-tip).to_track_quat('Z','Y').to_euler()
    for arm,mitten,side in arms:
        arm.location=(side*.39,-.14-.11*k,.93+.13*k)
        goal=grip if side>0 else Vector((-.443,-.42,.72))
        vec=goal-arm.location
        arm.rotation_euler=Vector((0,0,-1)).rotation_difference(vec.normalized()).to_euler()
        arm.scale=(1,1,vec.length/.382)
        mitten.scale=(1,1,1/arm.scale.z**.78)
    s.render.filepath=str(dest/('bite_%02d.png'%t))
    bpy.ops.render.render(write_still=True)
