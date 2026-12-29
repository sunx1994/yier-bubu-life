extends "res://scripts/bear3d_lab/phase3.gd"
## Independent walking slice. The life simulation owns movement for BOTH bears;
## do not call the phase 03 controller's follow step or preview clock here.
const Life = preload("res://scripts/bear3d_lab/life/day.gd")
const Slot = preload("res://scripts/bear3d_lab/life/slot.gd")
const LifeHud = preload("res://scripts/bear3d_lab/phase6_hud.gd")
const CityTime = preload("res://scripts/bear3d_lab/phase5_city.gd")
const Sight = preload("res://scripts/bear3d_lab/ride_sight.gd")
var life: Life
var slot := Slot.new()
var city_time := CityTime.new()
var paused := false
var order_index := 0
var _remainder := 0.0

func _create_hud() -> Hud:
	return LifeHud.new()

func _ready() -> void:
	super._ready()
	camera.world = Sight.new(world)
	camera.pitch = 0.32
	camera.yaw = -0.035
	camera.distance = 9.6
	camera.target_distance = camera.distance
	city_time.build(self,false)
	city_time.automatic = false
	_start(Life.new(world))

func _start(next: Life) -> void:
	life = next
	_remainder = 0.0
	camera.dragging = false
	_sync(0.0,true)

func selected_order() -> Dictionary:
	return Life.Catalog.ORDERS[order_index]

func _render_bear(actor: Actor, p: Life.Person, cut: bool) -> void:
	var moved := actor.position.distance_squared_to(p.pos) > 0.000001
	actor.position = p.pos
	actor.rotation.y = p.yaw
	if moved and not cut:
		actor.set_walk_pose(p.stride,1.0)
	elif p.activity == "waiting":
		if actor.pose_name != "hello":
			actor.set_pose("hello")
	elif p.activity == "working" or p.activity == "preparing":
		if actor.pose_name != "reach":
			actor.set_pose("reach")
	elif actor.pose_name != "rest":
		actor.set_pose("rest")

func _sync(delta: float, cut := false) -> void:
	_render_bear(yier,life.yier,cut)
	_render_bear(bubu,life.bubu,cut)
	controller.lead_id = life.lead_id
	camera.target = controller.lead()
	# Rejoining from opposite banks must not point the lens at empty space.
	camera.partner = controller.partner() if life.together and yier.position.distance_to(bubu.position) <= 3.6 else null
	camera.step(delta)
	world.set_actor_shadows(Vector2(yier.position.x,yier.position.z), Vector2(bubu.position.x,bubu.position.z))
	var phase := life.light_phase()
	if cut or absf(city_time.phase - phase) > 0.001:
		city_time.set_phase(phase)
	if not paused:
		city_time.step(delta)
	if not ui_hidden:
		hud.refresh(self)

func _process(delta: float) -> void:
	var dir := Vector3.ZERO
	if not paused:
		var horizontal := int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
		var vertical := int(Input.is_key_pressed(KEY_W)) - int(Input.is_key_pressed(KEY_S))
		dir = (camera.right_flat()*horizontal + camera.forward_flat()*vertical).normalized()
	simulate(delta,dir,Input.is_key_pressed(KEY_SHIFT))

func simulate(delta: float, direction := Vector3.ZERO, running := false) -> void:
	if not paused:
		_remainder += delta * Life.HZ
		# 60 frames at 40 Hz can end at 39.99999999999999 ticks.
		var count := floori(_remainder + 1e-9)
		_remainder = maxf(0.0,_remainder - count)
		for i in count:
			life.step(direction,running)
		# Faster displays can render between two ticks. Keep the current stride.
		if count == 0:
			camera.step(delta)
			city_time.step(delta)
			return
	_sync(delta)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		camera.handle_input(event)
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_TAB:
			life.switch_lead()
		KEY_1:
			life.assign_work()
		KEY_2:
			life.accept_order(selected_order().id)
		KEY_3:
			life.toggle_meeting()
		KEY_O:
			order_index = (order_index+1) % Life.Catalog.ORDERS.size()
			var item := selected_order()
			life.announce("待接 · %s → %s  +%d" % [item.item,Life.Catalog.PLACES[item.to],item.fee])
		KEY_G:
			life.toggle_company()
		KEY_E:
			life.interact()
		KEY_X:
			life.cancel_task()
		KEY_SPACE:
			paused = not paused
		KEY_J:
			if paused:
				return
			life.advance_minutes(155)
		KEY_F2:
			var err := slot.write(life)
			life.announce("已保存 · 3D 实验档" if err == OK else "保存失败，请检查可用空间")
		KEY_F3:
			var restored := slot.read_day(world)
			if restored:
				_start(restored)
				life.announce("已恢复 · 3D 实验档")
			else:
				life.announce("没有可用的实验档，当前进度保持不变")
		KEY_H:
			ui_hidden = not ui_hidden
			hud.set_hidden(ui_hidden)
		KEY_Q:
			city_time.set_detail(not city_time.detailed)
			life.announce("精细画质" if city_time.detailed else "轻量画质")
		KEY_ESCAPE:
			get_tree().quit()
		_:
			return
	_sync(0.0,true)
