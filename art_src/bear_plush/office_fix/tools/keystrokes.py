"""Work only: match the desk to the 320 sprite camera and key the forepaws on the keycaps."""
import bpy,sys,math
from mathutils import Matrix,Vector,Euler,Quaternion
from math import pi,cos,sin,sqrt
from pathlib import Path
P=Path(__file__).resolve().parents[1]
s=bpy.context.scene
s.frame_set(4)
O=bpy.data.objects
root=O['Panda'];head=O['Head'];body=O['Suit']
arms=[O['Sleeve -1'],O['Sleeve 1']]
home={o:(o.location.copy(),o.rotation_euler.to_quaternion(),o.scale.copy()) for o in [body,head,*arms]}
rest=[next(o for o in arm.children if o.name.startswith('Paw')).matrix_world.translation.copy() for arm in arms]
s.frame_set(16)
for ob in list(s.objects):
    ob.animation_data_clear()
for ob in list(s.objects):
    if ob.hide_render:
        bpy.data.objects.remove(ob,do_unlink=True)
s.timeline_markers.clear()
with bpy.data.libraries.load(str(P.parents[1]/'office.blend'),link=False) as (source,out):
    out.collections=['Desk']
    out.objects=['Camera']
desk=out.collections[0];oldcam=out.objects[0]
s.collection.children.link(desk)
s.collection.objects.link(oldcam)
bpy.context.view_layer.update()
cam=s.camera
px=237/cam.data.ortho_scale
A=cam.matrix_world.to_3x3()
B=oldcam.matrix_world.to_3x3()
R=A@B.inverted()
def align(world):
    q=oldcam.matrix_world.inverted()@Vector(world)
    loc=Vector((640,360,0))+Vector((q.x,-q.y,0))*(1280/oldcam.data.ortho_scale)
    dye=(q.z-(oldcam.matrix_world.inverted()@Vector((5.279,2.589,1.1595))).z)*1280/oldcam.data.ortho_scale
    return cam.matrix_world.translation+A@Vector(((loc.x-657)/px,(448-140*237/320-loc.y)/px,-8.24+dye/px))
def pixel(v):
    q=cam.matrix_world.inverted()@v
    return round(657+px*q.x,2),round(448-140*237/320-px*q.y,2)
S=(1280/oldcam.data.ortho_scale)/px
plane=align((5.279,2.589,1.1595))
normal=R@Vector((0,0,1))
print("plane",plane,normal,"pixel",pixel(plane),flush=True)
for ob in desk.objects:
    mw=ob.matrix_world.copy()
    T=(R@mw.to_3x3()).to_4x4()
    T.translation=align(mw.translation)
    ob.matrix_world=T@Matrix.Diagonal((S,S,S,1))
    ob.is_holdout=True
    ob.visible_shadow=False;ob.visible_diffuse=False;ob.visible_glossy=False
    ob.hide_select=True;ob.hide_set(True)
oldcam.hide_set(True)
armdata=[]
for arm in arms:
    paw=next(ob for ob in arm.children if ob.name.startswith('Paw'))
    armdata.append((arm,paw,[(o,o.location.copy(),o.scale.copy()) for o in arm.children]))
limits=[]
def reach(index,press,offset,amount):
    i=index*2-1
    arm,paw,orig=armdata[index]
    # Two physical rows and separate columns on the same laptop, local to the office master.
    key=align((5.231,2.283+.068*(.08+5*index),1.1595))
    a=home[arm][0].lerp(Vector((i*.339,-.421,.88)),amount)
    arm.location=a
    goal=key+normal*(.16+.051*(1-press))+(R@Vector((.017*offset,.012*i*offset,0)))
    if amount<1:
        goal=rest[index].lerp(goal,amount)+normal*(.12*sin(pi*amount))
    for it in range(3 if amount==1 else 1):
        v=root.matrix_world.inverted()@goal-a
        l=v.length;rot=Vector((0,0,-1)).rotation_difference(v.normalized())
        arm.rotation_euler=rot.to_euler()
        arm.scale=(1.106,1.09,1)
        stretch=(l+.094)/.48
        for ob,pos,scale in orig:
            ob.location=pos;ob.scale=scale
            if ob==paw:
                ob.location.z=-l
                ob.scale.z=1.07
                ob.scale.y=.92
            elif ob.name.startswith('Short sleeve'):
                ob.location.z=(.175-l)*.5
                ob.scale.z=stretch
            elif ob.name.startswith('Cuff'):
                ob.location.z=pos.z+.232-l+.136
            else:
                ob.location.z=pos.z*(l-.13)/.232
        bpy.context.view_layer.update()
        bottom=min((normal.dot((paw.matrix_world@p.co)-key),p.index) for p in paw.data.vertices)
        goal+=normal*(.001+.067*(1-press)-bottom[0])
    point=paw.matrix_world@paw.data.vertices[bottom[1]].co
    print("PAW",index,'key',pixel(key),'origin',pixel(paw.matrix_world.translation),'contact',pixel(point),'gap',bottom[0],'stretch',stretch,flush=True)
    limits.append((s.frame_current,index,*pixel(point),round(bottom[0],4)))
def pose(j):
    amount=1 if j<8 else [.16,.5,.84][j-8]
    phi=2*pi*j/8 if j<8 else 0
    lead=cos(phi)
    body.location=(0,-.167,.843)
    body.rotation_euler.x=.108
    head.location=(.013*sin(phi),-.278,1.888-.014*lead**2)
    head.rotation_euler=(.175+.023*lead**2,-.036+.012*lead,.025+.009*sin(phi))
    if amount<1:
        for obj in (body,head):
            origin,turn,scale=home[obj]
            obj.location=origin.lerp(obj.location,amount)
            obj.rotation_euler=turn.slerp(obj.rotation_euler.to_quaternion(),amount).to_euler()
    reach(0,(1+lead)/2,sin(phi),amount)
    reach(1,(1-lead)/2,cos(phi),amount)
s.render.use_persistent_data=True
s.render.resolution_percentage=100
s.render.film_transparent=True
s.cycles.samples=48
s.cycles.adaptive_min_samples=22
s.cycles.adaptive_threshold=.015
s.render.image_settings.color_mode='RGBA'
args=sys.argv[sys.argv.index('--')+1:]
for j in map(int,args):
    s.frame_set(j+1);pose(j)
    s.render.filepath=str(P/'work'/('key_%02d.png'%j))
    bpy.ops.render.render(write_still=True)
