"""Tiny café crossing. From project root:
Blender -b --factory-startup -t 4 --python-exit-code 1 --python art_src/street.py
Dimensions are projected pixels. (x, y) is a point on the ground. 
The top of a post at (x, y) with height h appears at (x, y - h).
"""
import bpy, bmesh, math, random, os, sys
from pathlib import Path
from mathutils import Vector
from math import sin, cos, pi

root = Path(__file__).resolve().parent.parent
preview = '--preview' in sys.argv
west = '--west' in sys.argv
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
rng = random.Random(655)
a = math.radians(33)
X, Y, Z = 0.01, 0.01/sin(a), 0.01/cos(a)
cache, mats = {}, {}
def p(x, y, z):
    return Vector(((x-1280)*X, (360-y)*Y, z*Z))
def group(label):
    global grp
    grp = bpy.data.collections.new(label)
    sc.collection.children.link(grp)
def obj(label, data, pos):
    o = bpy.data.objects.new(label, data)
    grp.objects.link(o)
    o.location = pos
    return o
def rgb(code):
    channels=tuple(((n/255+0.055)/1.055)**2.4 if n>10 else n/3294.6 for n in bytes.fromhex(code))
    # Muted, slightly chalky toy-paint palette.
    base=sum(channels)*.035
    return tuple(c*.895+base+.005 for c in channels)+(1.,)
def mat(code):
    if code not in mats:
        m=bpy.data.materials.new(code)
        m.diffuse_color=rgb(code)
        m.roughness=.71
        mats[code]=m
    return mats[code]
def make_geo(key, code, op, size, r=0., sides=20, top=1.):
    if key in cache:
        return cache[key]
    bm=bmesh.new()
    sx,sy,sz=size
    if op=='box':
        bmesh.ops.create_cube(bm,size=1.)
        bmesh.ops.scale(bm,verts=list(bm.verts),vec=Vector(size))
    if op=='cylinder':
        bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=False,segments=sides,radius1=sx/2,radius2=sx/2*top,depth=sz)
    if op=='sphere':
        bmesh.ops.create_uvsphere(bm,u_segments=16,v_segments=10,radius=.5)
    if r>0:
        bmesh.ops.bevel(bm,geom=list(bm.edges),offset=min(r,min(size)*.47),segments=3,affect='EDGES',profile=.5,clamp_overlap=True)
    me=bpy.data.meshes.new(op)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat(code))
    if op=='sphere' or r>0:
        me.polygons.foreach_set("use_smooth", [True]*len(me.polygons))
    if r>0 and op=='box':
        ir=min(r,min(size)*.47)
        q=tuple(d/2-ir for d in size)
        vnorm=[]
        for v in me.vertices:
            vnorm.append(Vector([b-min(t,max(-t,b)) for b,t in zip(v.co,q)]).normalized())
        me.normals_split_custom_set_from_vertices(vnorm)
    cache[key]=me
    return me
def box(x,y,b,w,d,h,c,r=1.2,name='Block'):
    key=('box',w,d,h,r,c)
    me=make_geo(key,c,'box',(w*X,d*Y,h*Z),r*X)
    return obj(name,me,p(x,y,b+h*.5))
def cyl(x,y,b,r,h,c,t=1.,bevel=1.,n=24):
    key=('cyl',r,h,c,t,bevel,n)
    me=make_geo(key,c,'cylinder',(2*r*X,2*r*X,h*Z),bevel*X,n,t)
    return obj('Turned wood',me,p(x,y,b+h*.5))
def oval(x,y,z,w,d,h,c):
    me=make_geo(('ball',c),c,'sphere',(1,1,1))
    o=obj('Bead',me,p(x,y,z)); o.scale=(w*X,d*Y,h*Z)
    return o
def rod(a,b,r,c):
    v=p(*b)-p(*a)
    h=round(v.length/Z,3)
    o=cyl(0,0,0,r,h,c,bevel=.1,n=10)
    o.location=(p(*b)+p(*a))/2
    o.rotation_euler=v.to_track_quat('Z','Y').to_euler()
    return o
