"""Blender 4.5. Run on a copy of rigs/bubu.blend next to yier.blend.
-- OUTPUT [layer names]. The studio and both rigs are shared with the 2D home.
"""
from pathlib import Path
from math import sin, cos, exp, pi
import bpy, sys, runpy
from mathutils import Vector

args=sys.argv[sys.argv.index("--")+1:]
sys.argv=[sys.argv[0],"--",args[0],"setup_only"]
bpy.context.preferences.view.language="en_US"
studio=runpy.run_path(str(Path(__file__).with_name("morning.py")))
studio["args"][:]=args
s,pose,bubu,yier,render,ease=[studio[k] for k in ("s","pose","bubu","yier","render","ease")]
def eyelids(rig,amount):
    for ob in s.objects:
        if ob.name.split(".")[0]=="Body" and ob.find_armature()==rig:
            ob.data.shape_keys.key_blocks["Smile"].value=amount
def selected(name):
    return len(args)==1 or name in args[1:]
def material(name,c):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value=(*c,1.)
    bs.inputs["Roughness"].default_value=.76
    return m
jade=material("Mint",(.045,.47,.411))
cream=material("Milk",(1,.874,.656))
gold=material("Honey",(1.,.472,.045))
water=material("Water",(.42,.235,.106))
cloth=material("Sage",(.14,.496,.496))
border=material("Linen",(.469,.806,.716))
def mesh(name,vs,faces,mat):
    data=bpy.data.meshes.new(name)
    data.from_pydata(vs,[],faces)
    ob=studio["add"](data,(0,0,0))
    data.materials.append(mat)
    for poly in data.polygons: poly.use_smooth=True
    return ob

# Lip, warm drink, a loop handle and a raised daisy face the original portrait lens.
cup=bpy.data.objects.new("Cup",None)
s.collection.objects.link(cup)
def add_cup(o,mat):
    o.parent=cup
    o.data.materials.append(mat)
    for f in o.data.polygons: f.use_smooth=True
def drop(x,y,z,r,h,m):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,location=(x,y,z))
    o=bpy.context.object
    o.scale=(r,h,r)
    add_cup(o,m)
bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=.248,depth=.44)
o=bpy.context.object
mod=o.modifiers.new("Soft base","BEVEL")
mod.width,mod.segments=.047,5
add_cup(o,jade)
bpy.ops.mesh.primitive_torus_add(major_radius=.24,minor_radius=.026,location=(0,0,.21))
add_cup(bpy.context.object,cream)
bpy.ops.mesh.primitive_torus_add(major_radius=.139,minor_radius=.04,location=(.243,0,0),rotation=(pi/2,0,0))
add_cup(bpy.context.object,jade)
bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=.219,depth=.009,location=(0,0,.22))
add_cup(bpy.context.object,water)
for j in range(5):
    drop(.079*cos(j*2*pi/5),-.237,.079*sin(j*2*pi/5),.053,.024,cream)
drop(0,-.26,0,.052,.025,gold)

# A knitted throw drapes over the two separate pairs of knees. Its outer
# edge falls down the front as Yier unfolds it from right to left.
def blanket(spread,lean):
    nx,ny=70,28
    def at(u,v):
        x=1.96-(.19+3.73*spread)*u
        dx=x/(1.96-.16*lean)
        x*=1-.09*lean
        ridge=exp(-((abs(x)-1.16+.18*lean)/.72)**2)
        top=.76+.18*ridge+.043*cos(8*x)
        fold=(1-v)**3.1
        y=-1.61+1.24*v+.04*fold-.048*cos(6*x+2*v)
        z=top-.988*fold+.12*v-.06*dx**6+.035*sin(6*x+v*4)
        z+=.29*sin(pi*spread)*u+.047*sin(pi*v*3)+.032*cos(19*x)*(1-v)+.146*abs(2*u-1)**22*fold
        return (x,y,z)
    verts=[at(i/nx,j/ny) for j in range(ny+1) for i in range(nx+1)]
    faces=[]
    for j in range(ny):
        for i in range(nx):
            k=j*(nx+1)+i
            faces.append((k,k+nx+1,k+nx+2,k+1))
    o=mesh("Throw",verts,faces,cloth)
    for m in (border,cream,gold): o.data.materials.append(m)
    for face in o.data.polygons:
        j,i=divmod(face.index,nx)
        if j in (1,2,24,25,26) or i in (1,68): face.material_index=1
        elif j in (4,23) or (j==8 and i%7==3): face.material_index=2
        elif (i%14-7)**2+(j-14)**2<12: face.material_index=3 if i%14==7 and j==14 else 1
    o.modifiers.new("Hem","SOLIDIFY").thickness=.045
    return o

