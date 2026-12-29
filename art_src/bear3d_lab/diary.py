"""Blender 4.5. Open a copy of rigs/bubu.blend next to yier.blend.
-- OUTPUT [read00 ... read18]. Leave both source rigs untouched.
"""
from pathlib import Path
from math import sin, pi
import bpy, sys, runpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--")+1:]
sys.argv = [sys.argv[0], "--", args[0], "setup_only"]
bpy.context.preferences.view.language = "en_US"
studio = runpy.run_path(str(Path(__file__).with_name("morning.py")))
s, pose, bubu, yier, ease = [studio[k] for k in ("s","pose","bubu","yier","ease")]

def tint(name, rgb):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*rgb, 1)
    return m

def pivot(name, parent=None):
    o = bpy.data.objects.new(name, None)
    s.collection.objects.link(o)
    o.parent = parent
    return o

def piece(parent, center, size, mat, r=0):
    if r:
        bpy.ops.mesh.primitive_cube_add(size=1)
    else:
        bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12)
    o = bpy.context.object
    o.dimensions = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if r:
        bevel = o.modifiers.new("Piping","BEVEL")
        bevel.width, bevel.segments = r, 5
        o.modifiers.new("Soft","WEIGHTED_NORMAL")
    o.data.materials.append(mat)
    for p in o.data.polygons: p.use_smooth = True
    o.parent, o.location = parent, center
    return o

teal = tint("Bookcloth",(.026,.31,.30))
leather = tint("Spine",(.014,.164,.154))
paper = tint("Paper",(1,.87,.65))
gold = tint("Foil",(.99,.57,.16))
red = tint("Bookmark",(.83,.066,.095))
book = pivot("Our week")
piece(book,(0,0,0),(.115,.143,.66),leather,.048)
for j in [-1,1]:
    side = pivot("Half", book)
    side.rotation_euler.z = -j*.30
    piece(side,(j*.35,0,0),(.7,.067,.668),teal,.032)
    piece(side,(j*.35,.069,.001),(.661,.076,.607),paper,.033)
    piece(side,(j*.35,.093,.007),(.643,.068,.631),paper,.022)
    for z in [-.279,.279]:
        piece(side,(j*.353,-.036,z),(.57,.012,.012),gold,.005)
    for x in [.081,.63]:
        piece(side,(j*x,-.035,0),(.012,.014,.566),gold,.005)
    if j==1:
        piece(side,(.35,-.052,-.037),(.214,.033,.162),gold)
        for x in range(-1,2):
            piece(side,(.35+x*.097,-.051,.092-.028*abs(x)),(.078,.03,.092),gold)
    else:
        for z,w in [(.068,.31),(0,.22),(-.068,.26)]:
            piece(side,(-.35,-.042,z),(w,.013,.023),gold,.006)
piece(book,(-.069,.014,-.342),(.069,.027,.225),red,.009)
page = pivot("Leaf",book)
page.location = (0,.125,0)
piece(page,(.314,0,.01),(.625,.013,.61),paper,.006)
eyes = {rig:next(ob.data.shape_keys.key_blocks["Smile"] for ob in s.objects if
        ob.name.split(".")[0]=="Body" and ob.find_armature()==rig) for rig in [bubu,yier]}
s.render.resolution_x, s.render.resolution_y = 720,440
s.camera.data.ortho_scale = 6.94
for i in range(19):
    name = "read%02d"%i
    if len(args)>1 and name not in args[1:]: continue
    u = i/18.
    turn = ease(.43,.87,u)
    tilt = ease(0,.32,u)
    for rig,sg in [(bubu,1),(yier,-1)]:
        p = pose(rig,-sg*(1.25-.059*turn),sg*(.163+.105*turn),-.16)
        p["Spine"].rotation_euler.x = -.043+.05*tilt
        p["Head"].rotation_euler = (.24-.185*turn,sg*(.028+.15*turn),sg*(.125+.136*turn))
        p["Head"].location.z = -.054*tilt
        eyes[rig].value = ease(.74 if sg==1 else .67,.97,u)
        for j,side in [(1,"L"),(-1,"R")]:
            p["Leg"+side].rotation_euler = (-1.22,-j*.08,0)
            p["Leg"+side].location.z = -.07
            arm = p["Arm"+side]
            arm.rotation_euler = (-.79,-j*.14,-j*.16)
            if j==sg:
                arm.rotation_euler = (-.99-.253*tilt+.162*turn,-j*.115,-j*.14)
    bpy.context.view_layer.update()
    left = bubu.matrix_world@bubu.pose.bones["GripL"].head
    right = yier.matrix_world@yier.pose.bones["GripR"].head
    book.location = (left+right)/2+Vector((0,-.155,.071))
    book.rotation_euler = (-.46,.075-.139*turn,.103-.14*turn)
    page.rotation_euler.z = .05+(pi-.10)*ease(.03,.5,u)
    s.render.filepath = str(Path(args[0])/(name+".png"))
    bpy.ops.render.render(write_still=True)
