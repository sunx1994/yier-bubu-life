"""Seated clips derived from bear.blend. Run with Blender 4.5 -b -P art_src/office_motion.py.
Preview single frames with -- type:02 chat:06 ; no arguments save all and write the scene.
"""
from pathlib import Path
from math import pi, sin, cos, radians
from mathutils import Vector, Euler
import bpy, sys
ROOT=Path(__file__).resolve().parents[1]
dest=ROOT/'assets'/'motion'
clips={'type':24,'rest':20,'chat':20,'sitdown':14}
selection=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
bpy.ops.wm.open_mainfile(filepath=str(ROOT/'art_src'/'bear.blend'))
s=bpy.context.scene
s.frame_set(4)
s.timeline_markers.clear()
for ob in s.objects: ob.animation_data_clear()
for a in list(bpy.data.actions):
    if a.users==0: bpy.data.actions.remove(a)
objects=bpy.data.objects
root,head,suit=[objects[x] for x in ['Panda','Head','Suit']]
arms=[objects['Sleeve '+str(i)] for i in (-1,1)]
legs=[objects['Leg '+str(i)] for i in (-1,1)]
paws=[next(c for c in a.children if c.name.startswith('Paw')) for a in arms]
faces=['Awake','Asleep','Smile','Dreaming','Morning stretch','Slurp']
s.cycles.samples=6
s.cycles.max_bounces=2
s.cycles.use_denoising=True
s.render.use_persistent_data=True
s.render.fps=12
s.render.filepath='//../assets/motion/type/00.png'

def smooth(x):
    x=max(0,min(1,x))
    return x*x*(3-2*x)
def arc(n,a,b,c,d):
    return smooth((n-a)/(b-a))*smooth((d-n)/(d-c))
def mix(a,b,t): return a+(b-a)*t
def key(frame):
    for ob in [root,head,suit,*arms,*legs,*paws]:
        for attr in ['location','rotation_euler','scale']:
            ob.keyframe_insert(attr,frame=frame)
def expression(frame,blink=False,yawn=False,talking=True):
    flags = [not blink,blink,talking,not talking,False,False] if not yawn else [False]*4+[True,False]
    for group,visible in zip(faces,flags):
        for c in objects[group].children_recursive:
            c.hide_render=not visible
            c.hide_viewport=not visible
            c.keyframe_insert('hide_render',frame=frame)
            c.keyframe_insert('hide_viewport',frame=frame)
def reach(index,point,mix_amount):
    arm=arms[index];paw=paws[index]
    v=Vector(point)-arm.location
    # Keep the paws plush as the cotton sleeve stretches to the keyboard.
    amount=max(1.0,min(2.0,v.length/.389))
    vstart=arm.rotation_euler.to_quaternion()
    target=Vector((0,0,-1)).rotation_difference(v.normalized())
    arm.rotation_euler=vstart.slerp(target,mix_amount).to_euler()
    arm.scale.z=mix(1.,amount,mix_amount)
    paw.scale.z=1/(arm.scale.z**.77)
    paw.location.z=-.339+.055*(1.-1./arm.scale.z)
