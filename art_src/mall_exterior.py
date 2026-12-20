"""Pine Mall, east end of the pedestrian avenue.
Blender -b --factory-startup -t 2 --python-exit-code 1 -P art_src/mall_exterior.py
1600x1240 px. Add (2880,-1240) to turn local ground points into street points.
The entrance mat lands at (840,545); the game draws a metro stop at (210,528).
"""
import bpy, bmesh, math, random, sys
from pathlib import Path
from mathutils import Vector
from math import sin, cos, pi

root = Path(__file__).resolve().parent.parent
preview = '--preview' in sys.argv
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
rng = random.Random(655)
a = math.radians(33)
X, Y, Z = 0.01, 0.01/sin(a), 0.01/cos(a)
cache, mats = {}, {}
def p(x, y, z):
    return Vector(((x-800)*X, (620-y)*Y, z*Z))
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
        m.roughness=.57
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
def rounded(x,y,b,w,d,h,c,r=5,name='Panel'):
    """A rounded rectangle extruded towards the viewer, even for shallow signs."""
    key=('panel',w,d,h,c,r)
    if key not in cache:
        bm=bmesh.new()
        bmesh.ops.create_cube(bm,size=1)
        bmesh.ops.scale(bm,verts=list(bm.verts),vec=Vector((w*X,d*Y,h*Z)))
        sides=[e for e in bm.edges if abs((e.verts[0].co-e.verts[1].co).y)>.0001]
        bmesh.ops.bevel(bm,geom=sides,offset=min(r*X,w*.49*X,h*.49*Z),segments=7,affect='EDGES')
        bmesh.ops.bevel(bm,geom=[e for e in bm.edges if abs((e.verts[0].co-e.verts[1].co).y)<.0001],
                        offset=min(1.2*X,d*.28*Y),segments=3,affect='EDGES',clamp_overlap=True)
        me=bpy.data.meshes.new(name)
        bm.to_mesh(me)
        bm.free()
        me.materials.append(mat(c))
        cache[key]=me
    return obj(name,cache[key],p(x,y,b+h*.5))

def beam(x,y,z,u,v,w,r,c):
    mid=(p(x,y,z)+p(u,v,w))*.5
    ray=p(u,v,w)-p(x,y,z)
    o=box(0,0,0,r,r*.54,round(ray.length/Z,2),c,1.1)
    o.location=mid
    o.rotation_euler=ray.to_track_quat('Z','Y').to_euler()
    return o

def lamp(x,y):
    cyl(x,y,6,14,9,ink,.87,2)
    cyl(x,y,15,8,15,ink,.63,1.5)
    cyl(x,y,28,4,99,ink,.85)
    for h in (31,99,122): cyl(x,y,h,5.2,4,gold)
    for k in (-1,1):
        rod((x,y,103),(x+k*20,y,121),3,ink)
        cyl(x+k*20,y,120,9,6,ink,.89)
        oval(x+k*20,y,137,26,14,25,glow)
        cyl(x+k*20,y,148,9,5,ink,.33)
        oval(x+k*20,y,153,6,4,6,gold)
    cyl(x,y,125,5,16,ink,.7)
    oval(x,y,144,9,5,8,gold)

def leaf(x,y,z,s,c):
    o=oval(x,y,z,13*s,9*s,31*s,c)
    o.rotation_euler.y=rng.uniform(-1.1,1.1)
    o.rotation_euler.x=rng.uniform(-.4,.4)

def shrub(x,y,z,w,h):
    for i in range(max(4,int(w/9))):
        u=x+rng.uniform(-.43,.43)*w
        t=y+rng.uniform(-.16,.16)*h
        oval(u,t,z+rng.uniform(.25,.4)*h,.76*h,.33*h,h*.77,choose(*leafs))
    for i in range(max(4,int(w/14))):
        leaf(x+rng.uniform(-.4,.4)*w,y,z+.76*h,.032*h,choose(*leafs))