def ring(x,y,z,r,t,c,vertical=False):
    key=('rim',r,t,c)
    if key not in cache:
        pts=[]; polys=[]
        for i in range(32):
            for j in range(8):
                theta=i*pi/16
                phi=j*pi/4
                rr=(r+t*cos(phi))*X
                pts.append((rr*cos(theta),rr*sin(theta),t*sin(phi)*X))
                k=i*8+j
                l=i*8+(j+1)%8
                polys.append((k,(k+8)%256,(l+8)%256,l))
        me=bpy.data.meshes.new('Rim')
        me.from_pydata(pts,[],polys); me.materials.append(mat(c))
        me.polygons.foreach_set("use_smooth", [True]*len(polys))
        cache[key]=me
    o=obj('Rim',cache[key],p(x,y,z))
    if vertical:o.rotation_euler.x=pi/2
    return o
font=bpy.data.fonts.load('/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf')
def label(x,y,z,s,txt,c):
    f=bpy.data.curves.new(txt,type='FONT'); f.body=txt; f.font=font
    f.align_x='CENTER'; f.align_y='CENTER'
    f.size=s*Z; f.extrude=.009; f.bevel_depth=.004; f.bevel_resolution=2
    f.materials.append(mat(c))
    o=obj(txt,f,p(x,y,z)); o.rotation_euler.x=pi/2
    letters.append(o)
def choose(*v):return rng.choice(v)
letters=[]
chalk='fff1ce'; stone='eddfcc'; pearl='f7efe6'; lead='41404a'; iron='4d4c52'; brass='eac36f'; wood='aa6a47'; dark='674637'
glass='6aa5bd'; ice='abd5eb'; teal='345f65'
grass=['7cb25e','78a850','97c55b','8ab353','67974b']
group('01  Board and pavement')
box(1280,360,-60,3100,1500,60,'818ca0',0,'Road')
for x in (500,2060):
    box(x,412,-.25,1260,137,.30,'999dab',0,'Main road')
for side in [-1,1]:
    edge=1280+150*side
    for dy in [-1,1]:
        yy=355 if dy<0 else 470
        box(edge+side*800,yy+dy*450,.1,1600,900,6.9,'d3c7bf',4,'Kerb')
        # Brick bond on the walkway and pale concrete coping stones.
        for i in range(22):
            row=13+16*i
            stop=1200 if dy<0 and i<5 else 74
            start=6
            while start<stop:
                length=min(39 if start>6 or i%2 else 19,stop-start)
                if length<3:break
                shade=choose('e1d1c3','efded1','e5d6c9','e4d5cb')
                box(edge+side*(start+length/2),yy+dy*row,6.8,length-1,15.3,1.2,shade,.75)
                start+=length
        for i in range(12):
            box(edge+side*3,yy+dy*(18+32*i),6.8,6,31.5,2,'f9f1e9',.8)
        for i in range(26):
            box(edge+side*(33+51*i),yy+dy*3,6.8,50.7,6,2,'f9f1e9',.8)
        for i in range(5):
            box(edge+side*(23+i*7),yy+dy*27,8,6.7,12,.7,'e8cc88',.6)
    for offset in [-3,3]:
        box(edge+side*655,412+offset,0,1190,3,.35,'f4d274',.16,'Centerline')
    for i in range(5):
        box(edge+side*22,370+i*21,0,68,11,.56,'fff8ed',.54,'Crossing')
    box(edge+side*68,412,0,4,108,.44,'fbf6f2',.15)
    box(edge-side*11,412,0,4,108,.44,'fbf6f2',.15)
for i in range(5):
    box(1280,-12+70*i,0,5,35,.4,'f4f4f2',.14)
for y in [327,500]:
    for i in range(10):
        box(1154+28*i,y,0,16,44,.57,'fff7ef',.5,'Crossing')
