from pathlib import Path
exec((Path(__file__).with_name('common.py')).read_text())
for ob in s.objects:
    if ob.name.startswith('Fleece'):ob.hide_render=True
render('01_no_fleece',24)
# Neutral clay pass, preserve mesh relief and freeze anything unrelated
for ob in s.objects:
    if ob.name.startswith('Fleece'):ob.hide_viewport=True
mat=M.new('Maquette • clay')
mat.use_nodes=True
mat.diffuse_color=(.70,.625,.548,1)
bs=mat.node_tree.nodes.get('Principled BSDF')
bs.inputs[0].default_value=mat.diffuse_color;bs.inputs['Roughness'].default_value=.81;bs.inputs['Specular IOR Level'].default_value=.16
for o in O['Panda'].children_recursive:
    if not o.hide_render and o.type in ('MESH','CURVE'):
        o.material_slots[0].link='OBJECT'
        o.material_slots[0].material=mat
save('work/02_clay.blend')
render('02_clay',12)