def tree(x,y,s=1.,fall=False):
    cyl(x,y,7,13*s,87*s,wood,.7,1.4,16)
    for side in (-1,1):
        rod((x,y,43*s),(x+24*s*side,y,71*s),4*s,wood)
    palette=['ea9c3f','f1b647','f5cc57'] if fall else ['4d9562','81bc56','a2ce5d']
    for i in range(3):
        for k in range(6):
            a=pi*k/3.+i
            rr=(27-7*i)*s
            oval(x+cos(a)*rr,y+sin(a)*.545*rr,(79+25*i)*s,(62-i*6)*s,
                 (37-i*4)*s,53*s,palette[i])
    oval(x,y,139*s,44*s,24*s,43*s,palette[2])

def flowers(x,y,base,w):
    for j in range(int(w/20)):
        color=choose('fc7b74','ffac33','f59896','ffcf5e')
        u=x+(j+.5-int(w/20)/2)*20
        v=y+rng.uniform(-4,6)
        h=base+rng.uniform(-1.,6.)
        for k in range(5):
            a=k*2*pi/5
            oval(u+4*cos(a),v+sin(a)*1.6,h+2.8*sin(a),7,4.5,7,color)
        oval(u,v+1.8,h+1.7,6,3.2,6,glow)

def planter(x,y,w):
    box(x,y,6,w,32,23,terracotta,5)
    box(x,y,26,w+4,34,6,ivory,3)
    box(x,y,31,w-7,29,2,wood)
    shrub(x,y,31,w-7,19)
    flowers(x,y+5,48,w-8)

def bunting(x,y,base,width):
    for i in range(10):
        u=(i+.5)/10
        xx=x+(u-.5)*width
        h=base-16*sin(u*pi)
        rod((xx-width*.05,y,base-16*sin((u-.05)*pi)),
            (xx+width*.05,y,base-16*sin((u+.05)*pi)),1.15,wood)
        oval(xx,y,h-4,6.5,3.5,7.5,glow)

ivory='fff0ce'
white='fff7e3'
gold='fdb459'
glow='fff4a3'
coral='e65548'
rose='ff8981'
red='a84135'
ink='233f50'
teal='146869'
sky='90d8dd'
terracotta='dc8050'
wood='9e583c'
leafs=['85ba51','338566','65a453','52a568','9fcf5d']
rand=rng.uniform

group('01  Avenue paving')
box(800,620,-55,2200,1800,55,'858c9c',0)
box(800,510,.1,2200,850,7.14,'ccbfaa',2)
for yy in [877,866,580,570]:
    box(800,yy,6,2200,5,1.3,ivory,1)
for x in range(-38,1680,73):
    for i in range(5):
        color=choose('f7dfbf','ebd2b1','efd3b4','f4d8b7','f2dab9')
        factor=.901+.08*min(1.,max(0.,x/495))
        adjusted=bytes(round(q*factor) for q in bytes.fromhex(color)).hex()
        box(x+(i%2)*37,834-54*i,6,72,53,1.7,adjusted,.7)
for x in (45,56):
    box(x,717,7.25,4,288,1.25,ivory,.4)
for j in range(5):
    q=box(50.5,606+54*j,8.44,11,6,1,'e8ac62',.3)
    q.rotation_euler.z=pi/4
# An inlaid compass on the otherwise continuous paving stones.
for radius,thick,color in [(118,3.8,ivory),(108,1.1,'d6aa80'),(51,2.,ivory)]:
    ring(840,710,8.1,radius,thick,color)
for k in range(12):
    theta=k*pi/6
    o=box(840+87*cos(theta),710+47.38*sin(theta),7.72,21 if k%3==0 else 11,4,.65,ivory,.3)
    o.rotation_euler.z=-theta
for k in (-1,1):
    for n in (-1,1):
        oval(840+17*k,710-10*n,8.,22,13,2,ivory)
