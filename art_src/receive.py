"""Blender 4.5 -b -t 3 -P art_src/receive.py. Never writes the base rig."""
import bpy
from pathlib import Path
base=Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(base/'bear.blend'))
s=bpy.context.scene
s.render.use_persistent_data=True
s.cycles.samples=8
s.render.threads_mode='FIXED'
s.render.threads=3
arms=[bpy.data.objects['Sleeve '+str(i)] for i in (-1,1)]
for ob in arms:
    ob.animation_data_clear()
frames=[('reach'+str(j), 'idle', j*.25) for j in range(1,5)]
frames+=[(p,p,.84) for p in ['idle','idle_blink','front','front_blink','back']]
frames+=[(key+str(i),key+str(i),.84) for key,n in [('walk',8),('down',4),('back',4)] for i in range(n)]
for name, ref, lift in frames:
    s.frame_set(s.timeline_markers[ref].frame)
    for a,i in zip(arms,(-1,1)):
        a.location=(i*(.421-.057*lift),-.16*lift,.941)
        a.rotation_euler=(-.116-1.665*lift,-i*.306*(1-lift),-i*(.20 if i<0 else .39)*lift)
        a.scale=(1,1,1+.47*lift)
    s.render.filepath=str(base.parent/'assets'/'staff'/('hold_'+name+'.png'))
    bpy.ops.render.render(write_still=True)
