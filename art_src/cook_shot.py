"""First-person cooking shot. Twelve frames, bear paws at the stove.

Blender -b --python art_src/cook_shot.py
--preview renders frames 0 and 6 only.
The counter top is z = 0, so every prop sits on it.
"""
import bpy
import sys
from math import pi, sin
from pathlib import Path
from mathutils import Vector

preview = '--preview' in sys.argv
root = Path(__file__).resolve().parents[1]
out = root / 'assets' / 'life'
out.mkdir(parents=True, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 6 if preview else 8
scene.cycles.use_denoising = True
scene.cycles.max_bounces = 4
scene.render.resolution_x = 1280
scene.render.resolution_y = 720
scene.render.resolution_percentage = 100
scene.render.film_transparent = False
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGB'
scene.view_settings.view_transform = 'AgX'
scene.view_settings.look = 'AgX - Medium High Contrast'
scene.view_settings.exposure = -0.15
world = bpy.data.worlds.new('Kitchen')
world.use_nodes = True
background = next(node for node in world.node_tree.nodes if node.type == 'BACKGROUND')
background.inputs[0].default_value = (0.93, 0.88, 0.8, 1)
background.inputs[1].default_value = 0.08
scene.world = world

bpy.ops.object.camera_add(location=(0.0, -0.48, 0.28))
cam = scene.camera = bpy.context.object
cam.data.type = 'PERSP'
cam.data.lens = 36
cam.data.clip_start = 0.02
cam.data.clip_end = 20
aim = Vector((0.0, 0.2, 0.05))
cam.rotation_euler = (aim - cam.location).to_track_quat('-Z', 'Y').to_euler()

# A warm key from the window side, and a soft fill. Small lights so the pan casts a shadow.
for loc, power, size, color, target in [
    ((-0.55, -0.15, 0.72), 70, 0.42, (1.0, 0.9, 0.75), (0.0, 0.2, 0.02)),
    ((0.7, 0.15, 0.55), 22, 0.7, (0.86, 0.93, 1.0), (0.1, 0.2, 0.08)),
    ((0.0, -0.4, 0.9), 16, 0.5, (1.0, 0.95, 0.88), (0.0, 0.1, 0.0)),
]:
    bpy.ops.object.light_add(type='AREA', location=loc)
    lamp = bpy.context.object
    lamp.data.energy = power
    lamp.data.size = size
    lamp.data.color = color
    lamp.rotation_euler = (Vector(target) - lamp.location).to_track_quat('-Z', 'Y').to_euler()

props = {}


def material(rgb, rough=0.5, metal=0.0, coat=0.0):
    name = 'c_%s_%d_%d_%d' % (rgb, int(rough * 100), int(metal * 100), int(coat * 100))
    mat = bpy.data.materials.get(name)
    if mat is None:
        mat = bpy.data.materials.new(name)
        color = tuple((int(rgb[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)) + (1,)
        mat.diffuse_color = color
        mat.use_nodes = True
        bsdf = next(node for node in mat.node_tree.nodes if node.type == 'BSDF_PRINCIPLED')
        for socket, value in (
            ('Base Color', color),
            ('Roughness', rough),
            ('Metallic', metal),
            ('Coat Weight', coat),
        ):
            slot = bsdf.inputs.get(socket)
            if slot is not None:
                slot.default_value = value
    return mat


def tag(obj, key, rgb, radius, rough=0.5, soft=False, metal=0.0, coat=0.0):
    obj.data.materials.append(material(rgb, rough, metal, coat))
    for poly in obj.data.polygons:
        poly.use_smooth = True
    if radius > 0:
        bevel = obj.modifiers.new('Corners', 'BEVEL')
        bevel.width = radius
        bevel.segments = 3
        bevel.limit_method = 'ANGLE'
    if soft:
        sub = obj.modifiers.new('Soft', 'SUBSURF')
        sub.levels = 1
        sub.render_levels = 2
    props.setdefault(key, []).append(obj)
    return obj


def cube(key, loc, scale, rgb, radius=0.008, rough=0.5, soft=False, metal=0.0, coat=0.0):
    bpy.ops.mesh.primitive_cube_add(size=2, location=loc)
    obj = bpy.context.object
    obj.scale = scale
    bpy.ops.object.transform_apply(scale=True)
    return tag(obj, key, rgb, radius, rough, soft, metal, coat)


def ball(key, loc, scale, rgb, radius=0.0, rough=0.45, soft=False, metal=0.0, coat=0.0):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, radius=1, location=loc)
    obj = bpy.context.object
    obj.scale = scale
    bpy.ops.object.transform_apply(scale=True)
    return tag(obj, key, rgb, radius, rough, soft, metal, coat)


def can(key, loc, radius, depth, rgb, rot=(0, 0, 0), rough=0.4, soft=False, metal=0.0, coat=0.0):
    bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=radius, depth=depth, location=loc, rotation=rot)
    return tag(bpy.context.object, key, rgb, min(radius * 0.25, 0.012), rough, soft, metal, coat)


def torus(key, loc, major, minor, rgb, rot=(0, 0, 0), rough=0.35, metal=0.0):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, major_segments=48, minor_segments=16, location=loc, rotation=rot)
    return tag(bpy.context.object, key, rgb, 0, rough, False, metal, 0.0)


