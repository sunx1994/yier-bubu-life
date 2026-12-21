"""Original ceramic cup and spoon actions, retargeted to the plush muzzle."""
import bpy
from math import pi
from mathutils import Vector
def material(name,code):
    m=bpy.data.materials.new(name)
    m.diffuse_color=tuple((v/255.)**2.2 for v in bytes.fromhex(code))+(1.,)
    m.roughness=.4
    return m
def item(parent,name,pos,mat):
    o=bpy.context.object
    o.name=name;o.parent=parent;o.location=pos
    o.data.materials.append(mat)
    for p in o.data.polygons:p.use_smooth=True
    return o
def setup(tag,root):
    global cup,spoon,bite,shaft
    def oval(parent,name,pos,scale,mat):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=18)
        o=item(parent,name,pos,mat);o.scale=scale
        return o
    if tag=='bite':
        spoon=oval(root,'Spoon',(0,0,0),(.104,.154,.046),material('Enamel','a2bed0'))
        bite=oval(root,'Mouthful',(0,0,0),(.091,.091,.067),material('Bite','ffa840'))
        shaft=oval(root,'Handle',(0,0,0),(.029,.029,.29),material('Grip','5a7e83'))
        return
    cup=bpy.data.objects.new('Latte',None)
    bpy.context.scene.collection.objects.link(cup);cup.parent=root
    ivory=material('Stoneware','fff4dc');teal=material('Pine','227068');coffee=material('Espresso','b16639')
    for r1,r2,h,z,m in [(.184,.266,.394,-.014,ivory),(.192,.209,.074,-.144,teal),(.245,.245,.012,.186,coffee)]:
        bpy.ops.mesh.primitive_cone_add(vertices=48,radius1=r1,radius2=r2,depth=h)
        o=item(cup,'Latte',(0,0,z),m)
        mod=o.modifiers.new('Rounded','BEVEL');mod.width=.012;mod.segments=3
        o.modifiers.new('Normals','WEIGHTED_NORMAL')
    bpy.ops.mesh.primitive_torus_add(major_radius=.253,minor_radius=.013)
    item(cup,'Rim',(0,0,.188),ivory)
    bpy.ops.mesh.primitive_torus_add(major_radius=.114,minor_radius=.029)
    item(cup,'Handle',(-.30,0,-.022),teal).rotation_euler.x=pi/2
    for side in [-1,1]:
        oval(cup,'Foam',(.044*side,0,.193),(.071,.121,.009),ivory).rotation_euler.z=-.72*side
def smooth(x):
    x=min(1,max(0,x));return x*x*(3-2*x)
def animate(tag,t,head,arms,legs,paws):
    lip=head.location+head.rotation_euler.to_matrix()@Vector((0,-.975,-.309))
    if tag=='sip':
        lift=smooth((t-1)/5)*(1-smooth((t-11)/6))
        tilt=smooth((t-5)/4)*(1-smooth((t-11)/3))
        cup.rotation_euler=(.18*(1-lift)-.48*tilt,0,0)
        cup.location=Vector((0,-.762,.74)).lerp(lip-cup.rotation_euler.to_matrix()@Vector((0,.25,.185)),lift)
    else:
        k=smooth((t-1)/6)*(1-smooth((t-10)/7))
        tip=Vector((-.212,-1.19,.92)).lerp(lip+Vector((0,-.04,-.048)),k)
        grip=tip+Vector((.43,.194,.077-.23*k))
        spoon.location=tip;spoon.rotation_euler=(.1,.13*k,-.72)
        bite.location=tip+Vector((0,0,.062));bite.hide_render=t>=8
        shaft.location=tip.lerp(grip,.58);shaft.rotation_euler=(grip-tip).to_track_quat('Z','Y').to_euler()
    for side,a,l,paw in zip([-1,1],arms,legs,paws):
        l.rotation_euler=(-1.05 if tag=='sip' else -1.11,-side*.1,0)
        if tag=='sip':
            a.location=(.406*side,-.18-.21*lift,.91+.22*lift)
            target=cup.location+cup.rotation_euler.to_matrix()@Vector((side*.261,.032,-.056))
        else:
            a.location=(side*.39,-.14-.11*k,.93+.13*k)
            target=grip if side>0 else Vector((-.443,-.42,.72))
        d=target-a.location
        a.rotation_euler=Vector((0,0,-1)).rotation_difference(d.normalized()).to_euler()
        a.scale=(1.064,1.064,d.length/(.372 if tag=='sip' else .382))
        paw.scale=(1,1,1/a.scale.z**.75)
