"""Commuter line, Blender 4.5. Render the full set or pass -- platform train doors gate.
In the game the train stops at (-256,80). Its open portal runs x550..730,
y144..348. The left and right 90-pixel leaves are clipped as they recede.
"""
import bpy,sys,random,math
from pathlib import Path
from math import cos,sin,pi
from mathutils import Vector
root=Path(__file__).resolve().parents[1]
out=root/'assets'/'city'
out.mkdir(exist_ok=True,parents=True)
sys.path.insert(0,str(root/'art_src'))
import rooms as b

args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
preview='preview' in args
spec={'platform':(1280,720,640,360,1),'train':(1792,304,640,232,1),
      'doors':(180,204,640,246,1),'gate':(300,240,150,98,2)}
cream='fff2d7'; white='fffcf3';teal='147c78';jade='359988';deep='124355';ink='263849';blue='375e73';gold='ffba42';sun='ffdd91';oak='db9958';rust='df7346';pale='c5dfe0';glass='488da2';iron='8f9c9e'
light='fff5ae';warm='ffcc7f'
def setup(mode):
    global sc,angle,X,Y,Z,font
    w,h,cx,cy,mult=spec[mode]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    b.sc=sc=bpy.context.scene
    b.mats={};b.meshes={}
    random.seed(1643)
    angle=math.radians(31 if mode=='gate' else 24)
    X=.01;Y=X/sin(angle);Z=X/cos(angle)
    sc.render.engine='CYCLES'
    sc.cycles.samples=3 if preview else 12
    sc.cycles.max_bounces=3;sc.cycles.diffuse_bounces=2;sc.cycles.glossy_bounces=1
    sc.cycles.sample_clamp_indirect=2;sc.cycles.use_denoising=True
    sc.render.resolution_x=w*mult;sc.render.resolution_y=h*mult
    sc.render.resolution_percentage=65 if preview else 100
    sc.render.film_transparent=mode!='platform'
    sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
    sc.view_settings.view_transform='Khronos PBR Neutral'
    sc.world=bpy.data.worlds.new('Day')
    sc.world.color=(.55,.61,.71)
    b.newgroup('01  Softboxes')
    target=Vector(p(cx,cy,0));cam=bpy.data.cameras.new('Projection')
    cam.type='ORTHO';cam.ortho_scale=max(w,h)*X*(1.195 if mode=='gate' else 1)
    sc.camera=ob=bpy.data.objects.new('Camera',cam)
    b.group.objects.link(ob)
    ob.location=target+Vector((0,-30*cos(angle),30*sin(angle)))
    ob.rotation_euler.x=pi/2-angle
    l= .47 if mode=='gate' else 1.
    for dx,dy,z,power,size,color in [(-5,-6,11,910,9,'ffedcf'),(6,-5,6,415,8,'d9efff'),(1,3,9,390,6,'fff0da')]:
        b.lamp(*(target+Vector((dx,dy,z))*l),power*l*l,size*l,target,color)
    sunlamp=bpy.data.lights.new('Soft daylight','SUN')
    sunlamp.energy=.82;sunlamp.color=(1,.93,.88);sunlamp.angle=.48
    src=bpy.data.objects.new('Key',sunlamp);b.group.objects.link(src)
    src.rotation_euler=Vector((.39,.59,-1)).to_track_quat('-Z','Y').to_euler()
    font=bpy.data.fonts.load('/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf')
def p(x,y,z):
    return (x*X,-y*Y,z*Z)
def B(x,y,z,w,d,h,c,r=2,rot=(0,0,0)):
    return b.box(*p(x,y,z),w*X,d*Y,h*Z,c,r*X,rot)
def T(x,y,z,r,h,c,t=10):
    return b.tube(*p(x,y,z),r*X,h*Z,c,t)
def S(x,y,z,w,d,h,c,rot=(0,0,0)):
    return b.ball(*p(x,y,z),w*X/2,d*Y/2,h*Z/2,c,rot)
def D(x,y,z,r,d,c):
    return b.tube(*p(x,y,z),r*X,d*Y,c,10,(pi/2,0,0))
