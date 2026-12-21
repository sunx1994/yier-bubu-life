"""Render the Grok Game work cutaway at its native film size."""
import bpy,sys
from pathlib import Path
from mathutils import Vector
P=Path(__file__).resolve().parent
s=bpy.context.scene
assert bpy.data.filepath.endswith('plush_work.blend')
args=sys.argv[sys.argv.index('--')+1:]
c=s.camera
if args[0] in ['look','adjust']:
    d=Vector((.535,-.845,.347)).normalized()
    target=Vector((4.87,2.436,1.807))
    c.location=target+d*7.12
    c.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
    c.data.dof.focus_distance=6.53
    c.data.dof.aperture_fstop=2.3
    bpy.data.objects['Head'].delta_rotation_euler.z=-.374
    bpy.data.objects["Head"].delta_rotation_euler.x=-.134
    if args[0]=='adjust':
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(P/'plush_work.blend'),compress=True)
    else:
        s.render.resolution_percentage=77
        s.cycles.samples=5
s.render.use_persistent_data=True
for j in map(int,args[1:]):
    s.frame_set(j+1)
    s.render.filepath=str(P/'local'/('trial' if args[0]=='look' else 'shots')/('work_%04d.jpg'%(j+1)))
    bpy.ops.render.render(write_still=True)
