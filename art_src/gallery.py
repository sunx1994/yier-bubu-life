"""One file that shows every scene. From the project root:

Blender -b --factory-startup --python art_src/gallery.py

Environments stay linked to their own .blend files. Character files are
appended, because those objects live on the scene itself and cannot be instanced.
"""
import math
import bpy
import bmesh
from pathlib import Path
from mathutils import Vector, Euler

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "场景总览.blend"
TARGET = 18.0
GAP = 8.0
MESH_TYPES = {"MESH", "CURVE", "CURVES", "SURFACE", "FONT", "META", "GPENCIL"}
SKIP_LIGHT = {"LIGHT", "CAMERA", "SPEAKER"}

EXHIBITS = [
    ("bedroom.blend", "卧室", "link"),
    ("office.blend", "办公室", "link"),
    ("cafe_room.blend", "咖啡馆", "link"),
    ("mart_room.blend", "便利店", "link"),
    ("street.blend", "东街", "link"),
    ("street_west.blend", "西街", "link"),
    ("bear.blend", "小熊", "append"),
    ("bed_motion.blend", "起床", "append"),
    ("office_motion.blend", "上班", "append"),
    ("food_motion.blend", "吃饭", "append"),
    ("play_motion.blend", "玩耍", "append"),
]


def skip_collection(name):
    text = name.lower()
    return "lighting" in text or "sky and lens" in text or "backdrop" in text


def belongs(obj, root):
    while obj is not None:
        if obj == root:
            return True
        obj = obj.parent
    return False


def new_collection(name, parent, tag):
    col = bpy.data.collections.new(name)
    col.color_tag = tag
    parent.children.link(col)
    return col


def load_font():
    for path in (
        "/System/Library/Fonts/Hiragino Sans GB.ttc",
        "/System/Library/Fonts/STHeiti Medium.ttc",
        "/Library/Fonts/Arial Unicode.ttf",
    ):
        if Path(path).exists():
            try:
                return bpy.data.fonts.load(path)
            except Exception as exc:
                print("font failed", path, exc)
    return None


def make_material(name, color, roughness=0.7):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1)
    mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs[0].default_value = (*color, 1)
    rough = bsdf.inputs.get("Roughness")
    if rough is not None:
        rough.default_value = roughness
    return mat


def bounds_of(root):
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    inf = 1e18
    mn = Vector((inf, inf, inf))
    mx = Vector((-inf, -inf, -inf))
    hit = 0

    def acc(mw, bb):
        nonlocal hit
        for corner in bb:
            w = mw @ Vector(corner)
            mn.x, mn.y, mn.z = min(mn.x, w.x), min(mn.y, w.y), min(mn.z, w.z)
            mx.x, mx.y, mx.z = max(mx.x, w.x), max(mx.y, w.y), max(mx.z, w.z)
            hit += 1

    for obj in [root, *root.children_recursive]:
        if obj.hide_viewport or obj.hide_render:
            continue
        if obj.type in MESH_TYPES and obj.bound_box and obj.dimensions.length > 0:
            acc(obj.matrix_world, obj.bound_box)
    for inst in dg.object_instances:
        if not inst.is_instance or inst.parent is None:
            continue
        holder = inst.parent.original
        if not belongs(holder, root):
            continue
        src = inst.object
        if src is None or src.hide_viewport or src.hide_render:
            continue
        if src.type not in MESH_TYPES or not src.bound_box:
            continue
        acc(inst.matrix_world, src.bound_box)
    if hit == 0:
        print("  no bounds for", root.name)
        return Vector((-1, -1, 0)), Vector((1, 1, 2))
    return mn, mx


def link_environment(path, label, folder, root):
    with bpy.data.libraries.load(str(path), link=True) as (src, dst):
        dst.collections = list(src.collections)
    linked = [c for c in dst.collections if c is not None]
    nested = set()
    for col in linked:
        for child in col.children_recursive:
            nested.add(child.as_pointer())
    tops = [c for c in linked if c.as_pointer() not in nested and not skip_collection(c.name)]
    print(f"  link {label}: {len(tops)} collections from {len(linked)}")
    for col in tops:
        empty = bpy.data.objects.new(col.name, None)
        empty.empty_display_size = 0
        empty.instance_type = "COLLECTION"
        empty.instance_collection = col
        empty.parent = root
        folder.objects.link(empty)


