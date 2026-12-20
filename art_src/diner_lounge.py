"""Two reading chairs, rendered in the office camera.
Blender 4.5 -b --factory-startup -t 2 -P art_src/diner_lounge.py
The image occupies Rect2(512,288,256,160) in the original 1280 x 720 view.
"""
from pathlib import Path
from math import pi,sin,cos
import sys,bpy
base=Path(__file__).resolve().parent
sys.path.insert(0,str(base))
import hq
from hq import B,T,S,R,group
dest=base.parent/'assets'/'diner'
dest.mkdir(exist_ok=True,parents=True)
hq.setup(False,True)
sc=hq.s
sc.cycles.samples=14
sc.cycles.max_bounces=3
cx=10.
cy=5.375
ivory='fff2ce'
wood='bc7742'
gold='d59757'
grain='efd3a5'
moss='508781'
jade='78b8a4'
group('Handwoven mat')
B(cx,cy,.024,3.262,1.278,.048,'b36f44',.023)
B(cx,cy,.051,3.208,1.221,.028,'edb274',.012)
B(cx,cy,.068,3.,1.11,.01,'f5d5a0',.004)
for sign in (-1,1):
    for j in range(21):
        y=cy+.054*(j-10)
        R((cx+sign*1.56,y,.048),(cx+sign*(1.70+.021*cos(j)),y,.041),.021,ivory)
    for j in range(24):
        B(cx+.121*(j-11.5),cy+.543*sign,.074,.073,.045,.009,ivory,.003)
    B(cx+sign*1.544,cy,.069,.046,1.17,.012,'b45841',.004)
    group('Teal armchair '+str(sign))
    x=cx+sign
    for side in (-1,1):
        for end in (-1,1):
            R((x+side*.335,cy+end*.344,.073),(x+side*.281,cy+end*.275,.491),.061,wood)
    B(x,cy,.427,.861,.861,.138,wood,.06)
    B(x,cy,.509,.889,.902,.182,moss,.087)
    B(x,cy,.613,.839,.82,.167,jade,.08)
    B(x+sign*.393,cy,.817,.242,.902,.815,moss,.115,(0,sign*.091,0))
    B(x+sign*.325,cy,.931,.235,.775,.536,jade,.114,(0,sign*.091,0))
    for j in (-1,1):
        B(x+sign*.051,cy+.411*j,.679,.772,.156,.33,moss,.077)
        B(x+sign*.051,cy+.411*j,.834,.762,.156,.122,jade,.059)
    group('Handwoven mat details')
group('Small oak side table')
T(cx,cy,.116,.266,.093,wood)
T(cx,cy,.354,.095,.494,wood)
T(cx,cy,.569,.37,.133,wood)
T(cx,cy,.649,.382,.085,grain)
T(cx,cy,.688,.345,.023,'f9dfb4')
# A succulent at the back leaves the near edge clear for a book or music sleeve.
x,y=cx+.035,cy-.1
T(x,y,.787,.108,.178,'cf693e',12)
T(x,y,.867,.145,.048,'df8052')
T(x,y,.894,.115,.012,'633f32')
for j in range(8):
    a=j*pi/4
    S(x+.085*cos(a),y+.085*sin(a),.95,.064,.045,.125,
      ['699145','83b552','477d4c'][j%3],(0,.94,-a))
S(x,y,1.011,.071,.062,.112,'b1ce61')
r=sc.render
r.film_transparent=True
r.use_border=r.use_crop_to_border=True
r.border_min_x=512/1280
r.border_max_x=768/1280
r.border_min_y=272/720
r.border_max_y=432/720
r.filepath=str(dest/'lounge.png')
bpy.ops.render.render(write_still=True)
