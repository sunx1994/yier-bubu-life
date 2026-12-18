"""Furniture, kitchen, friend and a rented-room pass for the existing bedroom camera.

Blender -b --python art_src/life_props.py
Does not overwrite bedroom.blend.
"""
import bpy
from pathlib import Path

root = Path(__file__).resolve().parents[1]
out = root / 'assets' / 'life'
out.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=str(root / 'art_src' / 'bedroom.blend'))
scene = bpy.context.scene
scene.cycles.samples = 6
scene.cycles.use_denoising = True
scene.render.film_transparent = True
scene.render.image_settings.color_mode = 'RGBA'

made = []


def hide_room(hidden):
    for obj in bpy.data.objects:
        if obj.type == 'MESH' and obj not in made:
            obj.hide_render = hidden


def material(rgb):
    name = 'life_' + rgb
    mat = bpy.data.materials.get(name)
    if mat is None:
        mat = bpy.data.materials.new(name)
        mat.diffuse_color = tuple((channel / 255) ** 2.2 for channel in bytes.fromhex(rgb)) + (1,)
    return mat


def finish(obj, rgb, radius):
    obj.data.materials.append(material(rgb))
    bevel = obj.modifiers.new('Corners', 'BEVEL')
    bevel.width = radius
    bevel.segments = 4
    bevel.harden_normals = True
    obj.modifiers.new('Smooth faces', 'WEIGHTED_NORMAL')
    made.append(obj)
    return obj


def cube(x, y, z, sx, sy, sz, rgb, radius):
    bpy.ops.mesh.primitive_cube_add(size=2, location=(x, y, z))
    obj = bpy.context.object
    obj.scale = (sx, sy, sz)
    bpy.ops.object.transform_apply(scale=True)
    return finish(obj, rgb, radius)


def ball(x, y, z, rx, ry, rz, rgb, radius=0.02):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1, segments=24, ring_count=12, location=(x, y, z))
    obj = bpy.context.object
    obj.scale = (rx, ry, rz)
    bpy.ops.object.transform_apply(scale=True)
    return finish(obj, rgb, radius)


def can(x, y, z, radius, depth, rgb):
    bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=radius, depth=depth, location=(x, y, z))
    return finish(bpy.context.object, rgb, radius * 0.25)


def show_only(prefix):
    for obj in made:
        obj.hide_render = not obj.name.startswith(prefix)


def render(name):
    scene.render.filepath = str(out / (name + '.png'))
    bpy.ops.render.render(write_still=True)
    print('rendered', name)


hide_room(True)

# Floor plant, by the window.
plant = []
plant.append(ball(5.35, 5.15, 0.16, 0.16, 0.16, 0.14, 'C46A45', 0.04))
for i, spot in enumerate(((-0.18, 0.05, 0.42), (0.16, -0.02, 0.46), (0.02, 0.16, 0.5),
                           (-0.05, -0.16, 0.4), (0.2, 0.12, 0.38))):
    plant.append(ball(5.35 + spot[0], 5.15 + spot[1], spot[2], 0.16, 0.12, 0.1,
                      '5E9A55' if i % 2 == 0 else '7CB86A', 0.03))
for obj in plant:
    obj.name = 'plant_' + obj.name

# Floor lamp near the coat rack.
lamp = []
lamp.append(cube(0.95, 2.05, 0.06, 0.18, 0.18, 0.04, '8A6244', 0.02))
lamp.append(can(0.95, 2.05, 0.55, 0.035, 0.9, 'E7D3B0'))
lamp.append(ball(0.95, 2.05, 1.05, 0.22, 0.22, 0.12, 'FFE3A4', 0.04))
for obj in lamp:
    obj.name = 'lamp_' + obj.name

# Sofa in the open foreground.
sofa = []
sofa.append(cube(1.25, 1.45, 0.28, 0.62, 0.28, 0.16, 'E7CDB4', 0.06))
sofa.append(cube(1.25, 1.68, 0.48, 0.62, 0.08, 0.2, 'C9896A', 0.05))
sofa.append(cube(0.72, 1.45, 0.4, 0.08, 0.26, 0.16, 'C9896A', 0.03))
sofa.append(cube(1.78, 1.45, 0.4, 0.08, 0.26, 0.16, 'C9896A', 0.03))
sofa.append(cube(1.05, 1.38, 0.48, 0.16, 0.16, 0.08, 'F4E6D4', 0.03))
sofa.append(cube(1.48, 1.38, 0.48, 0.16, 0.16, 0.08, 'F2D3C4', 0.03))
for obj in sofa:
    obj.name = 'sofa_' + obj.name

