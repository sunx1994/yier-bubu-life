extends "res://scripts/bear3d_lab/phase6.gd"
## Phase 07 has one input owner (the parent) and one pair of actors.
const Doors = preload("res://scripts/bear3d_lab/hybrid/doors.gd")
const SharedDay = preload("res://scripts/bear3d_lab/hybrid/day.gd")
const CommuteHud = preload("res://scripts/bear3d_lab/hybrid/hud.gd")
const Scooter = preload("res://scripts/bear3d_lab/mint_scooter.gd")
const Drive = preload("res://scripts/bear3d_lab/scooter_drive.gd")
const Riders = preload("res://scripts/bear3d_lab/scooter_riders.gd")
const Navigation = preload("res://scripts/bear3d_lab/city_navigation.gd")
var day_state: SharedDay:
	get: return life as SharedDay
var bike := Scooter.new()
var drive: Drive
var riders: Riders
var props: Array[Vector3] = []

func _create_hud() -> Hud:
	return CommuteHud.new()

func _ready() -> void:
	super._ready()
	set_process(false)
	set_process_unhandled_input(false)
	add_child(bike)
	bike.build()
	for item in world.get_children():
		if item.name.begins_with("CityLamp") or item.name.begins_with("CityTree") or item.name.ends_with("Bench"):
			props.append(item.position)
	for location in world.locations.values():
		var sign: Vector3 = location.node.get_node("Board").global_position
		props.append(Vector3(sign.x,0,sign.z))

	# Only this street adds walkable shop stops. Register before constructing
	# SharedDay so the day simulator and checkpoint validator see the same IDs.
	for id in Doors.ORDER:
		world.locations[id] = {"id":id, "position":Doors.SPOTS[id], "title":Doors.title(id)}

func fresh(room) -> void:
	var today := SharedDay.new(world)
	today.ticks = (room.day-1)*Life.DAY + room.minutes*Life.MINUTE
	today.from_room(room)
	today.announce("一起出门吧")
	order_index = 0
	install(today,Drive.new(world.navigation,world.get_location("home").position))
	for p in [today.yier,today.bubu]:
		p.pos = today.stop("home",p.id)

func pavement(vehicle: Drive) -> Navigation:
	return Navigation.new(world.bounds,world.navigation.footprints,[vehicle.parking_box()])

func install(today: SharedDay, vehicle: Drive) -> void:
	drive = vehicle
	today.set_navigation(pavement(drive))
	bike.animate(drive,0.06)
	paused = false
	ui_hidden = false
	hud.set_hidden(false)
	_start(today)

func toggle_ride() -> void:
	var d := day_state
	if riders == null:
		if d.inside or not d.together or d.meet_at >= 0:
			d.announce("等两只熊同行时再上车")
			return
		if not drive.can_board(d.lead().pos,3.5) or not drive.can_board(d.partner().pos,4.8):
			d.announce("两只熊都要靠近薄荷电动车")
			return
		for p in [d.yier,d.bubu]:
			d._begin(p,"free")
		d.manual = false
		d.mounted = true
		riders = Riders.new(bike,controller.lead(),controller.partner())
		camera.pivot_height = 1.78
		camera.yaw = drive.heading + PI - 0.42
		d.announce("两只熊上车啦，按住空格刹停")
	else:
		if drive.speed != 0.0:
			d.announce("按住空格刹停，再按 F 下车")
			return
		var nav := pavement(drive)
		var spots := drive.exits(nav,props)
		if spots.is_empty():
			d.announce("两边都太窄，换个位置停车")
			return
		riders.release()
		riders = null
		d.mounted = false
		d.set_navigation(nav)
		d.lead().pos = spots[0]
		d.partner().pos = spots[1]
		for p in [d.yier,d.bubu]:
			p.yaw = drive.heading
		drive.steer = 0.0
		drive.roll = 0.0
		drive.braking = false
		bike.animate(drive,0.06)
		camera.pivot_height = 1.28
		d.announce("已停好车，步行到门口按 E")
	camera.dragging = false
	_sync(0.0,true)

func ride_step(throttle: float, turn: float, braking: bool, delta: float) -> void:
	if riders == null or paused:
		return
	var driving := controller.lead() == riders.driver
	var heading := drive.heading
	drive.advance(throttle if driving else 0.0,turn if driving else 0.0,braking or not driving,delta)
	camera.yaw += angle_difference(heading,drive.heading)
	var height := 0.06
	for axle in [Scooter.FRONT,Scooter.REAR]:
		var z: float = drive.center.z + cos(drive.heading)*axle
		height += 0.025*(1.0-smoothstep(2.5,2.9,absf(z - World.RIVER_Z)))
	bike.animate(drive,height)
	riders.sync()
	for p in [life.yier,life.bubu]:
		p.pos = drive.center
		p.yaw = drive.heading
	simulate(delta)

func _render_bear(actor: Actor,p: Life.Person,cut: bool) -> void:
	if not riders:
		super._render_bear(actor,p,cut)

func _sync(delta: float, cut := false) -> void:
	super._sync(delta,cut)
	if riders:
		camera.target = bike
		camera.partner = null
		camera.refresh()

func _unhandled_input(_event: InputEvent) -> void:
	pass
