"""Blender -b --disable-autoexec art_src/street.blend -P art_src/bear3d_lab/commute.py -- /tmp/street.glb
Only read evaluated objects. Merge by shop, including curved signs and custom normals.
No changes to the original scene or its render settings.
"""
import bpy
import json
import math
import struct
import sys
from pathlib import Path

out = Path(sys.argv[sys.argv.index("--") + 1])
doc = dict(asset={"version": "2.0"}, scene=0, scenes=[dict(nodes=[])],
           nodes=[], meshes=[], accessors=[], bufferViews=[],
           materials=[{"pbrMetallicRoughness": {"metallicFactor": 0, "roughnessFactor": .82}}])
data = bytearray()
graph = bpy.context.evaluated_depsgraph_get()


def array(values, fmt, component, kind, bounds=False):
    start = len(data)
    pack = struct.Struct("<" + fmt).pack
    for value in values:
        data.extend(pack(*value))
    doc["bufferViews"].append(dict(buffer=0, byteOffset=start, byteLength=len(data)-start))
    entry = dict(bufferView=len(doc["bufferViews"])-1, componentType=component,
                 count=len(values), type=kind)
    if bounds:
        entry.update(min=list(map(min, zip(*values))), max=list(map(max, zip(*values))))
    if component == 5121:
        entry["normalized"] = True
    doc["accessors"].append(entry)
    return len(doc["accessors"])-1


for group in bpy.context.scene.collection.children:
    if group.name[:2] not in {"03", "04", "05", "06", "07"}:
        continue
    vertices, normals, colors, indices = [], [], [], []
    for obj in group.all_objects:
        if obj.type not in ("MESH", "FONT", "CURVE") or obj.hide_render:
            continue
        current = obj.evaluated_get(graph)
        mesh = current.to_mesh()
        transform = current.matrix_world
        normal_matrix = transform.to_3x3().inverted().transposed()
        mesh.calc_loop_triangles()
        rgb = mesh.materials[0].diffuse_color[:3]
        shift = 7 if transform.translation.x > 0 else -7
        points, seen = [], {}
        for v in mesh.vertices:
            x, y, z = transform @ v.co
            # Preserve the two door centres (+44 and -44), open a gap for the river.
            points.append((x*4 - .6 + shift, (z - .08/math.cos(math.radians(33)))*3.15,
                           -13.8 + (.8/math.sin(math.radians(33))-y)*3.15))
        corner_normals = mesh.corner_normals
        for tri in mesh.loop_triangles:
            for vi, li in zip(tri.vertices, tri.loops):
                n = (normal_matrix @ corner_normals[li].vector).normalized()
                key = vi, *(round(f, 4) for f in n)
                if key not in seen:
                    seen[key] = len(vertices)
                    vertices.append(points[vi])
                    normals.append((n.x, n.z, -n.y))
                    # Ground contact and sheltered undersides.
                    ao = (.78 + .22*min(1, max(0, points[vi][1]/1.7))) * (1 + min(0, n.z)*.16)
                    colors.append((*[min(255, round(255*c*ao)) for c in rgb], 255))
                indices.append((seen[key],))
        current.to_mesh_clear()
    assert vertices
    attr = dict(POSITION=array(vertices, "3f", 5126, "VEC3", True),
                NORMAL=array(normals, "3f", 5126, "VEC3"),
                COLOR_0=array(colors, "4B", 5121, "VEC4"))
    prim = dict(attributes=attr, indices=array(indices, "I", 5125, "SCALAR"), material=0)
    doc["scenes"][0]["nodes"].append(len(doc["nodes"]))
    doc["nodes"].append(dict(name=group.name[4:], mesh=len(doc["meshes"])))
    doc["meshes"].append(dict(primitives=[prim]))
    print(group.name, len(vertices), len(indices)//3)

assert len(doc["nodes"]) == 5
doc["buffers"] = [dict(byteLength=len(data))]
meta = json.dumps(doc).encode()
meta += b" "*(-len(meta) % 4)
with out.open("wb") as f:
    f.write(struct.pack("<4sII", b"glTF", 2, 28+len(meta)+len(data)))
    for key, blob in [(b"JSON", meta), (b"BIN\0", data)]:
        f.write(struct.pack("<I4s", len(blob), key))
        f.write(blob)
