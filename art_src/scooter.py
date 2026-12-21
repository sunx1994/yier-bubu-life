"""Blender 4.5 -b -t 3 --python-exit-code 1 -P art_src/scooter.py
Default exports the editable bike and all poses. For quick iterations add e.g. -- side park.
Use -- --plush for the plush library. Its exports stay in bear_plush until installation.
The same ground anchor (0.5, 0.875) is used for the moped and all clothing layers.
"""
from pathlib import Path
from math import pi, sin, cos, radians
import bpy, bmesh, runpy, sys
from mathutils import Vector
base=Path(__file__).resolve().parents[1]
plush='--plush' in sys.argv
studio=base/'art_src/bear_plush'
source=studio/'motion_27/bear_plush_27.blend' if plush else base/'art_src/bear.blend'
out=studio/'local/full/frames/city' if plush else base/'assets/city'
out.mkdir(parents=True,exist_ok=True)
todo=[v for v in sys.argv[sys.argv.index('--')+1:] if v!='--plush'] if '--' in sys.argv else []
wear=runpy.run_path(str(base/'art_src'/'outfits.py'))
bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False,use_scripts=False)
s=bpy.context.scene
s.frame_set(next(m.frame for m in s.timeline_markers if m.name=='idle'))
s.timeline_markers.clear()
s.frame_start=1; s.frame_end=4
s.render.resolution_x=s.render.resolution_y=448
s.render.resolution_percentage=100
s.render.film_transparent=True
s.render.use_persistent_data=True
s.render.image_settings.file_format='PNG'
s.render.image_settings.color_mode='RGBA'
s.cycles.samples=12
s.cycles.max_bounces=3
s.cycles.use_denoising=True
s.render.threads_mode='FIXED';s.render.threads=3
s.camera.data.ortho_scale=4.88
s.camera.location.z=9*sin(radians(12))+.375*4.88/cos(radians(12))
for ob in s.objects:
    if ob.animation_data: ob.animation_data_clear()

# Toy moped in local space. Forward is -Y, axle direction is X.
def attach(o,name,loc,parent,mat=None):
    s.collection.objects.link(o)
    o.name=name
    o.location=loc
    o.parent=parent
    if mat: o.data.materials.append(mat)
    return o
rig=attach(bpy.data.objects.new('Travel direction',None),'Travel direction',(0,0,0),None)
bike=attach(bpy.data.objects.new('Mint',None),'Mint • electric moped',(0,0,0),rig)

def mat(label,hexcode,rough=.46,metal=0,lit=0):
    material=bpy.data.materials.new(label)
    material.use_nodes=True
    color=tuple(((c/255+.055)/1.055)**2.4 for c in bytes.fromhex(hexcode))+(1,)
    material.diffuse_color=color
    bs=material.node_tree.nodes['Principled BSDF']
    for name,val in [('Base Color',color),('Roughness',rough),('Metallic',metal)]:
        bs.inputs[name].default_value=val
    if lit:
        bs.inputs['Emission Color'].default_value=color
        bs.inputs['Emission Strength'].default_value=lit
    return material
teal=mat('Pistachio enamel','46bda7',.3,.09)
fresh=mat('Pale mint','8ae1c6',.28,.1)
pine=mat('Deep ocean','207971')
honey=mat('Apricot leather','d87738',.62)
tangerine=mat('Orange reflector','ff972f',.3,.08,.14)
cocoa=mat('Saddle underlay','974424')
sugar=mat('Ivory edging','fff0d0',.34,.06)
biscuit=mat('Handle grips','56382e',.74)
silver=mat('Brushed metal','d8e6e0',.28,.74)
brass=mat('Brass','e2a750',.3,.60)
glass=mat('Rearview mirror','659daf',.24,.28)
rubber=mat('Tyres','302e39',.78)
iris=mat('Wheel rim','504e5c',.51,.47)
light=mat('Headlamp','fff9ce',.33,.12,1.5)
red=mat('Tail light','fa4c35',.28,.16,.5)

def mesh(name,pts,faces,material,loc=(0,0,0),smooth=True):
    m=bpy.data.meshes.new(name)
    m.from_pydata(pts,[],faces)
    if smooth: m.polygons.foreach_set('use_smooth',[True]*len(m.polygons))
    return attach(bpy.data.objects.new(name,m),name,loc,bike,material)
def bevel(o,amount):
    mod=o.modifiers.new('Soft edges','BEVEL')
    mod.width=amount; mod.segments=5
    o.modifiers.new('Normals','WEIGHTED_NORMAL')
    return o
