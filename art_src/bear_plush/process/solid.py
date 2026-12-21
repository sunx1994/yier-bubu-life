from pathlib import Path
exec((Path(__file__).with_name('common.py')).read_text())
s.render.engine='BLENDER_WORKBENCH'
s.display.shading.type='SOLID'
s.display.shading.color_type='MATERIAL'
s.display.shading.light='STUDIO'
s.display.shading.show_cavity=True
s.display.shading.cavity_type='WORLD'
s.display.render_aa='8'
s.camera=O['Camera']
for f in ('with','without'):
    for o in s.objects:
        if o.name.startswith('Fleece'):o.hide_render=(f=='without')
    s.render.filepath=str(DIR/'work'/('solid_'+f+'.png'))
    bpy.ops.render.render(write_still=True)