for i in range(5):
    box(1280,560+65*i,0,5,31,.4,'fff7ef',.12)
for s in [-1,1]:
    x=1280+s*45; y=412+s*23
    box(x,y,0,45,4,.4,'fffcf5',.15)
    for a1 in [-1,1]:
        o=box(x+s*15,y+a1*4,0,20,4,.45,'fffcf5',.16); o.rotation_euler.z=a1*s*.72
group('02  Park and wooden terrace')
box(2030,657,7,1040,365,2,'a6c575',5,'Grass')
box(95,659,7,1170,368,2,'a4c576',5,'Grass')
for x1,x2 in [(1514,2560),(0,674)]:
    for _ in range(65):
        x=rng.uniform(x1,x2); y=rng.uniform(480,710)
        oval(x,y,9,rng.uniform(4,13),3,.9,choose('b8d889','c9df93','9fc377'))
for i in range(21):
    for j in range(3):
        box(745+127*j,485+15*i,7.23,126.5,14.7,2.3,choose('c69373','cf9e7c','d19c71'),.7)
for edge,sgn in [(1067,-1),(1494,1)]:
    box(edge,636,7,7,321,4,'f6e8d7',3)
    box(edge+sgn*610,480,7,1215,8,4,'f6e8d7',3)
    for i in range(16):
        x=edge+sgn*i*79
        if i>0 and ((i not in (3,4)) or sgn>0):
            for z in [14,24]:
                box(x-sgn*39.5,490,z,79,4,5,'eaddcf',1.7,'Rail')
        if i==3 and sgn<0: continue
        box(x,490,9,14,8,29,'f5f3ea',1.8,'Fence post')
        box(x,490,35,15,9,4,'fff9e8',1.6)
    for i in range(5):
        y=490+46*(i+1)
        for z in [14,24]:
            box(edge,y-23,z,6,46,5,'eaddcf',1.7)
        box(edge,y,9,14,8,29,'f5f3ea',1.8,'Fence post')
        box(edge,y,35,15,9,4,'fff9e8',1.6)

def pot(x,y,s=1,b=8):
    c=choose('c7814f','b5734e','e7ae85')
    cyl(x,y,b,12*s,24*s,c,1.36,1.6)
    cyl(x,y,b+21*s,18*s,5*s,c)
    cyl(x,y,b+26*s,14*s,1*s,'684935')
    for i in range(11):
        t=i*pi*2/11
        o=oval(x+cos(t)*10*s,y+sin(t)*5*s,b+(31+i%3*4)*s,14*s,8*s,(22+i%4*4)*s,choose(*grass))
        o.rotation_euler=(sin(t),cos(t),0)
    oval(x,y,b+42*s,13*s,6*s,21*s,'93bd5a')
def hedge(x,y,w=75):
    box(x,y,8,w,25,23,'b18565',3)
    box(x,y,24,w+3,26,6,'debc98',1)
    box(x,y,30,w-6,22,20,'67984c',7)
    for i in range(int(w/3)):
        oval(x+rng.uniform(-w*.42,w*.42),y+rng.uniform(-7,7),rng.uniform(38,48),20,11,15,choose(*grass))
def table(x,y,s=.9,b=8):
    cyl(x,y,b,15*s,4,iron)
    cyl(x,y,b+3,3*s,35*s,iron)
    cyl(x,y,b+35*s,36*s,6*s,'b9764c',bevel=2.)
    cyl(x,y,b+41*s,14*s,2*s,pearl)
    cyl(x,y,b+43*s,7*s,10*s,pearl,1.28)
    cyl(x,y,b+53*s,7*s,.7,dark)
    ring(x+8*s,y,b+48*s,4*s,1.6*s,pearl,True)
    for sign in [-1,1]:
        cx=x+sign*56*s
        cyl(cx,y,b+19*s,18*s,5*s,wood)
        for i in [-1,1]:
            for j in [-1,1]:
                rod((cx+12*i*s,y+8*j*s,b),(cx+8*i*s,y+5*j*s,b+20*s),1.9*s,iron)
            rod((cx+sign*11*s,y+i*7*s,b+21*s),(cx+sign*18*s,y+i*7*s,b+43*s),2*s,iron)
        box(cx+sign*17*s,y,b+33*s,6*s,20*s,13*s,wood,2.5).rotation_euler.y=sign*.23
