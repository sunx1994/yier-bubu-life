extends Node3D
## Independent phase 02.b sandbox for the first couple interactions.

const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const World = preload("res://scripts/bear3d_lab/walk_world.gd")
const Camera = preload("res://scripts/bear3d_lab/walk_camera.gd")
const Controller = preload("res://scripts/bear3d_lab/walk_controller.gd")
const Couple = preload("res://scripts/bear3d_lab/couple_controller.gd")
const Hud = preload("res://scripts/bear3d_lab/phase2b_hud.gd")
const Lighting = preload("res://scripts/bear3d_lab/lighting.gd")

const HOME_YIER := Vector3(-1.18, 0.0, 0.0)
const HOME_BUBU := Vector3(1.18, 0.0, 0.0)

var yier: Actor
var bubu: Actor
var world: World
var camera: Camera
var controller: Controller
var interaction: Couple
var hud: Hud
var lighting: Lighting
var ui_hidden := false

func _ready() -> void:
	world = World.new()
	world.name = "WalkWorld"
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
	yier.global_position = HOME_YIER
	bubu.global_position = HOME_BUBU
	yier.set_outfit(true)
	bubu.set_outfit(true)
	bubu.set_stars(true)
	camera = Camera.new()
	camera.name = "WalkCameraRig"
	add_child(camera)
	camera.build(world)
	controller = Controller.new()
	controller.name = "PairController"
	add_child(controller)
	controller.setup(yier, bubu, camera, world)
	interaction = Couple.new()
	interaction.name = "CoupleInteraction"
	add_child(interaction)
	interaction.setup(yier, bubu, controller, camera)
	camera.set_target(yier)
	camera.set_partner(bubu)
	hud = Hud.new()
	add_child(hud)
	hud.build(self)

func _process(delta: float) -> void:
	if interaction == null or controller == null:
		return
	if interaction.mode != "hug":
		controller.handle_input(delta)
	interaction.refresh()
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
				if interaction.mode == "free":
					camera.set_target(controller.lead())
					camera.set_partner(controller.partner())
				interaction.refresh()
			KEY_F8, KEY_S:
				screenshot()
			KEY_G:
				interaction.toggle_handhold()
			KEY_E:
				interaction.toggle_hug()
			KEY_R:
				reset_pair()
			KEY_H:
				ui_hidden = not ui_hidden
				if hud:
					hud.set_hidden(ui_hidden)
			KEY_ESCAPE:
				get_tree().quit()
		if hud and not ui_hidden:
			hud.refresh(self)
	else:
		camera.handle_input(event)

func reset_pair() -> void:
	controller.lead_id = "yier"
	controller.state = "idle"
	controller.locomotion_amount = 0.0
	controller.locomotion_phase = 0.0
	interaction.release()
	yier.global_position = HOME_YIER
	bubu.global_position = HOME_BUBU
	yier.rotation = Vector3.ZERO
	bubu.rotation = Vector3.ZERO
	yier.set_pose("rest")
	bubu.set_pose("rest")
	camera.yaw = 0.42
	camera.pitch = 0.22
	camera.distance = 8.6
	camera.target_distance = 8.6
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
		var folder := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/phase2b/manual")
		DirAccess.make_dir_recursive_absolute(folder)
		var stamp := Time.get_datetime_string_from_system().replace(":", "-")
		path = folder.path_join("shot_%s_%d.png" % [stamp, Time.get_ticks_usec()])
	if img.save_png(path) != OK:
		return ""
	return path
