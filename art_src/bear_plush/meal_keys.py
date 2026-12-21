"""Read Grok's 24 animated food poses without modifying the original kitchen scenes."""
import bpy,json
from pathlib import Path
P=Path(__file__).resolve().parent
O=bpy.data.objects
s=bpy.context.scene
assert bpy.data.filepath.endswith('/food_motion.blend')
channels=[]
for n in range(24):
    s.frame_set(n+1)
    row={}
    for name in ['Head','Suit','Sleeve -1','Sleeve 1','Paw','Paw.001','Noodles']:
        ob=O[name]
        row[name]=[list(v) for v in (ob.location,ob.rotation_euler,ob.scale)]
    for name in ['Chopsticks','Chopsticks.001','Loose noodles','Loose noodles.001']:
        ob=O[name]
        row[name]=[not ob.hide_render,[list(pt.co) for pt in ob.data.splines[0].bezier_points]]
    channels.append(row)
(P/'meal.json').write_text(json.dumps(channels,separators=(',',':')))
print('Grok meal beats:',len(channels))