def R(a,k,r,c):
    return b.rod(p(*a),p(*k),r*X,c)
def text(x,y,z,s,txt,c):
    f=bpy.data.curves.new(txt,type='FONT');f.font=font;f.body=txt
    f.align_x='CENTER';f.align_y='CENTER';f.size=s*Z;f.extrude=.004
    f.bevel_depth=.002;f.bevel_resolution=1;f.resolution_u=4;f.materials.append(b.material(c))
    o=bpy.data.objects.new(txt,f);b.group.objects.link(o)
    o.location=p(x,y,z);o.rotation_euler.x=pi/2
def planter(x,y,r=27):
    T(x,y,r*.96,r*.87,r*1.9,'cd7752',12)
    T(x,y,1.85*r,1.13*r,.38*r,'eb9b62')
    T(x,y,2.04*r,1.03*r,.04*r,'6c4733')
    for i in range(10):
        a=2*pi*i/10
        dist=r*X*(.57 if i%2 else .91)
        c=['518d61','609f62','91c271','357955','65a553'][i%5]
        xx,yy,zz=p(x,y,(3.01 if i%2 else 2.65)*r)
        b.ball(xx+cos(a)*dist,yy+sin(a)*dist,zz,1.41*r*X,.43*r*X,.335*r*X,c,(0,-1.23 if i%2 else -.65,a))
def arrow(x,y,z,s,col):
    for side in [-1,1]:
        B(x+side*s*.264,y,z,s*.67,4.3,1,col,1,(0,0,-side*.72))
def logo(x,y,z,r):
    D(x,y,z,r,4,cream)
    D(x,y+1.7,z,r*.91,3,teal)
    text(x,y+3.5,z+.4,r*1.49,'M',white)
def gate():
    b.newgroup('02  Lower concourse')
    B(150,179,1,257,109,7,'cab398',5)
    B(150,170,5,227,84,5,'545357',2)
    B(150,142,69,213,13,130,'334f5b',5)
    for i in range(12):
        B(51+i*18,149,69,16.5,2,113,'56717b',1)
    B(150,151,48,201,2,17,'1a3e4b')
    for x in [90,150,210]:
        B(x,153,49,9,2,4,'ffd285')
    B(150,154,72,101,3,22,'264455')
    text(150,156,73,15,'PLATFORM',sun)
    for i in range(8):
        y=222-i*8
        B(150,y,6,184,8,6,'8d8d84',1)
        B(150,y+3.5,9,184,1.6,2,'dfc8a1' if i==0 else 'b7ada4',.3)
        B(150,y-3,10,184,2,3,'555662',.7)
    for x,sg in [(40,1),(260,-1)]:
        B(x,177,27,33,105,53,'438c87',5)
        B(x,178,55,35,108,7,'faf1d6',3)
        for f in [144,173]:
            B(x,f,95,18,12,115,teal,4)
            B(x,f,69,22,16,16,deep)
        B(x,201,30,21,40,51,jade,3)
        xx=x+35*sg
        for dz in [26,48]:
            R((xx,157,dz-17),(xx,217,dz),3.4,gold)
        for yy,hh in [(157,31),(185,39),(217,48)]:
            T(xx,yy,hh/2+9,2,hh,cream)
        S(xx,217,48,5,3,6,cream)
        T(x,211,61,5,4,gold)
    b.newgroup('03  Canopy')
    B(150,154,135,266,69,16,deep,8)
    B(150,155,144,274,69,16,teal,8)
    B(150,155,151,258,64,11,jade,6)
    B(150,156,157,235,56,5,'65b09f')
    for i in range(7):
        B(45+i*35,156,161,6,58,4,teal)
    B(150,188,142,247,9,29,deep,5)
    B(150,191,130,246,4,4,gold)
    text(161,193,144,24,'METRO',white)
    logo(74,193,146,27)
    B(237,194,145,31,3,19,gold)
    text(237,196,145,14,'01',deep)
    for x in [81,219]:
        B(x,174,126,39,5,4,light)
        b.lamp(*p(x,176,119),2,.2,p(x,175,0),'ffecb6',True)
    for k in range(9):
        B(85+k*16,232,5,15.7,9,3,'efbb52',1.)
        for i in range(3):T(80+k*16+i*5,232,7,1.4,.8,sun)
    for x in [10,290]:
        planter(x,221,14)
