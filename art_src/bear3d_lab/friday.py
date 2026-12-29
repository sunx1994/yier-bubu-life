"""Blender 4.5. Use a copy of rigs/bubu.blend with yier.blend next to it.
-- OUTPUT [frame names]. Same rig, materials and orthographic studio as home.
"""
from pathlib import Path
from math import sin,cos,pi
from mathutils import Vector
import bpy, sys, runpy, random

args=sys.argv[sys.argv.index("--")+1:]
sys.argv=[sys.argv[0],"--",args[0],"setup_only"]
bpy.context.preferences.view.language="en_US"
studio=runpy.run_path(str(Path(__file__).with_name("morning.py")))
s,pose,bubu,yier,ease=[studio[k] for k in ("s","pose","bubu","yier","ease")]
def material(name,c):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value=(*c,1.)
    bs.inputs["Roughness"].default_value=.69
    return m

def finish(o,m):
    o.data.materials.append(m)
    for p in o.data.polygons: p.use_smooth=True
    return o
def soft(at,size,r,m):
    bpy.ops.mesh.primitive_cube_add(size=1,location=at)
    o=finish(bpy.context.object,m)
    o.dimensions=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    mod=o.modifiers.new("Round","BEVEL")
    mod.width,mod.segments=r,6
    o.modifiers.new("Soft","WEIGHTED_NORMAL")
    return o
def ball(at,r,m):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14,ring_count=10,location=at)
    o=finish(bpy.context.object,m)
    o.scale=r
    return o
def ring(at,r,m):
    bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=.029,location=at)
    return finish(bpy.context.object,m)
def group(name):
    o=bpy.data.objects.new(name,None)
    s.collection.objects.link(o)
    return o
red=material("Poppy",(.63,.046,.071))
wine=material("Velvet",(.29,.013,.037))
trim=material("Piping",(.92,.16,.135))
stripe=material("Candy",(.87,.054,.034))
cream=material("Paper",(1,.84,.61))
gold=material("Brass",(.86,.42,.067))
corn=[material("Salt",(1,.867,.505)),material("Butter",(1,.65,.196)),material("Caramel",(.83,.39,.086))]
seats=group("Row B")
for i in [-1,1]:
    x=1.36*i
    soft((x,1.,.72),(2.65,.91,3.34),.40,wine).parent=seats
    soft((x,.74,.78),(2.54,.66,3.15),.32,trim).parent=seats
    soft((x,.63,.78),(2.49,.68,3.09),.32,red).parent=seats
    soft((x,-.48,-.35),(2.56,2.5,.56),.26,red).parent=seats
    soft((x,-.48,-.63),(2.56,2.5,.42),.2,wine).parent=seats
    soft((i*2.68,-.54,.11),(.5,2.58,1.5),.245,wine).parent=seats
    soft((i*2.68,-.56,.74),(.47,2.54,.33),.16,red).parent=seats
    ring((i*2.68,-1.39,.91),.15,gold).parent=seats
    ball((i*2.68,-1.39,.904),(.139,.139,.018),wine).parent=seats
soft((0,-.61,-.29),(.42,2.47,1.01),.202,wine).parent=seats
soft((0,-.65,.135),(.43,2.43,.25),.124,red).parent=seats

rng=random.Random(19)
def kernel(at,k):
    a=group("Pop")
    a.location=at
    a.scale=(k,)*3
    a.rotation_euler=(rng.random(),rng.random(),rng.random()*pi)
    for u in [0,2.094,4.19]:
        ball((.046*cos(u),.046*sin(u),.013),(.080,.074,.079),rng.choice(corn[:2])).parent=a
    ball((0,0,.079),(.056,.05,.047),corn[2]).parent=a
    return a
bucket=group("Popcorn")
bucket.location=(0,-.57,-.35)
bpy.ops.mesh.primitive_cone_add(vertices=64,radius1=.345,radius2=.478,depth=.77,location=(0,-1.33,1.117))
o=finish(bpy.context.object,stripe)
o.data.materials.append(cream)
for p in o.data.polygons:
    if len(p.vertices)==4: p.material_index=p.index//4%2
o.parent=bucket
for z,r in [(.75,.35),(1.48,.48)]: ring((0,-1.33,z),r,cream).parent=bucket
for row,n in enumerate([11,7,3]):
    for i in range(n):
        a=i*2*pi/n+.24*row
        d=.37-.129*row
        kernel((cos(a)*d,-1.33+sin(a)*d,1.52+.09*row+rng.uniform(-.04,.04)),rng.uniform(.81,1.16)).parent=bucket
ball((0,-1.781,1.14),(.239,.06,.225),gold).parent=bucket
ball((0,-1.793,1.14),(.207,.064,.199),cream).parent=bucket
for x in [-.06,.06]: ball((x,-1.847,1.164),(.074,.026,.075),stripe).parent=bucket
ball((0,-1.847,1.106),(.09,.028,.063),stripe).parent=bucket
puff=kernel((0,0,0),1.45)
stub=group("Admit two")
soft((0,0,0),(.99,.063,.48),.029,cream).parent=stub
for j in [-1,1]: soft((j*.398,-.037,0),(.16,.024,.47),.011,red).parent=stub
for z in [-.12,-.06]: soft((0,-.037,z),(.46,.026,.021),.009,gold).parent=stub
for j in [-1,1]: ball((j*.039,-.043,.093),(.063,.032,.065),stripe).parent=stub
ball((0,-.043,.048),(.058,.038,.053),stripe).parent=stub
def blink(rig,f):
    for ob in s.objects:
        if ob.name.split(".")[0]=="Body" and ob.find_armature()==rig:
            ob.data.shape_keys.key_blocks["Smile"].value=f
