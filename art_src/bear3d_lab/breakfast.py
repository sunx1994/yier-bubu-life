"""Run on bubu.blend next to yier.blend. Pass -- OUTPUT [frame names].
Use the same lens, lighting, shaders, rigs and transparent margins as Morning.
"""
import math
import runpy
import sys
from pathlib import Path

args = sys.argv[sys.argv.index("--")+1:]
sys.argv = [sys.argv[0],"--",args[0],"setup_only"]
studio = runpy.run_path(str(Path(__file__).with_name("morning.py")))
studio["args"][:] = args
bubu, yier, pose, render, lids, ease = [studio[k] for k in ("bubu","yier","pose","render","lids","ease")]

def blink(value):
    for lid in lids:
        lid.value = value

def sit(p, amount):
    for side in ["L","R"]:
        p["Leg"+side].rotation_euler.x = -1.06*amount
        p["Leg"+side].location.z = -.08*amount

pose(yier,8,0)
for i in range(13):
    up = ease(1,7,i)
    stretch = ease(2,7,i)*(1-ease(8,12,i))
    blink(1-ease(7,10,i))
    p = pose(bubu,0,0)
    sit(p,1-up)
    p["Head"].rotation_euler = (.12*(1-up)-.095*stretch,.25*(1-up),0)
    p["Spine"].rotation_euler.x = -.06*(1-up)
    for sign,side in [(1,"L"),(-1,"R")]:
        p["Arm"+side].rotation_euler = (-.28,-sign*1.65*stretch,0)
    render("wake%02d"%i)

# Paws meet just below the egg. The game mirrors the pair according to their
# approach and draws the unique carried object on the transfer arc.
blink(0)
for i in range(12):
    turn = ease(0,7,i)
    reach = ease(2,11,i)
    for rig,sign in [(bubu,1),(yier,-1)]:
        p = pose(rig,sign*(-1.29+.23*reach),sign*.98*turn)
        p["Head"].rotation_euler = (.11*reach,-sign*.035*reach,-sign*.21*turn)
        p["Head"].location.y = .07*reach
        p["Spine"].rotation_euler.x = -.045*turn
        for outer,side in [(True,"R" if sign>0 else "L"),(False,"L" if sign>0 else "R")]:
            arm = p["Arm"+side]
            arm.rotation_euler = (-1.06*reach,sign*.13*reach,sign*(.93 if outer else -.24)*reach)
            arm.location.y = -.22*reach
            arm.scale = (1,1+.36*reach,1+.51*reach)
    render("pass%02d"%i,True)

for rig,other,sign,name in [(bubu,yier,1,"bubu"),(yier,bubu,-1,"yier")]:
    pose(other,8,0)
    for i in range(10):
        bite = ease(0,9,i)
        blink(ease(6,9,i))
        p = pose(rig,0,sign*1.12)
        sit(p,1)
        p["Spine"].rotation_euler.x = -.05-.06*bite
        p["Head"].rotation_euler = (.015+.105*bite,sign*.04,-sign*.31)
        for outer,side in [(True,"R" if sign>0 else "L"),(False,"L" if sign>0 else "R")]:
            arm = p["Arm"+side]
            arm.rotation_euler = (-.79-.70*bite if outer else -.86,0,sign*(.5 if outer else -.26))
            arm.location.y = -.08
        render(name+str(i))
