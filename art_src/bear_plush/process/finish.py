from pathlib import Path
exec(Path(__file__).with_name('common.py').read_text())
import numpy as np
rng=np.random.default_rng(639)
layer=bpy.data.collections['Pile • render | 短绒']
# Reuse only the previously tested mesh sampling and growth routines.
code=Path(__file__).with_name('groom.py').read_text()
exec(code[code.index('def normalize'):code.index("groom(O['Creamy cheeks']")])
cream=M['Nap • cream + peach']
flannel=M['Nap • ivory'].copy()
flannel.name='Flannel • brushed cotton'
flannel.diffuse_color=rgb('94c6e2')
dye=next(n for n in flannel.node_tree.nodes if n.type=='MIX_RGB')
dye.inputs[1].default_value=flannel.diffuse_color
ramp=flannel.node_tree.nodes['Yarn • dye'].color_ramp
ramp.elements[0].color=(.79,.80,.81,1);ramp.elements[1].color=(1.19,1.17,1.15,1)
for o in list(s.objects):
    if o.name=='Cotton top':groom(o,55000,.0058,.00098,flannel)
    if o.name.startswith('Trouser'):groom(o,15600,.0059,.00093,flannel)
    if o.name.startswith('Short sleeve'):groom(o,12400,.0059,.00091,flannel)
for name in ('Nap • truffle','Nap • cream + peach','Nap • ivory'):
    m=M[name];nt=m.node_tree;link=nt.links.new
    bs=next(n for n in nt.nodes if n.type=='BSDF_DIFFUSE')
    # Add a broad grazing sheen to the nap at the ear edge. No changes to studio lamps.
    if name=='Nap • truffle':
        sheen=node(nt,'BsdfSheen',275,120)
        sheen.inputs['Color'].default_value=rgb('5d433b')
        sheen.inputs['Roughness'].default_value=.68
        link(next(n for n in nt.nodes if n.type=='VECT_TRANSFORM').outputs[0],sheen.inputs['Normal'])
        mix=node(nt,'MixShader',550,348)
        mix.inputs[0].default_value=.18
        link(bs.outputs[0],mix.inputs[1]);link(sheen.outputs[0],mix.inputs[2])
        output=next(n for n in nt.nodes if n.type=='OUTPUT_MATERIAL')
        output.location.x=825
        link(mix.outputs[0],output.inputs[0])
    else:
        # Give the simulated under-fibre bounce a slight warm cast and bring up deep folds.
        em=next(n for n in nt.nodes if n.type=='EMISSION')
        mix=next(n for n in nt.nodes if n.type=='MIX_SHADER')
        mix.inputs[0].default_value=.187
        em.inputs[1].default_value=.80
for o in s.objects:
    if o.type=='CURVES' and o.parent.name.startswith('Chocolate ear'):
        d=o.data;coll=d.position_data
        P=np.empty((len(coll),3),dtype=np.float32)
        coll.foreach_get('vector',P.ravel())
        P=P.reshape((-1,3,3))
        P[:,1:]=P[:,:1]+(P[:,1:]-P[:,:1])*1.12
        coll.foreach_set('vector',P.ravel())
        d.update_tag()
# Round off the exposed ends of the embroidered smile with tiny thread returns.
for line in O['Smile'].children:
    if line.type!='CURVE':continue
    b=line.data.splines[0].bezier_points[-1]
    cap=O['Sparkle'].copy();cap.data=cap.data.copy()
    s.collection.objects.link(cap)
    cap.name='Smile • round return'
    cap.parent=O['Smile'];cap.location=b.co;cap.rotation_euler=(0,0,0)
    cap.scale=(.846,1.23,.84)
    cap.data.materials[0]=line.data.materials[0]
for obj in s.objects:
    if obj.name.startswith('Daisy') and obj.parent==O['Suit'] and abs(obj.location.x)>.355 and obj.location.z>.05:
        obj.scale*=.78
# Remove the disabled alternate poses and their props from this static file.
for name in ['Noodles','Coffee','Asleep','Dreaming','Morning stretch','Slurp']:
    ob=O[name]
    for child in list(ob.children_recursive)[::-1]:
        assert child.hide_render or child.type=='EMPTY'
        bpy.data.objects.remove(child,do_unlink=True)
    bpy.data.objects.remove(ob,do_unlink=True)
s.cycles.adaptive_threshold=.012
s.cycles.samples=48
s.cycles.adaptive_min_samples=10
bpy.context.view_layer.update()
save('work/09_detail.blend')
render('09_detail',24)
