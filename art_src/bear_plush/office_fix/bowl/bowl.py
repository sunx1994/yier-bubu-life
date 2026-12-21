"""Generate two aligned desktop crops without the office noodle bowl.
Run from this directory: Blender -b ../../../office.blend --python-exit-code 1 -P bowl.py
"""
import bpy
from pathlib import Path
from bpy_extras.object_utils import world_to_camera_view
P=Path(__file__).resolve().parent
s=bpy.context.scene
r=s.render
assert Path(bpy.data.filepath).name == 'office.blend'
desk=bpy.data.collections['Desk']
assert (r.resolution_x, r.resolution_y, r.resolution_percentage)==(1440,810,100)
bowl=[]
for ob in desk.objects:
    x,y,z=ob.location
    if abs(x-5.123)<.24 and abs(y-1.276)<.26 and 1.080<z<1.740:
        bowl.append(ob)
print('Found',len(bowl),'noodle parts',flush=True)
for o in bowl:
    print(o.name,[round(q,4) for q in o.location],o.active_material.name)
assert len(bowl)==36
xy=[world_to_camera_view(s,s.camera,o.matrix_world@p.co) for o in bowl for p in o.data.vertices]
print('Bowl spans',min(t.x*1440 for t in xy),min((1-t.y)*810 for t in xy),max(t.x*1440 for t in xy),max((1-t.y)*810 for t in xy),flush=True)
for ob in bowl:ob.hide_render=True
x,y,w,h=648,414,144,144
r.use_border=True
r.use_crop_to_border=True
# Sub-pixel guard avoids floor truncation on normalized coordinates.
r.border_min_x=(x+.125)/1440
r.border_max_x=(x+w+.125)/1440
r.border_min_y=(810-y-h+.125)/810
r.border_max_y=(810-y+.125)/810
r.use_persistent_data=True
r.filepath=str(P/'office_lunch.png')
bpy.ops.render.render(write_still=True)
for ob in s.objects:
    if ob.type=='MESH' and ob.name not in desk.objects:
        ob.visible_camera=False
r.film_transparent=True
r.filepath=str(P/'desk_lunch.png')
bpy.ops.render.render(write_still=True)
