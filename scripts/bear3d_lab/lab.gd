extends Node3D
## Park observation room. Independent of the original game loop and core studio.
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const Park = preload("res://scripts/bear3d_lab/park.gd")
const CameraRig = preload("res://scripts/bear3d_lab/camera_rig.gd")
const Lighting = preload("res://scripts/bear3d_lab/lighting.gd")
const Hud = preload("res://scripts/bear3d_lab/hud.gd")

var yier: Actor
var bubu: Actor
var park: Park
var rig: CameraRig
var lights: Lighting
var hud: Hud
var mode := "pair"
var focus_id := "yier"
var quality := "B"
var nap_size := 2048
var ui_hidden := false
var suit_kind := "pajamas"
var screenshot_note := ""
var _shot_serial := 0
var _fps_clock := 0.0
var _fps_frames := 0
var _shown_fps := 60.0

func _ready() -> void:
	get_viewport().msaa_3d = Viewport.MSAA_4X
	yier = Actor.new("yier")
	bubu = Actor.new("bubu")
	add_child(yier)
	add_child(bubu)
	# Keep the large heads from visually touching in the default standing shot.
	# The bench has its own narrower, tested seated anchors below.
	yier.home = Vector3(-1.16, 0, 0)
	bubu.home = Vector3(1.16, 0, 0)
	yier.go_home()
	bubu.go_home()
	park = Park.new()
	add_child(park)
	park.build()
	lights = Lighting.new()
	add_child(lights)
	lights.build(self)
	rig = CameraRig.new()
	add_child(rig)
	rig.build()
	hud = Hud.new()
	add_child(hud)
	hud.build(self)
	set_mode("pair")
	set_quality("B")
	set_light("day")
	set_camera("follow")
	_sync_shadows()

func focused() -> Actor:
	return yier if focus_id == "yier" else bubu

func other_actor() -> Actor:
	return bubu if focus_id == "yier" else yier

func sitting() -> bool:
	return yier.pose_name == "sit" or bubu.pose_name == "sit"

func camera_profile() -> String:
	if sitting():
		return "sit"
	return "pair" if mode == "pair" else "single"

func facing_yaw() -> float:
	return park.sit_yaw if sitting() else 0.0

func set_mode(next: String) -> void:
	var keep_sit := sitting()
	mode = next
	match next:
		"yier":
			yier.visible = true
			bubu.visible = false
			focus_id = "yier"
			yier.home = Vector3.ZERO
			bubu.home = Vector3(1.16, 0, 0)
			if keep_sit:
				bubu.set_pose("rest")
				bubu.go_home()
				yier.set_pose("sit")
				yier.seat_to(park.sit_left, park.sit_yaw)
			else:
				yier.go_home()
			rig.pivot.x = yier.global_position.x
			rig.pivot.z = yier.global_position.z
		"bubu":
			yier.visible = false
			bubu.visible = true
			focus_id = "bubu"
			bubu.home = Vector3.ZERO
			yier.home = Vector3(-1.16, 0, 0)
			if keep_sit:
				yier.set_pose("rest")
				yier.go_home()
				bubu.set_pose("sit")
				bubu.seat_to(park.sit_left, park.sit_yaw)
			else:
				bubu.go_home()
			rig.pivot.x = bubu.global_position.x
			rig.pivot.z = bubu.global_position.z
		"pair":
			yier.visible = true
			bubu.visible = true
			yier.home = Vector3(-1.16, 0, 0)
			bubu.home = Vector3(1.16, 0, 0)
			if keep_sit:
				_sit_current()
			else:
				yier.go_home()
				bubu.go_home()
			rig.pivot.x = 0.0
			rig.pivot.z = 0.0
	_sync_shadows()
	set_camera(rig.current if rig.current != "free" else "follow")
	if hud:
		hud.refresh()

func set_focus(id: String) -> void:
	if mode != "pair" and mode != id:
		set_mode(id)
		return
	focus_id = id
	if hud:
		hud.refresh()

func set_quality(level: String) -> void:
	quality = level
	yier.set_quality(level)
	bubu.set_quality(level)
	_apply_light_response()
	if hud:
		hud.refresh()

func set_nap_size(size: int) -> void:
	nap_size = size
	yier.set_nap_size(size)
	bubu.set_nap_size(size)
	_apply_light_response()
	if hud:
		hud.refresh()