def glasspane(x,y,z,w,h):
    B(x,y,z,w,8,h,'1a3446',10)
    B(x,y+2,z,w-8,6,h-7,'225273',6)
    B(x,y+4,z,w-17,4,h-15,'46889d',4)
    B(x,y+6,z-6,w-17,1.2,h-27,'5095a7',2)
    for o,g,dy in [(-.14,8,0),(.08,3,10)]:
        B(x+o*w,y+7,z+dy,g,1.3,h*.68,'86becc',1,(0,.355,0))
    B(x,y+7,z-h/2+5,w-19,1.4,4,'325c73',1)
def leaves(x,y):
    for side in (-1,1):
        xx=x+45*side
        B(xx,y-5,102,90,10,204,'bfd0cc',3)
        B(xx,y-2,102,86,5,199,white,3)
        B(xx,y+1,28,84,3,39,jade,1)
        B(xx,y+1,52,84,3,6,gold,1)
        B(xx,y+1,11,84,3,8,teal,1)
        glasspane(xx,y+1,132,66,98)
        B(xx-side*25,y+4,75,8,4,10,'6b746f',2)
        B(xx-side*25,y+5,76,5,4,6,oak,1)
        B(xx-side*43,y+1.3,102,3,3.5,201,ink,1)
        B(xx+side*39,y+.5,103,5,3,176,'d4e5df')
        # Black/yellow warning tabs next to each moving leaf.
        for h in [23,44,65]:
            B(xx-side*38,y+3,h,4,2,15,gold,1)
def doors():
    b.newgroup('Blue line  Sliding doors')
    # Keep the beveled trim in the sprite when cut by the camera.
    leaves(640,348)
def passenger(x,y,z,i):
    col=[rust,jade,gold,'7c8bb4','ea997c'][i%5]
    hair=['774633','4c3945','a7633e','674735','493f40'][i%5]
    S(x,y,z-30,40,8,40,col)
    S(x,y,z,49,9,45,'fbd4b2')
    S(x,y,z+12,54,9,28,hair)
    if i%2==0:
        S(x+18,y-.2,z+24,19,7,17,hair)
    for j in [-1,1]:
        S(x+22*j,y,z+1,8,7,12,hair)
        S(x+7*j,y+4.6,z+1,3.3,1.4,5,ink)
        S(x+12*j,y+4.2,z-4,7,2,4,'fc9787')
    S(x,y+5,z-4,4,2,2,hair)
