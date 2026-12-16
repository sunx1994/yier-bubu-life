"""Cafe and convenience-store dollhouses, same camera as the bedroom.
Blender -b -t 0 --python art_src/shops.py -- cafe
Blender -b -t 0 --python art_src/shops.py -- mart
Add preview to render a fast check into /tmp.
"""
import bpy, bmesh, math, random, sys
from pathlib import Path
from mathutils import Vector
from math import sin, cos, pi
from bpy_extras.object_utils import world_to_camera_view

ROOT = Path(__file__).resolve().parents[1]
args = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
preview = 'preview' in args
IV, INK, WHITE = 'fffdf8', '3b4050', 'fffdf8'
WOOD, OAK, BROWN = 'bb8052', 'dca771', '755041'
COL = ['ba6160', '6fb7ad', 'f8c658', '9fb9d2', 'd68660', '376577', 'efddbf', '8581ac']

def rgb(hex):
    return tuple(((int(hex[i:i + 2], 16) / 255 + 0.055) / 1.055) ** 2.4 for i in (0, 2, 4)) + (1,)

def material(color):
    if color not in mats:
        m = bpy.data.materials.new(color)
        m.use_nodes = True
        m.diffuse_color = rgb(color)
        node = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
        node.inputs['Base Color'].default_value = rgb(color)
        node.inputs['Roughness'].default_value = .62
        node.inputs['Specular IOR Level'].default_value = .22
        if color in ['fff5ae', 'bde2ff', 'ffcf7e', 'ffdd91', 'dcefff']:
            node.inputs['Emission Color'].default_value = rgb(color)
            node.inputs['Emission Strength'].default_value = 2.2 if color in ['fff5ae', 'ffcf7e'] else .45
        mats[color] = m
    return mats[color]

def shape(typ, x, y, z, size, color, edge=0, rot=(0, 0, 0), name=None):
    key = (typ, size if typ == 0 else (), color)
    if key not in meshes:
        bm = bmesh.new()
        if typ == 0:
            bmesh.ops.create_cube(bm, size=1)
            bmesh.ops.scale(bm, verts=list(bm.verts), vec=size)
        elif typ == 1:
            bmesh.ops.create_uvsphere(bm, u_segments=18, v_segments=12, radius=1)
        else:
            bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=24, radius1=1, radius2=typ / 10, depth=1)
        data = bpy.data.meshes.new('Craft')
        bm.to_mesh(data)
        bm.free()
        for p in data.polygons:
            p.use_smooth = typ == 1 or (typ > 1 and len(p.vertices) == 4)
        data.materials.append(material(color))
        meshes[key] = data
    o = bpy.data.objects.new(name or 'Piece', meshes[key])
    group.objects.link(o)
    o.location = x, y, z
    o.rotation_euler = rot
    if typ:
        o.scale = size
    elif edge > 0:
        mod = o.modifiers.new('Soft corners', 'BEVEL')
        mod.width = min(edge, .49 * min(size))
        mod.segments = 3 if edge >= .06 else 2
        mod.harden_normals = True
    return o

def box(x, y, z, a, b, c, col, e=.025, r=(0, 0, 0)):
    return shape(0, x, y, z, (a, b, c), col, e, r)
def ball(x, y, z, a, b, c, col, r=(0, 0, 0)):
    return shape(1, x, y, z, (a, b, c), col, 0, r)
def tube(x, y, z, w, h, col, taper=10, r=(0, 0, 0)):
    return shape(taper, x, y, z, (w, w, h), col, 0, r)
def rod(p1, p2, w, col):
    d = Vector(p2) - Vector(p1)
    return tube(*(Vector(p1) + Vector(p2)) * .5, w, d.length, col, 10, d.to_track_quat('Z', 'Y').to_euler())

def lamp(x, y, z, power, sz, target, color, point=False):
    light = bpy.data.lights.new('Soft', 'POINT' if point else 'AREA')
    light.energy = power
    light.color = rgb(color)[:3]
    if point:
        light.shadow_soft_size = sz
    else:
        light.shape = 'DISK'
        light.size = sz
    o = bpy.data.objects.new(light.name, light)
    group.objects.link(o)
    o.location = (x, y, z)
    o.rotation_euler = (Vector(target) - o.location).to_track_quat('-Z', 'Y').to_euler()

def newgroup(name):
    global group
    group = bpy.data.collections.new(name)
    sc.collection.children.link(group)

def use_gpu():
    try:
        prefs = bpy.context.preferences.addons['cycles'].preferences
        prefs.compute_device_type = 'METAL'
        prefs.get_devices()
        for dev in prefs.devices:
            dev.use = True
            print('device', dev.name, dev.type, dev.use)
        sc.cycles.device = 'CPU'
    except Exception as exc:
        print('GPU unavailable', exc)

