extends Node3D
## Independent visual proof. No game scripts, autoloads, save or imported scene edits.
const Bear = preload("res://scripts/bear3d_core/bear.gd")
const BACKDROP := preload("res://scripts/bear3d_core/backdrop.gdshader")
var yier: Bear
var bubu: Bear
var camera: Camera3D
var ground: ShaderMaterial
var hello := false
var shot := 0

func _ready() -> void:
	get_viewport().msaa_3d = Viewport.MSAA_4X
	yier = Bear.new("yier")
	bubu = Bear.new("bubu")
	add_child(yier)
	add_child(bubu)

	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("f1e4d6")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fffbff")
	env.ambient_light_energy = 0.402
	environment.environment = env
	add_child(environment)
	_softbox(Vector3(-3.6, 5.2, 4.9), "fff9f2", 0.402)
	_softbox(Vector3(4.0, 2.0, 3.0), "e2efff", 0.235)
	_softbox(Vector3(1.5, 3.6, -5.0), "fff6e8", 0.295)

	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(180, 180)
	ground = ShaderMaterial.new()
	ground.shader = BACKDROP
	yier.visibility_changed.connect(_sync_shadows)
	bubu.visibility_changed.connect(_sync_shadows)
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	floor_node.material_override = ground
	add_child(floor_node)

	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.current = true
	camera.far = 140
	add_child(camera)
	frame_pair(0)

func _softbox(direction: Vector3, tint: String, energy: float) -> void:
	var lamp := DirectionalLight3D.new()
	lamp.light_color = Color(tint)
	lamp.light_energy = energy
	add_child(lamp)
	lamp.look_at_from_position(direction, Vector3.ZERO)

func frame_pair(index: int) -> void:
	shot = index
	var view := [10.0, 0.0, 45.0, 180.0, 90.0]
	var angle := deg_to_rad(view[index])
	for actor in [yier, bubu]:
		var side := 1.0 if actor == yier else -1.0
		actor.position.x = -side * 1.265
		actor.rotation.y = angle * (side if index == 0 else 1.0)
	_sync_shadows()
	frame_at(Vector3(0, 1.425, 0), 3.72)

func _sync_shadows() -> void:
	for actor: Bear in [yier, bubu]:
		var center := Vector2(actor.position.x, actor.position.z) if actor.visible else Vector2(250, 250)
		ground.set_shader_parameter("left_center" if actor == yier else "right_center", center)

func frame_at(target: Vector3, height: float) -> void:
	camera.size = height
	camera.look_at_from_position(target + Vector3(0, 1.405, 10), target)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1: yier.set_outfit(not yier.parts.Top.visible)
		KEY_2: bubu.set_outfit(not bubu.parts.Top.visible)
		KEY_B:
			var enable := not yier.detailed
			yier.set_detail(enable)
			bubu.set_detail(enable)
		KEY_T:
			hello = not hello
			yier.set_hello(hello)
			bubu.set_hello(hello)
		KEY_SPACE: frame_pair((shot+1)%5)
		KEY_ESCAPE: get_tree().quit()