def train():
    b.newgroup('02  Chassis')
    B(640,319,-14,1728,56,28,'414e57',10)
    B(640,319,-7,1742,61,17,'68828b',7)
    for side in [-1,1]:
        for dx in [276,708]:
            B(640+dx*side,337,-13,145,29,22,'273f4a',5)
            for i in [-41,41]:
                D(640+dx*side+i,349,-13,17,6,ink)
                D(640+dx*side+i,353,-13,10,3,'789098')
    b.newgroup('03  Saloon')
    # Open doorway in the foremost car, with back bench and handrails.
    B(640,300,98,1740,14,212,'d8e0cf',4)
    B(640,326,3,1744,42,9,'688a8b',3)
    B(640,345,1,191,4,7,'c2cbbc',1)
    for i in range(4):
        x=640+(i-1.5)*48
        B(x,309,62,47,9,49,'dc8d58',6)
        B(x,315,39,47,23,14,'fbad66',6)
        B(x,315,21,46,18,27,teal,3)
        B(x,311,123,44,10,48,'98bcc2',4)
    for i in [-1,1]:
        x=640+i*75
        T(x,328,100,3.1,196,pale)
        B(x,330,78,10,6,27,teal,4)
    B(640,331,194,210,4.3,6,'f2d090')
    for i in range(4):
        x=640+(i-1.5)*34
        B(x,333,179,4.2,2.3,29,teal)
        D(x,334,164,10,2,gold)
        D(x,335,164,6,2,'bed2c5')
    b.lamp(*p(640,330,165),7,1.03,p(640,320,68),'ffdfab',True)
    b.newgroup('04  Body and banding')
    # The two rounded cabs are mirrored around the centre M1 doors.
    for side in [-1,1]:
        x=640+480*side
        B(x,327,105,778,40,215,white,19)
        B(x,321,30,775,54,39,'239288',7)
        B(x,321,55,776,54,7,gold,3)
        B(x,321,12,777,54,9,teal,4)
        B(x,321,129,777,54,117,'194958',10)
        B(640+842*side,326,111,78,40,211,cream,23)
        glasspane(640+821*side,345,131,69,117)
        S(640+842*side,348,35,29,6,16,'fff5ae' if side==1 else rust)
        # Fixed doors on the far end.
        xx=640+side*548
        B(xx,351,103,189,12,215,deep,8)
        leaves(xx,358)
        B(xx,351,215,57,5,13,ink)
        for d in (-1,1):
            D(xx+15*d,355,219,4,1.5,'e88534')
        B(640+side*92,347,102,8,8,205,deep)
        B(640+side*103,349,66,9,3,10,teal,2)
        logo(640+side*111,351,40,13)
        for dx in [137,641,757]:
            B(640+dx*side,350,33,3,1,39,teal,.3)
        text(640+side*410,349,36,18,'M 01',white)
        # Deeply inset windows with vignettes and passenger silhouettes.
        for index,(dx,w) in enumerate([(204,143),(364,145),(716,116)]):
            xx=640+side*dx
            B(xx,348,134,w,7,101,'162d40',7)
            B(xx,351,136,w-10,5,91,'31617b',4)
            B(xx,354,143,w-18,3,66,'568896',2)
            B(xx,355,108,w-13,3,28,'d58450',2)
            B(xx+22,355,145,4,2,55,pale)
            B(xx,354,185,w-36,4,4,'a5c6cd',2)
            for n in (-1,1):
                B(xx+n*w*.28,356,163,3,1,24,'f4e1b9')
                D(xx+n*w*.28,357,154,5.5,2,sun)
            if (index==1 or side==-1 and index==0):
                passenger(xx-17,360,136,index+(1 if side<0 else 2))
            else:
                for offset,sz in [(-16,7),(-29,3)]:
                    B(xx+offset,356,135,sz,1.5,65,'88b8c2',.5,(0,.45,0))
            B(xx,362,91,w,14,16,'1d3847',5)
            B(xx,367,90,w-14,6,11,'244c5d',3)
    B(640,328,210,247,34,16,white,6)
    B(640,345,204,193,7,8,deep,3)
    B(640,351,221,113,7,23,deep,5)
    text(640,355,224,16,'M E T R O',sun)
    for side in [-1,1]:
        D(640+side*71,350,219,5,3,'90e7a7')
    B(640,328,215,1736,38,13,'a4c1c3',7)
    B(640,328,221,1718,30,5,'d1e1de',4)
    for side in [-1,1]:
        for dx in [237,529,726]:
            xx=640+side*dx
            B(xx,329,227,126,18,12,'98b7b7',7)
            for i in range(9):
                B(xx+(i-4)*11,333,233,5,8,2,'698b96',1)

def bench(x,y):
    for dx in [-104,104]:
        xx=x+dx
        B(xx,y,17,14,43,38,deep,5)
        B(xx,y-18,52,10,8,73,'608689',4)
        B(xx,y-1,49,10,39,8,deep,3)
        B(xx,y+12,42,9,9,13,deep,2)
    for k in range(3):
        xx=x+(k-1)*69
        B(xx,y-17,64,69,9,57,'c5844b',7)
        B(xx,y-15,67,67,9,49,oak,7)
        B(xx,y,32,68,41,12,'ab6638',6)
        B(xx,y+2,37,67,36,8,'e9ae66',4)
        for i in range(3):B(xx+(i-1)*16,y-10,69,10,1,5,'ae753d',2)
    for dx in [-34,34]:
        B(x+dx,y,41,5,32,8,iron,2)
