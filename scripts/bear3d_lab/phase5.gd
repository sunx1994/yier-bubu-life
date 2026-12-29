extends "res://scripts/bear3d_lab/phase4b.gd"
## Phase 05 is still an isolated route. T/Y are lighting previews, not game time.
const CityTime = preload("res://scripts/bear3d_lab/phase5_city.gd")
const Photo = preload("res://scripts/bear3d_lab/phase5_photo.gd")
const RiverHud = preload("res://scripts/bear3d_lab/phase5_hud.gd")
var city_time := CityTime.new()
var photo := Photo.new()
var photographing := false
var saving := false
var album := "user://river_photos"
var last_photo := ""

func _create_hud() -> Hud:
	return RiverHud.new()

func _ready() -> void:
	super._ready()
	capture_folder = "phase5"
	city_time.build(self)
	photo.name = "PortraitCamera"
	add_child(photo)
	hud.refresh(self)

func _process(delta: float) -> void:
	if photographing:
		return
	city_time.step(delta)
	super._process(delta)

func toggle_photo() -> void:
	if saving:
		return
	photographing = not photographing
	var panel := hud as RiverHud
	panel.photo_controls.visible = photographing
	panel.root.visible = not photographing and not ui_hidden
	camera.dragging = false
	if photographing:
		photo.open(self)
		panel.photo_hint(self)
	else:
		photo.close(self)
		hud.refresh(self)

func _unhandled_input(event: InputEvent) -> void:
	if saving:
		return
	var pressed: bool = event is InputEventKey and event.pressed and not event.echo
	if pressed and event.keycode == KEY_P:
		toggle_photo()
		return
	if photographing:
		var panel := hud as RiverHud
		if pressed:
			match event.keycode:
				KEY_ESCAPE:
					toggle_photo()
				KEY_H:
					panel.photo_controls.visible = not panel.photo_controls.visible
				KEY_V:
					photo.preset(photo.shot + 1)
					panel.photo_hint(self)
				KEY_SPACE, KEY_F8:
					take_picture()
		else:
			photo.handle(event)
		return
	if pressed:
		match event.keycode:
			KEY_T:
				city_time.next_time()
			KEY_Y:
				city_time.automatic = not city_time.automatic
			KEY_Q:
				city_time.set_detail(not city_time.detailed)
			_:
				super._unhandled_input(event)
				return
		hud.refresh(self)
	else:
		super._unhandled_input(event)

func take_picture() -> void:
	if not photographing or saving or DisplayServer.get_name() == "headless":
		return
	saving = true
	hud.visible = false
	await RenderingServer.frame_post_draw
	var directory := ProjectSettings.globalize_path(album)
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	var path := directory.path_join("river_%s_%d.png" % [stamp,Time.get_ticks_usec()])
	last_photo = ""
	if DirAccess.make_dir_recursive_absolute(directory) == OK:
		last_photo = screenshot(path)
	hud.visible = true
	saving = false
	var panel := hud as RiverHud
	if last_photo.is_empty():
		panel.photo_hint(self,"保存失败，请检查相册目录")
	else:
		print("RIVER_PHOTO ",last_photo)
		panel.photo_hint(self,"已保存到 river_photos   ·   V 切换构图")
