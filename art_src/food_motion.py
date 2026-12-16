"""Render opaque food props with the original toy in an alpha sprite sequence.
Blender -b --factory-startup -t 3 --python-exit-code 1 -P art_src/food_motion.py
To rerender specific poses pass -- eat:7 coffee:9 bread:14
"""
from pathlib import Path
from math import sin,cos,pi,radians,sqrt
from mathutils import Vector
import bpy, bmesh, sys

ROOT=Path(__file__).resolve().parent.parent
OUTPUT=ROOT/'assets'/'motion'
bpy.ops.wm.open_mainfile(filepath=str(ROOT/'art_src'/'bear.blend'),load_ui=False)
S=bpy.context.scene
S.frame_set(18)
S.render.use_persistent_data=True
S.cycles.samples=5
S.cycles.use_denoising=True
S.render.fps=12
S.render.resolution_x=S.render.resolution_y=320
S.render.resolution_percentage=100
S.render.film_transparent=True
S.render.image_settings.file_format='PNG'
S.render.image_settings.color_mode='RGBA'
S.frame_start=1
S.frame_end=64
S.timeline_markers.clear()
for ob in S.objects:
    ob.animation_data_clear()
    ob.hide_render=ob.hide_viewport=False
for act in list(bpy.data.actions):bpy.data.actions.remove(act)
O=bpy.data.objects
root=O['Panda']
head=O['Head']
pack=O['Satchel']
bowl=O['Noodles']
cup=O['Coffee']
suit=O['Suit']
arms=[O['Sleeve -1'],O['Sleeve 1']]
straw=O['Paper straw']
sticks=[o for o in bowl.children if o.name.startswith('Chopsticks')]
strands=[o for o in bowl.children if o.name.startswith('Loose noodles')]
for item in sticks+strands:item.parent=root
straw.parent=root
assert len(sticks)==2 and len(strands)==2

def mat(name,hexcode):
    m=bpy.data.materials.new(name)
    m.diffuse_color=tuple((n/255)**2.2 for n in bytes.fromhex(hexcode))+(1.,)
    m.roughness=.65
    return m
def link(data,name,pos,parent):
    ob=O.new(name,data)
    S.collection.objects.link(ob)
    ob.parent=parent
    ob.location=pos
    return ob
def egg(parent,name,pos,sz,material):
    bm=bmesh.new()
    bmesh.ops.create_uvsphere(bm,u_segments=48,v_segments=24,radius=1.)
    bmesh.ops.scale(bm,verts=list(bm.verts),vec=Vector(sz))
    mesh=bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(material)
    mesh.polygons.foreach_set('use_smooth',[True]*len(mesh.polygons))
    return link(mesh,name,pos,parent)

def key(ob,*attrs):
    for attr in attrs or ('location','rotation_euler','scale'):
        ob.keyframe_insert(attr,frame=frame)
def visible(ob,flag):
    for item in ([ob]+list(ob.children_recursive)):
        item.hide_render=item.hide_viewport=not flag
        key(item,'hide_render','hide_viewport')
def line(ob,values):
    for v,co in zip(ob.data.splines[0].bezier_points,values):
        v.handle_left_type=v.handle_right_type='VECTOR'
        v.co=co
        v.keyframe_insert('co',frame=frame)
def ramp(t,a,b):
    u=max(0,min(1,(t-a)/(b-a)))
    return u*u*(3-2*u)
def between(t,a,b,c,d):
    return ramp(t,a,b)*(1-ramp(t,c,d))
def paw(side,target):
    arm=arms[side>0]
    arm.location=(.406*side,-.148-.15*max(0,target.z-.87),.917+.21*(target.z-.8))
    vec=target-arm.location
    arm.rotation_euler=Vector((0,0,-1)).rotation_difference(vec.normalized()).to_euler()
    arm.scale=(1,1,vec.length/.372)
    # Preserve a round mitten while extending the sleeve toward the food.
    fist=next(o for o in arm.children if o.name.startswith('Paw'))
    fist.scale=(1,1,1/min(2,arm.scale.z)**.69)
    key(arm);key(fist,'scale')