def vending(x,y):
    B(x,y,95,136,46,188,'315164',10)
    B(x,y,178,139,47,41,teal,6)
    B(x,y+22,183,127,11,28,deep,3)
    text(x,y+28,189,19,'T I C K E T S',cream)
    B(x,y+20,94,121,12,143,'ddddd3',7)
    B(x,y+26,132,95,9,53,'354f64',4)
    B(x,y+31,136,82,6,47,'7bb7c9',2)
    B(x,y+34,152,75,1,6,blue,1)
    for j in range(2):
        for i in range(3):
            B(x+(i-1)*25,y+35,128+j*12,22,2,9,[cream,pale,gold][i],2)
    B(x-18,y+27,85,60,12,21,ink,3)
    B(x-18,y+33,89,46,4,4,'909d9e',1)
    B(x-18,y+36,88,33,11,1,sun)
    B(x+35,y+28,86,30,11,30,teal,4)
    D(x+35,y+35,92,10,2,sun)
    D(x+35,y+36,92,6,2,gold)
    B(x,y+29,44,93,10,36,ink,3)
    B(x,y+34,49,82,4,5,'152d3f',1)
    B(x,y+33,35,102,15,11,iron)
    B(x,y,6,144,50,13,deep,6)
def poster(x,y,z,w,h,mode):
    B(x,y,z,w+18,8,h+18,'61898e',5)
    B(x,y+3,z,w+11,7,h+11,'f2ebda',4)
    B(x,y+6,z,w,4,h,'8fc3ca' if mode==0 else cream,4)
    if mode==0:
        # Relief artwork, tiny sun and city seen from the water
        D(x+50,y+8.1,z+31,21,.6,'ffe6a1')
        for i in range(14):
            hh=[43,50,73,42,53,87,35,51,35,57,27,30,48,54][i]
            xx=x+(i-6.5)*16
            col=['68819a','4b7592','7a9ba7','547f8d'][i%4]
            B(xx,y+10,z-32+hh/2,15,2,hh,col,1)
            for j in range(2):
                B(xx,y+11,z-38+hh-j*9,8,1,4,'ffe29c' if i%3 else pale)
        B(x,y+11,z-38,221,3,12,teal)
        B(x,y+12,z-49,220,3,12,'4c97a5')
        for i in range(8):
            B(x+(i-4)*23,y+14,z-48+3*sin(i),14,1,2,white,1)
    else:
        heights=[[-19,-19,-19,14,14,14,14],[32,32,32,32,12,-8,-8],[-43,-43,-43,-43,-43,-43,-43]]
        for j,hs in enumerate(heights):
            for i,dz in enumerate(hs):
                xx=x+(i-3)*32
                col=[teal,gold,rust][j]
                if i>0:R((xx-32,y+10,z+hs[i-1]),(xx,y+10,z+dz),3,col)
                D(xx,y+11,z+dz,5,3,col)
                D(xx,y+13,z+dz,3,2,white)
        B(x-72,y+10,z+50,56,2,5,deep)
        B(x-22,y+10,z+50,31,2,5,blue)
