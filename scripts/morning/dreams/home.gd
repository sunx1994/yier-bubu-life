extends "res://scripts/morning/villa/home.gd"
const Studio = preload("res://scripts/morning/dreams/studio.gd")
const DreamUI = preload("res://scripts/morning/dreams/panel.gd")
const DREAM_KEYS := {KEY_F11:"back",KEY_K:"back",KEY_ESCAPE:"back",KEY_E:"go",KEY_ENTER:"go",
	KEY_H:"review",KEY_TAB:"swap",KEY_R:"role",KEY_P:"practice",KEY_F:"order",KEY_B:"shop",KEY_T:"copy",
	KEY_G:"option",KEY_1:"one",KEY_2:"two",KEY_3:"three"}
var dreams:Studio
var atelier

func dream_checkpoint() -> void:
	pass

func request(id:String) -> void:
	if not dreams:
		if id!="dream_open":
			if not id.begins_with("dream_"): super.request(id)
			return
		if not can_view_villa(): return
		dreams = Studio.new(life)
		life.panel = "dreams"
		if DisplayServer.get_name()!="headless":
			var model = load("res://scripts/morning/dreams/atelier.gd")
			if not model or not model.can_instantiate():
				dreams = null
				life.panel = ""
				message("工作室暂时打不开。")
				return
			atelier = model.new()
			add_child(atelier)
			atelier.build(self,dreams)
		play_cue("pop")
	elif id=="pause":
		interact(id)
		return
	elif paused or not id.begins_with("dream_"): return
	elif id=="dream_back" and dreams.mode=="desk":
		if atelier: atelier.free()
		atelier = null
		dreams = null
		life.panel = ""
		wait_release = true
		releasing = axes()!=Vector2.ZERO
		play_cue("tap")
	else:
		dreams.command(self,id.trim_prefix("dream_"))
	buttons.clear()
	queue_redraw()

func _input(e:InputEvent) -> void:
	var key:bool = e is InputEventKey and e.pressed and not e.echo
	var click:bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var id := button_id(e.position) if click else ""
	if not dreams:
		if (key and e.keycode==KEY_F11 and can_view_villa()) or id=="dream_open": request("dream_open")
		else: super._input(e)
		return
	if activity_paused(e): return
	if key and DREAM_KEYS.has(e.keycode): id = "dream_"+DREAM_KEYS[e.keycode]
	if id!="": request(id)

func _process(delta:float) -> void:
	if not dreams:
		super._process(delta)
		return
	mouse = get_local_mouse_position()
	if not paused:
		var dt := minf(delta,.1)
		dreams.age += dt
		if atelier: atelier.refresh(dt)
	queue_redraw()

func _draw() -> void:
	if not dreams:
		super._draw()
		if can_view_villa():
			var r := Notebook.free_spot(self,Rect2(1063,528,185,44))
			if r.has_area(): house_button(r,"dream_open","梦想工坊","F11")
		return
	buttons.clear()
	if atelier: DreamUI.draw(self,dreams,atelier)
