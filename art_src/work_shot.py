"""Rebuild the single workstation shot. Blender 4.5 -b -t 4 -P art_src/work_shot.py -- preview|render."""
import bpy, sys
from math import radians
from mathutils import Vector
from pathlib import Path
root = Path(__file__).resolve().parents[1]
mode = sys.argv[-1]
if mode not in ('preview','render'): raise ValueError('Specify -- preview or -- render')
bpy.ops.wm.open_mainfile(filepath=str(root/'art_src/office.blend'),load_ui=False,use_scripts=False)
s=bpy.context.scene
s.name="小熊 · 办公近景"
with bpy.data.libraries.load(str(root/'art_src/office_motion.blend'),link=False) as (src,dst):
    dst.objects=list(src.objects)
cast=bpy.data.collections.new("小熊 · 打字")
s.collection.children.link(cast)
panda=next(o for o in dst.objects if o.name=='Panda')
rig=bpy.data.objects.new('Seat anchor',None)
cast.objects.link(rig)
for ob in dst.objects:
    p=ob
    while p and p!=panda: p=p.parent
    if p: cast.objects.link(ob)
panda.parent=rig
rig.location=(4.52,2.51,.651)
rig.rotation_euler.z=radians(44)
rig.scale=(.795,)*3
# Keep the away eye visible while the head dips towards the keys.
head=next(o for o in cast.objects if o.name=='Head')
head.delta_rotation_euler.z=-.087
head.delta_rotation_euler.x=-.028
s.frame_start=1
s.frame_end=24
s.render.fps=12
s.frame_set(3)
for i,tag in [(1,'敲键'),(9,'眨眼'),(17,'抬头核对'),(23,'回到键盘')]: s.timeline_markers.new(tag,frame=i)
s.cycles.samples=4 if mode=='preview' else 6
s.cycles.use_denoising=True
s.cycles.max_bounces=3
s.render.resolution_x,s.render.resolution_y=1088,612
s.render.resolution_percentage=60 if mode=='preview' else 100
s.render.use_persistent_data=True
s.render.image_settings.file_format='JPEG'
s.render.image_settings.quality=95
s.render.image_settings.color_mode='RGB'
s.render.film_transparent=False
c=s.camera
c.data.type='PERSP'
c.data.lens=52
target=Vector((4.89,2.426,1.762))
d=Vector((.708,-.706,.163)).normalized()
c.location=target+d*6.66
c.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
c.data.dof.use_dof=True
c.data.dof.focus_distance=6.03
c.data.dof.aperture_fstop=1.8
n=s.world.node_tree
sky=n.nodes.new('ShaderNodeBackground')
sky.inputs[0].default_value=(.30,.65,1,1)
sky.inputs[1].default_value=1.7
mix=n.nodes.new('ShaderNodeMixShader')
ray=n.nodes.new('ShaderNodeLightPath')
bg=next(a for a in n.nodes if a.type=='BACKGROUND' and a!=sky)
n.links.new(ray.outputs['Is Camera Ray'],mix.inputs[0])
n.links.new(bg.outputs[0],mix.inputs[1])
n.links.new(sky.outputs[0],mix.inputs[2])
n.links.new(mix.outputs[0],next(a for a in n.nodes if a.type=='OUTPUT_WORLD').inputs[0])
desk=bpy.data.collections['Desk']
for ob in desk.objects:
    if 2.16<ob.location.y<3.0 and ob.location.z>1.078 and ob.location.x<5.704:
        ob.location.x+=.036
    if ob.location.y<.55: ob.hide_render=True; ob.hide_set(True)
    if ob.location.z>1.075 and ob.location.y<1.72 and ob.location.x<5.395:
        ob.location.y-=.27
        ob.location.x-=.116
for ob in bpy.data.collections['Staff chair'].objects:
    if ob.location.x<4.05: ob.scale.z=1.4
# The saved .blend opens on the camera, with material colours and no rig overlays.
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type!='VIEW_3D': continue
        v=area.spaces.active
        v.region_3d.view_perspective='CAMERA'
        v.region_3d.view_camera_zoom=12
        v.shading.type='SOLID'
        v.shading.color_type='MATERIAL'
        v.overlay.show_overlays=False
dest=root/'assets/shots'
dest.mkdir(exist_ok=True,parents=True)
s.render.filepath='//../assets/shots/work_'
if mode!='preview':
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src/work_shot.blend'),compress=True)
for i in ([3,20] if mode=='preview' else range(1,25)):
    s.frame_set(i)
    s.render.filepath=str((root/'docs'/('probe%d.jpg'%i)) if mode=='preview' else dest/('work_%04d.jpg'%i))
    bpy.ops.render.render(write_still=True)
