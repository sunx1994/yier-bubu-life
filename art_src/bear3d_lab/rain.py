"""Blender 4.5. Run on a copy of the morning Bubu rig next to Yier.
Pass -- OUTPUT [sprite names]. No changes to either rig on disk.
"""
from pathlib import Path
import bpy, math, sys, runpy
from mathutils import Vector
from math import pi, sin, cos
opts=sys.argv[sys.argv.index("--")+1:]
out=Path(opts[0])
sys.argv=[sys.argv[0],"--",str(out),"none"]
bpy.context.preferences.view.language="en_US"
studio=runpy.run_path(str(Path(__file__).with_name("morning.py")))
s,pose,yier,bubu,lids=[studio[k] for k in ["s","pose","yier","bubu","lids"]]
s.render.resolution_x,s.render.resolution_y=608,480
s.camera.data.ortho_scale=7.17
s.camera.location=(0,-10,3.53)
s.camera.rotation_euler=(pi/2-.122,0,0)
s.cycles.samples=6
def bake(name):
    if opts[1:] and name not in opts[1:]: return
    s.render.filepath=str(out/(name+".png"))
    bpy.ops.render.render(write_still=True)

def material(name,color):
    a=bpy.data.materials.new(name)
    a.use_nodes=True
    a.node_tree.nodes.get('Principled BSDF').inputs["Base Color"].default_value=(*color,1.)
    return a
gold=material("Mango",(1.,.48,.022))
orange=material("Apricot",(1.,.283,.019))
custard=material("Amber",(1.,.66,.065))
vanilla=material("Ivory",(1.,.89,.59))
wood=material("Cinnamon",(.34,.114,.042))
metal=material("Brass",(.69,.38,.13))
aqua=material("Aqua",(.16,.68,.56))
def parent(name):
    node=bpy.data.objects.new(name,None)
    s.collection.objects.link(node)
    return node
umbrella=parent("Canopy")
def finish(o,mat,p):
    o.parent=p
    o.data.materials.append(mat)
    if o.type=="MESH":
        for f in o.data.polygons: f.use_smooth=True
    return o
def ball(pos,rad,mat,p=umbrella):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=15,location=pos)
    o=bpy.context.object
    o.scale=rad
    return finish(o,mat,p)
def pipe(points,w,mat,p=umbrella):
    a=bpy.data.curves.new("Thread","CURVE")
    a.dimensions="3D"
    a.bevel_depth=w
    a.bevel_resolution=3
    f=a.splines.new('POLY')
    f.points.add(len(points)-1)
    for v,pt in zip(f.points,points): v.co=(*pt,1)
    o=bpy.data.objects.new("Thread",a)
    s.collection.objects.link(o)
    return finish(o,mat,p)
def panel(verts,faces,mat,p=umbrella):
    a=bpy.data.meshes.new("Fabric")
    a.from_pydata(verts,[],faces)
    o=bpy.data.objects.new("Fabric",a)
    s.collection.objects.link(o)
    return finish(o,mat,p)
def grid(h,w):
    return [(k,k+1,k+1+w,k+w) for k in range((h-1)*w) if k%w!=w-1]
# The shaft is parented to the gripping paw. Each gore curves at its hem.
pipe([(0,0,-.29),(0,0,3.76)],.035,metal)
pipe([(0,0,.185),(0,0,-.255)]+[(.14*(1-cos(t*pi/20)),0,-.255-.14*sin(t*pi/20)) for t in range(21)],.061,wood)
ball((.28,0,-.25),(.063,)*3,wood)
ball((0,0,3.77),(.106,.106,.145),wood)
ball((0,0,3.69),(.21,.21,.073),custard)
for g in range(10):
    def spot(t,v):
        angle=(g+v)*pi/5
        radius=3.04*t*(1-.032*sin(pi*v)*t**3)
        z=3.69-1.14*t*t-.10*t+.14*sin(v*pi)*t**4
        return (radius*cos(angle),radius*sin(angle),z)
    vs=[spot(max(.005,i/18),j/16) for i in range(19) for j in range(17)]
    o=panel(vs,grid(19,17),[gold,custard,gold,orange,custard][g%5])
    o.visible_shadow=False
    pipe([spot(1.,j/22) for j in range(23)],.026,vanilla)
    pipe([spot(.955,j/22) for j in range(23)],.011,vanilla)
    pipe([spot(i/20,0.) for i in range(21)],.014,orange)
    ball(spot(1.,0.),(.057,)*3,wood)
    for v in [.29,.5,.71]:
        ball(spot(.856,v),(.046,.046,.046),vanilla)
