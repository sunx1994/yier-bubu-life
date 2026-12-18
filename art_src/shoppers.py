"""Blender -b --factory-startup -t 3 -P art_src/shoppers.py
24 poses per visitor. 144 x 176 cell, floor at (72,148)."""
from pathlib import Path
import sys
from math import cos,sin,radians,pi
sys.path.insert(0,str(Path(__file__).resolve().parent))
from shopkeepers import node,globe,cyl,limb,camera,render,cream,dark,group
import shopkeepers as studio
from mathutils import Vector
customers=[
('ffcfb2','874235','ec9f42','584d68','418375'),
('f4c3aa','4f3342','539b9a','524755','e85d46'),
('bf8365','43292b','d77966','3a6686','f2bd59'),
('ffdcbd','8e8793','7b79ae','584249','f3af42'),
('efaa85','cc7139','629bc8','544678','ffe39d')]
def person(i,n,at):
    skin,hair,shirt,pants,trim=customers[i]
    # 0..7 side stride, 8..11 entering, 12..15 leaving,
    # 16..18 idle and 19..21 comparing, 22..23 receiving.
    yaw=-58 if n<8 or n in (16,22,23) else (176 if n<12 or n in (17,19,20) else -6)
    phase=2*pi*(n/8 if n<8 else (n%4)/4)
    stride=sin(phase) if n<16 else 0
    bob=.036*abs(stride) if n<16 else 0.
    if n==20: bob=-.062
    root=node('Walk',at)
    root.rotation_euler.z=radians(yaw)
    body=node('Hip',(0,0,.684+bob),root)
    globe(body,(0,0,.213),(.311,.235,.359),shirt)
    globe(body,(0,0,.452),(.196,.203,.094),cream)
    for sign in [-1,1]:
        globe(body,(sign*.313,0,.32),(.117,.12,.117),shirt)
        a=Vector((sign*.279,0,.336))
        q=Vector((sign*.355,.23*stride*sign-.058,-.041))
        if n in (19,20,21,22,23) and (n!=19 or sign==1):
            q=Vector((sign*.224,-.495,.375 if n==19 else .24 if n in [20,22] else .14))
        e=(a+q)*.5+Vector((.045*sign,-.037,-.05))
        limb(body,a,e,.109,shirt);limb(body,e,q,.086,shirt)
        globe(body,e,(.108,.109,.106),shirt)
        globe(body,q,(.089,.098,.104),skin)
        x=sign*.142
        hip=Vector((x,0,.687+bob))
        ankle=Vector((x,-.243*stride*sign,.129+max(0.,cos(phase)*sign)*.128 if n<16 else .129))
        knee=(hip+ankle)*.5+Vector((0,-.06-.058*max(0,cos(phase)*sign) if n<16 else -.037,0))
        limb(root,hip,knee,.113,pants);limb(root,knee,ankle,.098,pants)
        globe(root,knee,(.111,.112,.112),pants)
        globe(root,ankle+Vector((0,-.059,-.03)),(.127,.174,.107),dark)
        globe(root,ankle+Vector((0,-.059,-.079)),(.127,.174,.048),cream)
    head=node('Gaze',(0,-.044,.879),body)
    head.rotation_euler.x=radians(9 if n in (20,21) else -16+2*stride)
    head.rotation_euler.z=radians(15 if n==19 else -15 if n==20 else 3*stride)
    globe(head,(0,0,0),(.473,.419,.448),skin)
    globe(head,(0,.073,.161),(.496,.434,.397),hair)
    for j in range(5):
        globe(head,((j-2)*.159,-.32+.026*(j-2)**2,.253+.047*cos(j+2*i)),(.15,.11,.156),hair)
    for side in [-1,1]:
        globe(head,(side*.44,-.004,-.033),(.074,.081,.085),skin)
        globe(head,(side*.167,-.397,-.024),(.034,.029,.054),dark)
        globe(head,(side*.279,-.345,-.11),(.068,.033,.046),'f49083')
        if i in [0,4]:
            globe(head,(side*.358,.167,.08),(.167,.165,.291),hair)
        if i==3:
            for j in range(12):
                a=j*pi/6
                da=pi/6
                limb(head,(side*.166+.117*cos(a),-.424,-.016+.097*sin(a)),(side*.166+.117*cos(a+da),-.424,-.016+.097*sin(a+da)),.012,dark)
    globe(head,(0,-.41,-.126),(.047,.019,.022),'a05246')
    if i==0:
        globe(head,(.105,.12,.556),(.186,.182,.182),hair)
        cyl(head,(.105,.12,.501),.157,.067,trim)
    elif i in (1,4):
        globe(head,(0,0,.435),(.474,.409,.18),trim)
        globe(head,(0,0,.61),(.095,.095,.097),trim)
        globe(head,(0,-.225,.354),(.418,.331,.063),trim)
    elif i==2:
        for j in range(7):
            globe(head,(.352*cos(j*.899),.218*sin(j*.899),.34),(.166,.178,.195),hair)
    if i in (1,2,4):
        globe(body,(0,.208,.222),(.261,.145,.291),trim)
        globe(body,(0,.316,.178),(.219,.063,.142),dark)
        globe(body,(0,.361,.188),(.185,.027,.092),trim)
    else:
        globe(body,(0,-.229,.304),(.118,.04,.09),trim)
        globe(body,(0,-.257,.301),(.041,.022,.041),cream)
camera(144*12,176*10,68)
for i in range(5):
    group('Visitor '+str(i+1))
    for j in range(24):
        person(i,j,studio.right*(144*(j%12)+72-864)+studio.up*(880-176*(i*2+j//12)-148))
render('visitors')
