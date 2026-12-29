"""Blender 4.5, run on rigs/bubu.blend -- OUTPUT [layer names].
Same paw rig and lighting as the shared breakfast. Only export transparent PNGs.
"""
import bpy, math, runpy, sys
from pathlib import Path
from math import pi, sin, cos
from mathutils import Vector

args = sys.argv[sys.argv.index("--")+1:]
out = Path(args[0])
sys.argv = [sys.argv[0],"--",str(out),"setup_only"]
bpy.context.preferences.view.language = "en_US"
studio = runpy.run_path(str(Path(__file__).with_name("morning.py")))
s,pose,bubu,yier,lids = [studio[k] for k in ("s","pose","bubu","yier","lids")]
def bake(name, w, h, span, elevation=12, focus=1.52):
    if args[1:] and name not in args[1:]: return
    angle=math.radians(elevation)
    s.camera.location=(0,-10*cos(angle),focus+10*sin(angle))
    s.camera.rotation_euler=(pi/2-angle,0,0)
    s.camera.data.ortho_scale=span
    s.render.resolution_x,s.render.resolution_y=w,h
    s.render.filepath=str(out/(name+".png"))
    bpy.ops.render.render(write_still=True)

# One paw reaches over the cart, the other bear watches. Reverse for the other turn.
for brown,sign,name in [(True,1,"bubu"),(False,-1,"yier")]:
    rig,other=(bubu,yier) if brown else (yier,bubu)
    pose(other,9,0)
    for i in range(8):
        for lid in lids: lid.value=float(i==7)
        u=min(6,i)/6
        p=pose(rig,0,sign*(.39-.22*u))
        p["Head"].rotation_euler=(.09+.14*u,sign*(.055-.11*u),sign*(.14-.32*u))
        p["Head"].location.y=.038*u
        p["Spine"].rotation_euler.x=.08*u
        for outer,side in [(True,"R" if brown else "L"),(False,"L" if brown else "R")]:
            arm=p["Arm"+side]
            arm.rotation_euler=(-.48-(1.01 if outer else .61)*u,0,sign*(.41 if outer else -.17)*u)
            arm.location.y=-.16*u
            arm.scale=(1,1+.17*u,1+.31*u)
        bake(name+str(i),400,400,3.52)
for obj in s.objects:
    if obj.type=="MESH": obj.hide_render=True
s.cycles.samples=10
objects=[]
mats={}
def color(c):
    if c not in mats:
        a=bpy.data.materials.new(c)
        a.use_nodes=True
        bs=a.node_tree.nodes.get("Principled BSDF")
        bs.inputs["Base Color"].default_value=[(v/255)**2.2 for v in bytes.fromhex(c)]+[1.]
        bs.inputs["Roughness"].default_value=.46
        mats[c]=a
    return mats[c]
def finish(o,c):
    o.data.materials.append(color(c))
    if o.type=="MESH":
        for f in o.data.polygons: f.use_smooth=True
    objects.append(o)
    return o
def ball(x,y,z,a,b,h,c):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=28,ring_count=18,location=(x,y,z))
    o=bpy.context.object
    o.scale=(a,b,h)
    return finish(o,c)
def tile(x,y,z,a,b,h,r,c):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z))
    o=bpy.context.object
    for v in o.data.vertices: v.co=Vector((v.co.x*a,v.co.y*b,v.co.z*h))
    m=o.modifiers.new("edges","BEVEL")
    m.width=r
    m.segments=5
    m.harden_normals=True
    o.modifiers.new("normals","WEIGHTED_NORMAL")
    return finish(o,c)
def ring(x,y,z,r,w,c):
    bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=w,major_segments=64,minor_segments=12,location=(x,y,z))
    return finish(bpy.context.object,c)
def clear(n=0):
    for o in objects[n:]: bpy.data.objects.remove(o,do_unlink=True)
    del objects[n:]