def menu(x,y):
    c='ba804e'
    for sign in [-1,1]:
        for k in [-1,1]:
            rod((x+sign*21,y+k*12,8),(x+sign*19,y,60),2.5,c)
    box(x,y+6,14,44,3,46,c,3).rotation_euler.x=.34
    box(x,y+7.8,17,38,3,40,'365258',2).rotation_euler.x=.34
    label(x,y+8,47,10,'MENU',chalk)
    for i,w in enumerate([14,24,21,19]):
        box(x,y+11+i,40-i*5,w,1,1.25,pearl,.25)
def window(x,b,w,h,c,split=True,awning=False):
    box(x,282,b,w,7,h,c,3)
    box(x,285,b+6,w-13,2,h-12,choose(glass,'6096b4','6997ad'),1)
    o=box(x-w*.19,286.1,b+h*.32,w*.085,.4,h*.67,'98c9df',.2)
    o.rotation_euler.y=.46
    o=box(x-w*.30,286.16,b+h*.47,w*.025,.4,h*.51,'98c9df',.2)
    o.rotation_euler.y=.46
    if split:
        box(x,286,b+4,5,3.6,h-9,c,1)
        box(x,286,b+h*.68,w-4,3.6,5,c,1)
    box(x,285,b-4,w+10,10,7,stone,2.)
    box(x,285,b+h-3,w+12,10,8,stone,2.)
    if awning:awning_at(x,w+20,b+h-8,('478a79','a5d8b8'))
def door(x,w,h,c,double=False):
    box(x,282,8,w,7,h,c,3)
    box(x,286,14,w-12,2,h-13,'95c6d5',1.2)
    for i in range(2 if double else 1):
        xx=x if not double else x-w*.25+w*.5*i
        for l in [0,12]:
            box(xx-10+l,287.4,8+h*.38,8 if l==0 else 3,.5,h*.5,'bfdde2',.16).rotation_euler.y=.46
    if double:
        box(x,288,8,6,3,h,c)
    box(x,288,8+h*.78,w-6,3,6,c)
    for sign in ([-1,1] if double else [1]):
        xx=x+sign*(10 if double else w/2-13)
        box(xx,290,8+h*.29,5,3,23,brass,2.)
    box(x,292,8,w+17,16,3.6,stone,1.7)
    box(x,306,7.9,w*.8,11,1.3,'c09669')
def wall(x,w,h,c,variants=None,tile=52,bottom=8):
    box(x,139,bottom,w,280,h,c,4)
    if variants:
        for i in range(int(h/19)):
            xx=x-w/2
            while xx<x+w/2-1:
                ww=min(tile/2 if xx==x-w/2 and i%2==0 else tile,x+w/2-xx)
                box(xx+ww/2,279,bottom+i*19,ww-.9,2,18.4,choose(*variants),.68,'Brick')
                xx+=ww
    box(x,281,bottom,w+2,7,9,c,2)
def awning_at(x,w,b,colors,num=None):
    num=num or int(w/27)
    v=w/num
    for i in range(num):
        xx=x-w/2+v*(i+.5)
        box(xx,294,b,v-.22,29,6,colors[i%2],2).rotation_euler.x=.46
        box(xx,306,b-18,v-.22,6,15,colors[i%2],4)
