extends "res://scripts/morning/hobbies/home.gd"
const Pendant = preload("res://scripts/morning/clawmachine/session.gd")
const PrizeUI = preload("res://scripts/morning/clawmachine/panel.gd")
const PRIZE_KEYS := {KEY_A:"left",KEY_D:"right",KEY_W:"up",KEY_S:"down",
	KEY_LEFT:"left",KEY_RIGHT:"right",KEY_UP:"up",KEY_DOWN:"down",
	KEY_E:"drop",KEY_SPACE:"drop",KEY_TAB:"swap",KEY_V:"view",KEY_ESCAPE:"back",KEY_K:"back",
	KEY_C:"photo",KEY_G:"give",KEY_R:"practice",KEY_B:"pin",KEY_F:"retry",KEY_1:"0",KEY_2:"1",KEY_3:"2"}
var pendant:Pendant
var pendant_view

func pendant_checkpoint(_home:bool) -> bool:
	return true

func can_grab() -> bool:
	return life.place=="mall" and mall.level==2 and on_date() and not paused and not walking and not has_route \
		and room_dest.x<0 and mall.waiting=="" and timer<=0 and pending=="" and life.panel=="" and phone.page=="" and not in_lift

func enter_pendant(home:=false) -> void:
	if home:
		if not unbox or unbox.stage!="shelf" or paused: return
		end_studio()
	elif not can_grab(): return
	pendant = Pendant.new(self,home)
	life.panel = "pendant"
	if DisplayServer.get_name()!="headless":
		var scene = load("res://scripts/morning/clawmachine/visit.gd")
		if not scene or not scene.can_instantiate():
			leave_pendant()
			return
		pendant_view = scene.new()
		add_child(pendant_view)
		pendant_view.build(self,pendant)
	buttons.clear()
	queue_redraw()

func leave_pendant() -> void:
	if pendant_view: pendant_view.free()
	pendant_view = null
	pendant = null
	life.panel = ""
	wait_release = true
	releasing = axes()!=Vector2.ZERO
	buttons.clear()
	queue_redraw()

func request(id:String) -> void:
	if not pendant:
		if id=="plush_open": enter_pendant()
		elif id=="plush_shelf": enter_pendant(true)
		else: super.request(id)
	elif id=="pause":
		pendant.halt()
		interact("pause")
	elif not paused and id.begins_with("plush_"):
		pendant.cmd(self,id.trim_prefix("plush_"))
		buttons.clear()
		queue_redraw()

func _notification(what:int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and pendant and not paused: request("pause")

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and not e.echo
	var mouse_button:bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(e.position) if mouse_button and e.pressed else ""
	if not pendant:
		if id=="plush_open" or (key and e.pressed and e.keycode==KEY_F and can_grab()): enter_pendant()
		elif id=="plush_shelf" or (key and e.pressed and e.keycode==KEY_J and unbox and unbox.stage=="shelf"): enter_pendant(true)
		else: super._input(e)
		return
	if activity_paused(e): return
	if key and e.keycode in PRIZE_KEYS:
		var action:String = PRIZE_KEYS[e.keycode]
		if action in ["left","right","up","down"]:
			if e.pressed: pendant.keys[action] = true
			else: pendant.keys.erase(action)
			return
		if e.pressed: id = "plush_"+action
	elif mouse_button:
		if not e.pressed:
			pendant.pointer = ""
			return
		if id in ["plush_left","plush_right","plush_up","plush_down"]:
			pendant.pointer = id.trim_prefix("plush_")
			return
	if id!="": request(id)

func _process(delta:float) -> void:
	if not pendant:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	if not paused:
		pendant.tick(self,delta)
		if pendant_view: pendant_view.refresh(delta)
	queue_redraw()

func _draw() -> void:
	if not pendant:
		super._draw()
		if can_grab():
			var wish:int = Pendant.Chicks.read(life).wish
			var title:String = "精品娃娃机" if wish<0 else "有"+Pendant.Chicks.NAMES[wish]+"！"
			chip(Vector2(456,550),"plush_open",title+"  F","heart",true,false)
		if unbox and unbox.stage=="shelf" and not paused:
			cta(Rect2(135,100,198,46),"毛绒挂件册","plush_shelf","J",false,18)
		return
	buttons.clear()
	if pendant_view: PrizeUI.draw(self,pendant,pendant_view)
	draw_activity_pause()