oval(840,710,8.,28,16,2.3,'d6aa80')
box(800,133,-2,2100,630,8,'93ba77',1)
# The blank strip on the right edge is not navigable, so cap it with a garden.
box(1592,695,7,78,460,5,'a9ca7b',4)
for y in range(475,907,74):
    shrub(1597,y,10,72,49)

group('02  Left station garden and endcap')
box(149,236,4,321,346,6,'afd487',5)
box(145,117,4,368,162,10,'68ab6b',3)
for xx in range(10,380,53):
    for yy in [46,217]:
        oval(xx,yy,30,72,38,55,choose('68a05b','78b766','67a867'))
for u,v,s,c in [(135,237,1.34,True),(245,218,1.31,False),(165,323,1.6,False),(108,420,1.2,False),
                (306,326,1.2,True),(1460,158,1.27,False),(1582,248,1.7,False),
                (1516,378,1.65,True),(1527,486,1.34,False)]:
    tree(u,v,s,c)
# Complete the right-hand 56 px of the ice-cream shop clipped by the old panorama.
box(-120,314,5,350,300,304,'d8aac3',7)
box(-120,320,304,358,314,16,'fff7e3',3)
box(-120,324,319,334,270,9,'934465',3)
box(4,464,204,55,8,83,'934465',4)
box(4,468,210,49,4,72,'75b5c5',2)
for xb in [-12,4]:
    box(xb,470,218,6 if xb<0 else 12,1,52,'acdfe9',.2).rotation_euler.y=.42
box(4,471,200,60,13,9,'fff7e3')
box(-22.7,464,15,121.5,14,127,'934465',6)
box(-22.7,470,24,107.5,7,112,'386071',3)
for j in range(2):
    box(-22.7,474,30+j*41,107.5,8,6,'d6a36d')
    for k in [5,6]:
        oval(-22.7+(k-3)*107.5/8,476,45+j*41,13.45,10,20,'ea9547' if k==5 else '88bdd1')
box(6.2,480,21,4,5,115,'934465')
box(-120,476,148,327,18,54,'934465',6)
for j in [13,14,15]:
    u=-120+(j-7.5)*330/16
    col='ee829b' if j%2 else 'fff7e3'
    box(u,489,128,330/16,40,9,col,3).rotation_euler.x=.32
    box(u,508,109,330/16,9,17,col,3)
cyl(23,501,7,16,28,'ad6642',1.24)
shrub(23,501,34,39,30)
# An arcade of trees borders the old city's roof at the south end.
box(0,1092,0,102,455,7,'ddd0bb',3)
for y in [969,1090,1221]: tree(31,y,.88)
planter(111,494,86)
planter(1480,511,113)
lamp(1487,523)

# Concave ends turn away 55 px in the ground plane. The horizontal cornices
# and individual glazed panels use the same tangent so there are no cracks.
center=840
half=544
def arc(u):
    return 498-58*(u/half)**2
def wall(u,d,b,w,depth,h,col,r=1.,name='Facade'):
    slope=-116*u/half**2
    yaw=math.atan2(-slope*Y,X)
    width=round(w/cos(yaw),3)
    o=box(center+u,arc(u)+d,b,width,depth,h,col,r,name)
    o.rotation_euler.z=yaw
    return o
def ribbon(d,b,w,depth,h,c,r=1.):
    n=16
    for j in range(n):
        u=(j+.5-n/2)*w/n
        wall(u,d,b,w/n+4.7,depth,h,c,r,'Curved cornice')

group('03  Three-storey structure')
box(840,225,7,1087,365,347,'e6ac78',9)
box(840,228,348,1100,419,16,ivory,4)
box(840,212,363,1078,419,6,'dc9668',3)
for side in (-1,1):
    xx=840+side*375
    box(xx,344,372,180,71,14,'9f8376',5)
    box(xx,345,384,165,65,4,'8bd1d6')
    for n in range(5): box(xx+(n-2)*35,345,388,3,65,3,white)
    box(xx,345,387,163,2,4,white)