def box(name,loc,size,m,r=.03,angle=0):
    pts=[(x*size[0]/2,y*size[1]/2,z*size[2]/2) for z in (-1,1) for y in (-1,1) for x in (-1,1)]
    o=mesh(name,pts,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(3,2,6,7),(0,4,6,2),(1,3,7,5)],m,loc)
    o.rotation_euler.x=angle
    return bevel(o,r)
def oval(name,loc,radii,m,angle=0):
    me=bpy.data.meshes.new(name)
    bm=bmesh.new()
    bmesh.ops.create_uvsphere(bm,u_segments=48,v_segments=32,radius=1)
    bm.to_mesh(me);bm.free()
    me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
    o=attach(bpy.data.objects.new(name,me),name,loc,bike,m)
    o.scale=radii
    o.rotation_euler.x=angle
    return o
def rod(name,a,b,r,m,edge=.006):
    a,b=Vector(a),Vector(b)
    me=bpy.data.meshes.new(name)
    bm=bmesh.new()
    bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=False,segments=48,radius1=r,radius2=r,depth=(b-a).length)
    bm.to_mesh(me);bm.free()
    me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
    o=attach(bpy.data.objects.new(name,me),name,(a+b)*.5,bike,m)
    o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler()
    return bevel(o,edge)
def line(name,coords,radius,m):
    curve=bpy.data.curves.new(name,'CURVE')
    curve.dimensions='3D';curve.resolution_u=10;curve.bevel_depth=radius;curve.bevel_resolution=4
    spline=curve.splines.new('BEZIER')
    spline.bezier_points.add(len(coords)-1)
    for bp,co in zip(spline.bezier_points,coords):
        bp.co=co;bp.handle_left_type=bp.handle_right_type='AUTO'
    return attach(bpy.data.objects.new(name,curve),name,(0,0,0),bike,m)
def tire(y):
    pts=[];faces=[]
    for i in range(64):
        a=2*pi*i/64
        for j in range(24):
            b=2*pi*j/24
            radius=.368+.096*cos(b)
            pts.append((.127*sin(b),y+radius*cos(a),.464+radius*sin(a)))
            k=24*i+j;l=24*i+(j+1)%24
            faces.append((k,(k+24)%1536,(l+24)%1536,l))
    mesh('Soft tyre',pts,faces,rubber)
    for radius,w,m in [(.343,.089,iris),(.294,.10,sugar),(.238,.114,silver),(.183,.12,pine),(.105,.14,silver),(.066,.155,brass)]:
        rod('Hub',(-w,y,.464),(w,y,.464),radius,m,.012)
    for a in range(6):
        for side in [-1,1]:
            oval('Lug nut',(side*.122,y+.141*cos(a*pi/3),.464+.141*sin(a*pi/3)),(.012,.018,.018),sugar)
tire(-1.23);tire(1.23)
for side in [-1,1]:
    line('Swing arm',[(.174*side,1.225,.465),(.19*side,.777,.488),(.207*side,.5,.696)],.073,iris)
    rod('Suspension',(.174*side,-1.23,.47),(.174*side,-.968,1.07),.066,silver)
    rod('Fork cover',(.177*side,-1.12,.72),(.177*side,-.943,1.14),.082,pine)
    for y in [-1.23,1.23]:
        oval('Axle cap',(.196*side,y,.468),(.062,.106,.107),silver)
        oval('Axle button',(.242*side,y,.468),(.021,.062,.062),tangerine)
# Curved mudguard, soft footboard, battery bay and leg shield.
oval('Splash guard',(0,-1.23,.908),(.296,.552,.166),teal)
oval('Rear mudguard',(0,1.25,.933),(.347,.543,.223),pine)
box('Chassis',(0,-.018,.432),(.836,1.805,.201),pine,.092)
box('Step through',(0,.006,.505),(.974,1.81,.182),teal,.083)
box('Floor mat',(0,-.070,.589),(.88,1.39,.054),biscuit,.024)
for k in range(8):
    box('Grip',(0,-.68+k*.158,.621),(.84,.028,.016),iris,.008)
box('Battery case',(0,.95,.807),(.882,1.46,.647),teal,.245)
for d in [-1,1]:
    oval('Fairing',(d*.331,1.01,.8),(.222,.679,.301),teal)
    line('Ivory inlay',[(d*.456,.485,.727),(d*.528,.843,.691),(d*.519,1.228,.674),(d*.448,1.563,.708)],.026,sugar)
    # Daisy on the side panel, echoing the bear's shirt.
    for k in range(5):
        a=k*2*pi/5
        oval('Petal',(d*.543,1.02+.088*sin(a),.864+.088*cos(a)),(.025,.047,.072),sugar,-a)
    oval('Pollen',(d*.559,1.02,.864),(.045,.06,.06),tangerine)
