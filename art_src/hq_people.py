"""Hand-built colleagues for the whole-office diorama.

Blender -b --factory-startup -t 3 --python art_src/hq_people.py
Optionally append -- 0 6 to refresh just those two characters.
Each frame covers three metres square. The seat axis at floor level
projects to (120,210). Render the b pose only briefly during a blink.
"""
from math import pi, sin, cos, radians, sqrt
from pathlib import Path
import bpy
from mathutils import Vector
import sys

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root/'art_src'))
import rooms as r

out = root/'assets'/'hq'/'people'
out.mkdir(exist_ok=True, parents=True)
ids = [int(x) for x in sys.argv[sys.argv.index('--')+1:]] if '--' in sys.argv else range(7)
# skin / hair / highlight / shirt / trim / trousers / degrees of yaw
cast = [
    ('f9cfb2','8a4933','a45d42','52b6a5','ffc15c','43536b', 10),
    ('e9aa82','363145','4c4250','318e87','e6f2cf','37465c', -5),
    ('ffdab7','b35932','db7843','ef8852','ffe4a8','685277', -3),
    ('c88a67','442933','57303b','f3b43d','e16653','294a58', 11),
    ('ffcfba','463b56','554967','648dbf','cc524a','414762', 8),
    ('e4b793','784934','8a5e44','4b729e','ffdb86','354960', -6),
    ('f1be95','514955','95919c','243f50','bb5c36','37354a', 7),
]
ivory='fff6e4'
ink='302431'
bpy.ops.wm.read_factory_settings(use_empty=True)
s=r.sc=bpy.context.scene
r.meshes={}; r.mats={}; r.night=False
s.render.engine='CYCLES'
s.cycles.samples=14
s.cycles.use_denoising=True
s.cycles.max_bounces=3
s.cycles.diffuse_bounces=2
s.cycles.glossy_bounces=1
s.render.resolution_x=s.render.resolution_y=240
s.render.resolution_percentage=100
s.render.film_transparent=True
s.render.image_settings.file_format='PNG'
s.render.image_settings.color_mode='RGBA'
s.view_settings.view_transform='AgX'
s.view_settings.look='AgX - Medium High Contrast'
s.world=bpy.data.worlds.new('Window')
s.world.use_nodes=True
bg=next(n for n in s.world.node_tree.nodes if n.type=='BACKGROUND')
bg.inputs[0].default_value=(.83,.91,1,1)
bg.inputs[1].default_value=.56
r.newgroup('Office lights')
cam=bpy.data.cameras.new('Seat')
cam.type='ORTHO'
cam.ortho_scale=3
camera=bpy.data.objects.new('Desk camera',cam)
r.group.objects.link(camera)
s.camera=camera
yaw,alt=radians(5),radians(40)
view=Vector((sin(yaw)*cos(alt),-cos(yaw)*cos(alt),sin(alt)))
target=Vector((0,0,1.125/cos(alt)))
camera.location=target+view*16
camera.rotation_euler=(-view).to_track_quat('-Z','Y').to_euler()
r.lamp(-3,-4,6,410,4.7,(0,0,1),'ffebcc')
r.lamp(4,-3,3,182,4.5,(0,0,1),'fff3e4')
r.lamp(2,3,5,430,3.8,(0,0,1),'d4ebff')
r.newgroup('Colleague')

def attach(obj, pivot):
    if pivot is not None: obj.parent=pivot
    return obj

def ell(x,y,z,w,d,h,color,rot=(0,0,0),pivot=None):
    return attach(r.ball(x,y,z,w,d,h,color,rot),pivot)

def orb(x,y,z,rad,color,pivot=None):
    return ell(x,y,z,rad,rad,rad,color,pivot=pivot)