for j in range(16):
    u=(j-7.5)*68
    wall(u,-54,7,72,95,344,ink,1)
    wall(u,-49,346,72,117,18,ivory,3)
    wall(u,-49,362,72,94,4,'d4885a',2)
for height in [6,119,231,341]:
    ribbon(2,height,1088,20,16,ivory,2)
    ribbon(8,height+2,1092,17.5,4,'d58c58',1)
    ribbon(6,height+14,1088,14,3,white,.7)
    if height>300:
        ribbon(5,height+19,1092,16,5,teal,1.)
        ribbon(2,height+25,1092,23,9,ivory,1.5)
for sign in (-1,1):
    u=sign*536
    wall(u,0,7,31,25,351,'d5946e',4)
    for du in (-8,0,8): wall(u+du,14,9,4,4,340,ivory,1.6)

group('04  Shop windows and upper gallery')
# A blue glazed centre flanked by warm restaurants and arcade display cases.
for floor in range(3):
    b=21+floor*112
    for j in range(16):
        u=(j-7.5)*68
        if floor==0 and abs(u)<140: continue
        col=('2e6281','33758a','458994')[floor]
        if abs(u)>205: col=('355879','437b8a','327790')[floor]
        wall(u,-2,b,67,6,98,col,.9,'Glazing')
        wall(u,2,b,66,2,9,'265d69',1)
        wall(u,2,b+87,66,3,8,'294f62',1)
        wall(u,2,b+78,66,2,3,'89c5cb',.5)
        if (floor==0 or (abs(u)>204 and floor==1) or (floor==2 and j in [0,1,14,15])):
            w=56
            wall(u,1.1,b+11,w,2,63,'734a36' if floor!=1 else '7e5747',1.)
            wall(u,2.5,b+15,50,1,55,'ffc783' if floor!=1 else 'ffe8a8',.5)
            # Deep display cases, indirect lighting and pendant lamps.
            wall(u,3,b+12,59,6,6,'e99b57',1)
            wall(u,4,b+71,57,7,5,'ffdea3',1)
            xx=center+u
            yy=arc(u)+5
            if floor==2 or (floor==0 and j>7):
                rod((xx,yy,b+49),(xx,yy,b+71),1.4,wood)
                cyl(xx,yy,b+48,11,9,coral if j%2 else teal,.34,1.4,18)
                oval(xx,yy,b+47,10,5,9,glow)
            if floor==0 and j<8:
                # Clothing rails with hanging shirts.
                rod((xx-21,arc(u-21)+5,b+55),(xx+21,arc(u+21)+5,b+55),1.3,wood)
                for k,col2 in enumerate([coral,teal,'f0a749']):
                    v=u+(k-1)*14
                    wall(v,5,b+27,13,4,23,col2,3)
                    wall(v,5,b+42,16,5,7,col2,3)
                    wall(v,5,b+48,5,3,4,ivory,1.2)
                    wall(v,5,b+51,1.2,2,5,wood,.5)
            elif floor==1 and j<7:
                for ht in [19,42]:
                    wall(u,5,b+ht,56,4,3,wood)
                    for i in range(6):
                        v=u+(i-2.5)*8
                        h=rng.randint(12,19)
                        wall(v,5,b+ht+3,6.85,3,h,choose(coral,teal,'875c8c',gold,sky),.5)
                        wall(v,7,b+ht+6,6,.7,1.7,ivory,.3)
            else:
                wall(u,4,b+18,55,6,6,wood)
                for k in range(3):
                    v=u+(k-1)*16
                    vv=arc(v)+5
                    if k!=1:
                        cyl(center+v,vv,b+24,5,8,terracotta,1.22)
                        oval(center+v,vv,b+37,14,7,13,choose(*leafs))
                    else:
                        oval(center+v,vv,b+29,11,7,13,choose(coral,teal,'9e6783'))
            wall(u-26,7,b+15,3,4,60,ink)
            wall(u+26,7,b+15,3,4,60,ink)
        else:
            # Soft diagonal strips of blue sky reflected in the glazing.
            for off,w in [(-5,10),(9,4)]:
                o=wall(u+off,1.85,b+18,w,1.3,57,'89bbcf',.5,'Sky reflection')
                o.rotation_euler.y=.43
            if floor>0 and abs(u)<172:
                wall(u,3,b+8,62,1,3,sky)
        wall(u-33,4,b,6,6,97,ink,.9,'Mullion')
        wall(u-34,7,b,2,1.3,97,'9cd8d3',.42)
    for k in range(1,8):
        u=(k-4)*136
        if abs(u)<200: continue
        wall(u,8,b,12,8,98,ivory,2.)
        wall(u,12,b,4,2,97,'e6ab74',1.)
    for side in (-1,1):
        u=side*205
        wall(u,8,b,22,14,99,'dd885c',4)
        for i in [-1,1]:
            wall(u+i*6,14,b,5,4,97,ivory,1.5)
