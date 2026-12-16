"""Reverse-angle office camera and foreground mattes for Godot.
Run from the project root with Blender -b -t 3 -P art_src/closeup.py [-- preview].
"""
import bpy, sys, math
from mathutils import Vector
from pathlib import Path
from bpy_extras.object_utils import world_to_camera_view
root = Path(__file__).resolve().parents[1]
preview = 'preview' in sys.argv
bpy.ops.wm.open_mainfile(filepath=str(root/'art_src/office.blend'))
s = bpy.context.scene
s.cycles.samples = 3 if preview else 14
s.render.resolution_x, s.render.resolution_y = 1536,864
s.render.resolution_percentage = 50 if preview else 100
s.render.use_persistent_data=True
s.render.image_settings.color_mode='RGBA'
c = s.camera
c.data.type = 'PERSP'
c.data.lens=51
target = Vector((4.77,2.49,1.63))
d = Vector((.68,-.74,.164)).normalized()
c.location = target + d * 6.65
c.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
# Sunlit top of the open dollhouse.
n=s.world.node_tree
sky=n.nodes.new('ShaderNodeBackground')
sky.inputs[0].default_value=(.38,.72,1,1)
sky.inputs[1].default_value=1.4
mix=n.nodes.new('ShaderNodeMixShader')
ray=n.nodes.new('ShaderNodeLightPath')
n.links.new(ray.outputs['Is Camera Ray'],mix.inputs[0])
n.links.new(n.nodes['Background'].outputs[0],mix.inputs[1])
n.links.new(sky.outputs[0],mix.inputs[2])
n.links.new(mix.outputs[0],n.nodes['World Output'].inputs[0])
# Pull the side divider out of the line of sight of this camera.
desk=bpy.data.collections['Desk']
for ob in desk.objects:
    if ob.location.y<.55: ob.hide_render=True
    if ob.location.z>1.075 and ob.location.y<1.72 and ob.location.x<5.395:
        ob['meal'] = True
        ob.location.y -= .22
        ob.location.x -= .075
def point(p):
    ndc=world_to_camera_view(s,c,Vector(p))
    print('Coords',p, round(ndc.x*1280),round((1-ndc.y)*720))
bpy.context.view_layer.update()
for p in [(4.365,2.353,1.75),(5.32,2.55,1.15),(5.123,1.276,1.37),(4.72,1.2,1.07),(4.72,3.50,1.07),(5.54,2.28,1.13)]:
    point(p)
def render(name):
    s.render.filepath=str(Path('/tmp')/(name+'.png') if preview else root/'assets'/(name+'.png'))
    bpy.ops.render.render(write_still=True)
for ob in desk.objects:
    if ob.get('meal'):ob.hide_render=True
render('close_office')
for ob in desk.objects:
    if ob.get('meal'):ob.hide_render=False
s.render.film_transparent=True
for ob in s.objects:
    if ob.type != 'MESH':continue
    x,y,z=ob.location
    # Only the laptop lid, pencils, mouse and crockery cover the reaching paws.
    ob.visible_camera=(ob.name in desk.objects and z>1.075 and
                      (x>5.48 or y<2.12 or y>3.04) and not ob.get('meal'))
render('close_props')
for ob in s.objects:
    if ob.type=='MESH': ob.visible_camera = bool(ob.get('meal'))
render('close_bowl')
