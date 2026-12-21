"""Transfer the evaluated local controls of Grok's original animations to the plush library."""
from pathlib import Path
import json,math,sys,bpy
from mathutils import Vector
from math import pi,sin,cos
P=Path(__file__).resolve().parents[1]
D=P/'local/full'
A=P.parent
sys.path.insert(0,str(Path(__file__).resolve().parent))
import table
keys=json.loads((D/'keys.json').read_text())
source=P/'motion_27/bear_plush_27.blend'
def open_rig(tag):
    global s,O,root,head,body,base,arms,legs,fingers,accessory
    bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False,use_scripts=False)
    O=bpy.data.objects;s=bpy.context.scene
    s.frame_set(4 if tag in ('type','chat','rest','sitdown') else 1)
    if tag!='hold':
        for ob in s.objects: ob.animation_data_clear()
    root=O['Panda'];head=O['Head'];body=O['Suit']
    arms=[O['Sleeve -1'],O['Sleeve 1']];legs=[O['Leg -1'],O['Leg 1']]
    fingers=[O['Paw'],O['Paw.001']]
    base={o.name:(o.location.copy(),o.scale.copy()) for o in s.objects}
    if tag in ('play','bread'):
        name='Pocket console' if tag=='play' else 'Milk bread'
        with bpy.data.libraries.load(str(A/('play_motion.blend' if tag=='play' else 'food_motion.blend')),link=False) as (src,out):
            out.objects=list(src.objects)
        accessory=next(o for o in out.objects if o.name==name)
        accessory.parent=root
        for o in [accessory,*accessory.children_recursive]:
            s.collection.objects.link(o)
        if tag=='bread':
            for ob in out.objects:
                if ob.name.startswith('Crumb'):s.collection.objects.link(ob);ob.parent=root
    if tag=='hold':
        for a in arms:a.animation_data_clear()
    if tag in ('sip','bite'):table.setup(tag,root)
    s.render.use_persistent_data=True
    s.cycles.samples=12
    s.cycles.adaptive_min_samples=5
    s.cycles.adaptive_threshold=.023
    s.cycles.max_bounces=3
    s.cycles.use_animated_seed=False
    s.render.image_settings.color_mode='RGBA'
    return s
def show(name,on):
    for o in O[name].children_recursive:o.hide_render=not on
def frame(tag,n):
    if tag=='hold':
        lift=.25*int(n[-1]) if n.startswith('reach') else .84
        s.frame_set(s.timeline_markers['idle' if n.startswith('reach') else n].frame)
        for a,i in zip(arms,(-1,1)):
            a.location=(i*(.46-.096*lift),-.16*lift,.941)
            a.rotation_euler=(-.116-1.665*lift,-i*.306*(1-lift),-i*(.20 if i<0 else .39)*lift)
            a.scale=(1.09,1.08,1+.47*lift)
        return
    src={'sip':'coffee','bite':'bread'}.get(tag,tag)
    row=keys[src][n]
    s.frame_set(row['frame'])
    for ob in [root,head,body,*arms,*legs,*fingers,O['Satchel'],O['Noodles'],O['Coffee']]:
        loc,rot,scale=row[ob.name]
        ob.location=loc;ob.rotation_euler=rot
        ob.scale=tuple(a*b for a,b in zip(base[ob.name][1],scale))
    for ob in legs:
        ob.location.x=base[ob.name][0].x
        ob.location.z+=base[ob.name][0].z-.447
    for eye in ['Bead','Bead.001']:
        O[eye].scale.z=base[eye][1].z*row[eye][2][2]
    for name,on in row['visible'].items():show(name,on)
    if tag in ('rise','flop','stretch'):
        prone=sin(root.rotation_euler.x)
        for a,i in zip(arms,(-1,1)):
            a.location.x+=.036*i*(1-prone)
        root.location.z+=base['Panda'][0].z*(1-prone)
        # Clear the ear at the apex, easing back into the original landing.
        if tag=='flop':root.location.z-={5:.023,6:.079,7:.028}.get(n,0.)
    elif tag in ('type','rest','chat','sitdown'):
        for i,leg in zip((-1,1),legs):leg.rotation_euler.z=i*.199
    else:root.location.z+=base['Panda'][0].z
    if tag=='play':
        accessory.location.y-=.032
        for a in arms:a.scale.z+=.036
    if tag in ('eat','coffee','bread'):
        O['Noodles'].location.y-=.044
        O['Coffee'].location.y-=.051
        if tag=='bread':
            accessory.location.y-=.058
            accessory.location.z-=.086*max(0.,min(1.,n/6,(15-n)/7))
        for a in arms:a.scale.z+=.06
        for name,(visible,points) in row['props'].items():
            o=O[name];o.parent=root;o.hide_render=not visible
            for j,(pt,co) in enumerate(zip(o.data.splines[0].bezier_points,points)):
                pt.handle_left_type=pt.handle_right_type='VECTOR'
                p=Vector(co)
                weight=max(0.,min(1.,(p.z-1.103)/.433))
                p.y-=.044+.032*weight;p.z-=.10*weight
                if name.startswith('Chopsticks') and j==1:p+=(p-Vector(points[0])).normalized()*.078
                pt.co=p
    if tag in ('sip','bite'):
        show('Coffee',False)
        O['Paper straw'].hide_render=True
        table.animate(tag,n,head,arms,legs,fingers)
def output(tag,n):
    if tag=='hold':return 'staff/hold_'+n+'.png'
    if tag=='bite':return 'diner/bite_%02d.png'%n
    if tag=='sip':return 'staff/sip_%02d.png'%n
    return 'motion/%s/%02d.png'%(tag,n)
def numbers(tag):
    if tag=='hold':return [f.stem[5:] for f in sorted((A.parent/'assets/staff').glob('hold_*.png'))]
    return list(range(len(keys[tag]) if tag in keys else 20))
def perform(render,args):
    for item in args:
        tag,*selection=item.split(':')
        ns=numbers(tag) if not selection else [(i if tag=='hold' else int(i)) for i in selection]
        open_rig(tag)
        render(tag,ns)
def bake(tag,ns):
    for n in ns:
        path=D/'frames'/output(tag,n)
        if path.exists() and not force:continue
        frame(tag,n)
        path.parent.mkdir(parents=True,exist_ok=True)
        s.render.filepath=str(path)
        bpy.ops.render.render(write_still=True)
if __name__=='__main__':
    args=sys.argv[sys.argv.index('--')+1:]
    force=args[0]=='force'
    perform(bake,args[1:] if force else args)