mint="2A9D8E"
pale="90DEC5"
red="E34A31"
cream="FFF1D4"
gold="FFAF24"
wood="B96737"
honey="EDAA5C"
dark="543329"
def flower(x,y,z,r):
    for i in range(5):
        t=2*pi*i/5
        ball(x+r*cos(t),y,z+r*sin(t),r*.74,r*.35,r*.74,cream)
    ball(x,y-.014,z,r*.72,r*.38,r*.72,gold)
def food(k,x,y,z,r):
    if k==0:
        for i in range(5):
            t=2*pi*i/5
            ball(x+.14*r*cos(t),y+.14*r*sin(t),z,.81*r,.81*r,.81*r,"ED3925")
            ball(x+.24*r*cos(t),y+.24*r*sin(t),z+.76*r,.39*r,.14*r,.067*r,"53973A").rotation_euler.z=t
        ball(x,y,z+.85*r,.086*r,.08*r,.21*r,"3E842C").rotation_euler.y=.4
    elif k==1:
        ball(x,y,z,.52*r,.54*r,1.03*r,gold)
        for j in range(7):
            for i in range(10):
                t=2*pi*i/10
                a=(.48-.003*(j-2)**2)*r
                ball(x+a*cos(t),y+a*sin(t),z+(.245*j-.72)*r,.164*r,.17*r,.16*r,"FFCE42" if (i+j)%3 else "FFB418")
        for side in [-1,1]:
            ball(x+side*.44*r,y-.16*r,z-.52*r,.24*r,.5*r,.82*r,"72AD3D").rotation_euler.y=side*.5
    elif k==2:
        ball(x,y,z-.24*r,.45*r,.45*r,.68*r,cream)
        ball(x,y,z+.18*r,.96*r,.96*r,.31*r,"FFE3AE")
        ball(x,y,z+.42*r,r,r,.56*r,"994724")
        for j in [-1,1]:
            ball(x,y,z+.968*r,.6*r,.065*r,.06*r,"FFCD84").rotation_euler.z=j*.72
    else:
        tile(x,y,z,1.56*r,1.32*r,1.28*r,.16*r,"FFF2C7")
        for j in range(3):
            ring(x+(j-1)*r*.22,y+(.12 if j%2 else -.12)*r,z+.67*r,.107*r,.04*r,"6DB14A")
for k,name in enumerate(["tomato","corn","mushroom","tofu"]):
    if args[1:] and not {name,"crate"+str(k)}.intersection(args[1:]): continue
    food(k,0,0,0,1)
    bake(name,232,232,2.65,25,0)
    clear()
    for row in range(2):
        for col in range(3):
            food(k,(col-1)*.86,(row-.5)*.76,.72+.12*row,.44)
    for side in [-1,1]:
        tile(0,side*.91,.4,3,.12,.72,.056,wood)
        tile(0,side*.92,.77,3.1,.16,.1,.045,honey)
        tile(1.43*side,0,.42,.15,1.93,.79,.06,honey)
        tile(1.29*side,-.99,.43,.13,.09,.75,.032,honey)
    tile(0,0,.1,2.91,1.72,.14,.06,wood)
    tile(0,-1,.4,.91,.09,.46,.045,mint)
    flower(0,-1.05,.41,.106)
    bake("crate"+str(k),360,228,3.52,22,.63)
    clear()
# A small wheeled grocery cart. The lip is composited over both picks.
for side in [-1,1]:
    for y in [-.61,.61]:
        ball(side*.91,y,.24,.203,.119,.203,dark)
        ball(side*.91,y-.10,.24,.111,.058,.111,"EEA748")
    tile(side*1.24,0,.93,.14,1.44,1.1,.055,mint)
tile(0,0,.47,2.58,1.42,.21,.091,mint)
tile(0,.66,.95,2.56,.13,1.09,.06,mint)
tile(0,.65,1.54,2.83,.22,.19,.082,pale)
for x in (-1.12,1.12):
    tile(x,.56,1.71,.12,.14,.64,.051,"B3C6BA")
