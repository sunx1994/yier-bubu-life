extends "res://scripts/morning/nightlife/home.gd"
const UnboxSession = preload("res://scripts/morning/hobbies/collection.gd")
const BoxUI = preload("res://scripts/morning/hobbies/panel.gd")
const STUDIO_KEYS := {KEY_1:"0",KEY_2:"1",KEY_3:"2",KEY_A:"shake",KEY_D:"shake",KEY_M:"next",
	KEY_F:"wish",KEY_R:"spin",KEY_TAB:"shelf",KEY_ESCAPE:"back",KEY_P:"exit",KEY_K:"exit",KEY_X:"skip",
	KEY_G:"give",KEY_B:"place",KEY_T:"trade",KEY_L:"light",KEY_U:"remove",KEY_Q:"swap",KEY_ENTER:"buy",KEY_E:"go"}
var unbox:UnboxSession
var studio_view

func studio_checkpoint() -> bool:
	return true

func open_studio(shelf:=false) -> void:
	if not can_pet() or not slot.allowed(self,false) or alone():
		message("回家放下手上的东西，和布布站稳再看吧。")
		return
	unbox = UnboxSession.new(life)
	if shelf and unbox.data.pending<0:
		unbox.command(self,"shelf")
	life.panel = "studio"
	if DisplayServer.get_name()!="headless":
		var model = load("res://scripts/morning/hobbies/visit.gd")
		if not model or not model.can_instantiate():
			end_studio()
			return
		studio_view = model.new()
		add_child(studio_view)
		studio_view.build(self,unbox)
	buttons.clear()
	queue_redraw()

func end_studio() -> void:
	if studio_view: studio_view.free()
	studio_view = null
	unbox = null
	life.panel = ""
	buttons.clear()
	wait_release = true
	releasing = axes()!=Vector2.ZERO
	queue_redraw()

func request(id:String) -> void:
	if not unbox:
		super.request(id)
	elif id=="pause":
		unbox.holding = false
		unbox.dragging = false
		interact("pause")
	elif id.begins_with("box_") and not paused:
		unbox.command(self,id.trim_prefix("box_"))
		buttons.clear()
		queue_redraw()

func _notification(what:int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and unbox and not paused: request("pause")

func _input(e:InputEvent) -> void:
	var tap:bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(e.position) if tap and e.pressed else ""
	if not unbox:
		if id=="studio_shelf": open_studio(true)
		else: super._input(e)
		return
	if activity_paused(e): return
	if e is InputEventKey and not e.echo:
		if e.keycode in [KEY_SPACE,KEY_E] and unbox.stage in ["seal","bag"]:
			unbox.holding = e.pressed
			return
		if e.pressed and e.keycode in STUDIO_KEYS:
			id = "box_"+STUDIO_KEYS[e.keycode]
			if e.keycode==KEY_ENTER and unbox.stage=="trade": id = "box_exchange"
	elif tap:
		if not e.pressed:
			unbox.dragging = false
			unbox.holding = false
			return
		if id=="box_hold":
			unbox.holding = true
			return
		if id=="" and e.position.y>95 and e.position.y<530 and e.position.x<902:
			if unbox.stage=="choose":
				request("box_"+str(clampi(int((e.position.x-78)/250.),0,2)))
				request("box_shake")
				return
			unbox.start = e.position
			unbox.initial = unbox.progress
			unbox.dragging = true
	elif e is InputEventMouseMotion and unbox.dragging:
		var offset:Vector2 = e.position-unbox.start
		if unbox.stage in ["seal","bag"]:
			unbox.pull(self,unbox.initial+(offset.x/280. if unbox.stage=="seal" else -offset.y/190.))
		else:
			unbox.turn += offset.x*.015
			unbox.start = e.position
	if id!="": request(id)

func _process(delta:float) -> void:
	if not unbox:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	if not paused:
		unbox.tick(self,delta)
		if studio_view: studio_view.refresh(delta)
	queue_redraw()

func _draw() -> void:
	if not unbox:
		super._draw()
		return
	buttons.clear()
	if studio_view: BoxUI.draw(self,unbox,studio_view)
	draw_activity_pause()
