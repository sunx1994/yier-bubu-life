"""Blender 4.5, run on a copy of rigs/bubu.blend next to yier.blend.
Pass -- OUTPUT [frame names]. Render RGBA sprites only, never save the rigs.
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--")+1:]
out = Path(args[0])
out.mkdir(exist_ok=True, parents=True)
s = bpy.context.scene
bubu = s.objects["Rig"]
with bpy.data.libraries.load(str(Path(bpy.data.filepath).with_name("yier.blend"))) as (src, dst):
    dst.objects = src.objects
for o in dst.objects:
    s.collection.objects.link(o)
yier = next(o for o in dst.objects if o.type == "ARMATURE")
for o in s.objects:
    o.hide_render = o.type == "MESH" and o.name.split(".")[0] not in {"Body", "Top", "Pants", "Shoes"}
for mat in bpy.data.materials:
    if not mat.users:
        continue
    mat.use_nodes = True
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    shader = nodes.get("Principled BSDF")
    tint = nodes.new("ShaderNodeVertexColor")
    tint.layer_name = "Tint"
    links.new(tint.outputs["Color"], shader.inputs["Base Color"])
    bead = mat.name.startswith("Beads")
    shader.inputs["Roughness"].default_value = .22 if bead else .88
    shader.inputs["Specular IOR Level"].default_value = .065 if bead else .10
    if mat.name.startswith(("Plush","Cheeks")):
        noise = nodes.new("ShaderNodeTexNoise")
        noise.inputs["Scale"].default_value = 68
        bump = nodes.new("ShaderNodeBump")
        bump.inputs["Strength"].default_value = .76
        bump.inputs["Distance"].default_value = .038
        links.new(noise.outputs["Fac"], bump.inputs["Height"])
        links.new(bump.outputs["Normal"], shader.inputs["Normal"])

# Curl the bead meshes into smiling eyelids, keeping them on the face as it turns.
lids = []
for o in s.objects:
    if o.name.split(".")[0] != "Body":
        continue
    o.shape_key_add(name="Rest")
    lid = o.shape_key_add(name="Smile")
    ids = {v for f in o.data.polygons if o.data.materials[f.material_index].name.startswith("Beads")
           for v in f.vertices}
    for side in [-1,1]:
        points = [lid.data[i].co for i in ids if lid.data[i].co.x*side>0]
        center = sum(points,Vector())/len(points)
        for v in points:
            v.z = center.z+.15*(v.z-center.z)+.024-3.2*(v.x-center.x)**2
            v.y -= .015
    lids.append(lid)

# Match the original bear.py portrait studio. Add overscan for the turn.
s.render.engine = "CYCLES"
s.cycles.samples = 6
s.cycles.max_bounces = 2
s.cycles.use_denoising = True
s.render.use_persistent_data = True
s.render.film_transparent = True
s.render.resolution_percentage = 100
s.render.image_settings.file_format = "PNG"
s.render.image_settings.color_mode = "RGBA"
s.view_settings.view_transform = "AgX"
s.view_settings.look = "AgX - Medium High Contrast"
s.world = bpy.data.worlds.new("Studio")
s.world.use_nodes = True
bg = s.world.node_tree.nodes["Background"]
bg.inputs[0].default_value = (.72,.78,.88,1)
bg.inputs[1].default_value = .5
def add(data, position):
    obj = bpy.data.objects.new(data.name, data)
    s.collection.objects.link(obj)
    obj.location = position
    return obj
cx = math.radians(12)
s.camera = add(bpy.data.cameras.new("Portrait"), (0,-9*math.cos(cx),1.520+9*math.sin(cx)))
s.camera.rotation_euler = (math.pi/2-cx,0,0)
s.camera.data.type = "ORTHO"
def box(name, pos, energy, size, color):
    light = bpy.data.lights.new(name, "AREA")
    light.shape, light.size, light.energy, light.color = "DISK", size, energy, color
    add(light,pos).rotation_euler = (Vector((0,0,1.4))-Vector(pos)).to_track_quat("-Z","Y").to_euler()
box("Daylight",(-3.5,-4.2,6.2),597,4.2,(1,.935,.873))
box("Skylight",(3.5,2.2,5.2),528,3.1,(1,.91,.79))
box("Bounce",(4,-4,2.3),160,3.9,(.806,.898,1))
box("Reflected floor",(-1,-3.6,-1.6),41,3.7,(1,.774,.594))

def render(name, pair=False):
    if len(args)>1 and name not in args[1:]:
        return
    s.render.resolution_x, s.render.resolution_y = (576 if pair else 288), 288
    s.camera.data.ortho_scale = 3.47*(2 if pair else 1)
    s.render.filepath = str(out / (name+".png"))
    bpy.ops.render.render(write_still=True)

def pose(rig, x, yaw, lift=0):
    scale = 1.035 if rig==bubu else 1.
    rig.scale = (scale,)*3
    rig.location = (x,0,lift)
    rig.rotation_euler.z = yaw
    for p in rig.pose.bones:
        p.rotation_mode = "XYZ"
        p.rotation_euler = p.location = (0,0,0)
        p.scale = (1,1,1)
    return rig.pose.bones

pose(yier,8,0)
pose(bubu,0,0)
render("front")
for lid in lids: lid.value = 1
render("blink")
for lid in lids: lid.value = 0
for k in range(1,5):
    p = pose(bubu,0,0)
    p["Head"].rotation_euler = (.052*k,.043*k,0)
    render("look%d"%k)
for view,n,yaw in [("walk",8,-1.3),("down",4,0),("back",4,math.pi)]:
    for i in range(n):
        a = math.tau*i/n
        stride = math.cos(a)
        p = pose(bubu,0,yaw,.035*abs(math.sin(a)))
        p["Spine"].rotation_euler = (-.06,.065*stride,-.105*stride)
        p["Head"].rotation_euler = (.065,.024*stride,.09*stride)
        for j,side in [(1,"L"),(-1,"R")]:
            p["Leg"+side].rotation_euler.x = j*.59*stride
            p["Arm"+side].rotation_euler.x = -j*.49*stride
        render(view+str(i))

def ease(lo, hi, t):
    x = max(0,min(1,(t-lo)/(hi-lo)))
    return x*x*(3-2*x)

# Turn, step, reach, squeeze. The game holds the last frames and plays back to separate.
for i in range(23):
    turn = ease(0,8,i)
    close = ease(5,16,i)
    arms = ease(3,13,i)
    squeeze = ease(15,22,i)
    step = math.sin(math.tau*close)
    for rig,sign in [(bubu,1),(yier,-1)]:
        p = pose(rig,sign*(-1.29+.68*close+.05*squeeze),sign*(1.03*turn-.32*close),.045*abs(step))
        p["LegL"].rotation_euler.x = .48*step
        p["LegR"].rotation_euler.x = -.48*step
        p["Spine"].rotation_euler.x = -.075*arms
        p["Head"].location = (-sign*.34*close,.24*close,.018*close)
        p["Head"].rotation_euler = (.08*arms-.14*squeeze,sign*.11*squeeze,-sign*(.15*turn+.22*close))
        outer,inner = ("R","L") if sign==1 else ("L","R")
        p["Arm"+inner].rotation_euler = (-1.03*arms,-sign*.61*arms,0)
        arm = p["Arm"+outer]
        arm.rotation_euler = (-1.07*arms-sign*.14*close,sign*.32*arms,sign*(.1*arms+.91*close))
        arm.location = (sign*.05*close,-.16*close,-.035*close)
        arm.scale = (1,1+.55*close,1+.94*close)
    for lid in lids: lid.value = ease(16,19,i)
    render("hug%02d"%i,True)