def mitten(px, py, paw_key, pad_key, cuff_key):
    """A bear paw on the counter, blue sleeve running back toward the camera."""
    ball(paw_key, (px, py, 0.03), (0.055, 0.042, 0.026), 'F7F3EC', 0, 0.72)
    for dx in (-0.034, 0.0, 0.034):
        ball(paw_key, (px + dx, py + 0.062, 0.028), (0.016, 0.034, 0.014), 'FFF9F4', 0, 0.68)
        ball(pad_key, (px + dx, py + 0.078, 0.04), (0.009, 0.012, 0.004), 'F0A49A', 0, 0.45)
    ball(pad_key, (px, py + 0.012, 0.052), (0.02, 0.014, 0.005), 'E89088', 0, 0.48)
    can(cuff_key, (px, py - 0.07, 0.042), 0.03, 0.1, '8EC8E4', rot=(pi / 2, 0, 0), rough=0.55)


# Cabinet, wood top (top face exactly at z = 0), teal tile wall.
cube('room', (0, 0.2, -0.16), (1.28, 0.5, 0.14), 'F4EFE6', 0.016, 0.58, True)
cube('room', (0, 0.2, -0.016), (1.36, 0.56, 0.016), 'E6A44A', 0.006, 0.42, True)
ball('room', (-0.28, -0.31, -0.15), (0.016, 0.012, 0.016), 'E2B15C', 0, 0.35, False, 0.4)
ball('room', (0.28, -0.31, -0.15), (0.016, 0.012, 0.016), 'E2B15C', 0, 0.35, False, 0.4)
cube('room', (0, -0.15, -0.36), (2.2, 1.4, 0.02), 'E4C99A', 0, 0.7)
cube('room', (0, 0.78, 0.46), (1.55, 0.015, 0.48), 'B7C8C2', 0, 0.85)
for col in range(-7, 8):
    for row in range(6):
        tint = '7EB8AE' if (col + row) % 2 == 0 else '93C9BE'
        cube('room', (col * 0.15, 0.762, 0.08 + row * 0.145), (0.068, 0.012, 0.064), tint, 0.003, 0.28, False, 0.0, 0.12)
# Window with blinds, and a towel on a rail.
cube('room', (-0.55, 0.74, 0.34), (0.22, 0.01, 0.16), 'EAF6F8', 0.004, 0.12, False, 0.0, 0.35)
for blind in range(4):
    cube('room', (-0.55, 0.73, 0.28 + blind * 0.04), (0.2, 0.008, 0.01), 'F6E4C4', 0.002, 0.5)
can('room', (0.48, 0.73, 0.36), 0.008, 0.22, 'E8D2AE', rot=(0, pi / 2, 0), rough=0.45)
cube('room', (0.52, 0.72, 0.26), (0.045, 0.008, 0.09), 'F7F2E8', 0.003, 0.62)
cube('room', (0.54, 0.71, 0.25), (0.016, 0.006, 0.028), 'E08A45', 0.001, 0.5)

# Pan, sitting on a dark burner.
can('room', (0.02, 0.24, 0.004), 0.2, 0.008, '3E474A', rough=0.4, metal=0.3)
torus('pan', (0.02, 0.24, 0.028), 0.165, 0.02, '6A736F', rough=0.32, metal=0.75)
can('pan', (0.02, 0.24, 0.02), 0.145, 0.01, '242A2C', rough=0.4, metal=0.25)
cube('pan', (0.26, 0.24, 0.03), (0.08, 0.016, 0.01), '5C6562', 0.004, 0.35, False, 0.6)
ball('pan', (0.35, 0.24, 0.03), (0.018, 0.016, 0.012), '4E5654', 0, 0.3, False, 0.7)