# Coral and vanilla scalloped terrace awnings.
for sign in (-1,1):
    for j in range(16):
        u=(205+(j+.5)*20.4)*sign
        col=ivory if j%2==0 else coral
        o=wall(u,17,99,20.8,23,9,col,2.7,'Awning')
        o.rotation_euler.x=.35
        wall(u,28,87,20.6,7,14,col,3.1)
    for j in range(3):
        v=sign*(266+j*111)
        wall(v,15,125,108,16,14,ivory,2.)
        shrub(center+v,arc(v)+15,139,105,14)
    for j in range(9):
        u=sign*(224+36*j)
        wall(u,17,236,4,4,25,gold,1)
    for z in (242,255):
        for j in range(8):
            u=sign*(242+36*j)
            wall(u,17,z,38,3,3,ivory,.6)
    bunting(center+sign*366,arc(sign*366)+17,335,221)

group('05  Atrium and main sign')
# The front drum conceals the seams of the bays and frames the double entrance.
for side in (-1,1):
    x=center+160*side
    cyl(x,509,7,16,121,ivory,1.,2.,32)
    for z in [7,15,107,112]: cyl(x,509,z,19,6,gold,1.,1.4,32)
    x=center+183*side
    box(x,503,7,22,32,355,ivory,7)
    box(x,521,11,12,5,335,'ee9f61',2.4)
    box(x,525,13,4,3,330,'ffe897',1.2)
box(840,501,7,302,12,118,teal,3)
for j in range(6):
    x=840+46*(j-2.5)
    box(x,510,13,43,5,87,'84c7cb' if j in (2,3) else '5ba4be',2)
    box(x,514,14,40,3,11,'457a81')
    for i in [-8,5]:
        o=box(x+i,513.25,35,8 if i<0 else 3,1.65,55,'b3e8e7',.9)
        o.rotation_euler.y=.37
    if j in (2,3):
        box(x+(-1 if j==3 else 1)*15,517,37,6,4,29,gold,2)
    if j in (0,5): box(x,514,72,34,2,4,ivory,1.)
box(840,517,6.7,252,59,6,ivory,2.8)
box(840,527,12.5,152,36,2.5,coral,1.)
box(840,537,14.6,143,3,1,gold,.45)
rounded(840,519,105,360,54,21,'2a6571',10)
rounded(840,544,111,360,10,13,gold,6)
rounded(840,521,123,365,58,8,ivory,4)
for i in range(14):
    oval(840+24*(i-6.5),550,117,7,4,7,glow)

# Oversized curved glass graphic in the centre of the atrium.
for i in range(2):
    z=136+112*i
    for k in range(-2,3):
        x=center+68*k
        box(x,499,z,4,4,102,'8dd6d1',1.)