bun=link(None,'Milk bread',(0,0,0),root)
caramel=mat('Golden crust','ee9a3e')
cream=mat('Brioche','ffdc89')
milk=mat('Sesame','ffeaad')
loaf=egg(bun,'Honey roll',(0,0,0),(.36,.225,.249),caramel)
loaf.data.materials.append(cream)
# A small scalloped bite, cut into the roll once it touches the mouth.
for j in range(3):
    cut=egg(bun,'Bite stencil',((j-1)*.083,0,.262),(.101,.29,.134-.031*abs(j-1)),cream)
    cut.hide_render=cut.hide_viewport=True
    cut.display_type='WIRE'
    mod=loaf.modifiers.new('Bite','BOOLEAN')
    mod.operation='DIFFERENCE';mod.object=cut
    mod.material_mode='TRANSFER';mod.solver='EXACT'
    for frame,bitten in [(1,False),(53,False),(54,True)]:
        mod.show_render=mod.show_viewport=bitten
        key(mod,'show_render','show_viewport')
for side in [-1,1]:
    for u in [-1,0,1]:
        x=side*(.203+.017*u)
        z=.021+u*.049
        y=-.225*sqrt(1-(x/.36)**2-(z/.249)**2)
        seed=egg(bun,'Toasted sesame',(x,y,z),(.013,.009,.029),milk)
        seed.rotation_euler.y=side*(.85+.3*u)
for x in [-.12,0,.12]:
    z=.038+.008*sin(27*x)
    y=-.225*sqrt(1-(x/.36)**2-(z/.249)**2)
    slash=egg(bun,'Crisscross',(x,y+.01,z),(.021,.017,.093),cream)
    slash.rotation_euler.y=.49;slash.rotation_euler.x=-.14
