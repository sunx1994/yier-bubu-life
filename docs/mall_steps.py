"""Run in Blender 4.5 with -b --factory-startup --disable-autoexec -P docs/mall_steps.py.
Reads the finished ground floor. Only the educational copy under docs is saved.
"""
import bpy
from pathlib import Path

here = Path(__file__).resolve().parent
src = here.parent / 'art_src' / 'mall_level1.blend'
out = here / '松果商场建模拆解.blend'
bpy.ops.wm.open_mainfile(filepath=str(src), load_ui=False, use_scripts=False)
scene = bpy.context.scene
steps = ['01 建筑轮廓', '02 水磨石地砖', '03 三间店铺', '04 橱窗和招牌',
         '05 电梯和扶梯', '06 中庭喷泉', '07 服务台和绿植']

def stage(group):
    if group in ('Camera and softboxes', 'Limestone and bronze shell'):
        return 0
    if group == 'Terrazzo inlay':
        return 1
    if 'display' in group or 'glass' in group:
        return 2
    if 'window' in group or 'lightbox' in group:
        return 3
    if group in ('Sky lift', 'Twin escalators'):
        return 4
    if group == 'Atrium':
        return 5
    if group in ('Service island', 'Hall edge greenery'):
        return 6
    raise ValueError(group)

scene.timeline_markers.clear()
scene.render.fps = 12
scene.frame_start, scene.frame_end = 1, len(steps)*24
for i, title in enumerate(steps):
    scene.timeline_markers.new(title, frame=1+24*i)
actions = {}
for obj in scene.objects:
    index = stage(obj.users_collection[0].name)
    if not index:
        continue
    assert obj.animation_data is None
    if index not in actions:
        for frame, hidden in [(1, True), (1+index*24, False)]:
            obj.hide_viewport = obj.hide_render = hidden
            obj.keyframe_insert(data_path='hide_viewport', frame=frame)
            obj.keyframe_insert(data_path='hide_render', frame=frame)
        actions[index] = obj.animation_data.action
        actions[index].name = steps[index]
    else:
        data = obj.animation_data_create()
        data.action = actions[index]
        data.action_slot = actions[index].slots[0]
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type == 'VIEW_3D':
            v = area.spaces.active
            v.region_3d.view_perspective = 'CAMERA'
            v.region_3d.view_camera_zoom = 12
            v.shading.type = 'SOLID'
            v.shading.color_type = 'MATERIAL'
            v.shading.show_cavity = True
            v.overlay.show_overlays = False
scene.render.filepath = '//lesson/'
scene.frame_set(1)
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(out), compress=True, relative_remap=False)
