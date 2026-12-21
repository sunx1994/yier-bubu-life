from math import *
from pathlib import Path
from mathutils import Vector
import bpy,sys,os
DIR=Path(__file__).resolve().parents[1]
os.chdir(DIR)
s=bpy.context.scene
O=bpy.data.objects
M=bpy.data.materials
args=sys.argv[sys.argv.index('--')+1:]
bpy.context.preferences.filepaths.save_version=0
def save(name):
    s.camera=O['Camera']
    s.render.filepath='//renders/preview.png'
    s.render.use_persistent_data=False
    bpy.context.view_layer.update()
    bpy.ops.wm.save_as_mainfile(filepath=str(DIR/name),compress=True)
def render(tag,samples=16,only=None):
    s.cycles.samples=samples
    s.render.use_persistent_data=True
    for key,camera in (('front','Camera'),('left45','Camera • L45')):
        if only and key!=only:continue
        s.camera=O[camera]
        bpy.context.view_layer.update()
        s.render.filepath=str(DIR/'renders'/f'{tag}_{key}.png')
        bpy.ops.render.render(write_still=True)
    s.camera=O['Camera']
def node(nt,typ,x,y):
    a=nt.nodes.new('ShaderNode'+typ)
    a.location=(x,y)
    return a
def rgb(v):
    return tuple(((int(v[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))+(1,)