for s in (-1,1):
    x=center+133*s
    rod((x,510,336),(x,510,302),1.5,gold)
    oval(x,510,296,23,13,22,glow)
    rod((x-s*47,510,336),(x-s*47,510,269),1.3,gold)
    oval(x-s*47,510,268,14,8,14,ivory)
# Pinecone insignia flanked by stars.
for r,t,c in [(57,5,ivory),(48,2.5,gold)]:
    ring(center,516,233,r,t,c,True)
rod((840,510,233),(840,517,233),52,teal)
for i,count in enumerate([1,2,3,2]):
    z=205+i*14
    for n in range(count):
        dx=17*(n-.5*(count-1))
        ob=oval(center+dx,523,z,17,6,20,'ffd476' if (n+i)%2==0 else gold)
        ob.rotation_euler.y=dx*.025
for s in (-1,1):
    ob=oval(840+s*9,522,265,26,6,12,'a3d77c')
    ob.rotation_euler.y=-s*.5
    for x,h,w in [(82,217,10),(128,249,8),(152,201,7)]:
        oval(840+s*x,517,h,w*.62,3,w*2.1,glow)
        oval(840+s*x,517,h,w*1.8,3,w*.77,glow)
rounded(840,514,327,410,26,76,ivory,24)
rounded(840,528,333,399,8,65,'b24533',18)
rounded(840,533,338,391,5,57,coral,16)
label(840,537,365,50,'PINE MALL',white)
for s in (-1,1):
    for k in range(3):
        oval(840+s*177,536,352+14*k,7,4,7,'ffe579')
    for x in [22,66,110,154]:
        oval(840+s*x,536,394,6,4,5,'ffe579')

group('06  Welcome bear and square')
for side in [-1,1]:
    x=840+side*262
    cyl(x,523,7,56,10,'ce8156',1.,3.2)
    cyl(x,523,17,55,9,ivory,1.,2.)
    for i in range(2):
        u=840+side*(369+119*i)
        planter(u,arc(u)+45,103)
    lamp(840+side*536,503)
# A mascot with a gift bag and a red scarf, repeated as an emblem on the directory.
x=578
for s in (-1,1):
    oval(x+16*s,531,35,28,19,21,wood)
    oval(x+28*s,522,124,26,15,25,wood)
oval(x,521,62,68,40,70,'d79352')
oval(x,538,58,40,16,46,ivory)
oval(x,519,103,91,54,74,'eca855')
for s in (-1,1):
    oval(x+s*15,544,112,7,4.5,9,'412927')
    oval(x+s*15-1,546,114,2,2,3,white)
    oval(x+s*26,540,100,13,7,8,rose)
oval(x,545,102,25,10,17,ivory)
oval(x,550,107,8,5,6,'54302a')
ring(x,525,82,29,8,coral)
oval(x-17,544,76,16,10,29,coral)
oval(x-32,522,66,20,19,33,'fdb44c')
oval(x+35,528,73,21,16,30,'fdb44c')
ring(x+37,535,71,11,2,wood,True)
box(x+37,536,33,33,15,35,teal,3)
label(x+37,545,52,18,"P",ivory)
x=1102
for dx in [-27,27]: cyl(x+dx,515,19,5,89,wood)
rounded(x,519,44,105,15,89,teal,11)
rounded(x,528,48,97,7,79,ivory,10)
for i,(title,col) in enumerate([('1F   SHOP',teal),('2F   ART',coral),('3F   FOOD','875289')]):
    label(x,533,64+23*i,13,title,col)
for xx in [1056,1148]:shrub(xx,532,21,36,20)

group('07  South fountain garden')
box(800,1080,3,1900,346,6,'a9cf77',3)
box(800,1110,7,1860,216,5,'e3b48b',2)
for j in range(6):
    for i in range(16):
        box(i*120-55-60*(j%2),1026+j*32,12,119,31,2,choose('e3b48b','f1c89b','e1b48b','e9bf91'),.4)
