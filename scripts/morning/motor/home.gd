extends "res://scripts/morning/farm/home.gd"
const MotorTrip = preload("res://scripts/morning/motor/trip.gd")
const MotorPanel = preload("res://scripts/morning/motor/panel.gd")
const MOTOR_KEYS := {KEY_E:"go",KEY_ENTER:"go",KEY_ESCAPE:"back",KEY_K:"back",KEY_B:"pick",
	KEY_R:"paint",KEY_TAB:"swap",KEY_G:"auto",KEY_V:"view",KEY_C:"photo",KEY_T:"camp"}
const PEDALS := {KEY_UP:"gas",KEY_W:"gas",KEY_DOWN:"reverse",KEY_S:"reverse",
	KEY_LEFT:"left",KEY_A:"left",KEY_RIGHT:"right",KEY_D:"right",KEY_SPACE:"stop"}
var motoring:MotorTrip
var motor_view
var motor_hold := {}

func can_motor() -> bool:
	return can_neighbors() and on_date() and not cinema_date()

func request(id:String) -> void:
	if not motoring:
		if not id.begins_with("motor_"):
			super.request(id)
			return
		if id!="motor_open" or not can_motor(): return
		var scene = load("res://scripts/morning/motor/visit.gd")
		if not scene or not scene.can_instantiate():
			message("车行暂时打不开。")
			return
		motoring = MotorTrip.new(life)
		life.panel = "motor"
		if DisplayServer.get_name()!="headless":
			motor_view = scene.new()
			add_child(motor_view)
			motor_view.build(self,motoring)
		play_cue("pop")
	elif id=="pause":
		motor_hold.clear()
		interact("pause")
	elif not paused and id.begins_with("motor_"):
		var cmd := id.trim_prefix("motor_")
		if cmd=="photo":
			var camp_photo:bool = motoring.mode=="camp" and motoring.camp.stable() and motoring.camp.phase in ["stars","dawn"]
			if (not camp_photo and motoring.mode!="lake") or motoring.asking or motoring.clock<1.25 or not motor_view or testing or motor_view.flash>0.: return
			motor_view.photo_kind = "camp" if camp_photo else "drive"
			if motor_view.photo(self,life.minutes):
				motor_view.flash = .22
				if camp_photo:
					motoring.camp.picture = motor_view.saved_basename
					motoring.camp.remember(life)
				else:
					motoring.snap = motor_view.saved_basename
					motoring.remember(life)
				motoring.say("存进双熊相册啦，回家放进相框吧。")
				play_cue("bell")
			else: motoring.say("照片没存好，请检查相册目录。")
		else:
			var before := motoring.mode
			motoring.command(self,cmd)
			if before!=motoring.mode or motoring.asking or cmd=="auto": motor_hold.clear()
			if motoring.mode=="exit":
				var morning:bool = motoring.camp and motoring.camp.phase=="dawn"
				close_motor()
				if morning and not life.weekend():
					life.place = "bed"
					breakfast.active = true
					commit("wake")
					room_pos = Evening.landing(life,false)
					message("赶上清晨的第一缕光，回家洗漱吧。")
				wait_release = true
				releasing = axes()!=Vector2.ZERO
			elif motoring.mode==before or motoring.mode in ["shop","pay","board"]: play_cue("tap")
	else: return
	buttons.clear()
	queue_redraw()

func close_motor() -> void:
	if motor_view: motor_view.free()
	motor_view = null
	motoring = null
	motor_hold.clear()
	life.panel = ""

func resume_camp(data:Dictionary) -> void:
	motoring = MotorTrip.new(life)
	motoring.brown = data.driver
	motoring.camp = MotorTrip.Camp.new()
	motoring.camp.restore(data)
	motoring.enter("camp")
	motoring.clock = 8.
	life.panel = "motor"
	if DisplayServer.get_name()!="headless":
		motor_view = load("res://scripts/morning/motor/visit.gd").new()
		add_child(motor_view)
		motor_view.build(self,motoring)

func _notification(what:int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT,NOTIFICATION_EXIT_TREE]:
		motor_hold.clear()

func _input(e:InputEvent) -> void:
	var press:bool = e is InputEventKey and e.pressed and not e.echo
	var tap:bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed
	if not motoring:
		if (press and e.keycode==KEY_J and can_motor()) or (tap and button_id(e.position)=="motor_open"):
			request("motor_open")
		else: super._input(e)
		return
	if activity_paused(e): return
	if motoring.mode=="camp" and press and not motoring.asking:
		if e.keycode in [KEY_F2,KEY_F3]:
			if slot.allowed(self,e.keycode==KEY_F3):
				use_slot(e.keycode==KEY_F3)
				if motoring: motoring.say(shift.notice)
			else: motoring.say("等手上的事做完再存读档吧。")
			return
		if e.keycode in [KEY_1,KEY_2]:
			request("motor_one" if e.keycode==KEY_1 else "motor_two")
			return
	var behind_wheel := motoring.mode=="drive" and not motoring.asking
	if e is InputEventKey and not e.echo:
		if behind_wheel and PEDALS.has(e.keycode):
			if press: motor_hold[e.keycode] = PEDALS[e.keycode]
			else: motor_hold.erase(e.keycode)
		elif press and MOTOR_KEYS.has(e.keycode): request("motor_"+MOTOR_KEYS[e.keycode])
		elif press and e.keycode in [KEY_1,KEY_2,KEY_3]:
			var index:int = e.keycode-KEY_1
			if motoring.mode=="shop": request("motor_"+MotorTrip.PICKS[index])
			elif motoring.mode=="pay" and index<2: request("motor_"+["solo","half"][index])
	elif tap:
		var id := button_id(e.position)
		if behind_wheel and id.begins_with("pedal_"): motor_hold.mouse = id.trim_prefix("pedal_")
		else: request(id)
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT: motor_hold.erase("mouse")

func _process(delta:float) -> void:
	if not motoring:
		super._process(delta)
		return
	if not paused:
		var dt := minf(delta,.08)
		var held := motor_hold.values()
		var axis := Vector2(int("right" in held)-int("left" in held),int("reverse" in held)-int("gas" in held))
		motoring.advance(dt,axis,"stop" in held)
		if motoring.mode=="camp" and not motoring.asking: motoring.camp.tick(self,dt)
		if motor_view: motor_view.refresh(dt)
	mouse = get_local_mouse_position()
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if button_id(mouse)!="" else Input.CURSOR_ARROW)
	queue_redraw()

func draw_ui() -> void:
	super.draw_ui()
	if can_motor():
		var r := Notebook.free_spot(self,Rect2(1073,235,182,44))
		if not r.has_area(): r = Notebook.free_spot(self,Rect2(22,295,182,44))
		if r.has_area(): house_button(r,"motor_open","松果车行" if MotorTrip.data(life).is_empty() else "去自驾","J")

func _draw() -> void:
	if not motoring:
		super._draw()
		return
	buttons.clear()
	if motor_view:
		draw_texture_rect(motor_view.get_texture(),SCREEN,false)
		if motor_view.fade>0.: draw_rect(SCREEN,Color(1.,.94,.82,motor_view.fade))
	MotorPanel.draw(self,motoring)
	if motor_view and motor_view.flash>0.: draw_rect(SCREEN,Color(1,1,1,motor_view.flash*2.7))
	draw_activity_pause()
