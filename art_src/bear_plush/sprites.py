"""Grok-only animations. Run on the approved 27-frame .blend. Original poses stay untouched."""
from pathlib import Path
import bpy,sys,json,math
from mathutils import Vector
from math import sin,cos,pi
P=Path(__file__).resolve().parent
O=bpy.data.objects
s=bpy.context.scene
assert bpy.data.filepath.endswith('bear_plush_27.blend')
meal=json.loads((P/'meal.json').read_text())
root=O['Panda'];head=O['Head'];suit=O['Suit']
arms=[O['Sleeve -1'],O['Sleeve 1']]
daisies={o:o.location.z for a in arms for o in a.children if o.name.startswith('Daisy')}
def show(name,on):
    for ob in O[name].children_recursive:ob.hide_render=not on
def face(blink,smile,slurp=False):
    for group,on in [('Awake',not (blink or slurp)),('Asleep',blink and not slurp),('Smile',smile and not slurp),('Dreaming',not (smile or slurp)),('Slurp',slurp)]:
        show(group,on)
def pantry(n):
    row=meal[n]
    # Grok's own hand path, chopstick grip, and visible slurping interval.
    for name in ['Head','Suit','Sleeve -1','Sleeve 1','Paw','Paw.001','Noodles']:
        o=O[name]
        loc,rot,scale=row[name]
        o.location=loc;o.rotation_euler=rot
        if name.startswith('Sleeve'):
            o.scale=(1.057,1.06,scale[2]+.068)
        elif name.startswith('Paw'):o.scale=scale
    O['Noodles'].location.y-=.044
    face(n==20,True,5<=n<=16)
    for name in ['Chopsticks','Chopsticks.001','Loose noodles','Loose noodles.001']:
        o=O[name]
        visible,points=row[name]
        o.parent=root
        o.hide_render=not visible
        for k,(pt,co) in enumerate(zip(o.data.splines[0].bezier_points,points)):
            pt.handle_left_type=pt.handle_right_type='VECTOR'
            p=Vector(co)
            # Align the free end with the inset embroidered mouth.
            amount=max(0.,min(1.,(p.z-1.103)/.433))
            p.y-=.044+.032*amount
            p.z-=.10*amount
            if name.startswith('Chopsticks') and k==1:
                p+=(p-Vector(points[0])).normalized()*.078
            pt.co=p
def wide(n):
    # See hq.gd screen() and hq_desks.py. The display and front rail stay above the paws.
    beat=.5*pi*n
    read=min(1,max(0,min(n-14,24-n)/4))
    read=read*read*(3-2*read)
    root.rotation_euler.z=-.08727
    suit.location=(0,-.124,.818);suit.rotation_euler.x=.107
    head.location=(.023*sin(n*pi/6),-.225+.107*read,1.864+.051*read+.011*cos(beat))
    head.rotation_euler=(.184-.205*read,-.035-.081*read,.031-.15*read)
    face(n in [8,16,17],17<=n<=21)
    bpy.context.view_layer.update()
    cam=s.camera.matrix_world.inverted()
    factor=109/3.335
    for i,a in zip((-1,1),arms):
        a.location=(i*.37,-.24,.949)
        a.scale=(1.08,1.08,1)
        paw=next(o for o in a.children if o.name.startswith('Paw'))
        lift=.28*read+(1.-read)*.5*(1-i*cos(beat))
        dx=i*.198+.015*sin(beat)
        dy=8.187-7.51
        x=(dx*cos(.087266)-dy*sin(.087266))*53
        y=(dx*sin(.087266)+dy*cos(.087266))*53*.642788-.929*40.60036
        target=Vector((x/factor,-.88,.765))
        for _ in range(3):
            d=root.matrix_world.inverted()@target-a.location
            length=d.length
            a.rotation_euler=Vector((0,0,-1)).rotation_difference(d.normalized()).to_euler()
            paw.location.z=-length
            paw.scale=(1.,.96,1.)
            bpy.context.view_layer.update()
            m=cam@paw.matrix_world
            bottom=-(140*109/320)-min((m@p.co).y for p in paw.data.vertices)*factor
            target.z+=(bottom-y+3.8*lift)/(factor*.97815)
        for o in a.children:
            if o.name.startswith('Short sleeve'):
                o.location.z=(.168-length)*.5
                o.scale.z=(length+.094)/.48
            if o.name.startswith('Cuff'):
                o.location.z=.14-length+(.021 if 'seam' in o.name else 0)
            if o in daisies:o.location.z=daisies[o]*(length-.13)/.232
        print('KEY',n,i,round(x,2),round(y,2),round(bottom,2),round(lift,2),flush=True)
frozen=None
def freeze(clip,frame):
    global frozen
    if frozen is None:
        s.frame_set(frame)
        for ob in s.objects:ob.animation_data_clear()
        frozen=clip
    assert frozen==clip, 'Use a fresh copy of the pose library per animation'
def pose(clip,n):
    s.camera.data.ortho_scale=3.335
    if clip=='still':s.frame_set(n+1)
    elif clip=='stride':
        s.frame_set(6+n)
        for ob in O['Satchel'].children_recursive:
            ob.animation_data_clear()
            ob.hide_render=True
    elif clip=='lunch':
        freeze(clip,18);pantry(n)
    elif clip=='typing':
        freeze(clip,4);wide(n)
    else:raise ValueError(clip)
    bpy.context.view_layer.update()
if __name__=='__main__':
    args=sys.argv[sys.argv.index('--')+1:]
    s.cycles.samples=20
    s.cycles.adaptive_min_samples=8
    s.render.use_persistent_data=True
    for tag in args:
        clip,_,num=tag.partition(':')
        folder=P/'local'/clip
        folder.mkdir(exist_ok=True,parents=True)
        for n in ([int(num)] if num else range(8 if clip=='stride' else 24)):
            pose(clip,n)
            s.render.filepath=str(folder/('%02d.png'%n))
            bpy.ops.render.render(write_still=True)