func set_light(kind: String) -> void:
	if kind == "studio" and sitting():
		set_pose("rest")
	lights.apply(kind)
	park.set_studio(kind == "studio")
	_apply_light_response()
	_sync_shadows()
	if hud:
		hud.refresh()

func _apply_light_response() -> void:
	var fill := 0.0
	var wrap := 0.0
	var keep := 0.92
	var compress := 0.0
	match lights.current:
		"day":
			wrap = 0.0
			keep = 0.74
			compress = 0.82
		"dusk":
			fill = 0.02
			wrap = 0.08
			keep = 0.84
			compress = 0.22
		"night":
			fill = 0.045
			wrap = 0.06
			keep = 0.90
		"studio":
			keep = 0.92
	yier.apply_light_response(fill, wrap, keep, compress)
	bubu.apply_light_response(fill * 1.15 if fill > 0.0 else 0.0, wrap, keep, compress)

func set_camera(name: String) -> void:
	if name == "free":
		rig.current = "free"
		rig.auto = false
		if hud:
			hud.refresh()
		return
	if sitting():
		var mid: Vector3 = (park.sit_left + park.sit_right) * 0.5
		if mode != "pair":
			mid = focused().global_position
		rig.pivot = Vector3(mid.x, 1.08, mid.z)
	elif mode != "pair" and name == "close":
		var actor: Actor = focused()
		rig.pivot = actor.global_position + Vector3(0, 1.48, 0)
	elif mode != "pair":
		rig.pivot = focused().global_position + Vector3(0, 1.38, 0)
	else:
		rig.pivot = Vector3(0, 1.38, 0)
	rig.apply_preset(name, facing_yaw(), camera_profile())
	if hud:
		hud.refresh()

func next_camera() -> void:
	var idx := CameraRig.ORDER.find(rig.current)
	if idx < 0:
		set_camera("front")
	else:
		set_camera(CameraRig.ORDER[(idx + 1) % CameraRig.ORDER.size()])

func set_pose(pose: String) -> void:
	if pose == "sit":
		if lights.current == "studio":
			set_light("day")
		_sit_current()
		var mid: Vector3 = (park.sit_left + park.sit_right) * 0.5
		if mode != "pair":
			mid = focused().global_position
		rig.pivot = Vector3(mid.x, 1.08, mid.z)
		set_camera(rig.current if rig.current != "free" else "follow")
	else:
		if mode == "pair":
			yier.set_pose(pose)
			bubu.set_pose(pose)
			yier.go_home()
			bubu.go_home()
		else:
			focused().set_pose(pose)
			focused().go_home()
			other_actor().set_pose("rest")
			other_actor().go_home()
		if pose == "rest":
			var cam := "follow" if rig.current == "free" else rig.current
			_restore_pivot()
			set_camera(cam)
		else:
			_restore_pivot()
			if rig.current != "free":
				set_camera(rig.current)
	_sync_shadows()
	if hud:
		hud.refresh()

func _restore_pivot() -> void:
	if mode == "pair":
		rig.pivot.x = 0.0
		rig.pivot.z = 0.0
	else:
		rig.pivot.x = focused().global_position.x
		rig.pivot.z = focused().global_position.z
	rig.refresh()

func _sit_current() -> void:
	if mode == "pair":
		yier.set_pose("sit")
		bubu.set_pose("sit")
		yier.seat_to(park.sit_left, park.sit_yaw)
		bubu.seat_to(park.sit_right, park.sit_yaw)
	else:
		focused().set_pose("sit")
		focused().seat_to(park.sit_left, park.sit_yaw)
		other_actor().set_pose("rest")
		other_actor().go_home()

func set_suit(kind: String) -> void:
	suit_kind = kind
	match kind:
		"base":
			focused().set_outfit(false)
			if focused() == bubu:
				bubu.set_stars(false)
			elif mode == "pair":
				pass
			bubu.set_stars(false)
		"pajamas":
			focused().set_outfit(true)
			bubu.set_stars(false)
		"couple":
			yier.set_outfit(true)
			bubu.set_outfit(true)
			bubu.set_stars(true)
	if hud:
		hud.refresh()

func toggle_slot(slot: String) -> void:
	var actor: Actor = focused()
	actor.set_slot(slot, not actor.slot_on(slot))
	suit_kind = "custom"
	if hud:
		hud.refresh()