def ac(x,y,b):
    box(x,y,b,76,30,6,'938f8a',3)
    box(x,y,b+5,67,27,32,'dfd8cc',2)
    rod((x-11,y+13,b+21),(x-11,y+14,b+21),15,'736d66')
    for i in range(4):
        ring(x-11,y+14.4,b+21,3+i*3.3,1,'afa89e',True)
    box(x+13,y+13,b+6,1.8,1,27,'948c7f')
    box(x+22,y+14,b+24,11,2,4,'82bbcd')
def cafe(x,w,dx,green=False):
    body='598a7f' if green else 'ecdcc8'
    top='c09072' if green else 'f9f0e5'
    slat=('609575','b5d8a6') if green else ('558955','a9dc86')
    ink='345f5b' if green else '6c4229'
    wall(x,w,207,body)
    box(x,157,210,w+8,256,14,top,4)
    box(x,161,223,w-22,217,3,'d0b69f' if green else 'd7d2cc',3)
    box(x,277,223,w+7,14,8,top,2)
    for s in [-1,1]:box(x+s*(w/2-4),160,223,14,237,8,top,2)
    ac(x-w*.31,255,226)
    box(x+w*.32,255,226,28,20,19,stone,3)
    box(x+w*.32,255,244,34,24,3,pearl,1.2)
    box(x,286,160,w-51,14,50,'f3d698' if green else 'ec9e4f',7)
    if green:box(x,293,165,w-61,4,40,'f8e5bb',4)
    mark=dark if green else chalk
    label(x+19,295.4,186,39,'COFFEE',mark)
    xx=x-99
    box(xx,295,177,24,3,16,mark,5)
    box(xx,295,173,28,3,2.6,mark,1)
    ring(xx+12,295,186,6,2,mark,True)
    for k in [-1,1]:box(xx+4*k,295,195,2,2,6,mark)
    # coffee bar windows, entrance and framed menu prints
    left=x-w/2+38
    right=x+w/2-38
    windows=[((left+dx-47)/2,dx-47-left), ((right+dx+47)/2, right-dx-47)]
    door(dx,85,134,ink)
    for wx,ww in windows:
        nprints=max(1,int(ww/46))
        window(wx,39,ww,99,ink,False)
        box(wx,286,8,ww+5,9,31,ink,2)
        for i in range(nprints):
            px=wx-ww/2+(i+.5)*ww/nprints
            box(px,287,68,37,4,38,wood,2.2)
            box(px,289,71,31,2,32,choose('ffdbad','ffe7b8','e3dcc9'))
            if i%2==0:
                oval(px,291,86,21,6,16,'cc8654')
                for s in [-1,0,1]:
                    box(px+s*5,294,85,2,1.3,7,chalk).rotation_euler.y=.32
            else:
                box(px,291,80,17,3,13,'d48248',3)
                ring(px+8,291,86,4,1.4,wood,True)
            box(px,291,75,15,2,1.5,ink)
    awning_at(x,w-37,134,slat)
    if green:
        table(x-103,308,.78)
        table(x+100,308,.78)
    else:
        table(x-89,308,.94)
        table(x+157,308,.69)
    for s in [-1,1]:pot(x+s*(w/2-21),296,.93)
    menu(x+(w/2+17)*(-1 if green else 1),310)
if not west:
    group('03  Office')
    wall(371,426,355,'d6b891',('e1bc94','d9b78f','e4c399','d9b286'),tile=65)
    box(371,285,145,432,17,18,'966046',3)
    box(371,285,160,433,20,7,'f4d6ab',2)
    for x in [230,371,512]:window(x,189,89,82,'485862')
    for x in [225,517]:
        window(x,35,84,83,teal,False)
        hedge(x,296,92)
    door(370,148,133,teal,True)
    box(370,289,121,168,12,33,teal,4)
    label(370,296,137,24,'OFFICE',chalk)
    for x in [179,563]:box(x,283,8,22,9,136,'f5e4c9',2)
    group('04  Orange café')
    cafe(833,487,900)
    group('05  Mint café')
    cafe(1675,390,1670,True)
