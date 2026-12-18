"""Seated colleagues' outfits and faces, with a walking rig for the elevator.
Blender -b --factory-startup -t 4 --python art_src/hq_walkers.py
Frame 0 stands, frames 1..5 loop. Sprites face left.
"""
from pathlib import Path
from math import sin, cos, radians, pi, sqrt
from mathutils import Vector
import bpy
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from hq_people import camera, s, out, r, ell, cast, portrait, cable, ivory

alt=radians(27)
view=Vector((0,-cos(alt),sin(alt)))
camera.location=Vector((0,0,1.125/cos(alt)))+view*16
camera.rotation_euler=(-view).to_track_quat('-Z','Y').to_euler()
s.cycles.samples=7

def segment(a,b,radius,color):
    axis=b-a
    ell(*((a+b)/2),radius,radius,axis.length*.5+radius*.43,color,
        axis.to_track_quat('Z','Y').to_euler())

def pose(i,frame):
    for obj in list(r.group.objects):
        bpy.data.objects.remove(obj,do_unlink=True)
    skin,hair,shine,shirt,trim,legs,_=cast[i]
    phase=2*pi*(frame-1)/5
    turn=cos(phase) if frame else 0.
    bob=.038*sin(phase)**2 if frame else .02
    height=Vector((0,0,bob))
    hip=.709+bob
    ell(0,0,.925+bob,.299,.215,.338,shirt)
    ell(0,-.021,1.159+bob,.176,.176,.11,ivory)
    ell(0,-.194,1.061+bob,.128,.038,.142,ivory)
    ell(0,-.227,1.082+bob,.06,.031,.05,trim)
    if i in (0,1):
        cable([(-.174,-.135,1.16+bob),(0,-.229,.878+bob),(.174,-.135,1.16+bob)],.012,trim)
        r.box(0,-.23,.855+bob,.144,.022,.104,ivory,.009)
        r.box(0,-.245,.884+bob,.139,.01,.034,trim,.003)
    for side in [-1,1]:
        x=side*.138
        stride=turn*side
        lift=max(0.,-side*sin(phase)) if frame else 0.
        ankle=Vector((x,-.236*stride,.121+lift*.122))
        joint=Vector((x,0,hip))
        axis=ankle-joint
        # Bend the knee toward local -Y during the passing pose.
        normal=Vector((0,axis.z,-axis.y)).normalized()
        knee=(joint+ankle)*.5+normal*sqrt(max(0,.326**2-axis.length_squared*.25))
        segment(joint,knee,.109,legs)
        segment(knee,ankle,.096,legs)
        ell(*knee,.102,.104,.103,legs)
        foot=ankle+Vector((0,-.054,-.026))
        rot=(radians(12*lift),0,0)
        ell(*foot,.114,.171,.096,'69403a',rot)
        ell(*(foot-Vector((0,0,.058))),.118,.171,.036,'382935',rot)
        shoulder=Vector((side*.266,0,1.066))+height
        elbow=Vector((side*.336,.123*stride,.864+.029*stride**2))+height
        wrist=Vector((side*.356,.258*stride-.077,.695+.087*stride**2))+height
        segment(shoulder,elbow,.097,shirt)
        segment(elbow,wrist.lerp(elbow,.26),.092,shirt)
        segment(wrist.lerp(elbow,.34),wrist.lerp(elbow,.2),.087,ivory)
        ell(*wrist,.083,.089,.098,skin)
    portrait(i,False,skin,hair,shine,trim,13+3*turn)
    head=r.group.objects.get('Nod')
    head.location.z=1.614+bob
    head.rotation_euler.x=radians(-10+2*turn)
    head.rotation_euler.y=radians(1.9*turn)
    root=bpy.data.objects.new('Heading',None)
    r.group.objects.link(root)
    for obj in r.group.objects:
        if not obj.parent and obj!=root: obj.parent=root
    root.rotation_euler.z=radians(-65+3*turn)

for person in (list(map(int,sys.argv[sys.argv.index("--")+1:])) if "--" in sys.argv else range(6)):
    for frame in range(6):
        pose(person,frame)
        s.render.filepath=str(out/f'w{person}_{frame}.png')
        bpy.ops.render.render(write_still=True)
