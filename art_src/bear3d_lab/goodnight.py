"""Blender 4.5. Use a copy of rigs/bubu.blend beside yier.blend.
Pass -- OUTPUT [frame names]. Reuse the morning studio, never save the rigs.
"""
from pathlib import Path
import bpy, sys, math, runpy
from math import sin, cos, pi, exp

args = sys.argv[sys.argv.index("--")+1:]
sys.argv = [sys.argv[0],"--",args[0],"setup_only"]
bpy.context.preferences.view.language = "en_US"
studio = runpy.run_path(str(Path(__file__).with_name("morning.py")))
studio["args"][:] = args
bubu, yier, pose, render, lids, ease, s = [studio[k] for k in ("bubu","yier","pose","render","lids","ease","s")]

def blink(value):
    for lid in lids:
        lid.value = value

def couch(i):
    sit = ease(0,6,i)
    look = ease(4,9,i)
    lean = ease(9,17,i)
    blink(ease(15,18,i))
    for rig,sign in ((bubu,1),(yier,-1)):
        p = pose(rig, -sign*(1.28-.21*lean), sign*(.36*look-.24*lean), -.16*sit)
        rig.location.y = .11*lean*sign
        p["Spine"].rotation_euler = (-.11*sit,sign*.05*lean,0)
        p["Head"].rotation_euler = (.08*lean,sign*(.085*look+.15*lean),sign*(.19*look-.24*lean))
        p["Head"].location = (sign*.02*lean,.01,-.045*lean)
        for j,side in ((1,"L"),(-1,"R")):
            p["Leg"+side].rotation_euler = (-1.22*sit, -j*.08*sit, 0)
            p["Leg"+side].location.z = -.07*sit
            inner = j==sign
            arm = p["Arm"+side]
            if inner and rig==bubu:
                arm.rotation_euler = (-.57*sit+.94*lean,-.18*sit-.98*lean,-.14*lean)
            else:
                arm.rotation_euler = (-.79*sit-.25*lean,-j*.16*sit,j*(-.3*sit-.31*lean))
    render("sofa%02d"%i,True)

for i in range(19):
    couch(i)

def fabric(name, color):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    surface = material.node_tree.nodes.get("Principled BSDF")
    surface.inputs["Base Color"].default_value = (*color,1)
    surface.inputs["Roughness"].default_value = .92
    return material

lavender = fabric("Cotton",(.32,.37,.71))
trim = fabric("Fold",(.63,.66,.97))
cream = fabric("Stars",(1.,.78,.44))
pillow = fabric("Pillow",(1.,.90,.78))

