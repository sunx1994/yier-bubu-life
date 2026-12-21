import bpy,collections,math
s=bpy.context.scene
print(bpy.data.filepath, len(bpy.data.scenes),len(bpy.data.objects),collections.Counter(o.type for o in s.objects),len(bpy.data.actions),len(bpy.data.libraries),len(bpy.data.particles))
print(s.camera,s.camera.data.type,s.camera.data.ortho_scale,s.render.engine, s.render.resolution_x, s.render.film_transparent, s.render.filepath, s.frame_current, s.frame_end,s.render.fps)
print(sorted((m.frame,m.name) for m in s.timeline_markers))
for o in s.objects:
 if o.type in ['LIGHT','CAMERA'] or o.name.startswith(('Fleece','Creamy','Head','Panda','Chocolate','Paw','Bead','Smile','Sleeve ','Satchel','Leg ','Cotton top')):
  print(o.name,o.parent and o.parent.name,o.type, tuple(round(q,4) for q in o.location),tuple(round(q,4) for q in o.rotation_euler), o.hide_render, (len(o.data.vertices),len(o.data.polygons),o.data.has_custom_normals, o.active_material.name) if o.type=='MESH' else (o.data.type,o.data.energy,o.data.size) if o.type=='LIGHT' else '')
for m in bpy.data.materials:print(m.name,m.users, len(m.node_tree.nodes) if m.use_nodes else '-')
print('viewport',[(a.spaces.active.shading.type,a.spaces.active.shading.color_type,a.spaces.active.shading.show_cavity) for a in bpy.context.screen.areas if a.type=='VIEW_3D'])
print('world',s.world.name,'render',s.view_settings.view_transform,s.view_settings.look, s.cycles.samples,s.cycles.device)
