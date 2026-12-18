"""Posed 3D shop staff and tableware. Render with Blender -b --factory-startup -t 3 -P art_src/shopkeepers.py.
Each sprite has its own head, ear, arm and wrist pose. Lumination and projection
are shared by all cells. The offset in each 200 x 220 frame is (100, 184).
"""
import sys, math, bpy
from math import sin,cos,pi,radians
from mathutils import Vector
from pathlib import Path
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'art_src'))
from hq import b,group
out=root/'assets'/'staff'
out.mkdir(exist_ok=True,parents=True)
# The poses run from neutral and greeting through turning the handle, pressing
# keys, holding the jug, carrying with both paws and passing to the customer.
# yaw, nod, tilt, wrist on camera left, wrist on camera right, eyes
L=(-.41,-.32,1.15)
R=(.41,-.32,1.15)
poses=[
(0,-12,0,L,R,1),(0,-5,1,L,R,0),
(16,-14,4,L,(.64,-.37,1.55),1),(21,-16,8,L,(.73,-.33,1.84),1),
(13,-15,-3,L,(.55,-.44,1.85),1),(28,6,0,(-.28,-.51,1.24),(.36,-.52,1.35),1),
(30,12,1,(-.28,-.52,1.15),(.40,-.56,1.11),0),(-24,-9,-2,(-.48,-.49,1.34),R,1),
(-42,-4,-5,(-.36,-.64,1.61),R,1),(-44,8,4,(-.18,-.66,1.24),(.30,-.48,1.34),1),
(-9,1,-5,(-.34,-.53,1.45),(.36,-.49,1.29),1),(-4,6,-8,(-.19,-.61,1.51),(.30,-.52,1.23),1),
(10,-6,0,(-.27,-.56,1.21),(.27,-.56,1.21),1),(34,-10,0,(-.26,-.59,1.25),(.26,-.59,1.25),1),
(50,-5,3,(-.24,-.66,1.27),(.20,-.66,1.27),1),(56,-9,4,(-.18,-.84,1.29),(.19,-.79,1.27),0)]
colors=[
 ('fff2d6','6bb5a3','215651','ffc260','cap'),
 ('fff2d6','d06143','983c2b','ffcf47','chef'),
 ('fff5dc','78afd8','34577e','ffcf66','cap'),
 ('fff5dd','cd89a3','833f65','e5cb66','cap'),
 ('ffbc78','55938e','245953','f5b853','cat'),
 ('c2b6ba','635386','413654','ffa952','cat')]
cream='fff9e5'
dark='4c2b2e'
def node(name,p,parent=None):
    o=bpy.data.objects.new(name,None)
    b.group.objects.link(o)
    o.location=p
    o.parent=parent
    return o
def globe(parent,p,size,col,rot=(0,0,0)):
    o=b.ball(*p,*size,col,rot)
    o.parent=parent
    return o
def cyl(parent,p,r,h,col,taper=10,rot=(0,0,0)):
    o=b.tube(*p,r,h,col,taper,rot)
    o.parent=parent
    return o
def limb(parent,a,d,w,col):
    o=b.rod(a,d,w,col)
    o.parent=parent
    return o