# Shelf against the back wall.
shelf = []
shelf.append(cube(5.55, 6.05, 0.55, 0.16, 0.34, 0.55, 'C4926A', 0.03))
shelf.append(cube(5.55, 6.05, 0.42, 0.18, 0.36, 0.025, 'E3C29A', 0.01))
shelf.append(cube(5.55, 6.05, 0.78, 0.18, 0.36, 0.025, 'E3C29A', 0.01))
for i, color in enumerate(('6E8CAE', 'D2785A', 'E6C36A', '7DAB8A')):
    shelf.append(cube(5.42, 5.82 + i * 0.14, 0.58, 0.05, 0.05, 0.14, color, 0.008))
shelf.append(ball(5.48, 6.2, 0.95, 0.08, 0.08, 0.07, 'C46A45', 0.02))
shelf.append(ball(5.48, 6.2, 1.08, 0.1, 0.08, 0.06, '5E9A55', 0.02))
for obj in shelf:
    obj.name = 'shelf_' + obj.name

# Kitchen cart for cooking.
kitchen = []
kitchen.append(cube(5.25, 1.55, 0.38, 0.34, 0.22, 0.32, 'F4EFE6', 0.04))
kitchen.append(cube(5.25, 1.55, 0.72, 0.36, 0.24, 0.025, '5E6A68', 0.01))
kitchen.append(can(5.25, 1.55, 0.86, 0.1, 0.08, 'C45A48'))
kitchen.append(cube(5.25, 1.42, 0.55, 0.08, 0.02, 0.08, 'E7D7C4', 0.01))
kitchen.append(ball(5.05, 1.62, 0.8, 0.08, 0.06, 0.03, 'F2E2C8', 0.01))
for obj in kitchen:
    obj.name = 'kitchen_' + obj.name

# A neighbour who can visit. Faces the camera (-Y).
friend = []
friend.append(ball(4.15, 2.15, 1.05, 0.22, 0.2, 0.22, 'F6D3BF', 0.03))
friend.append(ball(4.15, 2.22, 1.22, 0.23, 0.2, 0.12, 'C47A4A', 0.02))
friend.append(ball(4.15, 2.28, 1.28, 0.08, 0.08, 0.08, 'C47A4A', 0.015))
friend.append(ball(4.08, 1.96, 1.08, 0.025, 0.02, 0.03, '3A2A28', 0.005))
friend.append(ball(4.22, 1.96, 1.08, 0.025, 0.02, 0.03, '3A2A28', 0.005))
friend.append(cube(4.15, 2.15, 0.62, 0.16, 0.1, 0.18, 'E98B8B', 0.05))
friend.append(cube(4.06, 2.15, 0.28, 0.05, 0.05, 0.16, '5C6E9A', 0.02))
friend.append(cube(4.24, 2.15, 0.28, 0.05, 0.05, 0.16, '5C6E9A', 0.02))
friend.append(cube(3.96, 2.15, 0.58, 0.04, 0.04, 0.14, 'E98B8B', 0.015))
friend.append(cube(4.34, 2.15, 0.58, 0.04, 0.04, 0.14, 'E98B8B', 0.015))
for obj in friend:
    obj.name = 'friend_' + obj.name

for prefix in ('plant', 'lamp', 'sofa', 'shelf', 'kitchen', 'friend'):
    show_only(prefix)
    render(prefix)

# Rented apartment: same layout, warmer walls, original furniture only.
for obj in made:
    obj.hide_render = True
hide_room(False)
for name, rgb in (('Block.002', 'E4EFE6'), ('Block.003', 'F7F1E4')):
    wall = bpy.data.objects.get(name)
    if wall and wall.data.materials:
        wall.data.materials[0] = material(rgb)
scene.render.film_transparent = False
scene.render.image_settings.color_mode = 'RGB'
render('rental')
bpy.ops.wm.save_as_mainfile(filepath=str(root / 'art_src' / 'life_home.blend'), compress=True)
print('life props done')
