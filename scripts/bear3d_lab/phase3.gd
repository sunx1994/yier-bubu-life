extends Node3D
## Independent phase 03 route skeleton. It keeps the 2D game untouched.

const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const World = preload("res://scripts/bear3d_lab/city_world.gd")
const Camera = preload("res://scripts/bear3d_lab/walk_camera.gd")
const Controller = preload("res://scripts/bear3d_lab/walk_controller.gd")
const Hud = preload("res://scripts/bear3d_lab/phase3_hud.gd")
const Lighting = preload("res://scripts/bear3d_lab/lighting.gd")

const HOME_YIER := Vector3(-0.9, 0.0, 11.5)
const HOME_BUBU := Vector3(0.9, 0.0, 11.5)
const START_PITCH := 0.39
const START_DISTANCE := 10.2

var yier: Actor
var bubu: Actor
var world: World
var camera: Camera
var controller: Controller
var hud: Hud
var lighting: Lighting
var route_index := 1
var route_message := "从家出发，前往松果咖啡"
var ui_hidden := false

func _ready() -> void:
	world = World.new()
	world.name = "CityWorld"
	add_child(world)
	world.build()
	lighting = Lighting.new()
	add_child(lighting)
	lighting.build(self)
	lighting.apply("day")
	yier = Actor.new("yier")
	bubu = Actor.new("bubu")
	add_child(yier)
	add_child(bubu)
	yier.set_outfit(true)
	bubu.set_outfit(true)
	bubu.set_stars(true)
	yier.apply_light_response(0.0, 0.0, 0.74, 0.82)
	bubu.apply_light_response(0.0, 0.0, 0.74, 0.82)
	camera = Camera.new()
	camera.name = "CityCameraRig"
	add_child(camera)
	camera.build(world)
	controller = Controller.new()
	controller.name = "PairController"
	add_child(controller)
	controller.setup(yier, bubu, camera, world)
	controller.follow_distance = 1.35
	controller.follow_side = 1.65
	reset_route()
	hud = _create_hud()
	add_child(hud)
	hud.build(self)

func _create_hud() -> Hud:
	return Hud.new()

func _process(delta: float) -> void:
	if controller == null or camera == null or world == null:
		return
	controller.handle_input(delta)
	camera.step(delta)
	world.set_actor_shadows(
		Vector2(yier.global_position.x, yier.global_position.z),
		Vector2(bubu.global_position.x, bubu.global_position.z)
	)
	if hud and not ui_hidden:
		hud.refresh(self)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_TAB:
				controller.switch_lead()
				camera.set_target(controller.lead())
				camera.set_partner(controller.partner())
			KEY_E:
				try_arrive()
			KEY_R:
				reset_route()
			KEY_H:
				ui_hidden = not ui_hidden
				if hud:
					hud.set_hidden(ui_hidden)
			KEY_F8:
				screenshot()
			KEY_ESCAPE:
				get_tree().quit()
		if hud and not ui_hidden:
			hud.refresh(self)
	else:
		camera.handle_input(event)

func route_target() -> String:
	if route_index >= world.route_order.size():
		return ""
	return world.route_order[route_index]

func _arrival_position() -> Vector3:
	return controller.lead().global_position

func try_arrive() -> bool:
	if route_target().is_empty():
		return false
	var current := world.nearest_location(_arrival_position(), 2.35)
	if current == "":
		route_message = "还没有到达地点标记"
		return false
	if current != route_target():
		route_message = "当前位置是 %s，目标是 %s" % [world.get_location(current).get("title", current), world.get_location(route_target()).get("title", route_target())]
		return false
	route_index += 1
	if route_index >= world.route_order.size():
		route_index = world.route_order.size()
		route_message = "已到达公司入口，第一条路线完成"
	else:
		route_message = "已到达 %s，继续前往 %s" % [world.get_location(current).get("title", current), world.get_location(route_target()).get("title", route_target())]
	return true

func reset_route() -> void:
	route_index = 1
	route_message = "从家出发，前往松果咖啡"
	controller.lead_id = "yier"
	controller.state = "idle"
	controller.locomotion_amount = 0.0
	controller.locomotion_phase = 0.0
	yier.global_position = HOME_YIER
	bubu.global_position = HOME_BUBU
	yier.rotation = Vector3.ZERO
	bubu.rotation = Vector3.ZERO
	yier.set_pose("rest")
	bubu.set_pose("rest")
	camera.dragging = false
	camera.yaw = 0.0
	camera.pitch = START_PITCH
	camera.distance = START_DISTANCE
	camera.target_distance = START_DISTANCE
	camera.set_target(yier)
	camera.set_partner(bubu)
	camera.refresh()
	if hud:
		hud.refresh(self)

func screenshot(path: String = "") -> String:
	var img := get_viewport().get_texture().get_image()
	if img == null:
		return ""
	if path == "":
		var folder := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/phase3/manual")
		DirAccess.make_dir_recursive_absolute(folder)
		var stamp := Time.get_datetime_string_from_system().replace(":", "-")
		path = folder.path_join("shot_%s_%d.png" % [stamp, Time.get_ticks_usec()])
	if img.save_png(path) != OK:
		return ""
	return path
