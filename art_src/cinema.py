"""A two-zone theater in the same ground projection as the apartment office.
From root: Blender -b --factory-startup -t 3 --python-exit-code 1 -P art_src/cinema.py
"""
import sys, bpy, random
from pathlib import Path
from math import sin,cos,pi
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'art_src'))
import hq
from hq import B,T,S,R,group,light,plant,b
out=root/'assets/shops'
out.mkdir(exist_ok=True,parents=True)
hq.setup(False,False)
sc=hq.s
sc.cycles.samples=9
sc.cycles.diffuse_bounces=2
sc.cycles.max_bounces=3
sc.render.resolution_x=1600
sc.render.resolution_y=900
sc.view_settings.exposure=-.16
font=bpy.data.fonts.load('/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf')
def type_at(x,y,z,word,size,col,rotation=pi/2):
    c=bpy.data.curves.new('Sign',type='FONT')
    c.body=word;c.size=size;c.extrude=.008;c.bevel_depth=.003;c.bevel_resolution=2
    c.align_x='CENTER';c.align_y='CENTER';c.font=font
    o=bpy.data.objects.new(word,c);b.group.objects.link(o)
    o.location=(x,-y,z);o.rotation_euler.x=rotation
    c.materials.append(b.material(col))
    bpy.context.view_layer.objects.active=o;o.select_set(True)
    bpy.ops.object.convert(target='MESH')
    o.select_set(False)
def asterisk(x,y,z,r,col):
    for j in range(4):
        a=j*pi/4
        R((x-cos(a)*r,y,z-sin(a)*r),(x+cos(a)*r,y,z+sin(a)*r),r*.096,col)

cream='fff1cf'; lightgold='ffdd91';lamp='fff5ae'; amber='ffcc7f'
gold='e5a657'; teal='28515a'; sky='76bfb8'; navy='233046'; prune='512437'
velvet='af2940'; reds=['94263b','b92c43','da4652','8f2138']; carpet='49253e';chocolate='613931';green='48837a'
hq.foundation(20,10)
group('Marble plaza and star carpet')
for i in range(10):
    for j in range(13):
        B((i+.5)*.76,(j+.5)*.77,-.033,.75,.76,.063,('f2d5ab' if (i+j)%2==0 else 'efd0a3'),.007)
B(13.8,5,-.025,12.43,10,.05,carpet,.02)
# Carpet panels with tufted borders and brass aisle details
for x in [8.96,19.23]:
    B(x,5,.008,1.42,10,.02,'a23b46',.008)
    for sign in [-1,1]:
        B(x+sign*.61,5,.02,.04,10,.015,gold,.005)
        for j in range(11):
            B(x+sign*.545,j*.925+.36,.032,.087,.12,.018,amber,.008)
for i in range(15):
    for j in range(11):
        x=10.09+i*.554;y=.46+j*.889+.18*(i%2)
        B(x,y,.01,.068,.068,.013,'c77957',.002,(0,0,.785))
B(4.45,9.02,.009,3.4,1.62,.02,teal,.008)
B(4.45,9.02,.024,3.2,1.43,.016,'408b82',.006)
for x in [3.48,5.42]:
    for j in [0,1]:
        for ss in [-1,1]:
            o=B(x+ss*.087,8.89+.32*j,.046,.067,.262,.027,cream,.008,(0,0,ss*.77))
type_at(4.45,9.015,.063,'EXIT',.525,cream,0)
group('Velvet and turquoise theater shell')
B(3.74,-.1,1.28,7.8,.22,2.77,teal,.063)
B(13.83,-.1,1.61,12.68,.23,3.43,navy,.057)
for x,z,h,w,col in [(3.75,2.66,0.13,7.8,gold),(13.83,3.32,.15,12.68,gold),(3.75,.14,.19,7.78,chocolate),(13.83,.1,.18,12.62,'ae6259')]:
    B(x,.025,z,w,.24,h,col,.036)
for x,col in [(-.065,'498980'),(20.065,navy)]:
    B(x,1.77,1.27,.19,3.81,2.72,col,.072)
    B(x,6.8,.20,.19,6.42,.45,col,.047)
    B(x,6.8,.45,.239,6.53,.067,gold)
    B(x,1.83,2.66,.239,3.897,.075,gold)
for y,d in [(1.08,2.27),(2.9,1.43),(8.34,3.41)]:
    h=2.72 if y<2 else .93
    B(7.56,y,h*.5,.22,d,h,teal,.025)
    B(7.56,y,h,.253,d,.086,gold)
for x in [0.18,7.258]:
    for k in range(3):
        B(x+.059*(k-1),.033,1.25,.027,.068,2.51,'efb350',.01)
