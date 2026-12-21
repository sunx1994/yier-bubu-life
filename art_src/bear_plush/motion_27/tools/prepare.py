"""Extract evaluated source channels without running the original asset generator."""
import bpy,json
from pathlib import Path
BASE=Path(__file__).resolve().parents[1]
s=bpy.context.scene
assert s.frame_end==27
actors=['Panda','Head','Satchel','Leg -1','Leg 1','Sleeve -1','Sleeve 1']
groups=['Awake','Asleep','Smile','Dreaming','Morning stretch','Slurp','Noodles','Coffee','Satchel']
parts=['Asleep','Dreaming','Morning stretch','Slurp','Noodles','Coffee']
O=bpy.data.objects
data=dict(keys=[],parts={},camera=dict(loc=list(s.camera.location),rot=list(s.camera.rotation_euler),scale=s.camera.data.ortho_scale))
for part in parts:data['parts'][part]=[part]+[o.name for o in O[part].children_recursive]
for m in sorted(s.timeline_markers,key=lambda m:m.frame):
    s.frame_set(m.frame)
    channels={n:[list(O[n].location),list(O[n].rotation_euler),list(O[n].scale)] for n in actors}
    flags={n:not next(o for o in O[n].children if o.type in ('CURVE','MESH')).hide_render for n in groups}
    data['keys'].append(dict(frame=m.frame,name=m.name,channels=channels,flags=flags))
(BASE/'work/poses.json').write_text(json.dumps(data,indent=1))
print('poses from',bpy.data.filepath,'=',[(k['frame'],k['name']) for k in data['keys']])
