"""Bedroom puppet animation, Blender 4.5. Run with -b -t 3 -P art_src/bed_motion.py.
A subset may be rendered by appending -- rise stretch. Each pose is editable on
the 12 fps timeline. The foot/bed pivot is at (160, 300) in all image sequences.
"""
from pathlib import Path
import sys, math
from math import sin, cos, pi, radians
import bpy
from mathutils import Vector, Euler
base = Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(base/'art_src'/'bear.blend'))
s=bpy.context.scene
s.cycles.samples=6
s.cycles.max_bounces=2
s.render.use_persistent_data=True
s.render.fps=12
s.render.threads_mode='FIXED'
s.render.threads=3
s.timeline_markers.clear()
s.frame_start=1
s.frame_end=60
s.frame_set(1)
for o in s.objects:
    if o.animation_data:
        o.animation_data_clear()
g=s.objects
body=g['Panda']; neck=g['Head']
arms=[g['Sleeve -1'],g['Sleeve 1']]
legs=[g['Leg -1'],g['Leg 1']]
eyes=[c for c in g['Awake'].children if c.name.startswith('Bead')]

def visible(parent,on,f):
    for c in parent.children_recursive:
        c.hide_viewport=c.hide_render=not on
        for p in ['hide_viewport','hide_render']:
            c.keyframe_insert(p,frame=f)

# Hermite interpolation (smooth stops at the endpoints, no overshoot).
def curve(t,*keys):
    for (a,x),(b,y) in zip(keys,keys[1:]):
        if t<=b:
            k=max(0,min(1,(t-a)/(b-a)))
            return x+(y-x)*k*k*(3-2*k)
    return keys[-1][1]