def append_character(path, label, folder, root):
    with bpy.data.libraries.load(str(path), link=False) as (src, dst):
        dst.objects = list(src.objects)
    objs = [o for o in dst.objects if o is not None and o.type not in SKIP_LIGHT]
    print(f"  append {label}: {len(objs)} objects")
    for obj in objs:
        folder.objects.link(obj)
    kept = set(folder.objects)
    for obj in objs:
        parent = obj.parent
        if parent is not None and parent not in kept:
            world = obj.matrix_world.copy()
            obj.parent = None
            obj.matrix_world = world
        if obj.parent is None:
            world = obj.matrix_world.copy()
            obj.parent = root
            obj.matrix_world = world


def add_label(text, slot, font, mat, folder, facing):
    curve = bpy.data.curves.new(text, "FONT")
    curve.body = text
    curve.align_x = "CENTER"
    curve.align_y = "CENTER"
    curve.size = 1.4
    curve.extrude = 0.04
    curve.resolution_u = 6
    if font is not None:
        curve.font = font
    obj = bpy.data.objects.new(text + "标牌", curve)
    obj.data.materials.append(mat)
    # Positive X rotation turns the flat text toward -Y.
    if facing > 0:
        obj.rotation_euler = Euler((-math.pi / 2, 0, 0), "XYZ")
        y = slot.y + TARGET * 0.64
    else:
        obj.rotation_euler = Euler((math.pi / 2, 0, 0), "XYZ")
        y = slot.y - TARGET * 0.64
    obj.location = Vector((slot.x, y, 1.15))
    folder.objects.link(obj)
    return obj


def frame_camera(name, mn, mx, folder, direction, lens=36, margin=1.14):
    center = (mn + mx) / 2
    direction = direction.normalized()
    data = bpy.data.cameras.new(name)
    data.lens = lens
    data.clip_start = 0.05
    data.clip_end = 8000
    obj = bpy.data.objects.new(name, data)
    obj.location = center + direction * 10
    obj.rotation_euler = (center - obj.location).to_track_quat("-Z", "Y").to_euler()
    folder.objects.link(obj)
    bpy.context.view_layer.update()
    inv = obj.matrix_world.inverted()
    xs, ys = [], []
    for x in (mn.x, mx.x):
        for y in (mn.y, mx.y):
            for z in (mn.z, mx.z):
                point = inv @ Vector((x, y, z))
                xs.append(point.x)
                ys.append(point.y)
    aspect = 16 / 9
    half_h = math.atan(18 / lens)
    half_v = math.atan((18 / aspect) / lens)
    dist = max(
        (max(xs) - min(xs)) * margin / 2 / math.tan(half_h),
        (max(ys) - min(ys)) * margin / 2 / math.tan(half_v),
        1.0,
    )
    obj.location = center + direction * dist
    obj.rotation_euler = (center - obj.location).to_track_quat("-Z", "Y").to_euler()
    data.clip_end = max(8000, dist * 6)
    return obj, center, dist


def add_plinth(mesh, mat, slot, folder):
    obj = bpy.data.objects.new("台座", mesh)
    obj.data.materials.append(mat)
    obj.scale = (TARGET * 1.08, TARGET * 1.08, 0.05)
    obj.location = Vector((slot.x, slot.y, -0.08))
    folder.objects.link(obj)


def clear_startup():
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)


