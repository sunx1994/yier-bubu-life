from pathlib import Path
exec(Path(__file__).with_name('common.py').read_text())
from hashlib import sha256
import json
source=DIR.parent/'bear.blend'
original='8d66d9e8ad81e243fb74f09fb8a5d17d6b911bcdc5d36b7f05fbe5e8986ed609'
assert sha256(source.read_bytes()).hexdigest()==original
def p(v):
    return [round(q,5) for q in v]
def studio():
    s=bpy.context.scene
    c=s.render
    result=[c.engine,c.resolution_x,c.resolution_y,c.resolution_percentage,c.film_transparent,s.view_settings.view_transform,s.view_settings.look,s.view_settings.exposure]
    for o in sorted(s.objects,key=lambda ob:ob.name):
        if o.type=='LIGHT':
            result.append([o.name,p(o.matrix_world.translation),p(o.rotation_euler),o.data.type,o.data.shape,o.data.size,o.data.energy,p(o.data.color)])
        if o.type=='CAMERA':
            result.append([o.name,p(o.matrix_world.translation),p(o.rotation_euler),o.data.type,o.data.ortho_scale,o.data.shift_x,o.data.shift_y])
        if o.name in ('Panda','Head','Warm grey • contact'):
            result.append([o.name,p(o.matrix_world.translation),p(o.rotation_euler),p(o.scale)])
    bg=s.world.node_tree.nodes.get('Background')
    result+=[p(bg.inputs[0].default_value),bg.inputs[1].default_value]
    return result
lock=studio()
checks={}
for f in sorted((DIR/'work').glob('*.blend')):
    bpy.ops.wm.open_mainfile(filepath=str(f),load_ui=False)
    assert studio()==lock,(f,studio(),lock)
    checks[f.name]='match'
s0=DIR/'bear_plush_static.blend'
bpy.ops.wm.open_mainfile(filepath=str(s0))
s=bpy.context.scene
assert studio()==lock
assert not bpy.data.libraries and not bpy.data.actions
assert not any(ob.animation_data for ob in s.objects)
assert not any(ob.name.startswith('Fleece') for ob in s.objects)
assert not any(im.source=='FILE' and not im.packed_file for im in bpy.data.images)
assert s.frame_start==s.frame_end==s.frame_current==1
assert s.camera.name=='Camera' and s.render.filepath=='//renders/preview.png'
grooms={o.name:len(o.data.curves) for o in s.objects if o.type=='CURVES' and not o.hide_render}
assert len(grooms)==13
checks[s0.name]='match'
(DIR/'work'/'settings.json').write_text(json.dumps(dict(files=checks,source_sha256=original,rig=lock,pile=grooms),ensure_ascii=False,indent=2))
print('QA',len(checks),'matched',len(s.objects),'objects',sum(grooms.values()),'curves',flush=True)