def pose(tag,t,f):
    C=lambda *args: curve(t,*args)
    body.scale=(1,1,1)
    neck.scale=(1,1,1)
    eyelid=1
    stretch=right=left=0
    sleep=shut=yawn=False
    pitch=yaw=head_yaw=roll=lift=jump=squeeze=0
    swing=knee=spread=reach=head_bob=0
    head_pitch=-.06
    if tag=='rise':
        # The chest pushes off the duvet before the hips turn towards the rug.
        pitch=C((0,90),(4,84),(6,74),(9,31),(11,9),(14,0),(16,4),(19,0))
        yaw=C((0,90),(4,82),(6,72),(9,33),(13,-12),(16,-6),(19,0))
        head_yaw=C((0,.409),(4,.62),(7,.15),(10,-.37),(14,-.39),(17,.065),(19,0))
        head_pitch=C((0,.227),(1,.24),(4,-.078),(7,.016),(11,.158),(13,-.16),(16,.174),(19,-.06))
        roll=C((0,.16),(3,.18),(6,-.09),(10,.078),(13,.043),(16,-.089),(19,0))
        lift=C((0,0),(1,-.015),(5,.128),(7,.066),(9,.026),(11,0))
        jump=C((10,0),(12,1),(14,.87),(16,0))
        head_bob=C((9,0),(11,-.092),(12,.031),(14,.018),(16,-.096),(18,.026),(19,0))
        squeeze=C((9,0),(11,-.09),(12,.015),(14,0),(16,-.119),(18,.017),(19,0))
        reach=C((0,1),(4,.86),(7,.66),(9,.32),(11,0))
        spread=C((7,0),(11,.29),(13,1),(16,.28),(18,.025),(19,0))
        swing=C((3,0),(6,.29),(8,-.35),(11,.14),(14,-.51),(16,.23),(19,0))
        knee=C((1,0),(4,.18),(7,.26),(11,.36),(13,-.179),(15,.06),(17,.19),(19,0))
        shut=t in (0,1,5,16)
        sleep=t<7
        eyelid=C((0,0),(2,.38),(3,.84),(5,.18),(7,1),(14,1),(16,.14),(18,1))
    elif tag=='stretch':
        # Lift paws outwards, tip head back, yawn, rub the sleepy eye twice.
        stretch=C((0,0),(2,.22),(5,1),(7,.95),(8,1),(12,.04),(16,.04),(19,0))
        right=C((8,0),(10,.49),(11,.9),(12,1),(13,.86),(14,1),(15,.82),(17,.29),(19,0))
        head_pitch=C((0,-.06),(2,.15),(5,-.30),(7,-.23),(8,-.26),(12,.145),(14,.117),(16,.181),(19,-.06))
        roll=C((0,0),(2,.035),(5,.149),(8,-.1),(12,.094),(15,.126),(17,.014),(19,0))
        head_yaw=C((0,0),(4,-.079),(8,.024),(10,-.047),(14,.034),(19,0))
        head_bob=C((0,0),(2,-.084),(5,.046),(8,.035),(12,-.091),(14,-.08),(16,-.047),(19,0))
        squeeze=C((0,0),(2,-.049),(5,.026),(8,.014),(12,-.051),(15,-.042),(19,0))
        yawn=3<=t<=9
        shut=t in (2,10,11,12,13,14,15)
        sleep=10<=t<=16
        eyelid=C((0,1),(2,0),(15,0),(16,.36),(18,1))
    elif tag=='flop':
        # Spring from both feet, reach forwards, land with a delayed head bounce.
        pitch=C((0,0),(3,2),(4,8),(6,19),(9,60),(12,85),(13,90),(15,85),(18,90))
        yaw=C((0,0),(2,49),(4,72),(7,81),(11,90))
        head_yaw=C((0,0),(2,1.05),(5,1.27),(8,.98),(12,.38),(15,.32),(19,.409))
        head_pitch=C((0,-.06),(2,-.14),(4,.213),(6,-.17),(9,-.124),(13,.307),(15,.067),(18,.234),(19,.227))
        roll=C((0,0),(2,.04),(4,.128),(6,-.11),(9,.102),(13,.225),(15,.086),(17,.181),(19,.16))
        jump=C((4,0),(6,.97),(8,.85),(11,.31),(12,0))
        squeeze=C((0,0),(2,.011),(4,-.147),(6,.026),(9,0),(13,-.014),(15,.011),(18,0))
        head_bob=C((0,0),(2,.016),(4,-.118),(6,.041),(10,.037),(13,-.058),(15,.013),(17,0))
        lift=C((0,0),(6,0),(9,.058),(12,.076),(13,-.028),(15,.088),(17,.006),(19,0))
        knee=C((0,0),(2,.113),(4,.34),(6,.17),(9,.55),(12,.059),(13,.28),(16,.08),(19,0))
        swing=C((0,0),(2,-.498),(4,0),(7,.272),(10,-.167),(13,.155),(16,0))
        reach=C((4,0),(6,.404),(8,.789),(10,1),(13,1.049),(16,1))
        spread=C((0,0),(2,.2),(4,.057),(7,.57),(11,.14),(13,0))
        yawn=t==4
        shut=t in (3,11,12,13) or t>=16
        sleep=t>=10
        eyelid=C((0,1),(3,.1),(6,1),(9,1),(11,0),(14,.23),(16,0))

    p=radians(pitch); y=radians(yaw)
    prone=sin(p)
    body.rotation_euler=(p,0,y)
    body.location=(-1.254*prone*sin(y),0,.449*(1-cos(p))+.072*sin(2*p)+jump*.082)
    body.scale=(1-squeeze*.28,1-squeeze*.21,1+squeeze)
    neck.location=(0,-.03+.519*prone**3+lift,1.92-.298*prone**2+head_bob)
    neck.rotation_euler=(body.rotation_euler.to_matrix().inverted() @ Euler((head_pitch,roll,head_yaw)).to_matrix()).to_euler()
    # Keep face size fairly stable during the squat.
    neck.scale=(1,1,1-squeeze*.62)
    for a,l,i in zip(arms,legs,(-1,1)):
        a.location=(i*(.421+.253*prone**2),-.059*prone-.091*stretch,.941+.107*prone)
        ax=-.116-2.264*reach+i*swing*.63
        ay=-i*(.306+.034*reach+.632*spread)
        a.rotation_euler=(ax*(1-stretch),ay-i*1.49*stretch,0)
        a.scale=(1,1,1+.25*stretch+.11*spread)
        if i==1 and right>0:
            start=a.location.copy()
            # Reach to the cheek with a bent arm, then bring the paw up to the eye.
            pivot=Vector((.446,-.515,1.35))
            a.location=start.lerp(pivot,right)
            a.scale.z=1+.47*right
            a.rotation_euler=(-.116-1.87*right, -.306*(1-right), -.056*right)
        l.rotation_euler=((- .142+i*.08)*prone+knee+i*swing,-i*(.028+.126*prone+.105*jump),0)
        l.location=(i*.220,0,.447+.061*abs(swing))
    visible(g['Awake'],not shut and not yawn,f)
    visible(g['Asleep'],shut and not yawn,f)
    visible(g['Dreaming'],sleep and not yawn,f)
    visible(g['Smile'],not sleep and not yawn,f)
    visible(g['Morning stretch'],yawn,f)
    for o in eyes:
        o.scale=(1,1,max(.08,eyelid))
    for o in (body,neck,*arms,*legs,*eyes):
        for attr in ('location','rotation_euler','scale'):
            o.keyframe_insert(attr,frame=f)

tracks=('rise','stretch','flop')
for ix,tag in enumerate(tracks):
    offset=ix*20+1
    s.timeline_markers.new(tag,frame=offset)
    for t in range(20):
        pose(tag,t,offset+t)
s.frame_set(1)
notes=bpy.data.texts.get('角色动作说明')
if notes:
    notes.clear()
    notes.write('卧室动画   /   每秒12帧\n\n01–20    起床\n21–40    伸懒腰\n41–60    扑上床\n\nGodot 负责位置轨迹。动作以 160,300 为锚点。')
s.render.filepath='//../assets/motion/bed_preview.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(base/'art_src'/'bed_motion.blend'),compress=True)
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
for ix,tag in enumerate(tracks):
    if args and tag not in args: continue
    folder=base/'assets'/'motion'/tag
    folder.mkdir(parents=True,exist_ok=True)
    for t in range(20):
        s.frame_set(1+20*ix+t)
        s.render.filepath=str(folder/f'{t:02}.png')
        bpy.ops.render.render(write_still=True)