else:
    group('03  Flower shop')
    wall(371,426,250,'f6d5d8',('f8e0e2','f3c9ce','fbe7e4','efc3c8'),tile=65)
    box(371,285,168,432,17,16,'c86b78',3)
    box(371,285,182,433,18,6,'ffe4ea',2)
    for x in [230,512]:window(x,168,96,78,'c45b6a')
    window(371,150,110,70,'fff6f8')
    door(370,120,133,'c45b6a',True)
    box(370,289,148,210,12,30,'c45b6a',4)
    label(370,296,162,22,'FLOWERS',pearl)
    awning_at(371,390,168,('e25b78','ffd6e0'))
    for i,x in enumerate(range(200,560,52)):
        pot(x,304,.72+(i%3)*.16)
    group('04  Clothes')
    wall(833,470,214,'efe4f6')
    box(833,157,214,478,250,14,'d7c4ea',4)
    box(833,286,158,400,14,46,'f4eefb',5)
    label(833,295,176,30,'CLOTHES',pearl)
    door(900,88,134,'6d4d86')
    window(700,40,150,96,'6d4d86',False)
    window(1040,40,150,96,'6d4d86',False)
    awning_at(833,430,150,('c9a6e2','fff1fb'))
    for x,h in ((760,118),(980,132),(1120,104)):
        cyl(x,300,8,16,h,'f7f2fb')
        box(x,300,h+8,34,8,28,'e7d2f2',3)
        ball_like = oval(x,302,h+28,18,10,16,'6d4d86')
    group('05  Snacks')
    wall(1675,390,210,'ffe0b8')
    box(1675,157,210,398,250,14,'e8a15a',4)
    box(1675,286,156,330,14,44,'fff6df',5)
    label(1675,295,174,28,'SNACKS',pearl)
    door(1670,86,134,'c45a32')
    window(1520,42,140,90,'c45a32',False)
    window(1830,42,130,90,'c45a32',False)
    awning_at(1675,350,148,('e23b2f','ffd15a'))
    for x in (1505,1760,1888):
        table(x,308,.72)
        oval(x,310,78,16,8,10,'f89630')
group('06  Home')
wall(2154,560,201,'bb8369',('bf866b','cd9775','b77e63','c18a6e'),tile=50,bottom=157)
wall(2154,562,149,'c6b096',('d6c4a9','d5c0a6','d6bfa0','d6c5af'),tile=91)
box(2154,286,153,574,15,8,'f3debf',2.5)
for x in (1959,2092,2220,2351):window(x,185,80,86,'36555d')
door(2220,97,135,'35756d')
for x in (1987,2350):window(x,37,131,84,teal,False,True)
hedge(2351,297,128)
table(1987,308,.94)
pot(2141,290,1.05)
box(2110,285,82,42,5,24,'8a694c',2)
label(2110,288,94,12,'67A',chalk)
box(2132,286,44,41,4,30,'b68963')
box(2132,288,47,34,3,24,'f3dbb3')
for i in range(4):box(2132,290,51+i*4,21-i%2*5,1,1,'867968')
box(2299,296,8,5,4,44,lead)
box(2299,296,46,33,14,22,'b44737',5)
box(2299,303,58,19,2,3,'723625')
group('07  Neighbours')
for x,st,c in [(8,'BAKERY','dfb56b'),(2586,'BOOKS','71a199')]:
    wall(x,292,352,c)
    box(x,285,150,284,16,53,c,4)
    label(x,294,177,36,st,pearl)
    door(x-79,77,131,dark)
    window(x+53,38,145,88,dark,False)
    awning_at(x,273,130,('d47250','ffe9c4'))
    for xx in (x-75,x+75):window(xx,225,92,82,teal)
    hedge(x+57,298,120)