# Ticket counter and luminous marquee
group('Marquee and ticket office')
B(3.63,.135,2.03,4.23,.21,1.153,'793a39',.13)
B(3.63,.249,2.03,4.059,.125,.995,'ea8052',.096)
B(3.63,.338,2.03,3.8,.093,.76,velvet,.084)
for sign in [-1,1]:
    for j in range(16):
        S(1.814+j*.241,.371,2.03+sign*.455,.04,.038,.04,lamp)
type_at(3.63,.414,2.025,'C I N E M A',.52,lamp)
for x in [.86,6.441]:
    asterisk(x,.24,2.04,.30,lightgold)
    S(x,.238,2.04,.13,.055,.13,lamp)
light(3.63,.62,1.62,27,'ffb950',.33)
for x in [.69,1.18,5.84,6.39,6.91]:
    for y in [.17,.33]:
        for j in range(4):
            T(x,y,.105+.211*j,.153,.201,'bd5847',12)
            T(x,y,.206+.211*j,.181,.027,cream)
B(3.36,1.988,.464,5.41,1.01,.914,'a6603a',.075)
for i in range(32):
    B(.754+i*.167,2.504,.493,.145,.07,.72,'c97d47' if i%2 else 'd58c51',.029)
for z in [.099,.85]:B(3.36,2.53,z,5.43,.096,.096,gold,.027)
B(3.36,1.99,.957,5.624,1.16,.15,'a45139',.058)
B(3.36,1.99,1.018,5.626,1.151,.087,cream,.041)
B(3.82,2.588,.495,2.308,.081,.562,teal,.047)
B(3.82,2.64,.495,2.171,.042,.432,'38645e')
type_at(3.82,2.69,.485,'TICKETS',.327,cream)
# Popcorn machine, bags and payment terminal
group('Popcorn')
for x in [.891,2.162]:
    for y in [1.612,2.295]:
        B(x,y,1.526,.068,.067,.868,'b63b38')
B(1.523,1.928,1.165,1.411,.826,.184,velvet,.047)
B(1.523,1.928,2.019,1.536,.921,.22,'c63737',.06)
B(1.523,1.928,2.14,1.512,.898,.062,gold,.03)
type_at(1.523,2.41,2.022,'POP CORN',.177,lamp)
for j in range(75):
    S(random.uniform(.95,2.07),random.uniform(1.672,2.238),random.uniform(1.247,1.568),.087,.079,.08,random.choice(('fff1d5','f8d278','ffd794')))
T(1.54,1.876,1.718,.215,.167,'495268',12)
light(1.519,2.081,1.856,3,'ffc25a',.143)
for x in [2.48,2.865]:
    T(x,2.268,1.275,.157,.398,'e35643',12)
    T(x,2.268,1.352,.177,.064,cream)
    T(x,2.268,1.48,.184,.043,cream)
    R((x,2.27,1.51),(x-.056,2.27,1.77),.014,velvet)
B(3.85,1.953,1.111,.889,.606,.126,navy,.054)
B(3.85,1.967,1.445,.946,.13,.621,'253849',.055,(.19,0,0))
B(3.85,2.061,1.437,.753,.058,.476,'508c8b',.02,(.19,0,0))
for j in range(3):
    B(3.76,2.101,1.53-.089*j,.475-j*.074,.03,.032,lightgold,.008)
B(4.75,2.223,1.121,.387,.43,.113,teal,.035)
B(4.75,2.223,1.183,.293,.377,.011,'739b9e')
for i in range(4):B(4.85,1.714,1.084+.026*i,.58,.245,.028,('cc6641' if i%2 else 'f6be6f'),.012,(0,0,.082*i))
plant(5.599,1.967,1.063,1.33)
plant(6.793,1.292,0,2.191)
group('Waiting room')
B(.773,6.82,.29,1.13,2.79,.59,'417972',.145)
B(.372,6.82,.68,.46,2.84,.83,'447c7b',.15)
for y in [5.91,6.82,7.73]:
    B(.988,y,.612,.861,.886,.316,'7bb8a6',.134)
    B(.679,y,.936,.386,.665,.607,('ffc362' if y==6.82 else 'd96c54'),.142,(0,.19,0))
plant(.701,8.56,.0,1.534)
# Movie posters, themes map to the two animated films
group('Posters')
for i,x in enumerate([2.823,4.508]):
    B(x,.086,1.054,1.372,.11,1.107,gold)
    B(x,.151,1.054,1.247,.039,1.009,('74aebf' if i==0 else '4f5a90'))
    S(x+.213,.201,1.204,.171,.034,.171,lightgold)
    for k in range(4):
        S(x-.414+k*.266,.237,.774+.056*(k%2),.19,.056,.205,'fee6c8' if not i else '81b5af')
