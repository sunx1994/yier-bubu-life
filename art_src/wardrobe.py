"""Blender 4.5 -b -t 4 -P art_src/wardrobe.py -- [type:0 ...]
Bake independent garment layers with holdouts for the moving paws and face.
The source scenes and original PNGs remain unchanged. Run pack_wardrobe.gd next.
"""
import bpy, sys
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector
from pathlib import Path
root=Path(__file__).resolve().parents[1]
import runpy
parts=runpy.run_path(str(root/'art_src/outfits.py'))
build,blob=parts['build'],parts['blob']
dest=root/'art_src'/'wear_cache'
wanted=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
scenes={'work_shot':{'close':(1,24)},'office_motion':{'type':(1,24),'rest':(25,20),'chat':(45,20),'sitdown':(65,14)},'food_motion':{'eat':(1,24),'coffee':(25,20),'bread':(45,20)},'play_motion':{'stride':(6,8),'play':(14,28)},'bear':{'still':(1,27)},'bed_motion':{'rise':(1,20),'stretch':(21,20),'flop':(41,20)}}
def prepare(scene):
    bpy.ops.wm.open_mainfile(filepath=str(root/'art_src'/(scene+'.blend')),load_ui=False,use_scripts=False)
    s=bpy.context.scene
    s.render.film_transparent=True
    s.render.use_border=True
    s.render.use_crop_to_border=False
    s.render.image_settings.file_format='PNG'
    s.render.image_settings.color_mode='RGBA'
    s.render.image_settings.color_depth='8'
    s.render.use_persistent_data=True
    s.render.resolution_percentage=100
    s.cycles.samples=3 if scene=='work_shot' else 2
    s.cycles.max_bounces=1
    s.cycles.use_denoising=True
    s.camera.data.dof.use_dof=False
    for ob in list(s.objects):
        if ob.type not in ('MESH','CURVE'): continue
        if ob.name.startswith('Fleece') or ob.name.startswith('Petal') or ob.name.startswith('Pollen'):
            ob.hide_render=True
        ob.is_holdout=True
    pieces=build()
    for o in pieces['hat']:
        # This camera sees the top of the head. Keep the brim on the surface of the skull.
        o.location.z+=.26
        o.location.y-=.16
    for o in pieces['scarf']:
        o.location.y-=.20
        o.location.z-=.07
    wool=pieces['coat'][0].data.materials[0]
    for side in [-1,1]:
        arm=bpy.data.objects['Sleeve '+str(side)]
        pieces['coat'].append(blob('Wool sleeve',arm,(0,0,-.092),(.17,.175,.251),wool))
    return s,pieces
for scene,clips in scenes.items():
    todo=[(name,n,start+n) for name,(start,count) in clips.items() for n in range(count) if not wanted or name in wanted or f'{name}:{n}' in wanted]
    if not todo:continue
    s,pieces=prepare(scene)
    for name,n,frame in todo:
        s.frame_set(frame)
        for part in pieces:
            # Overscan the hat alone so the pompom survives a hop or a tall pose.
            padded = part=='hat' and name!='close'
            if name!='close':
                size=416 if padded else 320
                s.render.resolution_x=s.render.resolution_y=size
                s.camera.data.ortho_scale=3.285*size/320
            path=dest/name/(f'{n:02}_hat_full.png' if padded else f'{n:02}_{part}.png')
            if path.exists(): continue
            path.parent.mkdir(exist_ok=True,parents=True)
            for k,obs in pieces.items():
                for ob in obs: ob.hide_render=k!=part
            bpy.context.view_layer.update()
            points=[world_to_camera_view(s,s.camera,o.matrix_world@Vector(v)) for o in pieces[part] for v in o.bound_box]
            r=s.render
            r.border_min_x=r.border_min_y=0.0
            r.border_max_x=r.border_max_y=1.0
            r.border_max_x=min(1,max(p.x for p in points)+.02)
            r.border_min_x=max(0,min(p.x for p in points)-.02)
            r.border_max_y=min(1,max(p.y for p in points)+.02)
            r.border_min_y=max(0,min(p.y for p in points)-.02)
            s.render.filepath=str(path)
            bpy.ops.render.render(write_still=True)