def setup():
    global sc, mats, meshes
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    mats, meshes = {}, {}
    random.seed(418)
    sc.render.engine = 'CYCLES'
    use_gpu()
    sc.cycles.samples = 4 if preview else 24
    sc.cycles.max_bounces = 4
    sc.cycles.diffuse_bounces = 2
    sc.cycles.glossy_bounces = 1
    sc.cycles.use_denoising = True
    sc.render.resolution_x = 1440
    sc.render.resolution_y = 810
    sc.render.resolution_percentage = 55 if preview else 100
    sc.render.image_settings.file_format = 'PNG'
    sc.render.image_settings.color_mode = 'RGBA'
    sc.render.use_persistent_data = True
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.look = 'AgX - Medium High Contrast'
    sc.world = bpy.data.worlds.new('Skylight')
    sc.world.use_nodes = True
    bg = next(n for n in sc.world.node_tree.nodes if n.type == 'BACKGROUND')
    bg.inputs[0].default_value = (.73, .84, 1, 1)
    bg.inputs[1].default_value = .52
    newgroup('Lighting')
    cam = bpy.data.cameras.new('Dollhouse')
    cam.type = 'ORTHO'
    cam.ortho_scale = 1280 / (64 * math.sqrt(2))
    camera = bpy.data.objects.new('Camera', cam)
    group.objects.link(camera)
    sc.camera = camera
    target = Vector((3.15, 3.35, .95))
    d = Vector((math.sqrt((1 - .52 ** 2) / 2), -math.sqrt((1 - .52 ** 2) / 2), .52))
    camera.location = target + d * 18
    camera.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    camera.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    lamp(3.4, -3.0, 7.4, 530, 4, (2.7, 2.8, 1), 'ffe4c5')
    lamp(7.5, 5.2, 6.2, 440, 3.4, (3.1, 3.9, 1.2), 'e4f1ff')
    lamp(-2, 4, 6, 310, 3, (2, 3, .5), 'fff5e2')
    newgroup('Backdrop')
    box(3, 3, -.36, 130, 130, .2, '334e66', 0)
    newgroup('Dollhouse')
    box(3.2, 3.2, -.161, 6.46, 6.46, .19, 'ac7754', .06)
    box(-.10, 3.23, 1.27, .22, 6.84, 3.02, 'eee0cd', .062)
    box(3.18, 6.5, 1.262, 6.83, .22, 3.02, 'f8ecda', .062)
    box(.03, 3.20, .07, .08, 6.41, .15, 'dec5ae')
    box(3.21, 6.37, .07, 6.42, .08, .15, 'dec5ae')

def planks():
    for y in range(16):
        xx = [0, 1.1 + (y % 3) * .91, 4.28 + (y % 3) * .91, 6.4]
        for a, b in zip(xx, xx[1:]):
            box((a + b) * .5, .2 + y * .4, -.046, b - a - .006, .398, .09, random.choice(['d9ae88', 'dbb591', 'e1bd99', 'd7ac87']), .009)

def tiles():
    for i in range(8):
        for j in range(8):
            box(.4 + i * .8, .4 + j * .8, -.045, .79, .79, .09, random.choice(['ddd0bb', 'e8dccb', 'e7d9c6']), .012)

def plant(x, y, z, s=1):
    tube(x, y, z + .12 * s, .126 * s, .24 * s, 'bd6948', 13)
    tube(x, y, z + .235 * s, .17 * s, .055 * s, 'da8455')
    tube(x, y, z + .263 * s, .14 * s, .012 * s, '4e3934')
    for i in range(9):
        a = 2 * pi * i / 9
        h = (.16 if i % 2 else .1) * s
        ball(x + h * cos(a), y + h * sin(a), z + (.36 if i % 2 else .5) * s, .2 * s, .06 * s, .045 * s, random.choice(['468852', '69b56b', '80ba6c']), (0, -.6, a))

def window(x, w):
    y, z = 6.34, 1.52
    box(x, y, z, w, .08, 1.62, 'bde2ff')
    for dx in (-w / 2, 0, w / 2):
        box(x + dx, y - .07, z, .07, .1, 1.64, WHITE)
    for dz in (-.8, .8):
        box(x, y - .09, z + dz, w + .12, .14, .08, WHITE)

def pendant(x, y, col='ffcf7e'):
    rod((x, y, 2.85), (x, y, 2.2), .018, INK)
    tube(x, y, 2.08, .26, .2, col, 6)
    ball(x, y, 1.94, .14, .14, .07, 'fff5ae')
    lamp(x, y, 1.75, 36, .35, (x, y, .8), 'ffcd77', True)

def stool(x, y, col):
    for dx, dy in [(-.15, -.15), (.15, -.15), (-.15, .15), (.15, .15)]:
        rod((x + dx, y + dy, .06), (x + dx * .35, y + dy * .35, .46), .032, BROWN)
    tube(x, y, .5, .2, .07, col, 8)
    tube(x, y, .545, .15, .028, IV)

def rug(x, y, col):
    box(x, y, .035, 1.7, 1.25, .045, col, .05)

def mark(name, p):
    empty = bpy.data.objects.new(name, None)
    group.objects.link(empty)
    empty.location = p
    empty.empty_display_size = .15