# Verification means passing through a live scanner in the center opening.
group('Scan gates')
for y in [3.813,6.713]:
    B(7.559,y,.538,.963,.486,1.078,teal,.068)
    B(7.559,y,1.063,1.021,.515,.131,'f4be64',.047)
    B(7.322,y,1.146,.349,.281,.036,'204359')
    B(7.322,y,1.178,.219,.157,.036,'95ffc8')
    T(7.652,y,1.411,.059,.579,teal)
    S(7.652,y,1.719,.13,.13,.13,lamp)
for k in range(2):
    for sign in [-1,1]:B(7.35+k*.51,5.264+sign*.184,.04,.092,.472,.032,teal,.007,(0,0,sign*.73))
# Auditorium
group('Drapes and cinema screen')
for x in [8.93,19.066]:
    for k in range(-3,4):
        T(x+k*.318,.336,1.57,.22,3.15,reds[(k+3)%4])
        S(x+k*.318,.34,3.076,.233,.221,.152,'aa2f43')
    B(x,.173,3.23,2.369,.314,.173,gold,.051)
    for zz in [.15,2.8]:
        B(x,.574,zz,2.18,.084,.067,gold,.02)
for x in [9.,19.17]:
    B(x,1.107,.717,.696,.719,1.437,'293044',.094)
    for z in [.467,1.035]:
        R((x,1.458,z),(x,1.536,z),.249,'4e4354')
        R((x,1.536,z),(x,1.56,z),.168,'1e2435')
        S(x,1.577,z,.087,.047,.087,'3e4058')
B(14.015,.263,1.778,8.451,.453,3.211,gold,.079)
B(14.015,.484,1.782,8.308,.166,3.042,'1e2335',.033)
B(14.015,.574,1.78,8.011,.031,2.79,'bde2ff',.014)
B(14.011,.78,.107,8.7,1.293,.237,'6d2939',.057)
B(14.011,1.407,.18,8.688,.068,.059,amber,.013)
for i in range(13):S(10.18+i*.637,1.43,.156,.038,.025,.038,lamp)
# Show a colorful retro countdown plate on the idle cinema screen.
for step,(r,c) in enumerate([(.969,'7cabbc'),(.847,'315666'),(.766,'ffdc90'),(.715,'315666')]):
    R((14.,.606+step*.018,1.78),(14.,.627+step*.018,1.78),r,c)
type_at(14.005,.711,1.765,'3',1.141,cream)
for xx in [11.24,12.03,12.57,15.47,16.,16.664]:
    asterisk(xx,.649,1.79+.56*sin(xx*5),.134 if xx>16 else .096,'77a8bf')
light(14.,1.8,2.63,72,'d1eeff',1.1)
group('Stadium seating')
for j in range(3):
    y=4.383+2.357*j
    for i in range(6):
        x=10.75+i*1.375
        B(x,y,.271,1.015,.727,.462,prune,.074)
        B(x,y-.156,.529,1.049,.773,.274,reds[2],.121)
        B(x,y+.22,.827,1.146,.312,1.125,'8b2437',.153,(.115,0,0))
        B(x,y+.356,.91,1.02,.145,.85,reds[1],.072,(.115,0,0))
        B(x,y+.441,1.082,.299,.037,.12,'692237',.019)
        B(x,y+.467,1.082,.137,.032,.042,gold,.016)
        for sign in [-1,1]:
            B(x+sign*.565,y-.153,.531,.172,.769,.41,'5c2d39',.077)
            B(x+sign*.565,y-.153,.807,.192,.824,.15,reds[2],.069)
    for x in [9.771,18.604]:
        B(x,y,.055,.173,1.23,.104,amber,.031)
    for x in [10.75,17.625]:light(x,y,1.85,5,'ff8c4d',.38)
# Camera and viewport are live when opening the supplied project.
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.region_3d.view_perspective='CAMERA';space.region_3d.view_camera_zoom=10.
            space.shading.type='SOLID';space.shading.color_type='MATERIAL';space.overlay.show_overlays=False
sc.render.filepath='//../assets/shops/cinema.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art_src'/'cinema.blend'),compress=True)
sc.render.filepath=str(out/'cinema.png')
bpy.ops.render.render(write_still=True)
# Isolated seat backs. This layer is only drawn at the bear's depth.
for o in sc.objects:
    if o.type=='MESH':
        o.visible_camera=(o.users_collection[0].name=='Stadium seating' and o.location.z>.777 and o.location.y< -4.4)
sc.render.film_transparent=True
sc.cycles.samples=3
sc.render.filepath=str(out/'cinema_front.png')
bpy.ops.render.render(write_still=True)