def pose(tag,n,frame):
    root.location=(0,0,-.128)
    root.rotation_euler=(0,0,radians(46))
    head.location=(0,-.104,1.888)
    head.rotation_euler=(.167,-.04,.04)
    suit.location=(0,0,.8)
    suit.rotation_euler=(0,0,0)
    for a,l,p,i in zip(arms,legs,paws,(-1,1)):
        a.location=(i*.421,0,.941)
        a.rotation_euler=(-1.30,0,-i*.22)
        a.scale=(1,1,1)
        p.scale=(1,1,1)
        p.location.z=-.339
        l.rotation_euler=(-1.03,-i*.03,0)
    blink=False; yawn=False; talking=True
    if tag=='type':
        theta=pi*n/2.
        # Four pairs of keystrokes followed by a look up at the screen.
        read=arc(n,14,18,20,24)
        sway=sin(n*pi/6)
        lean=1.-read
        bob=.021*cos(theta*2)*lean
        suit.location.y=-.094*lean
        suit.rotation_euler.x=.131*lean
        root.rotation_euler.z+=.036*sway
        head.location=(.034*sway,-.114-.164*lean,1.912-.045*lean+bob)
        head.rotation_euler=(.218-.261*read+.049*sway,-.049-.134*read+.031*sin(theta),.01-.185*read+.045*sway)
        blink=n in (8,16,17)
        talking=n>=17 and n<=21
        for j,i in enumerate((-1,1)):
            strike=(1.+i*cos(theta))*.5*lean
            arms[j].location=(.353*i,-.253-.036*strike,.946)
            reach(j,(i*.136+.044*sway, -.922-.094*strike+.13*read,1.063-.183*strike-.084*read),1)
            legs[j].rotation_euler.x+=.082*sin(n*pi/4+i)
    if tag=='rest':
        lift=arc(n,0,5,13,19)
        tip=arc(n,2,7,10,17)
        root.rotation_euler.z-=.442*lift
        suit.location.y=.041*lift
        suit.rotation_euler.x=-.107*lift
        head.location=(0,-.104+.275*tip,1.888+.093*lift)
        head.rotation_euler=(.167-.427*tip,-.04-.115*lift+.117*tip,.04-.188*lift)
        for j,i in enumerate((-1,1)):
            arms[j].location.y=-.07*lift
            reach(j,(i*.92,-.28,1.198+.093*tip),lift)
            legs[j].rotation_euler.x-=.378*tip
        blink=3<=n<=14
        yawn=4<=n<=13
    if tag=='chat':
        turn=arc(n,0,5,14,19)
        wave=arc(n,3,6,12,16)
        nod=arc(n,6,8,8,10)+arc(n,11,13,13,15)
        root.rotation_euler.z-=.897*turn
        head.rotation_euler=(.167-.247*turn+.218*nod,-.04+.113*turn-.105*nod,.04-.609*turn)
        head.location=(0,-.104+.048*turn-.123*nod,1.888-.071*nod)
        arms[0].location.x-=.028*turn
        beat=sin((n-5)*pi/2)
        reach(0,(-1.04+.064*beat,-.25,1.14+.225*beat),wave)
        reach(1,(.49,-.25,.583),turn)
        blink=n in (4,12)
        talking=n not in (5,8,9,12,15)
    if tag=='sitdown':
        rise=1.-smooth((n-1)/5)
        press=arc(n,3,6,6,9)
        rebound=arc(n,7,9,9,12)
        root.location=(.173*rise,-.082*rise,-.128+.19*rise-.085*press+.041*rebound)
        root.rotation_euler.z+=.141*rise
        head.location=(0,-.104-.116*press,1.888+.028*rise-.036*press)
        head.rotation_euler=(.167-.126*rise+.131*press-.053*rebound,-.04+.108*rise,.04-.14*rise)
        for j,i in enumerate((-1,1)):
            legs[j].rotation_euler.x+=.934*rise-.178*press
            reach(j,(i*.567,-.068,.62),rise)
            reach(j,(i*.765,-.392,.994),press)
        blink=n in (5,6)
    expression(frame,blink,yawn,talking)
    key(frame)

frames=[]
notes=bpy.data.texts.get('角色动作说明') or bpy.data.texts.new('角色动作说明')
notes.clear()
notes.write('小熊的一天   /   办公室动作库 · 12 帧每秒\n\n')
notes.write('在时间轴中选择相应帧，按 F12 渲染 320 × 320 的透明图片。\n')
notes.write('可修改 Panda、Head、Suit、Sleeve、Leg 等节点的位移和旋转关键帧。\n')
notes.write('运行 office_motion.py 会从 bear.blend 重建此工程，手动编辑后请先另存。\n\n')
for tag,count in clips.items():
    notes.write(f'{len(frames)+1} – {len(frames)+count}   {tag}\n')
    (dest/tag).mkdir(exist_ok=True,parents=True)
    s.timeline_markers.new(tag,frame=len(frames)+1)
    for n in range(count):
        frames.append((tag,n))
        pose(tag,n,len(frames))
s.frame_end=len(frames)
s.frame_set(1)
bpy.context.preferences.filepaths.save_version=0
if not selection:
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'art_src'/'office_motion.blend'),compress=True)
for frame,(tag,n) in enumerate(frames,1):
    if selection and f'{tag}:{n:02d}' not in selection and tag not in selection: continue
    s.frame_set(frame)
    s.render.filepath=str(dest/tag/f'{n:02d}.png')
    bpy.ops.render.render(write_still=True)
