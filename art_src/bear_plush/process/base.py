from pathlib import Path
exec((Path(__file__).with_name('common.py')).read_text())
assert len(s.objects)==261 and len(O['Fleece'].data.polygons)==33729
s.frame_set(2)
for o in s.objects:
    if o.animation_data:o.animation_data_clear()
# Keep the source pose and satchel. Align the head and body to the stage.
O['Panda'].rotation_euler.z=0
O['Head'].rotation_euler.z=0
s.timeline_markers.clear()
s.frame_start=s.frame_end=1
s.frame_set(1)
for a in list(bpy.data.actions):
    if a.users==0:bpy.data.actions.remove(a)
for t in list(bpy.data.texts):bpy.data.texts.remove(t)
s.name='Plush | Static'
rig=bpy.data.collections.new('Studio • Locked')
s.collection.children.link(rig)
for ob in list(s.collection.objects):
    if ob.type in ('CAMERA','LIGHT'):
        rig.objects.link(ob)
        s.collection.objects.unlink(ob)
for idx in range(2):
    c=O['Camera']
    if idx:
        c=c.copy()
        c.data=c.data.copy()
        c.name='Camera • L45'
        rig.objects.link(c)
    th=radians(idx*45)
    el=radians(8)
    target=Vector((0,0,1.424))
    c.location=target+9*Vector((cos(el)*sin(th),-cos(el)*cos(th),sin(el)))
    c.rotation_euler=(target-c.location).to_track_quat('-Z','Y').to_euler()
    c.data.ortho_scale=3.39
    c.data.name=('01 • Front','02 • Left 45°')[idx]
    c.data.passepartout_alpha=1
for name,loc,energy,size,col in [
    ('Daylight',(-3.6,-4.5,6.4),580,4.4,(1,.94,.865)),
    ('Skylight',(1.4,2.6,5.4),615,3.2,(1,.9,.79)),
    ('Bounce',(4.1,-3.1,3.3),205,4.0,(.855,.92,1)),
    ('Reflected floor',(-.5,-3.6,-1.8),39,3.4,(1,.83,.69))]:
    l=O[name]
    l.location=loc;l.data.energy=energy;l.data.size=size;l.data.color=col
    l.rotation_euler=(Vector((0,0,1.52))-l.location).to_track_quat('-Z','Y').to_euler()
s.world.node_tree.nodes['Background'].inputs[0].default_value=(.81,.84,.91,1)
s.world.node_tree.nodes['Background'].inputs[1].default_value=.365
s.render.resolution_x=s.render.resolution_y=1024
s.render.resolution_percentage=100
s.cycles.samples=24
s.cycles.adaptive_threshold=.025
s.cycles.adaptive_min_samples=4
s.cycles.seed=229
s.cycles.max_bounces=4
s.cycles.diffuse_bounces=2
s.render.film_transparent=False
s.render.image_settings.color_mode='RGB'
s.view_settings.exposure=-.30
# A matte grey cyclorama. Camera rays see constant warm grey with contact occlusion.
me=bpy.data.meshes.new('Seamless card')
me.from_pydata([(-100,-100,0),(100,-100,0),(100,100,0),(-100,100,0)],[],[(0,1,2,3)])
card=O.new('Warm grey • contact',me)
rig.objects.link(card)
m=M.new('Studio • stone');m.use_nodes=True
me.materials.append(m)
m.diffuse_color=(.49,.452,.417,1)
nt=m.node_tree;nt.nodes.clear();link=nt.links.new
ao=node(nt,'AmbientOcclusion',-620,-100);ao.samples=8
ao.inputs['Distance'].default_value=.59
mix=node(nt,'MixRGB',-400,-100)
mix.inputs[1].default_value=(.115,.088,.07,1)
mix.inputs[2].default_value=(.535,.487,.443,1)
link(ao.outputs['AO'],mix.inputs[0])
em=node(nt,'Emission',-180,-100);link(mix.outputs[0],em.inputs[0])
lp=node(nt,'LightPath',-400,470)
diff=node(nt,'BsdfDiffuse',-180,100);diff.inputs[0].default_value=(.45,.412,.385,1)
ms=node(nt,'MixShader',55,100)
link(lp.outputs[0],ms.inputs[0]);link(diff.outputs[0],ms.inputs[1]);link(em.outputs[0],ms.inputs[2])
link(ms.outputs[0],node(nt,'OutputMaterial',300,100).inputs[0])
for a in bpy.context.screen.areas:
    if a.type=='VIEW_3D':
        view=a.spaces.active;view.region_3d.view_camera_zoom=6
        view.shading.show_cavity=False
        view.overlay.show_overlays=False
        view.region_3d.view_perspective='CAMERA'
bpy.context.view_layer.update()
save('work/00_locked.blend')
render('00_base',24)
