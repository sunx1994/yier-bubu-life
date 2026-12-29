"""Bake aligned transparent 2D lunch layers. Blender 4.5 -b -P ... -- OUTPUT."""
import math as m
from pathlib import Path
import bpy, sys
from mathutils import Vector

out = Path(sys.argv[sys.argv.index("--")+1])
out.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.engine="CYCLES"
s.cycles.samples=12
s.cycles.max_bounces=4
s.cycles.use_denoising=True
s.render.resolution_x=900
s.render.resolution_y=690
s.render.resolution_percentage=100
s.render.film_transparent=True
s.view_settings.view_transform="AgX"
s.view_settings.look="AgX - Medium High Contrast"
s.world=bpy.data.worlds.new("Soft fill")
s.world.color=(.65,.59,.55)
def aim(obj):
    obj.rotation_euler=(Vector((0,0,.49))-obj.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(.66,-6,10.4))
s.camera=bpy.context.object
s.camera.data.type="ORTHO"
s.camera.data.ortho_scale=7.2
aim(s.camera)
for pos,energy,size,col in [((-4,-4,8),730,5,(1,.89,.76)),((4,4,6),510,4,(1,.94,.84))]:
    bpy.ops.object.light_add(type="AREA",location=pos)
    obj=bpy.context.object
    obj.data.energy=energy
    obj.data.size=size
    obj.data.color=col
    aim(obj)
mats={}
def mat(hexcode):
    if hexcode not in mats:
        a=bpy.data.materials.new(hexcode)
        a.use_nodes=True
        p=a.node_tree.nodes.get("Principled BSDF")
        p.inputs["Base Color"].default_value=[(v/255)**2.2 for v in bytes.fromhex(hexcode)]+[1]
        p.inputs["Roughness"].default_value=.38
        mats[hexcode]=a
    return mats[hexcode]
group=[]
def finish(o,c):
    o.data.materials.append(mat(c))
    for f in o.data.polygons: f.use_smooth=True
    group.append(o)
    return o
def ball(x,y,z,a,b,h,c):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=20, location=(x,y,z))
    o=bpy.context.object
    o.scale=(a,b,h)
    return finish(o,c)
def tile(x,y,z,w,d,h,r,c):
    verts=[]
    for zz in [-h/2,h/2]:
        for i,(sx,sy) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
            for j in range(9):
                t=(i+j/8)*m.pi*.5
                verts.append((sx*(w/2-r)+r*m.cos(t),sy*(d/2-r)+r*m.sin(t),zz))
    n=len(verts)//2
    f=[tuple(reversed(range(n))),tuple(range(n,n*2))]
    f.extend((i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n))
    mesh=bpy.data.meshes.new("soft")
    mesh.from_pydata(verts,[],f)
    o=bpy.data.objects.new("piece",mesh)
    s.collection.objects.link(o)
    o.location=x,y,z
    mod=o.modifiers.new("rounded","BEVEL")
    mod.width=min(h*.42,.086,r*.85)
    mod.segments=5
    mod.harden_normals=True
    o.modifiers.new("soft normals","WEIGHTED_NORMAL")
    return finish(o,c)
def bake(name):
    s.render.filepath=str(out/(name+".png"))
    bpy.ops.render.render(write_still=True)
def clear_from(i):
    for o in group[i:]: bpy.data.objects.remove(o,do_unlink=True)
    del group[i:]
red="DE5949"
cream="FFE6B8"
dark="482921"
mint="41998B"
tile(0,0,.42,6.12,4.02,.84,.72,red)
tile(0,0,.82,6.18,4.08,.18,.74,"F78454")
tile(0,0,.912,5.98,3.88,.11,.66,cream)
tile(-1.17,0,.969,3.38,3.6,.045,.55,"D69A62")
tile(1.73,0,.969,2.22,3.6,.045,.55,"D69A62")
bake("tray")
def face(x,y,z,k,ears,fur):
    for sign in (-1,1):
        ball(x+.79*sign*k,y+.67*k,z,.32*k,.32*k,.18,ears)
    ball(x,y,z,1.12*k,.98*k,.34,fur)
    for sign in (-1,1):
        ball(x+.445*sign*k,y-.15*k,z+.312,.085*k,.105*k,.05,dark)
        ball(x+.68*sign*k,y-.32*k,z+.248,.145*k,.094*k,.038,"F68576")
        ball(x+.074*sign*k,y-.253*k,z+.34,.093*k,.06*k,.035,dark)
        ball(x+.074*sign*k,y-.22*k,z+.361,.061*k,.036*k,.021,fur)
    ball(x,y-.145*k,z+.34,.077*k,.049*k,.024,dark)
