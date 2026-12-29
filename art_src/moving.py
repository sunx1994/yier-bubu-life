"""Clean, independently movable versions of the three original purchases.
blender -b -t 5 --python-exit-code 1 -P art_src/moving.py
"""
from pathlib import Path
from mathutils import Vector
import sys, bpy

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root/'art_src'))
import flat as f

f.night = f.preview = False
f.setup()
f.extras()
s = f.s
# Same camera, yaw, elevation, and materials as flat.py. The three bases
# land exactly on row 128. Keep the lamp separate from the shelf this time.
s.render.resolution_x, s.render.resolution_y = 640, 320
s.camera.data.ortho_scale = 5.
s.render.film_transparent = True
s.cycles.samples = 22
bpy.context.view_layer.update()
v = s.camera.matrix_world.to_quaternion()
across = v @ Vector((1,0,0))
up = v @ Vector((0,1,0))
center = Vector((8,-4,0))
s.camera.location += center + up*(48/64) - (s.camera.location - (v @ Vector((0,0,26))))
pieces = {'shelf':(11.645,5.27,75), 'lamp':(11.35,3.488,184), 'plant':(5.802,.746,274)}
for ob in s.objects:
    name = ob.users_collection[0].name
    if name in pieces:
        x,y,u = pieces[name]
        ob.location += center + across*((u-160)/64) - Vector((x,-y,0))
    elif ob.type == 'MESH':
        ob.hide_render = True
out = root/'assets/morning/moving'
out.mkdir(parents=True,exist_ok=True)
s.render.filepath = str(out/'pieces.png')
bpy.ops.render.render(write_still=True)
