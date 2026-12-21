"""Bake independently switchable clothes with true geometry occlusion at each motion pose."""
from pathlib import Path
import sys,runpy,bpy
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
sys.path.insert(0,str(Path(__file__).resolve().parent))
import motion as M
lib=runpy.run_path(str(M.A/'outfits.py'))
def bake(clip,ns):
    s=M.s;r=s.render
    r.use_border=True;r.use_crop_to_border=False
    s.cycles.samples=2;s.cycles.adaptive_min_samples=1
    s.cycles.max_bounces=1;s.cycles.use_denoising=True
    s.camera.data.dof.use_dof=False
    for ob in list(s.objects):
        if ob.type=='CURVES':bpy.data.objects.remove(ob,do_unlink=True)
        elif ob.type in ('MESH','CURVE'):ob.is_holdout=True
    parts=lib['build']()
    for o in parts['hat']:o.location.z+=.268;o.location.y-=.168
    for o in parts['scarf']:o.location.y-=.146;o.location.z-=.067
    wool=parts['coat'][0].data.materials[0]
    for a in M.arms:parts['coat'].append(lib['blob']('Wool sleeve',a,(0,0,-.092),(.176,.175,.251),wool))
    for objs in parts.values():
        for o in objs:o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons))
    folder=M.D/'garments'/clip
    folder.mkdir(parents=True,exist_ok=True)
    for n in ns:
        M.frame(clip,n)
        for part in parts:
            path=folder/(str(n).zfill(2)+'_'+part+'.png')
            if path.exists():continue
            size=416 if part=='hat' else 320
            r.resolution_x=r.resolution_y=size
            s.camera.data.ortho_scale=3.335*size/320
            for k,objs in parts.items():
                for o in objs:o.hide_render=k!=part
            bpy.context.view_layer.update()
            points=[world_to_camera_view(s,s.camera,o.matrix_world@Vector(v)) for o in parts[part] for v in o.bound_box]
            r.border_max_x=min(1,max(p.x for p in points)+.021);r.border_min_x=max(0,min(p.x for p in points)-.021)
            r.border_max_y=min(1,max(p.y for p in points)+.021);r.border_min_y=max(0,min(p.y for p in points)-.021)
            r.filepath=str(path)
            bpy.ops.render.render(write_still=True)
M.perform(bake,sys.argv[sys.argv.index('--')+1:])