tile(0,.56,2,2.5,.25,.19,.08,"EF8546")
bake("cart",396,294,3.36,18,1.04)
clear()
tile(0,-.72,.61,2.57,.14,.34,.068,mint)
for j in range(-6,7): tile(j*.204,-.72,1.02,.102,.115,.92,.05,mint)
tile(0,-.72,1.48,2.79,.2,.17,.073,pale)
tile(0,-.811,1.02,.84,.12,.63,.06,"F08B42")
flower(0,-.88,1.03,.15)
bake("lip",396,294,3.36,18,1.04)
clear()
for y in [-.32,.32]:
    ring(0,y,1.21,.39,.057,wood).rotation_euler.x=pi/2
tile(0,0,.59,1.42,.83,1.18,.11,"E28B3E")
tile(0,0,1.14,1.47,.91,.13,.059,"FFC471")
flower(0,-.43,.63,.176)
bake("bag",270,270,1.99,12,.78)
clear()
tile(0,0,.25,3.56,2.31,.4,.18,wood)
tile(0,0,.44,3.55,2.3,.21,.09,honey)
for y in [-.8,-.4,0,.4,.8]:
    tile(0,y,.544,3.2,.018,.012,.005,"D38148")
bake("board",416,228,3.98,29,.33)
clear()
tile(0,0,.22,3.4,2.65,.4,.18,"376D6C")
tile(0,0,.39,3.33,2.57,.18,.07,"64ACA0")
ball(.93,-1.33,.25,.18,.105,.18,gold)
def vessel(radius,depth,tint):
    shell=ball(0,0,1.225,radius,radius,depth,tint)
    for vertex in shell.data.vertices:
        vertex.co.z=min(0,vertex.co.z)
vessel(1.47,.92,"CE3A25")
for side in [-1,1]:
    ring(1.47*side,0,1.19,.32,.093,red).scale.y=1.24
ring(0,0,1.27,1.37,.087,"FF7041")
ring(0,0,1.27,1.28,.051,cream)
flower(0,-1.406,.94,.134)
def garnish(prefix):
    base=len(objects)
    for a,b in [(0,2),(0,3),(1,2),(1,3)]:
        name=prefix+"%d%d"%(a,b)
        if args[1:] and name not in args[1:]: continue
        ball(0,0,1.245,1.287,1.287,.083,["F06A23","FFCB53"][a])
        for i in range(7):
            t=i*2*pi/7
            x,y=.84*cos(t),.84*sin(t)
            if i%2==0: food(b,x,y,1.363,.262)
            elif a==0:
                ball(x,y,1.38,.336,.227,.166,"E93224").rotation_euler.z=t
                ball(x,y,1.5,.214,.133,.059,"FF9154").rotation_euler.z=t
            else:
                for j in range(4):
                    ball(x+.126*cos(j*pi/2),y+.126*sin(j*pi/2),1.396,.122,.127,.12,"FFB413")
        for i in range(5):
            t=i*2*pi/5
            ball(.23*cos(t),.23*sin(t),1.45,.27,.116,.05,"60AA4D").rotation_euler.z=t
        if prefix=="soup": bake(name,456,344,4.21,28,.94)
        else: bake(name,188,162,3.64,36,1.02)
        clear(base)
garnish("soup")
ball(0,0,1.245,1.287,1.287,.083,"FFCF71")
bake("broth",456,344,4.21,28,.94)
clear()
# Two small porcelain bowls at the table, with the same ingredients as the pot.
ball(0,0,.18,1.57,1.57,.15,mint)
ball(0,0,.28,1.49,1.49,.14,pale)
vessel(1.39,.86,cream)
ring(0,0,1.25,1.34,.084,cream)
ring(0,0,1.1,1.373,.046,honey)
flower(0,-1.32,.864,.14)
garnish("bowl")
clear()
tile(0,0,0,.15,.14,2.33,.069,"B96930")
ball(0,0,-1.01,.284,.19,.422,wood)
bake("spoon",100,336,3.22,5,-.1)
