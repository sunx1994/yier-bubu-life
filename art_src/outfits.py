"""Real coat, hat and scarf on the posed bear. Transparent overlays, same camera as bear.blend.
Blender -b -t 0 --python art_src/outfits.py
"""
import bpy
import bmesh
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
POSES = (['front', 'idle', 'idle_blink', 'back', 'sit']
         + ['walk%d' % n for n in range(8)]
         + ['back%d' % n for n in range(4)]
         + ['down%d' % n for n in range(4)])

def material(name, hexstr, rough=0.72):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    node = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    r, g, b = [int(hexstr[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    def lin(c):
        return ((c + 0.055) / 1.055) ** 2.4 if c > 0.04045 else c / 12.92
    node.inputs['Base Color'].default_value = (lin(r), lin(g), lin(b), 1)
    node.inputs['Roughness'].default_value = rough
    node.inputs['Sheen Weight'].default_value = 0.18
    return m

def blob(name, parent, loc, scale, mat):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=28, v_segments=16, radius=1)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(mat)
    ob = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(ob)
    ob.parent = parent
    ob.location = loc
    ob.scale = scale
    return ob

def build():
    suit = bpy.data.objects['Suit']
    head = bpy.data.objects['Head']
    wool = material('Coat wool', '8e5a3c', 0.78)
    lining = material('Coat collar', 'f3d2b0', 0.7)
    felt = material('Hat felt', '2c3f68', 0.74)
    pom = material('Hat pom', 'f4efe4', 0.8)
    knit = material('Scarf knit', 'd24b45', 0.8)
    coat = []
    coat.append(blob('Coat body', suit, (0, -0.08, 0.0), (0.74, 0.58, 0.52), wool))
    coat.append(blob('Coat hem', suit, (0, -0.04, -0.30), (0.64, 0.50, 0.14), wool))
    coat.append(blob('Coat collar', suit, (0, -0.32, 0.32), (0.46, 0.24, 0.16), lining))
    for side in (-1, 1):
        coat.append(blob('Coat button', suit, (side * 0.08, -0.48, 0.02), (0.045, 0.03, 0.045), lining))
    hat = []
    hat.append(blob('Beanie', head, (0, -0.04, 0.62), (0.62, 0.52, 0.34), felt))
    hat.append(blob('Brim', head, (0, -0.08, 0.42), (0.72, 0.62, 0.08), felt))
    hat.append(blob('Pom', head, (0, -0.02, 0.92), (0.16, 0.16, 0.16), pom))
    scarf = []
    scarf.append(blob('Scarf wrap', suit, (0, -0.46, 0.34), (0.50, 0.16, 0.14), knit))
    scarf.append(blob('Scarf tail', suit, (0.18, -0.50, 0.02), (0.12, 0.10, 0.26), knit))
    return {'coat': coat, 'hat': hat, 'scarf': scarf}

def force_hide(ob, hidden):
    ob.hide_render = hidden
    ad = ob.animation_data
    if not ad or not ad.action:
        return
    bags = []
    action = ad.action
    if hasattr(action, 'layers'):
        for layer in action.layers:
            for strip in getattr(layer, 'strips', []):
                bag = getattr(strip, 'channelbag', None)
                if bag is not None and hasattr(bag, 'fcurves'):
                    bags.append(bag)
    if hasattr(action, 'fcurves'):
        bags.append(action)
    for bag in bags:
        for fc in list(bag.fcurves):
            if fc.data_path != 'hide_render':
                continue
            for kp in fc.keyframe_points:
                kp.co.y = 1.0 if hidden else 0.0
                kp.handle_left.y = kp.co.y
                kp.handle_right.y = kp.co.y

def show(parts, name, bear_too):
    keep = set(parts[name])
    others = set()
    for piece, obs in parts.items():
        if piece != name:
            others.update(obs)
    for ob in bpy.context.scene.objects:
        if ob.type not in {'MESH', 'CURVE'}:
            continue
        if ob in keep:
            force_hide(ob, False)
        elif ob in others or not bear_too:
            force_hide(ob, True)

def main():
    bpy.ops.wm.open_mainfile(filepath=str(ROOT / 'art_src' / 'bear.blend'))
    s = bpy.context.scene
    s.cycles.samples = 8
    s.cycles.use_denoising = True
    s.render.resolution_x = s.render.resolution_y = 320
    s.render.film_transparent = True
    s.render.image_settings.color_mode = 'RGBA'
    parts = build()
    frames = {m.name: m.frame for m in s.timeline_markers}
    for piece in ['coat']:
        folder = ROOT / 'assets' / 'bear' / piece
        folder.mkdir(parents=True, exist_ok=True)
        show(parts, piece, bear_too=(piece == 'coat'))
        for pose in POSES:
            if pose not in frames:
                print('MISSING', pose)
                continue
            s.frame_set(frames[pose])
            s.render.filepath = str(folder / (pose + '.png'))
            bpy.ops.render.render(write_still=True)
            print('WROTE', piece, pose)

if __name__ == "__main__":
    main()
