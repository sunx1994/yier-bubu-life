"""Bake the three optional garments through the same camera as their plush pose."""
import bpy,sys,runpy
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
P=Path(__file__).resolve().parent
s=bpy.context.scene
args=sys.argv[sys.argv.index('--')+1:]
clip=args[0]
close=clip=='close'
if not close:
    poses=runpy.run_path(str(P/'sprites.py'),run_name='poses')
parts=runpy.run_path(str(P.parent/'outfits.py'))
r=s.render
r.film_transparent=True
r.use_border=True
r.use_crop_to_border=False
r.image_settings.file_format='PNG'
r.image_settings.color_mode='RGBA'
r.image_settings.color_depth='8'
r.use_persistent_data=True
r.resolution_percentage=100
s.cycles.samples=3 if close else 2
s.cycles.adaptive_min_samples=1
s.cycles.max_bounces=1
s.cycles.use_denoising=True
s.camera.data.dof.use_dof=False
for ob in list(s.objects):
    if ob.type=='CURVES':
        ob.visible_camera=False
        ob.visible_shadow=False
        continue
    if ob.type in ('MESH','CURVE'):
        ob.is_holdout=True
pieces=parts['build']()
for o in pieces['hat']:
    o.location.z+=.268
    o.location.y-=.168
for o in pieces['scarf']:
    o.location.y-=.065 if clip=='typing' else .196
    o.location.z-=.067
wool=pieces['coat'][0].data.materials[0]
sleeves=[]
for side in [-1,1]:
    arm=bpy.data.objects['Sleeve '+str(side)]
    sleeve=next(o for o in arm.children if o.name.startswith('Short sleeve'))
    layer=parts['blob']('Wool sleeve',arm,(0,0,-.092),(.176,.175,.251),wool)
    sleeves.append((sleeve,layer))
    pieces['coat'].append(layer)
for items in pieces.values():
    for o in items:o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons))
folder=P/'local'/'garments'/clip
folder.mkdir(parents=True,exist_ok=True)
for n in map(int,args[1:]):
    if close:s.frame_set(n+1)
    else:poses['pose'](clip,n)
    for sleeve,layer in sleeves:
        layer.location=sleeve.location
        layer.scale=(.176,.175,.251*sleeve.scale.z)
    for part in pieces:
        pad=part=='hat' and not close
        if not close:
            size=416 if pad else 320
            r.resolution_x=r.resolution_y=size
            s.camera.data.ortho_scale=3.335*size/320
        path=folder/(f'{n:02}_{part}.png')
        if path.exists():continue
        for k,obs in pieces.items():
            for ob in obs:ob.hide_render=k!=part
        bpy.context.view_layer.update()
        points=[world_to_camera_view(s,s.camera,o.matrix_world@Vector(v)) for o in pieces[part] for v in o.bound_box]
        r.border_max_x=min(1,max(p.x for p in points)+.018)
        r.border_min_x=max(0,min(p.x for p in points)-.018)
        r.border_max_y=min(1,max(p.y for p in points)+.018)
        r.border_min_y=max(0,min(p.y for p in points)-.018)
        r.filepath=str(path)
        bpy.ops.render.render(write_still=True)