def show(g,k):
    g.scale=(k,k,k)
for arc,n in [("watch",5),("plain",5),("give",21),("take",21),("stub",9)]:
    for i in range(n):
        name=arc+"%02d"%i
        if len(args)>1 and name not in args[1:]: continue
        u=i/(n-1)
        home=arc=="stub"
        share=arc in ("give","take")
        show(seats,0 if home else 1)
        show(bucket,0 if arc=="plain" or home else .76)
        show(stub,1 if home else 0)
        show(puff,0)
        turn=(ease(0,.27,u)*(1-ease(.78,1,u))) if share else u
        for rig,sg in [(bubu,1),(yier,-1)]:
            giver=(rig==yier)==(arc=="give")
            pull=ease(0,.22,u)*(1-ease(.42,.66,u)) if giver else ease(.25,.44,u)*(1-ease(.44,.64,u))
            eat=0. if giver else ease(.431,.665,u)*(1-ease(.735,.896,u))
            if not share: pull,eat=0.,0.
            smile=ease(.46 if giver else .593,.689,u)*(1-ease(.81,1.,u)) if share else ease(.61,1,u)
            yaw=(.024+.29*turn)*sg
            p=pose(rig,-sg*(1.28-.115*turn),yaw,-.16)
            rig.location.y=-.10 if not home else 0
            p["Spine"].rotation_euler.x=-.095+.147*pull
            p["Head"].rotation_euler=(.06+.065*pull-.085*smile,sg*.13*turn,sg*.218*turn)
            p["Head"].location.z=-.054*pull
            blink(rig,smile)
            for j,side in [(1,"L"),(-1,"R")]:
                p["Leg"+side].rotation_euler=(-1.22,-j*.08,0)
                p["Leg"+side].location.z=-.07
                arm=p["Arm"+side]
                arm.rotation_euler=(-.86,-j*.13,-j*.16)
                if j==sg:
                    arm.rotation_euler=(-.86-.94*pull-1.15*eat,-j*(.13+.61*pull-.13*eat),-j*(.16-.17*pull+.46*eat))
                    arm.scale=(1,1+.42*pull+.37*eat,1+.4*pull+.28*eat)
                    if home: arm.rotation_euler=(-1.26-.25*u,-j*.38,-j*.08)
        bpy.context.view_layer.update()
        if share:
            # Aim the two inner paws at the same popcorn kernel at handoff.
            for rig,side,sg in [(bubu,"L",1),(yier,"R",-1)]:
                giver=(rig==yier)==(arc=="give")
                arm=rig.pose.bones["Arm"+side]
                wrist=rig.pose.bones["Grip"+side]
                current=rig.matrix_world@wrist.head
                meet=Vector((-sg*.203,-1.13,1.28))
                if giver:
                    target=Vector((-sg*.351,-1.265,.987)).lerp(meet,ease(.213,.391,u))
                    weight=ease(0,.21,u)*(1-ease(.45,.649,u))
                else:
                    target=meet.lerp(Vector((-sg*.803,-1.23,1.54 if sg==1 else 1.436)),ease(.45,.65,u))
                    weight=ease(.225,.414,u)*(1-ease(.736,.929,u))
                if not weight: continue
                m=arm.parent.matrix@arm.parent.bone.matrix_local.inverted()@arm.bone.matrix_local
                local=(rig.matrix_world@m).inverted()@current.lerp(target,weight)
                length=max(1.,min(1.52,local.length/.49))
                arm.scale=(1,length,length)
                rest=Vector((sg*.099,-.211*length,-.429*length))
                arm.rotation_mode="QUATERNION"
                arm.rotation_quaternion=rest.rotation_difference(local)
                arm.location=local-local.normalized()*rest.length
            bpy.context.view_layer.update()
        left=bubu.matrix_world@bubu.pose.bones["GripL"].head
        right=yier.matrix_world@yier.pose.bones["GripR"].head
        if share:
            a,b=(right,left) if arc=="give" else (left,right)
            puff.location=a.lerp(b,ease(.365,.462,u))+Vector((0,-.24,.174+.106*sin(pi*ease(.19,.584,u))))
            show(puff,1.4*ease(.135,.23,u)*(1-ease(.65,.72,u)))
            print(name,a,b,puff.location,flush=True)
        if home:
            stub.location=(left+right)/2+Vector((0,-.13,.033))
            stub.rotation_euler=(0,.07-.14*u,.06)
        s.render.resolution_x,s.render.resolution_y=(576,352) if home else (824,502)
        s.camera.data.ortho_scale=6.94 if home else 7.36
        s.render.filepath=str(Path(args[0])/(name+".png"))
        bpy.ops.render.render(write_still=True)
