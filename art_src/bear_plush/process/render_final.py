from pathlib import Path
exec(Path(__file__).with_name('common.py').read_text())
assert s.camera==O['Camera'] and s.cycles.samples==48
assert len([im for im in bpy.data.images if im.packed_file])==2
assert all(ob.hide_get() and not ob.hide_render for ob in s.objects if ob.type=='CURVES')
print('Cameras:',s.camera.name,O['Camera • L45'].name,'packed:',[(im.name,tuple(im.size)) for im in bpy.data.images if im.packed_file],flush=True)
render('final',s.cycles.samples)
