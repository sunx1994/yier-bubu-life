from pathlib import Path
exec(Path(__file__).with_name('common.py').read_text())
s.camera=O['Camera']
s.render.filepath='//renders/preview.png'
s.render.use_persistent_data=False
s.render.resolution_percentage=100
s.cycles.samples=48
s.cycles.adaptive_threshold=.010
s.cycles.adaptive_min_samples=16
# Keep the static workspace self-contained with two packed review stills.
proofs=[]
for tag,label in [('front','01  正面'),('left45','02  左前 45°')]:
    im=bpy.data.images.load(str(DIR/'renders'/('09_detail_'+tag+'.png')))
    im.name=label+'  |  Cycles 预览'
    im.use_fake_user=True
    im.pack()
    im.filepath='//renders/09_detail_'+tag+'.png'
    proofs.append(im)
notes=bpy.data.texts.new('小熊  /  静态验收说明')
notes.write("""小熊  /  静态美术验收    1024 × 1024    Cycles

默认使用正面 Camera。在场景属性的相机栏改选 Camera • L45，可切换到小熊左前 45°。
按 F12 查看渲染。Rendering 工作区的图像编辑器中也可选择内置的两张 24 采样预览。
实体视图仅用于编辑形体。为方便选取，短绒曲线在视口中默认隐藏，正式渲染会显示。
如需编辑毛发，在大纲视图的 Pile 集合里打开相应曲线的眼睛图标。
腮红由 Peach & cream 和 Nap • cream + peach 两个材质中的 Peach • gradient 一起控制。
绒毛是对象局部坐标下的原生曲线。修改头部顶点后需同步调整毛根。

副本只保留背包站姿。表情、动作和道具原件仍在原始 bear.blend 中。
游戏路径未接入。请勿用原 bear.py 直接覆盖此文件。
""")
for screen in bpy.data.screens:
    for area in screen.areas:
        sp=area.spaces.active
        if area.type=='VIEW_3D':
            sp.overlay.show_overlays=False
            sp.shading.type='SOLID';sp.shading.color_type='MATERIAL'
            sp.shading.show_cavity=False
            sp.shading.light='STUDIO'
            sp.camera=s.camera
            sp.region_3d.view_perspective='CAMERA'
            sp.region_3d.view_camera_zoom=6
        if area.type=='IMAGE_EDITOR' and screen.name.startswith('Rendering'):
            sp.image=proofs[0];sp.use_image_pin=True
        if area.type=='TEXT_EDITOR' and screen.name.startswith('Scripting'):sp.text=notes
for ob in s.objects:
    if ob.type=='CURVES':ob.hide_set(True)
    if ob.type in ('LIGHT','CAMERA') or ob.name=='Warm grey • contact':ob.hide_select=True
bpy.context.view_layer.objects.active=O['Creamy cheeks']
bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(DIR/'bear_plush_static.blend'),compress=True,relative_remap=False)
