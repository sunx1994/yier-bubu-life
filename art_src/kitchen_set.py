"""Stylized kitchen for the in-game 3D view. Exports assets/kitchen/kitchen.glb.

Blender -b --python art_src/kitchen_set.py

Node names are the contract with scripts/kitchen_room.gd:
HingeFridge rotates the door. Cameras are CamOverview, CamFridge, CamInside,
CamPrep, CamStove, CamSink, CamSeason. Food and zones keep their names.
The counter top is z = 0.90. Blender is Z-up; glTF export converts to Y-up.
"""
import bpy
import math
from pathlib import Path
from mathutils import Vector

root = Path(__file__).resolve().parents[1]
out = root / 'assets' / 'kitchen'
out.mkdir(parents=True, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def image(name, w, h, fn):
    img = bpy.data.images.new(name, w, h, alpha=False)
    buf = [0.0] * (w * h * 4)
    for y in range(h):
        for x in range(w):
            r, g, b = fn(x, y)
            i = (y * w + x) * 4
            buf[i] = r
            buf[i + 1] = g
            buf[i + 2] = b
            buf[i + 3] = 1.0
    img.pixels.foreach_set(buf)
    img.pack()
    return img


def tile_px(x, y):
    cell = 20
    if x % cell < 2 or y % cell < 2:
        return (0.62, 0.58, 0.52)
    alt = ((x // cell) + (y // cell)) % 2
    v = 0.90 if alt == 0 else 0.84
    return (v * 0.96, v * 0.90, v * 0.80)


def wood_px(x, y):
    band = 0.55 + 0.07 * math.sin(y * 0.45) + 0.025 * math.sin(x * 0.15 + y * 0.08)
    return (band * 0.95, band * 0.62, band * 0.34)


def plaster_px(x, y):
    n = 0.93 + 0.015 * math.sin(x * 0.31) * math.cos(y * 0.27)
    return (n, n * 0.96, n * 0.90)


TILE = image('tile', 128, 128, tile_px)
WOOD = image('wood', 128, 128, wood_px)
PLASTER = image('plaster', 64, 64, plaster_px)


def material(name, rgba, rough, metal=0.0, tex=None, emission=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = next(node for node in mat.node_tree.nodes if node.type == 'BSDF_PRINCIPLED')
    color = (rgba[0], rgba[1], rgba[2], 1)
    bsdf.inputs['Base Color'].default_value = color
    bsdf.inputs['Roughness'].default_value = rough
    bsdf.inputs['Metallic'].default_value = metal
    if emission > 0 and 'Emission Color' in bsdf.inputs:
        bsdf.inputs['Emission Color'].default_value = color
        bsdf.inputs['Emission Strength'].default_value = emission
    if tex is not None:
        node = mat.node_tree.nodes.new('ShaderNodeTexImage')
        node.image = tex
        mat.node_tree.links.new(node.outputs['Color'], bsdf.inputs['Base Color'])
    return mat


MATS = {
    'plaster': material('Plaster', (0.93, 0.89, 0.82), 0.85, tex=PLASTER),
    'wood': material('Wood', (0.72, 0.48, 0.26), 0.48, tex=WOOD),
    'wood_dark': material('WoodDark', (0.45, 0.28, 0.16), 0.5, tex=WOOD),
    'tile': material('Tile', (0.86, 0.80, 0.70), 0.4, tex=TILE),
    'fridge': material('FridgeBody', (0.90, 0.91, 0.90), 0.32),
    'fridge_in': material('FridgeInside', (0.82, 0.86, 0.84), 0.55),
    'gasket': material('Rubber', (0.12, 0.13, 0.13), 0.88),
    'metal': material('Metal', (0.62, 0.64, 0.63), 0.28, 0.9),
    'pan': material('PanInner', (0.16, 0.17, 0.17), 0.42, 0.35),
    'ceramic': material('Ceramic', (0.95, 0.93, 0.88), 0.28),
    'egg': material('Egg', (0.96, 0.93, 0.84), 0.38),
    'yolk': material('Yolk', (0.95, 0.72, 0.12), 0.18),
    'tomato': material('Tomato', (0.78, 0.16, 0.12), 0.32),
    'leaf': material('Leaf', (0.32, 0.62, 0.28), 0.55),
    'milk': material('Milk', (0.95, 0.95, 0.93), 0.22),
    'label': material('Label', (0.22, 0.42, 0.72), 0.4),
    'meat': material('Meat', (0.62, 0.28, 0.26), 0.42),
    'tray': material('Tray', (0.82, 0.84, 0.84), 0.3, 0.15),
    'plastic': material('Plastic', (0.86, 0.55, 0.28), 0.35),
    'glow': material('FridgeGlow', (1.0, 0.94, 0.82), 0.4, emission=4.0),
    'glass': material('Glass', (0.75, 0.82, 0.80), 0.12, 0.0),
    'cloth': material('Cloth', (0.85, 0.78, 0.68), 0.8),
    'oil': material('Oil', (0.85, 0.62, 0.12), 0.25),
    'sauce': material('Sauce', (0.45, 0.16, 0.12), 0.3),
    'salt': material('Salt', (0.9, 0.9, 0.88), 0.35),
}


def assign(obj, key):
    obj.data.materials.append(MATS[key])
    return obj


def finish(obj, bevel=0.0):
    for poly in obj.data.polygons:
        poly.use_smooth = True
    if bevel > 0:
        mod = obj.modifiers.new('Round', 'BEVEL')
        mod.width = bevel
        mod.segments = 2
        mod.limit_method = 'ANGLE'
    return obj


def cube(name, loc, size, key, bevel=0.006, parent=None):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = size
    bpy.ops.object.transform_apply(scale=True)
    assign(obj, key)
    finish(obj, bevel)
    if parent is not None:
        keep(obj, parent)
    return obj


def ball(name, loc, size, key, parent=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=16, radius=1, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = size
    bpy.ops.object.transform_apply(scale=True)
    assign(obj, key)
    finish(obj, 0)
    if parent is not None:
        keep(obj, parent)
    return obj


def can(name, loc, radius, depth, key, rot=(0, 0, 0), parent=None):
    bpy.ops.mesh.primitive_cylinder_add(vertices=28, radius=radius, depth=depth, location=loc, rotation=rot)
    obj = bpy.context.object
    obj.name = name
    assign(obj, key)
    finish(obj, min(radius * 0.25, 0.008))
    if parent is not None:
        keep(obj, parent)
    return obj


def empty(name, loc):
    bpy.ops.object.empty_add(type='PLAIN_AXES', location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.empty_display_size = 0.08
    return obj


def keep(child, parent):
    world = child.matrix_world.copy()
    child.parent = parent
    child.matrix_world = world


def aim(name, loc, target, lens):
    bpy.ops.object.camera_add(location=loc)
    cam = bpy.context.object
    cam.name = name
    cam.data.lens = lens
    cam.data.clip_start = 0.04
    cam.data.clip_end = 40
    direction = Vector(target) - Vector(loc)
    cam.rotation_euler = direction.to_track_quat('-Z', 'Z').to_euler()
    return cam


# Room. Back wall is y = 0, the player stands toward +Y. Counter top is z = 0.90.
cube('Floor', (0.15, 1.55, -0.03), (4.8, 3.6, 0.06), 'wood_dark', 0.0)
cube('WallBack', (0.15, -0.05, 1.35), (4.8, 0.08, 2.7), 'plaster', 0.0)
cube('WallLeft', (-2.25, 1.55, 1.35), (0.08, 3.6, 2.7), 'plaster', 0.0)
cube('Ceiling', (0.15, 1.4, 2.68), (4.8, 3.3, 0.06), 'plaster', 0.0)
cube('Backsplash', (0.55, 0.045, 1.28), (2.7, 0.02, 0.7), 'tile', 0.0)
cube('Window', (1.45, -0.02, 1.85), (0.85, 0.02, 0.55), 'glass', 0.0)
for i in range(5):
    cube('Blind%d' % i, (1.45, 0.02, 1.64 + i * 0.09), (0.78, 0.015, 0.02), 'wood', 0.002)

# Base cabinets and the wood top.
cube('Cabinet', (0.55, 0.34, 0.42), (2.65, 0.62, 0.78), 'plaster', 0.01)
cube('Counter', (0.55, 0.34, 0.885), (2.72, 0.68, 0.04), 'wood', 0.004)
cube('Kick', (0.55, 0.48, 0.04), (2.6, 0.5, 0.08), 'wood_dark', 0.0)

# Fridge shell. Front face is y = 0.72. Hinge is the left front edge.
shell = empty('FridgeShell', (-1.58, 0.38, 0.9))
cube('FridgeBack', (-1.58, 0.08, 0.9), (0.74, 0.06, 1.76), 'fridge', 0.008, shell)
cube('FridgeLeft', (-1.93, 0.38, 0.9), (0.05, 0.64, 1.76), 'fridge', 0.006, shell)
cube('FridgeRight', (-1.23, 0.38, 0.9), (0.05, 0.64, 1.76), 'fridge', 0.006, shell)
cube('FridgeTop', (-1.58, 0.38, 1.76), (0.74, 0.64, 0.05), 'fridge', 0.006, shell)
cube('FridgeBottom', (-1.58, 0.38, 0.08), (0.74, 0.64, 0.12), 'fridge', 0.004, shell)
cube('FridgeInner', (-1.58, 0.14, 0.92), (0.60, 0.03, 1.48), 'fridge_in', 0.0, shell)
for z in (0.48, 0.92, 1.32):
    cube('Shelf', (-1.58, 0.34, z), (0.58, 0.42, 0.015), 'glass', 0.001, shell)
cube('FridgeGlowBar', (-1.58, 0.2, 1.58), (0.4, 0.06, 0.02), 'glow', 0.0, shell)

hinge = empty('HingeFridge', (-1.90, 0.72, 0.94))
cube('DoorPanel', (-1.56, 0.745, 0.94), (0.66, 0.04, 1.58), 'fridge', 0.008, hinge)
cube('DoorGasket', (-1.56, 0.722, 0.94), (0.60, 0.012, 1.48), 'gasket', 0.0, hinge)
can('DoorHandle', (-1.28, 0.79, 0.94), 0.014, 0.26, 'metal', parent=hinge)
can('DoorBin', (-1.48, 0.68, 0.55), 0.06, 0.08, 'plastic', rot=(math.pi / 2, 0, 0), parent=hinge)
can('DoorBottle', (-1.48, 0.66, 0.66), 0.025, 0.12, 'sauce', parent=hinge)

# A few foods, each with its own shape. Only the egg carton is taken in this pass.
egg = cube('ItemEgg', (-1.72, 0.32, 0.955), (0.16, 0.11, 0.045), 'plastic', 0.003, shell)
for i in range(6):
    ball('Egg%d' % i, (-1.78 + (i % 3) * 0.05, 0.29 + (i // 3) * 0.05, 1.0), (0.018, 0.018, 0.022), 'egg', egg)
ball('ItemTomato', (-1.40, 0.28, 0.968), (0.045, 0.045, 0.04), 'tomato', shell)
can('TomatoStem', (-1.40, 0.28, 1.012), 0.006, 0.02, 'leaf', (0.4, 0, 0), shell)
can('ItemMilk', (-1.78, 0.30, 0.60), 0.045, 0.2, 'milk', parent=shell)
can('MilkLabel', (-1.78, 0.30, 0.60), 0.047, 0.06, 'label', parent=shell)
can('MilkCap', (-1.78, 0.30, 0.71), 0.028, 0.03, 'plastic', parent=shell)
cube('ItemMeat', (-1.38, 0.42, 0.50), (0.14, 0.1, 0.012), 'tray', 0.002, shell)
ball('MeatCut', (-1.38, 0.42, 0.52), (0.055, 0.04, 0.018), 'meat', shell)
ball('ItemGreens', (-1.58, 0.34, 1.375), (0.07, 0.06, 0.045), 'leaf', shell)
ball('GreensB', (-1.52, 0.30, 1.39), (0.045, 0.04, 0.03), 'leaf', shell)

# Prep, stove, sink, seasoning, plates. Spread out so each zone can be used.
cube('ZonePrep', (-0.25, 0.42, 0.925), (0.32, 0.22, 0.02), 'wood', 0.004)
empty('SpotPrep', (-0.22, 0.40, 0.97))
cube('KnifeHandle', (-0.08, 0.32, 0.945), (0.09, 0.018, 0.012), 'wood_dark', 0.002)
cube('KnifeBlade', (0.02, 0.32, 0.948), (0.1, 0.016, 0.004), 'metal', 0.001)
cube('ZoneStove', (0.55, 0.36, 0.915), (0.5, 0.42, 0.02), 'pan', 0.003)
can('Burner', (0.55, 0.36, 0.93), 0.11, 0.01, 'gasket')
can('PanWall', (0.55, 0.36, 0.96), 0.12, 0.035, 'metal')
can('PanInner', (0.55, 0.36, 0.965), 0.09, 0.012, 'pan')
cube('PanHandle', (0.74, 0.36, 0.96), (0.12, 0.018, 0.012), 'metal', 0.002)
cube('ZoneSink', (1.25, 0.36, 0.90), (0.46, 0.36, 0.06), 'metal', 0.004)
cube('Basin', (1.25, 0.36, 0.89), (0.32, 0.24, 0.04), 'pan', 0.002)
can('Faucet', (1.25, 0.2, 1.08), 0.015, 0.22, 'metal')
cube('FaucetArm', (1.25, 0.28, 1.18), (0.03, 0.14, 0.02), 'metal', 0.002)
cube('Towel', (1.62, 0.22, 0.7), (0.08, 0.02, 0.22), 'cloth', 0.002)
cube('ZoneSeason', (0.75, 0.08, 1.48), (0.55, 0.12, 0.02), 'wood', 0.003)
can('OilBottle', (0.58, 0.1, 1.58), 0.035, 0.14, 'oil')
can('OilCap', (0.58, 0.1, 1.66), 0.02, 0.025, 'plastic')
can('SaltJar', (0.75, 0.1, 1.56), 0.032, 0.1, 'salt')
can('SauceJar', (0.92, 0.1, 1.57), 0.03, 0.11, 'sauce')
can('PlateA', (1.7, 0.48, 0.94), 0.09, 0.015, 'ceramic')
can('PlateB', (1.7, 0.48, 0.96), 0.08, 0.012, 'ceramic')
cube('Outlet', (0.15, 0.04, 1.15), (0.06, 0.012, 0.04), 'plaster', 0.001)
can('Pendant', (0.45, 0.9, 2.35), 0.08, 0.04, 'glow')
cube('PendantCord', (0.45, 0.9, 2.52), (0.008, 0.008, 0.28), 'gasket', 0.0)

aim('CamOverview', (-0.25, 3.65, 1.7), (-0.45, 0.55, 0.95), 26)
aim('CamFridge', (-1.15, 2.35, 1.25), (-1.58, 0.45, 1.0), 34)
aim('CamInside', (-1.5, 1.72, 1.12), (-1.58, 0.28, 1.02), 32)
aim('CamPrep', (-0.2, 1.72, 1.28), (-0.22, 0.4, 0.96), 40)
aim('CamStove', (0.55, 1.7, 1.32), (0.55, 0.36, 0.98), 40)
aim('CamSink', (1.25, 1.7, 1.3), (1.25, 0.34, 0.98), 40)
aim('CamSeason', (0.75, 1.35, 1.42), (0.75, 0.1, 1.55), 42)

bpy.ops.export_scene.gltf(
    filepath=str(out / 'kitchen.glb'),
    export_format='GLB',
    export_apply=True,
    export_cameras=True,
    export_lights=False,
    export_yup=True,
    export_materials='EXPORT',
)
print('exported', out / 'kitchen.glb')