def pose(index,variant,at):
    yaw,nod,tilt,lw,rw,eyes=poses[index]
    fur,coat,apron,ribbon,style=colors[variant]
    body=node('Torso',at)
    body.rotation_euler.z=radians(yaw*.77)
    head=node('Look',(0,-.018,1.805-.075*(nod>0)),body)
    head.rotation_euler=(radians(nod),radians(tilt),radians(yaw*.23))
    globe(body,(0,0,.95),(.458,.356,.603),coat)
    globe(body,(0,-.192,.904),(.403,.224,.481),apron)
    globe(body,(0,-.414,1.065),(.064,.042,.067),ribbon)
    globe(head,(0,0,0),(.64,.52,.55),fur)
    for sign,wrist in [(-1,lw),(1,rw)]:
        x=sign*.19
        # Forelimb joints are connected even in the high wave and reach poses.
        a=Vector((sign*.337,0,1.16))
        tip=Vector(wrist)
        elbow=(a+tip)*.5+Vector((.135*sign,-.05,-.119))
        limb(body,a,elbow,.154,coat)
        globe(body,elbow,(.154,.154,.154),coat)
        limb(body,elbow,tip,.115,fur)
        globe(body,tip,(.143,.147,.149),fur)
        globe(body,(sign*.206,-.06,.334),(.191,.205,.229),fur)
        globe(body,(sign*.206,-.117,.139),(.19,.252,.13),apron)
        if style=='cat':
            cyl(head,(sign*.37,.008,.463),.22,.521,fur,1,(0,sign*.31,0))
            cyl(head,(sign*.374,-.119,.48),.129,.297,'f29e8d',1,(0,sign*.31,0))
        else:
            bend=.221+sign*tilt*.016
            globe(head,(sign*.28,.02,.647),(.18,.143,.475),fur,(.1,sign*bend,0))
            globe(head,(sign*.285,-.09,.667),(.092,.064,.344),'ffab9d',(.1,sign*bend,0))
        if eyes:
            globe(head,(x,-.49,.045),(.052,.036,.066),dark)
            globe(head,(x-.01,-.521,.066),(.014,.012,.014),cream)
        else:
            for k in [-1,1]:
                limb(head,(x,-.505,.075),(x+.059*k,-.50,.04),.017,dark)
        globe(head,(sign*.327,-.451,-.065),(.094,.035,.051),'f79b90',(0,0,sign*.38))
        globe(head,(sign*.059,-.508,-.081),(.078,.044,.063),cream)
        globe(body,(sign*.116,-.384,1.304),(.132,.061,.093),ribbon,(0,sign*-.31,0))
    globe(head,(0,-.557,-.025),(.055,.031,.04),dark)
    if style=='chef':
        for j in range(6):
            globe(head,(.235*cos(j*pi/3),.18*sin(j*pi/3),.578),(.197,.178,.209),cream)
        cyl(head,(0,0,.459),.355,.18,cream)
    elif style=='cat':
        for j in [-1,0,1]:
            globe(head,(j*.12,-.397,.335),(.044,.041,.108),'a76345',(-.7,0,0))
    else:
        globe(head,(0,0,.461),(.47,.411,.146),apron)
        cyl(head,(0,0,.556),.388,.11,coat)
        cyl(head,(0,0,.646),.076,.076,ribbon)
        for j in range(5):
            globe(head,(.245+.066*cos(j*1.257),-.323,.58+.061*sin(j*1.257)),(.049,.045,.048),ribbon)
        globe(head,(.245,-.365,.58),(.041,.032,.04),cream)
def camera(w,h,pixels):
    global right,up,scene
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene=b.sc=bpy.context.scene
    b.meshes={};b.mats={};b.night=False
    scene.render.engine='CYCLES'
    scene.cycles.samples=6;scene.cycles.use_denoising=True;scene.cycles.max_bounces=2
    scene.render.resolution_x=w;scene.render.resolution_y=h;scene.render.resolution_percentage=100
    scene.render.image_settings.file_format='PNG';scene.render.image_settings.color_mode='RGBA'
    scene.render.film_transparent=True
    scene.view_settings.view_transform='AgX';scene.view_settings.look='AgX - Medium High Contrast'
    scene.world=bpy.data.worlds.new('Sky');scene.world.use_nodes=True
    bg=next(n for n in scene.world.node_tree.nodes if n.type=='BACKGROUND')
    bg.inputs[0].default_value=(.84,.94,1.,1);bg.inputs[1].default_value=.85
    group('Camera')
    data=bpy.data.cameras.new('Studio')
    data.type='ORTHO';data.ortho_scale=max(w,h)/pixels
    camera=bpy.data.objects.new('Lens',data);b.group.objects.link(camera)
    scene.camera=camera
    camera.location=Vector((.067,-.763,.643))*45
    rotation=(-camera.location).to_track_quat('-Z','Y')
    camera.rotation_euler=rotation.to_euler()
    right=(rotation@Vector((1,0,0)))/pixels
    up=(rotation@Vector((0,1,0)))/pixels
    for i,v in enumerate([(5,-7,11),(-7,3,8)]):
        data=bpy.data.lights.new('Diffuse','SUN')
        data.energy=2.35 if i==0 else 1.55
        data.angle=1.14
        data.color=(1,.89,.75) if not i else (.89,.94,1)
        obj=bpy.data.objects.new('Window',data)
        b.group.objects.link(obj)
        obj.rotation_euler=(-Vector(v)).to_track_quat('-Z','Y').to_euler()
def render(name):
    scene.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
if __name__=="__main__":
    camera(1600,2640,74)
    for i in range(len(colors)):
        group('Uniform '+str(i+1))
        for j in range(16):
            pose(j,i,right*(200*(j%8)+100-800)+up*(1320-220*(i*2+j//8)-184))
    bpy.context.preferences.filepaths.save_version=0
    scene.render.filepath='//../assets/staff/keepers.png'
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src'/'shopkeepers.blend'),compress=True)
    render('keepers')
