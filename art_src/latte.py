"""Blender 4.5 -b -t 3 -P art_src/latte.py. Seated ceramic cup variant.
Keeps the original torso, expression and clothes registration from food_motion.
"""
import bpy
from pathlib import Path
from math import pi
from mathutils import Vector
base=Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(base/'food_motion.blend'),load_ui=False)
s=bpy.context.scene
s.frame_set(25)
s.render.use_persistent_data=True
s.render.threads_mode='FIXED'
s.render.threads=3
s.cycles.samples=7
O=bpy.data.objects
root=O['Panda']
head=O['Head']
for o in [O['Paper straw'],*O['Coffee'].children_recursive]:
    o.animation_data_clear()
    o.hide_render=True
for side in (-1,1):
    leg=O['Leg '+str(side)]
    leg.animation_data_clear()
    leg.rotation_euler=(-1.05,-side*.1,0)
    a=O['Sleeve '+str(side)]
    a.animation_data_clear()
    next(o for o in a.children if o.name.startswith('Paw')).animation_data_clear()
def material(name,hexcode):
    m=bpy.data.materials.new(name)
    m.diffuse_color=tuple((n/255)**2.2 for n in bytes.fromhex(hexcode))+(1.,)
    m.roughness=.39
    return m
ivory=material('Stoneware','fff4dc')
teal=material('Pine enamel','227068')
crema=material('Fresh espresso','b16639')
cup=O.new('Latte',None)
s.collection.objects.link(cup)
cup.parent=root
def attach(p,mat):
    o=bpy.context.object
    o.parent=cup
    o.location=p
    o.data.materials.append(mat)
    for f in o.data.polygons: f.use_smooth=True
    return o
def pot(r1,r2,h,z,mat):
    bpy.ops.mesh.primitive_cone_add(vertices=48,radius1=r1,radius2=r2,depth=h)
    o=attach((0,0,z),mat)
    b=o.modifiers.new('Soft edges','BEVEL')
    b.width=.012;b.segments=3
    o.modifiers.new('Normals','WEIGHTED_NORMAL')
pot(.184,.266,.394,-.014,ivory)
pot(.192,.209,.074,-.144,teal)
pot(.245,.245,.012,.186,crema)
bpy.ops.mesh.primitive_torus_add(major_radius=.253,minor_radius=.013)
attach((0,0,.188),ivory)
bpy.ops.mesh.primitive_torus_add(major_radius=.114,minor_radius=.029)
# Flipped by the renderer, handle toward the near paw.
attach((-.30,0,-.022),teal).rotation_euler.x=pi/2
for side in (-1,1):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=28,ring_count=12)
    o=attach((.044*side,0,.193),ivory)
    o.scale=(.071,.121,.009)
    o.rotation_euler.z=-.72*side
def ease(x):
    u=min(1,max(0,x))
    return u*u*(3-2*u)
for t in range(20):
    s.frame_set(25+t)
    lift=ease((t-1)/5)*(1-ease((t-11)/6))
    tilt=ease((t-5)/4)*(1-ease((t-11)/3))
    lip=head.location+head.rotation_euler.to_matrix()@Vector((0,-.91,-.204))
    cup.rotation_euler=(.18*(1-lift)-.48*tilt,0,0)
    edge=cup.rotation_euler.to_matrix()@Vector((0,.25,.185))
    cup.location=Vector((0,-.72,.736)).lerp(lip-edge,lift)
    for side in (-1,1):
        arm=O['Sleeve '+str(side)]
        arm.location=(.406*side,-.18-.21*lift,.91+.22*lift)
        target=cup.location+cup.rotation_euler.to_matrix()@Vector((side*.261,.032,-.056))
        vec=target-arm.location
        arm.rotation_euler=Vector((0,0,-1)).rotation_difference(vec.normalized()).to_euler()
        arm.scale=(1,1,vec.length/.372)
        fist=next(o for o in arm.children if o.name.startswith('Paw'))
        fist.scale=(1,1,1/arm.scale.z**.74)
    s.render.filepath=str(base.parent/'assets'/'staff'/('sip_%02d.png'%t))
    bpy.ops.render.render(write_still=True)