box('Seat rim',(0,.769,1.109),(.972,1.306,.14),cocoa,.069)
box('Seat piping',(0,.769,1.156),(.998,1.33,.08),sugar,.039)
box('Leather seat',(0,.78,1.238),(.998,1.32,.176),honey,.087)
line('Rear rack',[(-.435,1.215,1.104),(-.491,1.44,1.237),(-.382,1.565,1.284),(.382,1.565,1.284),(.491,1.44,1.237),(.435,1.215,1.104)],.037,silver)
box('Tail light rim',(0,1.733,.969),(.538,.134,.219),sugar,.064)
box('Brake lens',(0,1.782,.978),(.479,.131,.165),red,.064)
box('Number plate',(0,1.739,.732),(.485,.065,.194),sugar,.031,-.11)
for xx in [-.12,0,.12]:
    box('Plate marking',(xx,1.773,.727),(.066,.02,.099),pine,.009,-.11)
for d in [-1,1]:
    oval('Rear indicator',(d*.357,1.589,.949),(.104,.086,.068),tangerine)
box('Leg shield',(0,-.784,.985),(.909,.367,1.089),teal,.175,-.07)
oval('Front cowl',(0,-.967,1.236),(.468,.23,.368),teal)
oval('Fairing crest',(0,-1.136,1.245),(.147,.078,.23),sugar)
oval('Apricot badge',(0,-1.2,1.326),(.078,.036,.081),tangerine)
for d in [-1,1]:
    line('Piping',[(d*.446,-.327,.52),(d*.45,-.63,.552),(d*.435,-.784,.863),(d*.454,-.841,1.215),(d*.415,-.852,1.397)],.023,sugar)
    oval('Front indicator',(d*.315,-1.119,1.244),(.095,.067,.055),tangerine)
rod('Steering column',(0,-.843,1.25),(0,-.667,1.664),.096,silver)
oval('Headlamp nacelle',(0,-.856,1.604),(.419,.272,.2),teal)
rod('Ivory headlamp ring',(0,-1.029,1.627),(0,-1.155,1.627),.205,sugar,.027)
rod('Chrome bezel',(0,-1.139,1.627),(0,-1.182,1.627),.176,brass,.017)
oval('Headlamp',(0,-1.184,1.627),(.146,.05,.146),light)
for d in [-1,1]:
    line('Handlebar',[(0,-.715,1.628),(d*.266,-.678,1.632),(d*.343,-.336,1.574),(d*.47,-.27,1.574)],.042,silver)
    rod('Throttle',(d*.315,-.269,1.568),(d*.731,-.269,1.568),.069,biscuit,.024)
    rod('Handle end',(d*.677,-.269,1.568),(d*.730,-.269,1.568),.078,tangerine,.016)
    line('Brake lever',[(d*.335,-.386,1.536),(d*.45,-.469,1.52),(d*.676,-.422,1.503)],.017,silver)
    line('Mirror stem',[(d*.322,-.782,1.594),(d*.455,-.799,1.829),(d*.724,-.84,1.952)],.022,silver)
    oval('Mirror',(d*.744,-.858,1.98),(.135,.072,.107),teal)
    oval('Silver edged glass',(d*.744,-.839,1.98),(.116,.071,.087),silver)
    oval('Sky reflection',(d*.744,-.829,1.98),(.107,.071,.081),glass)

# Start with the original idle puppet, including the same active facial expression and bag.
bear=s.objects['Panda']; bear.parent=rig
bear.location=(0,.44,.769)
bear.rotation_euler=(0,0,0)
neck=s.objects['Head']
neck.location=(0,-.135,1.944)
neck.rotation_euler=(-.05,0,0)
for d in [-1,1]:
    arm=s.objects['Sleeve '+str(d)]
    arm.location=(d*.426,-.118,.941)
    arm.scale=(1.08,1.08,1.4) if plush else (1,1,1.424)
    arm.rotation_euler=(-1.403,0,d*.111)
    leg=s.objects['Leg '+str(d)]
    leg.location=(d*.304,-.33,.29)
    leg.rotation_euler=(-.044,-.066*d,0)
    # Knees point forwards, boots rest on the ridged deck.
    thigh=oval('Bent knee',(d*.303,.262,1.139),(.196,.302,.163),s.objects['Trouser'].data.materials[0])
clothes=wear['build']()
for ob in clothes['hat']:
    ob.location.z+=.26;ob.location.y-=.16