def platform():
    b.newgroup('02  Tiled wall')
    B(640,222,112,1410,13,389,'758f99')
    for j in range(8):
        for i in range(21):
            x=(i-.5*(j%2))*70
            shade=random.choice(['abcbca','b3d0cd','afc7c4','b1ccc8'])
            B(x,231,18+35*j,69.1,7,34,shade,2)
    B(640,237,150,1340,8,36,teal,2)
    B(640,239,127,1340,8,6,gold,2)
    B(640,249,1,1340,31,41,'536b76',4)
    B(640,250,26,1340,32,14,'739199',3)
    B(640,251,224,1340,29,32,deep,5)
    for x in [27,357,923,1253]:
        B(x,249,105,51,35,324,pale,5)
        B(x,254,32,62,43,75,'508486',6)
        B(x,254,72,61,42,9,cream,3)
        B(x,254,179,61,41,42,teal,4)
        B(x,254,205,62,42,9,cream,3)
    for i in range(3):
        x=125+510*i
        B(x,265,204,229,19,14,deep,5)
        B(x,266,199,205,17,11,'fdfcfb',4)
        b.lamp(*p(x,278,172),7,.44,p(x,240,105),'fff3df',True)
    poster(190,239,109,238,126,0)
    poster(1090,239,109,238,126,1)
    # Across the tracks. Permanent decorative line map, live stop info above.
    B(640,242,106,452,17,123,deep,8)
    B(640,248,111,443,12,116,cream,4)
    logo(484,257,126,34)
    text(674,256,134,32,'M E T R O    0 1',deep)
    B(640,256,87,351,4,8,teal,3)
    for i in range(5):
        x=640+(i-2)*82
        D(x,258,88,10,3,teal)
        D(x,260,88,6,2,white)
    b.newgroup('03  Railbed')
    B(640,285,-47,1460,141,44,'233546')
    for i in range(37):
        x=36*i
        B(x,286,-21,17,66,12,'52545a',3)
        for y in [269,308]:
            B(x,y,-15,23,11,6,'394552',2)
            T(x,y+5,-9,2,4,iron)
    for y in [269,308]:
        B(640,y,-8,1460,4,12,'697684',1)
        B(640,y,-2,1460,5,5,'a3b0ab',1)
    b.newgroup('04  Safety lines')
    B(640,565,-24,1400,432,43,'988f86',3)
    for j in range(10):
        for i in range(14):
            B(i*100,383+j*41,-2,99.12,40.2,5,random.choice(['d6d6cb','d7d7cc','d6d4ca','dbd8cd']),2.)
    B(640,357,1,1390,19,10,'f6e8d0')
    B(640,366,2,1390,4,5,gold,2)
    for i in range(40):
        x=i*34
        B(x,385,1,33.5,16,3,'edbb51',1)
        for j in range(4):
            for k in range(2):
                T(x+j*8-12,381+k*7,2.7,2.63,1.3,'ffd98c')
        if i%2==0: B(x,356,7,34,3,2,'73898a')
    for i in [-1,1]:
        B(640+i*107,449,1,7,98,2,teal)
        B(640+i*127,496,1,46,5,2,teal,1)
        arrow(640+i*152,418,1,44,teal)
        arrow(640+i*152,435,1,44,teal)
    for j in range(2):
        B(640,596+j*8,1,1380,4,2,'8da3a1')
    b.newgroup('05  Waiting area')
    bench(209,519)
    planter(60,535,26)
    planter(350,539,20)
    vending(1101,509)
    planter(1223,525,28)
    B(973,507,35,50,32,68,'5c9290',6)
    B(973,507,69,53,34,7,deep,4)
    B(973,507,73,35,21,2,ink)
    B(973,523,42,29,4,20,cream)
    B(973,525,45,18,2,5,teal)

def save(mode):
    postfix='metro_'+mode
    if not preview:
        # Convert labels to geometry, so project copies need no font resources.
        bpy.context.view_layer.update()
        bpy.ops.object.select_all(action='DESELECT')
        labels=[o for o in sc.objects if o.type=='FONT']
        if labels:
            for label in labels: label.select_set(True)
            bpy.context.view_layer.objects.active=labels[0]
            bpy.ops.object.convert(target='MESH')
            bpy.ops.object.select_all(action='DESELECT')
        for screen in bpy.data.screens:
            for area in screen.areas:
                if area.type=='VIEW_3D':
                    v=area.spaces.active;v.region_3d.view_perspective='CAMERA'
                    v.region_3d.view_camera_zoom=6;v.shading.type='SOLID';v.shading.color_type='MATERIAL'
                    v.overlay.show_overlays=False
        sc.render.filepath='//../assets/city/'+postfix+'.png'
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src'/(postfix+'.blend')),compress=True)
    if 'models' in args: return
    sc.render.filepath=str((root/'docs' if preview else out)/(postfix+'.png'))
    bpy.ops.render.render(write_still=True)
if __name__=='__main__':
    for mode in [k for k in args if k in spec] or list(spec):
        setup(mode);globals()[mode]();save(mode)
