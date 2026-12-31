extends "res://scripts/game.gd"
## Opt-in bridge. One root forwards each event exactly once. main.tscn and
## its save slot have no dependency on this scene.
const District = preload("res://scripts/bear3d_lab/hybrid/street.gd")
const Handset = preload("res://scripts/bear3d_lab/hybrid/phone.gd")
const Checkpoint = preload("res://scripts/bear3d_lab/hybrid/checkpoint.gd")
const Doors = preload("res://scripts/bear3d_lab/hybrid/doors.gd")
@onready var district: District = $District
var checkpoint := Checkpoint.new()
var outdoors := false
var release_keys := false

func prepare_life() -> void:
	life.phone_preview = true
	save_path = checkpoint.path()
	get_window().title = "熊熊的模拟人生 · 双熊通勤  |  P 手机    Tab 换人    F2 / F3 独立存读档"

func _ready() -> void:
	# Skip the base loader even on the very first launch.
	var in_test := testing
	testing = true
	super._ready()
	testing = in_test
	new_pair()

func new_pair() -> void:
	phone = Handset.new()
	district.fresh(life)
	for actor in [district.yier,district.bubu]:
		actor.set_outfit(true)
	district.bubu.set_stars(true)
	set_view()
	message("融合试玩   ·   P 手机    F2 存档    F3 继续",4.0)

func save() -> void:
	# Base code calls save mid-commit. Snapshot only at an explicit checkpoint.
	if life.place in ["home","night"]: life.flags.home_feet = room_pos
	if life.place == "office": life.flags.office_feet = room_pos
	if life.place == "store": life.flags.shop_feet = room_pos
	if life.place == "mall": life.flags.mall_feet = room_pos

func dressed() -> bool:
	return district.yier.slot_on("Top") or life.scarf or life.hat

func clothes(key: String,dst: Rect2,src: Rect2,tint := Color.WHITE,outfit := []) -> void:
	# Share the equipped layer without granting ownership of a shop item.
	super.clothes(key,dst,src,tint,[district.yier.slot_on("Top"),life.scarf,life.hat] if outfit.is_empty() else outfit)

func change_clothes(index: int) -> void:
	if district.riders:
		return
	var actor := district.yier if index<2 else district.bubu
	if index%2 == 1:
		actor.set_slot("Pack",not actor.slot_on("Pack"))
	else:
		var pack := actor.slot_on("Pack")
		actor.set_outfit(not actor.slot_on("Top"))
		actor.set_slot("Pack",pack)

func off_time() -> int:
	return Life.SHIFTS[life.job_index()].end

func portal() -> String:
	return "home" if life.flags.has("off") or life.weekend() else "office"

func _lock_input() -> void:
	buttons.clear()
	district.camera.dragging = false
	release_keys = _held()
	district.hud.visible = outdoors and phone.page == "" and life.panel != "outing"
	queue_redraw()

func _held() -> bool:
	for k in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_SPACE]:
		if Input.is_key_pressed(k):
			return true
	return false

func set_view() -> void:
	var d := district.day_state
	d.inside = life.place != "street"
	outdoors = not d.inside or d.lead_id == "bubu"
	district.visible = outdoors
	district.yier.visible = not d.inside
	district.camera.camera.current = outdoors
	district.process_mode = Node.PROCESS_MODE_INHERIT if outdoors else Node.PROCESS_MODE_DISABLED
	district._sync(0.0,true)
	_lock_input()

func _can_checkpoint() -> bool:
	if timer > 0 or pending != "" or life.panel != "" or room_dest.x >= 0 or district.riders:
		return false
	if life.place == "store": return not store.waiting and room_action != "cash"
	if life.place == "mall": return mall.waiting == "" and mall.plans.idea == "" and not mall.plans.crossing
	return true

func interact(id: String) -> void:
	var before := life.place
	if id == "quit":
		save()
		if not _can_checkpoint() or not checkpoint.write(self):
			paused = false
			confirming = false
			audio.stream_paused = false
			message("未能保存，请结束当前动作或关闭面板后重试")
			return
	super.interact(id)
	if id == "reset":
		new_pair()
	elif before in ["store","mall"] and life.place != before:
		venue_changed()

func venue_changed() -> void:
	# Store exits can run directly in interact(), without a timed commit.
	stop_route()
	var d := district.day_state
	d.from_room(life)
	d._begin(d.yier,"free")
	d.manual = false
	if life.place == "street":
		fade = 0
		d.announce("回到街区，按 1 继续赶路")
	set_view()

func commit(id: String) -> void:
	var before := life.place
	super.commit(id)
	if before in ["store","mall"] and before != life.place:
		venue_changed()
		return
	var d := district.day_state
	d.inside = life.place != "street"
	d.from_room(life)
	if before == life.place:
		return
	stop_route()
	if life.place == "street":
		# Keep the actual entry point (including a parking-side exit).
		d.yier.yaw = 0.0 if before=="office" else PI
		d.manual = false
		district.camera.yaw = PI if before=="office" else 0.0
		d.announce("下班啦，按 1 回家" if before=="office" else "按 1 去公司，或按 F 双人骑车" if portal()=="office" else "休息日，一起出去走走吧")
		d._check_meeting()
		fade = 0
		timer = 0
		animation = ""
	elif before == "street":
		d._begin(d.yier,"free")
		d.manual = false
		if d.together and life.place == "lobby":
			d.together = false
		district.paused = false
		for i in 5: displayed[i] = life.needs[i]
	set_view()