for x in [153,467,1223,1525]:
    for i in range(4):
        box(x,950+8*i,29,146,7,5,'d88850',1.)
        box(x,943,34+9*i,146,4,7,'bc6a42',1.)
    for dx in (-57,57):
        box(x+dx,959,8,7,34,22,ink,2)
        box(x+dx,946,26,7,4,40,ink)
for j,x in enumerate([16,300,596,1084,1370,1646]):
    tree(x,1016,1.04,j in (1,4))
    lamp(x+56,1048)
    planter(x,1037,102)
for i in range(12):
    planter(82+137*i,1236,119)
for z,r,h,col in [(8,191,13,terracotta),(21,182,18,ivory),(39,172,4,'64cacf'),(43,71,15,ivory),
                  (58,61,4,'5abec5'),(62,17,62,gold),(124,22,7,teal)]:
    cyl(840,1093,z,r,h,col,1.,3,64)
ring(840,1093,44,176,6,ivory)
ring(840,1093,60,61,5,'f0ba6d')
for k in range(8):
    ray_angle=pi*k/4
    for i in range(15):
        t=i/14
        r=72+62*t
        oval(840+r*cos(ray_angle),1093+.545*r*sin(ray_angle),41+210*t*(1-t),8,4.5,9,choose('e0f6ec','b5eafa','8ad9ed'))
    ring(840+130*cos(ray_angle),1093+70.8*sin(ray_angle),44,21,1.6,white)
oval(840,1093,144,41,24,39,gold)
for s in (-1,1):
    oval(840+s*13,1093,162,12,7,13,gold)
    oval(840+s*6,1104,148,3.5,2,4,wood)

group('08  Sun and fill lights')
cam=bpy.data.cameras.new('Architectural orthographic')
cam.type='ORTHO'
cam.ortho_scale=16
sc.camera=obj('Pine Plaza',cam,Vector((0,-42*cos(a),42*sin(a))))
sc.camera.rotation_euler.x=pi/2-a
def fill(name,pos,w,tint,scale):
    data=bpy.data.lights.new(name,'AREA')
    data.shape='DISK'
    data.size=scale
    data.energy=w
    data.color=tint
    lamp=obj(name,data,Vector(pos))
    lamp.rotation_euler=(-lamp.location).to_track_quat('-Z','Y').to_euler()
fill('Afternoon',(-6,-7,15),800,(1,.92,.88),14)
fill('Sky',(7,2,10),340,(.86,.91,1),12)
fill('Softbox',(0,-2,15),650,(1,.91,.8),17)
sc.world=bpy.data.worlds.new('Powder blue')
sc.world.color=(.48,.52,.6)
sun=bpy.data.lights.new('Winter sunlight','SUN')
sun.energy=1.14
sun.angle=.37
sun.color=(1,.92,.81)
o=obj('Daylight',sun,Vector((10,-8,20)))
o.rotation_euler=(-o.location).to_track_quat('-Z','Y').to_euler()
sc.view_settings.view_transform='Khronos PBR Neutral'
sc.render.engine='CYCLES'
sc.cycles.device='CPU'
sc.cycles.samples=3 if preview else 8
sc.cycles.use_denoising=True
sc.cycles.max_bounces=2
sc.cycles.diffuse_bounces=2
sc.render.resolution_x=1600
sc.render.resolution_y=1240
sc.render.resolution_percentage=60 if preview else 100
sc.render.image_settings.file_format='PNG'
sc.render.image_settings.color_mode='RGB'
sc.render.threads_mode='FIXED'
sc.render.threads=2
(root/'assets'/'mall').mkdir(exist_ok=True,parents=True)
sc.render.filepath='//../assets/mall/plaza.png'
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
bpy.context.preferences.filepaths.save_version=0
if not preview:
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src'/'mall_exterior.blend'),compress=True,relative_remap=False)
sc.render.filepath=str(root/'assets'/'mall'/'plaza.png')
bpy.ops.render.render(write_still=True)
