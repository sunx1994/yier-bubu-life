extends "res://scripts/bear3d_lab/phase7.gd"
## The kitchen is a view of the existing flat. Street, kitchen and flat take
## turns consuming input. Only Life.execute commits time and meal rewards.
const Kitchen = preload("res://scripts/bear3d_lab/kitchen/room.gd")
const KitchenSlot = preload("res://scripts/bear3d_lab/kitchen/checkpoint.gd")
const Bar = preload("res://scripts/bear3d_lab/kitchen/bar.gd")
var kitchen: Kitchen
var in_kitchen := false
var resting := false

func _init() -> void:
	checkpoint = KitchenSlot.new()

func prepare_life() -> void:
	super.prepare_life()
	get_window().title = "熊熊的模拟人生 · 双熊小厨房  |  起床后 K 进入厨房    F2 / F3 独立存读档"

func can_enter() -> bool:
	return not outdoors and life.place in ["home","night"] and not paused and phone.page=="" and _can_checkpoint()

func enter_kitchen() -> void:
	if not can_enter(): return
	var d := district.day_state
	if not d.together or d.meet_at>=0 or d.bubu.activity not in d.IDLE:
		message("布布在外面，等两只熊同行回家再一起做饭")
		return
	if not kitchen:
		kitchen = Kitchen.new()
		add_child(kitchen)
	in_kitchen = true
	resting = false
	walking = false
	kitchen.enter(self)
	if kitchen.interior.extras:
		kitchen.interior.extras.reset(kitchen)
	_lock_input()

func leave_kitchen() -> void:
	if kitchen.interior.extras:
		kitchen.interior.extras.reset(kitchen)
	kitchen.remember(self)
	life.flags.kitchen8.resume = false
	in_kitchen = false
	resting = false
	kitchen.hide()
	kitchen.cam.current = false
	note_time = 0
	# The flat independently closes its fridge when the 2D bear walks away.
	flat.door_open = false
	for i in 5: displayed[i] = life.needs[i]
	set_view()

func interact(id: String) -> void:
	super.interact(id)
	if not in_kitchen and life.flags.has("kitchen8") and id in ["fridge","prep"]:
		# A new pickup in the original flat belongs to Yier.
		life.flags.kitchen8.holder = 0 if flat.ingredient(life)=="hand" else -1
		life.flags.kitchen8.door = flat.door_open

func commit(id: String) -> void:
	super.commit(id)
	if id=="out": life.flags.erase("kitchen8")

func _allow_plans() -> bool:
	return not in_kitchen

func plan(key: Key) -> void:
	if not _allow_plans():
		kitchen.say("外出安排请回客厅，用手机派单或约接")
		return
	super.plan(key)

func _entry_button() -> void:
	Bar.entry(self)

func _draw() -> void:
	if not in_kitchen:
		super._draw()
		if can_enter() and fade<=0: _entry_button()
		return
	buttons.clear()
	if phone.page!="":
		phone.draw(self)
	else:
		Bar.draw(self,kitchen)

func _process(delta: float) -> void:
	if not in_kitchen:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	if release_keys: release_keys = _held()
	if not resting and phone.page=="":
		var wish := Vector3.ZERO
		if not release_keys:
			wish.x = int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
			wish.z = int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
		kitchen.advance(self,minf(delta,0.15),wish,Input.is_key_pressed(KEY_SHIFT))
	if kitchen and kitchen.interior.extras and phone.page=="":
		kitchen.interior.extras.follow(kitchen,minf(delta,0.15),resting)
	queue_redraw()

func _load_progress() -> void:
	if not checkpoint.read_into(self):
		if in_kitchen: kitchen.say("没有可用的厨房档，当前进度保留")
		else: _feedback("没有可用的厨房档，当前进度保留")
		return
	if in_kitchen:
		kitchen.hide()
		kitchen.cam.current = false
		in_kitchen = false
	if life.flags.get("kitchen8",{}).get("resume",false):
		enter_kitchen()
	if in_kitchen: kitchen.say("已恢复厨房进度")
	else: _feedback("已恢复双熊进度")

func _input(event: InputEvent) -> void:
	var key: Key = event.keycode if event is InputEventKey and event.pressed and not event.echo else KEY_NONE
	if phone.page!="":
		super._input(event)
		if in_kitchen and phone.page=="": kitchen.wardrobe(district)
		return
	if not in_kitchen:
		if key==KEY_F and flat.door_open and life.flags.has("kitchen8") and not paused:
			life.flags.kitchen8.door = false
		var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and button_id(event.position)=="kitchen8"
		if (key==KEY_K or clicked) and can_enter():
			enter_kitchen()
		elif key==KEY_F3 and not paused and _can_checkpoint():
			_load_progress()
		else:
			super._input(event)
		return
	if key==KEY_SPACE:
		resting = not resting
		kitchen.drag = false
		_lock_input()
		return
	if resting: return
	if event is InputEventMouse:
		kitchen.mouse_input(event)
		return
	if key==KEY_V:
		kitchen.view = (kitchen.view+1)%Kitchen.VIEWS.size()
		kitchen.yaw = 0
		kitchen.pitch = 0.52
		kitchen.zoom = 1
		return
	if kitchen.busy>0: return
	match key:
		KEY_K,KEY_ESCAPE: leave_kitchen()
		KEY_TAB:
			kitchen.lead = 1-kitchen.lead
			_lock_input()
		KEY_R:
			if kitchen.interior.extras:
				kitchen.interior.extras.toggle_tap(kitchen)
		KEY_C:
			if kitchen.interior.extras:
				kitchen.interior.extras.toggle_cup(kitchen)
		KEY_E:
			if kitchen.nearest()=="" and kitchen.interior.extras and kitchen.interior.extras.use(kitchen):
				pass
			else:
				kitchen.use(self)
		KEY_G: kitchen.hand_over(self)
		KEY_F:
			if kitchen.nearest()=="fridge" and flat.door_open:
				flat.door_open = false
				kitchen.busy = 0.42
		KEY_P,KEY_M:
			kitchen.drag = false
			super._input(event)
		KEY_F2:
			kitchen.remember(self)
			life.flags.kitchen8.resume = true
			save()
			kitchen.say("已保存厨房进度" if checkpoint.write(self) else "存档失败，原进度保留")
		KEY_F3: _load_progress()
