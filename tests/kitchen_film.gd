extends SceneTree
## Graphical recording of walking, carrying and putting the eggs down.
## godot --path . --script tests/kitchen_film.gd

var game
var kitchen
var frame := 0
var dir := "res://docs/kitchen_frames"

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	game = load("res://main.tscn").instantiate()
	game.testing = true
	root.add_child(game)
	game.set_process(false)
	for i in 2:
		await process_frame
	game.life.place = "home"
	# Standalone legacy 3D prototype. Normal play uses the connected home.
	kitchen = load("res://scripts/kitchen_room.gd").new()
	game.add_child(kitchen)
	game.draw.connect(func(): kitchen.paint(game))
	if not kitchen.open_scene():
		quit(1)
		return
	await process_frame
	print("opened ", kitchen.ready_scene, " body ", kitchen.body.global_position)
	# Push into the counter. The bear should stop instead of passing through.
	await steer(Vector2(0, 1), 2.2)
	print("after counter push ", kitchen.body.global_position, " held ", kitchen.session.held)
	await steer_to(kitchen.session.stand["fridge"], 3.4)
	print("at fridge ", kitchen.body.global_position, " near ", kitchen.session.nearest(), " prompt ", kitchen.session.prompt())
	kitchen.press_e()
	await still(0.6)
	print("door ", kitchen.session.door_open)
	kitchen.press_e()
	await still(0.9)
	print("inspect ", kitchen.session.inspecting)
	var egg: Node3D = kitchen.items["egg"]
	var screen: Vector2 = kitchen.cam.unproject_position(kitchen._center(egg))
	kitchen.pick(screen)
	await still(0.7)
	print("held ", kitchen.session.held, " screen ", screen)
	await steer_to(kitchen.session.stand["prep"], 3.6)
	print("at prep ", kitchen.body.global_position, " near ", kitchen.session.nearest())
	kitchen.press_e()
	await still(0.8)
	print("down ", kitchen.session.held, " where ", kitchen.session.where["egg"])
	await steer(Vector2(0.4, -1.0), 1.3)
	await steer_to(kitchen.session.stand["prep"], 1.6)
	kitchen.press_e()
	await still(0.6)
	print("picked again ", kitchen.session.held)
	print("frames ", frame)
	quit()

func steer_to(target: Vector2, seconds: float) -> void:
	var steps := int(seconds * 24.0)
	for i in steps:
		var pos := Vector2(kitchen.body.global_position.x, kitchen.body.global_position.z)
		var delta: Vector2 = target - pos
		var wish := Vector2.ZERO if delta.length() < 0.08 else delta.normalized()
		await step(wish)

func steer(wish: Vector2, seconds: float) -> void:
	var steps := int(seconds * 24.0)
	for i in steps:
		await step(wish)

func still(seconds: float) -> void:
	var steps := int(seconds * 24.0)
	for i in steps:
		await step(Vector2.ZERO)

func step(wish: Vector2) -> void:
	kitchen.scripted_on = true
	kitchen.scripted = wish
	kitchen.tick(1.0 / 24.0)
	game.queue_redraw()
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image != null:
		image.save_png("%s/frame_%04d.png" % [dir, frame])
	frame += 1