# Cutting board, tomato, scallions, knife. All bottoms on z = 0 or on the board.
cube('set', (-0.32, 0.12, 0.01), (0.13, 0.1, 0.01), 'D4894E', 0.005, 0.48)
ball('set', (-0.36, 0.14, 0.048), (0.036, 0.036, 0.032), 'E23B32', 0, 0.32, False, 0.0, 0.2)
can('set', (-0.36, 0.14, 0.08), 0.005, 0.018, '3E8A45', rot=(0.5, 0, 0), rough=0.5)
ball('set', (-0.28, 0.16, 0.038), (0.026, 0.026, 0.022), 'C0392B', 0, 0.34, False, 0.0, 0.15)
for i, ang in enumerate((0.3, 1.0, 1.7)):
    can('set', (-0.3, 0.05 + i * 0.03, 0.018), 0.007, 0.11, '6FBF62' if i != 1 else '8ED67A',
        rot=(pi / 2, 0.15, ang), rough=0.55)
cube('set', (-0.34, 0.06, 0.024), (0.01, 0.05, 0.003), 'D7DEE2', 0.001, 0.25, False, 0.85)
cube('set', (-0.34, 0.0, 0.026), (0.01, 0.022, 0.007), 'C9844A', 0.002, 0.5)
can('set', (0.34, 0.34, 0.065), 0.034, 0.13, 'F2C14A', rough=0.25, coat=0.3)
can('set', (0.34, 0.34, 0.09), 0.035, 0.022, 'E07A32', rough=0.4)
ball('set', (0.34, 0.34, 0.14), (0.018, 0.018, 0.014), 'C45132', 0, 0.35)
can('set', (0.42, 0.2, 0.07), 0.026, 0.14, '5A342C', rough=0.3, coat=0.15)
can('set', (0.42, 0.2, 0.145), 0.014, 0.025, '2A211C', rough=0.4)
ball('set', (-0.48, 0.4, 0.03), (0.04, 0.04, 0.028), 'C46A45', 0, 0.5)
ball('set', (-0.48, 0.4, 0.075), (0.055, 0.05, 0.04), '4E9A48', 0, 0.55)
ball('set', (-0.42, 0.36, 0.085), (0.035, 0.03, 0.028), '7CB86A', 0, 0.5)

# Egg in the paw's path, shells on the counter, food in the pan, bowl on the right.
ball('egg', (-0.18, -0.02, 0.055), (0.04, 0.038, 0.05), 'FBF6EC', 0, 0.32, False, 0.0, 0.1)
ball('shell_l', (-0.1, 0.1, 0.018), (0.026, 0.016, 0.016), 'FBF6EC', 0, 0.4)
ball('shell_r', (0.12, 0.08, 0.016), (0.024, 0.015, 0.014), 'F4EFE4', 0, 0.4)
for ox, oy, sx, sy in ((0.0, 0.0, 0.1, 0.075), (0.04, 0.02, 0.05, 0.04), (-0.035, 0.02, 0.045, 0.035)):
    ball('white', (0.02 + ox, 0.24 + oy, 0.032), (sx, sy, 0.01), 'FFF8F0', 0, 0.3)
ball('yolk', (0.02, 0.24, 0.045), (0.036, 0.036, 0.024), 'F6C31A', 0, 0.12, False, 0.0, 0.45)
for ox, oy, col, s in (
    (0.0, 0.0, 'F09A3A', 0.05), (0.045, 0.02, 'E8893A', 0.038),
    (-0.04, 0.025, 'F2B04A', 0.042), (0.02, -0.035, 'E07038', 0.036),
):
    ball('cooked', (0.02 + ox, 0.24 + oy, 0.042), (s, s * 0.8, 0.016), col, 0, 0.4)
ball('tomato_in', (0.06, 0.2, 0.05), (0.026, 0.02, 0.012), 'E23B32', 0, 0.35)
ball('tomato_in', (-0.04, 0.28, 0.048), (0.02, 0.016, 0.01), 'C0392B', 0, 0.35)
ball('greens_in', (-0.01, 0.29, 0.055), (0.04, 0.014, 0.007), '6FBF62', 0, 0.5)
ball('greens_in', (0.04, 0.27, 0.052), (0.028, 0.012, 0.006), '8ED67A', 0, 0.5)

