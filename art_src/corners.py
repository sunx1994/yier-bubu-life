"""Blender -b -t 5 -P art_src/corners.py. Reuse the flat's lights, scale and lens."""
from pathlib import Path
from mathutils import Vector
from math import pi, sin, cos
import sys, bpy

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root/'art_src'))
import flat as f
from flat import B, S, T, R, cream, oak, walnut, gold

# Lacquer, shadow trim, linen and petal colours.
themes = [
    ('61b6a7','317568','e0eee0','ffc74d','ff8b74'),
    ('eba750','ae6432','fff0c7','fff0aa','f37931'),
    ('ec8595','b34c69','ffe1dc','ff5680','fff0d8')]
def wheel(x,y,z):
    T(x,y,z,.106,.08,'644735',10,(pi/2,0,0))
    T(x,y+.015,z,.067,.09,gold,10,(pi/2,0,0))

def cart(main,trim,linen,a,b):
    for x in [-.51,.51]:
        for y in [-.24,.24]:
            wheel(x,y,.11)
            R((x,y,.15),(x,y,.93),.031,walnut)
    for z in [.28,.89]:
        B(0,0,z,1.2,.65,.13,main,.059)
        B(0,0,z+.063,1.12,.57,.035,oak,.016)
        B(0,.321,z-.02,1.08,.018,.027,trim,.008)
        for x in [-.51,.51]: S(x,.326,z,.029,.015,.029,gold)
    for y in [-.24,.24]:
        R((-.51,y,.9),(-.70,y,1.1),.026,walnut)
    R((-.70,-.27,1.1),(-.70,.27,1.1),.044,oak)
    for i,col in enumerate([cream,trim,'ffb462']):
        B(-.22,.045,.38+.115*i,.53,.38,.105,col,.02,(0,0,.04-i*.06))
        B(-.22,.232,.38+.115*i,.43,.035,.067,'fff5d8',.012)
    T(.27,0,.53,.175,.35,linen,11)
    T(.27,0,.72,.194,.062,trim)
    # Enamel pot and two cups.
    S(-.255,-.055,1.174,.222,.211,.202,linen)
    R((-.13,-.055,1.12),(.034,-.055,1.335),.061,linen)
    T(-.255,-.055,1.338,.165,.051,main,8)
    S(-.255,-.055,1.393,.058,.052,.045,trim)
    for i in range(9):
        def handle(t):
            return (-.4-.17*sin(t),-.055,1.18+.113*cos(t))
        R(handle(pi*i/9),handle(pi*(i+1)/9),.025,trim)
    for x,y,col in [(.144,.121,'ffe8b4'),(.397,-.071,'f48c74')]:
        T(x,y,1.054,.093,.18,col,12)
        T(x,y,1.147,.087,.008,'844a31')
        S(x+.102,y,1.064,.063,.03,.053,col)

def cloud(main,trim,linen,a,b):
    for x in [-.25,.25]:
        for y in [-.17,.17]:
            R((x,y,.26),(x*1.18,y*1.18,.033),.045,walnut)
    B(0,0,.426,.83,.578,.47,main,.082)
    B(0,.282,.43,.707,.053,.32,linen,.026)
    S(0,.34,.44,.054,.04,.054,trim)
    B(0,0,.677,.91,.646,.096,oak,.044)
    T(0,0,.779,.27,.114,trim,9)
    T(0,0,.831,.235,.032,gold)
    for x,z,r in [(-.256,1.045,.222),(.253,1.062,.233),(0,1.224,.298)]:
        S(x,0,z,r,.201,r,'ffdd91')
    S(0,.024,1.069,.345,.216,.233,'ffdd91')
    for side in [-1,1]:
        S(.115*side,.237,1.136,.031,.024,.043,'552f34')
        S(.211*side,.208,1.081,.056,.019,.033,'ff937b')
    for i in range(6):
        def smile(t):
            return (.055*cos(t),.241,1.095-.031*sin(t))
        R(smile(i*pi/6),smile((i+1)*pi/6),.012,'693b35')

def tulip(main,trim,linen,a,b):
    for i in range(4):
        t = i*pi/2+.72
        x,y = .282*cos(t),.282*sin(t)
        R((x,y,.4),(1.2*x,1.2*y,.022),.04,walnut)
    T(0,0,.39,.355,.088,oak)
    T(0,0,.643,.263,.424,main,13)
    for i in range(20):
        t = i*pi/10
        R((.261*cos(t),.261*sin(t),.471),(.331*cos(t),.331*sin(t),.838),.016,linen)
    T(0,0,.862,.369,.092,main)
    T(0,0,.91,.313,.014,'654637')
    for i in range(11):
        t = 2*pi*i/11
        S(.265*cos(t),.265*sin(t),1.042,.093,.074,.281,'508952' if i%2 else '86af54',(0,.84,-t))
    for x,y,z,col in [(-.26,-.13,1.33,b),(.04,-.176,1.5,a),(.304,-.06,1.264,b),
                      (.17,.158,1.37,a),(-.116,.16,1.23,b)]:
        R((0,0,.877),(x,y,z),.021,'4d7954')
        S(x,y,z,.134,.131,.147,col)
        for k in range(4):
            t = k*pi/2+.57
            S(x+.081*cos(t),y+.081*sin(t),z+.049,.068,.089,.148,col,(0,.11,-t))

def rug(main,trim,linen,a,b):
    for edge,z,col in [(1,.028,trim),(.967,.043,main),(.81,.054,linen),(.75,.06,main)]:
        ob=T(0,0,z,edge,.02,col)
        ob.scale.y *= .689
    for i in range(50):
        t=2*pi*i/50
        S(.897*cos(t),.615*sin(t),.059,.031,.012,.01,linen,(0,0,pi/2-t))
    for i in [-1,1]:
        S(i*.116,.16,.069,.227,.144,.019,linen)
        S(i*.329,-.074,.068,.1,.109,.021,linen)
        S(i*.12,-.221,.068,.105,.122,.02,linen)
        for j in range(-4,5):
            x=(.99-j*j*.011)*i
            R((x-.02*i,j*.097,.044),(x+.069*i,j*.097,.046),.022,linen)
    S(0,.059,.07,.233,.155,.022,linen)

f.night=f.preview=False
f.setup()
s=f.s
s.render.resolution_x,s.render.resolution_y=1280,768
s.camera.data.ortho_scale=10.
s.render.film_transparent=True
s.cycles.samples=24
bpy.context.view_layer.update()
v=s.camera.matrix_world.to_quaternion()
center=Vector((8,-4,0))
s.camera.location = center+v@Vector((0,0,26))
# Each cell is 320x256 at double density. Foot origin y=200, rug centre y=128.
for row,theme in enumerate(themes):
    for col,build in enumerate([cart,cloud,tulip,rug]):
        f.group('Corner %d-%d'%(row,col))
        build(*theme)
        u=col*320+160
        w=row*256+(128 if col==3 else 200)
        anchor=center+v@Vector(((u-640)/128,(384-w)/128,0))
        for ob in f.b.group.objects:
            ob.location += anchor
s.render.filepath=str(root/'assets/morning/moving/corners.png')
bpy.ops.render.render(write_still=True)