def cable(points,rad,color,pivot=None,closed=False):
    curve=bpy.data.curves.new('Fillet','CURVE')
    curve.dimensions='3D'
    curve.bevel_depth=rad
    curve.bevel_resolution=2
    curve.materials.append(r.material(color))
    line=curve.splines.new('POLY')
    line.points.add(len(points)-1)
    for point,coord in zip(line.points,points):
        point.co=(*coord,1.)
    line.use_cyclic_u=closed
    line.use_endpoint_u=True
    obj=bpy.data.objects.new('Fillet',curve)
    r.group.objects.link(obj)
    return attach(obj,pivot)

def glasses(head,metal):
    for side in [-1,1]:
        rim=[]
        for i in range(48):
            t=2*pi*i/48
            x=side*.184+.14*cos(t)
            z=.006+.117*sin(t)
            rim.append((x,-.464+.72*x*x,z))
        cable(rim,.015,metal,head,True)
        cable([(side*.324,-.39,.018),(side*.443,-.157,.01),(side*.443,-.045,-.004)],.014,metal,head)
        orb(side*.325,-.39,.01,.018,'dea350',head)
    cable([(-.047,-.461,.005),(0,-.469,.016),(.047,-.461,.005)],.014,metal,head)

def hair_style(i,h,hair,light,trim):
    def tuft(x,y,z,w,d,a,lean=0,c=None):
        return ell(x,y,z,w,d,a,c or hair,(0,lean,0),h)
    # The crown is extended backward, leaving room for the eyes and nose.
    tuft(0,.026,.215,.469,.458,.293)
    tuft(0,.186,.055,.447,.311,.375)
    if i==0:
        # Loose top knot and diagonal bangs.
        tuft(-.075,.244,.416,.195,.202,.173)
        tuft(-.158,-.261,.259,.271,.173,.117,-.49)
        tuft(.251,-.207,.216,.199,.17,.117,.78)
        for side in [-1,1]:
            tuft(.417*side,-.076,.085,.053,.128,.177)
        tuft(.345,-.286,.201,.068,.037,.034,.55,trim)
    elif i==1:
        for j in range(-2,3):
            tuft(j*.153,-.321+.034*j*j,.248-.014*abs(j),.141,.144,.13,.22*j)
        for side in [-1,1]:
            tuft(side*.423,-.063,.103,.06,.152,.153)
    elif i==2:
        for side in [-1,1]:
            tuft(side*.39,.02,-.025,.117,.227,.32,-side*.18)
            tuft(side*.222,-.268,.239,.207,.147,.129,side*.73)
        # Slim headphones and foam earpads.
        arch=[(.475*cos(j*pi/30),.003,.478*sin(j*pi/30)+.039) for j in range(31)]
        cable(arch,.042,'355267',h)
        for side in [-1,1]:
            tuft(.467*side,-.008,.012,.08,.154,.139,0,'355267')
            tuft(.498*side,-.026,.02,.051,.128,.115,0,trim)
    elif i==3:
        for k in range(9):
            t=k*2*pi/9
            tuft(.335*cos(t),.33*sin(t),.28+.039*sin(3*t),.171,.151,.153,0,light if k%4==1 else hair)
        for side in [-1,1]:
            tuft(.402*side,-.098,.136,.092,.124,.132)
        tuft(-.059,.006,.425,.257,.241,.134)
    elif i==4:
        for side in [-1,1]:
            tuft(.386*side,.085,-.034,.126,.256,.338,side*.035)
            tuft(side*.441,-.109,-.181,.043,.046,.044,0,trim)
        for j in range(-2,3):
            tuft(j*.155,-.318+.032*j*j,.25-.014*abs(j),.115,.126,.144,.13*j)
        for i in [0,1]:
            tuft(.315+.043*i,-.34+.011*i,.178+.046*i,.066,.022,.019,.5,'e3b465')
    elif i==5:
        tuft(.089,-.327,.275,.282,.157,.128,.34)
        tuft(-.292,-.223,.235,.182,.172,.134,-.71)
        for side in [-1,1]:
            tuft(.416*side,-.091,.103,.079,.156,.14)
        tuft(-.067,-.025,.48,.161,.078,.074,.41)
    else:
        # Silver temples and a side part.
        for side in [-1,1]:
            tuft(.41*side,-.073,.117,.07,.169,.141,0,light)
        tuft(.115,-.201,.342,.311,.227,.158,.19)
        tuft(-.262,-.19,.282,.169,.213,.12,-.6)
        tuft(.048,-.351,.372,.185,.06,.041,.18,'736b73')

