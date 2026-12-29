"""Blender -b -t 5 -P art_src/closet.py. New garments in the two bears' common bind pose.
Positive y faces the camera here. Map into Blender's -Y at the mesh boundary.
"""
import bpy
from math import cos, sin, pi, copysign, radians
from mathutils import Vector, Euler
from pathlib import Path

dest = Path(__file__).resolve().parents[1] / 'assets/morning/closet'
dest.mkdir(exist_ok=True, parents=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
cream, honey, brick, red = 'fff2d3', 'ffb534', 'a53838', 'e95557'
blue, navy, jade, moss = '4a90c0','284675','56b9a3','206b64'
rose, lace, ocean = 'ee7a85','fff8e9','4478a6'
data = {}

def dye(col):
    def linear(k):
        v = int(k,16)/255.
        return v/12.92 if v < .04045 else ((v+.055)/1.055)**2.4
    return [linear(col[i:i+2]) for i in (0,2,4)]

def start(id, bone):
    global vs, fs, colors
    vs,fs,colors = data.setdefault(id+'_'+bone,([],[],[]))

def lathe(p, rings, color, rot=(0,0,0), n=36, pleat=0., power=1.):
    base = len(vs)
    mat = Euler(tuple(map(radians,rot))).to_matrix()
    origin = Vector(p)
    rgb = dye(color)
    def curve(v):
        return copysign(abs(v)**power,v)
    for i,(h,w,d,*shift) in enumerate(rings):
        for k in range(n):
            a = 2*pi*k/n
            r = 1.+pleat*cos(12*a)*(1.-i/len(rings))
            q = origin+mat@Vector((w*curve(cos(a))*r,d*curve(sin(a))*r+(shift[0] if shift else 0),h))
            vs.append((q.x,-q.y,q.z))
            light = .78+.22*min(1,i/2)
            colors.append([c*light for c in rgb]+[1.])
            if i:
                t = base+i*n+k
                u = base+i*n+(k+1)%n
                fs.append((t-n,t,u,u-n))
    end = base+(len(rings)-1)*n
    fs.extend([tuple(range(base,base+n)),tuple(reversed(range(end,end+n)))])

def ball(p, size, col, rot=(0,0,0),n=20,power=1.):
    w,d,h = size
    def curve(q):
        return copysign(max(.002,abs(q))**power,q)
    lathe(p,[(h*curve(sin(a)),w*curve(cos(a)),d*curve(cos(a)))
        for a in [pi*(k/12-.5) for k in range(13)]],col,rot,n,power=power)

def band(p, w,d,h,col,rot=(0,0,0),power=1.):
    lathe(p,[(-h,w*.95,d*.95),(-h*.75,w,d),(h*.72,w,d),(h,w*.95,d*.95)],col,rot,power=power)

def flower(x,y,z,s):
    for i in range(5):
        a = 2*pi*i/5
        ball((x+.07*s*sin(a),y,z+.07*s*cos(a)),(.045*s,.03*s,.06*s),lace,(0,a*180/pi,0),12)
    ball((x,y+.025*s,z),(.048*s,.04*s,.048*s),honey,n=12)

def bow(x,y,z,s,col):
    for sign in (-1,1):
        ball((x+.072*s*sign,y,z),(.083*s,.052*s,.061*s),col,(0,-sign*15,0),16,.72)
    ball((x,y+.025*s,z),(.046*s,.047*s,.047*s),col,n=16)

# Soft cap, sailor's cap and a rolled garden brim. The sides fit between the ears.
start('berry','Head')
band((0,.19,2.747),.606,.607,.065,brick,(10,9,0))
ball((0,.19,2.837),(.676,.674,.215),red,(10,9,0),56,.84)
ball((.055,.16,3.048),(.07,.07,.063),brick)
flower(.322,.819,2.866,1.08)
start('marina','Head')
band((0,.196,2.742),.554,.567,.12,navy,(13,0,0))
band((0,.195,2.754),.563,.571,.018,honey,(13,0,0))
lathe((0,.19,2.762),[(.068,.538,.57),(.122,.63,.65),(.225,.67,.684),(.265,.62,.64),(.304,.02,.02)],lace,(13,0,0),52)
ball((0,.72,2.866),(.107,.054,.105),navy)
ball((0,.76,2.877),(.068,.045,.067),honey)
ball((0,.797,2.882),(.026,.017,.026),navy)
start('lemon','Head')
lathe((0,.162,2.741),[(-.122,.744,.762),(-.091,.765,.772),(.052,.54,.552),(.304,.46,.447),(.345,.39,.41),(.365,.04,.04)],honey,(14,-6,0),56)
band((0,.149,2.796),.547,.568,.053,moss,(14,-6,0))
flower(-.221,.693,2.924,.82)

# Moon rabbit and little deer. Keep the tips inside the camera safe area.
lilac, violet, blush = 'c7adf5','8058b7','ff95b4'
pine, sage, caramel, cocoa = '23766a','82c598','e2984d','88472b'
start('luna','Head')
ball((0,.19,2.79),(.673,.697,.241),lilac,(12,0,0),52,.82)
band((0,.196,2.736),.663,.684,.057,lace,(12,0,0))
for s in (-1,1):
    ball((s*.283,.262,3.104),(.158,.12,.316),lace,(3,s*21,0),32)
    ball((s*.285,.363,3.114),(.092,.04,.222),blush,(3,s*21,0),26)
bow(-.256,.638,2.986,.88,blush)
for s in (-1,1):
    ball((s*.086,.858,2.916),(.026,.021,.033),cocoa,n=12)
ball((0,.868,2.89),(.04,.024,.023),blush,n=16)
start('fern','Head')
ball((0,.163,2.812),(.652,.654,.241),caramel,(10,0,0),52,.77)
band((0,.164,2.755),.655,.679,.067,pine,(10,0,0))
for s in (-1,1):
    ball((s*.354,.213,3.125),(.064,.075,.258),cocoa,(0,s*14,0),18,.68)
    ball((s*.448,.212,3.108),(.167,.069,.066),cocoa,(0,-s*32,0),18,.74)
    ball((s*.575,.359,2.958),(.174,.108,.101),caramel,(0,-s*21,0))
    ball((s*.575,.448,2.967),(.121,.032,.06),cream,(0,-s*21,0))
    for j in range(3):
        ball((s*(.17+.09*j),.763-.033*j,2.959+.023*(j%2)),(.029,.031,.029),cream,n=12)
ball((0,.831,2.848),(.109,.049,.109),cream)
ball((0,.866,2.829),(.057,.038,.061),cocoa)
ball((.041,.867,2.895),(.062,.021,.029),sage,(0,-30,0))

# Articulated sleeves and facings.
for style,base,trim in [('berry',rose,cream),('marina',lace,navy),('lemon',jade,moss),('luna',lilac,violet),('fern',pine,sage)]:
    start(style+'Top','Spine')
    lathe((0,0,0),[(.408,.406,.334),(.44,.48,.408),(.582,.535,.446),(.75,.545,.46),(.952,.482,.415),(1.18,.35,.33),(1.23,.21,.22)],base,n=48)
    band((0,0,.453),.496,.424,.04,trim)
    if style=='berry':
        ball((0,.441,.717),(.034,.031,.259),brick,power=.64)
        for z in [.54,.69,.84]:
            ball((0,.474,z),(.039,.021,.038),cream,n=16)
        for sign in [-1,1]:
            ball((.151*sign,.388,.967),(.17,.075,.133),lace,(0,-sign*9,0))
            ball((.305*sign,.37,.62),(.106,.035,.096),red,(0,0,-sign*32),power=.63)
        bow(0,.477,.941,.71,red)
    elif style=='marina':
        for z in [.584,.723]:
            band((0,0,z),.545 if z<.6 else .558,.456 if z<.6 else .473,.029,blue)
        for side in [-1,1]:
            ball((.14*side,.409,.96),(.211,.059,.106),navy,(0,-side*29,0),power=.66)
        ball((0,.497,.774),(.055,.044,.128),red,(0,9,0),power=.74)
        bow(0,.503,.845,.815,red)
    elif style=='luna':
        ball((0,-.273,.962),(.505,.313,.231),violet,power=.85)
        for s in (-1,1):
            ball((s*.163,.409,.954),(.186,.082,.105),lace,(0,-s*13,0))
            ball((s*.052,.473,.753),(.013,.013,.141),lace)
            ball((s*.052,.482,.628),(.041,.03,.042),blush)
        bow(0,.483,.903,.93,blush)
        for i in range(3):
            a = i*.1
            ball((-.264-a*.36,.421-a*.18,.755+a*.52),(.039,.026,.041),cream,n=12)
        band((0,0,.509),.525,.437,.017,lace)
    elif style=='fern':
        for s in (-1,1):
            ball((s*.147,.413,.925),(.202,.075,.106),cream,(0,-s*25,0),power=.63)
            ball((s*.286,.382,.646),(.121,.042,.09),sage,(0,0,-s*31),power=.58)
            ball((s*.292,.395,.703),(.128,.041,.023),cream,(0,0,-s*31),power=.62)
        bow(0,.498,.863,1.,caramel)
        for z in [.554,.692]:
            ball((0,.465,z),(.037,.019,.035),honey,n=14)
    else:
        ball((0,-.256,.99),(.511,.319,.226),moss,power=.83)
        ball((0,.446,.716),(.021,.027,.244),moss,power=.6)
        for z in [.575,.741,.901]:
            for side in [-1,1]:
                ball((side*.106,.455,z),(.045,.022,.039),moss,n=12)
            ball((0,.477,z),(.105,.022,.022),honey,n=14)
        flower(.262,.40,.847,.514)
    for sign,side in [(1,'L'),(-1,'R')]:
        start(style+'Top','Arm'+side)
        rot = (16,-sign*18,0)
        ball((.49*sign,.083,.863),(.196,.201,.258),cream if style=='fern' else base,rot,28,.86)
        band((.542*sign,.127,.714),.185,.192,.049,trim,rot)
        if style=='marina':
            band((.531*sign,.114,.781),.203,.207,.014,navy,rot)

# The short skirt has a fluted hem. Shorts and shoes hinge with each leg.
for style,col,trim in [('berry','bb4b5e',cream),('marina',ocean,'9bcae7'),('lemon','c88b54','f4d09b'),('luna',violet,lace),('fern','99562f',caramel)]:
    start(style+'Pants','Spine')
    ball((0,0,.445),(.415,.343,.214),col)
    if style=='berry':
        lathe((0,0,0),[(.244,.549,.475),(.267,.554,.481),(.37,.517,.428),(.495,.45,.385)],col,n=72,pleat=.044)
        lathe((0,0,0),[(.28,.571,.49),(.304,.565,.483),(.31,.54,.45)],trim,n=72,pleat=.005)
    if style=='luna':
        for z,w,d,shade in [(.233,.567,.486,lace),(.286,.572,.481,blush),(.34,.546,.46,lilac)]:
            lathe((0,0,0),[(z,w*.975,d*.975),(z+.025,w,d),(z+.152,.459,.375)],shade,n=84,pleat=.042)
    for sign,side in [(1,'L'),(-1,'R')]:
        start(style+'Pants','Leg'+side)
        ball((.238*sign,0,.41),(.224,.255,.232),col,power=.79)
        band((.239*sign,0,.253),.191,.205,.046,trim if style!='berry' else col)
        start(style+'Shoes','Knee'+side)
        x = sign*.245
        shoe = {'berry':red,'marina':blue,'lemon':honey,'luna':lilac,'fern':cocoa}[style]
        band((x,.07,.04),.227,.301,.039,brick if style=='berry' else cream if style in ('marina','luna') else caramel if style=='fern' else moss,power=.8)
        ball((x,.07,.127),(.226,.298,.11),shoe,n=32,power=.75)
        if style=='berry':
            ball((x,0,.19),(.183,.181,.093),cream)
            bow(x,.277,.217,.78,'ffb1b3')
        elif style=='marina':
            ball((x,.242,.109),(.21,.143,.087),lace,power=.65)
            for k in range(3):
                ball((x,.104+.045*k,.235-k*.009),(.108,.018,.016),cream,n=12)
        elif style=='luna':
            band((x,0,.203),.191,.205,.057,lace)
            ball((x,.266,.184),(.081,.066,.081),lace)
            for s in [-1,1]:
                ball((x+.046*s,.27,.268),(.031,.037,.064),lace,(0,s*25,0))
        elif style=='fern':
            band((x,0,.213),.202,.209,.09,cocoa)
            band((x,0,.278),.213,.221,.035,caramel)
            for z in [.189,.232]:
                ball((x,.211,z),(.108,.036,.018),cream)
        else:
            band((x,.008,.242),.233,.24,.119,honey)
            band((x,.008,.341),.241,.251,.035,moss)
            ball((x,.216,.22),(.047,.026,.041),cream)

for name,(verts,faces,tints) in data.items():
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    for poly in mesh.polygons:
        poly.use_smooth=True
    layer=mesh.color_attributes.new(name='Tint',type='FLOAT_COLOR',domain='POINT')
    layer.data.foreach_set('color',[v for c in tints for v in c])
    mesh.color_attributes.active_color_index=0
    uv = mesh.uv_layers.new()
    for loop in mesh.loops:
        x,y,z=mesh.vertices[loop.vertex_index].co
        uv.data[loop.index].uv=(x*.61+y*.43,z*.69-y*.25)
    mesh.update()
    ob=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(ob)
bpy.ops.export_scene.gltf(filepath=str(dest/'outfits.glb'),export_format='GLB',
    export_vertex_color='ACTIVE',export_animations=False,export_materials='NONE',export_yup=True)

