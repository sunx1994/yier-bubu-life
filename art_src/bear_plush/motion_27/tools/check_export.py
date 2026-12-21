"""Reopen the animated file, check its 27 pose channels, render to the review folder only."""
from pathlib import Path
exec(Path(__file__).with_name('runtime.py').read_text())
assert Path(bpy.data.filepath).name=='bear_plush_27.blend'
assert s.frame_start==1 and s.frame_end==27 and s.render.fps==12
assert not bpy.data.libraries
assert len(s.timeline_markers)==27
assert s.render.film_transparent and s.render.resolution_x==s.render.resolution_y==320 and s.render.resolution_percentage==100
assert s.render.image_settings.color_mode=='RGBA' and s.render.image_settings.color_depth=='8'
assert s.render.filepath.startswith('//work/')
cam=s.camera;rig=cam.matrix_world.copy()
assert len([o for o in s.objects if o.type=='CAMERA'])==1
assert len([o for o in s.objects if o.type=='CURVES'])==13
soles=[o for o in s.objects if o.name.startswith('Sole')]
assert len(soles)==2
test={}
for k in keys:
    j=k['frame'];n=k['name']
    s.frame_set(j);bpy.context.view_layer.update()
    assert cam.matrix_world==rig and abs(cam.data.ortho_scale-3.335)<.00001 and cam.data.type=='ORTHO'
    for name,flag in k['flags'].items():
        assert all(o.hide_render!=flag for o in O[name].children_recursive),(n,name)
    low=[]
    for ob in soles:
        transform=cam.matrix_world.inverted()@ob.matrix_world
        low.append(round(160-min((transform@v.co).y for v in ob.data.vertices)*320/cam.data.ortho_scale,3))
    assert abs(max(low)-300.35)<.02,(n,low)
    test[n]={'sole_y':low,'anchor':[160,300],'ortho':round(cam.data.ortho_scale,4)}
(P/'work/verified.json').write_text(json.dumps(test,indent=2))
print('Pose, visibility, camera and sole checks passed:',len(test),flush=True)
# Verification only. Use render.py for explicit exports.