for ob in clothes['scarf']:
    ob.location.y-=.20;ob.location.z-=.07
# Short scarf flutters over one shoulder, so it also reads from behind.
knit=clothes['scarf'][0].data.materials[0]
tail=line('Trailing scarf',[(-.22,.18,1.76),(-.475,.458,1.818),(-.444,1.00,1.854),(-.60,1.33,1.818),(-.575,1.58,1.88)],.083,knit)
clothes['scarf'].append(tail)
for i in [-1,0,1]:
    clothes['scarf'].append(line('Fringe',[(-.575+i*.046,1.554,1.867),(-.548+i*.05,1.68,1.900),(-.53+i*.057,1.743,1.891)],.022,knit))
clothes['coat'][0].scale.x=.592
clothes['coat'][1].scale.x=.533
for side in [-1,1]:
    arm=s.objects['Sleeve '+str(side)]
    clothes['coat'].append(wear['blob']('Wool sleeve',arm,(0,0,-.092),(.17,.175,.251),clothes['coat'][0].data.materials[0]))
pieces=[o for part in clothes.values() for o in part]
stand=[rod('Kickstand',(-.333,.438,.496),(-.529,.507,.018),.037,iris),
       oval('Kickstand foot',(-.529,.507,.018),(.065,.109,.018),rubber)]
# Match the existing project's material-colour solid viewport on low-power hardware.
for ob in pieces:
    material=ob.data.materials[0]
    material.diffuse_color=material.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value
regular=[o for o in s.objects if o.type in ['MESH','CURVE','CURVES'] and not o.hide_render and o not in pieces]
rider=set(bear.children_recursive+[o for o in bike.children if o.name.startswith('Bent knee')])
angles={'side':74,'back':180,'front':0,'park':74}
for frame,(view,heading) in enumerate(angles.items(),1):
    s.timeline_markers.new(view,frame=frame)
    rig.rotation_euler.z=radians(heading)
    rig.keyframe_insert('rotation_euler',frame=frame)
    neck.rotation_euler.z=radians(-17 if view=='side' else 0)
    neck.keyframe_insert('rotation_euler',frame=frame)
    for ob in stand:
        ob.hide_render=ob.hide_viewport=view!='park'
        ob.keyframe_insert('hide_render',frame=frame)
        ob.keyframe_insert('hide_viewport',frame=frame)
    for ob in [o for o in regular if o in rider]+pieces:
        ob.hide_render=ob.hide_viewport=view=='park'
        ob.keyframe_insert('hide_render',frame=frame)
        ob.keyframe_insert('hide_viewport',frame=frame)
s.frame_set(1)
guide=bpy.data.texts.get('角色动作说明')
if guide:
    guide.clear()
    guide.write('骑行小熊   /   薄荷电动车\n\n1  侧面朝右\n2  背面朝北\n3  正面朝南\n4  停车支架\n\n移动 Travel direction 调整整车姿势，Mint 是车架，Panda 是小熊。\n')
s.render.filepath='//local/full/frames/city/scooter_side.png' if plush else '//../assets/city/scooter_side.png'
bpy.context.preferences.filepaths.save_version=0
if not todo or 'save' in todo:
    bpy.ops.wm.save_as_mainfile(filepath=str(studio/'scooter_plush.blend' if plush else base/'art_src/scooter.blend'),compress=True)
# F12 evaluates all active actions again. Keep the dressed turnaround in
# the .blend but take manual control of outfit visibility for layer baking.
eyes=s.objects['Awake'].children_recursive
lids=s.objects['Asleep'].children_recursive
for ob in pieces+eyes+lids:
    ob.animation_data_clear()
for frame,view in enumerate(angles,1):
    if plush and view=='park': continue
    s.frame_set(frame)
    variants=['base','outfit'] if view=='park' else ['base','coat','scarf','hat','outfit']
    if view in ['front','side']: variants.append('blink')
    for part in variants:
        key=view+('_'+part if part!='base' else '')
        if (todo and key not in todo) or (not todo and part=='outfit'): continue
        for o in regular: o.is_holdout=part in clothes
        for o in eyes: o.hide_render=view=='park' or part=='blink'
        for o in lids: o.hide_render=part!='blink'
        for k,obs in clothes.items():
            for o in obs: o.hide_render=(k!=part and part!='outfit') or view=='park'
        s.cycles.samples=4 if part in clothes else 12
        s.render.filepath=str((base/'art_src' if part=='outfit' else out)/('scooter_'+key+'.png'))
        bpy.ops.render.render(write_still=True)
