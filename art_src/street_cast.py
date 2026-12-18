"""Toy van, bus, and walking neighbours. Same camera family as taxi_views.py.

Blender -b --factory-startup -t 4 --python art_src/street_cast.py
Add --preview to render one check frame of each new model.
"""
import bpy
import sys
from math import pi, sin, cos, radians, tan
from pathlib import Path
from mathutils import Vector

preview = '--preview' in sys.argv
root = Path(__file__).resolve().parents[1]
town = root / 'assets' / 'town'
town.mkdir(parents=True, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 4 if preview else 8
scene.cycles.use_denoising = True
scene.cycles.max_bounces = 3
scene.render.resolution_percentage = 100
scene.render.film_transparent = True
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGBA'
scene.view_settings.view_transform = 'AgX'
scene.view_settings.look = 'AgX - Medium High Contrast'
scene.world = bpy.data.worlds.new('Soft skylight')
scene.world.color = (0.65, 0.73, 0.86)

bpy.ops.object.camera_add()
cam = scene.camera = bpy.context.object
cam.data.type = 'ORTHO'


def aim(obj, z):
    obj.rotation_euler = (Vector((0, 0, z)) - obj.location).to_track_quat('-Z', 'Y').to_euler()


for x, y, z, power in [(-4, -5, 7, 850), (3, 2, 5, 420)]:
    bpy.ops.object.light_add(type='AREA', location=(x, y, z))
    lamp = bpy.context.object
    lamp.data.energy = power
    lamp.data.shape = 'DISK'
    lamp.data.size = 5
    aim(lamp, 1.2)

parts = bpy.data.objects.new('Cast', None)
scene.collection.objects.link(parts)


def clear():
    for child in reversed(list(parts.children_recursive)):
        bpy.data.objects.remove(child, do_unlink=True)


def adopt(obj, parent):
    obj.parent = parent
    obj.matrix_parent_inverse = parent.matrix_world.inverted()


def material(rgb):
    if rgb not in bpy.data.materials:
        mat = bpy.data.materials.new(rgb)
        mat.diffuse_color = tuple((channel / 255) ** 2.2 for channel in bytes.fromhex(rgb)) + (1,)
    return bpy.data.materials[rgb]


def shade(obj, rgb, radius):
    obj.data.materials.append(material(rgb))
    bevel = obj.modifiers.new('Corners', 'BEVEL')
    bevel.width = radius
    bevel.segments = 5
    bevel.harden_normals = True
    obj.modifiers.new('Smooth faces', 'WEIGHTED_NORMAL')


def piece(x, y, z, width, length, height, rgb, radius, round_wheel=False):
    if round_wheel:
        bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=length, depth=width * 2,
                                            location=(x, y, z), rotation=(0, pi / 2, 0))
    else:
        bpy.ops.mesh.primitive_cube_add(size=2, location=(x, y, z))
        bpy.context.object.scale = (width, length, height)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj = bpy.context.object
    shade(obj, rgb, radius)
    obj.parent = parts


def wheels():
    for side in (-1, 1):
        for axle in (-0.855, 0.855):
            piece(0.58 * side, axle, 0.244, 0.142, 0.244, 0.244, '30282B', 0.045, True)
            piece(0.715 * side, axle, 0.244, 0.025, 0.14, 0.14, 'C6C3B9', 0.016, True)
            piece(0.736 * side, axle, 0.244, 0.011, 0.072, 0.072, '717580', 0.009, True)


def lamps_and_bumpers():
    for side in (-1, 1):
        piece(0.44 * side, -1.35, 0.47, 0.148, 0.043, 0.084, 'C52E22', 0.035)
        piece(0.44 * side, 1.35, 0.47, 0.148, 0.045, 0.092, 'FFFAE2', 0.035)
    piece(0, -1.39, 0.34, 0.55, 0.05, 0.05, '676169', 0.03)
    piece(0, 1.39, 0.34, 0.55, 0.05, 0.05, '676169', 0.03)