def portrait(i,blink,skin,hair,highlight,trim,yaw):
    head=bpy.data.objects.new('Nod',None)
    r.group.objects.link(head)
    head.location=(0,-.046 if blink else -.021,1.497 if blink else 1.52)
    head.rotation_euler=(radians(-17 if blink else -23),radians(1.6 if blink else 0), radians(yaw))
    ell(0,0,0,.45,.416,.427,skin,pivot=head)
    hair_style(i,head,hair,highlight,trim)
    for side in [-1,1]:
        ell(side*.438,-.043,-.045,.072,.059,.089,skin,pivot=head)
        ell(side*.444,-.086,-.048,.038,.023,.046,'de917c',pivot=head)
        ell(side*.261,-.331,-.071,.069,.021,.039,'e88681',(0,0,side*.57),head)
        if blink:
            cable([(side*.174+t,-.392+side*.395*t,.004-9*t*t) for t in [-.047,-.025,0,.025,.047]],.015,ink,head)
        else:
            ell(side*.174,-.382,.006,.033,.019,.045,ink,(0,0,side*.41),head)
            orb(side*.174-.006,-.402,.022,.008,ivory,head)
        if i in (1,3,5,6):
            ell(side*.188,-.37,.103,.051,.015,.014,hair,(0,-side*.11,side*.37),head)
    ell(0,-.416,-.043,.031,.021,.018,'be765c',pivot=head)
    cable([(t,-.402,-.117+9*t*t) for t in [-.045,-.024,0,.024,.045]],.009,'713f3b',head)
    if i in (1,4,6): glasses(head,'53434c' if i!=4 else '975744')

def build(i,blink):
    for obj in list(r.group.objects): bpy.data.objects.remove(obj,do_unlink=True)
    skin,hair,highlight,shirt,trim,legs,yaw=cast[i]
    ell(0,0,.838,.315,.221,.344,shirt)
    ell(0,-.023,1.066,.177,.179,.11,ivory)
    ell(0,-.202,.965,.117,.037,.138,ivory)
    ell(0,-.231,.982,.052,.033,.051,trim)
    if i==6:
        ell(0,-.224,.811,.05,.034,.147,trim)
        for side in [-1,1]:
            ell(side*.117,-.176,.934,.048,.047,.174,'426174',(0,side*.34,0))
    elif i in (0,1,4,5):
        cable([(-.174,-.135,1.06),(0,-.231,.806),(.174,-.135,1.06)],.012,trim)
        r.box(0,-.231,.789,.135,.022,.09,ivory,.009)
        r.box(0,-.246,.812,.129,.01,.031,trim,.003)
    for side in [-1,1]:
        x=side*.138
        ell(x,-.134,.581,.123,.268,.127,legs)
        ell(x,-.32,.373,.104,.1,.252,legs)
        ell(x,-.373,.117,.121,.163,.097,'553a3a')
        ell(x,-.379,.066,.12,.161,.041,'332c36')
        # One hand rises a few centimetres during the blink.
        lift=.041 if (side>0)==blink else 0.
        ell(side*.317,-.125,.862,.108,.182,.104,shirt,(.37,0,side*.26))
        ell(side*.314,-.26,.897+lift*.5,.096,.11,.081,ivory)
        ell(side*.264,-.347,.936+lift,.092,.119,.093,skin,(0,0,-side*.32))
    portrait(i,blink,skin,hair,highlight,trim,yaw)

if __name__ == '__main__':
    for idx in ids:
        for blink in (False,True):
            build(idx,blink)
            s.render.filepath=str(out/(str(idx)+('b' if blink else '')+'.png'))
            bpy.ops.render.render(write_still=True)