ball('bowl', (0.46, 0.02, 0.018), (0.08, 0.08, 0.035), 'F7F4EE', 0, 0.4, False, 0.0, 0.15)
torus('bowl', (0.46, 0.02, 0.045), 0.072, 0.012, 'F3EEE6', rough=0.35)
ball('rice', (0.46, 0.02, 0.04), (0.05, 0.05, 0.016), 'FFF3E0', 0, 0.6)
ball('served', (0.46, 0.02, 0.055), (0.055, 0.05, 0.02), 'E8893A', 0, 0.4)
ball('served', (0.49, 0.03, 0.06), (0.025, 0.02, 0.012), 'F2B04A', 0, 0.4)
ball('served_green', (0.43, 0.04, 0.065), (0.016, 0.01, 0.006), '6FBF62', 0, 0.5)
ball('served_green', (0.48, 0.0, 0.064), (0.014, 0.01, 0.006), 'E23B32', 0, 0.35)

# Spatula whose handle ends in the right paw.
cube('spatula', (0.04, 0.2, 0.04), (0.05, 0.028, 0.004), 'EEF3F4', 0.002, 0.35)
handle = cube('spatula', (0.1, 0.06, 0.038), (0.01, 0.1, 0.007), 'C9844A', 0.002, 0.48)
handle.rotation_euler[2] = -0.4
mitten(0.15, -0.02, 'paw_r', 'pad_r', 'cuff_r')
mitten(-0.3, -0.02, 'paw_l', 'pad_l', 'cuff_l')
for spot in ((-0.01, 0.27, 0.07), (0.035, 0.25, 0.08), (0.01, 0.22, 0.075)):
    ball('steam', spot, (0.012, 0.008, 0.008), 'FFFDF8', 0, 0.85)


def hide_all_food():
    for key in ('egg', 'shell_l', 'shell_r', 'yolk', 'white', 'cooked', 'tomato_in', 'greens_in', 'rice', 'served', 'served_green', 'steam', 'bowl'):
        for obj in props[key]:
            obj.hide_render = True


def show(keys):
    for key in keys:
        for obj in props[key]:
            obj.hide_render = False


def move(key, delta):
    for obj in props[key]:
        obj.location = Vector(obj.location) + Vector(delta)


bases = {key: [obj.location.copy() for obj in objs] for key, objs in props.items()}


def reset():
    for key, objs in props.items():
        for obj, loc in zip(objs, bases[key]):
            obj.location = loc.copy()
            obj.hide_render = False
    hide_all_food()


def pose(frame):
    reset()
    stir = sin(frame * 0.9) * 0.03
    if frame < 3:
        shift = Vector((-0.22 + frame * 0.07, 0.02, 0.015))
        show(['egg'])
        move('egg', shift * 0.15)
    elif frame < 5:
        shift = Vector((-0.04, 0.04, 0.01))
        show(['shell_l', 'shell_r', 'yolk', 'white'])
    elif frame < 9:
        shift = Vector((stir, 0.03, 0.0))
        show(['cooked', 'tomato_in', 'greens_in', 'steam'])
        move('steam', Vector((0.0, 0.0, 0.015 * (frame - 4))))
    else:
        shift = Vector((0.06, -0.16, 0.0))
        show(['served', 'served_green', 'bowl', 'rice'])
        # Slide the bowl from the right counter to just in front of the pan.
        bring = Vector((-0.38, -0.12, 0.0)) if frame >= 10 else Vector((-0.28, -0.04, 0.0))
        for obj in props['served'] + props['served_green'] + props['bowl'] + props['rice']:
            obj.location += bring
    for key in ('spatula', 'paw_r', 'pad_r', 'cuff_r'):
        move(key, shift)
    sway = Vector((0.0, 0.012 * sin(frame), 0.0))
    move('paw_l', sway)
    move('pad_l', sway)
    move('cuff_l', sway)


frames = [0, 6] if preview else range(12)
for frame in frames:
    pose(frame)
    scene.render.filepath = str(out / ('cook_%02d.png' % frame))
    bpy.ops.render.render(write_still=True)
    print('rendered', frame)

if not preview:
    bpy.ops.wm.save_as_mainfile(filepath=str(root / 'art_src' / 'cook_shot.blend'), compress=True)
print('cook shot done')
