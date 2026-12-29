@abstract
extends "res://scripts/bear3d_lab/phase3.gd"
## Shared city scene for one vehicle and the two original walking actors.
const Vehicle = preload("res://scripts/bear3d_lab/vehicle_mesh.gd")
const Motion = preload("res://scripts/bear3d_lab/vehicle_drive.gd")
const Seats = preload("res://scripts/bear3d_lab/vehicle_seats.gd")
const RideHud = preload("res://scripts/bear3d_lab/phase4_hud.gd")
const Navigation = preload("res://scripts/bear3d_lab/city_navigation.gd")
const RideSight = preload("res://scripts/bear3d_lab/ride_sight.gd")
var views: Array[Vector2]
var view_distance := 10.4
var minimum_distance := 7.0
var board_distance := 3.5
var passenger_label := "后座"
var vehicle_label := "电动车"
var capture_folder := "phase4a"
var axles: Array[float]
var sight: RideSight
var departure := false
var vehicle: Vehicle
var drive: Motion
var riders: Seats
var city_nav: Navigation
var parking_props: Array[Vector3] = []
var waiting_to_walk := false
var view_index := 0
var orbit := 0.0
var notice := ""
var notice_time := 0.0

@abstract func _make_vehicle() -> Vehicle
@abstract func _make_drive(spawn: Vector3) -> Motion
@abstract func _make_seats() -> Seats

func _create_hud() -> Hud:
	return RideHud.new()

func _ready() -> void:
	super._ready()
	city_nav = world.navigation
	sight = RideSight.new(world)
	for node in world.get_children():
		if node.name.begins_with("CityLamp") or node.name.begins_with("CityTree") or node.name.ends_with("Bench"):
			parking_props.append(node.position)
	for location in world.locations.values():
		var sign: Vector3 = location.node.get_node("Board").global_position
		parking_props.append(Vector3(sign.x, 0, sign.z))
	vehicle = _make_vehicle()
	add_child(vehicle)
	vehicle.build()
	reset_ride()

func reset_ride() -> void:
	if riders:
		riders.release()
		riders = null
	world.navigation = city_nav
	reset_route()
	controller.switch_lead()
	drive = _make_drive(world.get_location("home").position)
	_mount()
	_set_view(2)
	departure = true
	notice_time = 0.0
	hud.refresh(self)

func is_driver() -> bool:
	return riders != null and controller.lead() == riders.driver

func _mount() -> void:
	waiting_to_walk = false
	world.navigation = city_nav
	controller.state = "idle"
	controller.locomotion_amount = 0
	drive.steer = 0.0
	drive.roll = 0.0
	drive.braking = false
	drive.blocked = false
	_move_vehicle()
	riders = _make_seats()
	camera.dragging = false
	camera.world = sight
	camera.pivot_height = 1.78
	camera.set_partner(null)
	camera.set_target(vehicle)
	_set_view(0)

func toggle_ride() -> bool:
	if riders == null:
		if not drive.can_board(controller.lead().position, board_distance):
			_notify("走近%s再按 F" % vehicle_label)
			return false
		if not drive.can_board(controller.partner().position, 4.8):
			_notify("等另一只熊走近再一起上车")
			return false
		_mount()
		_notify("两只熊已上车")
		return true
	if drive.speed != 0.0:
		_notify("按住空格刹停，再按 F 下车")
		return false
	var obstacles: Array[AABB] = [drive.parking_box()]
	var walking := Navigation.new(world.bounds, city_nav.footprints, obstacles)
	var exits := drive.exits(walking, parking_props)
	if exits.is_empty():
		_notify("这里太窄了，换个位置停车")
		return false
	# Apply the two legal positions atomically. The active bear walks first.
	riders.release()
	riders = null
	drive.roll = 0.0
	drive.steer = 0.0
	drive.braking = false
	_move_vehicle()
	world.navigation = walking
	controller.lead().position = exits[0]
	controller.partner().position = exits[1]
	waiting_to_walk = true
	world.set_actor_shadows(Vector2(yier.position.x, yier.position.z), Vector2(bubu.position.x, bubu.position.z))
	camera.dragging = false
	camera.world = world
	sight.restore()
	camera.pivot_height = 1.28
	_frame_exits(exits)
	camera.pitch = START_PITCH
	camera.distance = START_DISTANCE
	camera.target_distance = START_DISTANCE
	camera.set_target(controller.lead())
	camera.set_partner(controller.partner())
	_notify("已停车 · Tab 换主控，F 重新上车")
	return true

