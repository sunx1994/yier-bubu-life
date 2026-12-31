extends "res://scripts/bear3d_lab/phase9.gd"
## The office uses the original controller, walkable grid and save coordinates.
const Office = preload("res://scripts/bear3d_lab/office/room.gd")
const OfficeSlot = preload("res://scripts/bear3d_lab/office/checkpoint.gd")
const OfficeBar = preload("res://scripts/bear3d_lab/office/bar.gd")
var office: Office
var office_3d := true

func _init() -> void:
	checkpoint = OfficeSlot.new()

func prepare_life() -> void:
	super.prepare_life()
	get_window().title = "熊熊的模拟人生 · 办公室    V 切镜头    K 切换室内"

func at_desk_floor() -> bool:
	return life.place=="office" and not outdoors and not in_kitchen

func sync_office() -> void:
	if at_desk_floor() and office_3d:
		if not office:
			office = Office.new()
			office.hide()
			add_child(office)
		if not office.visible:
			office.enter(self)
			_lock_input()
	elif office and office.visible:
		office.dragging = false
		office.hide()
		office.cam.current = false
		_lock_input()

func set_view() -> void:
	super.set_view()
	sync_office()

func _load_progress() -> void:
	var prev := life
	super._load_progress()
	if life!=prev:
		office_3d = true
		sync_office()
		if at_desk_floor(): office.enter(self)

func _process(delta: float) -> void:
	super._process(delta)
	sync_office()
	if office and office.visible and not paused and phone.page=="":
		office.sync(self,delta)

func walk_room(delta: float,input_dir := Vector2.ZERO) -> void:
	if not at_desk_floor() or not office_3d:
		super.walk_room(delta,input_dir)
		return
	# HQ.manual rotates input by minus steering_angle. Restore it for 2D.
	if testing and input_dir==Vector2.ZERO:
		input_dir = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),
				int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	hq.steering_angle = 0. if office.overview else office.yaw
	super.walk_room(delta,input_dir)
	hq.steering_angle = HQ.YAW

func _input(event: InputEvent) -> void:
	if not at_desk_floor():
		super._input(event)
		return
	var key: Key = event.keycode if event is InputEventKey and event.pressed and not event.echo else KEY_NONE
	var idle := not paused and phone.page=="" and life.panel=="" and timer<=0.
	if idle and key==KEY_K:
		office_3d = not office_3d
		sync_office()
		message("已切回原版办公室，按 K 返回 3D" if not office_3d else "已回到 3D 办公室")
		return
	if idle and office_3d:
		if key==KEY_V:
			office.overview = not office.overview
			office.dragging = false
			office.camera_pose()
			return
		if event is InputEventMouse:
			office.mouse_event(event)
			if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and button_id(event.position)=="":
				var goal := office.floor_at(event.position)
				if Rect2(0,0,20,10).has_point(goal): target_floor(goal)
				return
	if office and (not idle or key!=KEY_NONE): office.dragging = false
	var was_phone := phone.page!=""
	super._input(event)
	if office and office.visible and was_phone and phone.page=="": office.outfit(self)

func paint_world() -> void:
	if at_desk_floor() and office_3d:
		OfficeBar.draw(self,office)
	else:
		super.paint_world()