group('08  Street furniture')
def lamp(x,y,side=1):
    cyl(x,y,8,10,9,lead,.85)
    cyl(x,y,16,7,28,iron,.66)
    cyl(x,y,42,4,137,lead,.91)
    cyl(x,y,177,5,6,iron,.76)
    oval(x,y,184,9,5,8,lead)
    ex=x+side*43
    rod((x,y,163),(ex,y,163),3,lead)
    rod((x,y,179),(ex,y,163),1.4,lead)
    cyl(ex,y,148,3,15,lead)
    cyl(ex,y,139,15,11,lead,.32)
    cyl(ex,y,137,16,4,iron)
    oval(ex,y,129,22,12,15,'ffe8a8')
    box(x,y+3,66,15,5,33,'655653',1.4)
    box(x,y+5,68,13,3,20,'c05242')
    box(x,y+7,78,9,1,2,pearl)
    for zz in (100,165,49):cyl(x,y,zz,5.1,3,iron)
for x,d in [(141,1),(594,-1),(1048,-1),(1510,1),(1881,1),(2446,-1)]:
    lamp(x,336,d)
table(782,552,1.24,10)
table(973,552,1.24,10)
pot(1062,565,1.25)
pot(702,531,1.12)
x,y=1531,539
cyl(x,y,9,24,47,'505457',1.09)
cyl(x,y,56,23,1,'373b3e')
for i in range(22):
    t=i*pi/11
    cyl(x+24*sin(t),y+13*cos(t),10,1.7,44,'737472',1.12,.2,8)
ring(x,y,57,26,3,'686969')

group('09  Sky and lens')
cam=bpy.data.cameras.new('Orthographic')
cam.type='ORTHO'; cam.ortho_scale=25.6
sc.camera=obj('Town panorama',cam,Vector((0,-42*cos(a),42*sin(a))))
sc.camera.rotation_euler.x=pi/2-a
def lamp_sky(name,pos,energy,tint,scale):
    light=bpy.data.lights.new(name,'AREA')
    light.shape='DISK';light.size=scale; light.energy=energy; light.color=tint
    o=obj(name,light,Vector(pos))
    o.rotation_euler=(-o.location).to_track_quat('-Z','Y').to_euler()
lamp_sky('Afternoon',(-6,-7,15),800,(1,.92,.88),14)
lamp_sky('Sky',(7,2,10),340,(.86,.91,1),12)
sc.world=bpy.data.worlds.new('Powder blue')
sc.world.color=(.48,.52,.6)
sun=bpy.data.lights.new('Winter sunlight','SUN');sun.energy=1.14
sun.angle=.37;sun.color=(1,.92,.81)
o=obj('Daylight',sun,Vector((10,-8,20)))
o.rotation_euler=(-o.location).to_track_quat('-Z','Y').to_euler()
sc.view_settings.view_transform='Khronos PBR Neutral'
sc.render.engine='CYCLES';sc.cycles.device='CPU'
sc.cycles.samples=3 if preview else 14
sc.cycles.use_denoising=True; sc.cycles.max_bounces=3; sc.cycles.diffuse_bounces=2
sc.render.resolution_x=2560;sc.render.resolution_y=720
sc.render.resolution_percentage=50 if preview else 100
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGB'
sc.render.filepath=str(root/'assets'/('street_west.png' if west else 'street.png'))
if '--district' in sys.argv:
    sys.path.insert(0,str(root/'art_src'))
    import district
    district_name=district.build(sys.modules[__name__])
bpy.context.view_layer.update()
for ob in letters:ob.select_set(True)
bpy.context.view_layer.objects.active=letters[0]
bpy.ops.object.convert(target='MESH')
bpy.ops.object.select_all(action='DESELECT')
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.region_3d.view_perspective='CAMERA'
        area.spaces.active.overlay.show_overlays=False
        area.spaces.active.shading.color_type='MATERIAL'
        area.spaces.active.shading.show_cavity=True
if not preview:
    bpy.context.preferences.filepaths.save_version=0
    name='street_west.blend' if west else 'street.blend'
    if '--district' in sys.argv:name=district_name
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src'/name),compress=True)
bpy.ops.render.render(write_still=True)