def leaves(x,y,z,k):
    for i in range(5):
        t=i*m.pi*.4
        ball(x+k*.2*m.cos(t),y+k*.2*m.sin(t),z,.24*k,.25*k,.22*k,"74AE44")
    ball(x,y,z+.17*k,.28*k,.27*k,.21*k,"8BC342")
def strawberry(x,y,z):
    fruit=ball(x,y,z,.414,.485,.359,"F83846")
    for v in fruit.data.vertices:
        v.co.x*=1+.32*v.co.y
        v.co.z*=1+.32*v.co.y
    for j in range(3):
        for i in range(3):
            dx=(i-1)*.19+(j%2)*.055
            dy=(j-1)*.21-.069
            r=1+.32*dy/.485
            h=m.sqrt(1-(dx/(.414*r))**2-(dy/.485)**2)*.359*r
            ball(x+dx,y+dy,z+h,.024,.042,.024,"FFDD7E")
    for i in range(3):
        ball(x+.115*(i-1),y+.307,z+.27,.077,.189,.034,"6C9322").rotation_euler.z=(i-1)*.86
def berry(x,y,z,k):
    ball(x,y,z,.34*k,.34*k,.29*k,"E63827")
    for i in range(5):
        t=i*m.pi*.4
        ball(x+.105*k*m.cos(t),y+.105*k*m.sin(t),z+.28*k,.13*k,.052*k,.035*k,"558632").rotation_euler.z=t
base=len(group)
for recipe in ["egg","toast"]:
    for x,y in [(-2.32,1.24),(-1.54,1.26),(-.64,1.24),(.03,1.15),(-2.39,-1.19),(-.04,-1.11),(-1.45,-1.32),(-.75,-1.3)]:
        leaves(x,y,1.06,.97)
    if recipe=="toast":
        tile(-1.16,0,1.16,2.7,2.59,.31,.49,"BE612F")
        tile(-1.16,0,1.32,2.57,2.48,.2,.45,"FFD581")
    face(-1.16,-.1,1.33 if recipe=="egg" else 1.45,1.18 if recipe=="egg" else .93,dark,"FFF8DD" if recipe=="egg" else "B96B38")
    bake(recipe+"_bear")
    for i in range(3):
        tile(1.14+i*.585,1.18,1.22,.56,1.02,.49,.2,"FFB121").rotation_euler.z=-.14
        tile(1.14+i*.585,1.18,1.47,.22,.91,.047,.095,"FFD958").rotation_euler.z=-.14
    leaves(2.34,-.05,1.17,1.15)
    leaves(2.33,-1.025,1.23,1.18)
    berry(2.39,.41,1.49,.93)
    berry(1.91,-1.34,1.37,.88)
    if recipe=="egg":
        for i in range(7):
            t=2*m.pi*i/7
            ball(1.46+.375*m.cos(t),-.48+.59*m.sin(t),1.19,.42,.49,.16,"FFFAE7")
        ball(1.45,-.46,1.39,.49,.56,.27,"FF9C09")
    else:
        for i,y in enumerate([.25,-.59,-1.231]):
            strawberry(1.255+.13*(i%2),y,1.39+.038*i)
        leaves(1.18,-1.35,1.18,.85)
    bake(recipe)
    clear_from(base)
tile(0,0,1.05,6.27,4.17,.43,.75,red)
tile(0,0,1.24,6.19,4.09,.23,.71,"F88C68")
tile(0,0,1.355,5.76,3.66,.055,.58,cream)
tile(0,0,1.382,5.66,3.56,.06,.55,"F88566")
tile(1.54,0,.83,.59,4.24,1.59,.16,mint)
for i in (-1,1): tile(1.54+.2*i,0,1.63,.036,4.08,.023,.01,"ACDAC0")
tile(1.54,0,1.655,.91,.96,.19,.32,cream)
ball(1.54,-.1,1.772,.196,.16,.04,red)
for i in range(3):
    ball(1.54+.174*(i-1),.127-.054*abs(i-1),1.772,.074,.091,.04,red)
face(-.776,0,1.42,.95,dark,"FFF3DA")
bake("closed")
