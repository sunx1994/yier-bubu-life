import bpy,sys,os,json
from math import *
from mathutils import Vector,Euler,Matrix
from mathutils.bvhtree import BVHTree
from pathlib import Path
P=Path(__file__).resolve().parents[1]
s=bpy.context.scene
O=bpy.data.objects;M=bpy.data.materials
data=json.loads((P/'work/poses.json').read_text())
keys=data['keys']
labels=[k['name'] for k in keys]
assert len(labels)==27 and set(labels)=={f.stem for f in (P.parents[2]/'assets/bear').glob('*.png')}
argv=sys.argv[sys.argv.index('--')+1:]
bpy.context.preferences.filepaths.save_version=0
def export(folder,subset,samples):
    s.render.use_persistent_data=True
    s.cycles.samples=samples
    s.cycles.adaptive_min_samples=min(12,samples)
    s.cycles.adaptive_threshold=.016
    for n in subset:
        j=labels.index(n)+1
        s.frame_set(j)
        assert next(m.name for m in s.timeline_markers if m.frame==j)==n
        s.render.filepath=str(P/folder/(n+'.png'))
        print('EXPORT',n,flush=True)
        bpy.ops.render.render(write_still=True)
