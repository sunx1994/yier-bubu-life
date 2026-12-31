extends SubViewport
## Transparent sprite of the same rig. Only redraw it when its pose changes.
var pet := preload("res://scripts/morning/pets/pet.gd").new()
var due := 0.

func build(kind:String) -> void:
	own_world_3d = true
	size = Vector2i(160,160)
	transparent_bg = true
	render_target_update_mode = SubViewport.UPDATE_ONCE
	var camera := Camera3D.new()
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 1.66
	camera.look_at_from_position(Vector3(0,3.5,4.5),Vector3(0,.46,0))
	camera.make_current()
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff5ea")
	env.ambient_light_energy = .46
	camera.environment = env
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.light_energy = .52
	sun.look_at_from_position(Vector3(-3,6,4),Vector3.ZERO)
	add_child(pet)
	pet.build(kind)

func update_pose(w) -> void:
	if w.age<due: return
	due = w.age+(.045 if w.action=="walk" else .08)
	pet.rotation.y = w.yaw
	pet.pose(w.action,w.age,w.t)
	render_target_update_mode = SubViewport.UPDATE_ONCE