def report():
    bpy.context.view_layer.update()
    cam = sc.camera
    for ob in sc.objects:
        if ob.type == 'EMPTY':
            ndc = world_to_camera_view(sc, cam, ob.location)
            print('SPOT', ob.name, round(ndc.x * 1280), round((1 - ndc.y) * 720))

def render(name):
    dest = Path('/tmp') / (name + '_preview.png') if preview else ROOT / 'assets' / (name + '.png')
    sc.render.filepath = str(dest)
    if not preview:
        bpy.context.preferences.filepaths.save_version = 0
        bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / 'art_src' / (name + '.blend')), compress=True)
    bpy.ops.render.render(write_still=True)
    print('WROTE', dest)

def cafe():
    setup()
    planks()
    newgroup('Cafe')
    window(4.15, 2.3)
    for i in range(8):
        box(.55 + i * .72, 5.95, 2.55, .34, .16, .18, '3aaa86' if i % 2 == 0 else 'fff4df', .02)
    box(3.55, 4.55, .52, 4.3, .72, 1.02, 'c4895c', .04)
    box(3.55, 4.35, 1.08, 4.55, .95, .12, 'e8c49a', .03)
    box(1.7, 4.55, .7, .9, .62, .7, 'f7f1e6', .03)
    tube(2.55, 4.15, 1.28, .09, .22, 'e0a15a')
    box(3.15, 4.55, 1.38, .62, .46, .48, '3d4454', .04)
    box(3.15, 4.5, 1.66, .5, .36, .08, 'e8eaef', .02)
    tube(3.42, 4.15, 1.32, .035, .18, 'e0a15a')
    for i, col in enumerate(['fffdf8', 'f3d7b0', '6fb7ad']):
        tube(4.15 + i * .28, 4.35, 1.22, .09, .16, col)
    tube(5.15, 4.4, 1.16, .2, .04, IV)
    ball(5.15, 4.4, 1.3, .18, .18, .14, 'f6e2c4')
    ball(5.15, 4.4, 1.4, .07, .07, .05, 'd0584b')
    plant(5.7, 4.5, 1.14, .7)
    box(.12, 3.3, 1.55, .08, 1.15, .85, '3c4f4a', .02)
    for i in range(4):
        box(.16, 3.05 + (i % 2) * .15, 1.75 - i * .14, .02, .7 - (i % 2) * .2, .03, 'f8c658')
    stool(2.35, 3.35, '6fb7ad')
    stool(3.55, 3.25, 'f8c658')
    stool(4.7, 3.4, 'd68660')
    pendant(2.4, 4.3)
    pendant(4.6, 4.2, '6fb7ad')
    plant(1.15, 5.55, 0, 1.1)
    rug(2.05, 1.15, 'b7d5c8')
    mark('bear', (2.05, 1.15, 0))
    mark('counter', (3.55, 4.15, 1.14))
    report()
    render('cafe_room')

def mart():
    setup()
    tiles()
    newgroup('Mart')
    window(2.2, 1.8)
    for row, z in enumerate((.55, 1.15, 1.75)):
        box(4.15, 6.05, z, 3.5, .34, .06, 'e2c39a', .015)
        for i in range(6):
            x = 2.65 + i * .55
            if (row + i) % 3 == 0:
                tube(x, 5.95, z + .16, .1, .28, COL[(row + i) % len(COL)])
            else:
                h = .22 + (i % 3) * .06
                box(x, 5.95, z + h / 2, .28, .16, h, COL[(i + row * 2) % len(COL)], .012)
    box(5.55, 5.2, .85, .85, .7, 1.65, 'd7e4ea', .04)
    box(5.55, 5.05, .9, .7, .08, 1.35, 'b7d4e4', .01)
    box(5.55, 5.2, 1.72, .9, .74, .08, 'f7f1e6', .02)
    box(2.3, 3.55, .48, 2.15, .7, .94, 'c4895c', .04)
    box(2.3, 3.35, 1.0, 2.35, .9, .1, 'f3e2c8', .03)
    tube(1.55, 3.4, 1.16, .1, .18, 'ba6160')
    box(2.15, 3.4, 1.12, .34, .24, .12, 'f8c658', .02)
    box(2.7, 3.4, 1.14, .22, .16, .2, '6fb7ad', .02)
    for i in range(4):
        box(.16, 2.4 + i * .55, 1.35, .06, .42, .28, COL[i], .015)
    pendant(3.4, 4.6, 'f8c658')
    plant(6.05, 5.7, 0, .9)
    plant(.7, 5.6, 0, .75)
    rug(1.95, 1.12, 'e7c1b0')
    mark('bear', (1.95, 1.12, 0))
    mark('counter', (2.3, 3.2, 1.05))
    report()
    render('mart_room')

jobs = [name for name in args if name in ('cafe', 'mart')]
if not jobs:
    jobs = ['cafe', 'mart']
if 'cafe' in jobs:
    cafe()
if 'mart' in jobs:
    mart()
