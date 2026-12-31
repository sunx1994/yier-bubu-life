extends Node
## Independent live sessions. Detach the inactive branch completely, including its
## cameras, CanvasLayers, audio, timers and input. Never translate a save on switch.
const Choice = preload("res://scripts/launcher/chooser.gd")
const ROUTES := ["res://main.tscn", "res://bear3d_phase11.tscn", "res://morning.tscn"]
const TITLES := ["经典 2D", "独立 3D", "早安，布布 · 双熊 2D"]

@onready var host := $Session
@onready var chooser := $Overlay/Chooser
var sessions: Array[Node] = [null, null, null]
var active := Choice.MENU
var cameras: Array[Camera3D] = [null, null, null]
var changing := false
var morning: Node:
	get: return sessions[Choice.DUO] if active == Choice.DUO else null

func _ready() -> void:
	set_process(false)
	chooser.selected.connect(_request)
	_show_mode()

func _show_mode() -> void:
	get_window().title = "熊熊的模拟人生" if active == Choice.MENU else "熊熊的模拟人生 · " + TITLES[active] + "     F1 选择页    F4 切换版本"
	chooser.refresh(active, sessions.map(func(game): return game != null))

func _request(mode: int) -> void:
	if changing or active == mode or mode < Choice.MENU or mode >= ROUTES.size(): return
	changing = true
	_switch.call_deferred(mode)

func _switch(mode: int) -> void:
	if mode != Choice.MENU and not sessions[mode]:
		var scene: PackedScene
		var path: String = ROUTES[mode]
		if mode == Choice.DUO:
			chooser.loading_morning = true
			chooser.queue_redraw()
			var previous := host.process_mode
			host.process_mode = Node.PROCESS_MODE_DISABLED
			if ResourceLoader.load_threaded_request(path) == OK:
				while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
					await get_tree().process_frame
				if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
					scene = ResourceLoader.load_threaded_get(path) as PackedScene
			host.process_mode = previous
			chooser.loading_morning = false
		else:
			scene = load(path) as PackedScene
		if not scene or not scene.can_instantiate():
			chooser.failed(TITLES[mode])
			changing = false
			return
		sessions[mode] = scene.instantiate()
	if active != Choice.MENU:
		# The main 2D session may itself be mid-ride or on the 3D river walk.
		cameras[active] = get_viewport().get_camera_3d()
		if active == Choice.LAB:
			var release := InputEventMouseButton.new()
			release.button_index = MOUSE_BUTTON_RIGHT
			sessions[active]._input(release)
		host.remove_child(sessions[active])
	active = mode
	if mode != Choice.MENU:
		var held := _moving()
		host.process_mode = Node.PROCESS_MODE_DISABLED if held else Node.PROCESS_MODE_INHERIT
		set_process(held)
		host.add_child(sessions[mode])
		if is_instance_valid(cameras[mode]) and cameras[mode].is_inside_tree():
			cameras[mode].make_current()
	_show_mode()
	changing = false

func _process(_delta: float) -> void:
	if not _moving():
		host.process_mode = Node.PROCESS_MODE_INHERIT
		set_process(false)

func _moving() -> bool:
	for key in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_SPACE]:
		if Input.is_key_pressed(key): return true
	return false

func _exit_tree() -> void:
	for game in sessions:
		if is_instance_valid(game) and not game.get_parent(): game.free()