def build_van():
    clear()
    piece(0, -0.28, 0.78, 0.70, 1.02, 0.40, 'F4E2C4', 0.16)
    piece(0, 0.78, 0.66, 0.66, 0.50, 0.28, 'E7C49A', 0.15)
    piece(0, 0.86, 0.90, 0.52, 0.30, 0.12, '384C64', 0.07)
    piece(0.695, -0.22, 0.92, 0.012, 0.62, 0.13, '384C64', 0.03)
    piece(-0.695, -0.22, 0.92, 0.012, 0.62, 0.13, '384C64', 0.03)
    piece(0, -1.22, 1.12, 0.46, 0.04, 0.035, 'C96A4A', 0.02)
    wheels()
    lamps_and_bumpers()


def build_bus():
    clear()
    piece(0, 0, 0.78, 0.72, 1.40, 0.46, 'E4895C', 0.15)
    piece(0, 0.02, 1.28, 0.70, 1.32, 0.08, 'F6E7D4', 0.05)
    for side in (-1, 1):
        piece(0.745 * side, 0.02, 1.00, 0.018, 0.92, 0.13, '384C64', 0.025)
        for stop in (-0.55, -0.05, 0.45):
            piece(0.76 * side, stop, 1.00, 0.012, 0.025, 0.12, 'F6E7D4', 0.008)
    piece(0.70, 1.02, 0.62, 0.02, 0.16, 0.28, 'F8F1E4', 0.02)
    piece(-0.70, 1.02, 0.62, 0.02, 0.16, 0.28, 'F8F1E4', 0.02)
    piece(0, 1.05, 1.40, 0.42, 0.16, 0.045, 'F8F1E4', 0.02)
    wheels()
    lamps_and_bumpers()


def render_vehicle(name):
    parts.rotation_euler.z = radians(-90)
    cam.location = (0, -10, 0.569 + 10 * tan(radians(15)))
    aim(cam, 0.569)
    cam.data.ortho_scale = 3.06
    scene.render.resolution_x = 560
    scene.render.resolution_y = 280
    scene.render.filepath = str(town / (name + '.png'))
    bpy.ops.render.render(write_still=True)
    print('rendered', name)


def empty(name, parent, location):
    obj = bpy.data.objects.new(name, None)
    scene.collection.objects.link(obj)
    obj.parent = parent
    obj.location = location
    return obj


def ball(parent, location, scale, rgb, radius=0.02):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, radius=1, location=(0, 0, 0))
    obj = bpy.context.object
    obj.scale = scale
    bpy.ops.object.transform_apply(scale=True)
    shade(obj, rgb, radius)
    obj.parent = parent
    obj.location = location
    return obj


def limb(parent, z_center, length, radius, rgb):
    bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=radius, depth=length, location=(0, 0, 0))
    obj = bpy.context.object
    shade(obj, rgb, radius * 0.35)
    obj.parent = parent
    obj.location = (0, 0, z_center)
    return obj


