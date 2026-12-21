"""Sample the original motion libraries at their authored frame numbers. No source files are saved."""
from pathlib import Path
import json,bpy
P=Path(__file__).resolve().parents[1]
D=P/'local/full'
D.mkdir(parents=True,exist_ok=True)
take={}
for name,clips in {'bed_motion':{'rise':(1,20),'stretch':(21,20),'flop':(41,20)},'office_motion':{'type':(1,24),'rest':(25,20),'chat':(45,20),'sitdown':(65,14)},'food_motion':{'eat':(1,24),'coffee':(25,20),'bread':(45,20)},'play_motion':{'play':(14,28)}}.items():
    bpy.ops.wm.open_mainfile(filepath=str(P.parent/(name+'.blend')),load_ui=False,use_scripts=False)
    s=bpy.context.scene;O=bpy.data.objects
    print('SOURCE',name,s.camera.location[:],s.camera.data.ortho_scale,flush=True)
    for clip,(first,count) in clips.items():
        take[clip]=[]
        for j in range(first,first+count):
            s.frame_set(j)
            keys=['Panda','Head','Suit','Sleeve -1','Sleeve 1','Paw','Paw.001','Leg -1','Leg 1','Satchel','Bead','Bead.001','Noodles','Coffee']
            pose={k:[list(O[k].location),list(O[k].rotation_euler),list(O[k].scale)] for k in keys}
            pose['visible']={k:not next(o for o in O[k].children_recursive if o.type in ('MESH','CURVE')).hide_render for k in ['Satchel','Awake','Asleep','Dreaming','Smile','Morning stretch','Slurp','Noodles','Coffee']}
            if name=='food_motion':
                pose['props']={k:[not O[k].hide_render,[list(pt.co) for pt in O[k].data.splines[0].bezier_points]] for k in ['Loose noodles','Loose noodles.001','Paper straw','Chopsticks','Chopsticks.001']}
            pose['frame']=j
            take[clip].append(pose)
        print(clip,count,take[clip][0]['visible'],flush=True)
(D/'keys.json').write_text(json.dumps(take,separators=(',',':')))
print('Sampled',sum(map(len,take.values())))
