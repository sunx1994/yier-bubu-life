"""Six seated cinema companions. Blender -b --factory-startup -t 3 -P art_src/cinema_people.py

The camera and 240 px frame match hq_people. The seat centre at floor
level projects to (120, 210), the .875 foot anchor used for the office.
"""
from math import pi, radians
from pathlib import Path
import sys

import bpy

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root/'art_src'))
import hq_people as people

out = root/'assets'/'shops'
out.mkdir(exist_ok=True, parents=True)
scene = people.s
scene.cycles.samples = 8
for index in range(6):
    people.build(index, False)
    seated = bpy.data.objects.new('Facing screen', None)
    people.r.group.objects.link(seated)
    for obj in people.r.group.objects:
        if obj is seated or obj.parent is not None:
            continue
        obj.parent = seated
        if obj.name.startswith('Nod'):
            obj.rotation_euler.x = radians(-10)
            obj.rotation_euler.z = radians(people.cast[index][-1] * .45)
    seated.rotation_euler.z = pi
    # The cinema cushion sits 18 cm higher than the office chairs.
    seated.location.z = .18
    scene.render.filepath = str(out / ('back%d.png' % index))
    bpy.ops.render.render(write_still=True)