func _frame_exits(_exits: Array[Vector3]) -> void:
	camera.yaw = drive.heading + PI

func _notify(text: String) -> void:
	notice = text
	notice_time = 2.2

func _arrival_position() -> Vector3:
	return drive.center if riders else super._arrival_position()

func _set_view(index: int) -> void:
	departure = false
	view_index = index % views.size()
	orbit = views[view_index].x
	camera.yaw = drive.heading + PI + orbit
	camera.pitch = views[view_index].y
	camera.distance = view_distance
	camera.target_distance = camera.distance
	camera.refresh()

func _move_vehicle() -> void:
	# Blend the small step onto the bridge using the front and rear axles.
	var height := 0.06
	for axle in axles:
		var z: float = drive.center.z + cos(drive.heading) * axle
		height += 0.025 * (1.0 - smoothstep(2.5, 2.9, absf(z - World.RIVER_Z)))
	vehicle.animate(drive, height)

func ride_step(throttle: float, turn: float, brake: bool, delta: float) -> void:
	if riders == null:
		return
	if not is_driver():
		throttle = 0
		turn = 0
		brake = true
	drive.advance(throttle, turn, brake, delta)
	_move_vehicle()
	riders.sync()
	if departure and (drive.speed != 0 or view_index == 0):
		view_index = 0
		orbit = move_toward(orbit, views[0].x, delta * 1.8)
		camera.pitch = move_toward(camera.pitch, views[0].y, delta * 0.24)
		departure = orbit != views[0].x
	camera.yaw = drive.heading + PI + orbit
	camera.step(delta)
	world.set_actor_shadows(Vector2(yier.position.x, yier.position.z), Vector2(bubu.position.x, bubu.position.z))

func _process(delta: float) -> void:
	notice_time = maxf(0, notice_time - delta)
	if riders == null:
		# Don't drag the other bear around a parked vehicle just to fill
		# the normal walking slot before the player has taken a step.
		if waiting_to_walk:
			if not (Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_D)):
				camera.step(delta)
				if not ui_hidden:
					hud.refresh(self)
				return
			waiting_to_walk = false
		super._process(delta)
		return
	var throttle := int(Input.is_key_pressed(KEY_W)) - int(Input.is_key_pressed(KEY_S))
	var turn := int(Input.is_key_pressed(KEY_A)) - int(Input.is_key_pressed(KEY_D))
	ride_step(throttle, turn, Input.is_key_pressed(KEY_SPACE), delta)
	if not ui_hidden:
		hud.refresh(self)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_R:
				reset_ride()
			KEY_F:
				toggle_ride()
			KEY_TAB:
				if riders:
					controller.lead_id = controller.partner().actor_id
					_notify("已切回驾驶员" if is_driver() else "已切至%s · 自动刹车" % passenger_label)
				else:
					super._unhandled_input(event)
			KEY_V:
				if riders:
					_set_view(view_index + 1)
			KEY_E:
				try_arrive()
				_notify(route_message)
			KEY_F8:
				var dir := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/%s/manual" % capture_folder)
				DirAccess.make_dir_recursive_absolute(dir)
				var path := dir.path_join("ride_%d.png" % Time.get_ticks_usec())
				_notify("截图已保存" if screenshot(path) != "" else "截图保存失败")
			_:
				super._unhandled_input(event)
		if not ui_hidden:
			hud.refresh(self)
	elif riders:
		if camera.handle_input(event):
			departure = false
			camera.target_distance = maxf(minimum_distance, camera.target_distance)
			orbit = camera.yaw - drive.heading - PI
	else:
		super._unhandled_input(event)
