import bpy
d=bpy.data.hair_curves.new('test')
print(dir(d))
d.add_curves([3]*15)
print('type',dir(d.curves[0]),'attrs',[(a.name,a.data_type,a.domain) for a in d.attributes])
print(dir(bpy.context.scene.cycles))
print(dir(bpy.context.scene.render))
print(bpy.context.scene.render.hair_type)