func set_stars(enabled: bool) -> void:
	bubu.set_stars(enabled)
	suit_kind = "custom"
	if hud:
		hud.refresh()

func current_suit_label() -> String:
	if suit_kind == "couple" or (yier.slot_on("Top") and bubu.slot_on("Top") and bubu.stars_on):
		return "情侣睡衣"
	var actor: Actor = focused()
	var dressed := actor.slot_on("Top") and actor.slot_on("Pants") and actor.slot_on("Shoes")
	if dressed and not bubu.stars_on:
		return "整套睡衣"
	if not actor.slot_on("Top") and not actor.slot_on("Pants") and not actor.slot_on("Shoes") and not actor.slot_on("Pack"):
		return "基础玩偶"
	return ""

func set_auto_rotate(enabled: bool) -> void:
	rig.auto = enabled
	if enabled:
		rig.current = "free"
	if hud:
		hud.refresh()

func screenshot(path: String = "") -> String:
	var img := get_viewport().get_texture().get_image()
	if img == null:
		screenshot_note = "截图失败：无法读取画面"
		if hud:
			hud.refresh()
		return ""
	if path == "":
		var stamp := Time.get_datetime_string_from_system().replace(":", "-")
		var folder := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/manual")
		DirAccess.make_dir_recursive_absolute(folder)
		_shot_serial += 1
		path = folder.path_join("shot_%s_%d.png" % [stamp, Time.get_ticks_usec() + _shot_serial])
	var err := img.save_png(path)
	if err != OK:
		screenshot_note = "截图失败：%s" % error_string(err)
		path = ""
	else:
		screenshot_note = "已保存 %s" % path.get_file()
	if hud:
		hud.refresh()
	return path

func apply_mix_demo() -> void:
	set_mode("pair")
	suit_kind = "custom"
	yier.set_outfit(true)
	yier.set_slot("Top", false)
	yier.set_slot("Pack", true)
	bubu.set_outfit(true)
	bubu.set_slot("Pack", false)
	bubu.set_stars(true)
	if hud:
		hud.refresh()

func frame_orbit(t: float) -> void:
	rig.orbit_to(t)

func _sync_shadows() -> void:
	var left := Vector2(yier.global_position.x, yier.global_position.z) if yier.visible else Vector2(80, 80)
	var right := Vector2(bubu.global_position.x, bubu.global_position.z) if bubu.visible else Vector2(90, 90)
	park.sync_shadows(left, right)

func _process(delta: float) -> void:
	_fps_clock += delta
	_fps_frames += 1
	if _fps_clock >= 0.25:
		_shown_fps = _fps_frames / _fps_clock
		_fps_clock = 0.0
		_fps_frames = 0
	if hud and not ui_hidden:
		hud.tick(_shown_fps, delta * 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	if sitting() or rig.current == "free":
		return
	if mode != "pair":
		var actor: Actor = focused()
		rig.pivot.x = actor.global_position.x
		rig.pivot.z = actor.global_position.z

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: set_mode("yier")
			KEY_2: set_mode("bubu")
			KEY_3: set_mode("pair")
			KEY_Q:
				var q: String = {"A": "B", "B": "C", "C": "A"}[quality]
				set_quality(q)
			KEY_L: set_light(lights.next())
			KEY_T: set_pose("hello" if focused().pose_name != "hello" else "rest")
			KEY_P:
				var poses: PackedStringArray = ["rest", "hello", "reach", "sit", "together"]
				set_pose(poses[(poses.find(focused().pose_name) + 1) % poses.size()])
			KEY_O: set_suit("base" if focused().slot_on("Top") else "pajamas")
			KEY_F: set_stars(not bubu.stars_on)
			KEY_R: set_auto_rotate(not rig.auto)
			KEY_H:
				ui_hidden = not ui_hidden
				hud.set_hidden(ui_hidden)
			KEY_SPACE: next_camera()
			KEY_F8, KEY_S: screenshot()
			KEY_BRACKETLEFT: set_nap_size(512 if nap_size == 1024 else 1024 if nap_size == 2048 else 2048)
			KEY_BRACKETRIGHT: set_nap_size(2048 if nap_size == 1024 else 1024 if nap_size == 512 else 512)
			KEY_ESCAPE: get_tree().quit()
		if hud:
			hud.refresh()
	else:
		if rig.handle_input(event) and hud:
			hud.refresh()