def build_person(colors):
    clear()
    hip = empty('Hip', parts, (0, 0, 0.70))
    head = empty('Head', hip, (0, -0.02, 0.46))
    ball(head, (0, 0, 0), (0.30, 0.28, 0.30), colors['skin'], 0.04)
    ball(head, (0, 0.04, 0.18), colors['hair_scale'], colors['hair'], 0.03)
    if colors['bun']:
        ball(head, (0, 0.12, 0.24), (0.10, 0.10, 0.10), colors['hair'], 0.02)
    ball(head, (0, -0.29, -0.01), (0.028, 0.022, 0.022), 'E7B09A', 0.006)
    ball(head, (-0.09, -0.28, 0.05), (0.028, 0.02, 0.032), '3A2A28', 0.006)
    ball(head, (0.09, -0.28, 0.05), (0.028, 0.02, 0.032), '3A2A28', 0.006)
    ball(head, (-0.10, -0.26, -0.04), (0.04, 0.02, 0.025), 'F2B3A8', 0.006)
    ball(head, (0.10, -0.26, -0.04), (0.04, 0.02, 0.025), 'F2B3A8', 0.006)
    bpy.ops.mesh.primitive_cube_add(size=2, location=(0, 0, 0))
    torso = bpy.context.object
    torso.scale = (0.24, 0.16, 0.20)
    bpy.ops.object.transform_apply(scale=True)
    shade(torso, colors['shirt'], 0.08)
    torso.parent = hip
    torso.location = (0, 0, 0.22)
    legs = {}
    arms = {}
    for side, name in ((-1, 'L'), (1, 'R')):
        thigh = empty('Thigh' + name, hip, (0.09 * side, 0, 0.02))
        limb(thigh, -0.15, 0.28, 0.055, colors['pants'])
        shin = empty('Shin' + name, thigh, (0, 0, -0.28))
        limb(shin, -0.12, 0.24, 0.048, colors['pants'])
        ball(shin, (0, -0.05, -0.26), (0.06, 0.11, 0.045), colors['shoes'], 0.015)
        arm = empty('Arm' + name, hip, (0.24 * side, 0, 0.22))
        limb(arm, -0.12, 0.22, 0.04, colors['shirt'])
        hand = empty('Hand' + name, arm, (0, 0, -0.22))
        limb(hand, -0.08, 0.16, 0.035, colors['skin'])
        legs[name] = (thigh, shin)
        arms[name] = (arm, hand)
    return hip, legs, arms


PEOPLE = {
    0: {'hair': 'C47A4A', 'skin': 'F6D3BF', 'shirt': 'F0C36A', 'pants': '5C6E9A', 'shoes': '6B4636',
        'bun': True, 'hair_scale': (0.32, 0.30, 0.16)},
    1: {'hair': 'B7BDC2', 'skin': 'F3D0BE', 'shirt': '6EB8B0', 'pants': '4E5560', 'shoes': '5C4034',
        'bun': False, 'hair_scale': (0.33, 0.32, 0.18)},
    2: {'hair': 'C47A4A', 'skin': 'F6D3BF', 'shirt': 'E98B8B', 'pants': '5C6E9A', 'shoes': '6B4636',
        'bun': True, 'hair_scale': (0.32, 0.30, 0.16)},
}


def pose_person(hip, legs, arms, frame):
    swing = sin(frame / 8 * pi * 2)
    hip.location.z = 0.70 + 0.025 * abs(cos(frame / 8 * pi * 2))
    hip.rotation_euler.x = radians(-swing * 4)
    for name, sign in (('L', 1), ('R', -1)):
        step = swing * sign
        thigh, shin = legs[name]
        thigh.rotation_euler.x = radians(step * 46)
        shin.rotation_euler.x = radians(12 + max(0.0, -step) * 48)
        arm, hand = arms[name]
        arm.rotation_euler.x = radians(-step * 34)
        hand.rotation_euler.x = radians(8)
    bpy.context.view_layer.update()


def render_people(only=None):
    parts.rotation_euler = (0, 0, 0)
    cam.location = (2.15, -1.55, 1.02)
    aim(cam, 0.78)
    cam.data.ortho_scale = 1.85
    scene.render.resolution_x = 180
    scene.render.resolution_y = 180
    kinds = [0] if preview else [0, 1, 2]
    frames = [0, 2] if preview else range(8)
    if only is not None:
        kinds = only
    for kind in kinds:
        hip, legs, arms = build_person(PEOPLE[kind])
        for frame in frames:
            pose_person(hip, legs, arms, frame)
            scene.render.filepath = str(town / ('pal%d_%d.png' % (kind, frame)))
            bpy.ops.render.render(write_still=True)
            print('rendered', kind, frame)


if preview:
    build_van()
    render_vehicle('van_side')
    build_bus()
    render_vehicle('bus_side')
    render_people([0])
else:
    build_van()
    render_vehicle('van_side')
    build_bus()
    render_vehicle('bus_side')
    render_people()
print('street cast done')
