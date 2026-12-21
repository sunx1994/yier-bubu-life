"""Run in Blender on art_src/work_shot.blend. Bake the same 24 beats with plush hands against the physical keycaps."""
import bpy,sys,math
from pathlib import Path
from mathutils import Vector
from math import sin,cos,pi
P=Path(__file__).resolve().parent
s=bpy.context.scene
assert bpy.data.filepath.endswith('/work_shot.blend')
O=bpy.data.objects
rig=O['Seat anchor']
cast=rig.users_collection[0]
old=O['Panda']
channels=[]
for n in range(24):
    s.frame_set(n+1)
    channels.append({k:(O[k].location.copy(),O[k].rotation_euler.copy()) for k in ['Head','Panda','Suit','Leg -1','Leg 1']})
for o in list(old.children_recursive)+[old]:bpy.data.objects.remove(o,do_unlink=True)
with bpy.data.libraries.load(str(P/'motion_27/bear_plush_27.blend'),link=False) as (src,out):
    out.objects=list(src.objects)
root=next(o for o in out.objects if o.name=='Panda')
for o in [root]+list(root.children_recursive):
    cast.objects.link(o)
s.frame_set(4)
for o in cast.objects:o.animation_data_clear()
root.parent=rig
head=O['Head']
head.delta_rotation_euler.x=-.028
head.delta_rotation_euler.z=-.087
def key(o,n,paths=('location','rotation_euler','scale')):
    for k in paths:o.keyframe_insert(data_path=k,frame=n+1)
def arm(index,n,press,lean):
    a=O['Sleeve '+str(index)]
    paw=next(ob for ob in a.children if ob.name.startswith('Paw'))
    a.location=(.352*index,-.302-.042*lean,.945)
    a.scale=(1.085,1.06,1)
    # Desk coordinates measured from the keyboard meshes of this scene.
    target=Vector((5.267+.012*sin(n*pi/4),2.589+.167*index+.012*sin(n*pi/3),1.1595))
    lift=.001+.049*(1-press)*lean+.009*(1-lean)
    goal=target+Vector((0,0,.129+lift))
    for _ in range(3):
        d=root.matrix_world.inverted()@goal-a.location
        length=d.length
        a.rotation_euler=Vector((0,0,-1)).rotation_difference(d.normalized()).to_euler()
        for o in a.children:
            if o==paw:
                o.location.z=-length
                o.scale=(1.,.94,1.02)
            elif o.name.startswith('Short sleeve'):
                o.location.z=(.168-length)*.5
                o.scale.z=(length+.094)/.48
            elif o.name.startswith('Cuff'):
                o.location.z=.14-length+(.021 if 'seam' in o.name else 0)
            elif o.name.startswith('Daisy'):
                o.location.z=-length*(.39 if o.name.endswith(('0','2')) else .52)
        bpy.context.view_layer.update()
        gap=min((paw.matrix_world@p.co).z for p in paw.data.vertices)-target.z
        goal.z+=lift-gap
    for ob in [a,*a.children]:key(ob,n)
    print('CONTACT',n,index,round(gap,5),tuple(round(v,4) for v in paw.matrix_world.translation),flush=True)
for n,ch in enumerate(channels):
    s.frame_set(n+1)
    for name,(loc,rot) in ch.items():
        o=O[name];o.location=loc;o.rotation_euler=rot
        key(o,n)
    blink=n in [8,16,17]
    for group,on in [('Awake',not blink),('Asleep',blink),('Smile',17<=n<=21),('Dreaming',not 17<=n<=21),('Slurp',False),('Morning stretch',False),('Satchel',False),('Coffee',False),('Noodles',False)]:
        for o in O[group].children_recursive:
            o.hide_render=o.hide_viewport=not on
            key(o,n,('hide_render','hide_viewport'))
    bpy.context.view_layer.update()
    lean=max(0.,min(1.,-O['Suit'].location.y/.094))
    for i in [-1,1]:arm(i,n,(1+i*cos(n*pi/2))*.5,lean)
s.render.use_persistent_data=True
s.cycles.use_animated_seed=False
s.cycles.samples=10
s.cycles.max_bounces=3
s.render.image_settings.quality=96
s.render.filepath='//local/shots/work_'
s.frame_set(3)
args=sys.argv[sys.argv.index('--')+1:]
if args[0]=='save':
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(P/'plush_work.blend'),compress=True)
    args=args[1:]
for j in map(int,args):
    s.frame_set(j+1)
    s.render.filepath=str(P/'local/shots'/('work_%04d.jpg'%(j+1)))
    bpy.ops.render.render(write_still=True)