for stage,count in (("gate",7),("notice",9),("pass",19),("wrap",12),("rest",11),("quiet",6)):
    for i in range(count):
        name=stage+"%02d"%i
        if not selected(name): continue
        u=i/(count-1)
        cup.scale=(0,0,0)
        if stage=="gate":
            pose(yier,9,0)
            p=pose(bubu,0,-.39+.13*u,-.04*u)
            p["Spine"].rotation_euler.x=.12*u
            p["Head"].rotation_euler=(.04+.29*u,-.106*u,-.16+.1*u)
            p["ArmR"].rotation_euler=(-.48*u,.13*u,.1*u)
            eyelids(bubu,ease(.64,1,u))
            render(name)
            continue
        notice=u if stage=="notice" else 1.
        lean=u if stage=="rest" else 0.
        hush=u if stage=="quiet" else 0.
        spread=u if stage=="wrap" else float(stage in ("rest","quiet"))
        sipping=stage=="pass"
        reach=ease(0,.4,u) if sipping else 0.
        catch=ease(.4,.8,u) if sipping else 0.
        drink=ease(.76,1,u) if sipping else 0.
        lift=sin(pi*spread)
        for rig,sign in [(bubu,1),(yier,-1)]:
            brown=rig==bubu
            yaw=sign*(.11 if brown else .42)*notice+(.17 if brown else -.12)*(reach-catch)
            p=pose(rig,-sign*(1.28-.2*lean),yaw*(1-.71*lean-.85*hush),-.16)
            rig.location.y=.106*sign*lean
            tired=notice*(1-.83*reach-.66*spread) if brown else 0.
            p["Spine"].rotation_euler=(-.11+.105*tired,sign*.05*lean,0)
            p["Head"].rotation_euler=(.24*tired+.083*notice-.045*drink,
                sign*(.066*notice+.16*lean),sign*(.16*notice-.17*lean))
            p["Head"].location=(sign*.022*lean,.012,-.066*tired-.045*lean)
            eyelids(rig,max(ease(.55,.9,tired),ease(.7,1,lean),hush,drink if brown else 0.))
            for j,side in [(1,"L"),(-1,"R")]:
                p["Leg"+side].rotation_euler=(-1.22,-j*.08,0)
                p["Leg"+side].location.z=-.07
                arm=p["Arm"+side]
                arm.rotation_euler=(-.79-.23*lean,-j*.16,j*(-.3-.3*lean))
                if j==sign:
                    if sipping:
                        ext=reach-catch
                        arm.rotation_euler=(-.79-.54*ext-(.75*catch+.24*drink if brown else 0),-j*(.16+.64*ext),-j*(.3-.35*ext))
                        arm.scale=(1,1+.42*ext,1+.48*ext)
                    elif stage=="wrap" and not brown:
                        arm.rotation_euler=(-.79-.72*lift,.16+.56*lift,.28)
                    elif brown and lean:
                        arm.rotation_euler=(-.79+.92*lean,-.16-.91*lean,-.12*lean)
                elif sipping and brown:
                    arm.rotation_euler=(-.79-.74*catch-.26*drink,.12,.3+1.18*catch)
        if sipping:
            bpy.context.view_layer.update()
            white=yier.matrix_world@yier.pose.bones["GripR"].head
            cocoa=bubu.matrix_world@bubu.pose.bones["GripL"].head
            a=white+Vector((-.18,-.21,.08))
            b=cocoa+Vector((-.26*catch+.15*(1-catch),-.21-.27*catch-.26*drink,.08+.18*drink))
            cup.location=a.lerp(b,ease(.32,.56,u))
            cup.rotation_euler.x=-drink*.15
            cup.scale=(1,1,1)
            print(name,white,cocoa,cup.location)
        throw=blanket(spread,lean) if spread>0 else None
        # Extra room below the standard frame for the scalloped hem.
        s.render.resolution_x,s.render.resolution_y=576,352
        s.camera.data.ortho_scale=6.94
        s.render.filepath=str(Path(args[0])/(name+".png"))
        bpy.ops.render.render(write_still=True)
        if throw: bpy.data.objects.remove(throw,do_unlink=True)
