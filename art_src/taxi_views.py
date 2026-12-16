"""Blender 4.5 -b -t 4 -P art_src/taxi_views.py
Two views of the yellow cab from props.py, with wheels and doors for the side camera.
"""
from pathlib import Path
from math import pi, radians, tan
import bpy
from mathutils import Vector

dest = Path(__file__).resolve().parents[1] / 'assets' / 'town'
dest.mkdir(exist_ok=True, parents=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
s = bpy.context.scene
s.render.engine = 'CYCLES'
s.cycles.samples = 12
s.cycles.use_denoising = True
s.cycles.max_bounces = 3
s.render.resolution_percentage = 100
s.render.film_transparent = True
s.render.image_settings.file_format = 'PNG'
s.render.image_settings.color_mode = 'RGBA'
s.view_settings.view_transform = 'AgX'
s.view_settings.look = 'AgX - Medium High Contrast'
s.world = bpy.data.worlds.new('Soft skylight')
s.world.color = (0.65, 0.73, 0.86)
bpy.ops.object.camera_add()
cam = s.camera = bpy.context.object
cam.data.type = 'ORTHO'

def aim(o, z):
    o.rotation_euler = (Vector((0, 0, z)) - o.location).to_track_quat('-Z', 'Y').to_euler()

for x, y, z, power in [(-4, -5, 7, 850), (3, 2, 5, 420)]:
    bpy.ops.object.light_add(type='AREA', location=(x, y, z))
    a = bpy.context.object
    a.data.energy = power
    a.data.shape = 'DISK'
    a.data.size = 5
    aim(a, 1.2)

parts = bpy.data.objects.new('Taxi', None)
s.collection.objects.link(parts)

def piece(x, y, z, width, length, height, rgb, radius, round_wheel=False):
    if round_wheel:
        bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=length, depth=width*2,
                                           location=(x,y,z), rotation=(0,pi/2,0))
    else:
        bpy.ops.mesh.primitive_cube_add(size=2, location=(x,y,z))
        bpy.context.object.scale = (width, length, height)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o = bpy.context.object
    if rgb not in bpy.data.materials:
        mat = bpy.data.materials.new(rgb)
        mat.diffuse_color = tuple((i / 255)**2.2 for i in bytes.fromhex(rgb)) + (1,)
    o.data.materials.append(bpy.data.materials[rgb])
    bevel = o.modifiers.new('Corners','BEVEL')
    bevel.width = radius
    bevel.segments = 6
    bevel.harden_normals = True
    o.modifiers.new('Smooth faces','WEIGHTED_NORMAL')
    o.parent = parts

# Face +Y. Lengthen the original rounded cab a little for the lower street camera.
piece(0,0,.47,.68,1.39,.29,'E8A537',.19)
piece(0,.04,.77,.588,.90,.325,'384C64',.235)
piece(0,.05,1.03,.482,.679,.087,'F5BA55',.082)
piece(0,.07,1.148,.167,.105,.061,'FFFAE2',.035)
for side in [-1, 1]:
    for axle in [-.855, .855]:
        piece(.58*side, axle,.244,.142,.244,.244,'30282B',.045,True)
        piece(.715*side,axle,.244,.025,.14,.14,'C6C3B9',.016,True)
        piece(.736*side,axle,.244,.011,.072,.072,'717580',.009,True)
    piece(.44*side,-1.35,.47,.148,.043,.084,'C52E22',.035)
    piece(.44*side,1.35,.47,.148,.045,.092,'FFFAE2',.035)
    piece(.68*side,.587,.8,.091,.08,.055,'E0AC52',.054)
    piece(.552*side,.03,.83,.045,.044,.19,'F0BA5D',.035)
    for y in [-.53,.19]:
        piece(.682*side,y,.574,.009,.067,.016,'FFF3DA',.008)
    piece(0,1.37*side,.29,.5,.063,.063,'676169',.046)
piece(0,-1.39,.45,.135,.02,.06,'FFF8E9',.014)
piece(0,1.39,.45,.198,.02,.06,'453F48',.014)

def render(name, yaw, pitch, z, scale, w, h):
    parts.rotation_euler.z = radians(yaw)
    cam.location = (0,-10,z + 10*tan(radians(pitch)))
    aim(cam, z)
    cam.data.ortho_scale = scale
    s.render.resolution_x, s.render.resolution_y = w, h
    path = dest / (name + '.png')
    s.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)
    import numpy as np
    rgba = bpy.data.images.load(str(path), check_existing=False)
    ys, xs = np.where(np.asarray(rgba.pixels[:]).reshape(h,w,4)[::-1,:,3] > .01)
    print('Bounds:', name, xs.min(), ys.min(), xs.max()+1, ys.max()+1)

render('cab_side', -90, 15, .569, 3.06, 560, 280)
render('cab_up', 0, 48, .50, 2.72, 280, 448)
