extends RefCounted
var eyes: MeshInstance3D
var lids: MeshInstance3D
var beads := -1
var invisible := StandardMaterial3D.new()
var open_eyes:Material

func _init(actor) -> void:
	# Only the eye surface is posed. Keep the shared character and wardrobe untouched.
	eyes = actor.bear.parts.Body
	for i in eyes.mesh.get_surface_count():
		if eyes.mesh.surface_get_material(i).resource_name=="Beads": beads = i
	if beads<0: return
	open_eyes = eyes.get_surface_override_material(beads)
	invisible.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	invisible.albedo_color = Color.TRANSPARENT
	var data := eyes.mesh.surface_get_arrays(beads)
	var points:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	for i in points.size():
		var p := points[i]
		p.y = 1.78+(p.y-1.788)*.138+.029*pow((absf(p.x)-.54)/.11,2.)
		p.z += .008
		points[i] = p
	data[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	lids = MeshInstance3D.new()
	lids.mesh = mesh
	lids.material_override = open_eyes
	lids.skin = eyes.skin
	lids.skeleton = eyes.skeleton
	lids.transform = eyes.transform
	lids.visible = false
	eyes.get_parent().add_child(lids)

func close(shut:bool) -> void:
	if not lids or lids.visible==shut: return
	lids.visible = shut
	eyes.set_surface_override_material(beads,invisible if shut else open_eyes)
