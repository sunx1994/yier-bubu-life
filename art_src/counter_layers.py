"""Keep the tills and machine in front of the animated cashier, on the office camera."""
from pathlib import Path
import bpy
from hq import B,S,T,R,group

def espresso():
    enamel,edge,ivory,copper='23625e','243d42','fff0ca','d88d47'
    x=2.05
    group('Lever espresso machine')
    B(x,7.49,1.66,1.24,.55,1.09,enamel,.1)
    B(x,7.765,1.66,1.11,.06,.88,edge,.03)
    B(x,7.76,2.054,1.29,.562,.456,ivory,.097)
    B(x,8.012,2.04,1.18,.105,.317,enamel,.034)
    for j in [-1,0,1]:
        S(x+j*.237,8.084,2.068,.062,.045,.066,'ffdd91' if j else copper)
    B(x,7.807,1.161,1.33,.733,.12,edge,.04)
    for j in range(10):
        B(x+(j-4.5)*.117,7.936,1.228,.043,.38,.019,'98ada3',.006)
    T(x+.231,7.941,1.811,.18,.097,copper)
    T(x+.231,7.941,1.719,.069,.114,edge)
    R((x+.28,7.928,1.831),(x+.716,8.018,1.809),.06,edge)
    R((x-.35,7.837,1.831),(x-.45,8.011,1.36),.032,copper)
    T(x-.384,7.985,1.397,.15,.322,'b7c9c1',11)
    T(x-.32,7.51,2.464,.23,.344,'975334',13)
    T(x-.32,7.51,2.648,.306,.06,edge)
    T(x+.24,7.53,2.368,.15,.155,ivory)
    T(x+.24,7.53,2.454,.155,.025,copper)
    T(x+.24,7.53,2.536,.15,.155,ivory)
    T(x+.24,7.53,2.619,.155,.025,copper)

def foreground(scene,shop,groups):
    # 320 x 224 crop. Object visibility changes after saving the editable salon.
    for obj in scene.objects:
        if obj.type in {'MESH','FONT','CURVE'}:
            obj.visible_camera=any(g.name in groups for g in obj.users_collection)
    r=scene.render
    r.film_transparent=True
    r.use_border=r.use_crop_to_border=True
    r.border_min_x=96/1280
    r.border_max_x=416/1280
    r.border_min_y=208/720
    r.border_max_y=432/720
    scene.cycles.samples=5
    dest=Path(__file__).resolve().parents[1]/'assets'/'staff'
    dest.mkdir(exist_ok=True,parents=True)
    r.filepath=str(dest/(shop+'.png'))
    bpy.ops.render.render(write_still=True)