crumbs=[egg(root,'Crumb',(0,0,0),(.025,.023,.022),cream) for _ in range(4)]
markers=[('eat',24),('coffee',20),('bread',20)]
frames=[]
for name,length in markers:
    S.timeline_markers.new(name,frame=len(frames)+1)
    for t in range(length):
        frame=len(frames)+1
        frames.append((name,t))
        eating=name=='eat'; sipping=name=='coffee'; biting=name=='bread'
        lift=between(t,1,8,14,22) if eating else between(t,0,6,11,18)
        taste=between(t,4,8,12,16) if eating else between(t,3,6,10,14)
        done=between(t,length-9,length-5,length-4,length-1)
        chew=sin((t-9)*pi*.52)*between(t,8,11,16,19) if biting else 0
        dip=sin(t*pi*.54)*taste
        torso=.024*done-.043*taste+.019*dip+.028*chew
        root.location=(0,0,0)
        root.rotation_euler=(0,0,radians(0 if eating else -28 if sipping else -45))
        suit.location=(0,-.022*lift,.8+torso*.7)
        pack.location=(0,.492-.026*lift,.872+torso*.9)
        pack.rotation_euler.x=.13*lift
        head.location=(.018*sin(t*.44)*taste,-.03-.069*taste,1.92+torso)
        nod=-.053+.157*lift+.072*taste+.053*dip-.14*done+.09*chew
        if sipping:nod-=.145*between(t,6,11,11,15)
        head.rotation_euler=(nod,.079*done-.046*lift,.074*(1-lift) if biting else 0)
        lip=head.location+head.rotation_euler.to_matrix()@Vector((0,-.89,-.204))
        happy=5<=t<=(16 if eating else 13)
        visible(O['Awake'],not happy and t!=length-4)
        visible(O['Asleep'],t==length-4)
        visible(O['Smile'],not happy)
        visible(O['Slurp'],happy)
        visible(O['Morning stretch'],False)
        visible(O['Dreaming'],False)
        visible(pack,not eating)
        visible(bowl,eating)
        visible(cup,sipping)
        visible(straw,sipping)
        visible(bun,biting)
        for o in bun.children:
            if o.name.startswith('Bite stencil'):visible(o,False)
        for ob in sticks:visible(ob,eating)
        for ob in strands:visible(ob,eating and 2<=t<=14)
        for item in (root,pack,suit,head):key(item)
        if eating:
            bowl.location=(-.044*lift,-.763-.075*lift,.73+.215*lift+.019*dip)
            bowl.rotation_euler=(.097-.071*lift,0,0)
            key(bowl)
            paw(-1,bowl.location+Vector((-.335,.045,-.019)))
            pull=between(t,2,8,10,17)
            tip=bowl.location+Vector((.046,-.12,.145))
            tip=tip.lerp(lip+Vector((.01,-.01,-.036)),pull)
            handle=tip+Vector((.55,-.045,.39-.61*pull))
            for i,stick in enumerate(sticks):
                sign=i*2-1
                line(stick,[tip+Vector((0,.004,.01*sign)),handle+Vector((0,.006,.04*sign))])
            grip=tip.lerp(handle,.68)
            paw(1,grip+Vector((.03,.04,-.088)))
            for i, strand in enumerate(strands):
                sign=i*2-1
                start=tip.lerp(lip,ramp(t,6,8))+Vector((.014*sign,0,0))
                end=bowl.location+Vector((.069*sign,-.106,.13))
                end=end.lerp(start,ramp(t,9,15))
                bend=.047*sin((t-3)*.56+i)
                line(strand,[start,start.lerp(end,.31)+Vector((bend*.42,-.028,0)),start.lerp(end,.78)+Vector((.021*sign+bend,-.03,0)),end])
        elif sipping:
            cup.location=(0,-.715-.09*lift,.699+.271*lift+.021*dip)
            cup.rotation_euler=(.18*(1-lift)-.105*taste,.05*(1-lift),0)
            key(cup)
            base=cup.location+cup.rotation_euler.to_matrix()@Vector((0,-.048,.212))
            top=base+Vector((0,-.205,.473))
            top=top.lerp(lip,between(t,3,6,11,15))
            line(straw,[base,base.lerp(top,.34),top+Vector((0,-.013,-.112)),top])
            for sign in (-1,1):
                paw(sign,cup.location+Vector((sign*.24,.045,-.04)))
        else:
            bun.location=(0,-.695,.786)
            bun.location=bun.location.lerp(lip+Vector((0,-.036,-.203+.049*ramp(t,6,9))),between(t,0,6,8,15))
            bun.rotation_euler=(.17*lift,-.215+.187*lift,0)
            key(bun)
            for sign in (-1,1):
                paw(sign,bun.location+Vector((.29*sign,.061,-.08-.028*sign*(1-lift))))
        for i,crumb in enumerate(crumbs):
            u=(t-9-i*.31)/5
            visible(crumb,biting and 0<=u<=1)
            crumb.location=lip+Vector((((i%2)*2-1)*(.08+u*.27),-.147-u*.158,-.08+.09*sin(pi*u)-.76*u*u))
            crumb.scale=(max(.01,1-u),)*3
            key(crumb)
for note in list(bpy.data.texts):bpy.data.texts.remove(note)
bpy.data.texts.new('Food motion').write('12 fps   /   01-24 noodles   25-44 coffee   45-64 bread')
S.frame_set(8)
S.render.filepath='//../assets/motion/preview.png'
bpy.context.preferences.filepaths.save_version=0
requested=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
if not requested:
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'art_src'/'food_motion.blend'),compress=True)
for frame,(name,t) in enumerate(frames,1):
    if requested and f'{name}:{t}' not in requested:continue
    if not requested and name=='bread' and t in (0,7,13) and (OUTPUT/name/f'{t:02d}.png').exists():continue
    S.frame_set(frame)
    (OUTPUT/name).mkdir(exist_ok=True,parents=True)
    S.render.filepath=str(OUTPUT/name/f'{t:02d}.png')
    bpy.ops.render.render(write_still=True)