def linen(i, tuck, fall):
    # Two low, rounded pillows. Lift them into view only as the pair recline.
    if fall>.02:
        for side in (-1,1):
            bpy.ops.mesh.primitive_cube_add(location=(side*1.23,.83,.03))
            o = bpy.context.object
            o.dimensions=(2.56,1.88,.65)
            o.location.z-=1.7*(1-ease(0,.6,fall))
            bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
            o.data.materials.append(pillow)
            o.modifiers.new("Soft","BEVEL").width=.29
            o.modifiers[0].segments=6
    if tuck<=0: return
    verts, faces, slots = [], [], []
    def point(x,v,extra=0):
        spread = exp(-((abs(x)-1.18)/.98)**2)
        # Turn the foot of the quilt down over the mattress. Keep the edge
        # low between the bears so the duvet sits on the bed even in close-up.
        side = abs(x)/2.95
        drop = (1-v)**(4+4*tuck)
        y = -2.04+v*(.41+1.32*tuck+.14*spread)+(.20+.11*side**8)*drop
        crown = (.54+.41*spread)*(1-side**7)
        z = .86 + crown*(1-drop) + .12*v - .38*drop
        z += .047*cos(8*x+v)+.045*sin(14*v+x)
        z += (.14*spread-.06*side**5)*drop
        x *= 1-.028*side**6*drop
        z += .065*exp(-((v-.93)/.06)**2)
        return (x,y,z+extra)
    nx,ny=96,42
    for j in range(ny+1):
        for k in range(nx+1):
            verts.append(point((2*k/nx-1)*2.95,j/ny))
            if not j or not k: continue
            n=len(verts)-1
            faces.append((n-nx-2,n-nx-1,n,n-1))
            slots.append(2 if j==36 else int(j>36))
    for j in range(3):
        for k in range(6):
            x,v = -.02+(k-2.5)*.79+(j%2-.5)*.29,.19+j*.245
            n=len(verts)
            verts.append(point(x,v,.016))
            for m in range(10):
                a=m*pi/5+x*.31
                r=.122 if m%2==0 else .054
                verts.append(point(x+r*sin(a),v+r*cos(a)/2,.019))
                faces.append((n,n+1+(m+1)%10,n+1+m))
                slots.append(2)
    mesh=bpy.data.meshes.new("Duvet")
    mesh.from_pydata(verts,[],faces)
    for mat in (lavender,trim,cream): mesh.materials.append(mat)
    for poly,idx in zip(mesh.polygons,slots):
        poly.material_index=idx
        poly.use_smooth=True
    quilt=studio["add"](mesh,(0,0,0))
    quilt.location.z=-.23*(1-ease(0,.18,tuck))
    quilt.modifiers.new("Hem","SOLIDIFY").thickness=.075

def bed(i,stretch=0):
    sit = ease(0,5,i)
    fall = ease(5,14,i)
    tuck = ease(14,22,i)
    blink(ease(19,24,i))
    pitch=fall*1.34
    cx=math.radians(12+44*fall)
    s.camera.location=(0,-9*cos(cx),1.52-.54*fall+9*sin(cx))
    # Overscan for ears, feet and the bottom seam; composed at the same pixels/unit.
    s.camera.data.type = "ORTHO"
    s.camera.rotation_euler=(pi/2-cx,0,0)
    for rig,sign in ((bubu,1),(yier,-1)):
        p=pose(rig,-sign*(1.27-.17*fall),sign*.05,fall*.85-.11*sit*(1-fall))
        rig.location.y=-1.51*sin(pitch)
        rig.rotation_euler.x=-pitch
        p["Spine"].rotation_euler.x=-.10*sit*(1-fall)
        p["Head"].rotation_euler=(.12*fall,sign*.15*fall,sign*(.16*fall+.08*sit))
        for j,side in ((1,"L"),(-1,"R")):
            p["Leg"+side].rotation_euler=(-1.18*sit*(1-fall),-j*.06*sit,0)
            p["Arm"+side].rotation_euler=(-.63*sit-.48*sin(tuck*pi),-j*(.16*sit+.28*fall),-j*.24*sit)
            if stretch:
                reach=ease(0,6,stretch)-ease(6,12,stretch)
                p["Arm"+side].rotation_euler=(-.63+.36*reach,-j*(.16+(1.55 if j!=sign else .6)*reach),-j*.24)
                p["Arm"+side].scale=(1,1+.16*reach,1+.17*reach)
                p["Head"].rotation_euler.x=-.17*reach
                blink(reach)
    linen(i,tuck,fall)
    name="rise%02d"%stretch if stretch else "bed%02d"%i
    s.render.resolution_x,s.render.resolution_y=640,320
    s.camera.data.ortho_scale=8.12
    s.render.filepath=str(Path(args[0])/(name+".png"))
    bpy.ops.render.render(write_still=True)

base_objects=set(s.objects)
for i in range(25):
    if len(args)>1 and "bed%02d"%i not in args[1:]: continue
    bed(i)
    for obj in set(s.objects)-base_objects:
        bpy.data.objects.remove(obj,do_unlink=True)

for i in range(1,12):
    if len(args)==1 or "rise%02d"%i in args[1:]:
        bed(5,i)