def main():
    clear_startup()
    scene = bpy.context.scene
    scene.name = "总览"
    scene.unit_settings.system = "METRIC"
    world = bpy.data.worlds.new("总览环境")
    world.use_nodes = True
    bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.55, 0.58, 0.62, 1)
    bg.inputs[1].default_value = 0.55
    scene.world = world
    try:
        scene.view_settings.view_transform = "Khronos PBR Neutral"
    except TypeError:
        pass
    scene.render.engine = "BLENDER_EEVEE_NEXT"
    scene.render.resolution_x = 1600
    scene.render.resolution_y = 900
    scene.eevee.taa_render_samples = 16

    sun_data = bpy.data.lights.new("总览日光", "SUN")
    sun_data.energy = 2.4
    sun_data.angle = 0.45
    sun_data.color = (1, 0.96, 0.88)
    sun = bpy.data.objects.new("总览日光", sun_data)
    sun.rotation_euler = (math.radians(52), math.radians(6), math.radians(32))
    scene.collection.objects.link(sun)

    font = load_font()
    label_mat = make_material("标牌", (0.96, 0.94, 0.9), 0.45)
    plinth_mat = make_material("台座", (0.34, 0.32, 0.3), 0.85)
    plinth_mesh = bpy.data.meshes.new("台座")
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bm.to_mesh(plinth_mesh)
    bm.free()

    built = []
    tags = ["COLOR_04", "COLOR_05", "COLOR_03", "COLOR_07", "COLOR_01", "COLOR_02",
            "COLOR_06", "COLOR_04", "COLOR_05", "COLOR_03", "COLOR_08"]
    for index, (filename, label, mode) in enumerate(EXHIBITS):
        path = ROOT / filename
        print("building", label, mode)
        folder = new_collection(label, scene.collection, tags[index])
        root = bpy.data.objects.new(label, None)
        root.empty_display_size = 0
        folder.objects.link(root)
        if mode == "link":
            link_environment(path, label, folder, root)
        else:
            append_character(path, label, folder, root)
        mn, mx = bounds_of(root)
        print(f"  bounds {tuple(round(v, 2) for v in mn)} -> {tuple(round(v, 2) for v in mx)}")
        built.append((label, folder, root, mn, mx))

    row_counts = (11,)
    cursor = 0
    placed = []
    for row, count in enumerate(row_counts):
        width = (count - 1) * (TARGET + GAP)
        y = -row * (TARGET + GAP)
        for col in range(count):
            label, folder, root, mn, mx = built[cursor]
            cursor += 1
            x = -width / 2 + col * (TARGET + GAP)
            span = max(mx.x - mn.x, mx.y - mn.y, 0.01)
            scale = TARGET / span
            center = (mn + mx) / 2
            root.scale = (scale, scale, scale)
            root.location = Vector((x, y, 0)) - Vector((center.x, center.y, mn.z)) * scale
            placed.append((label, root, Vector((x, y, 0)), row))

    bpy.context.view_layer.update()
    cameras = new_collection("相机", scene.collection, "NONE")
    worlds = []
    for label, root, slot, row in placed:
        folder = bpy.data.collections[label]
        add_plinth(plinth_mesh, plinth_mat, slot, folder)
        add_label(label, slot, font, label_mat, folder, -1)
        mn, mx = bounds_of(root)
        mn = mn.copy()
        mn.y -= 4.2
        print(f"  placed {label} {tuple(round(v, 1) for v in mn)} -> {tuple(round(v, 1) for v in mx)}")
        worlds.append((mn, mx))
        frame_camera("相机_" + label, mn, mx, cameras, Vector((0.16, -1.0, 0.52)))

    scene.view_layers[0].name = "总览"
    for name, _, _ in EXHIBITS:
        layer = scene.view_layers.new(name)
        for child in layer.layer_collection.children:
            child.exclude = child.name not in {name, "相机"}

    all_mn = Vector((min(mn.x for mn, _ in worlds), min(mn.y for mn, _ in worlds), min(mn.z for mn, _ in worlds)))
    all_mx = Vector((max(mx.x for _, mx in worlds), max(mx.y for _, mx in worlds), max(mx.z for _, mx in worlds)))
    overview, center, dist = frame_camera(
        "相机_总览", all_mn, all_mx, cameras, Vector((0.02, -0.72, 1.05)), lens=28, margin=1.18
    )
    scene.camera = overview
    scene.frame_start = 1
    scene.frame_end = 40

    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type != "VIEW_3D":
                continue
            space = area.spaces.active
            space.clip_end = 8000
            space.lens = 28
            space.shading.type = "MATERIAL"
            space.shading.use_scene_lights = False
            space.shading.use_scene_world = False
            region = space.region_3d
            region.view_perspective = "PERSP"
            region.view_location = center
            region.view_distance = dist
            region.view_rotation = overview.rotation_euler.to_quaternion()

    bpy.ops.wm.save_as_mainfile(filepath=str(OUT), compress=True, relative_remap=True)
    print("saved", OUT)


if __name__ == "__main__":
    main()