def smile(u):
    for lid in lids: lid.value=u
def pair(frame,a=None,solo=False):
    step=cos(a) if a is not None else 0
    lift=.05*abs(sin(a)) if a is not None else 0
    smile(1 if frame=="lean" else 0)
    for r,side in [(yier,-1),(bubu,1)]:
        white=r==yier
        yaw=(.63 if white else .46) if a is not None else (.46 if white else -.39)
        if solo: yaw=.66
        x=side*1.015 if not solo else (-.39 if white else 12)
        p=pose(r,x,yaw,lift)
        r.location.y=-.16 if white else .03
        p["Head"].rotation_euler=(.06,-side*.074 if frame!="lean" else -side*.16,-.15 if a is not None else 0.)
        p["Spine"].rotation_euler=(-.027,.027*step,0)
        for j,key in [(1,"L"),(-1,"R")]:
            p["Leg"+key].rotation_euler.x=j*step*(.55 if white else -.57)
            p["Arm"+key].rotation_euler.x=-j*step*(.36 if white else -.36)
        if white:
            p["ArmL"].rotation_euler=(-1.1,-.71,-.07)
            p["ArmL"].scale=(1,1.25,1.26)
        else:
            p["ArmR"].rotation_euler=(-.91,.61,0)
            p["ArmR"].scale=(1,1.12,1.14)
    bpy.context.view_layer.update()
    hand=yier.matrix_world@yier.pose.bones["GripL"].head
    umbrella.location=hand+Vector((.01,.01,0))
    umbrella.rotation_euler=(-.17,.084 if not solo else -.08,.06)
    if solo: umbrella.scale=(.79,.79,1)
    else: umbrella.scale=(1,1,1)
    print("rain",frame,hand)
    bake(frame)
pair("stand")
pair("lean")
for i in range(8): pair("step%d"%i,i*pi/4)
pair("solo",solo=True)
for i in range(8): pair("walk%d"%i,i*pi/4,True)
for ob in s.objects:
    if ob.parent==umbrella: ob.hide_render=True
s.camera.data.ortho_scale=5.62
s.camera.location.z=2.72
s.render.resolution_x,s.render.resolution_y=646,504
towel=parent("Cloth")
def cloth(u,v):
    return ((u-.5)*.86,-.07*sin(u*5*pi)-.105*sin(pi*v),.26-.93*v+.05*sin(2*pi*u)-.045*sin(3*pi*u)*v)
o=panel([cloth(j/40,i/18) for i in range(19) for j in range(41)],grid(19,41),aqua,towel)
o.modifiers.new("Linen","SOLIDIFY").thickness=.048
for v in [0.,.83,.91,1.]:
    pipe([cloth(j/40,v) for j in range(41)],.017 if v<.9 else .024,vanilla,towel)
for i in range(11):
    t=i/10
    lift=studio["ease"](0,.64,t)
    dab=sin(3*pi*t)*lift
    smile(studio["ease"](.41,.69,t))
    a=pose(yier,-1.072,.61)
    a["Head"].rotation_euler=(.06+.098*lift,.13*lift,.03)
    a["Spine"].rotation_euler.x=-.03*lift
    b=pose(bubu,1.122,-.92)
    b["Head"].rotation_euler=(.066,.07+.055*lift,.18)
    b["ArmR"].rotation_euler=(-.63-1.08*lift+.14*dab, .05,-.13)
    b["ArmR"].scale=(1.,1.+.55*lift,1.+.91*lift)
    b["ArmR"].location=(-.04,-.14*lift,.36*lift)
    bpy.context.view_layer.update()
    paw=bubu.matrix_world@bubu.pose.bones["GripR"].head
    towel.location=paw+Vector((-.16,-.28-.53*lift,.14-.18*lift+.02*dab))
    towel.rotation_euler=(.1,-.25+.16*dab,.11)
    bake("wipe%d"%i)