func enter_portal() -> void:
	var d := district.day_state
	var venue := Doors.nearby(d)
	if venue != "":
		life.position = store.entrance(self,venue)
		store.outside(self,"shop1" if venue=="cafe" else venue)
		if life.panel == "outing":
			_lock_input()
		else:
			venue_changed()
		return
	if d.lead() != d.yier or d.mounted or d.inside or not d.at_place(d.yier,portal()):
		d.interact()
		return
	var office := portal()=="office"
	life.position = Vector2(Life.OFFICE if office else Life.HOME,334)
	City.park(life)
	commit("lobby" if office else "return")

func _outing_input(event: InputEvent,key: Key) -> void:
	var choice := ""
	if key == KEY_ESCAPE:
		choice = "cancel"
	elif key in [KEY_E,KEY_ENTER,KEY_SPACE]:
		choice = "alone"
	elif key >= KEY_1 and key <= KEY_6:
		var guests := city.available(life)
		if key-KEY_1 < guests.size():
			choice = "invite_"+str(guests[key-KEY_1])
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		choice = button_id(event.position)
	if choice.is_empty(): return
	store.outside(self,choice)
	if life.place == "street":
		_lock_input()
	else:
		venue_changed()

func plan(key: Key) -> void:
	var d := district.day_state
	if d.mounted:
		d.announce("请先停车下车")
		return
	match key:
		KEY_1:
			if d.inside:
				d.announce("先让一二走出房间")
			elif d.together and d.lead_id == "bubu":
				d.announce("请按 Tab 切到一二带路")
			else:
				d.guide_to(portal())
		KEY_2: d.accept_order(district.selected_order().id)
		KEY_O:
			district.order_index = (district.order_index+1)%d.Catalog.ORDERS.size()
			d.announce("下一单 · "+district.selected_order().item)
		KEY_3:
			if d.meet_at < 0 and (portal()!="office" or life.minutes >= off_time()+90):
				d.announce("今天已下班或休息")
			else:
				d.plan_pickup(off_time())
		KEY_G: d.toggle_company()
		KEY_X:
			if d.lead() == d.yier and d.yier.activity == "stroll":
				d._begin(d.yier,"free")
				d.announce("已停止导航")
			else:
				d.cancel_task()

func _draw() -> void:
	if not outdoors:
		super._draw()
	else:
		buttons.clear()
		if life.panel == "outing":
			city.outing_menu(self)
		elif phone.page != "":
			phone.draw(self)

func _process(delta: float) -> void:
	if release_keys: release_keys = _held()
	if not outdoors:
		if not release_keys or phone.page != "" or timer > 0:
			super._process(delta)
		if not outdoors:
			district.day_state.from_room(life)
		return
	mouse = get_local_mouse_position()
	if phone.page != "" or life.panel == "outing":
		queue_redraw()
		return
	if district.paused or release_keys:
		return
	var dt := minf(delta,0.25)
	if district.riders:
		var throttle := int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S))
		var turn := int(Input.is_key_pressed(KEY_A))-int(Input.is_key_pressed(KEY_D))
		district.ride_step(throttle,turn,Input.is_key_pressed(KEY_SPACE),dt)
	else:
		district._process(dt)
	district.day_state.to_room(life)

func _feedback(line: String) -> void:
	if outdoors:
		district.day_state.announce(line)
		district._sync(0.0,true)
	else:
		message(line)

func _input(event: InputEvent) -> void:
	var key: Key = event.keycode if event is InputEventKey and event.pressed and not event.echo else KEY_NONE
	if outdoors and life.panel == "outing":
		_outing_input(event,key)
		return
	if phone.page != "":
		super._input(event)
		if phone.page == "":
			_lock_input()
			district._sync(0.0,true)
		return
	if key in [KEY_F2,KEY_F3]:
		if paused or not _can_checkpoint():
			_feedback("动作结束、下车并关闭面板后可存读档")
		elif key == KEY_F2:
			save()
			_feedback("已保存双熊通勤进度" if checkpoint.write(self) else "存档失败，原进度保留")
		else:
			_feedback("已恢复双熊通勤进度" if checkpoint.read_into(self) else "没有可用的通勤档，当前进度不变")
		return
	if outdoors and key in [KEY_ESCAPE,KEY_SPACE] and (key==KEY_ESCAPE or not district.riders):
		district.paused = not district.paused
		_lock_input()
		district._sync(0,true)
		return
	if district.paused:
		return
	if key == KEY_M and not outdoors and life.place=="mall":
		super._input(event)
		return
	if key in [KEY_P,KEY_M] and phone.available(self):
		request("phone")
		if key == KEY_M: phone.command(self,"phone_map")
		_lock_input()
		return
	if key == KEY_TAB and phone.available(self) and room_dest.x < 0:
		var d := district.day_state
		if d.inside:
			d.together = false
		d.switch_lead()
		set_view()
		return
	if not outdoors:
		super._input(event)
		if phone.page != "": _lock_input()
		return
	if event is InputEventMouse:
		district.camera.handle_input(event)
		return
	match key:
		KEY_F: district.toggle_ride()
		KEY_E:
			if not district.riders: enter_portal()
		KEY_1,KEY_2,KEY_O,KEY_3,KEY_G,KEY_X: plan(key)
		KEY_H:
			district.ui_hidden = not district.ui_hidden
			district.hud.set_hidden(district.ui_hidden)
		KEY_Q: district.city_time.set_detail(not district.city_time.detailed)
		_: return
	if outdoors: district._sync(0,true)
